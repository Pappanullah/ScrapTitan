--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

export type FlashDealDef = {
	id: string,
	title: string,
	bonusText: string,
	cashBonus: number,
}

local DEAL_ROTATION_SECONDS = 900
local GOLD_COLOR = Color3.fromRGB(255, 205, 65)
local TEAL_COLOR = Color3.fromRGB(80, 235, 215)

local FLASH_DEALS: { FlashDealDef } = {
	{
		id = "OverclockedCutterSurge",
		title = "OVERCLOCKED CUTTER SURGE",
		bonusText = "+$750 BAZAAR-PRÄMIE & SCHNITT-BOOST",
		cashBonus = 750,
	},
	{
		id = "MagneticSalvageRush",
		title = "MAGNETIC SALVAGE RUSH",
		bonusText = "+$1.000 BERGUNGS-BONUS IM BAZAAR",
		cashBonus = 1000,
	},
	{
		id = "CrateBonusDrop",
		title = "CRATE BONUS DROP",
		bonusText = "+$1.250 VERSORGUNGS-ABWURF",
		cashBonus = 1250,
	},
}

local FlashDealService = {}

local _initialized = false
local _dealIndex = 0
local _dealUntil = 0
local _claimCount = 0
local _claimedPlayers: { [Player]: boolean } = {}
local _lastFormattedTimer = ""

local function _formatRemaining(secondsLeft: number): string
	local clamped = math.max(0, math.floor(secondsLeft))
	local mins = math.floor(clamped / 60)
	local secs = clamped % 60
	return string.format("%02d:%02d", mins, secs)
end

local function _syncWorkspaceAttributes(deal: FlashDealDef?): ()
	if deal then
		Workspace:SetAttribute("FlashDealTitle", deal.title)
		Workspace:SetAttribute("FlashDealBonusText", deal.bonusText)
		Workspace:SetAttribute("FlashDealUntil", _dealUntil)
		Workspace:SetAttribute("FlashDealClaimCount", _claimCount)
	else
		Workspace:SetAttribute("FlashDealTitle", "")
		Workspace:SetAttribute("FlashDealBonusText", "")
		Workspace:SetAttribute("FlashDealUntil", 0)
		Workspace:SetAttribute("FlashDealClaimCount", 0)
	end
end

local function _pushDisplay(deal: FlashDealDef?): ()
	if deal then
		local remaining = math.max(0, _dealUntil - os.clock())
		local formatted = _formatRemaining(remaining)
		_lastFormattedTimer = formatted
		WorldBuilderService.updateFlashDealDisplay(deal.title, deal.bonusText, formatted)
	else
		_lastFormattedTimer = "--:--"
		WorldBuilderService.updateFlashDealDisplay(
			"KEIN AKTIVER DEAL",
			"Nächste Rotation folgt...",
			"--:--"
		)
	end
end

local function _activateNextDeal(announce: boolean): ()
	_dealIndex = (_dealIndex % #FLASH_DEALS) + 1
	_dealUntil = os.clock() + DEAL_ROTATION_SECONDS
	_claimCount = 0
	table.clear(_claimedPlayers)

	local deal = FLASH_DEALS[_dealIndex]
	_syncWorkspaceAttributes(deal)
	_pushDisplay(deal)

	if announce then
		local ok, actionFeed = pcall(Remotes.get, "ActionFeed")
		if ok and actionFeed then
			actionFeed:FireAllClients({
				text = string.format("◆ FLASH DEAL: %s (%s)", deal.title, deal.bonusText),
				color = GOLD_COLOR,
			})
		end
	end
end

local function _handleClaim(player: Player): ()
	if _dealIndex < 1 or _dealIndex > #FLASH_DEALS or os.clock() >= _dealUntil then
		PlayerDataService.sendToast(
			player,
			"◆ Kein aktiver Flash-Deal verfügbar.",
			Color3.fromRGB(255, 165, 80)
		)
		return
	end

	if _claimedPlayers[player] then
		PlayerDataService.sendToast(
			player,
			"◆ Flash-Deal in dieser Rotation bereits abgeholt!",
			Color3.fromRGB(255, 195, 75)
		)
		return
	end

	local deal = FLASH_DEALS[_dealIndex]
	_claimedPlayers[player] = true
	_claimCount += 1
	Workspace:SetAttribute("FlashDealClaimCount", _claimCount)

	PlayerDataService.addCash(player, deal.cashBonus)
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		string.format("◆ %s: +$%d Cash erhalten!", deal.title, deal.cashBonus),
		TEAL_COLOR
	)

	local ok, actionFeed = pcall(Remotes.get, "ActionFeed")
	if ok and actionFeed then
		actionFeed:FireAllClients({
			text = string.format(
				"◆ %s hat %s (+$%d) beansprucht!",
				player.DisplayName,
				deal.title,
				deal.cashBonus
			),
			color = GOLD_COLOR,
		})
	end
end

function FlashDealService.rotateFlashDealForTest(): ()
	_activateNextDeal(false)
end

function FlashDealService.resetFlashDealState(): ()
	_dealIndex = 0
	_dealUntil = 0
	_claimCount = 0
	table.clear(_claimedPlayers)
	_syncWorkspaceAttributes(nil)
	_pushDisplay(nil)
end

function FlashDealService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	if FeatureFlags.FLASH_DEAL then
		WorldBuilderService.setFlashDealCallback(_handleClaim)
	end
	_activateNextDeal(false)

	Players.PlayerRemoving:Connect(function(player: Player)
		_claimedPlayers[player] = nil
	end)

	if not FeatureFlags.FLASH_DEAL then
		return
	end

	task.spawn(function()
		while true do
			SafeLoop.step("FlashDealService", function()
				task.wait(1)
				if _dealIndex >= 1 and _dealIndex <= #FLASH_DEALS then
					local now = os.clock()
					if now >= _dealUntil then
						_activateNextDeal(true)
					else
						local formatted = _formatRemaining(_dealUntil - now)
						if formatted ~= _lastFormattedTimer then
							_lastFormattedTimer = formatted
							local deal = FLASH_DEALS[_dealIndex]
							WorldBuilderService.updateFlashDealDisplay(
								deal.title,
								deal.bonusText,
								formatted
							)
						end
					end
				end
			end)
		end
	end)
end

return FlashDealService
