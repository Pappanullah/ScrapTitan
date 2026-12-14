--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local SCAN_INTERVAL = 1.0
local PIT_SYNERGY_RADIUS = 34
local SYNERGY_FEED_COLOR = Color3.fromRGB(90, 235, 190)

local CoopExtractionService = {}

local _initialized = false
local _synergyActive = false
local _playerMultipliers: { [Player]: number } = {}
local _playerLuckBonuses: { [Player]: number } = {}
local _onSynergyActiveHandler: ((playerCount: number) -> ())? = nil

local function _clearSynergy(): ()
	table.clear(_playerMultipliers)
	table.clear(_playerLuckBonuses)
	if _synergyActive then
		_synergyActive = false
		local payload: Remotes.CoopSynergyPayload = {
			active = false,
			playerCount = 0,
			multiplier = 1.0,
			members = {},
		}
		Remotes.get("CoopSynergyState"):FireAllClients(payload)
	end
end

local function _scanPitSynergy(): ()
	local activeTitan = Workspace:FindFirstChild("ActiveTitan")
	if not activeTitan then
		_clearSynergy()
		return
	end

	local members: { Player } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local alive, hrp = SecurityAudit.isAlive(player)
		if alive and hrp then
			if (hrp.Position - TitanConfig.PIT_CENTER).Magnitude <= PIT_SYNERGY_RADIUS then
				table.insert(members, player)
			end
		end
	end

	local count = #members
	if count >= 2 then
		local mult = if count >= 3 then 2.0 else 1.5
		local luckBonus = if count >= 3 then 0.75 else 0.35

		table.clear(_playerMultipliers)
		table.clear(_playerLuckBonuses)
		for _, member in ipairs(members) do
			_playerMultipliers[member] = mult
			_playerLuckBonuses[member] = luckBonus
		end

		local wasActive = _synergyActive
		_synergyActive = true

		local payload: Remotes.CoopSynergyPayload = {
			active = true,
			playerCount = count,
			multiplier = mult,
			members = members,
		}
		Remotes.get("CoopSynergyState"):FireAllClients(payload)

		if not wasActive then
			local feedPayload: Remotes.ActionFeedPayload = {
				text = string.format(
					"KOOP-SYNERGIE AKTIV! %d Spieler in der Grube (%.1f× Schaden)",
					count,
					mult
				),
				color = SYNERGY_FEED_COLOR,
			}
			Remotes.get("ActionFeed"):FireAllClients(feedPayload)
		end

		if _onSynergyActiveHandler then
			_onSynergyActiveHandler(count)
		end
	else
		_clearSynergy()
	end
end

function CoopExtractionService.getSynergyMultiplier(player: Player): number
	return _playerMultipliers[player] or 1.0
end

function CoopExtractionService.getSynergyLuckBonus(player: Player): number
	return _playerLuckBonuses[player] or 0
end

function CoopExtractionService.setOnSynergyActiveHandler(handler: (playerCount: number) -> ()): ()
	_onSynergyActiveHandler = handler
end

function CoopExtractionService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	Players.PlayerRemoving:Connect(function(player: Player)
		_playerMultipliers[player] = nil
		_playerLuckBonuses[player] = nil
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("CoopExtractionService", function()
				task.wait(SCAN_INTERVAL)
				_scanPitSynergy()
			end)
		end
	end)
end

return CoopExtractionService
