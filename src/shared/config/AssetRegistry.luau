--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetRegistry = {}

AssetRegistry.NAMES = table.freeze({
	-- Titanen & Kerne
	TitanHead_MK1_Krake = "TitanHead_MK1_Krake",
	TitanHead_MK2_Engel = "TitanHead_MK2_Engel",
	TitanHead_MK3_Abyssal = "TitanHead_MK3_Abyssal",
	TitanHeadChest = "TitanHeadChest",
	TitanTorsoArmor = "TitanTorsoArmor",
	TitanLegArmor = "TitanLegArmor",
	TitanShoulderCannon = "TitanShoulderCannon",
	CoreStandard = "CoreStandard",
	CoreAbyssal = "CoreAbyssal",

	-- Werkzeuge
	Cutter_T1_RustTorch = "Cutter_T1_RustTorch",
	PlasmaCutterTool = "PlasmaCutterTool",
	Cutter_T3_LaserLance = "Cutter_T3_LaserLance",
	Cutter_T5_AbyssalReaper = "Cutter_T5_AbyssalReaper",

	-- Dock-Verteidigung & Dock-Umgebung
	Turret_StunLaser = "Turret_StunLaser",
	Turret_TripLaserPylon = "Turret_TripLaserPylon",
	DockControlConsole = "DockControlConsole",

	-- Welt, Hub & Drops
	SmokestackTower = "SmokestackTower",
	IndustrialFan = "IndustrialFan",
	AcidPipeSegment = "AcidPipeSegment",
	ZiplinePylon = "ZiplinePylon",
	ScrapPlate = "ScrapPlate",
	ScrapCoil = "ScrapCoil",
	ScrapFuelPod = "ScrapFuelPod",
	ScrapCrawler = "ScrapCrawler",
	CannonWeaponModule = "CannonWeaponModule",
	HubFusionReactor = "HubFusionReactor",
	HubForgeStation = "HubForgeStation",
	OverloadHeatVent = "OverloadHeatVent",
	SteamGeyserNozzle = "SteamGeyserNozzle",
	HubHoloProjector = "HubHoloProjector",
	HubContractTerminal = "HubContractTerminal",
	TitanMutatorBeacon = "TitanMutatorBeacon",
	DockAudioSpeakerTower = "DockAudioSpeakerTower",
	TrophyCannonSlayer = "TrophyCannonSlayer",
	TrophyOverloadBreaker = "TrophyOverloadBreaker",
	TrophyBazaarContractor = "TrophyBazaarContractor",
	IndustrialJumpPad = "IndustrialJumpPad",
	AerialBoosterRing = "AerialBoosterRing",
	TrophyAerialAce = "TrophyAerialAce",
	ScaffoldCatwalkTower = "ScaffoldCatwalkTower",
	ZiplineAnchorRig = "ZiplineAnchorRig",
	AerialComboBeacon = "AerialComboBeacon",
	DockCraneGantry = "DockCraneGantry",
	ScrapSmelterHopper = "ScrapSmelterHopper",
	OverchargeBreachCore = "OverchargeBreachCore",
	PitRailgunTurret = "PitRailgunTurret",
	PitHazardBarrier = "PitHazardBarrier",
	StaggerResonanceNode = "StaggerResonanceNode",
	TitanPitPedestal = "TitanPitPedestal",
	PitCoolingGrate = "PitCoolingGrate",
	RailgunOverchargeCoil = "RailgunOverchargeCoil",
	PitPowerConduit = "PitPowerConduit",
	ArenaFloodlightTower = "ArenaFloodlightTower",
	ReactorOverheatCore = "ReactorOverheatCore",
	BazaarGateArch = "BazaarGateArch",
	PitEntryRamp = "PitEntryRamp",
	ArenaStatusPylon = "ArenaStatusPylon",
	DockBridgeSpan = "DockBridgeSpan",
	OverheadCableGantry = "OverheadCableGantry",
	ArenaTelemetryConsole = "ArenaTelemetryConsole",
	TelemetryHoloProjector = "TelemetryHoloProjector",
	PitRailgunCapacitorBank = "PitRailgunCapacitorBank",
	DockRepairGantry = "DockRepairGantry",
	TitanCoreExtractionPod = "TitanCoreExtractionPod",
	PitAerialRingPylon = "PitAerialRingPylon",
	BazaarContractTerminal = "BazaarContractTerminal",
	TitanOverloadShieldGen = "TitanOverloadShieldGen",
	DockUpgradeWorkbench = "DockUpgradeWorkbench",
	PitHazardSirenBeacon = "PitHazardSirenBeacon",
	BazaarHoloLeaderboard = "BazaarHoloLeaderboard",
	PitSteamPipeManifold = "PitSteamPipeManifold",
	TitanDebrisCrusher = "TitanDebrisCrusher",
	TitanCoolingTower = "TitanCoolingTower",
	DockDroneLandingPad = "DockDroneLandingPad",
	PitEmergencyCatwalkGate = "PitEmergencyCatwalkGate",
	ScrapTitanMonumentStatue = "ScrapTitanMonumentStatue",
	BazaarPrestigePedestal = "BazaarPrestigePedestal",
	PitMagneticArcCoil = "PitMagneticArcCoil",
	DockScrapConveyorChute = "DockScrapConveyorChute",
	BazaarNeonSignBanner = "BazaarNeonSignBanner",
	ArenaSkyCraneBoom = "ArenaSkyCraneBoom",
	PitEmergencyJumpPad = "PitEmergencyJumpPad",
	HubMasterControlArch = "HubMasterControlArch",
	ScrapTitanApexTrophyCore = "ScrapTitanApexTrophyCore",
	PitEndgameCounterNode = "PitEndgameCounterNode",
	BossRushBeacon = "BossRushBeacon",
	PrestigeSeasonObelisk = "PrestigeSeasonObelisk",
	ApexBossRushGate = "ApexBossRushGate",
	ScrapTitanCenturyCore = "ScrapTitanCenturyCore",
	PitChainResonancePylon = "PitChainResonancePylon",
	BazaarFlashDealKiosk = "BazaarFlashDealKiosk",
	PitWeatherSensorArray = "PitWeatherSensorArray",
	BazaarMutationCodexWall = "BazaarMutationCodexWall",
	ApexExoPackUnit = "ApexExoPackUnit",
	HangarShowcaseTerminal = "HangarShowcaseTerminal",
	PlasmaExoCutterRig = "PlasmaExoCutterRig",
	FusionDroneCorePod = "FusionDroneCorePod",
	ServerOverdriveBeacon = "ServerOverdriveBeacon",
	ZoneExtractionPodRig = "ZoneExtractionPodRig",
	TitanArmorPlateDebris = "TitanArmorPlateDebris",
	ServerBountyHoloBoard = "ServerBountyHoloBoard",
	BossShieldGeneratorNode = "BossShieldGeneratorNode",
	TitanPhaseCoreEmitter = "TitanPhaseCoreEmitter",
	WeakpointResonanceRelay = "WeakpointResonanceRelay",

	-- O76: neuer Titan (TitanVisuals)
	TitanV2_Head = "TitanV2_Head",
	TitanV2_Chest = "TitanV2_Chest",
	TitanV2_Pelvis = "TitanV2_Pelvis",
	TitanV2_LegCore_L = "TitanV2_LegCore_L",
	TitanV2_LegCore_R = "TitanV2_LegCore_R",
	TitanV2_RibPlate_FL = "TitanV2_RibPlate_FL",
	TitanV2_RibPlate_FR = "TitanV2_RibPlate_FR",
	TitanV2_ShoulderPod_L = "TitanV2_ShoulderPod_L",
	TitanV2_ShoulderPod_R = "TitanV2_ShoulderPod_R",
	TitanV2_Forearm_L = "TitanV2_Forearm_L",
	TitanV2_Forearm_R = "TitanV2_Forearm_R",
	TitanV2_KneeCoil_L = "TitanV2_KneeCoil_L",
	TitanV2_KneeCoil_R = "TitanV2_KneeCoil_R",
	TitanV2_LegArmor_L = "TitanV2_LegArmor_L",
	TitanV2_LegArmor_R = "TitanV2_LegArmor_R",
	TitanV2_FuelTank_BL = "TitanV2_FuelTank_BL",
	TitanV2_FuelTank_BR = "TitanV2_FuelTank_BR",
	TitanV2_ChestHatch_F = "TitanV2_ChestHatch_F",
	TitanV2_VentModule_T = "TitanV2_VentModule_T",
	TitanV2_GoldWing_L = "TitanV2_GoldWing_L",
	TitanV2_GoldWing_R = "TitanV2_GoldWing_R",
	TitanV2_ClockGear_B = "TitanV2_ClockGear_B",
	TitanV2_HaloCondenser = "TitanV2_HaloCondenser",
	TitanV2_DrillPod_L = "TitanV2_DrillPod_L",
	TitanV2_DrillPod_R = "TitanV2_DrillPod_R",
	TitanV2_AbyssalDrum_L = "TitanV2_AbyssalDrum_L",
	TitanV2_AbyssalDrum_R = "TitanV2_AbyssalDrum_R",
	TitanV2_CraneBeacon_T = "TitanV2_CraneBeacon_T",
	TitanV2_CoreShield_F = "TitanV2_CoreShield_F",
	TitanV2_AbyssalFocus_L = "TitanV2_AbyssalFocus_L",
	TitanV2_AbyssalFocus_R = "TitanV2_AbyssalFocus_R",
	TitanV2_PlasmaConduit_L = "TitanV2_PlasmaConduit_L",
	TitanV2_PlasmaConduit_R = "TitanV2_PlasmaConduit_R",
	TitanV2_JuggernautChest_C = "TitanV2_JuggernautChest_C",
	TitanV2_JuggernautCrown = "TitanV2_JuggernautCrown",
	TitanV2_SolarReactor_L = "TitanV2_SolarReactor_L",
	TitanV2_SolarReactor_R = "TitanV2_SolarReactor_R",
	TitanV2_SolarWing_L = "TitanV2_SolarWing_L",
	TitanV2_SolarWing_R = "TitanV2_SolarWing_R",
	TitanV2_SolarAegis_F = "TitanV2_SolarAegis_F",
	TitanV2_HeliosCrown_T = "TitanV2_HeliosCrown_T",
	TitanV2_KrakeBody = "TitanV2_KrakeBody",
	TitanV2_KrakeHead = "TitanV2_KrakeHead",
	TitanV2_KrakeCore = "TitanV2_KrakeCore",
	TitanV2_KrakeArm1A = "TitanV2_KrakeArm1A",
	TitanV2_KrakeArm1B = "TitanV2_KrakeArm1B",
	TitanV2_KrakeArm2A = "TitanV2_KrakeArm2A",
	TitanV2_KrakeArm2B = "TitanV2_KrakeArm2B",
	TitanV2_KrakeArm3A = "TitanV2_KrakeArm3A",
	TitanV2_KrakeArm3B = "TitanV2_KrakeArm3B",
	TitanV2_KrakeArm4A = "TitanV2_KrakeArm4A",
	TitanV2_KrakeArm4B = "TitanV2_KrakeArm4B",
	TitanV2_KrakeArm5A = "TitanV2_KrakeArm5A",
	TitanV2_KrakeArm5B = "TitanV2_KrakeArm5B",
	TitanV2_KrakeArm6A = "TitanV2_KrakeArm6A",
	TitanV2_KrakeArm6B = "TitanV2_KrakeArm6B",
	TitanV2_KrakeArm7A = "TitanV2_KrakeArm7A",
	TitanV2_KrakeArm7B = "TitanV2_KrakeArm7B",
	TitanV2_KrakeArm8A = "TitanV2_KrakeArm8A",
	TitanV2_KrakeArm8B = "TitanV2_KrakeArm8B",
	-- O78: 11 Bilderbuch-Modelle (Gegner, Begleiter Zahni, Cutter, Rucksack, Verkaufsstand, Wuesten-Wahrzeichen, Beute)
	AUSR_rucksack = "AUSR_rucksack",
	BEUTE_start = "BEUTE_start",
	ClockMender = "ClockMender",
	CogBeetle = "CogBeetle",
	DustDevilBot = "DustDevilBot",
	GEB_verkaufsstand = "GEB_verkaufsstand",
	LAND_wueste = "LAND_wueste",
	SandSkitter = "SandSkitter",
	SpringJumper = "SpringJumper",
	WERK_cutter1 = "WERK_cutter1",
	Zahni = "Zahni",
	-- O79: Bilderbuch Wave 2 (alle restlichen 7 Begleiter, 5 Saeure-Sumpf-Gegner, LAND_sumpf)
	Packo = "Packo",
	Flitz = "Flitz",
	Schnippi = "Schnippi",
	Herzi = "Herzi",
	Jaeger = "Jaeger",
	Schildi = "Schildi",
	Goldi = "Goldi",
	SludgeCrawler = "SludgeCrawler",
	AcidSpitter = "AcidSpitter",
	BogLurker = "BogLurker",
	ToxicBloom = "ToxicBloom",
	MudThief = "MudThief",
	LAND_sumpf = "LAND_sumpf",
	-- O80: Bilderbuch Wave 3 (IceFactory & LavaForge Gegner + LAND_eis & LAND_lava)
	FrostDrone = "FrostDrone",
	IcicleTurret = "IcicleTurret",
	SkidBot = "SkidBot",
	SnowGolem = "SnowGolem",
	LAND_eis = "LAND_eis",
	EmberImp = "EmberImp",
	LavaSlug = "LavaSlug",
	AnvilBrute = "AnvilBrute",
	SparkSwarm = "SparkSwarm",
	LAND_lava = "LAND_lava",
	-- O81: Wave 4 (4 Endgame-Zonen + LAND_hafen) & Wave 5 (Cutter/Rucksaecke 2..4 + 3 Bosse)
	KiteDrone = "KiteDrone",
	CloudSniper = "CloudSniper",
	BalloonBomber = "BalloonBomber",
	WindWisp = "WindWisp",
	LAND_wolken = "LAND_wolken",
	AnglerBot = "AnglerBot",
	JellyDrifter = "JellyDrifter",
	CrabTank = "CrabTank",
	EelSnapper = "EelSnapper",
	InkSpitter = "InkSpitter",
	PearlThief = "PearlThief",
	LAND_abyss = "LAND_abyss",
	GlitchBot = "GlitchBot",
	LaserSentry = "LaserSentry",
	MirrorDouble = "MirrorDouble",
	CamoStalker = "CamoStalker",
	DroneMedic = "DroneMedic",
	ScrapBandit = "ScrapBandit",
	LAND_neon = "LAND_neon",
	CoreGuard = "CoreGuard",
	PlasmaWisp = "PlasmaWisp",
	MeltdownBrute = "MeltdownBrute",
	ShardSwarm = "ShardSwarm",
	RodCharger = "RodCharger",
	FusionHopper = "FusionHopper",
	LAND_reaktor = "LAND_reaktor",
	LAND_hafen = "LAND_hafen",
	WERK_cutter2 = "WERK_cutter2",
	WERK_cutter3 = "WERK_cutter3",
	WERK_cutter4 = "WERK_cutter4",
	AUSR_rucksack2 = "AUSR_rucksack2",
	AUSR_rucksack3 = "AUSR_rucksack3",
	AUSR_rucksack4 = "AUSR_rucksack4",
	Boss_BogMother = "Boss_BogMother",
	Boss_MagmaSmith = "Boss_MagmaSmith",
	Boss_FrostForeman = "Boss_FrostForeman",
	-- O83: 100% 3D-Boss-Revolution (9 verbleibende Zonen- & Welt-Bosse -> 243/243)
	Boss_RustKraken = "Boss_RustKraken",
	Boss_ClockworkSphinx = "Boss_ClockworkSphinx",
	Boss_StormAdmiral = "Boss_StormAdmiral",
	Boss_LeviathanBell = "Boss_LeviathanBell",
	Boss_GridWarden = "Boss_GridWarden",
	Boss_CoreSovereign = "Boss_CoreSovereign",
	Boss_SkyWhale = "Boss_SkyWhale",
	Boss_GoldColossus = "Boss_GoldColossus",
	Boss_SlagHeart = "Boss_SlagHeart",
})

