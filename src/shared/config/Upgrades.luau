--!strict

export type UpgradeId =
	"CutterPower"
	| "CarryCapacity"
	| "WalkSpeed"
	| "DockShieldDuration"
	| "MagnetRadius"

export type UpgradeDefinition = {
	id: UpgradeId,
	displayName: string,
	unit: string,
	values: { number },
	costs: { number },
}

local ORDER_LIST: { UpgradeId } = {
	"CutterPower",
	"CarryCapacity",
	"WalkSpeed",
	"DockShieldDuration",
	"MagnetRadius",
}
local UPGRADE_ORDER: { UpgradeId } = table.freeze(ORDER_LIST)

local DEFINITIONS: { [UpgradeId]: UpgradeDefinition } = table.freeze({
	CutterPower = table.freeze({
		id = "CutterPower",
		displayName = "Stärke",
		unit = "DMG",
		values = table.freeze({
			25,
			40,
			60,
			90,
			130,
			185,
			260,
			360,
			440,
			540,
			660,
			800,
			960,
			1150,
			1380,
			1650,
		}),
		costs = table.freeze({
			0,
			50,
			140,
			320,
			700,
			1500,
			3600,
			8500,
			20000,
			40000,
			75000,
			130000,
			220000,
			360000,
			600000,
			1000000,
		}),
	}),
	CarryCapacity = table.freeze({
		id = "CarryCapacity",
		displayName = "Tasche",
		unit = "kg",
		values = table.freeze({
			30,
			50,
			75,
			110,
			160,
			230,
			320,
			440,
			580,
			750,
			950,
			1200,
			1500,
			1850,
			2250,
			2700,
		}),
		costs = table.freeze({
			0,
			60,
			160,
			380,
			820,
			1750,
			4000,
			9200,
			20000,
			40000,
			75000,
			130000,
			220000,
			360000,
			600000,
			1000000,
		}),
	}),
	WalkSpeed = table.freeze({
		id = "WalkSpeed",
		displayName = "Tempo",
		unit = "st/s",
		values = table.freeze({ 16, 18, 20, 22, 24, 27, 29, 31, 32, 33, 34, 35, 36, 37, 38, 39 }),
		costs = table.freeze({
			0,
			75,
			190,
			420,
			900,
			1900,
			4400,
			10000,
			20000,
			40000,
			75000,
			130000,
			220000,
			360000,
			600000,
			1000000,
		}),
	}),
	MagnetRadius = table.freeze({
		id = "MagnetRadius",
		displayName = "Magnet",
		unit = "studs",
		values = table.freeze({ 16, 19, 22, 26, 30, 35, 40, 46, 50, 54, 58, 62, 66, 70, 75, 80 }),
		costs = table.freeze({
			0,
			60,
			150,
			340,
			720,
			1500,
			3400,
			7800,
			20000,
			40000,
			75000,
			130000,
			220000,
			360000,
			600000,
			1000000,
		}),
	}),
	DockShieldDuration = table.freeze({
		id = "DockShieldDuration",
		displayName = "Shield",
		unit = "s",
		values = table.freeze({ 20, 30, 45, 60, 80, 110, 145, 185 }),
		costs = table.freeze({ 0, 100, 250, 550, 1150, 2400, 5200, 11500 }),
	}),
})

local Upgrades = {}
Upgrades.UPGRADE_ORDER = UPGRADE_ORDER
Upgrades.DEFINITIONS = DEFINITIONS

function Upgrades.isValidUpgradeId(id: string): boolean
	return DEFINITIONS[id :: UpgradeId] ~= nil
end

function Upgrades.getValue(id: UpgradeId, level: number): number
	local def = DEFINITIONS[id]
	local clamped = math.clamp(math.floor(level), 1, #def.values)
	return def.values[clamped]
end

function Upgrades.getNextCost(id: UpgradeId, level: number): number?
	local def = DEFINITIONS[id]
	local nextLevel = math.floor(level) + 1
	if nextLevel > #def.costs then
		return nil
	end
	return def.costs[nextLevel]
end

return Upgrades
