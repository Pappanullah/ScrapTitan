--!strict

export type WorldEventId = string

-- Sachen, die waehrend des Ereignisses vom Himmel fallen und eingesammelt werden
export type RainDef = {
	name: string,
	value: number,
	weight: number,
	color: Color3,
	every: number,
	-- Mitte des Regens (nil = Heimatinsel)
	zone: string?,
}

export type WorldEventDef = {
	id: WorldEventId,
	displayName: string,
	subtitle: string,
	accentColor: Color3,
	cashMultiplier: number,
	cutDamageMultiplier: number,
	bounty: number?,
	materials: number?,
	gravity: number?,
	rain: RainDef?,
}

local WorldEventConfig = {}

WorldEventConfig.FIRST_EVENT_DELAY = 90
WorldEventConfig.MIN_INTERVAL = 210
WorldEventConfig.MAX_INTERVAL = 270
WorldEventConfig.EVENT_DURATION = 60

local ORDER_LIST: { WorldEventId } = {
	"OrbitalRain",
	"BlackoutFog",
	"GoldenAcid",
	"ReactorOverload",
	"GoldRush",
	"SharpBlades",
	"SuperHour",
	"HardShell",
	"MoonDay",
	"HeavyDay",
	"BountyHour",
	"MaterialFever",
	"HunterFest",
	"ScrapShower",
	"GearRain",
	"CrateDrop",
	"IceFall",
	"Eruption",
	"BalloonParade",
	"Sandstorm",
}
WorldEventConfig.ORDER = table.freeze(ORDER_LIST)