local namesSet: { [string]: boolean } = {}
for _, assetName in pairs(AssetRegistry.NAMES) do
	namesSet[assetName] = true
end
AssetRegistry.NAMES_SET = table.freeze(namesSet)

export type CloneVisualOptions = {
	anchored: boolean?,
	canCollide: boolean?,
	color: Color3?,
	scale: number?,
	maxExtent: number?,
	alignBottom: boolean?,
	skipPbrAutoMap: boolean?,
}

function AssetRegistry.getFolder(): Folder?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets and assets:IsA("Folder") then
		return assets
	end
	return nil
end

function AssetRegistry.has(name: string): boolean
	local folder = AssetRegistry.getFolder()
	if not folder then
		return false
	end
	return folder:FindFirstChild(name) ~= nil
end

local function _hasAnyKeyword(haystack: string, keywords: { string }): boolean
	for _, kw in ipairs(keywords) do
		if string.find(haystack, kw, 1, true) ~= nil then
			return true
		end
	end
	return false
end

local NEON_KEYWORDS = {
	"neon",
	"core",
	"lens",
	"ring",
	"beacon",
	"crystal",
	"glow",
	"eye",
	"laser",
	"holo",
	"emissive",
	"plasma",
	"arc",
	"energy",
	"beam",
	"lamp",
	"light",
	"siren",
	"screen",
	"visor",
}

