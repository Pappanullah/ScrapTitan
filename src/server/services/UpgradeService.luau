--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local ToolVisualService = require(script.Parent:WaitForChild("ToolVisualService"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TutorialService = require(script.Parent:WaitForChild("TutorialService"))

local UpgradeService = {}
local _limiter = SecurityAudit.createLimiter("BuyUpgrade", 5, 3)

function UpgradeService.init(): ()
	Remotes.get("BuyUpgrade").OnServerEvent:Connect(function(player: Player, upgradeId: unknown)
		if not _limiter.consume(player) then
			return
		end

		if typeof(upgradeId) ~= "string" or not Upgrades.isValidUpgradeId(upgradeId) then
			SecurityAudit.logViolation(player, "BuyUpgrade", "InvalidUpgradeId")
			return
		end

		local typedId = upgradeId :: Upgrades.UpgradeId
		local currentLevel = PlayerDataService.getUpgradeLevel(player, typedId)
		local nextCost = Upgrades.getNextCost(typedId, currentLevel)
		if not nextCost then
			PlayerDataService.sendToast(
				player,
				"Upgrade bereits auf Max-Level!",
				Color3.fromRGB(255, 210, 90)
			)
			return
		end

		if not PlayerDataService.spendCash(player, nextCost) then
			PlayerDataService.sendToast(
				player,
				string.format("Du brauchst $%d. Verkauf mehr Schrott!", nextCost),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end

		local newLevel = currentLevel + 1
		PlayerDataService.setUpgradeLevel(player, typedId, newLevel)
		CarryService.recalculateWalkSpeed(player)
		if typedId == "CutterPower" then
			ToolVisualService.refreshTool(player)
		end
		AnalyticsService.logEconomySink(player, nextCost, "Upgrade", typedId)
		AnalyticsService.logOnboardingStep(player, 4, "FirstUpgradeBought")
		TutorialService.checkCompletionReward(player)
		PlayerDataService.sync(player)

		-- O76: im neuen Shop zeigt die Karte den Kauf, ein Text laege ueber den Knoepfen
		if not FeatureFlags.NEW_HUD then
			local def = Upgrades.DEFINITIONS[typedId]
			PlayerDataService.sendToast(
				player,
				string.format("%s auf Lv.%d verbessert!", def.displayName, newLevel),
				Color3.fromRGB(110, 255, 145)
			)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return UpgradeService
