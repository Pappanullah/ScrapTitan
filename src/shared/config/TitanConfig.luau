--!strict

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

local TitanConfig = {}

TitanConfig.MAX_CUT_REACH = 16
TitanConfig.CUT_COOLDOWN = 0.35
TitanConfig.CORE_EXPOSE_RATIO = 0.70
TitanConfig.MAX_TITAN_LIFETIME = 300
TitanConfig.COLLAPSE_RESPAWN_DELAY = 12
TitanConfig.PIT_CENTER = Vector3.new(0, 0.5, 0)
TitanConfig.PIT_RADIUS = 58
TitanConfig.DOCK_RADIUS = 82
TitanConfig.DOCK_HEIGHT = 8
TitanConfig.DOCK_COUNT = 12
TitanConfig.SOCKET_COUNT = 3

-- Phase 2b: Chaos, Klau & Horror-Light
TitanConfig.MAGNET_SNATCH_COOLDOWN = 12
TitanConfig.MAGNET_SNATCH_REACH = 22
TitanConfig.SNATCH_IMMUNITY_DURATION = 2.0
TitanConfig.CORE_CARRY_SLOW_MULTIPLIER = 0.75
TitanConfig.DOCK_KO_SHIELD_OUTAGE = 20
TitanConfig.DOCK_OVERCHARGE_MULTIPLIER = 2
TitanConfig.ANOMALY_PATROL_RADIUS = 24
TitanConfig.ANOMALY_CONE_RANGE = 30
TitanConfig.ANOMALY_CONE_HALF_ANGLE_DEG = 22
TitanConfig.ANOMALY_EXPOSURE_LIMIT = 1.5

TitanConfig.BREAK_GROUPS = table.freeze({
	-- Beine (unten, leicht erreichbar)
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
	-- Torso / Rippen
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
	-- Arme & Schultern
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
	-- Oberer Rumpf / Lüfter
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
})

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