local RUST_KEYWORDS = { "rust", "canyon", "wreck", "scrap", "crusher", "corrod", "debris", "junk" }
local GRATE_KEYWORDS =
	{ "grate", "catwalk", "ramp", "bridge", "platform", "floor", "deck", "pad", "step", "walkway" }
local HAZARD_KEYWORDS =
	{ "hazard", "barrier", "jumppad", "jump_pad", "gate", "trim", "stripe", "caution", "bumper" }
local MOLTEN_KEYWORDS =
	{ "molten", "slag", "lava", "crucible", "foundry", "smelter", "magma", "furnace" }
local CARBON_KEYWORDS = { "carbon", "alloy", "dark", "abyssal", "chassis" }

local function _resolveNeonAccent(combined: string): Color3
	if _hasAnyKeyword(combined, { "enrage", "overload", "danger", "crimson", "red" }) then
		return Color3.fromRGB(255, 58, 128)
	end
	if
		_hasAnyKeyword(combined, { "abyssal", "void", "magenta", "violet", "purple", "mutation" })
	then
		return Color3.fromRGB(210, 70, 255)
	end
	if
		_hasAnyKeyword(combined, {
			"solar",
			"amber",
			"molten",
			"slag",
			"gold",
			"trophy",
			"mvp",
			"flare",
			"warning",
			"siren",
			"forge",
			"smelter",
		})
	then
		return Color3.fromRGB(255, 175, 42)
	end
	return Color3.fromRGB(45, 225, 255)
