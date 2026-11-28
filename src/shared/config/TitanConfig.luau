--!strict

local MutationConfig = require(script.Parent:WaitForChild("MutationConfig"))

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

export type TitanClassId = "MK1_RostKrake" | "MK2_UhrwerkEngel" | "MK3_AbyssalColossus"

export type TitanClassDef = {
	id: TitanClassId,
	displayName: string,
	rarityLabel: string,
	spawnWeight: number,
	cashMultiplier: number,
	anomalySpeed: number,
	instantHorrorAlarm: boolean,
	minCoreMutation: MutationConfig.MutationId,
	accentColor: Color3,
	frameColor: Color3,
	breakGroups: { BreakGroupConfig },
}

local TitanConfig = {}

-- Overhaul 1: 350x350 3-Ebenen-Welt
TitanConfig.MAX_CUT_REACH = 18
TitanConfig.CUT_COOLDOWN = 0.35
TitanConfig.CORE_EXPOSE_RATIO = 0.70
TitanConfig.MAX_TITAN_LIFETIME = 240
TitanConfig.COLLAPSE_WARNING_SECONDS = 20
TitanConfig.COLLAPSE_RESPAWN_DELAY = 12
TitanConfig.PIT_CENTER = Vector3.new(0, 1.8, 0)
TitanConfig.PIT_RADIUS = 105
TitanConfig.DOCK_RADIUS = 136
TitanConfig.DOCK_HEIGHT = 18
TitanConfig.DOCK_COUNT = 12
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

local BASE_14_GROUPS: { BreakGroupConfig } = {
	{ id = "LegArmor_L", name = "Linke Beinpanzerung", offset = Vector3.new(-6, 3.5, 2.5), size = Vector3.new(4, 5, 4), color = Color3.fromRGB(140, 145, 152), maxHp = 45, value = 18, weight = 6 },
	{ id = "LegArmor_R", name = "Rechte Beinpanzerung", offset = Vector3.new(6, 3.5, 2.5), size = Vector3.new(4, 5, 4), color = Color3.fromRGB(140, 145, 152), maxHp = 45, value = 18, weight = 6 },
	{ id = "KneeCoil_L", name = "Linke Knie-Spule", offset = Vector3.new(-6, 4, -2.5), size = Vector3.new(3.5, 4, 3.5), color = Color3.fromRGB(205, 130, 60), maxHp = 55, value = 24, weight = 8 },
	{ id = "KneeCoil_R", name = "Rechte Knie-Spule", offset = Vector3.new(6, 4, -2.5), size = Vector3.new(3.5, 4, 3.5), color = Color3.fromRGB(205, 130, 60), maxHp = 55, value = 24, weight = 8 },
	{ id = "RibPlate_FL", name = "Front-Rippe Links", offset = Vector3.new(-4, 8.5, 5), size = Vector3.new(4.5, 5, 2.5), color = Color3.fromRGB(118, 125, 135), maxHp = 70, value = 30, weight = 10 },
	{ id = "RibPlate_FR", name = "Front-Rippe Rechts", offset = Vector3.new(4, 8.5, 5), size = Vector3.new(4.5, 5, 2.5), color = Color3.fromRGB(118, 125, 135), maxHp = 70, value = 30, weight = 10 },
	{ id = "FuelTank_BL", name = "Treibstofftank Links", offset = Vector3.new(-4, 9, -5.5), size = Vector3.new(4, 5.5, 3), color = Color3.fromRGB(185, 85, 55), maxHp = 80, value = 36, weight = 11 },
	{ id = "FuelTank_BR", name = "Treibstofftank Rechts", offset = Vector3.new(4, 9, -5.5), size = Vector3.new(4, 5.5, 3), color = Color3.fromRGB(185, 85, 55), maxHp = 80, value = 36, weight = 11 },
	{ id = "Forearm_L", name = "Linker Greifarm", offset = Vector3.new(-10.5, 7, 1), size = Vector3.new(3.5, 6, 3.5), color = Color3.fromRGB(160, 165, 170), maxHp = 65, value = 28, weight = 9 },
	{ id = "Forearm_R", name = "Rechter Greifarm", offset = Vector3.new(10.5, 7, 1), size = Vector3.new(3.5, 6, 3.5), color = Color3.fromRGB(160, 165, 170), maxHp = 65, value = 28, weight = 9 },
	{ id = "ShoulderPod_L", name = "Schulter-Reaktor Links", offset = Vector3.new(-9.5, 12.5, 0), size = Vector3.new(5, 4.5, 5), color = Color3.fromRGB(215, 160, 50), maxHp = 95, value = 44, weight = 13 },
	{ id = "ShoulderPod_R", name = "Schulter-Reaktor Rechts", offset = Vector3.new(9.5, 12.5, 0), size = Vector3.new(5, 4.5, 5), color = Color3.fromRGB(215, 160, 50), maxHp = 95, value = 44, weight = 13 },
	{ id = "VentModule_T", name = "Kühler-Modul", offset = Vector3.new(0, 14.5, -3.5), size = Vector3.new(6, 3.5, 4), color = Color3.fromRGB(95, 145, 175), maxHp = 100, value = 48, weight = 14 },
	{ id = "ChestHatch_F", name = "Brust-Luke", offset = Vector3.new(0, 10, 5.5), size = Vector3.new(5, 5, 2), color = Color3.fromRGB(220, 110, 45), maxHp = 110, value = 55, weight = 16 },
}

