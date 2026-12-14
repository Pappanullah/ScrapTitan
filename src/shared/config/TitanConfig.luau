--!strict

export type MutationId = "Normal" | "Verrostet" | "Ueberladen" | "Radioaktiv" | "Abyssal"

export type BreakGroupConfig = {
	id: string,
	name: string,
	offset: Vector3,
	size: Vector3,
	color: Color3,
	maxHp: number,
	value: number,
	weight: number,
}

export type CoreConfig = {
	name: string,
	offset: Vector3,
	size: Vector3,
	maxHp: number,
	value: number,
	weight: number,
	passiveCashPerSec: number,
}

export type TitanClassId =
	"MK1_RostKrake"
	| "MK2_UhrwerkEngel"
	| "MK3_AbyssalColossus"
	| "MK4_AbyssalJuggernaut"
	| "MK5_SolarBehemoth"

export type TitanClassDef = {
	id: TitanClassId,
	tier: number,
	displayName: string,
	rarityLabel: string,
	spawnWeight: number,
	cashMultiplier: number,
	anomalySpeed: number,
	instantHorrorAlarm: boolean,
	minCoreMutation: MutationId,
	accentColor: Color3,
	frameColor: Color3,
	breakGroups: { BreakGroupConfig },
	rig: string?, -- eigenes Geruest statt Roboter ("Krake")
	coreOffset: Vector3?,
}

export type TitanClassMap = {
	MK1_RostKrake: TitanClassDef,
	MK2_UhrwerkEngel: TitanClassDef,
	MK3_AbyssalColossus: TitanClassDef,
	MK4_AbyssalJuggernaut: TitanClassDef,
	MK5_SolarBehemoth: TitanClassDef,
}

local TitanConfig = {}

-- Overhaul 1: 350x350 3-Ebenen-Welt
TitanConfig.MAX_CUT_REACH = 18
TitanConfig.CUT_COOLDOWN = 0.35

-- Paket 4 (FeatureFlags.CUT_V2): der Server rechnet damit, der Client zeigt es nur an
TitanConfig.CUT_V2 = table.freeze({
	WEAKSPOT_MULT = 2,
	SPOT_WEAK_HITS = 2, -- nach so vielen Volltreffern wandert der Punkt
	SPOT_MAX_HITS = 6, -- spaetestens nach so vielen Treffern
	SPOT_GRACE = 0.35, -- alter Punkt zaehlt noch kurz (Laufzeit im Netz)
	HEAT_PER_HIT = 9,
	HEAT_COOL_PER_SEC = 14,
	GOLD_MIN = 60,
	GOLD_MAX = 85,
	GOLD_MULT = 1.3,
	JAM_SECONDS = 1.5,
	HEAT_AFTER_JAM = 30,
	COMBO_MAX = 25,
	COMBO_WINDOW = 4,
	COMBO_DAMAGE_STEP = 0.01,
	CRIT_CHANCE = 0.1,
	CRIT_MULT = 2,
})

function TitanConfig.getWeakSpotCount(size: Vector3): number
	return math.clamp(math.floor(math.max(size.X, size.Y, size.Z) / 2), 2, 4)
end
TitanConfig.CORE_EXPOSE_RATIO = 0.70
TitanConfig.MAX_TITAN_LIFETIME = 240
TitanConfig.COLLAPSE_WARNING_SECONDS = 20
TitanConfig.COLLAPSE_RESPAWN_DELAY = 12
TitanConfig.PIT_CENTER = Vector3.new(0, 1.8, 0)
TitanConfig.PIT_RADIUS = 105
TitanConfig.DOCK_RADIUS = 136
TitanConfig.DOCK_HEIGHT = 18
TitanConfig.DOCK_COUNT = 12
-- O76 P3: neue Schrottinsel (FeatureFlags.NEW_ISLAND)
TitanConfig.ISLAND_TOP = 0.75
TitanConfig.ISLAND_RADIUS = 165
TitanConfig.ISLAND_SPAWN = Vector3.new(0, 0.75, 100)
TitanConfig.ISLAND_DOCK_RADIUS = 146
TitanConfig.ISLAND_DOCK_HEIGHT = 1
TitanConfig.SOCKET_COUNT = 3
TitanConfig.HUB_HEIGHT = 30
TitanConfig.HUB_Z = -172

