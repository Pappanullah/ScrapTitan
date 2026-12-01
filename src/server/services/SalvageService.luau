--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local ToolTiers = require(Shared:WaitForChild("config"):WaitForChild("ToolTiers"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local ContractService = require(script.Parent:WaitForChild("ContractService"))
local CoopExtractionService = require(script.Parent:WaitForChild("CoopExtractionService"))
local CrawlerAiService = require(script.Parent:WaitForChild("CrawlerAiService"))
local CrewService = require(script.Parent:WaitForChild("CrewService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local QuestService = require(script.Parent:WaitForChild("QuestService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local TitanShieldService = require(script.Parent:WaitForChild("TitanShieldService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local WorldEventService = require(script.Parent:WaitForChild("WorldEventService"))

local SalvageService = {}
local _limiter = SecurityAudit.createLimiter("CutBreakGroup", 4, 3.5)
local _overdriveLimiter = SecurityAudit.createLimiter("CutterOverdrive", 3, 0.5)
local _lastCutAt: { [Player]: number } = {}
local _overdriveCooldownUntil: { [Player]: number } = {}
local _overdriveUntil: { [Player]: number } = {}
local _airborneBoostUntil: { [Player]: number } = {}

function SalvageService.grantAerialBoost(player: Player, duration: number, source: string): ()
	local expiresAt = os.clock() + duration
	_airborneBoostUntil[player] = expiresAt
	player:SetAttribute("AirborneBoostUntil", expiresAt)
	local payload: Remotes.AerialBoostPayload = {
		active = true,
		expiresAt = expiresAt,
		source = source,
	}
	Remotes.get("AerialBoostState"):FireClient(player, payload)
end

function SalvageService.init(): ()
	Remotes.get("CutterOverdrive").OnServerEvent:Connect(function(player: Player)
		if not _overdriveLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isAlive(player) then
			return
		end
		local now = os.clock()
		if now < (_overdriveCooldownUntil[player] or 0) then
			return
		end
		_overdriveCooldownUntil[player] = now + 6.0
		_overdriveUntil[player] = now + 3.0
	end)

	Remotes.get("CutBreakGroup").OnServerEvent:Connect(function(player: Player, targetPart: unknown)
		if not _limiter.consume(player) then
			return
		end

		local now = os.clock()
		if _lastCutAt[player] and now - _lastCutAt[player] < (TitanConfig.CUT_COOLDOWN - 0.05) then
			return
		end
		_lastCutAt[player] = now

		if typeof(targetPart) ~= "Instance" or not targetPart:IsA("BasePart") then
			SecurityAudit.logViolation(player, "CutBreakGroup", "InvalidTargetPart")
			return
		end

		local surfaceReach = TitanConfig.MAX_CUT_REACH + 5 + targetPart.Size.Magnitude * 0.45
		if not SecurityAudit.isWithinDistance(player, targetPart.Position, surfaceReach, "CutBreakGroup") then
			return
		end

		local cutterLevel = PlayerDataService.getUpgradeLevel(player, "CutterPower")
		CrewService.recordTitanCut(player)
		local damage = Upgrades.getValue("CutterPower", cutterLevel)
			* WorldEventService.getActiveCutDamageMultiplier()
			* CrewService.getCoopCutMultiplier(player)
			* CoopExtractionService.getSynergyMultiplier(player)
			* (1 + PlayerDataService.getRelicBonus(player, "cutDamageMult"))
		if PlayerDataService.hasSkill(player, "Scav_CutSpeed") then
			damage *= 1.15
		end
		local skillCrit = false
		if PlayerDataService.hasSkill(player, "Scav_CritChance") and math.random() < 0.20 then
			damage *= 2.0
			skillCrit = true
		end
		local isOverdrive = now < (_overdriveUntil[player] or 0)
		if isOverdrive then
			damage *= 3.0
		end
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local isFloorAir = hum ~= nil and hum.FloorMaterial == Enum.Material.Air
		local boostUntil = math.max(_airborneBoostUntil[player] or 0, (player:GetAttribute("AirborneBoostUntil") :: number?) or 0)
		local isAerial = isFloorAir or now < boostUntil
		if isAerial then
			damage *= 1.6
		end
		local tierDef = ToolTiers.getForLevel(cutterLevel)

		local hitAccepted, detached, hpRatio, isCrit = false, false, 1, false
		if targetPart:GetAttribute("IsCrawler") == true then
			hitAccepted, detached, hpRatio = CrawlerAiService.damageCrawler(player, targetPart, damage)
		elseif targetPart:GetAttribute("IsShieldPylon") == true then
			hitAccepted, detached, hpRatio = TitanShieldService.damagePylon(player, targetPart, damage)
		else
			hitAccepted, detached, hpRatio, isCrit = TitanSpawnerService.damagePart(player, targetPart, damage)
		end
		isCrit = isCrit or skillCrit

		if hitAccepted then
			AnalyticsService.logOnboardingStep(player, 2, "FirstCut")
			if detached then
				PlayerDataService.addCombo(player)
				PlayerDataService.addSeasonXp(player, 12)
				QuestService.recordProgress(player, "CutParts8", 1)
				if isAerial then
					local baseVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local aerialBonus = math.max(5, math.round(baseVal * 0.15))
					PlayerDataService.addCash(player, aerialBonus)
					Remotes.get("ActionFeed"):FireAllClients({
						text = string.format("✈️ %s landet einen AERIAL-DETACH (1.6× | +$%d)!", player.DisplayName, aerialBonus),
						color = Color3.fromRGB(95, 240, 255),
					})
					ContractService.recordAerialDetach(player)
				end
				PlayerDataService.sync(player)
			end
			Remotes.get("CutFeedback"):FireClient(player, targetPart)
			Remotes.get("DamageNumber"):FireClient(player, {
				position = targetPart.Position,
				amount = math.round(damage),
				isCrit = isCrit,
				isOverdrive = isOverdrive,
				isAerial = isAerial,
			})
			Remotes.get("CutVfx"):FireAllClients({
				cutterPlayer = player,
				targetPart = targetPart,
				hitPos = targetPart.Position,
				hpRatio = hpRatio,
				detached = detached,
				beamColor = tierDef.beamColor,
				isCrit = isCrit,
				isAerial = isAerial,
			})
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
		_overdriveLimiter.clear(player)
		_lastCutAt[player] = nil
		_overdriveCooldownUntil[player] = nil
		_overdriveUntil[player] = nil
		_airborneBoostUntil[player] = nil
	end)
end

return SalvageService
