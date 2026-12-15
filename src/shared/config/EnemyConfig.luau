--!strict
-- Weltausbau W2: Gegnerarten. Nur Daten. Verhalten steckt im EnemyService (server).
-- Jede Art hat: Aussehen (Teile), Verhalten, Warnzeichen (windup), Schwaeche (Text), Beute, Belohnung.

export type Behavior =
	"chaser"
	| "tank"
	| "swarm"
	| "jumper"
	| "charger"
	| "spitter"
	| "lurker"
	| "bloom"
	| "mender"
	| "thief"

export type PartSpec = {
	kind: "ball" | "block" | "cyl",
	size: Vector3,
	offset: Vector3,
	color: "body" | "accent" | "dark" | "glow",
}

export type EnemyDef = {
	id: string,
	name: string,
	zone: string,
	behavior: Behavior,
	hp: number,
	speed: number,
	-- Schaden je Treffer (nie ueber 20: kein Sofort-Tod)
	damage: number,
	-- Warnzeit vor dem Treffer in Sekunden (rotes Zeichen am Boden)
	windup: number,
	-- Reichweite des Treffers in Studs
	range: number,
	aggro: number,
	body: Color3,
	accent: Color3,
	parts: { PartSpec },
	lootName: string,
	lootValue: number,
	lootCount: number,
	-- Barbelohnung fuers Besiegen (mal Geld-Faktor der Zone, mal Spieler-Bonus)
	reward: number,
	respawn: number,
	count: number,
	-- Hinweis fuer Spieler (Schwaeche)
	weakness: string,
	-- wie viele gleichzeitig als Gruppe erscheinen (Schwarm)
	group: number,
}

local function part(
	kind: "ball" | "block" | "cyl",
	size: Vector3,
	offset: Vector3,
	color: "body" | "accent" | "dark" | "glow"
): PartSpec
	return { kind = kind, size = size, offset = offset, color = color }
end