end

local function _applyPbrToPart(part: BasePart, assetNameLower: string, isSinglePart: boolean): ()
	local pName = string.lower(part.Name)
	local combined = if assetNameLower ~= "" then (pName .. " " .. assetNameLower) else pName

	if
		_hasAnyKeyword(pName, NEON_KEYWORDS)
		or (isSinglePart and _hasAnyKeyword(assetNameLower, NEON_KEYWORDS))
	then
		part.Material = Enum.Material.Neon
		part.MaterialVariant = ""
		part.Color = _resolveNeonAccent(combined)
		return
	end

	if _hasAnyKeyword(pName, RUST_KEYWORDS) then
		part.Material = Enum.Material.CorrodedMetal
		part.MaterialVariant = "ScrapRustedPlate"
		part.Color = Color3.fromRGB(132, 92, 70)
		return
	end

	if _hasAnyKeyword(pName, GRATE_KEYWORDS) then
		part.Material = Enum.Material.DiamondPlate
		part.MaterialVariant = "ScrapIndustrialGrate"
		part.Color = Color3.fromRGB(92, 100, 110)
		return
	end

	if _hasAnyKeyword(pName, HAZARD_KEYWORDS) then
		part.Material = Enum.Material.Metal
		part.MaterialVariant = "ScrapHazardStripes"
		part.Color = Color3.fromRGB(165, 130, 58)
		return
	end

	if _hasAnyKeyword(pName, MOLTEN_KEYWORDS) then
		part.Material = Enum.Material.Basalt
		part.MaterialVariant = "ScrapMoltenSlag"
		part.Color = Color3.fromRGB(115, 72, 56)
		return
	end

	if _hasAnyKeyword(pName, CARBON_KEYWORDS) then
		part.Material = Enum.Material.Metal
		part.MaterialVariant = "ScrapCarbonAlloy"
		part.Color = Color3.fromRGB(68, 76, 88)
		return
	end

	-- Asset-level fallback for generic sub-mesh names (e.g. Cube, Cylinder, Mesh)
	if _hasAnyKeyword(assetNameLower, RUST_KEYWORDS) then
		part.Material = Enum.Material.CorrodedMetal
		part.MaterialVariant = "ScrapRustedPlate"
		part.Color = Color3.fromRGB(132, 92, 70)
	elseif _hasAnyKeyword(assetNameLower, MOLTEN_KEYWORDS) then
		part.Material = Enum.Material.Basalt
		part.MaterialVariant = "ScrapMoltenSlag"
		part.Color = Color3.fromRGB(115, 72, 56)
	elseif _hasAnyKeyword(assetNameLower, HAZARD_KEYWORDS) then
		part.Material = Enum.Material.Metal
		part.MaterialVariant = "ScrapHazardStripes"
		part.Color = Color3.fromRGB(165, 130, 58)
	elseif _hasAnyKeyword(assetNameLower, GRATE_KEYWORDS) then
		part.Material = Enum.Material.DiamondPlate
		part.MaterialVariant = "ScrapIndustrialGrate"
		part.Color = Color3.fromRGB(92, 100, 110)
	elseif _hasAnyKeyword(assetNameLower, CARBON_KEYWORDS) then
		part.Material = Enum.Material.Metal
		part.MaterialVariant = "ScrapCarbonAlloy"
		part.Color = Color3.fromRGB(68, 76, 88)
	else
		part.Material = Enum.Material.Metal
		part.MaterialVariant = "ScrapGunmetal"
		part.Color = Color3.fromRGB(88, 96, 108)
	end
