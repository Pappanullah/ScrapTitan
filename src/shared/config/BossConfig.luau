--!strict
-- Weltausbau W3: Bosse mit drei Phasen. Nur Daten; Verhalten in BossService.
-- Angriffe: slam (Kreis beim Ziel), rain (viele Kreise), line (Strahl zum Ziel),
-- wave (Bodenwelle ueber die ganze Arena: springen!), summon (Helfer).

export type Attack = {
	kind: string,
	windup: number,
	damage: number,
	radius: number,
	count: number,
	enemyId: string?,
}

export type Phase = {
	-- beginnt, sobald Leben <= threshold (Anteil)
	threshold: number,
	name: string,
	cooldown: number,
	attacks: { Attack },
}

export type BossDef = {
	id: string,
	name: string,
	zone: string,
	hp: number,
	body: Color3,
	accent: Color3,
	shape: string,
	reward: number,
	firstBonus: number,
	lootName: string,
	lootValue: number,
	lootCount: number,
	respawn: number,
	phases: { Phase },
}

local function attack(
	kind: string,
	windup: number,
	damage: number,
	radius: number,
	count: number,
	enemyId: string?
): Attack
	return {
		kind = kind,
		windup = windup,
		damage = damage,
		radius = radius,
		count = count,
		enemyId = enemyId,
	}
end

local BossConfig = {}

-- so viel nimmt ein Treffer hoechstens
BossConfig.MAX_DAMAGE = 30

