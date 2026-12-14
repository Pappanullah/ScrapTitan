--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

type AuctionLot = {
	name: string,
	passiveCashPerSec: number,
	startBid: number,
	mutationId: string,
	color: Color3,
}

local LOTS: { AuctionLot } = {
	{
		name = "[TIEFSEE] Auktions-Kern",
		passiveCashPerSec = 32,
		startBid = 400,
		mutationId = "Abyssal",
		color = Color3.fromRGB(195, 50, 255),
	},
	{
		name = "[RADIOAKTIV] Uhrwerk-Kern",
		passiveCashPerSec = 22,
		startBid = 250,
		mutationId = "Radioaktiv",
		color = Color3.fromRGB(100, 255, 70),
	},
}

local AuctionService = {}

local _active = false
local _currentLot: AuctionLot = LOTS[1]
local _highestBid = 0
local _highestBidder: Player? = nil
local _endAt = 0
local _lotIndex = 0
local _bidLimiter = SecurityAudit.createLimiter("AuctionBid", 4, 2)

local function _broadcast(): ()
	local rem = if _active then math.max(0, math.ceil(_endAt - os.clock())) else 0
	local payload: Remotes.AuctionUpdatePayload = {
		active = _active,
		itemName = _currentLot.name,
		passiveCashPerSec = _currentLot.passiveCashPerSec,
		highestBid = _highestBid,
		highestBidderName = if _highestBidder then _highestBidder.DisplayName else "Niemand",
		remainingSeconds = rem,
		accentColor = _currentLot.color,
	}
	Remotes.get("AuctionUpdate"):FireAllClients(payload)
end

function AuctionService.startAuction(): ()
	if _active then
		return
	end
	_lotIndex = (_lotIndex % #LOTS) + 1
	_currentLot = LOTS[_lotIndex]
	_highestBid = _currentLot.startBid
	_highestBidder = nil
	_active = true
	_endAt = os.clock() + 30

	for _, p in ipairs(Players:GetPlayers()) do
		PlayerDataService.sendToast(
			p,
			string.format(
				"SCHWARZMARKT-AUKTION: %s (+$%d/s) — Startgebot $%d!",
				_currentLot.name,
				_currentLot.passiveCashPerSec,
				_highestBid
			),
			_currentLot.color
		)
	end
	_broadcast()

	task.spawn(function()
		while _active and os.clock() < _endAt do
			task.wait(1)
			_broadcast()
		end

		if not _active then
			return
		end
		_active = false

		local winner = _highestBidder
		if winner and winner.Parent == Players then
			local session = PlayerDataService.ensureSession(winner)
			table.insert(session.carriedItems, {
				id = HttpService:GenerateGUID(false),
				name = _currentLot.name,
				value = _currentLot.passiveCashPerSec * 30,
				weight = 16,
				isCore = true,
				passiveCashPerSec = _currentLot.passiveCashPerSec,
				mutationId = _currentLot.mutationId,
				mutationColor = _currentLot.color,
			})
			AnalyticsService.logEconomySink(winner, _highestBid, "AuctionWin", _currentLot.name)
			CarryService.updateCarryVisuals(winner)
			CarryService.recalculateWalkSpeed(winner)
			DataService.savePlayer(winner)
			PlayerDataService.sync(winner)

			for _, p in ipairs(Players:GetPlayers()) do
				PlayerDataService.sendToast(
					p,
					string.format(
						"AUKTION GEWONNEN! %s erhält %s für $%d!",
						winner.DisplayName,
						_currentLot.name,
						_highestBid
					),
					_currentLot.color
				)
			end
		else
			for _, p in ipairs(Players:GetPlayers()) do
				PlayerDataService.sendToast(
					p,
					"Auktion beendet — kein Gebot abgegeben.",
					Color3.fromRGB(185, 195, 210)
				)
			end
		end

		_highestBidder = nil
		_broadcast()
	end)
end

function AuctionService.init(): ()
	Remotes.get("AuctionBid").OnServerEvent:Connect(function(player: Player, increment: unknown)
		if not _bidLimiter.consume(player) then
			return
		end
		if not _active then
			return
		end
		if increment ~= 50 and increment ~= 200 then
			SecurityAudit.logViolation(player, "AuctionBid", "InvalidIncrement")
			return
		end
		if _highestBidder == player then
			PlayerDataService.sendToast(
				player,
				"Du bist bereits Höchstbietender!",
				Color3.fromRGB(255, 200, 90)
			)
			return
		end

		local newBid = _highestBid + (increment :: number)
		if not PlayerDataService.spendCash(player, newBid) then
			PlayerDataService.sendToast(
				player,
				string.format("Du brauchst $%d. Verkauf mehr Schrott!", newBid),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end

		-- Vorherigen Höchstbietenden sofort erstatten
		if _highestBidder and _highestBidder.Parent == Players then
			PlayerDataService.addCash(_highestBidder, _highestBid)
			PlayerDataService.sync(_highestBidder)
			PlayerDataService.sendToast(
				_highestBidder,
				string.format(
					"Überboten! $%d erstattet — %s bietet $%d!",
					_highestBid,
					player.DisplayName,
					newBid
				),
				Color3.fromRGB(255, 195, 85)
			)
		end

		_highestBid = newBid
		_highestBidder = player
		PlayerDataService.sync(player)

		-- Anti-Snipe: in den letzten 5s um +5s verlängern
		if _endAt - os.clock() <= 5 then
			_endAt = os.clock() + 5
			for _, p in ipairs(Players:GetPlayers()) do
				PlayerDataService.sendToast(
					p,
					"AUKTION VERLÄNGERT (+5s)! Going once, going twice...",
					Color3.fromRGB(255, 215, 70)
				)
			end
		end

		_broadcast()
	end)

	Players.PlayerAdded:Connect(function()
		if _active then
			task.defer(_broadcast)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_bidLimiter.clear(player)
		if _active and _highestBidder == player then
			_highestBidder = nil
			_broadcast()
		end
	end)

	-- Scheduler: Erste Auktion nach 120s, danach alle 6 Minuten (360s)
	if not FeatureFlags.AUCTION then
		return
	end

	task.spawn(function()
		task.wait(120)
		while true do
			SafeLoop.step("AuctionService", function()
				AuctionService.startAuction()
				task.wait(360)
			end)
		end
	end)
end

return AuctionService