-- Dynamisch steigender Säure-Pegel
TitanConfig.ACID_MIN_Y = -0.6
TitanConfig.ACID_MAX_Y = 10.5
TitanConfig.ACID_RISE_SPEED = 0.55
TitanConfig.ACID_DAMAGE_PER_TICK = 12

-- Ziplines & Jump Pads
TitanConfig.ZIPLINE_DURATION = 2.2
TitanConfig.JUMP_PAD_POWER = 68

-- Phase 2b: Chaos, Klau & Horror-Light
TitanConfig.MAGNET_SNATCH_COOLDOWN = 12
TitanConfig.MAGNET_SNATCH_REACH = 22
TitanConfig.SNATCH_IMMUNITY_DURATION = 2.0
TitanConfig.CORE_CARRY_SLOW_MULTIPLIER = 0.75
TitanConfig.DOCK_KO_SHIELD_OUTAGE = 20
TitanConfig.DOCK_OVERCHARGE_MULTIPLIER = 2
TitanConfig.ANOMALY_PATROL_RADIUS = 32
TitanConfig.ANOMALY_CONE_RANGE = 36
TitanConfig.ANOMALY_CONE_HALF_ANGLE_DEG = 22
TitanConfig.ANOMALY_EXPOSURE_LIMIT = 1.5

-- Overhaul 41: Tier 4-5 Endgame Core-Expose-Bonus
TitanConfig.ENDGAME_MIN_TIER = 4
TitanConfig.ENDGAME_WEAKPOINT_CORE_BONUS_STEP = 0.15
TitanConfig.ENDGAME_WEAKPOINT_CORE_BONUS_CAP = 0.45

