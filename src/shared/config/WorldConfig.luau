--!strict
-- Weltausbau W0: Datenformat der Zonen (Inseln). Nur Daten, keine Spiellogik.
-- Hier steht, WAS es gibt. Das Bauen der Inseln und das Verhalten kommen in spaeteren Wellen.
-- Plan und Begruendung: docs/welt/zonen.md, docs/wirtschaft/zeitplan.md

export type ZoneId =
	"Harbor"
	| "GearDesert"
	| "AcidSwamp"
	| "IceFactory"
	| "LavaForge"
	| "SkyArchipelago"
	| "AbyssWreck"
	| "NeonRuins"
	| "ReactorCore"
	| "SecretIsles"

export type AccessKind = "none" | "level" | "boss" | "item" | "quest"

export type ZoneAccess = {
	kind: AccessKind,
	-- Mindest-Spielerstufe, auch wenn die Huerde ein Boss ist (Empfehlung)
	minLevel: number,
	-- bei "boss": Boss-ID, die besiegt sein muss; bei "item"/"quest": Kennung
	requires: string?,
}

export type TravelKind = "boat" | "airship" | "catapult" | "zipline" | "train" | "tunnel" | "walk"

export type ZoneLink = {
	to: ZoneId,
	travel: TravelKind,
}

export type ZoneDef = {
	id: ZoneId,
	order: number,
	name: string,
	-- Wie sich die Zone anfuehlt (Farbe, Stimmung) fuer Weltbau, Licht und Musik
	mood: string,
	accent: Color3,
	access: ZoneAccess,
	-- Wie viele besiegte Titanen (profile.titanCount) der Zugang verlangt, solange es keine Spielerstufe gibt
	needTitans: number,
	-- Mitte der Insel (nur Zonen, die als eigene Insel gebaut sind)
	center: Vector3?,
	links: { ZoneLink },
	-- Spielzeit in Stunden (aktiv, ohne Bezahlen), bis ein Durchschnittsspieler hier ankommt
	targetHoursToReach: number,
	-- Empfohlener Schneider-Stand (Upgrades.CutterPower-Stufe)
	recommendedCutterLevel: number,
	-- Multiplikator auf Schrott-Geld der Zone (Basis ist 1.0 im Hafen)
	cashMult: number,
	-- Zonen-Marke (eigene Waehrung dieser Zone, siehe CurrencyConfig)
	markId: string,
	bossId: string,
	-- Titan-Klassen, die hier erscheinen koennen (Namen aus TitanConfig, spaeter erweitert)
	titans: { string },
	enemyIds: { string },
	weather: { string },
	-- Hintergrund-Leben (Arten), mindestens 10 je Zone geplant
	wildlife: { string },
	secret: string,
}

local function zone(def: ZoneDef): ZoneDef
	return table.freeze(def)
end

