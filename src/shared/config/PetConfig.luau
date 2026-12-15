--!strict
-- Weltausbau W7: Begleiter. Nur Daten und reine Rechnung. Alles liegt als Zahl in
-- profile.questProgress: pet_<id> = Stufe (0 = noch nicht da), pet_active = Nummer in LIST.

export type PetDef = {
	id: string,
	name: string,
	stat: string,
	perLevel: number,
	-- Anzeige: "+x % Geld" (percent) oder "+x Kilo" (unit)
	label: string,
	percent: boolean,
	color: Color3,
	flies: boolean,
	needTitans: number,
	price: number,
	material: string,
	materialAmount: number,
}

local PetConfig = {}

PetConfig.MAX_LEVEL = 10

local function pet(
	id: string,
	name: string,
	stat: string,
	perLevel: number,
	label: string,
	percent: boolean,
	color: Color3,
	flies: boolean,
	needTitans: number,
	price: number,
	material: string,
	materialAmount: number
): PetDef
	return {
		id = id,
		name = name,
		stat = stat,
		perLevel = perLevel,
		label = label,
		percent = percent,
		color = color,
		flies = flies,
		needTitans = needTitans,
		price = price,
		material = material,
		materialAmount = materialAmount,
	}
end

local rgb = Color3.fromRGB
PetConfig.LIST = {
	pet("Zahni", "Zahni", "cash", 0.02, "Geld", true, rgb(255, 196, 40), false, 0, 5000, "gear", 5),
	pet(
		"Packo",
		"Packo",
		"carry",
		2,
		"Kilo Tasche",
		false,
		rgb(200, 130, 80),
		false,
		2,
		8000,
		"sand",
		8
	),
	pet(
		"Flitz",
		"Flitz",
		"speed",
		0.3,
		"Lauf-Tempo",
		false,
		rgb(80, 210, 255),
		true,
		3,
		15000,
		"sand",
		12
	),
	pet(
		"Schnippi",
		"Schnippi",
		"cut",
		0.02,
		"Schnitt",
		true,
		rgb(255, 90, 100),
		true,
		5,
		40000,
		"moor",
		12
	),
	pet(
		"Herzi",
		"Herzi",
		"health",
		4,
		"Leben",
		false,
		rgb(255, 130, 190),
		false,
		6,
		60000,
		"moor",
		18
	),
	pet(
		"Jaeger",
		"Schnuffel",
		"bounty",
		0.04,
		"Kopfgeld",
		true,
		rgb(140, 220, 110),
		false,
		8,
		120000,
		"gear",
		60
	),
	pet(
		"Schildi",
		"Schildi",
		"guard",
		0.01,
		"Schutz",
		true,
		rgb(130, 150, 220),
		false,
		12,
		250000,
		"boss",
		4
	),
	pet(
		"Goldi",
		"Goldi",
		"cash",
		0.03,
		"Geld",
		true,
		rgb(255, 230, 90),
		true,
		20,
		900000,
		"boss",
		12
	),
} :: { PetDef }

PetConfig.BY_ID = {} :: { [string]: PetDef }
for _, def in PetConfig.LIST do
	PetConfig.BY_ID[def.id] = def
end

function PetConfig.level(progress: { [string]: number }, id: string): number
	local value: any = progress["pet_" .. id]
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.clamp(math.floor(value), 0, PetConfig.MAX_LEVEL)
end

function PetConfig.active(progress: { [string]: number }): PetDef?
	local value: any = progress.pet_active
	local def = if type(value) == "number" then PetConfig.LIST[value] else nil
	return if def and PetConfig.level(progress, def.id) > 0 then def else nil
end

-- Bonus zaehlt nur fuer den Begleiter, der gerade dabei ist
function PetConfig.bonus(progress: { [string]: number }, stat: string): number
	local def = PetConfig.active(progress)
	if not def or def.stat ~= stat then
		return 0
	end
	return def.perLevel * PetConfig.level(progress, def.id)
end

-- Preis fuer den naechsten Schritt (Kauf bei Stufe 0, sonst Fuettern)
function PetConfig.cost(def: PetDef, level: number): (number?, string, number)
	if level >= PetConfig.MAX_LEVEL then
		return nil, def.material, 0
	end
	if level == 0 then
		return def.price, def.material, def.materialAmount
	end
	return math.floor(def.price * 0.3 * level * level),
		def.material,
		math.max(1, math.ceil(def.materialAmount * 0.3 * level))
end

return PetConfig
