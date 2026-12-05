--!strict

local RelicConfig = {}

export type RelicId = "PlasmaKondensator" | "GravitationsGurt" | "SaeureSchild" | "AbyssalLinse"
export type RelicRarity = "Common" | "Rare" | "Epic" | "Mythic"
export type PerkType = "cutDamageMult" | "walkSpeedBonus" | "cashMult" | "passiveMult"

export type RelicDef = {
	id: RelicId,
	name: string,
	perkType: PerkType,
	baseValue: number,
	descFormat: string,
}

RelicConfig.CRAFT_COST = 600
RelicConfig.MAX_EQUIPPED = 3

RelicConfig.TYPES = table.freeze({
	PlasmaKondensator = table.freeze({
		id = "PlasmaKondensator",
		name = "Plasma-Kondensator",
		perkType = "cutDamageMult",
		baseValue = 0.08,
		descFormat = "+%d%% Schnitt-Schaden",
	}),
	GravitationsGurt = table.freeze({
		id = "GravitationsGurt",
		name = "Gravitations-Gurt",
		perkType = "walkSpeedBonus",
		baseValue = 1.5,
		descFormat = "+%.1f Lauftempo",
	}),
	SaeureSchild = table.freeze({
		id = "SaeureSchild",
		name = "Säure-Schild",
		perkType = "cashMult",
		baseValue = 0.08,
		descFormat = "+%d%% Cash-Multi",
	}),
	AbyssalLinse = table.freeze({
		id = "AbyssalLinse",
		name = "Abyssal-Linse",
		perkType = "passiveMult",
		baseValue = 0.10,
		descFormat = "+%d%% Passiv-Cash",
	}),
}) :: { [RelicId]: RelicDef }

local typeOrder: { RelicId } = {
	"PlasmaKondensator" :: RelicId,
	"GravitationsGurt" :: RelicId,
	"SaeureSchild" :: RelicId,
	"AbyssalLinse" :: RelicId,
}
RelicConfig.TYPE_ORDER = table.freeze(typeOrder) :: { RelicId }

RelicConfig.RARITIES = table.freeze({
	{
		rarity = "Common" :: RelicRarity,
		weight = 55,
		mult = 1.0,
		color = Color3.fromRGB(165, 175, 190),
	},
	{
		rarity = "Rare" :: RelicRarity,
		weight = 28,
		mult = 1.6,
		color = Color3.fromRGB(65, 185, 255),
	},
	{
		rarity = "Epic" :: RelicRarity,
		weight = 13,
		mult = 2.4,
		color = Color3.fromRGB(0, 240, 255),
	},
	{
		rarity = "Mythic" :: RelicRarity,
		weight = 4,
		mult = 3.5,
		color = Color3.fromRGB(205, 65, 255),
	},
})

local _rng = Random.new()

function RelicConfig.rollRelic(): (RelicDef, RelicRarity, number, Color3)
	local idx = _rng:NextInteger(1, #RelicConfig.TYPE_ORDER)
	local rId = RelicConfig.TYPE_ORDER[idx]
	local def = RelicConfig.TYPES[rId :: RelicId]

	local totalW = 0
	for _, r in ipairs(RelicConfig.RARITIES) do
		totalW += r.weight
	end
	local roll = _rng:NextNumber(0, totalW)
	local acc = 0
	local chosen = RelicConfig.RARITIES[1]
	for _, r in ipairs(RelicConfig.RARITIES) do
		acc += r.weight
		if roll <= acc then
			chosen = r
			break
		end
	end

	local val = math.round(def.baseValue * chosen.mult * 100) / 100
	return def, chosen.rarity, val, chosen.color
end

function RelicConfig.getPerkSummary(relicId: string, perkValue: number): string
	local def = RelicConfig.TYPES[relicId :: RelicId]
	if not def then
		return ""
	end
	if def.perkType == "walkSpeedBonus" then
		return string.format(def.descFormat, perkValue)
	end
	return string.format(def.descFormat, math.round(perkValue * 100))
end

return RelicConfig