local BASE_14_GROUPS: { BreakGroupConfig } = {
	{
		id = "LegArmor_L",
		name = "Linke Beinpanzerung",
		offset = Vector3.new(-6, 3.5, 2.5),
		size = Vector3.new(4, 5, 4),
		color = Color3.fromRGB(140, 145, 152),
		maxHp = 45,
		value = 18,
		weight = 6,
	},
	{
		id = "LegArmor_R",
		name = "Rechte Beinpanzerung",
		offset = Vector3.new(6, 3.5, 2.5),
		size = Vector3.new(4, 5, 4),
		color = Color3.fromRGB(140, 145, 152),
		maxHp = 45,
		value = 18,
		weight = 6,
	},
	{
		id = "KneeCoil_L",
		name = "Linke Knie-Spule",
		offset = Vector3.new(-6, 4, -2.5),
		size = Vector3.new(3.5, 4, 3.5),
		color = Color3.fromRGB(205, 130, 60),
		maxHp = 55,
		value = 24,
		weight = 8,
	},
	{
		id = "KneeCoil_R",
		name = "Rechte Knie-Spule",
		offset = Vector3.new(6, 4, -2.5),
		size = Vector3.new(3.5, 4, 3.5),
		color = Color3.fromRGB(205, 130, 60),
		maxHp = 55,
		value = 24,
		weight = 8,
	},
	{
		id = "RibPlate_FL",
		name = "Front-Rippe Links",
		offset = Vector3.new(-4, 8.5, 5),
		size = Vector3.new(4.5, 5, 2.5),
		color = Color3.fromRGB(118, 125, 135),
		maxHp = 70,
		value = 30,
		weight = 10,
	},
	{
		id = "RibPlate_FR",
		name = "Front-Rippe Rechts",
		offset = Vector3.new(4, 8.5, 5),
		size = Vector3.new(4.5, 5, 2.5),
		color = Color3.fromRGB(118, 125, 135),
		maxHp = 70,
		value = 30,
		weight = 10,
	},
	{
		id = "FuelTank_BL",
		name = "Treibstofftank Links",
		offset = Vector3.new(-4, 9, -5.5),
		size = Vector3.new(4, 5.5, 3),
		color = Color3.fromRGB(185, 85, 55),
		maxHp = 80,
		value = 36,
		weight = 11,
	},
	{
		id = "FuelTank_BR",
		name = "Treibstofftank Rechts",
		offset = Vector3.new(4, 9, -5.5),
		size = Vector3.new(4, 5.5, 3),
		color = Color3.fromRGB(185, 85, 55),
		maxHp = 80,
		value = 36,
		weight = 11,
	},
	{
		id = "Forearm_L",
		name = "Linker Greifarm",
		offset = Vector3.new(-10.5, 7, 1),
		size = Vector3.new(3.5, 6, 3.5),
		color = Color3.fromRGB(160, 165, 170),
		maxHp = 65,
		value = 28,
		weight = 9,
	},
	{
		id = "Forearm_R",
		name = "Rechter Greifarm",
		offset = Vector3.new(10.5, 7, 1),
		size = Vector3.new(3.5, 6, 3.5),
		color = Color3.fromRGB(160, 165, 170),
		maxHp = 65,
		value = 28,
		weight = 9,
	},
	{
		id = "ShoulderPod_L",
		name = "Schulter-Reaktor Links",
		offset = Vector3.new(-9.5, 12.5, 0),
		size = Vector3.new(5, 4.5, 5),
		color = Color3.fromRGB(215, 160, 50),
		maxHp = 95,
		value = 44,
		weight = 13,
	},
	{
		id = "ShoulderPod_R",
		name = "Schulter-Reaktor Rechts",
		offset = Vector3.new(9.5, 12.5, 0),
		size = Vector3.new(5, 4.5, 5),
		color = Color3.fromRGB(215, 160, 50),
		maxHp = 95,
		value = 44,
		weight = 13,
	},
	{
		id = "VentModule_T",
		name = "Kühler-Modul",
		offset = Vector3.new(0, 14.5, -3.5),
		size = Vector3.new(6, 3.5, 4),
		color = Color3.fromRGB(95, 145, 175),
		maxHp = 100,
		value = 48,
		weight = 14,
	},
	{
		id = "ChestHatch_F",
		name = "Brust-Luke",
		offset = Vector3.new(0, 10, 5.5),
		size = Vector3.new(5, 5, 2),
		color = Color3.fromRGB(220, 110, 45),
		maxHp = 110,
		value = 55,
		weight = 16,
	},
}

