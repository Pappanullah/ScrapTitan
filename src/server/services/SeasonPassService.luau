--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SeasonPassConfig = require(Shared:WaitForChild("config"):WaitForChild("SeasonPassConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local SeasonPassService = {}
local _claimLimiter = SecurityAudit.createLimiter("ClaimPassTier", 5, 2)

function SeasonPassService.init(): ()
	Remotes.get("ClaimPassTier").OnServerEvent:Connect(function(player: Player, tier: unknown)
		if not FeatureFlags.SEASON_PASS then
			return
		end
		if not _claimLimiter.consume(player) then
			return
		end

		if
			type(tier) ~= "number"
			or not SecurityAudit.isValidFiniteNumber(tier, 1, SeasonPassConfig.MAX_TIER)
			or tier ~= math.floor(tier)
		then
			SecurityAudit.logViolation(player, "ClaimPassTier", "InvalidTier")
			return
		end

		local session = PlayerDataService.get(player)
		if not session then
			return
		end

		local currentTier = SeasonPassConfig.getTierFromXp(session.profile.seasonXp or 0)
		if tier > currentTier then
			PlayerDataService.sendToast(
				player,
				"Tier noch nicht freigeschaltet!",
				Color3.fromRGB(255, 195, 85)
			)
			return
		end

		local tierKey = tostring(tier)
		if session.profile.claimedPassTiers[tierKey] then
			return
		end

		local reward = SeasonPassConfig.REWARDS[tier]
		if not reward then
			return
		end

		if reward.kind == "Cash" then
			PlayerDataService.addCash(player, reward.amount)
			AnalyticsService.logEconomySource(
				player,
				reward.amount,
				"SeasonPass",
				string.format("Tier_%d", tier)
			)
		elseif reward.kind == "FreeSpins" then
			session.profile.freeSpins = (session.profile.freeSpins or 0) + reward.amount
		elseif reward.kind == "SkillPoints" then
			PlayerDataService.addSkillPoints(player, reward.amount)
		elseif reward.kind == "Core" then
			local coreItem: Remotes.CarriedItem = {
				id = "SeasonCore_T30",
				name = "[MYTHIC] Saison-Titan-Kern",
				value = 1500,
				weight = 12,
				isCore = true,
				passiveCashPerSec = reward.amount,
			}
			table.insert(session.carriedItems, coreItem)
			session.profile.discoveredIndex["SeasonCore_T30"] = true
			CarryService.updateCarryVisuals(player)
			CarryService.recalculateWalkSpeed(player)
		end

		session.profile.claimedPassTiers[tierKey] = true
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("Saison-Pass Tier %d: %s!", tier, reward.title),
			reward.color
		)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_claimLimiter.clear(player)
	end)
end

return SeasonPassService