local ZONE_LIST: { ZoneDef } = {
	zone({
		id = "Harbor",
		order = 1,
		name = "Schrotthafen",
		mood = "freundlich, bunt, Spielplatz-Gefuehl",
		accent = Color3.fromRGB(255, 176, 32),
		access = { kind = "none", minLevel = 1 },
		needTitans = 0,
		links = {
			{ to = "GearDesert", travel = "boat" },
			{ to = "AcidSwamp", travel = "walk" },
		},
		targetHoursToReach = 0,
		recommendedCutterLevel = 1,
		cashMult = 1.0,
		markId = "HarborMark",
		bossId = "Boss_RustKraken",
		titans = { "MK1_RostKrake" },
		enemyIds = { "RustMouse", "ScrapCrab", "GullDrone", "BoltHopper" },
		weather = { "Clear", "Rain", "Blackout" },
		wildlife = {
			"GullDrone",
			"ScrapCrab",
			"RustMouse",
			"Firefly",
			"HarborCat",
			"RepairBot",
			"Pigeon",
			"Dragonfly",
			"TugBoat",
			"WorkerBot",
		},
		secret = "Versteckte Goldschraube hinter der Schmiede",
	}),
	zone({
		id = "GearDesert",
		order = 2,
		name = "Zahnrad-Wueste",
		mood = "heiss, Sandstuerme, Uhrwerk",
		accent = Color3.fromRGB(240, 190, 90),
		access = { kind = "boss", minLevel = 5, requires = "Boss_RustKraken" },
		needTitans = 4,
		center = Vector3.new(450, 0.75, 260),
		links = {
			{ to = "Harbor", travel = "boat" },
			{ to = "AcidSwamp", travel = "train" },
			{ to = "LavaForge", travel = "tunnel" },
		},
		targetHoursToReach = 1.0,
		recommendedCutterLevel = 3,
		cashMult = 1.6,
		markId = "GearMark",
		bossId = "Boss_ClockworkSphinx",
		titans = { "MK2_UhrwerkEngel" },
		enemyIds = { "SandSkitter", "CogBeetle", "SpringJumper", "DustDevilBot", "ClockMender" },
		weather = { "Clear", "Sandstorm", "HeatWave" },
		wildlife = {
			"SandSkitter",
			"CogBeetle",
			"DesertFox",
			"VultureBot",
			"CaravanCamel",
			"Scarab",
			"Tumbleweed",
			"OasisFrog",
			"WindmillBot",
			"LizardBot",
		},
		secret = "Oase mit Haendler, nur bei Sandsturm sichtbar",
	}),
	zone({
		id = "AcidSwamp",
		order = 3,
		name = "Saeure-Suempfe",
		mood = "giftgruen, Nebel, blubbernd",
		accent = Color3.fromRGB(110, 220, 70),
		access = { kind = "level", minLevel = 8 },
		needTitans = 7,
		center = Vector3.new(0, 0.75, 520),
		links = {
			{ to = "Harbor", travel = "walk" },
			{ to = "GearDesert", travel = "train" },
			{ to = "IceFactory", travel = "zipline" },
		},
		targetHoursToReach = 2.5,
		recommendedCutterLevel = 4,
		cashMult = 2.2,
		markId = "SwampMark",
		bossId = "Boss_BogMother",
		titans = { "MK2_UhrwerkEngel", "MK3_AbyssalColossus" },
		enemyIds = { "SludgeCrawler", "AcidSpitter", "BogLurker", "ToxicBloom", "MudThief" },
		weather = { "Fog", "AcidRain", "Clear" },
		wildlife = {
			"SludgeCrawler",
			"SwampFrog",
			"GlowMoth",
			"BogTurtle",
			"Mosquito",
			"LilyBot",
			"Heron",
			"Newt",
			"MudSkipper",
			"BubbleJelly",
		},
		secret = "Heiltrank-Rezept in der verlassenen Huette",
	}),
	zone({
		id = "IceFactory",
		order = 4,
		name = "Eisfabrik",
		mood = "blau, rutschig, funkelnd",
		accent = Color3.fromRGB(120, 200, 255),
		access = { kind = "boss", minLevel = 12, requires = "Boss_BogMother" },
		needTitans = 10,
		center = Vector3.new(-450, 0.75, 260),
		links = {
			{ to = "AcidSwamp", travel = "zipline" },
			{ to = "SkyArchipelago", travel = "airship" },
		},
		targetHoursToReach = 5,
		recommendedCutterLevel = 6,
		cashMult = 3.0,
		markId = "IceMark",
		bossId = "Boss_FrostForeman",
		titans = { "MK3_AbyssalColossus" },
		enemyIds = { "FrostDrone", "IcicleTurret", "SkidBot", "SnowGolem" },
		weather = { "Snow", "Blizzard", "Aurora" },
		wildlife = {
			"FrostDrone",
			"PenguinBot",
			"SnowHare",
			"IceFox",
			"Seal",
			"ConveyorBot",
			"FrostMoth",
			"PolarBear",
			"Snowflake",
			"CrystalBat",
		},
		secret = "Eingefrorenes Schiff mit Schatzkiste",
	}),
	zone({
		id = "LavaForge",
		order = 5,
		name = "Lava-Schmiede",
		mood = "rot, Rauch, Funken",
		accent = Color3.fromRGB(255, 90, 40),
		access = { kind = "item", minLevel = 15, requires = "HeatShield" },
		needTitans = 14,
		center = Vector3.new(-450, 0.75, -260),
		links = {
			{ to = "GearDesert", travel = "tunnel" },
			{ to = "NeonRuins", travel = "train" },
		},
		targetHoursToReach = 8,
		recommendedCutterLevel = 8,
		cashMult = 4.2,
		markId = "ForgeMark",
		bossId = "Boss_MagmaSmith",
		titans = { "MK4_AbyssalJuggernaut" },
		enemyIds = { "EmberImp", "LavaSlug", "AnvilBrute", "SparkSwarm" },
		weather = { "Ashfall", "HeatWave", "Clear" },
		wildlife = {
			"EmberImp",
			"LavaSlug",
			"FireFly",
			"MagmaCrab",
			"SmokeWisp",
			"ForgeBot",
			"CoalBeetle",
			"SalamanderBot",
			"SparkBird",
			"Gargoyle",
		},
		secret = "Schmiede-Meister Amboss: Handwerk-Rezepte",
	}),
	zone({
		id = "SkyArchipelago",
		order = 6,
		name = "Himmelsschiff-Archipel",
		mood = "Wolken, Bruecken, Ballons",
		accent = Color3.fromRGB(150, 210, 255),
		access = { kind = "level", minLevel = 20 },
		needTitans = 18,
		center = Vector3.new(-580, 0.75, 0),
		links = {
			{ to = "IceFactory", travel = "airship" },
			{ to = "AbyssWreck", travel = "catapult" },
			{ to = "NeonRuins", travel = "zipline" },
		},
		targetHoursToReach = 12,
		recommendedCutterLevel = 9,
		cashMult = 5.5,
		markId = "SkyMark",
		bossId = "Boss_StormAdmiral",
		titans = { "MK4_AbyssalJuggernaut", "MK5_SolarBehemoth" },
		enemyIds = { "KiteDrone", "CloudSniper", "BalloonBomber", "WindWisp" },
		weather = { "Clear", "Storm", "Aurora" },
		wildlife = {
			"KiteDrone",
			"CloudWhale",
			"BalloonFish",
			"SkyGull",
			"AirshipCruiser",
			"Sprite",
			"Butterfly",
			"PaperPlane",
			"Kite",
			"Cloudling",
		},
		secret = "Versteckte Wolken-Insel, nur mit Gleiter",
	}),
	zone({
		id = "AbyssWreck",
		order = 7,
		name = "Tiefsee-Wrackfeld",
		mood = "dunkel, Leuchtwesen, Druck",
		accent = Color3.fromRGB(40, 190, 200),
		access = { kind = "item", minLevel = 25, requires = "DiveSuit" },
		needTitans = 24,
		center = Vector3.new(-320, 0.75, 540),
		links = {
			{ to = "SkyArchipelago", travel = "catapult" },
			{ to = "ReactorCore", travel = "tunnel" },
		},
		targetHoursToReach = 18,
		recommendedCutterLevel = 11,
		cashMult = 7.5,
		markId = "AbyssMark",
		bossId = "Boss_LeviathanBell",
		titans = { "MK3_AbyssalColossus", "MK5_SolarBehemoth" },
		enemyIds = {
			"AnglerBot",
			"JellyDrifter",
			"CrabTank",
			"EelSnapper",
			"InkSpitter",
			"PearlThief",
		},
		weather = { "DeepDark", "Current", "Bioluminescence" },
		wildlife = {
			"AnglerBot",
			"GlowJelly",
			"Plankton",
			"DeepEel",
			"WreckCrab",
			"SeaSnail",
			"Whale",
			"Squid",
			"LanternFish",
			"Coral",
		},
		secret = "Versunkene Schatzkammer mit Schluessel-Rätsel",
	}),
	zone({
		id = "NeonRuins",
		order = 8,
		name = "Neon-Stadt-Ruine",
		mood = "Neonlicht, Hacker-Roboter, Regen",
		accent = Color3.fromRGB(255, 70, 200),
		access = { kind = "quest", minLevel = 30, requires = "Quest_NeonKey" },
		needTitans = 30,
		center = Vector3.new(320, 0.75, 540),
		links = {
			{ to = "LavaForge", travel = "train" },
			{ to = "SkyArchipelago", travel = "zipline" },
			{ to = "ReactorCore", travel = "tunnel" },
		},
		targetHoursToReach = 26,
		recommendedCutterLevel = 12,
		cashMult = 10.0,
		markId = "NeonMark",
		bossId = "Boss_GridWarden",
		titans = { "MK5_SolarBehemoth" },
		enemyIds = {
			"GlitchBot",
			"LaserSentry",
			"MirrorDouble",
			"CamoStalker",
			"DroneMedic",
			"ScrapBandit",
		},
		weather = { "NeonRain", "Clear", "Blackout" },
		wildlife = {
			"GlitchBot",
			"HoloCat",
			"StreetBot",
			"NeonMoth",
			"DroneTaxi",
			"VendingBot",
			"Pigeon",
			"Rat",
			"Billboard",
			"Hacker",
		},
		secret = "Geheimer Laden: Schwarzmarkt-Nacht",
	}),
	zone({
		id = "ReactorCore",
		order = 9,
		name = "Reaktor-Kern",
		mood = "gluehend, bedrohlich, gross",
		accent = Color3.fromRGB(255, 220, 60),
		access = { kind = "boss", minLevel = 40, requires = "Boss_GridWarden" },
		needTitans = 40,
		center = Vector3.new(620, 0.75, 0),
		links = {
			{ to = "AbyssWreck", travel = "tunnel" },
			{ to = "NeonRuins", travel = "tunnel" },
		},
		targetHoursToReach = 40,
		recommendedCutterLevel = 14,
		cashMult = 14.0,
		markId = "CoreMark",
		bossId = "Boss_CoreSovereign",
		titans = { "MK5_SolarBehemoth" },
		enemyIds = {
			"CoreGuard",
			"PlasmaWisp",
			"MeltdownBrute",
			"ShardSwarm",
			"RodCharger",
			"FusionHopper",
		},
		weather = { "RadiationPulse", "Clear", "Overload" },
		wildlife = {
			"PlasmaWisp",
			"CoreMoth",
			"ReactorBot",
			"SparkEel",
			"GlowDust",
			"Maintenance",
			"Drone",
			"Echo",
			"Shard",
			"Aura",
		},
		secret = "Endboss-Vorraum mit Rueckblick-Film",
	}),
	zone({
		id = "SecretIsles",
		order = 10,
		name = "Geheiminseln",
		mood = "ueberraschend, jedes Mal anders",
		accent = Color3.fromRGB(190, 120, 255),
		access = { kind = "quest", minLevel = 15, requires = "Quest_TreasureMap" },
		needTitans = 99,
		links = {
			{ to = "Harbor", travel = "boat" },
		},
		targetHoursToReach = 6,
		recommendedCutterLevel = 7,
		cashMult = 3.5,
		markId = "SecretMark",
		bossId = "Boss_GoldWhale",
		titans = { "MK3_AbyssalColossus" },
		enemyIds = { "TreasureMimic", "RiddleStatue", "PirateDrone", "GhostCrew" },
		weather = { "Clear", "Fog", "Aurora" },
		wildlife = {
			"TreasureMimic",
			"Parrot",
			"Crab",
			"Turtle",
			"Gull",
			"Firefly",
			"Fish",
			"Dolphin",
			"Ghost",
			"Seahorse",
		},
		secret = "Taegliche Zufalls-Insel mit seltener Beute",
	}),
}

local ZONES: { [ZoneId]: ZoneDef } = {}
for _, def in ZONE_LIST do
	ZONES[def.id] = def
end

local WorldConfig = {}
WorldConfig.ZONE_LIST = table.freeze(ZONE_LIST)
WorldConfig.ZONES = table.freeze(ZONES)
WorldConfig.START_ZONE = "Harbor" :: ZoneId

function WorldConfig.get(id: ZoneId): ZoneDef
	return ZONES[id]
end

return WorldConfig