WorldEventConfig.DEFINITIONS = table.freeze({
	OrbitalRain = table.freeze({
		id = "OrbitalRain",
		displayName = "ORBITAL-SCHROTTREGEN",
		subtitle = "Kapseln schlagen ein — Überladen/Radioaktiv Drops!",
		accentColor = Color3.fromRGB(255, 130, 50),
		cashMultiplier = 1.0,
		cutDamageMultiplier = 1.0,
	}),
	BlackoutFog = table.freeze({
		id = "BlackoutFog",
		displayName = "BLACKOUT-NEBEL",
		subtitle = "Kopflampen AN • 2× Geld auf allen Schrott!",
		accentColor = Color3.fromRGB(145, 155, 185),
		cashMultiplier = 2.0,
		cutDamageMultiplier = 1.0,
	}),
	GoldenAcid = table.freeze({
		id = "GoldenAcid",
		displayName = "GOLDENE SÄURE-FLUT",
		subtitle = "Gold-Barren spülen auf die Kletter-Gerüste!",
		accentColor = Color3.fromRGB(245, 200, 60),
		cashMultiplier = 1.0,
		cutDamageMultiplier = 1.0,
	}),
	ReactorOverload = table.freeze({
		id = "ReactorOverload",
		displayName = "REAKTOR-ÜBERLADUNG",
		subtitle = "2× Schnitt-Tempo • Springe über Schockwellen!",
		accentColor = Color3.fromRGB(0, 235, 255),
		cashMultiplier = 1.0,
		cutDamageMultiplier = 2.0,
	}),
	GoldRush = table.freeze({
		id = "GoldRush",
		displayName = "GOLDRAUSCH",
		subtitle = "Alles bringt 1,5-mal Geld!",
		accentColor = Color3.fromRGB(255, 205, 50),
		cashMultiplier = 1.5,
		cutDamageMultiplier = 1,
	}),
	SharpBlades = table.freeze({
		id = "SharpBlades",
		displayName = "SCHARFE KLINGEN",
		subtitle = "Du schneidest schneller!",
		accentColor = Color3.fromRGB(120, 220, 255),
		cashMultiplier = 1,
		cutDamageMultiplier = 1.5,
	}),
	SuperHour = table.freeze({
		id = "SuperHour",
		displayName = "SUPER-MINUTE",
		subtitle = "Mehr Geld und mehr Schnitt-Tempo!",
		accentColor = Color3.fromRGB(190, 120, 255),
		cashMultiplier = 1.25,
		cutDamageMultiplier = 1.25,
	}),
	HardShell = table.freeze({
		id = "HardShell",
		displayName = "HARTE SCHALEN",
		subtitle = "Schneiden ist schwerer, aber doppelt so viel wert!",
		accentColor = Color3.fromRGB(190, 190, 200),
		cashMultiplier = 2,
		cutDamageMultiplier = 0.7,
	}),
	MoonDay = table.freeze({
		id = "MoonDay",
		displayName = "MOND-SPRUENGE",
		subtitle = "Du springst viel hoeher!",
		accentColor = Color3.fromRGB(180, 190, 255),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		gravity = 70,
	}),
	HeavyDay = table.freeze({
		id = "HeavyDay",
		displayName = "ERZ-SCHWERE",
		subtitle = "Alles ist schwer, dafuer mehr Geld!",
		accentColor = Color3.fromRGB(170, 120, 90),
		cashMultiplier = 1.75,
		cutDamageMultiplier = 1,
		gravity = 260,
	}),
	BountyHour = table.freeze({
		id = "BountyHour",
		displayName = "KOPFGELD-ZEIT",
		subtitle = "Gegner und Bosse zahlen 3-mal so viel!",
		accentColor = Color3.fromRGB(255, 90, 90),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		bounty = 3,
	}),
	MaterialFever = table.freeze({
		id = "MaterialFever",
		displayName = "MATERIAL-FIEBER",
		subtitle = "Doppeltes Material!",
		accentColor = Color3.fromRGB(90, 230, 150),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		materials = 2,
	}),
	HunterFest = table.freeze({
		id = "HunterFest",
		displayName = "JAEGER-FEST",
		subtitle = "Mehr Kopfgeld und mehr Material!",
		accentColor = Color3.fromRGB(255, 150, 60),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		bounty = 2,
		materials = 2,
	}),
	ScrapShower = table.freeze({
		id = "ScrapShower",
		displayName = "SCHROTT-SCHAUER",
		subtitle = "Sammle die Teile auf der Heimatinsel!",
		accentColor = Color3.fromRGB(200, 140, 80),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		rain = table.freeze({
			name = "Regen-Schrott",
			value = 18,
			weight = 3,
			color = Color3.fromRGB(205, 135, 65),
			every = 2,
		}),
	}),
	GearRain = table.freeze({
		id = "GearRain",
		displayName = "ZAHNRAD-REGEN",
		subtitle = "Goldene Zahnraeder fallen vom Himmel!",
		accentColor = Color3.fromRGB(255, 190, 40),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		rain = table.freeze({
			name = "Regen-Zahnrad",
			value = 45,
			weight = 5,
			color = Color3.fromRGB(255, 190, 40),
			every = 3,
		}),
	}),
	CrateDrop = table.freeze({
		id = "CrateDrop",
		displayName = "SCHATZKISTEN",
		subtitle = "Schwere Kisten landen auf der Heimatinsel!",
		accentColor = Color3.fromRGB(220, 100, 255),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		rain = table.freeze({
			name = "Schatzkiste",
			value = 160,
			weight = 14,
			color = Color3.fromRGB(190, 90, 255),
			every = 9,
		}),
	}),
	IceFall = table.freeze({
		id = "IceFall",
		displayName = "EIS-GEWITTER",
		subtitle = "Frost-Splitter in der Eisfabrik!",
		accentColor = Color3.fromRGB(130, 210, 255),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		rain = table.freeze({
			name = "Frost-Splitter",
			value = 150,
			weight = 4,
			color = Color3.fromRGB(130, 210, 255),
			every = 3,
			zone = "IceFactory",
		}),
	}),
	Eruption = table.freeze({
		id = "Eruption",
		displayName = "VULKAN-AUSBRUCH",
		subtitle = "Glut-Brocken in der Lava-Schmiede!",
		accentColor = Color3.fromRGB(255, 110, 30),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		rain = table.freeze({
			name = "Glut-Brocken",
			value = 230,
			weight = 6,
			color = Color3.fromRGB(255, 110, 30),
			every = 3,
			zone = "LavaForge",
		}),
	}),
	BalloonParade = table.freeze({
		id = "BalloonParade",
		displayName = "BALLON-PARADE",
		subtitle = "Geschenke bei den Himmelsinseln!",
		accentColor = Color3.fromRGB(255, 90, 160),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		rain = table.freeze({
			name = "Ballon-Geschenk",
			value = 330,
			weight = 4,
			color = Color3.fromRGB(255, 90, 160),
			every = 3,
			zone = "SkyArchipelago",
		}),
	}),
	Sandstorm = table.freeze({
		id = "Sandstorm",
		displayName = "WUESTENSTURM",
		subtitle = "Funde in der Wueste und 2-mal Kopfgeld!",
		accentColor = Color3.fromRGB(240, 190, 90),
		cashMultiplier = 1,
		cutDamageMultiplier = 1,
		bounty = 2,
		rain = table.freeze({
			name = "Sand-Schatz",
			value = 70,
			weight = 4,
			color = Color3.fromRGB(240, 190, 90),
			every = 3,
			zone = "GearDesert",
		}),
	}),
}) :: { [WorldEventId]: WorldEventDef }

local _rng = Random.new()

function WorldEventConfig.pickRandom(): WorldEventDef
	local id: WorldEventId = WorldEventConfig.ORDER[_rng:NextInteger(1, #WorldEventConfig.ORDER)]
	return WorldEventConfig.DEFINITIONS[id]
end

return WorldEventConfig