BossConfig.LIST = {
	{
		id = "Boss_RustKraken",
		name = "Tiefen-Krake",
		zone = "Harbor",
		hp = 9000,
		body = Color3.fromRGB(196, 84, 60),
		accent = Color3.fromRGB(255, 190, 60),
		shape = "kraken",
		reward = 500,
		firstBonus = 2000,
		lootName = "Kraken-Niete",
		lootValue = 150,
		lootCount = 3,
		respawn = 120,
		phases = {
			{
				threshold = 1,
				name = "Tentakel",
				cooldown = 3.2,
				attacks = { attack("slam", 1.2, 16, 8, 1), attack("line", 1.1, 18, 5, 1) },
			},
			{
				threshold = 0.66,
				name = "Tintenregen",
				cooldown = 2.8,
				attacks = { attack("rain", 1.4, 16, 6, 6), attack("slam", 1.1, 18, 8, 1) },
			},
			{
				threshold = 0.33,
				name = "Sturmflut",
				cooldown = 2.4,
				attacks = { attack("wave", 1.6, 22, 26, 1), attack("rain", 1.2, 18, 6, 8) },
			},
		},
	},
	{
		id = "Boss_ClockworkSphinx",
		name = "Uhrwerk-Sphinx",
		zone = "GearDesert",
		hp = 18000,
		body = Color3.fromRGB(226, 170, 60),
		accent = Color3.fromRGB(60, 200, 255),
		shape = "sphinx",
		reward = 900,
		firstBonus = 4000,
		lootName = "Sphinx-Zahnrad",
		lootValue = 250,
		lootCount = 3,
		respawn = 150,
		phases = {
			{
				threshold = 1,
				name = "Zeiger",
				cooldown = 3,
				attacks = { attack("line", 1.1, 18, 6, 1), attack("slam", 1.2, 20, 9, 1) },
			},
			{
				threshold = 0.66,
				name = "Uhrwerk",
				cooldown = 2.7,
				attacks = {
					attack("summon", 1.0, 0, 0, 3, "SandSkitter"),
					attack("line", 1.0, 20, 6, 1),
					attack("rain", 1.3, 18, 6, 5),
				},
			},
			{
				threshold = 0.33,
				name = "Mitternacht",
				cooldown = 2.2,
				attacks = {
					attack("wave", 1.6, 24, 28, 1),
					attack("rain", 1.1, 20, 6, 9),
					attack("line", 0.9, 22, 6, 1),
				},
			},
		},
	},
	{
		id = "Boss_BogMother",
		name = "Moor-Mutter",
		zone = "AcidSwamp",
		hp = 30000,
		body = Color3.fromRGB(70, 130, 80),
		accent = Color3.fromRGB(190, 90, 255),
		shape = "bog",
		reward = 1800,
		firstBonus = 8000,
		lootName = "Mutter-Spore",
		lootValue = 400,
		lootCount = 3,
		respawn = 180,
		phases = {
			{
				threshold = 1,
				name = "Schlamm",
				cooldown = 3,
				attacks = { attack("slam", 1.2, 20, 9, 1), attack("rain", 1.4, 18, 6, 5) },
			},
			{
				threshold = 0.66,
				name = "Brut",
				cooldown = 2.6,
				attacks = {
					attack("summon", 1.0, 0, 0, 4, "SludgeCrawler"),
					attack("rain", 1.2, 20, 6, 8),
					attack("line", 1.0, 22, 6, 1),
				},
			},
			{
				threshold = 0.33,
				name = "Gift-Zorn",
				cooldown = 2.1,
				attacks = {
					attack("wave", 1.5, 26, 28, 1),
					attack("rain", 1.0, 22, 7, 10),
					attack("slam", 0.9, 24, 10, 1),
				},
			},
		},
	},
	{
		id = "Boss_FrostForeman",
		name = "Frost-Vorarbeiter",
		zone = "IceFactory",
		hp = 48000,
		body = Color3.fromRGB(130, 160, 200),
		accent = Color3.fromRGB(90, 230, 255),
		shape = "golem",
		reward = 3200,
		firstBonus = 14000,
		lootName = "Vorarbeiter-Helm",
		lootValue = 650,
		lootCount = 3,
		respawn = 200,
		phases = {
			{
				threshold = 1,
				name = "Schichtbeginn",
				cooldown = 3,
				attacks = {
					attack("slam", 1.2, 22, 10, 1),
					attack("line", 1.1, 20, 7, 1),
				},
			},
			{
				threshold = 0.66,
				name = "Ueberstunden",
				cooldown = 2.6,
				attacks = {
					attack("summon", 1.0, 0, 0, 3, "SkidBot"),
					attack("rain", 1.3, 20, 6, 8),
				},
			},
			{
				threshold = 0.33,
				name = "Kaelteschock",
				cooldown = 2.1,
				attacks = {
					attack("wave", 1.5, 26, 28, 1),
					attack("line", 0.9, 24, 8, 1),
					attack("rain", 1.0, 22, 7, 10),
				},
			},
		},
	},
	{
		id = "Boss_MagmaSmith",
		name = "Magma-Schmied",
		zone = "LavaForge",
		hp = 75000,
		body = Color3.fromRGB(90, 60, 66),
		accent = Color3.fromRGB(255, 130, 30),
		shape = "smith",
		reward = 5200,
		firstBonus = 22000,
		lootName = "Schmiede-Glut",
		lootValue = 1000,
		lootCount = 3,
		respawn = 220,
		phases = {
			{
				threshold = 1,
				name = "Hammerschlag",
				cooldown = 2.9,
				attacks = {
					attack("slam", 1.1, 24, 10, 1),
					attack("wave", 1.6, 24, 26, 1),
				},
			},
			{
				threshold = 0.66,
				name = "Funkenflug",
				cooldown = 2.5,
				attacks = {
					attack("rain", 1.2, 22, 6, 10),
					attack("summon", 1.0, 0, 0, 3, "SparkSwarm"),
				},
			},
			{
				threshold = 0.33,
				name = "Weissglut",
				cooldown = 2.0,
				attacks = {
					attack("wave", 1.4, 28, 28, 1),
					attack("rain", 1.0, 24, 7, 11),
					attack("line", 0.9, 26, 8, 1),
				},
			},
		},
	},
	{
		id = "Boss_StormAdmiral",
		name = "Sturm-Admiral",
		zone = "SkyArchipelago",
		hp = 115000,
		body = Color3.fromRGB(80, 90, 150),
		accent = Color3.fromRGB(255, 220, 80),
		shape = "ship",
		reward = 8000,
		firstBonus = 35000,
		lootName = "Admirals-Kompass",
		lootValue = 1500,
		lootCount = 3,
		respawn = 240,
		phases = {
			{
				threshold = 1,
				name = "Kanonade",
				cooldown = 2.8,
				attacks = {
					attack("rain", 1.3, 22, 6, 7),
					attack("line", 1.0, 24, 7, 1),
				},
			},
			{
				threshold = 0.66,
				name = "Enterkommando",
				cooldown = 2.4,
				attacks = {
					attack("summon", 1.0, 0, 0, 3, "KiteDrone"),
					attack("slam", 1.0, 26, 10, 1),
				},
			},
			{
				threshold = 0.33,
				name = "Orkan",
				cooldown = 1.9,
				attacks = {
					attack("wave", 1.4, 28, 28, 1),
					attack("rain", 0.9, 26, 7, 12),
					attack("line", 0.8, 28, 8, 1),
				},
			},
		},
	},
} :: { BossDef }

BossConfig.BY_ID = {} :: { [string]: BossDef }
for _, def in BossConfig.LIST do
	BossConfig.BY_ID[def.id] = def
end

return BossConfig