-- Rost-Krake (tools/titan/rostkrake.py): je Arm Wurzel A und Spitze B. Ohne A faellt B mit ab.
local KRAKE_GROUPS: { BreakGroupConfig } = {
	{
		id = "KrakeArm1A",
		name = "Fangarm 1",
		offset = Vector3.new(7.979, 6.969, 7.961),
		size = Vector3.new(6.5, 9.5, 6.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm1B",
		name = "Fangarm 1 Zange",
		offset = Vector3.new(14.504, 7.73, 9.936),
		size = Vector3.new(7, 13, 4),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
	{
		id = "KrakeArm2A",
		name = "Fangarm 2",
		offset = Vector3.new(11.894, 7.169, 0.344),
		size = Vector3.new(6.5, 9.5, 5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm2B",
		name = "Fangarm 2 Haken",
		offset = Vector3.new(17.283, 3.754, 0.888),
		size = Vector3.new(6, 6, 4),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
	{
		id = "KrakeArm3A",
		name = "Fangarm 3",
		offset = Vector3.new(9.738, 6.969, -5.701),
		size = Vector3.new(6.5, 9.5, 6.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm3B",
		name = "Fangarm 3 Haken",
		offset = Vector3.new(14.515, 5.135, -9.186),
		size = Vector3.new(6, 8, 5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
	{
		id = "KrakeArm4A",
		name = "Fangarm 4",
		offset = Vector3.new(3.137, 7.08, -11.201),
		size = Vector3.new(5.5, 9.5, 6.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm4B",
		name = "Fangarm 4 Haken",
		offset = Vector3.new(5.44, 3.908, -16.339),
		size = Vector3.new(4.5, 6, 6),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
	{
		id = "KrakeArm5A",
		name = "Fangarm 5",
		offset = Vector3.new(-3.736, 7.1, -11.044),
		size = Vector3.new(6.5, 9.5, 6.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm5B",
		name = "Fangarm 5 Haken",
		offset = Vector3.new(-4.935, 3.881, -16.572),
		size = Vector3.new(4, 6, 6),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
	{
		id = "KrakeArm6A",
		name = "Fangarm 6",
		offset = Vector3.new(-9.561, 6.996, -6.216),
		size = Vector3.new(6.5, 9.5, 6.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm6B",
		name = "Fangarm 6 Haken",
		offset = Vector3.new(-14.803, 5.132, -8.814),
		size = Vector3.new(6, 8, 4.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
	{
		id = "KrakeArm7A",
		name = "Fangarm 7",
		offset = Vector3.new(-11.85, 7.168, 0.974),
		size = Vector3.new(6.5, 9.5, 5.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm7B",
		name = "Fangarm 7 Haken",
		offset = Vector3.new(-17.339, 3.742, 0.88),
		size = Vector3.new(6, 6, 4),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
	{
		id = "KrakeArm8A",
		name = "Fangarm 8",
		offset = Vector3.new(-8.46, 7.003, 7.599),
		size = Vector3.new(7, 9.5, 6.5),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 85,
		value = 36,
		weight = 11,
	},
	{
		id = "KrakeArm8B",
		name = "Fangarm 8 Zange",
		offset = Vector3.new(-14.412, 7.729, 10.293),
		size = Vector3.new(7, 13, 4),
		color = Color3.fromRGB(242, 116, 31),
		maxHp = 55,
		value = 22,
		weight = 7,
	},
}

local function _extendGroups(
	base: { BreakGroupConfig },
	extras: { BreakGroupConfig },
	tint: Color3?
): { BreakGroupConfig }
	local out: { BreakGroupConfig } = {}
	for _, g in ipairs(base) do
		local copy = table.clone(g)
		if tint then
			copy.color = copy.color:Lerp(tint, 0.35)
		end
		table.insert(out, copy)
	end
	for _, e in ipairs(extras) do
		table.insert(out, e)
	end
	return table.freeze(out)
end

local MK2_EXTRAS: { BreakGroupConfig } = {
	{
		id = "GoldWing_L",
		name = "Goldene Schwinge Links",
		offset = Vector3.new(-13.5, 14, -3),
		size = Vector3.new(7, 5, 1.8),
		color = Color3.fromRGB(245, 200, 65),
		maxHp = 115,
		value = 65,
		weight = 14,
	},
	{
		id = "GoldWing_R",
		name = "Goldene Schwinge Rechts",
		offset = Vector3.new(13.5, 14, -3),
		size = Vector3.new(7, 5, 1.8),
		color = Color3.fromRGB(245, 200, 65),
		maxHp = 115,
		value = 65,
		weight = 14,
	},
	{
		id = "ClockGear_B",
		name = "Haupt-Zahnrad",
		offset = Vector3.new(0, 11.5, -5.5),
		size = Vector3.new(6.5, 6.5, 1.8),
		color = Color3.fromRGB(230, 175, 55),
		maxHp = 125,
		value = 72,
		weight = 15,
	},
	{
		id = "HaloCondenser",
		name = "Chrono-Kondensator",
		offset = Vector3.new(0, 20.5, 0),
		size = Vector3.new(5.5, 2.4, 5.5),
		color = Color3.fromRGB(255, 220, 110),
		maxHp = 130,
		value = 85,
		weight = 16,
	},
}

local MK3_EXTRAS: { BreakGroupConfig } = {
	{
		id = "DrillPod_L",
		name = "Tiefsee-Bohrer Links",
		offset = Vector3.new(-12.5, 5, 4),
		size = Vector3.new(4, 6, 4),
		color = Color3.fromRGB(165, 70, 235),
		maxHp = 130,
		value = 85,
		weight = 15,
	},
	{
		id = "DrillPod_R",
		name = "Tiefsee-Bohrer Rechts",
		offset = Vector3.new(12.5, 5, 4),
		size = Vector3.new(4, 6, 4),
		color = Color3.fromRGB(165, 70, 235),
		maxHp = 130,
		value = 85,
		weight = 15,
	},
	{
		id = "AbyssalDrum_L",
		name = "Reaktor-Trommel Links",
		offset = Vector3.new(-8.5, 15, -4),
		size = Vector3.new(4.5, 5.5, 4.5),
		color = Color3.fromRGB(100, 255, 95),
		maxHp = 140,
		value = 95,
		weight = 16,
	},
	{
		id = "AbyssalDrum_R",
		name = "Reaktor-Trommel Rechts",
		offset = Vector3.new(8.5, 15, -4),
		size = Vector3.new(4.5, 5.5, 4.5),
		color = Color3.fromRGB(100, 255, 95),
		maxHp = 140,
		value = 95,
		weight = 16,
	},
	{
		id = "CraneBeacon_T",
		name = "Abyssal-Kranmast",
		offset = Vector3.new(0, 21.5, -1),
		size = Vector3.new(4, 5, 4),
		color = Color3.fromRGB(195, 65, 255),
		maxHp = 155,
		value = 115,
		weight = 18,
	},
	{
		id = "CoreShield_F",
		name = "Front-Panzerklappe",
		offset = Vector3.new(0, 6.5, 6.5),
		size = Vector3.new(6, 4, 2.2),
		color = Color3.fromRGB(140, 50, 195),
		maxHp = 145,
		value = 105,
		weight = 17,
	},
}

local MK4_EXTRAS: { BreakGroupConfig } = {
	{
		id = "AbyssalFocus_L",
		name = "Plasma-Fokus Links",
		offset = Vector3.new(-12.5, 10.5, 3.5),
		size = Vector3.new(4.2, 5.5, 4.2),
		color = Color3.fromRGB(195, 75, 255),
		maxHp = 155,
		value = 115,
		weight = 16,
	},
	{
		id = "AbyssalFocus_R",
		name = "Plasma-Fokus Rechts",
		offset = Vector3.new(12.5, 10.5, 3.5),
		size = Vector3.new(4.2, 5.5, 4.2),
		color = Color3.fromRGB(195, 75, 255),
		maxHp = 155,
		value = 115,
		weight = 16,
	},
	{
		id = "PlasmaConduit_L",
		name = "Plasma-Leitung Links",
		offset = Vector3.new(-8.5, 16, -4.5),
		size = Vector3.new(4.5, 5.5, 4.5),
		color = Color3.fromRGB(165, 60, 235),
		maxHp = 165,
		value = 125,
		weight = 17,
	},
	{
		id = "PlasmaConduit_R",
		name = "Plasma-Leitung Rechts",
		offset = Vector3.new(8.5, 16, -4.5),
		size = Vector3.new(4.5, 5.5, 4.5),
		color = Color3.fromRGB(165, 60, 235),
		maxHp = 165,
		value = 125,
		weight = 17,
	},
	{
		id = "JuggernautChest_C",
		name = "Juggernaut-Brustpanzer",
		offset = Vector3.new(0, 7.5, 6.8),
		size = Vector3.new(6.8, 4.5, 2.5),
		color = Color3.fromRGB(145, 55, 210),
		maxHp = 175,
		value = 135,
		weight = 18,
	},
	{
		id = "JuggernautCrown",
		name = "Abyssal-Krone",
		offset = Vector3.new(0, 22, -1),
		size = Vector3.new(4.5, 5.2, 4.5),
		color = Color3.fromRGB(210, 95, 255),
		maxHp = 180,
		value = 145,
		weight = 19,
	},
}

local MK5_EXTRAS: { BreakGroupConfig } = {
	{
		id = "SolarReactor_L",
		name = "Solar-Reaktor Links",
		offset = Vector3.new(-13, 11, 3.5),
		size = Vector3.new(4.5, 6, 4.5),
		color = Color3.fromRGB(255, 206, 78),
		maxHp = 185,
		value = 155,
		weight = 17,
	},
	{
		id = "SolarReactor_R",
		name = "Solar-Reaktor Rechts",
		offset = Vector3.new(13, 11, 3.5),
		size = Vector3.new(4.5, 6, 4.5),
		color = Color3.fromRGB(255, 206, 78),
		maxHp = 185,
		value = 155,
		weight = 17,
	},
	{
		id = "SolarWing_L",
		name = "Solar-Schwinge Links",
		offset = Vector3.new(-14.5, 15.5, -3.5),
		size = Vector3.new(8, 5.5, 2),
		color = Color3.fromRGB(255, 190, 55),
		maxHp = 195,
		value = 165,
		weight = 18,
	},
	{
		id = "SolarWing_R",
		name = "Solar-Schwinge Rechts",
		offset = Vector3.new(14.5, 15.5, -3.5),
		size = Vector3.new(8, 5.5, 2),
		color = Color3.fromRGB(255, 190, 55),
		maxHp = 195,
		value = 165,
		weight = 18,
	},
	{
		id = "SolarAegis_F",
		name = "Solar-Aegis-Schild",
		offset = Vector3.new(0, 8, 7),
		size = Vector3.new(7.2, 5, 2.5),
		color = Color3.fromRGB(245, 175, 45),
		maxHp = 210,
		value = 180,
		weight = 19,
	},
	{
		id = "HeliosCrown_T",
		name = "Helios-Krone",
		offset = Vector3.new(0, 22.5, 0),
		size = Vector3.new(6, 3.5, 6),
		color = Color3.fromRGB(255, 225, 115),
		maxHp = 220,
		value = 195,
		weight = 20,
	},
}

TitanConfig.TITAN_CLASSES = table.freeze({
	MK1_RostKrake = table.freeze({
		id = "MK1_RostKrake" :: TitanClassId,
		tier = 1,
		displayName = "MK-I Rost-Krake",
		rarityLabel = "STANDARD",
		spawnWeight = 52,
		cashMultiplier = 1.0,
		anomalySpeed = 0.75,
		instantHorrorAlarm = false,
		minCoreMutation = "Normal" :: MutationId,
		accentColor = Color3.fromRGB(212, 155, 75),
		frameColor = Color3.fromRGB(62, 66, 74),
		breakGroups = table.freeze(KRAKE_GROUPS),
		rig = "Krake",
		coreOffset = Vector3.new(0, 8.6, 9.1),
	}),
	MK2_UhrwerkEngel = table.freeze({
		id = "MK2_UhrwerkEngel" :: TitanClassId,
		tier = 2,
		displayName = "MK-II Uhrwerk-Engel",
		rarityLabel = "SELTEN (1.5×)",
		spawnWeight = 24,
		cashMultiplier = 1.5,
		anomalySpeed = 1.25,
		instantHorrorAlarm = false,
		minCoreMutation = "Ueberladen" :: MutationId,
		accentColor = Color3.fromRGB(70, 165, 255),
		frameColor = Color3.fromRGB(56, 74, 108),
		breakGroups = _extendGroups(BASE_14_GROUPS, MK2_EXTRAS, Color3.fromRGB(70, 165, 255)),
	}),
	MK3_AbyssalColossus = table.freeze({
		id = "MK3_AbyssalColossus" :: TitanClassId,
		tier = 3,
		displayName = "MK-III Tiefsee-Riese",
		rarityLabel = "SEHR SELTEN (2.5×)",
		spawnWeight = 13,
		cashMultiplier = 2.5,
		anomalySpeed = 1.45,
		instantHorrorAlarm = true,
		minCoreMutation = "Radioaktiv" :: MutationId,
		accentColor = Color3.fromRGB(92, 214, 64),
		frameColor = Color3.fromRGB(28, 52, 34),
		breakGroups = _extendGroups(BASE_14_GROUPS, MK3_EXTRAS, Color3.fromRGB(92, 214, 64)),
	}),
	MK4_AbyssalJuggernaut = table.freeze({
		id = "MK4_AbyssalJuggernaut" :: TitanClassId,
		tier = 4,
		displayName = "MK-IV Tiefsee-Koloss",
		rarityLabel = "LEGENDÄR (TIER IV)",
		spawnWeight = 7,
		cashMultiplier = 3.5,
		anomalySpeed = 1.65,
		instantHorrorAlarm = true,
		minCoreMutation = "Radioaktiv" :: MutationId,
		accentColor = Color3.fromRGB(195, 75, 255),
		frameColor = Color3.fromRGB(34, 24, 48),
		breakGroups = _extendGroups(BASE_14_GROUPS, MK4_EXTRAS, Color3.fromRGB(195, 75, 255)),
	}),
	MK5_SolarBehemoth = table.freeze({
		id = "MK5_SolarBehemoth" :: TitanClassId,
		tier = 5,
		displayName = "MK-V Sonnen-Riese",
		rarityLabel = "MYTHISCH (TIER V)",
		spawnWeight = 4,
		cashMultiplier = 5.0,
		anomalySpeed = 1.85,
		instantHorrorAlarm = true,
		minCoreMutation = "Abyssal" :: MutationId,
		accentColor = Color3.fromRGB(255, 206, 78),
		frameColor = Color3.fromRGB(58, 44, 22),
		breakGroups = _extendGroups(BASE_14_GROUPS, MK5_EXTRAS, Color3.fromRGB(255, 206, 78)),
	}),
}) :: TitanClassMap

local _classRng = Random.new()

-- maxStage: so viele Stufen sind freigeschaltet (1 = nur die leichte Krake)
function TitanConfig.pickRandomClass(maxStage: number?): TitanClassDef
	local list: { TitanClassDef } = {
		TitanConfig.TITAN_CLASSES.MK1_RostKrake,
		TitanConfig.TITAN_CLASSES.MK2_UhrwerkEngel,
		TitanConfig.TITAN_CLASSES.MK3_AbyssalColossus,
		TitanConfig.TITAN_CLASSES.MK4_AbyssalJuggernaut,
		TitanConfig.TITAN_CLASSES.MK5_SolarBehemoth,
	}
	for index = #list, math.max(1, maxStage or #list) + 1, -1 do
		table.remove(list, index)
	end
	local total = 0
	for _, def in ipairs(list) do
		total += def.spawnWeight
	end
	local roll = _classRng:NextNumber(0, total)
	local acc = 0
	for _, def in ipairs(list) do
		acc += def.spawnWeight
		if roll <= acc then
			return def
		end
	end
	return TitanConfig.TITAN_CLASSES.MK1_RostKrake
end

TitanConfig.CORE_CONFIG = table.freeze({
	name = "Titan Core",
	offset = Vector3.new(0, 9.5, 0),
	size = Vector3.new(4, 4, 4),
	maxHp = 100,
	value = 250,
	weight = 18,
	passiveCashPerSec = 8,
}) :: CoreConfig

-- Winkel eines Docks auf der Insel. Halbe Teilung versetzt, damit bei 270 Grad (Pier) keines steht.
function TitanConfig.dockAngle(dockIndex: number): number
	return ((dockIndex - 0.5) / TitanConfig.DOCK_COUNT) * math.pi * 2
end

return TitanConfig
