--!strict
-- Weltausbau W4: Ausruestung und Material. Nur Daten und reine Rechnung.
-- Alles liegt als Zahl in profile.questProgress (Schema bleibt 6):
--   "gear_<id>" = Stufe 0..5, "mat_<id>" = Anzahl.

export type Material = { id: string, name: string, color: Color3 }

export type Piece = {
	id: string,
	name: string,
	-- was die Werte pro Stufe bedeuten
	stat: string,
	perLevel: number,
	text: string,
	material: string,
}

export type Cost = { cash: number, gear: number, material: string, amount: number }

local GearConfig = {}

GearConfig.MAX_LEVEL = 5
GearConfig.MATERIAL_CAP = 9999

GearConfig.RARITY = { "Gewoehnlich", "Selten", "Episch", "Legendaer", "Mythisch" }
GearConfig.RARITY_COLOR = {
	Color3.fromRGB(190, 200, 210),
	Color3.fromRGB(70, 170, 255),
	Color3.fromRGB(190, 100, 255),
	Color3.fromRGB(255, 175, 45),
	Color3.fromRGB(255, 80, 130),
}

GearConfig.MATERIALS = {
	{ id = "gear", name = "Zahnraeder", color = Color3.fromRGB(230, 190, 90) },
	{ id = "sand", name = "Wuestensand-Stahl", color = Color3.fromRGB(240, 170, 60) },
	{ id = "moor", name = "Moorharz", color = Color3.fromRGB(120, 220, 110) },
	{ id = "boss", name = "Boss-Splitter", color = Color3.fromRGB(255, 90, 140) },
} :: { Material }

GearConfig.PIECES = {
	{
		id = "blade",
		name = "Klinge",
		stat = "cut",
		perLevel = 0.06,
		text = "Schnitt-Kraft +%d%%",
		material = "sand",
	},
	{
		id = "pack",
		name = "Rucksack-Gurt",
		stat = "carry",
		perLevel = 6,
		text = "Traglast +%d kg",
		material = "sand",
	},
	{
		id = "boots",
		name = "Stiefel",
		stat = "speed",
		perLevel = 1,
		text = "Lauftempo +%d",
		material = "moor",
	},
	{
		id = "helmet",
		name = "Helm",
		stat = "guard",
		perLevel = 0.05,
		text = "Schaden an dir -%d%%",
		material = "moor",
	},
	{
		id = "armor",
		name = "Ruestung",
		stat = "health",
		perLevel = 15,
		text = "Leben +%d",
		material = "boss",
	},
	{
		id = "charm",
		name = "Gluecksbringer",
		stat = "bounty",
		perLevel = 0.1,
		text = "Geld von Gegnern und Bossen +%d%%",
		material = "boss",
	},
} :: { Piece }

-- Preise wachsen viel schneller als das Einkommen: die letzten Stufen sind Langzeitziele
local COSTS = {
	{ cash = 2000, gear = 5, amount = 3 },
	{ cash = 10000, gear = 15, amount = 8 },
	{ cash = 40000, gear = 40, amount = 18 },
	{ cash = 150000, gear = 90, amount = 35 },
	{ cash = 500000, gear = 200, amount = 70 },
}
-- Boss-Splitter sind selten
local BOSS_AMOUNT = { 2, 4, 8, 14, 24 }

-- alle Teile mindestens auf dieser Stufe: so viel mehr Geld
GearConfig.SET_BONUS = { { level = 2, cash = 0.05 }, { level = 4, cash = 0.1 } }

GearConfig.BY_ID = {} :: { [string]: Piece }
for _, piece in GearConfig.PIECES do
	GearConfig.BY_ID[piece.id] = piece
end

local function _number(progress: { [string]: number }, key: string): number
	local value = progress[key]
	if type(value) ~= "number" or value ~= value or value < 0 then
		return 0
	end
	return math.floor(value)
end

function GearConfig.level(progress: { [string]: number }, pieceId: string): number
	return math.min(GearConfig.MAX_LEVEL, _number(progress, "gear_" .. pieceId))
end

function GearConfig.material(progress: { [string]: number }, materialId: string): number
	return _number(progress, "mat_" .. materialId)
end

function GearConfig.addMaterial(
	progress: { [string]: number },
	materialId: string,
	amount: number
): ()
	if amount > 0 then
		progress["mat_" .. materialId] =
			math.min(GearConfig.MATERIAL_CAP, GearConfig.material(progress, materialId) + amount)
	end
end

-- Kosten fuer die naechste Stufe, nil wenn fertig ausgebaut
function GearConfig.cost(pieceId: string, currentLevel: number): Cost?
	local piece = GearConfig.BY_ID[pieceId]
	local row = COSTS[currentLevel + 1]
	if not piece or not row then
		return nil
	end
	return {
		cash = row.cash,
		gear = row.gear,
		material = piece.material,
		amount = if piece.material == "boss" then BOSS_AMOUNT[currentLevel + 1] else row.amount,
	}
end

function GearConfig.bonus(progress: { [string]: number }, stat: string): number
	local total = 0
	for _, piece in GearConfig.PIECES do
		if piece.stat == stat then
			total += piece.perLevel * GearConfig.level(progress, piece.id)
		end
	end
	return total
end

function GearConfig.setBonus(progress: { [string]: number }): number
	local lowest = GearConfig.MAX_LEVEL
	for _, piece in GearConfig.PIECES do
		lowest = math.min(lowest, GearConfig.level(progress, piece.id))
	end
	local cash = 0
	for _, tier in GearConfig.SET_BONUS do
		if lowest >= tier.level then
			cash = tier.cash
		end
	end
	return cash
end

return GearConfig
