--!strict
-- Weltausbau W6: Zeit-Beschleuniger und Wachstumspakete. Nur Daten und reine Rechnung.
-- Alles liegt als Zahl in profile.questProgress (Schema bleibt 6):
--   boost_cash_until / boost_cut_until = Ende als os.time(), growth_<n> = 1 nach dem Erhalt.
-- Artikel-Nummern stehen in Monetization.DEV_PRODUCTS (0 = noch nicht angelegt).

export type Kind = "cash" | "cut"

export type BoostDef = {
	key: string,
	kind: Kind,
	name: string,
	seconds: number,
}

export type GrowthDef = {
	key: string,
	flag: string,
	name: string,
	needTitans: number,
	cash: number,
	materials: { [string]: number },
}

local BoostConfig = {}

-- Ein Beschleuniger verdoppelt. Zweimal kaufen verlaengert nur, verdoppelt nicht noch einmal.
BoostConfig.MULTIPLIER = 2
BoostConfig.MAX_SECONDS = 24 * 3600

BoostConfig.BOOSTS = {
	{ key = "BoostCash30", kind = "cash", name = "2× Geld, 30 Minuten", seconds = 1800 },
	{ key = "BoostCash120", kind = "cash", name = "2× Geld, 2 Stunden", seconds = 7200 },
	{ key = "BoostCut30", kind = "cut", name = "2× Schnitt, 30 Minuten", seconds = 1800 },
	{ key = "BoostCut120", kind = "cut", name = "2× Schnitt, 2 Stunden", seconds = 7200 },
} :: { BoostDef }

BoostConfig.GROWTH = {
	{
		key = "Growth1",
		flag = "growth_1",
		name = "Wachstumspaket 1",
		needTitans = 5,
		cash = 25000,
		materials = { gear = 30 },
	},
	{
		key = "Growth2",
		flag = "growth_2",
		name = "Wachstumspaket 2",
		needTitans = 12,
		cash = 150000,
		materials = { sand = 30, moor = 30 },
	},
	{
		key = "Growth3",
		flag = "growth_3",
		name = "Wachstumspaket 3",
		needTitans = 20,
		cash = 600000,
		materials = { boss = 10 },
	},
} :: { GrowthDef }

local function _until(progress: { [string]: number }, kind: Kind): number
	local value: any = progress["boost_" .. kind .. "_until"]
	return if type(value) == "number" and value == value then value else 0
end

function BoostConfig.remaining(progress: { [string]: number }, kind: Kind, now: number): number
	return math.clamp(_until(progress, kind) - now, 0, BoostConfig.MAX_SECONDS)
end

function BoostConfig.multiplier(progress: { [string]: number }, kind: Kind, now: number): number
	return if BoostConfig.remaining(progress, kind, now) > 0 then BoostConfig.MULTIPLIER else 1
end

function BoostConfig.extend(
	progress: { [string]: number },
	kind: Kind,
	seconds: number,
	now: number
): number
	local total =
		math.min(BoostConfig.remaining(progress, kind, now) + seconds, BoostConfig.MAX_SECONDS)
	progress["boost_" .. kind .. "_until"] = now + total
	return total
end

function BoostConfig.find(key: string): (BoostDef?, GrowthDef?)
	for _, def in BoostConfig.BOOSTS do
		if def.key == key then
			return def, nil
		end
	end
	for _, def in BoostConfig.GROWTH do
		if def.key == key then
			return nil, def
		end
	end
	return nil, nil
end

return BoostConfig
