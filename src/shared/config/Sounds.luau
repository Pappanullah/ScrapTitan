--!strict

export type SoundKey =
	"CUT_TICK"
	| "PART_DETACH"
	| "SCRAP_PICKUP"
	| "CASH_SELL"
	| "UPGRADE_BUY"
	| "CORE_ALARM_FOGHORN"
	| "DOCK_STEAL_SIREN"
	| "MAGNET_SNATCH"
	| "ANOMALY_HIT"
	| "MYTHIC_DROP"
	| "JETPACK_BOOST"
	| "TITAN_IMPACT"
	| "ZIPLINE_WHOOSH"
	| "JUMP_PAD_BOUNCE"
	| "ABYSSAL_WHISPER"
	| "CRIT_HIT"
	| "REACTOR_PULSE"
	| "CRAWLER_DESTROY"
	| "UI_CLICK"
	| "UI_DENY"

export type SoundSpec = {
	id: string,
	volume: number,
	pitch: number,
	jitter: number,
	maxSeconds: number?,
}

local AsphaltAudioAssets = require(script.Parent:WaitForChild("AsphaltAudioAssets"))

local Sounds = {}

-- Eingebaute Roblox Studio/Client-Sounds (0 Asset-Permission-Fehler)
Sounds.SLOTS = table.freeze({
	CUT_TICK = table.freeze({
		id = AsphaltAudioAssets.resolveSoundId("CutSpark", "rbxasset://sounds/collide.wav"),
		volume = 0.3,
		pitch = 1.1,
		jitter = 0.12,
		maxSeconds = 0.35,
	}),
	PART_DETACH = table.freeze({
		id = AsphaltAudioAssets.resolveSoundId(
			"PartBreak",
			"rbxasset://sounds/impact_explosion_03.mp3"
		),
		volume = 0.6,
		pitch = 1.05,
		jitter = 0.08,
	}),
	SCRAP_PICKUP = table.freeze({
		id = "rbxasset://sounds/snap.wav",
		volume = 0.45,
		pitch = 1.3,
		jitter = 0.1,
	}),
	CASH_SELL = table.freeze({
		id = AsphaltAudioAssets.resolveSoundId(
			"SellCoins",
			"rbxasset://sounds/electronicpingshort.wav"
		),
		volume = 0.6,
		pitch = 1.05,
		jitter = 0.05,
	}),
	UPGRADE_BUY = table.freeze({
		id = "rbxasset://sounds/victory.wav",
		volume = 0.45,
		pitch = 1.25,
		jitter = 0.04,
	}),
	CORE_ALARM_FOGHORN = table.freeze({
		id = "rbxasset://sounds/bass.wav",
		volume = 0.75,
		pitch = 0.55,
		jitter = 0.02,
	}),
	DOCK_STEAL_SIREN = table.freeze({
		id = "rbxasset://sounds/electronicpingshort.wav",
		volume = 0.75,
		pitch = 0.8,
		jitter = 0.03,
	}),
	MAGNET_SNATCH = table.freeze({
		id = "rbxasset://sounds/swoosh.wav",
		volume = 0.6,
		pitch = 1.35,
		jitter = 0.06,
	}),
	ANOMALY_HIT = table.freeze({
		id = "rbxasset://sounds/impact_explosion_03.mp3",
		volume = 0.7,
		pitch = 0.75,
		jitter = 0.05,
	}),
	MYTHIC_DROP = table.freeze({
		id = "rbxasset://sounds/victory.wav",
		volume = 0.75,
		pitch = 1.0,
		jitter = 0.02,
	}),
	JETPACK_BOOST = table.freeze({
		id = "rbxasset://sounds/swoosh.wav",
		volume = 0.45,
		pitch = 1.1,
		jitter = 0.08,
	}),
	TITAN_IMPACT = table.freeze({
		id = "rbxasset://sounds/impact_explosion_03.mp3",
		volume = 0.85,
		pitch = 0.6,
		jitter = 0.03,
	}),
	ZIPLINE_WHOOSH = table.freeze({
		id = "rbxasset://sounds/swoosh.wav",
		volume = 0.5,
		pitch = 1.3,
		jitter = 0.05,
	}),
	JUMP_PAD_BOUNCE = table.freeze({
		id = "rbxasset://sounds/swoosh.wav",
		volume = 0.5,
		pitch = 1.6,
		jitter = 0.06,
	}),
	ABYSSAL_WHISPER = table.freeze({
		id = "rbxasset://sounds/bass.wav",
		volume = 0.25,
		pitch = 0.4,
		jitter = 0.04,
	}),
	CRIT_HIT = table.freeze({
		id = "rbxasset://sounds/victory.wav",
		volume = 0.4,
		pitch = 1.95,
		jitter = 0.06,
	}),
	REACTOR_PULSE = table.freeze({
		id = "rbxasset://sounds/bass.wav",
		volume = 0.65,
		pitch = 0.7,
		jitter = 0.03,
	}),
	CRAWLER_DESTROY = table.freeze({
		id = "rbxasset://sounds/impact_explosion_03.mp3",
		volume = 0.5,
		pitch = 1.75,
		jitter = 0.05,
	}),
	UI_CLICK = table.freeze({
		id = "rbxasset://sounds/electronicpingshort.wav",
		volume = 0.25,
		pitch = 1.9,
		jitter = 0.04,
	}),
	-- "geht nicht": tief und kurz (zu wenig Geld, gesperrt)
	UI_DENY = table.freeze({
		id = "rbxasset://sounds/electronicpingshort.wav",
		volume = 0.35,
		pitch = 0.6,
		jitter = 0.02,
		maxSeconds = 0.3,
	}),
}) :: { [SoundKey]: SoundSpec }

return Sounds