local V = Vector3.new
local DEFS: { EnemyDef } = {
	{
		id = "SandSkitter",
		name = "Sandflitzer",
		zone = "GearDesert",
		behavior = "chaser",
		hp = 90,
		speed = 15,
		damage = 8,
		windup = 0.55,
		range = 5,
		aggro = 55,
		body = Color3.fromRGB(226, 170, 70),
		accent = Color3.fromRGB(255, 232, 150),
		parts = {
			part("ball", V(3.4, 2.4, 4.4), V(0, 0, 0), "body"),
			part("ball", V(1.6, 1.6, 1.6), V(0, 0.6, -2.4), "accent"),
			part("block", V(0.5, 2, 0.5), V(1.5, -1.2, 1), "dark"),
			part("block", V(0.5, 2, 0.5), V(-1.5, -1.2, 1), "dark"),
			part("block", V(0.5, 2, 0.5), V(1.5, -1.2, -1), "dark"),
			part("block", V(0.5, 2, 0.5), V(-1.5, -1.2, -1), "dark"),
		},
		lootName = "Sandflitzer-Teil",
		lootValue = 22,
		lootCount = 1,
		reward = 14,
		respawn = 25,
		count = 6,
		weakness = "Schnell, aber zerbrechlich: Schneide ihn, bevor er zuschlaegt.",
		group = 1,
	},
	{
		id = "CogBeetle",
		name = "Zahnrad-Kaefer",
		zone = "GearDesert",
		behavior = "tank",
		hp = 420,
		speed = 7,
		damage = 15,
		windup = 0.9,
		range = 7,
		aggro = 45,
		body = Color3.fromRGB(200, 98, 56),
		accent = Color3.fromRGB(226, 160, 48),
		parts = {
			part("ball", V(7, 4.4, 8.4), V(0, 0, 0), "body"),
			part("cyl", V(0.8, 6, 6), V(0, 2.4, 0), "accent"),
			part("ball", V(3, 3, 3), V(0, 0.4, -4.6), "dark"),
			part("block", V(1, 1, 2.4), V(1.4, 0.4, -6), "accent"),
			part("block", V(1, 1, 2.4), V(-1.4, 0.4, -6), "accent"),
		},
		lootName = "Kaefer-Zahnrad",
		lootValue = 60,
		lootCount = 2,
		reward = 55,
		respawn = 45,
		count = 3,
		weakness = "Langsam: laufe im Kreis und schneide, waehrend er zielt.",
		group = 1,
	},
	{
		id = "SpringJumper",
		name = "Sprungfeder",
		zone = "GearDesert",
		behavior = "jumper",
		hp = 140,
		speed = 9,
		damage = 12,
		windup = 0.8,
		range = 6,
		aggro = 60,
		body = Color3.fromRGB(110, 190, 230),
		accent = Color3.fromRGB(255, 255, 255),
		parts = {
			part("ball", V(3.6, 3.6, 3.6), V(0, 2.4, 0), "body"),
			part("cyl", V(4, 1.6, 1.6), V(0, 0.2, 0), "dark"),
			part("cyl", V(3, 2.2, 2.2), V(0, -0.8, 0), "accent"),
			part("ball", V(1, 1, 1), V(0.8, 3.1, -1.6), "glow"),
			part("ball", V(1, 1, 1), V(-0.8, 3.1, -1.6), "glow"),
		},
		lootName = "Sprungfeder",
		lootValue = 38,
		lootCount = 1,
		reward = 26,
		respawn = 30,
		count = 4,
		weakness = "Nach dem Sprung ist er kurz benommen: dann schneiden.",
		group = 1,
	},
	{
		id = "DustDevilBot",
		name = "Staubwirbel",
		zone = "GearDesert",
		behavior = "charger",
		hp = 180,
		speed = 10,
		damage = 14,
		windup = 0.95,
		range = 5,
		aggro = 60,
		body = Color3.fromRGB(180, 150, 110),
		accent = Color3.fromRGB(255, 120, 60),
		parts = {
			part("cyl", V(6, 4, 4), V(0, 3, 0), "body"),
			part("cyl", V(0.6, 6.4, 6.4), V(0, 0.6, 0), "dark"),
			part("cyl", V(0.6, 4.8, 4.8), V(0, 4.2, 0), "accent"),
			part("ball", V(1.2, 1.2, 1.2), V(0, 5.4, 0), "glow"),
		},
		lootName = "Wirbel-Kern",
		lootValue = 48,
		lootCount = 1,
		reward = 34,
		respawn = 35,
		count = 4,
		weakness = "Er rennt gerade aus: weiche zur Seite aus, dann hat er Pause.",
		group = 1,
	},
	{
		id = "ClockMender",
		name = "Uhrwerk-Heiler",
		zone = "GearDesert",
		behavior = "mender",
		hp = 110,
		speed = 8,
		damage = 0,
		windup = 1,
		range = 40,
		aggro = 40,
		body = Color3.fromRGB(240, 220, 150),
		accent = Color3.fromRGB(80, 220, 120),
		parts = {
			part("ball", V(3.4, 3.4, 3.4), V(0, 2.6, 0), "body"),
			part("cyl", V(0.5, 3, 3), V(0, 4.6, 0), "accent"),
			part("block", V(1.2, 2.4, 1.2), V(0, 0.4, 0), "dark"),
			part("ball", V(1, 1, 1), V(0, 2.8, -1.7), "glow"),
		},
		lootName = "Heiler-Uhr",
		lootValue = 52,
		lootCount = 1,
		reward = 40,
		respawn = 40,
		count = 2,
		weakness = "Heilt andere Gegner: zuerst ihn zerlegen.",
		group = 1,
	},
	{
		id = "SludgeCrawler",
		name = "Schlammkriecher",
		zone = "AcidSwamp",
		behavior = "swarm",
		hp = 60,
		speed = 11,
		damage = 6,
		windup = 0.5,
		range = 4.4,
		aggro = 50,
		body = Color3.fromRGB(96, 130, 60),
		accent = Color3.fromRGB(160, 240, 80),
		parts = {
			part("ball", V(2.6, 1.8, 3.4), V(0, 0, 0), "body"),
			part("ball", V(0.8, 0.8, 0.8), V(0.6, 0.6, -1.6), "glow"),
			part("ball", V(0.8, 0.8, 0.8), V(-0.6, 0.6, -1.6), "glow"),
		},
		lootName = "Schleim-Klumpen",
		lootValue = 34,
		lootCount = 1,
		reward = 10,
		respawn = 30,
		count = 3,
		weakness = "Kommen im Schwarm: weiche zurueck und schneide sie einzeln.",
		group = 3,
	},
	{
		id = "AcidSpitter",
		name = "Saeurespucker",
		zone = "AcidSwamp",
		behavior = "spitter",
		hp = 130,
		speed = 8,
		damage = 14,
		windup = 1.1,
		range = 28,
		aggro = 55,
		body = Color3.fromRGB(70, 150, 80),
		accent = Color3.fromRGB(190, 255, 60),
		parts = {
			part("ball", V(4, 4.4, 4), V(0, 2.2, 0), "body"),
			part("cyl", V(3, 1.4, 1.4), V(0, 3, -2.2), "dark"),
			part("ball", V(1.6, 1.6, 1.6), V(0, 3, -3.4), "glow"),
			part("block", V(0.8, 2.4, 0.8), V(1.2, -0.4, 0), "dark"),
			part("block", V(0.8, 2.4, 0.8), V(-1.2, -0.4, 0), "dark"),
		},
		lootName = "Saeure-Beutel",
		lootValue = 62,
		lootCount = 1,
		reward = 36,
		respawn = 35,
		count = 4,
		weakness = "Das rote Zeichen zeigt, wo es einschlaegt: einfach weitergehen.",
		group = 1,
	},
	{
		id = "BogLurker",
		name = "Moor-Lauerer",
		zone = "AcidSwamp",
		behavior = "lurker",
		hp = 240,
		speed = 12,
		damage = 16,
		windup = 0.7,
		range = 6,
		aggro = 18,
		body = Color3.fromRGB(60, 96, 70),
		accent = Color3.fromRGB(255, 240, 120),
		parts = {
			part("ball", V(5, 3.4, 6.4), V(0, 0, 0), "body"),
			part("block", V(3.6, 0.8, 1.2), V(0, -0.6, -3.4), "accent"),
			part("ball", V(1.1, 1.1, 1.1), V(1.4, 1.4, -2.6), "glow"),
			part("ball", V(1.1, 1.1, 1.1), V(-1.4, 1.4, -2.6), "glow"),
		},
		lootName = "Lauerer-Zahn",
		lootValue = 80,
		lootCount = 2,
		reward = 48,
		respawn = 45,
		count = 3,
		weakness = "Versteckt sich im Moor: achte auf Blasen am Boden.",
		group = 1,
	},
	{
		id = "ToxicBloom",
		name = "Giftbluete",
		zone = "AcidSwamp",
		behavior = "bloom",
		hp = 200,
		speed = 0,
		damage = 12,
		windup = 1.3,
		range = 13,
		aggro = 30,
		body = Color3.fromRGB(190, 70, 160),
		accent = Color3.fromRGB(255, 230, 90),
		parts = {
			part("cyl", V(5, 1.4, 1.4), V(0, 2.5, 0), "dark"),
			part("ball", V(5.6, 3, 5.6), V(0, 5.2, 0), "body"),
			part("ball", V(2.4, 2.4, 2.4), V(0, 6.4, 0), "accent"),
			part("ball", V(3, 1.6, 3), V(0, 0, 0), "dark"),
		},
		lootName = "Giftpollen",
		lootValue = 70,
		lootCount = 2,
		reward = 44,
		respawn = 50,
		count = 3,
		weakness = "Steht still: lauf aus dem roten Kreis, wenn er sich oeffnet.",
		group = 1,
	},
	{
		id = "MudThief",
		name = "Schlamm-Dieb",
		zone = "AcidSwamp",
		behavior = "thief",
		hp = 100,
		speed = 17,
		damage = 5,
		windup = 0.5,
		range = 4.6,
		aggro = 55,
		body = Color3.fromRGB(110, 90, 130),
		accent = Color3.fromRGB(255, 205, 60),
		parts = {
			part("ball", V(2.8, 3, 2.8), V(0, 1.8, 0), "body"),
			part("block", V(3.2, 1.8, 2.4), V(0, 0.2, 0), "dark"),
			part("block", V(2.4, 0.4, 2.4), V(0, 3.4, 0), "accent"),
			part("ball", V(0.8, 0.8, 0.8), V(0.6, 2.2, -1.3), "glow"),
			part("ball", V(0.8, 0.8, 0.8), V(-0.6, 2.2, -1.3), "glow"),
		},
		lootName = "Diebes-Beutel",
		lootValue = 66,
		lootCount = 1,
		reward = 30,
		respawn = 40,
		count = 3,
		weakness = "Klaut ein Beutestueck und flieht: erwische ihn, dann bekommst du es zurueck.",
		group = 1,
	},
}

local BY_ID: { [string]: EnemyDef } = {}
for _, def in DEFS do
	BY_ID[def.id] = def
end

local EnemyConfig = {}
EnemyConfig.LIST = table.freeze(DEFS)
EnemyConfig.BY_ID = table.freeze(BY_ID)
EnemyConfig.MAX_DAMAGE = 20

function EnemyConfig.forZone(zoneId: string): { EnemyDef }
	local out: { EnemyDef } = {}
	for _, def in DEFS do
		if def.zone == zoneId then
			table.insert(out, def)
		end
	end
	return out
end

return EnemyConfig