end

function AssetRegistry.applyIndustrialPbrMaterials(root: Instance, assetName: string?): ()
	local assetNameLower = string.lower(assetName or root.Name)
	if root:IsA("BasePart") then
		_applyPbrToPart(root, assetNameLower, true)
		return
	end
	for _, desc in ipairs(root:GetDescendants()) do
		if desc:IsA("BasePart") then
			_applyPbrToPart(desc, assetNameLower, false)
		end
	end
end

local function _configureParts(
	root: Instance,
	anchored: boolean,
	canCollide: boolean,
	color: Color3?
): ()
	if root:IsA("BasePart") then
		root.Anchored = anchored
		root.CanCollide = canCollide
		if color then
			root.Color = color
		end
	end
	for _, desc in ipairs(root:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = anchored
			desc.CanCollide = canCollide
			if color then
				desc.Color = color
			end
		end
	end
end

function AssetRegistry.cloneVisual(
	name: string,
	cf: CFrame,
	parent: Instance,
	opts: CloneVisualOptions?
): Instance?
	local folder = AssetRegistry.getFolder()
	if not folder then
		return nil
	end
	local template = folder:FindFirstChild(name)
	if not template then
		return nil
	end

	local anchored = if opts and opts.anchored ~= nil then opts.anchored else true
	local canCollide = if opts and opts.canCollide ~= nil then opts.canCollide else false
	local color = if opts then opts.color else nil
	local alignBottom = if opts and opts.alignBottom ~= nil then opts.alignBottom else true

	local clone = template:Clone()
	if not (opts and opts.skipPbrAutoMap) then
		AssetRegistry.applyIndustrialPbrMaterials(clone, name)
	end
	_configureParts(clone, anchored, canCollide, color)

	if opts and opts.scale and opts.scale > 0 then
		if clone:IsA("Model") then
			clone:ScaleTo(opts.scale)
		elseif clone:IsA("BasePart") then
			clone.Size *= opts.scale
		end
	end

	if opts and opts.maxExtent and opts.maxExtent > 0 then
		if clone:IsA("Model") then
			local _, size = clone:GetBoundingBox()
			local currentMax = math.max(size.X, size.Y, size.Z)
			if currentMax > opts.maxExtent and currentMax > 0.001 then
				clone:ScaleTo(clone:GetScale() * (opts.maxExtent / currentMax))
			end
		elseif clone:IsA("BasePart") then
			local size = clone.Size
			local currentMax = math.max(size.X, size.Y, size.Z)
			if currentMax > opts.maxExtent and currentMax > 0.001 then
				clone.Size = size * (opts.maxExtent / currentMax)
			end
		end
	end

	if clone:IsA("BasePart") then
		if alignBottom then
			clone.CFrame = cf + Vector3.new(0, clone.Size.Y * 0.5, 0)
		else
			clone.CFrame = cf
		end
	elseif clone:IsA("Model") then
		clone:PivotTo(cf)
		if alignBottom then
			local bboxCF, bboxSize = clone:GetBoundingBox()
			local bottomY = bboxCF.Position.Y - bboxSize.Y * 0.5
			local deltaY = cf.Position.Y - bottomY
			if math.abs(deltaY) > 0.001 then
				clone:PivotTo(cf + Vector3.new(0, deltaY, 0))
			end
		end
	end

	clone.Name = "Mesh_" .. name
	clone.Parent = parent
	return clone
end

function AssetRegistry.attachVisualToPart(
	name: string,
	hostPart: BasePart,
	opts: CloneVisualOptions?
): Instance?
	local folder = AssetRegistry.getFolder()
	if not folder then
		return nil
	end
	local template = folder:FindFirstChild(name)
	if not template then
		return nil
	end

	local clone = template:Clone()
	local color = if opts then opts.color else nil
	_configureParts(clone, false, false, color)

	if opts and opts.scale and opts.scale > 0 then
		if clone:IsA("Model") then
			clone:ScaleTo(opts.scale)
		elseif clone:IsA("BasePart") then
			clone.Size *= opts.scale
		end
	end

	if clone:IsA("BasePart") then
		clone.Massless = true
		clone.CFrame = hostPart.CFrame
		local w = Instance.new("WeldConstraint")
		w.Part0 = hostPart
		w.Part1 = clone
		w.Parent = clone
	elseif clone:IsA("Model") then
		clone:PivotTo(hostPart.CFrame)
		for _, desc in ipairs(clone:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Massless = true
				local w = Instance.new("WeldConstraint")
				w.Part0 = hostPart
				w.Part1 = desc
				w.Parent = desc
			end
		end
	else
		clone:Destroy()
		return nil
	end

	hostPart.Transparency = 1
	clone.Parent = hostPart
	return clone
end

function AssetRegistry.attachToHand(
	name: string,
	hand: BasePart,
	offsetCF: CFrame,
	parent: Instance
): Instance?
	local folder = AssetRegistry.getFolder()
	if not folder then
		return nil
	end
	local template = folder:FindFirstChild(name)
	if not template then
		return nil
	end

	local clone = template:Clone()
	local targetCF = hand.CFrame * offsetCF

	if clone:IsA("BasePart") then
		clone.Anchored = false
		clone.CanCollide = false
		clone.Massless = true
		clone.CFrame = targetCF
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = clone
		weld.Parent = clone
	elseif clone:IsA("Model") then
		clone:PivotTo(targetCF)
		for _, desc in ipairs(clone:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = false
				desc.CanCollide = false
				desc.Massless = true
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = hand
				weld.Part1 = desc
				weld.Parent = desc
			end
		end
	else
		clone:Destroy()
		return nil
	end

	clone.Name = "Mesh_" .. name
	clone.Parent = parent
	return clone
end

return AssetRegistry
