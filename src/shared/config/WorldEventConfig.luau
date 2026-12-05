--!strict

export type WorldEventId = "OrbitalRain" | "BlackoutFog" | "GoldenAcid" | "ReactorOverload"

export type WorldEventDef = {
	id: WorldEventId,
	displayName: string,
	subtitle: string,
	accentColor: Color3,
	cashMultiplier: number,
	cutDamageMultiplier: number,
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
		subtitle = "Kopflampen AN • 2× Cash auf allen Schrott!",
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
}) :: { [WorldEventId]: WorldEventDef }

local _rng = Random.new()

function WorldEventConfig.pickRandom(): WorldEventDef
	local id: WorldEventId = WorldEventConfig.ORDER[_rng:NextInteger(1, #WorldEventConfig.ORDER)]
	return WorldEventConfig.DEFINITIONS[id]
end

return WorldEventConfig