local function _extendGroups(base: { BreakGroupConfig }, extras: { BreakGroupConfig }, tint: Color3?): { BreakGroupConfig }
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
	{ id = "GoldWing_L", name = "Goldene Schwinge Links", offset = Vector3.new(-13.5, 14, -3), size = Vector3.new(7, 5, 1.8), color = Color3.fromRGB(245, 200, 65), maxHp = 115, value = 65, weight = 14 },
	{ id = "GoldWing_R", name = "Goldene Schwinge Rechts", offset = Vector3.new(13.5, 14, -3), size = Vector3.new(7, 5, 1.8), color = Color3.fromRGB(245, 200, 65), maxHp = 115, value = 65, weight = 14 },
	{ id = "ClockGear_B", name = "Haupt-Zahnrad", offset = Vector3.new(0, 11.5, -5.5), size = Vector3.new(6.5, 6.5, 1.8), color = Color3.fromRGB(230, 175, 55), maxHp = 125, value = 72, weight = 15 },
	{ id = "HaloCondenser", name = "Chrono-Kondensator", offset = Vector3.new(0, 20.5, 0), size = Vector3.new(5.5, 2.4, 5.5), color = Color3.fromRGB(255, 220, 110), maxHp = 130, value = 85, weight = 16 },
}

local MK3_EXTRAS: { BreakGroupConfig } = {
	{ id = "DrillPod_L", name = "Tiefsee-Bohrer Links", offset = Vector3.new(-12.5, 5, 4), size = Vector3.new(4, 6, 4), color = Color3.fromRGB(165, 70, 235), maxHp = 130, value = 85, weight = 15 },
	{ id = "DrillPod_R", name = "Tiefsee-Bohrer Rechts", offset = Vector3.new(12.5, 5, 4), size = Vector3.new(4, 6, 4), color = Color3.fromRGB(165, 70, 235), maxHp = 130, value = 85, weight = 15 },
	{ id = "AbyssalDrum_L", name = "Reaktor-Trommel Links", offset = Vector3.new(-8.5, 15, -4), size = Vector3.new(4.5, 5.5, 4.5), color = Color3.fromRGB(100, 255, 95), maxHp = 140, value = 95, weight = 16 },
	{ id = "AbyssalDrum_R", name = "Reaktor-Trommel Rechts", offset = Vector3.new(8.5, 15, -4), size = Vector3.new(4.5, 5.5, 4.5), color = Color3.fromRGB(100, 255, 95), maxHp = 140, value = 95, weight = 16 },
	{ id = "CraneBeacon_T", name = "Abyssal-Kranmast", offset = Vector3.new(0, 21.5, -1), size = Vector3.new(4, 5, 4), color = Color3.fromRGB(195, 65, 255), maxHp = 155, value = 115, weight = 18 },
	{ id = "CoreShield_F", name = "Front-Panzerklappe", offset = Vector3.new(0, 6.5, 6.5), size = Vector3.new(6, 4, 2.2), color = Color3.fromRGB(140, 50, 195), maxHp = 145, value = 105, weight = 17 },
}

TitanConfig.TITAN_CLASSES = table.freeze({
	MK1_RostKrake = table.freeze({
		id = "MK1_RostKrake",
		displayName = "MK-I Rost-Krake",
		rarityLabel = "STANDARD",
		spawnWeight = 65,
		cashMultiplier = 1.0,
		anomalySpeed = 0.75,
		instantHorrorAlarm = false,
		minCoreMutation = "Normal",
		accentColor = Color3.fromRGB(212, 155, 75),
		frameColor = Color3.fromRGB(62, 66, 74),
		breakGroups = table.freeze(BASE_14_GROUPS),
	}),
	MK2_UhrwerkEngel = table.freeze({
		id = "MK2_UhrwerkEngel",
		displayName = "MK-II Uhrwerk-Engel",
		rarityLabel = "SELTEN (1.5×)",
		spawnWeight = 25,
		cashMultiplier = 1.5,
		anomalySpeed = 1.25,
		instantHorrorAlarm = false,
		minCoreMutation = "Ueberladen",
		accentColor = Color3.fromRGB(245, 200, 65),
		frameColor = Color3.fromRGB(92, 82, 58),
		breakGroups = _extendGroups(BASE_14_GROUPS, MK2_EXTRAS, Color3.fromRGB(245, 200, 65)),
	}),
	MK3_AbyssalColossus = table.freeze({
		id = "MK3_AbyssalColossus",
		displayName = "MK-III Abyssal Colossus",
		rarityLabel = "SEHR SELTEN (2.5×)",
		spawnWeight = 10,
		cashMultiplier = 2.5,
		anomalySpeed = 1.45,
		instantHorrorAlarm = true,
		minCoreMutation = "Radioaktiv",
		accentColor = Color3.fromRGB(190, 55, 255),
		frameColor = Color3.fromRGB(40, 32, 54),
		breakGroups = _extendGroups(BASE_14_GROUPS, MK3_EXTRAS, Color3.fromRGB(170, 60, 235)),
	}),
}) :: { [TitanClassId]: TitanClassDef }

local _classRng = Random.new()

function TitanConfig.pickRandomClass(): TitanClassDef
	local list: { TitanClassDef } = {
		TitanConfig.TITAN_CLASSES.MK1_RostKrake,
		TitanConfig.TITAN_CLASSES.MK2_UhrwerkEngel,
		TitanConfig.TITAN_CLASSES.MK3_AbyssalColossus,
	}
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

return TitanConfig
