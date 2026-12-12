--!strict

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local MaterialService = game:GetService("MaterialService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AsphaltAudioAssets = require(Shared:WaitForChild("config"):WaitForChild("AsphaltAudioAssets"))
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local BossPhaseConfig = require(Shared:WaitForChild("config"):WaitForChild("BossPhaseConfig"))
local CoopEventConfig = require(Shared:WaitForChild("config"):WaitForChild("CoopEventConfig"))
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local EconomyConfig = require(Shared:WaitForChild("config"):WaitForChild("EconomyConfig"))
local GameInfo = require(Shared:WaitForChild("config"):WaitForChild("GameInfo"))
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local OnboardingConfig = require(Shared:WaitForChild("config"):WaitForChild("OnboardingConfig"))
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Overhaul74Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul74Config"))
local ContextOfferService = require(script.Parent:WaitForChild("ContextOfferService"))
local DuoChallengeService = require(script.Parent:WaitForChild("DuoChallengeService"))
local TitanWindowService = require(script.Parent:WaitForChild("TitanWindowService"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))

local AuctionService = require(script.Parent:WaitForChild("AuctionService"))
local BossRushService = require(script.Parent:WaitForChild("BossRushService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local CatapultService = require(script.Parent:WaitForChild("CatapultService"))
local CrewService = require(script.Parent:WaitForChild("CrewService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local DockService = require(script.Parent:WaitForChild("DockService"))
local DockTrophyService = require(script.Parent:WaitForChild("DockTrophyService"))
local DockVisualProgressionService =
	require(script.Parent:WaitForChild("DockVisualProgressionService"))
local DroneFusionService = require(script.Parent:WaitForChild("DroneFusionService"))
local ExoCutterVisualService = require(script.Parent:WaitForChild("ExoCutterVisualService"))
local ExoVisualService = require(script.Parent:WaitForChild("ExoVisualService"))
local ExtractionRiskService = require(script.Parent:WaitForChild("ExtractionRiskService"))
local FinisherChainService = require(script.Parent:WaitForChild("FinisherChainService"))
local FlashDealService = require(script.Parent:WaitForChild("FlashDealService"))
local MutationMasteryService = require(script.Parent:WaitForChild("MutationMasteryService"))
local TitanCannonService = require(script.Parent:WaitForChild("TitanCannonService"))
local WorldPerfAuditService = require(script.Parent:WaitForChild("WorldPerfAuditService"))
local OverloadPhaseService = require(script.Parent:WaitForChild("OverloadPhaseService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local RaidRewardService = require(script.Parent:WaitForChild("RaidRewardService"))
local RebirthService = require(script.Parent:WaitForChild("RebirthService"))
local SalvageService = require(script.Parent:WaitForChild("SalvageService"))
local ServerBountyService = require(script.Parent:WaitForChild("ServerBountyService"))
local ServerOverdriveService = require(script.Parent:WaitForChild("ServerOverdriveService"))
local TitanBossAttackService = require(script.Parent:WaitForChild("TitanBossAttackService"))
local TitanShieldService = require(script.Parent:WaitForChild("TitanShieldService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local TutorialService = require(script.Parent:WaitForChild("TutorialService"))
local ToolVisualService = require(script.Parent:WaitForChild("ToolVisualService"))
local WeatherService = require(script.Parent:WaitForChild("WeatherService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local WorldEventService = require(script.Parent:WaitForChild("WorldEventService"))
local WorldHazardBoundaryService = require(script.Parent:WaitForChild("WorldHazardBoundaryService"))
local ZoneFastTravelService = require(script.Parent:WaitForChild("ZoneFastTravelService"))
local ZoneGameplayService = require(script.Parent:WaitForChild("ZoneGameplayService"))

local AdminTestService = {}

-- Optional explizite Tester-UserIds für Live-Server QA ergänzen:
local CREATOR_USER_IDS: { [number]: boolean } = {}

local function _isAuthorized(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	if
		game.CreatorType == Enum.CreatorType.User
		and game.CreatorId > 0
		and player.UserId == game.CreatorId
	then
		return true
	end
	return CREATOR_USER_IDS[player.UserId] == true
end

local function _handleCommand(player: Player, rawMsg: string): ()
	if not _isAuthorized(player) then
		return
	end
	if string.sub(rawMsg, 1, 1) ~= "/" then
		return
	end

	local parts = string.split(string.lower(rawMsg), " ")
	local cmd = parts[1]
	local arg = parts[2]

	if cmd == "/spawntitan" then
		local classId: any = if arg == "mk1"
			then "MK1_RostKrake"
			elseif arg == "mk2" then "MK2_UhrwerkEngel"
			elseif arg == "mk3" then "MK3_AbyssalColossus"
			elseif arg == "mk4" then "MK4_AbyssalJuggernaut"
			elseif arg == "mk5" then "MK5_SolarBehemoth"
			else nil
		TitanSpawnerService.spawnTitan(classId)
		PlayerDataService.sendToast(
			player,
			"QA: Titan gespawnt (" .. (arg or "random") .. ")",
			Color3.fromRGB(0, 235, 255)
		)
	elseif cmd == "/startevent" then
		local evId: any = if arg == "blackout"
			then "BlackoutFog"
			elseif arg == "meteor" then "OrbitalRain"
			elseif arg == "acid" then "GoldenAcid"
			elseif arg == "overload" then "ReactorOverload"
			else nil
		WorldEventService.startEvent(evId)
		PlayerDataService.sendToast(
			player,
			"QA: World-Event gestartet (" .. (arg or "random") .. ")",
			Color3.fromRGB(255, 200, 70)
		)
	elseif cmd == "/startauction" then
		AuctionService.startAuction()
		PlayerDataService.sendToast(
			player,
			"QA: Schwarzmarkt-Auktion gestartet!",
			Color3.fromRGB(205, 110, 255)
		)
	elseif cmd == "/givecash" then
		local amount = math.clamp(math.floor(tonumber(arg) or 5000), 1, 10000000)
		PlayerDataService.addCash(player, amount)
		PlayerDataService.sync(player)
		DataService.savePlayer(player)
		PlayerDataService.sendToast(
			player,
			string.format("QA: +$%d Cash hinzugefügt!", amount),
			Color3.fromRGB(110, 255, 145)
		)
	elseif cmd == "/givecore" then
		local session = PlayerDataService.ensureSession(player)
		local coreType = arg or "abyssal"
		local name = "[ABYSSAL] QA-Kern"
		local passive = 28
		local mutId = "Abyssal"
		local col = Color3.fromRGB(190, 60, 255)

		if coreType == "radioactive" then
			name = "[RADIOAKTIV] QA-Kern"
			passive = 16
			mutId = "Radioaktiv"
			col = Color3.fromRGB(80, 255, 120)
		elseif coreType == "overcharged" then
			name = "[ÜBERLADEN] QA-Kern"
			passive = 12
			mutId = "Ueberladen"
			col = Color3.fromRGB(0, 235, 255)
		elseif coreType == "normal" then
			name = "[STANDARD] QA-Kern"
			passive = 8
			mutId = "Normal"
			col = Color3.fromRGB(215, 155, 65)
		end

		table.insert(session.carriedItems, {
			id = HttpService:GenerateGUID(false),
			name = name,
			value = passive * 30,
			weight = 16,
			isCore = true,
			passiveCashPerSec = passive,
			mutationId = mutId,
			mutationColor = col,
		})
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("QA: %s (+$%d/s) erhalten!", name, passive),
			col
		)
	elseif cmd == "/resetprofile" then
		local session = PlayerDataService.ensureSession(player)
		session.cash = 0
		session.profile.cash = 0
		PlayerDataService.setUpgradeLevel(player, "CutterPower", 1)
		PlayerDataService.setUpgradeLevel(player, "CarryCapacity", 1)
		PlayerDataService.setUpgradeLevel(player, "WalkSpeed", 1)
		PlayerDataService.setUpgradeLevel(player, "DockShieldDuration", 1)

		session.profile.rebirths = 0
		session.profile.skillPoints = 0
		session.profile.unlockedSkills = {}
		session.profile.dailyStreak = 0
		session.profile.lastDailyClaimDay = 0
		session.profile.freeSpins = 0
		session.profile.onboardingStep = 0
		session.profile.tutorialRewardClaimed = false
		session.carriedItems = {}
		for idx = 1, 4 do
			PlayerDataService.persistSocketCore(player, idx, nil)
		end

		DockService.refreshBonusSocket(player)
		DockService.refreshDockShieldVisual(player)
		DockTrophyService.refreshTrophy(player)
		RebirthService.applyRankTag(player, player.Character)
		ToolVisualService.refreshTool(player)
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			"Profil für QA-Test zurückgesetzt!",
			Color3.fromRGB(255, 140, 90)
		)
	elseif cmd == "/smoketest" then
		if not RunService:IsStudio() then
			return
		end
		local passed = AdminTestService.runCombatLoopSmokeTest(player)
		if passed then
			PlayerDataService.sendToast(player, "QA: O33_SMOKE_PASS", Color3.fromRGB(110, 255, 145))
		else
			PlayerDataService.sendToast(
				player,
				"QA: O33_SMOKE_FAIL (siehe Output)",
				Color3.fromRGB(255, 95, 95)
			)
		end
	end
end

function AdminTestService.runCombatLoopSmokeTest(player: Player): boolean
	if not RunService:IsStudio() then
		return false
	end
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		warn("O33_SMOKE_FAIL: Ungültiger Player für Smoke-Test")
		return false
	end

	local setFloodlight = (WorldBuilderService :: any).setArenaFloodlightMode
	local updatePylons = (WorldBuilderService :: any).updateArenaStatusPylons
	local setCapacitorState = (WorldBuilderService :: any).setRailgunCapacitorState
	local triggerPodPulse = (WorldBuilderService :: any).triggerCoreExtractionPodPulse
	local setShieldGenState = (WorldBuilderService :: any).setShieldGeneratorState
	local setHazardSirensActive = (WorldBuilderService :: any).setHazardSirensActive
	local setSteamManifoldState = (WorldBuilderService :: any).setSteamManifoldState
	local function _resetState(): ()
		pcall(OverloadPhaseService.setForcedOverload, false)
		pcall(WorldBuilderService.setResonanceNodesActive, false)
		pcall(SalvageService.resetSynergyOverdrive)
		pcall(SalvageService.resetEndgameCoreBonus)
		pcall(TitanBossAttackService.resetEndgameAttackState)
		pcall(BossRushService.resetBossRushState)
		pcall(FinisherChainService.resetFinisherChainState)
		pcall(FlashDealService.resetFlashDealState)
		pcall(MutationMasteryService.resetMutationMasteryState)
		pcall(WeatherService.resetWeatherSynergyState)
		if type(setSteamManifoldState) == "function" then
			pcall(setSteamManifoldState, "Idle")
		end
		if type(setCapacitorState) == "function" then
			pcall(setCapacitorState, "Ready")
		end
		if type(setFloodlight) == "function" then
			pcall(setFloodlight, "Idle")
		end
		if type(setHazardSirensActive) == "function" then
			pcall(setHazardSirensActive, "Idle")
		end
		if type(setShieldGenState) == "function" then
			for genIdx = 1, 3 do
				pcall(setShieldGenState, genIdx, false)
			end
		end
		if type(updatePylons) == "function" then
			pcall(updatePylons, "ARENA STANDBY", "SYSTEMS NOMINAL", Color3.fromRGB(0, 235, 255))
		end
	end

	local ok, err = pcall(function()
		assert(
			type(SalvageService.extendAerialWindow) == "function",
			"SalvageService.extendAerialWindow fehlt"
		)
		assert(
			type(OverloadPhaseService.setForcedOverload) == "function",
			"OverloadPhaseService.setForcedOverload fehlt"
		)
		assert(
			type(OverloadPhaseService.isActive) == "function",
			"OverloadPhaseService.isActive fehlt"
		)
		assert(
			type(WorldBuilderService.setResonanceNodesActive) == "function",
			"WorldBuilderService.setResonanceNodesActive fehlt"
		)
		assert(
			type(setFloodlight) == "function",
			"WorldBuilderService.setArenaFloodlightMode fehlt"
		)
		assert(
			type(updatePylons) == "function",
			"WorldBuilderService.updateArenaStatusPylons fehlt"
		)
		assert(
			type(setCapacitorState) == "function",
			"WorldBuilderService.setRailgunCapacitorState fehlt"
		)
		assert(
			type(triggerPodPulse) == "function",
			"WorldBuilderService.triggerCoreExtractionPodPulse fehlt"
		)
		assert(
			type(setShieldGenState) == "function",
			"WorldBuilderService.setShieldGeneratorState fehlt"
		)
		assert(
			type(setHazardSirensActive) == "function",
			"WorldBuilderService.setHazardSirensActive fehlt"
		)
		assert(
			type(setSteamManifoldState) == "function",
			"WorldBuilderService.setSteamManifoldState fehlt"
		)
		assert(
			type(SalvageService.isSynergyOverdriveActive) == "function",
			"SalvageService.isSynergyOverdriveActive fehlt"
		)
		assert(
			type(SalvageService.triggerSynergyOverdrive) == "function",
			"SalvageService.triggerSynergyOverdrive fehlt"
		)

		-- Schritt 0: Workspace-Präsenzcheck (Overhaul 33 / 35 / 36 Props)
		assert(
			workspace:FindFirstChild("DockBridgeSpan_1", true) ~= nil,
			"Workspace.DockBridgeSpan_1 fehlt"
		)
		assert(
			workspace:FindFirstChild("OverheadCableGantry_1", true) ~= nil,
			"Workspace.OverheadCableGantry_1 fehlt"
		)
		local telemetryConsole = workspace:FindFirstChild("ArenaTelemetryConsole", true)
		assert(telemetryConsole ~= nil, "Workspace.ArenaTelemetryConsole fehlt")
		local telemetryGui = telemetryConsole:FindFirstChild("TelemetryConsoleGui", true)
		assert(
			telemetryGui ~= nil
				and telemetryGui:IsA("SurfaceGui")
				and telemetryGui.LightInfluence == 0,
			"TelemetryConsoleGui fehlt oder LightInfluence ~= 0"
		)
		assert(
			workspace:FindFirstChild("PitRailgunCapacitorBank_West", true) ~= nil,
			"Workspace.PitRailgunCapacitorBank_West fehlt"
		)
		assert(
			workspace:FindFirstChild("PitRailgunCapacitorBank_East", true) ~= nil,
			"Workspace.PitRailgunCapacitorBank_East fehlt"
		)
		assert(
			workspace:FindFirstChild("TelemetryHoloProjector", true) ~= nil,
			"Workspace.TelemetryHoloProjector fehlt"
		)
		assert(
			workspace:FindFirstChild("DockRepairGantry", true) ~= nil,
			"Workspace.DockRepairGantry fehlt"
		)

		-- Schritt 0b: Overhaul 37 Workspace-Präsenzcheck
		assert(
			workspace:FindFirstChild("TitanCoreExtractionPod_1", true) ~= nil,
			"Workspace.TitanCoreExtractionPod_1 fehlt"
		)
		for i = 1, 4 do
			assert(
				workspace:FindFirstChild("PitAerialRingPylon_" .. tostring(i), true) ~= nil,
				"Workspace.PitAerialRingPylon_" .. tostring(i) .. " fehlt"
			)
		end
		local bazaarTerminal = workspace:FindFirstChild("BazaarContractTerminal", true)
		assert(bazaarTerminal ~= nil, "Workspace.BazaarContractTerminal fehlt")
		local contractGui = bazaarTerminal:FindFirstChild("ContractTerminalGui", true)
		assert(
			contractGui ~= nil and contractGui:IsA("SurfaceGui") and contractGui.LightInfluence == 0,
			"ContractTerminalGui fehlt oder LightInfluence ~= 0"
		)
		local contractPrompt = bazaarTerminal:FindFirstChild("ContractTerminalPrompt", true)
		assert(
			contractPrompt ~= nil and contractPrompt:IsA("ProximityPrompt"),
			"ContractTerminalPrompt fehlt"
		)
		triggerPodPulse(1)

		-- Schritt 0c: Overhaul 38 Workspace-Präsenzcheck & API-Probe
		for i = 1, 3 do
			assert(
				workspace:FindFirstChild("TitanOverloadShieldGen_" .. tostring(i), true) ~= nil,
				"Workspace.TitanOverloadShieldGen_" .. tostring(i) .. " fehlt"
			)
		end
		for i = 1, 4 do
			assert(
				workspace:FindFirstChild("PitHazardSirenBeacon_" .. tostring(i), true) ~= nil,
				"Workspace.PitHazardSirenBeacon_" .. tostring(i) .. " fehlt"
			)
		end
		assert(
			workspace:FindFirstChild("DockUpgradeWorkbench", true) ~= nil,
			"Workspace.DockUpgradeWorkbench fehlt"
		)
		setShieldGenState(1, true)
		setShieldGenState(1, false)
		setHazardSirensActive("Overload")
		setHazardSirensActive("Critical")
		setHazardSirensActive("Idle")

		-- Schritt 0d: Overhaul 39 Workspace-Präsenzcheck & Synergy-Overdrive-Probe
		for i = 1, 4 do
			assert(
				workspace:FindFirstChild("PitSteamPipeManifold_" .. tostring(i), true) ~= nil,
				"Workspace.PitSteamPipeManifold_" .. tostring(i) .. " fehlt"
			)
		end
		assert(
			workspace:FindFirstChild("BazaarHoloLeaderboard", true) ~= nil,
			"Workspace.BazaarHoloLeaderboard fehlt"
		)
		assert(
			workspace:FindFirstChild("TitanDebrisCrusher", true) ~= nil,
			"Workspace.TitanDebrisCrusher fehlt"
		)
		setSteamManifoldState("Overdrive")
		assert(
			SalvageService.triggerSynergyOverdrive("O39 Smoke Probe") == true,
			"triggerSynergyOverdrive fehlgeschlagen"
		)
		assert(
			SalvageService.isSynergyOverdriveActive() == true,
			"isSynergyOverdriveActive() ~= true"
		)
		SalvageService.resetSynergyOverdrive()
		setSteamManifoldState("Idle")
		assert(
			SalvageService.isSynergyOverdriveActive() == false,
			"isSynergyOverdriveActive() nach Reset ~= false"
		)

		-- Schritt 0e: Overhaul 40 Workspace-Präsenzcheck & Drone-Pad-API-Probe
		for i = 1, 2 do
			assert(
				workspace:FindFirstChild("TitanCoolingTower_" .. tostring(i), true) ~= nil,
				"Workspace.TitanCoolingTower_" .. tostring(i) .. " fehlt"
			)
		end
		assert(
			workspace:FindFirstChild("DockDroneLandingPad_1", true) ~= nil
				or workspace:FindFirstChild("DockDroneLandingPad", true) ~= nil,
			"Workspace.DockDroneLandingPad fehlt"
		)
		for i = 1, 4 do
			assert(
				workspace:FindFirstChild("PitEmergencyCatwalkGate_" .. tostring(i), true) ~= nil,
				"Workspace.PitEmergencyCatwalkGate_" .. tostring(i) .. " fehlt"
			)
		end
		assert(
			workspace:FindFirstChild("ScrapTitanMonumentStatue", true) ~= nil,
			"Workspace.ScrapTitanMonumentStatue fehlt"
		)
		local getDronePads = (WorldBuilderService :: any).getDroneLandingPadPositions
		assert(
			type(getDronePads) == "function",
			"WorldBuilderService.getDroneLandingPadPositions fehlt"
		)
		local dronePads = getDronePads()
		assert(
			type(dronePads) == "table" and #dronePads >= 1 and typeof(dronePads[1]) == "Vector3",
			"getDroneLandingPadPositions() ungültig"
		)

		-- Schritt 0f: Overhaul 41 Tier 4-5 Endgame Titans & Core-Expose-Bonus (0 DataStore-Writes)
		local mk1 = TitanConfig.TITAN_CLASSES.MK1_RostKrake
		local mk2 = TitanConfig.TITAN_CLASSES.MK2_UhrwerkEngel
		local mk3 = TitanConfig.TITAN_CLASSES.MK3_AbyssalColossus
		local mk4 = TitanConfig.TITAN_CLASSES.MK4_AbyssalJuggernaut
		local mk5 = TitanConfig.TITAN_CLASSES.MK5_SolarBehemoth
		assert(mk1 ~= nil and mk1.tier == 1, "TitanConfig MK1_RostKrake tier ~= 1")
		assert(mk2 ~= nil and mk2.tier == 2, "TitanConfig MK2_UhrwerkEngel tier ~= 2")
		assert(mk3 ~= nil and mk3.tier == 3, "TitanConfig MK3_AbyssalColossus tier ~= 3")
		assert(
			mk4 ~= nil and mk4.tier == 4,
			"TitanConfig MK4_AbyssalJuggernaut fehlt oder tier ~= 4"
		)
		assert(mk4.rarityLabel == "LEGENDÄR (TIER IV)", "MK4 rarityLabel ungültig")
		assert(mk4.accentColor == Color3.fromRGB(195, 75, 255), "MK4 accentColor ungültig")
		assert(mk4.cashMultiplier > mk3.cashMultiplier, "MK4 cashMultiplier <= MK3")
		assert(mk5 ~= nil and mk5.tier == 5, "TitanConfig MK5_SolarBehemoth fehlt oder tier ~= 5")
		assert(mk5.rarityLabel == "MYTHISCH (TIER V)", "MK5 rarityLabel ungültig")
		assert(mk5.accentColor == Color3.fromRGB(255, 206, 78), "MK5 accentColor ungültig")
		assert(mk5.cashMultiplier > mk4.cashMultiplier, "MK5 cashMultiplier <= MK4")

		local endgameTierAttr = Workspace:GetAttribute("TitanEndgameTier")
		assert(
			typeof(endgameTierAttr) == "number" and (endgameTierAttr :: number) >= 1,
			"Workspace.TitanEndgameTier fehlt"
		)

		SalvageService.resetEndgameCoreBonus()
		assert(SalvageService.getEndgameCoreBonusPercent() == 0, "EndgameCoreBonus nach Reset ~= 0")
		assert(
			SalvageService.recordEndgameWeakpointDestroyed(3) == 0,
			"Tier 3 darf keinen Endgame-Bonus geben"
		)
		assert(
			SalvageService.recordEndgameWeakpointDestroyed(4) == 15,
			"Tier 4 Weakpoint #1 ~= 15%"
		)
		assert(
			SalvageService.recordEndgameWeakpointDestroyed(4) == 30,
			"Tier 4 Weakpoint #2 ~= 30%"
		)
		assert(
			SalvageService.recordEndgameWeakpointDestroyed(5) == 45,
			"Tier 5 Weakpoint #3 ~= 45%"
		)
		assert(
			SalvageService.recordEndgameWeakpointDestroyed(5) == 45,
			"Endgame-Bonus Cap +45% überschritten"
		)
		assert(
			math.abs(SalvageService.getEndgameCoreBonusMultiplier() - 1.45) < 0.001,
			"EndgameCoreBonusMultiplier ~= 1.45"
		)
		assert(
			Workspace:GetAttribute("TitanEndgameCoreBonusPct") == 45,
			"Workspace.TitanEndgameCoreBonusPct ~= 45"
		)
		SalvageService.resetEndgameCoreBonus()
		assert(
			SalvageService.getEndgameCoreBonusPercent() == 0,
			"EndgameCoreBonus nach finalem Reset ~= 0"
		)

		-- Schritt 0g: Overhaul 42 Monument Prestige Pedestal & Server Milestone Buff (0 DataStore-Writes)
		for pedIdx = 1, 2 do
			local ped =
				workspace:FindFirstChild("BazaarPrestigePedestal_" .. tostring(pedIdx), true)
			assert(ped ~= nil, "Workspace.BazaarPrestigePedestal_" .. tostring(pedIdx) .. " fehlt")
			local prestigeGui = ped:FindFirstChild("MonumentPrestigeGui", true)
			assert(
				prestigeGui ~= nil
					and prestigeGui:IsA("SurfaceGui")
					and prestigeGui.LightInfluence == 0,
				"MonumentPrestigeGui fehlt oder LightInfluence ~= 0 auf Pedestal "
					.. tostring(pedIdx)
			)
		end
		local monumentPrompt = workspace:FindFirstChild("MonumentPrestigePrompt", true)
		assert(
			monumentPrompt ~= nil and monumentPrompt:IsA("ProximityPrompt"),
			"MonumentPrestigePrompt fehlt"
		)
		local updateMonumentDisplay = (WorldBuilderService :: any).updateMonumentPrestigeDisplay
		assert(
			type(updateMonumentDisplay) == "function",
			"WorldBuilderService.updateMonumentPrestigeDisplay fehlt"
		)
		updateMonumentDisplay(3, true, 45)
		assert(
			SalvageService.triggerMonumentPrestigeBuff("O42 Smoke Probe") == true,
			"triggerMonumentPrestigeBuff fehlgeschlagen"
		)
		assert(SalvageService.isMonumentBuffActive() == true, "isMonumentBuffActive() ~= true")
		local buffUntilAttr = Workspace:GetAttribute("MonumentBuffUntil")
		assert(
			typeof(buffUntilAttr) == "number" and (buffUntilAttr :: number) > 0,
			"Workspace.MonumentBuffUntil ~= > 0"
		)
		SalvageService.resetMonumentPrestigeBuff()
		assert(
			SalvageService.isMonumentBuffActive() == false,
			"isMonumentBuffActive() nach Reset ~= false"
		)
		assert(
			Workspace:GetAttribute("MonumentBuffUntil") == 0,
			"Workspace.MonumentBuffUntil nach Reset ~= 0"
		)

		-- Schritt 0h: Overhaul 43 Magnetic Arc Coils, Conveyor Chutes & Bazaar Neon Sign Banners (0 DataStore-Writes)
		for coilIdx = 1, 4 do
			assert(
				workspace:FindFirstChild("PitMagneticArcCoil_" .. tostring(coilIdx), true) ~= nil,
				"Workspace.PitMagneticArcCoil_" .. tostring(coilIdx) .. " fehlt"
			)
		end
		assert(
			workspace:FindFirstChild("DockScrapConveyorChute_1", true) ~= nil,
			"Workspace.DockScrapConveyorChute_1 fehlt"
		)
		for bannerIdx = 1, 2 do
			assert(
				workspace:FindFirstChild("BazaarNeonSignBanner_" .. tostring(bannerIdx), true)
					~= nil,
				"Workspace.BazaarNeonSignBanner_" .. tostring(bannerIdx) .. " fehlt"
			)
		end
		local setArcCoilsState = (WorldBuilderService :: any).setMagneticArcCoilsState
		assert(
			type(setArcCoilsState) == "function",
			"WorldBuilderService.setMagneticArcCoilsState fehlt"
		)
		setArcCoilsState("Charging")
		setArcCoilsState("Surge")
		setArcCoilsState("Idle")

		-- Schritt 0i: Overhaul 44 Sky Crane Landmarks, Emergency Jump Pads, Master Control Arch & 90-Asset Apex Trophy Core (0 DataStore-Writes)
		for craneIdx = 1, 2 do
			assert(
				workspace:FindFirstChild("ArenaSkyCraneBoom_" .. tostring(craneIdx), true) ~= nil,
				"Workspace.ArenaSkyCraneBoom_" .. tostring(craneIdx) .. " fehlt"
			)
		end
		for padIdx = 1, 4 do
			assert(
				workspace:FindFirstChild("PitEmergencyJumpPad_" .. tostring(padIdx), true) ~= nil,
				"Workspace.PitEmergencyJumpPad_" .. tostring(padIdx) .. " fehlt"
			)
		end
		assert(
			workspace:FindFirstChild("HubMasterControlArch", true) ~= nil,
			"Workspace.HubMasterControlArch fehlt"
		)
		local apexTrophy = workspace:FindFirstChild("ScrapTitanApexTrophyCore", true)
		assert(apexTrophy ~= nil, "Workspace.ScrapTitanApexTrophyCore fehlt")
		assert(
			apexTrophy:FindFirstChildWhichIsA("PointLight", true) ~= nil,
			"ScrapTitanApexTrophyCore PointLight fehlt"
		)

		-- Schritt 0j: Overhaul 45 Endgame Counter-Nodes & Boss Attack Counter-Strike (0 DataStore-Writes)
		for nodeIdx = 1, 4 do
			local counterNode =
				workspace:FindFirstChild("PitEndgameCounterNode_" .. tostring(nodeIdx), true)
			assert(
				counterNode ~= nil,
				"Workspace.PitEndgameCounterNode_" .. tostring(nodeIdx) .. " fehlt"
			)
			local counterGui = counterNode:FindFirstChild("CounterNodeGui", true)
			assert(
				counterGui ~= nil
					and counterGui:IsA("SurfaceGui")
					and counterGui.LightInfluence == 0,
				"CounterNodeGui fehlt oder LightInfluence ~= 0 auf PitEndgameCounterNode_"
					.. tostring(nodeIdx)
			)
		end
		TitanBossAttackService.triggerEndgameAttackForTest("VoidPull")
		assert(
			Workspace:GetAttribute("EndgameAttackKind") == "VoidPull",
			"Workspace.EndgameAttackKind ~= VoidPull"
		)
		TitanBossAttackService.triggerCounterDisrupt(player)
		local counterUntilAttr = Workspace:GetAttribute("EndgameAttackCounterUntil")
		assert(
			typeof(counterUntilAttr) == "number" and (counterUntilAttr :: number) > os.clock(),
			"Workspace.EndgameAttackCounterUntil <= os.clock()"
		)
		TitanBossAttackService.resetEndgameAttackState()
		assert(
			Workspace:GetAttribute("EndgameAttackKind") == "",
			"Workspace.EndgameAttackKind nach Reset ~= ''"
		)
		assert(
			Workspace:GetAttribute("EndgameAttackCounterUntil") == 0,
			"Workspace.EndgameAttackCounterUntil nach Reset ~= 0"
		)

		-- Schritt 0k: Overhaul 46 Boss-Rush Event, Prestige Season Terminal & Arena Portal Landmarks (0 DataStore-Writes)
		local prestigeTerm = workspace:FindFirstChild("BazaarPrestigeSeasonTerminal", true)
		assert(prestigeTerm ~= nil, "Workspace.BazaarPrestigeSeasonTerminal fehlt")
		local prestigeGui = prestigeTerm:FindFirstChild("PrestigeSeasonGui", true)
		assert(
			prestigeGui ~= nil and prestigeGui:IsA("SurfaceGui") and prestigeGui.LightInfluence == 0,
			"PrestigeSeasonGui fehlt oder LightInfluence ~= 0"
		)
		assert(
			workspace:FindFirstChild("PitBossRushBeacon_1", true) ~= nil,
			"Workspace.PitBossRushBeacon_1 fehlt"
		)
		assert(
			workspace:FindFirstChild("PitBossRushBeacon_2", true) ~= nil,
			"Workspace.PitBossRushBeacon_2 fehlt"
		)
		assert(
			workspace:FindFirstChild("ApexBossRushGate", true) ~= nil,
			"Workspace.ApexBossRushGate fehlt"
		)
		BossRushService.triggerBossRushForTest()
		assert(
			Workspace:GetAttribute("BossRushState") == "Active",
			"Workspace.BossRushState ~= Active"
		)
		assert(Workspace:GetAttribute("BossRushStage") == 1, "Workspace.BossRushStage ~= 1")
		BossRushService.advanceBossRushStageForTest()
		assert(Workspace:GetAttribute("BossRushStage") == 2, "Workspace.BossRushStage ~= 2")
		BossRushService.resetBossRushState()
		assert(
			Workspace:GetAttribute("BossRushState") == "Idle",
			"Workspace.BossRushState nach Reset ~= Idle"
		)
		assert(
			Workspace:GetAttribute("BossRushStage") == 0,
			"Workspace.BossRushStage nach Reset ~= 0"
		)

		-- Schritt 0l: Overhaul 47 AssetRegistry-Integrität (96 Keys, 0 verbotene Asset-IDs) & Landmark/SurfaceGui-Audit
		local forbiddenScheme = "rbx" .. "assetid://"
		local assetCount = 0
		for key, val in pairs(AssetRegistry.NAMES) do
			assetCount += 1
			assert(
				type(val) == "string" and #val > 0,
				string.format("AssetRegistry.NAMES.%s ist kein nicht-leerer String", tostring(key))
			)
			assert(
				string.find(val, forbiddenScheme, 1, true) == nil,
				string.format(
					"AssetRegistry.NAMES.%s enthält verbotenes Asset-Schema",
					tostring(key)
				)
			)
		end
		assert(
			assetCount >= 96,
			string.format("AssetRegistry.NAMES Count < 96 (ist %d)", assetCount)
		)

		local requiredLandmarks = {
			"DockBridgeSpan_1",
			"ArenaTelemetryConsole",
			"BazaarContractTerminal",
			"BazaarPrestigePedestal_1",
			"PitEndgameCounterNode_1",
			"BazaarPrestigeSeasonTerminal",
			"PitBossRushBeacon_1",
			"ApexBossRushGate",
			"ScrapTitanApexTrophyCore",
		}
		for _, landmarkName in ipairs(requiredLandmarks) do
			assert(
				Workspace:FindFirstChild(landmarkName, true) ~= nil,
				string.format("Workspace.%s fehlt", landmarkName)
			)
		end

		local surfaceGuiLandmarks = {
			"ArenaTelemetryConsole",
			"BazaarContractTerminal",
			"PitEndgameCounterNode_1",
			"BazaarPrestigeSeasonTerminal",
		}
		for _, landmarkName in ipairs(surfaceGuiLandmarks) do
			local landmark = Workspace:FindFirstChild(landmarkName, true)
			assert(
				landmark ~= nil,
				string.format("Workspace.%s fehlt für SurfaceGui-Check", landmarkName)
			)
			local foundGui = false
			for _, desc in ipairs(landmark:GetDescendants()) do
				if desc:IsA("SurfaceGui") then
					foundGui = true
					assert(
						desc.LightInfluence == 0,
						string.format("%s.%s.LightInfluence ~= 0", landmarkName, desc.Name)
					)
				end
			end
			assert(foundGui, string.format("%s hat keine SurfaceGui", landmarkName))
		end

		-- Schritt 0m: Overhaul 48 PBR MaterialVariants & BaseMaterial-Overrides prüfen
		local requiredPbrVariants = {
			"ScrapGunmetal",
			"ScrapRustedPlate",
			"ScrapHazardStripes",
			"ScrapIndustrialGrate",
		}
		for _, variantName in ipairs(requiredPbrVariants) do
			local variant = MaterialService:FindFirstChild(variantName)
			assert(
				variant ~= nil and variant:IsA("MaterialVariant"),
				string.format("MaterialService.%s fehlt oder ist kein MaterialVariant", variantName)
			)
			-- O73-Fund: Script-Kontext darf MaterialVariant-Maps nicht lesen (Capability Plugin).
			-- Dann nur Existenz pruefen; die Map-Inhalte prueft Lune-Check (Asphalt-Whitelist).
			local canReadMaps = pcall(function()
				return variant.ColorMap
			end)
			if not canReadMaps then
				continue
			end
			assert(
				type(variant.ColorMap) == "string" and #variant.ColorMap > 0,
				string.format("%s.ColorMap ist leer", variantName)
			)
			assert(
				type(variant.MetalnessMap) == "string" and #variant.MetalnessMap > 0,
				string.format("%s.MetalnessMap ist leer", variantName)
			)
			assert(
				type(variant.NormalMap) == "string" and #variant.NormalMap > 0,
				string.format("%s.NormalMap ist leer", variantName)
			)
			assert(
				type(variant.RoughnessMap) == "string" and #variant.RoughnessMap > 0,
				string.format("%s.RoughnessMap ist leer", variantName)
			)
		end

		local expectedOverrides: { { material: Enum.Material, variantName: string } } = {
			{ material = Enum.Material.Metal, variantName = "ScrapGunmetal" },
			{ material = Enum.Material.CorrodedMetal, variantName = "ScrapRustedPlate" },
			{ material = Enum.Material.DiamondPlate, variantName = "ScrapHazardStripes" },
		}
		for _, spec in ipairs(expectedOverrides) do
			local actualOverride = MaterialService:GetBaseMaterialOverride(spec.material)
			assert(
				actualOverride == spec.variantName,
				string.format(
					"MaterialService BaseMaterialOverride(%s) ~= %s (ist %s)",
					spec.material.Name,
					spec.variantName,
					tostring(actualOverride)
				)
			)
		end

		-- Schritt 0n: Overhaul 49 Milestone 100 AssetRegistry, AsphaltAudioAssets & ScrapTitanCenturyCore prüfen
		local forbiddenSchemeO49 = "rbx" .. "assetid://"
		local o49AssetCount = 0
		for key, val in pairs(AssetRegistry.NAMES) do
			o49AssetCount += 1
			assert(
				type(val) == "string" and #val > 0,
				string.format(
					"O49 AssetRegistry.NAMES.%s ist kein nicht-leerer String",
					tostring(key)
				)
			)
			assert(
				string.find(val, forbiddenSchemeO49, 1, true) == nil,
				string.format(
					"O49 AssetRegistry.NAMES.%s enthält verbotenes Asset-Schema",
					tostring(key)
				)
			)
		end
		assert(
			o49AssetCount >= 100,
			string.format("O49 AssetRegistry.NAMES Count < 100 (ist %d)", o49AssetCount)
		)

		local voidPullSound =
			AsphaltAudioAssets.resolveSoundId("VoidPull", "rbxasset://sounds/bass.wav")
		assert(
			type(voidPullSound) == "string" and #voidPullSound > 0,
			"AsphaltAudioAssets.resolveSoundId('VoidPull', ...) liefert keinen nicht-leeren String"
		)

		local centuryCore = Workspace:FindFirstChild("ScrapTitanCenturyCore", true)
		assert(
			centuryCore ~= nil and centuryCore:IsA("Model"),
			"Workspace.ScrapTitanCenturyCore fehlt oder ist kein Model"
		)
		local centuryGui = centuryCore:FindFirstChild("CenturyCoreGui", true)
		assert(
			centuryGui ~= nil and centuryGui:IsA("SurfaceGui") and centuryGui.LightInfluence == 0,
			"ScrapTitanCenturyCore.CenturyCoreGui fehlt oder LightInfluence ~= 0"
		)
		local centuryLight = centuryCore:FindFirstChildWhichIsA("PointLight", true)
		assert(centuryLight ~= nil, "ScrapTitanCenturyCore hat kein PointLight")

		-- Schritt 0o: Overhaul 50 PitChainResonancePylon_1..2 & FinisherChainService prüfen
		for pylonIdx = 1, 2 do
			local pylonName = "PitChainResonancePylon_" .. tostring(pylonIdx)
			local pylonModel = Workspace:FindFirstChild(pylonName, true)
			assert(
				pylonModel ~= nil and pylonModel:IsA("Model"),
				string.format("Workspace.%s fehlt oder ist kein Model", pylonName)
			)
			local pylonGui = pylonModel:FindFirstChild("ChainPylonGui", true)
			assert(
				pylonGui ~= nil and pylonGui:IsA("SurfaceGui") and pylonGui.LightInfluence == 0,
				string.format("%s.ChainPylonGui fehlt oder LightInfluence ~= 0", pylonName)
			)
		end

		FinisherChainService.resetFinisherChainState()
		for _ = 1, 5 do
			FinisherChainService.registerChainHitForTest(player)
		end
		assert(
			Workspace:GetAttribute("FinisherChainCount") == 5,
			string.format(
				"FinisherChainCount nach 5 Hits ~= 5 (ist %s)",
				tostring(Workspace:GetAttribute("FinisherChainCount"))
			)
		)
		local chainMultAttr = Workspace:GetAttribute("FinisherChainMult")
		local chainMultNum = if type(chainMultAttr) == "number" then chainMultAttr else 0
		assert(
			chainMultNum >= 1.39,
			string.format("FinisherChainMult nach 5 Hits < 1.39 (ist %s)", tostring(chainMultAttr))
		)

		FinisherChainService.resetFinisherChainState()
		assert(
			Workspace:GetAttribute("FinisherChainCount") == 0,
			string.format(
				"FinisherChainCount nach Reset ~= 0 (ist %s)",
				tostring(Workspace:GetAttribute("FinisherChainCount"))
			)
		)
		assert(
			Workspace:GetAttribute("FinisherChainMult") == 1.0,
			string.format(
				"FinisherChainMult nach Reset ~= 1.0 (ist %s)",
				tostring(Workspace:GetAttribute("FinisherChainMult"))
			)
		)

		-- Schritt 0p: Overhaul 51 BazaarFlashDealKiosk & FlashDealService prüfen
		local flashKiosk = Workspace:FindFirstChild("BazaarFlashDealKiosk", true)
		assert(
			flashKiosk ~= nil and flashKiosk:IsA("Model"),
			"Workspace.BazaarFlashDealKiosk fehlt oder ist kein Model"
		)
		local flashGui = flashKiosk:FindFirstChild("FlashDealGui", true)
		assert(
			flashGui ~= nil and flashGui:IsA("SurfaceGui") and flashGui.LightInfluence == 0,
			"BazaarFlashDealKiosk.FlashDealGui fehlt oder LightInfluence ~= 0"
		)

		FlashDealService.rotateFlashDealForTest()
		local dealTitle = Workspace:GetAttribute("FlashDealTitle")
		assert(
			type(dealTitle) == "string" and dealTitle ~= "",
			string.format("FlashDealTitle nach Rotation leer (ist %s)", tostring(dealTitle))
		)
		local dealUntilAttr = Workspace:GetAttribute("FlashDealUntil")
		local dealUntilNum = if type(dealUntilAttr) == "number" then dealUntilAttr else 0
		assert(
			dealUntilNum > os.clock(),
			string.format("FlashDealUntil <= os.clock() (ist %s)", tostring(dealUntilAttr))
		)

		FlashDealService.resetFlashDealState()

		-- Schritt 0q: Overhaul 52 6 PBR-MaterialVariants, PitWeatherSensorArray_1..2 & WeatherService-Synergy prüfen
		local expectedVariants = {
			"ScrapGunmetal",
			"ScrapRustedPlate",
			"ScrapHazardStripes",
			"ScrapIndustrialGrate",
			"ScrapCarbonAlloy",
			"ScrapMoltenSlag",
		}
		for _, variantName in ipairs(expectedVariants) do
			local variant = MaterialService:FindFirstChild(variantName)
			assert(
				variant ~= nil and variant:IsA("MaterialVariant"),
				string.format("MaterialService.%s fehlt oder ist kein MaterialVariant", variantName)
			)
		end

		for sensorIdx = 1, 2 do
			local sensorName = "PitWeatherSensorArray_" .. tostring(sensorIdx)
			local sensorModel = Workspace:FindFirstChild(sensorName, true)
			assert(
				sensorModel ~= nil and sensorModel:IsA("Model"),
				string.format("Workspace.%s fehlt oder ist kein Model", sensorName)
			)
			local sensorGui = sensorModel:FindFirstChild("WeatherSensorGui", true)
			assert(
				sensorGui ~= nil and sensorGui:IsA("SurfaceGui") and sensorGui.LightInfluence == 0,
				string.format("%s.WeatherSensorGui fehlt oder LightInfluence ~= 0", sensorName)
			)
		end

		WeatherService.setWeatherSynergyForTest("IonStorm")
		local weatherDmgAttr = Workspace:GetAttribute("WeatherDamageMult")
		local weatherDmgNum = if type(weatherDmgAttr) == "number" then weatherDmgAttr else 0
		assert(
			weatherDmgNum >= 1.15,
			string.format(
				"WeatherDamageMult nach IonStorm < 1.15 (ist %s)",
				tostring(weatherDmgAttr)
			)
		)

		WeatherService.resetWeatherSynergyState()
		assert(
			Workspace:GetAttribute("WeatherDamageMult") == 1.0,
			string.format(
				"WeatherDamageMult nach Reset ~= 1.0 (ist %s)",
				tostring(Workspace:GetAttribute("WeatherDamageMult"))
			)
		)

		-- Schritt 0r: Overhaul 53 BazaarMutationCodexWall & MutationMasteryService prüfen
		local codexWall = Workspace:FindFirstChild("BazaarMutationCodexWall", true)
		assert(
			codexWall ~= nil and codexWall:IsA("Model"),
			"Workspace.BazaarMutationCodexWall fehlt oder ist kein Model"
		)
		local codexGui = codexWall:FindFirstChild("MutationCodexGui", true)
		assert(
			codexGui ~= nil and codexGui:IsA("SurfaceGui") and codexGui.LightInfluence == 0,
			"BazaarMutationCodexWall.MutationCodexGui fehlt oder LightInfluence ~= 0"
		)

		MutationMasteryService.recordMutationMasteryForTest("Abyssal")
		local masteryTotalAttr = Workspace:GetAttribute("MutationMasteryTotal")
		local masteryTotalNum = if type(masteryTotalAttr) == "number" then masteryTotalAttr else 0
		assert(
			masteryTotalNum >= 1,
			string.format(
				"MutationMasteryTotal nach recordMutationMasteryForTest < 1 (ist %s)",
				tostring(masteryTotalAttr)
			)
		)

		MutationMasteryService.resetMutationMasteryState()

		-- Schritt 0s: Overhaul 54 5 World Zones, Lethal Hazard Kill-Volumes & 100%% Boundary Enclosure prüfen
		assert(
			Workspace:GetAttribute("ActiveZoneCount") == 5,
			string.format(
				"Workspace.ActiveZoneCount ~= 5 (ist %s)",
				tostring(Workspace:GetAttribute("ActiveZoneCount"))
			)
		)
		local zonesFolder = Workspace:FindFirstChild("ScrapTitanZones")
		assert(
			zonesFolder ~= nil and zonesFolder:IsA("Folder"),
			"Workspace.ScrapTitanZones fehlt oder ist kein Folder"
		)

		local zoneVolumes = CollectionService:GetTagged("WorldZoneVolume")
		local foundZoneIds: { [string]: boolean } = {}
		for _, vol in ipairs(zoneVolumes) do
			local zId = vol:GetAttribute("ZoneId")
			if type(zId) == "string" then
				foundZoneIds[zId] = true
			end
		end
		for _, expectedZone in ipairs({
			"SalvageCitadel",
			"RustCanyon",
			"MoltenFoundry",
			"ReactorCore",
			"AbyssalGraveyard",
		}) do
			assert(
				foundZoneIds[expectedZone] == true,
				string.format("WorldZoneVolume '%s' fehlt", expectedZone)
			)
		end

		local lavaCount, voltageCount = WorldHazardBoundaryService.getCachedHazardCounts()
		assert(lavaCount >= 1, string.format("LethalLava cached count < 1 (ist %d)", lavaCount))
		assert(
			voltageCount >= 1,
			string.format("LethalVoltage cached count < 1 (ist %d)", voltageCount)
		)
		assert(
			WorldHazardBoundaryService.isPositionInPitLavaTrench(Vector3.new(135, -3, 0)) == true,
			"Pit Lava Trench Check bei (135, -3, 0) ~= true"
		)
		assert(
			WorldHazardBoundaryService.isPositionInPitLavaTrench(Vector3.new(0, 5, 0)) == false,
			"Pit Lava Trench Check bei (0, 5, 0) ~= false"
		)

		assert(
			WorldHazardBoundaryService.isBoundaryActive() == true,
			"WorldHazardBoundaryService.isBoundaryActive() ~= true"
		)
		assert(
			Workspace:GetAttribute("MapBoundaryActive") == true,
			"Workspace.MapBoundaryActive ~= true"
		)
		assert(#CollectionService:GetTagged("MapBoundaryWall") >= 4, "MapBoundaryWall Tags < 4")
		assert(Remotes.get("HazardDeathFx") ~= nil, "Remotes.HazardDeathFx fehlt")

		-- Schritt 1: Aerial-Fenster-Verlängerung
		SalvageService.extendAerialWindow(player, 2.2, "BoosterRing")

		-- Schritt 2: Erzwungene Overload-Phase + Aktiv-Assertion + Pylon-Telemetrie
		OverloadPhaseService.setForcedOverload(true)
		assert(OverloadPhaseService.isActive() == true, "OverloadPhaseService.isActive() ~= true")
		assert(
			Workspace:GetAttribute("MagneticSurgeState") == "Charging",
			"Workspace.MagneticSurgeState bei Overload-Start ~= Charging"
		)
		updatePylons("OVERLOAD PHASE", "SMOKE TEST ACTIVE", Color3.fromRGB(255, 110, 45))
		setCapacitorState("Charging", "West")

		-- Schritt 3: Stagger-Floodlight + Resonance-Nodes + Railgun-Overcharge aktivieren
		setFloodlight("Stagger")
		WorldBuilderService.setResonanceNodesActive(true)
		setCapacitorState("Overcharged")
		updatePylons("RESONANCE STAGGER", "TITAN EXPOSED", Color3.fromRGB(0, 235, 255))

		-- Schritt 4: Execution-Floodlight + Pylon-Telemetrie + kurzer Tick
		setFloodlight("Execution")
		updatePylons("STAGGER EXECUTION", "CRITICAL WINDOW", Color3.fromRGB(255, 65, 95))
		task.wait(0.15)

		-- Schritt 5: Sauberer Reset
		OverloadPhaseService.setForcedOverload(false)
		assert(
			OverloadPhaseService.isActive() == false,
			"OverloadPhaseService.isActive() nach Reset ~= false"
		)
		assert(
			Workspace:GetAttribute("MagneticSurgeState") == "Idle",
			"Workspace.MagneticSurgeState nach Reset ~= Idle"
		)
		setArcCoilsState("Idle")
		WorldBuilderService.setResonanceNodesActive(false)
		setCapacitorState("Ready")
		setFloodlight("Idle")
		setHazardSirensActive("Idle")
		for genIdx = 1, 3 do
			setShieldGenState(genIdx, false)
		end
		TitanBossAttackService.resetEndgameAttackState()
		BossRushService.resetBossRushState()
		pcall(FinisherChainService.resetFinisherChainState)
		pcall(FlashDealService.resetFlashDealState)
		pcall(MutationMasteryService.resetMutationMasteryState)
		pcall(WeatherService.resetWeatherSynergyState)
		updatePylons("ARENA STANDBY", "SYSTEMS NOMINAL", Color3.fromRGB(0, 235, 255))

		-- O55: ZoneGameplayService, Remotes & DockVisualProgressionService
		assert(
			ZoneGameplayService.getWreckCount() >= 12,
			"ZoneGameplayService.getWreckCount() < 12"
		)
		assert(
			ZoneGameplayService.getPortalCount() >= 3,
			"ZoneGameplayService.getPortalCount() < 3"
		)
		assert(Remotes.get("LootOrbBurst") ~= nil, "LootOrbBurst remote missing")
		assert(Remotes.get("RareDropBanner") ~= nil, "RareDropBanner remote missing")
		assert(Remotes.get("HangarUpgradeFx") ~= nil, "HangarUpgradeFx remote missing")
		local baseHangarTier = DockVisualProgressionService.getTierForPlayer(player)
		assert(
			baseHangarTier >= 1 and baseHangarTier <= 4,
			"DockVisualProgressionService.getTierForPlayer out of range"
		)
		DockVisualProgressionService.setPreviewTierForTest(player, 4)
		assert(
			DockVisualProgressionService.getTierForPlayer(player) == 4,
			"DockVisualProgressionService preview tier 4 failed"
		)
		player:SetAttribute("ForceHangarTier", nil)
		DockVisualProgressionService.refreshPlayerHangar(player)

		-- O57: Telegraphed Boss Attacks, Exo-Suit Evolution, Core Extraction & Hangar Hype
		assert(Remotes.get("BossTelegraphFx") ~= nil, "BossTelegraphFx remote missing")
		assert(
			Remotes.get("CoreExtractionCelebration") ~= nil,
			"CoreExtractionCelebration remote missing"
		)
		assert(Remotes.get("HangarHypeFx") ~= nil, "HangarHypeFx remote missing")

		TitanBossAttackService.triggerAttackForTest("AbyssalCorePulse")
		local lastTelegraph = Workspace:GetAttribute("LastBossTelegraphKind")
		assert(lastTelegraph == "AbyssalCorePulse", "LastBossTelegraphKind ~= AbyssalCorePulse")
		local bossCounterUntil = Workspace:GetAttribute("BossCounterWindowUntil")
		assert(
			type(bossCounterUntil) == "number" and bossCounterUntil > os.clock(),
			"BossCounterWindowUntil <= os.clock()"
		)
		TitanBossAttackService.resetEndgameAttackState()

		ExoVisualService.setPreviewExoTierForTest(player, 4)
		local exoTier = player:GetAttribute("ActiveExoTier")
		if type(exoTier) ~= "number" then
			exoTier = ExoVisualService.getExoTier(player)
		end
		assert(exoTier == 4, "ActiveExoTier ~= 4 after setPreviewExoTierForTest(4)")
		ExoVisualService.setPreviewExoTierForTest(player, nil)
		ExoVisualService.refreshPlayerExo(player)

		local hypeResult = DockVisualProgressionService.triggerHypeForTest(player)
		local hypeAttr = player:GetAttribute("HangarHypeCount")
		local effectiveHype = if type(hypeAttr) == "number" then hypeAttr else hypeResult
		assert(effectiveHype >= 1, "HangarHypeCount < 1 after triggerHypeForTest")

		-- O59: Boss Raid MVP, 6-Zone Fast Travel & 119+ Hydrated Assets
		assert(Remotes.get("RaidMvpBanner") ~= nil, "RaidMvpBanner remote missing")
		assert(Remotes.get("RequestFastTravel") ~= nil, "RequestFastTravel remote missing")
		assert(Remotes.get("FastTravelFx") ~= nil, "FastTravelFx remote missing")

		RaidRewardService.triggerMvpTest(player)
		assert(
			Workspace:GetAttribute("LastRaidMvpName") == player.DisplayName,
			"LastRaidMvpName mismatch after triggerMvpTest"
		)

		assert(
			ZoneFastTravelService.getDestinationCount() == 6,
			"ZoneFastTravelService.getDestinationCount() ~= 6"
		)

		local hydratedAttr = Workspace:GetAttribute("HydratedAssetCount")
		local hydratedCount = if type(hydratedAttr) == "number" then hydratedAttr else 0
		if hydratedCount < 119 then
			local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
			if assetsFolder then
				hydratedCount = #assetsFolder:GetChildren()
			end
		end
		assert(
			hydratedCount >= 119,
			string.format("HydratedAssetCount < 119 (got %d)", hydratedCount)
		)

		-- O61: Exo-Cutter Visuals, Drone Fusion, Server Overdrive & 125/125 Asset Parity
		assert(Remotes.get("CutterBeamFx") ~= nil, "CutterBeamFx remote missing")
		assert(Remotes.get("RequestDroneFusion") ~= nil, "RequestDroneFusion remote missing")
		assert(Remotes.get("DroneFusionFx") ~= nil, "DroneFusionFx remote missing")
		assert(Remotes.get("ServerOverdriveFx") ~= nil, "ServerOverdriveFx remote missing")

		ExoCutterVisualService.refreshCutter(player)
		local exoCutterTier = player:GetAttribute("ExoCutterTier")
		assert(
			type(exoCutterTier) == "number" and exoCutterTier >= 1,
			"ExoCutterTier < 1 after refreshCutter"
		)
		local pChar = player.Character
		if pChar then
			assert(
				pChar:FindFirstChild("CutterNozzleAttachment", true) ~= nil,
				"CutterNozzleAttachment missing on character"
			)
		end

		local droneTier = DroneFusionService.getTier(player)
		assert(type(droneTier) == "number" and droneTier >= 0, "DroneFusionService.getTier invalid")
		assert(
			DroneFusionService.getSalvageSpeedMult(player) >= 1.0,
			"DroneFusionService.getSalvageSpeedMult < 1.0"
		)
		assert(
			DroneFusionService.getMutationLuckBonus(player) >= 0,
			"DroneFusionService.getMutationLuckBonus < 0"
		)

		assert(
			Workspace:FindFirstChild("ServerOverdriveBeaconStation") ~= nil,
			"Workspace.ServerOverdriveBeaconStation missing"
		)
		ServerOverdriveService.activateForTest(player)
		local odUntil = Workspace:GetAttribute("ServerOverdriveUntil")
		assert(
			type(odUntil) == "number" and odUntil > os.clock(),
			"ServerOverdriveUntil <= os.clock() after activateForTest"
		)
		assert(
			Workspace:GetAttribute("ServerOverdriveActivator") == player.Name,
			"ServerOverdriveActivator ~= player.Name after activateForTest"
		)

		assert(
			AssetRegistry.NAMES.PlasmaExoCutterRig == "PlasmaExoCutterRig",
			"AssetRegistry.NAMES.PlasmaExoCutterRig missing"
		)
		assert(
			AssetRegistry.NAMES.FusionDroneCorePod == "FusionDroneCorePod",
			"AssetRegistry.NAMES.FusionDroneCorePod missing"
		)
		assert(
			AssetRegistry.NAMES.ServerOverdriveBeacon == "ServerOverdriveBeacon",
			"AssetRegistry.NAMES.ServerOverdriveBeacon missing"
		)
		assert(
			hydratedCount >= 125,
			string.format("HydratedAssetCount < 125 (got %d)", hydratedCount)
		)

		-- O63/O64: Extraction Risk, Server Bounties, Armor Shear, Squad-Link & 128/128 Asset Parity
		assert(Remotes.get("ArmorShearFx") ~= nil, "ArmorShearFx remote missing")
		assert(Remotes.get("TitanCollapseFx") ~= nil, "TitanCollapseFx remote missing")
		assert(Remotes.get("ExtractionJackpotFx") ~= nil, "ExtractionJackpotFx remote missing")
		assert(Remotes.get("ServerBountySync") ~= nil, "ServerBountySync remote missing")
		assert(Remotes.get("SquadLinkFx") ~= nil, "SquadLinkFx remote missing")

		local podsFolder = Workspace:FindFirstChild("ZoneExtractionPods")
		assert(
			podsFolder ~= nil and #podsFolder:GetChildren() >= 4,
			"Workspace.ZoneExtractionPods missing or < 4 children"
		)
		ExtractionRiskService.simulateForTest(player)

		assert(
			Workspace:FindFirstChild("ServerBountyBoardStation") ~= nil,
			"Workspace.ServerBountyBoardStation missing"
		)
		ServerBountyService.simulateForTest(player)

		assert(
			AssetRegistry.NAMES.ZoneExtractionPodRig == "ZoneExtractionPodRig",
			"AssetRegistry.NAMES.ZoneExtractionPodRig missing"
		)
		assert(
			AssetRegistry.NAMES.TitanArmorPlateDebris == "TitanArmorPlateDebris",
			"AssetRegistry.NAMES.TitanArmorPlateDebris missing"
		)
		assert(
			AssetRegistry.NAMES.ServerBountyHoloBoard == "ServerBountyHoloBoard",
			"AssetRegistry.NAMES.ServerBountyHoloBoard missing"
		)
		assert(
			hydratedCount >= 128,
			string.format("HydratedAssetCount < 128 (got %d)", hydratedCount)
		)

		-- O65: EconomyConfig Single Source of Truth, Lv.8 Upgrades & Anti-Inflation Soft-Cap (0 DataStore-Writes)
		assert(EconomyConfig.applySoftCap(1) == 1, "applySoftCap(1) ~= 1")
		assert(EconomyConfig.applySoftCap(6) == 6, "applySoftCap(6) ~= 6")
		local cappedHuge = EconomyConfig.applySoftCap(100)
		assert(cappedHuge <= 18 and cappedHuge > 6, "applySoftCap(100) out of (6, 18]")
		assert(Upgrades.getNextCost("CutterPower", 7) == 8500, "CutterPower Lv.8 cost ~= 8500")
		assert(Upgrades.getNextCost("CutterPower", 8) == nil, "CutterPower has a Lv.9")
		assert(
			EconomyConfig.simulateProgressionSnapshot().zoneCount == 6,
			"EconomyConfig zoneCount ~= 6"
		)

		-- O66: Interactive Boss Phases & Destructible Shield Nodes (0 DataStore-Writes)
		assert(BossPhaseConfig.resolvePhase(0.9).index == 1, "resolvePhase(0.9) ~= 1")
		assert(BossPhaseConfig.resolvePhase(0.5).index == 2, "resolvePhase(0.5) ~= 2")
		assert(BossPhaseConfig.resolvePhase(0.1).index == 3, "resolvePhase(0.1) ~= 3")
		assert(
			math.abs(BossPhaseConfig.computeWeakpointComboMult(5) - 1.6) < 0.001,
			"computeWeakpointComboMult(5) ~= 1.6"
		)
		assert(
			AssetRegistry.NAMES.BossShieldGeneratorNode == "BossShieldGeneratorNode",
			"AssetRegistry.NAMES.BossShieldGeneratorNode missing"
		)
		assert(
			AssetRegistry.NAMES.TitanPhaseCoreEmitter == "TitanPhaseCoreEmitter",
			"AssetRegistry.NAMES.TitanPhaseCoreEmitter missing"
		)
		assert(
			AssetRegistry.NAMES.WeakpointResonanceRelay == "WeakpointResonanceRelay",
			"AssetRegistry.NAMES.WeakpointResonanceRelay missing"
		)
		assert(
			hydratedCount >= 131,
			string.format("HydratedAssetCount < 131 (got %d)", hydratedCount)
		)
		TitanShieldService.simulateForTest()
		TitanBossAttackService.simulatePhaseTransitionForTest()

		-- O67: Weakpoint Combo Damage (0 DataStore-Writes)
		assert(SalvageService.getWeakpointComboStacks(player) >= 0, "getWeakpointComboStacks < 0")
		assert(
			math.abs(BossPhaseConfig.computeWeakpointComboMult(3) - 1.36) < 0.001,
			"computeWeakpointComboMult(3) ~= 1.36"
		)

		-- O68: Social Co-op (0 DataStore-Writes)
		assert(CoopEventConfig.computeSquadSynergyMult(1) == 1.0, "SquadSynergy(1) ~= 1.0")
		assert(CoopEventConfig.computeSquadSynergyMult(2) == 1.15, "SquadSynergy(2) ~= 1.15")
		assert(CoopEventConfig.computeSquadSynergyMult(3) == 1.30, "SquadSynergy(3) ~= 1.30")
		assert(CoopEventConfig.computeSquadSynergyMult(4) == 1.40, "SquadSynergy(4) ~= 1.40")
		assert(#CoopEventConfig.RAID_MILESTONES == 3, "RAID_MILESTONES ~= 3")
		assert(
			CrewService.getSquadSynergyMultiplier(player) >= 1.0,
			"getSquadSynergyMultiplier < 1"
		)
		assert(
			RaidRewardService.simulateMilestonesForTest(player),
			"simulateMilestonesForTest failed"
		)

		-- O69: Onboarding / Daily Streak (0 DataStore-Writes)
		assert(OnboardingConfig.getStepSpec(1).step == 1, "getStepSpec(1).step ~= 1")
		assert(
			OnboardingConfig.getStepSpec(4).rewardCash == 150,
			"getStepSpec(4).rewardCash ~= 150"
		)
		assert(OnboardingConfig.getDailyStreakBonusMult(7) == 1.5, "StreakMult(7) ~= 1.5")
		assert(
			DailyRewardConfig.getEffectiveCashReward(6, 7) == 1800,
			"getEffectiveCashReward(6,7) ~= 1800"
		)
		assert(TutorialService.simulateForTest(player), "TutorialService.simulateForTest failed")

		-- O70: Cash-Multiplikator-Sanity (0 DataStore-Writes)
		assert(PlayerDataService.getCashMultiplier(player) >= 1.0, "getCashMultiplier < 1.0")

		-- O71: RC1-Version & Monetization-Sanity (0 DataStore-Writes)
		assert(GameInfo.VERSION == "1.0.0-rc1", "GameInfo.VERSION ~= 1.0.0-rc1")
		assert(Monetization.GAMEPASSES.VIP ~= nil, "Monetization.GAMEPASSES.VIP missing")

		-- O72: Catapult, Titan-Cannon, Friend-Bonus, Pitch-Range, Perf-Audit (0 DataStore-Writes)
		assert(CatapultService.isBuilt(), "Workspace.HubCatapult (Pad + Prompt) fehlt")
		local launchVel, landing = CatapultService.simulateLaunchForTest()
		assert(launchVel.Y > 0, "Catapult-Launch ohne Aufwaertskomponente")
		local landingPlanar = Vector3.new(landing.X, 0, landing.Z).Magnitude
		assert(landingPlanar <= TitanConfig.PIT_RADIUS, "Catapult-Landepunkt ausserhalb Pit-Radius")
		local cannonOk, cannonMult = TitanCannonService.simulateForTest(player)
		assert(cannonOk, "TitanCannonService.simulateForTest fehlgeschlagen")
		assert(cannonMult == Overhaul72Config.CANNON_DAMAGE_MULT, "Titan-Cannon Mult ~= 1.75")
		assert(Overhaul72Config.computeFriendBonusPercent(1) == 15, "Friend-Bonus(1) ~= 15")
		assert(Overhaul72Config.computeFriendBonusPercent(9) == 40, "Friend-Bonus Cap ~= 40")
		for _ = 1, 40 do
			local p = Overhaul72Config.randomPitch(1)
			assert(p >= 0.92 and p <= 1.08, "randomPitch ausserhalb 0.92..1.08")
		end
		local auditModels = WorldPerfAuditService.run()
		assert(auditModels >= 0, "WorldPerfAuditService.run fehlgeschlagen")
		assert(Remotes.get("KoLossOffer") ~= nil, "KoLossOffer remote missing")

		-- O73: Cut-Cap, Refund, Anti-Repeat-Pitch, Landing-Remote (0 DataStore-Writes)
		assert(
			Overhaul73Config.computeCutDamageCap(10) == 10 * Overhaul73Config.CUT_MULT_CAP,
			"Cut-Cap"
		)
		assert(Overhaul73Config.computeRefund(0) == 0, "Refund(0) ~= 0")
		assert(Overhaul73Config.computeRefund(10000) == Overhaul73Config.REFUND_MAX, "Refund-Max")
		assert(Overhaul73Config.computeRefund(10) == Overhaul73Config.REFUND_MIN, "Refund-Min")
		local lastPitch = 0
		for _ = 1, 40 do
			local p = Overhaul72Config.randomPitch(1)
			assert(p >= 0.92 and p <= 1.08, "randomPitch Range")
			assert(math.abs(p - lastPitch) >= 0.0149 or lastPitch == 0, "Pitch-Anti-Repeat")
			lastPitch = p
		end
		assert(Remotes.get("CatapultLandFx") ~= nil, "CatapultLandFx remote missing")

		-- O73 Saeule 4-6: Auto-Haul-Auswahl, Party-Check, Offer-Remotes (0 DataStore-Writes)
		local haulItems = {
			{ value = 10, isCore = false },
			{ value = 100, isCore = true },
			{ value = 30, isCore = false },
			{ value = 60, isCore = false },
		}
		local haulIdx, haulSum =
			Overhaul73Config.selectHaulItems(haulItems, Overhaul73Config.AUTOHAUL_PCT)
		assert(#haulIdx == 1 and haulIdx[1] == 1 and haulSum == 10, "Auto-Haul Auswahl")
		for _, idx in ipairs(haulIdx) do
			assert(not haulItems[idx].isCore, "Auto-Haul darf nie Cores liefern")
		end
		local coreOnlyIdx = Overhaul73Config.selectHaulItems({ { value = 500, isCore = true } }, 1)
		assert(#coreOnlyIdx == 0, "Core-only Haul muss leer sein")
		assert(
			Overhaul73Config.isSameParty("p1", "p1") and not Overhaul73Config.isSameParty("", ""),
			"isSameParty"
		)
		assert(not Overhaul73Config.isSameParty(nil, nil), "isSameParty nil")
		assert(
			ContextOfferService.hasPassDef("DoubleCarrySpeed"),
			"Offer-Pass fehlt in Monetization"
		)
		for _, remoteName in ipairs({ "DroneHaulFx", "ContextOffer", "DuoChallengeSync" }) do
			assert(Remotes.get(remoteName) ~= nil, remoteName .. " remote missing")
		end

		-- O73 Saeule 7-9: Audio-Mix-Hierarchie, Duck-Faktor, Perf-Budgets (0 DataStore-Writes)
		local mix = Overhaul73Config.AUDIO_MIX
		assert(
			mix.Boss > mix.Hit
				and mix.Hit > mix.Pickup
				and mix.Pickup > mix.UI
				and mix.UI > mix.Ambient,
			"AUDIO_MIX Hierarchie"
		)
		assert(
			Overhaul73Config.AUDIO_DUCK_MULT > 0 and Overhaul73Config.AUDIO_DUCK_MULT < 1,
			"AUDIO_DUCK_MULT"
		)
		local measuredTotal = WorldPerfAuditService.measure()
		assert(
			measuredTotal > 0 and Workspace:GetAttribute("PerfAuditTotalParts") == measuredTotal,
			"Perf-Measure"
		)

		-- O74: Katapult-Whitelist, Titan-Fenster, Assist, Perfect Landing, Leak-Zaehler (0 DataStore-Writes)
		assert(#Overhaul74Config.CATAPULT_TARGETS == 3, "3 Katapult-Ziele erwartet")
		assert(
			Overhaul74Config.nextTargetIndex(3) == 1 and Overhaul74Config.nextTargetIndex(1) == 2,
			"nextTargetIndex"
		)
		assert(
			Overhaul74Config.getTarget(99).id == "RustCanyon"
				and Overhaul74Config.getTarget(-5).id == "PitCenter",
			"getTarget clamp"
		)
		local arcEnd =
			Overhaul74Config.arcPoint(Vector3.new(0, 0, 0), Vector3.new(100, 10, 0), 2, 196.2, 2)
		assert((arcEnd - Vector3.new(100, 10, 0)).Magnitude < 0.01, "arcPoint Endpunkt")
		local arcsOk, arcFail = CatapultService.verifyAllArcs()
		assert(arcsOk, "Katapult-Bogen blockiert: " .. arcFail)
		assert(
			Overhaul74Config.isPerfectLanding(
				Vector3.new(-20, 3, -45 + 5),
				Vector3.new(-20, 3, -45)
			),
			"Perfect 5 Studs"
		)
		assert(
			not Overhaul74Config.isPerfectLanding(
				Vector3.new(-20, 3, -45 + 9),
				Vector3.new(-20, 3, -45)
			),
			"Perfect 9 Studs"
		)
		assert(Overhaul74Config.canStartTitanWindow(1000, 0, 2, false), "Titan-Fenster Start")
		assert(
			not Overhaul74Config.canStartTitanWindow(1000, 500, 2, false),
			"Titan-Fenster Abstand"
		)
		assert(
			not Overhaul74Config.canStartTitanWindow(1000, 0, 1, false),
			"Titan-Fenster Spielerzahl"
		)
		assert(not Overhaul74Config.canStartTitanWindow(1000, 0, 2, true), "Titan-Fenster aktiv")
		assert(
			Overhaul74Config.isValidAssist(5, 20)
				and not Overhaul74Config.isValidAssist(9, 20)
				and not Overhaul74Config.isValidAssist(5, 50),
			"isValidAssist"
		)
		TitanWindowService.forceStartForTest()
		assert(
			TitanWindowService.getCutMult() == Overhaul74Config.TITAN_WINDOW_CUT_MULT,
			"Fenster-Cutmult"
		)
		assert(TitanWindowService.getDuoRewardMult() == 2, "Fenster-Duo x2")
		assert(Workspace:GetAttribute("TitanWindowUntil") ~= nil, "TitanWindowUntil gesetzt")
		TitanWindowService.forceEndForTest()
		assert(
			TitanWindowService.getCutMult() == 1.0 and TitanWindowService.getDuoRewardMult() == 1,
			"Fenster beendet"
		)
		assert(Workspace:GetAttribute("TitanWindowUntil") == nil, "TitanWindowUntil geloescht")
		for _, counts in ipairs({
			CatapultService.getDebugCounts(),
			DuoChallengeService.getDebugCounts(),
			ContextOfferService.getDebugCounts(),
		}) do
			for key, value in pairs(counts) do
				assert(type(value) == "number", "DebugCounts " .. key)
			end
		end
	end)

	if not ok then
		_resetState()
		warn("O33_SMOKE_FAIL: " .. tostring(err))
		return false
	end

	print("O32_SMOKE_PASS")
	print("O33_SMOKE_PASS")
	print("O36_SMOKE_PASS")
	print("O37_SMOKE_PASS")
	print("O38_SMOKE_PASS")
	print("O39_SMOKE_PASS")
	print("O40_SMOKE_PASS")
	print("O41_SMOKE_PASS")
	print("O42_SMOKE_PASS")
	print("O43_SMOKE_PASS")
	print("O44_SMOKE_PASS")
	print("O45_SMOKE_PASS")
	print("O46_SMOKE_PASS")
	print("O47_SMOKE_PASS")
	print("O48_SMOKE_PASS")
	print("O49_SMOKE_PASS")
	print("O50_SMOKE_PASS")
	print("O51_SMOKE_PASS")
	print("O52_SMOKE_PASS")
	print("O53_SMOKE_PASS")
	print("O54_SMOKE_PASS")
	print("O55_SMOKE_PASS")
	print("O57_SMOKE_PASS")
	print("O59_SMOKE_PASS")
	print("O61_SMOKE_PASS")
	print("O63_SMOKE_PASS")
	print("O65_SMOKE_PASS")
	print("O66_SMOKE_PASS")
	print("O67_SMOKE_PASS")
	print("O68_SMOKE_PASS")
	print("O69_SMOKE_PASS")
	print("O70_SMOKE_PASS")
	print("O71_SMOKE_PASS")
	print("O72_SMOKE_PASS")
	print("O73_SMOKE_PASS")
	print("O74_SMOKE_PASS")
	return true
end

local function _bindPlayer(player: Player): ()
	if not _isAuthorized(player) then
		return
	end
	player.Chatted:Connect(function(msg: string)
		_handleCommand(player, msg)
	end)
end

function AdminTestService.init(): ()
	for _, player in ipairs(Players:GetPlayers()) do
		_bindPlayer(player)
	end
	Players.PlayerAdded:Connect(_bindPlayer)
end

return AdminTestService
