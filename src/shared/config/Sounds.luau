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
	| "UI_CLICK"

export type SoundSpec = {
	id: string,
	volume: number,
	pitch: number,
	jitter: number,
}

local Sounds = {}

-- Alle SFX-Slots zentral vorbereitet (Creator Store IDs können jederzeit getauscht werden)
Sounds.SLOTS = table.freeze({
	CUT_TICK = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.35,
		pitch = 1.65,
		jitter = 0.12,
	}),
	PART_DETACH = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.6,
		pitch = 0.95,
		jitter = 0.08,
	}),
	SCRAP_PICKUP = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.45,
		pitch = 1.35,
		jitter = 0.1,
	}),
	CASH_SELL = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.55,
		pitch = 1.85,
		jitter = 0.05,
	}),
	UPGRADE_BUY = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.55,
		pitch = 1.55,
		jitter = 0.04,
	}),
	CORE_ALARM_FOGHORN = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.75,
		pitch = 0.65,
		jitter = 0.02,
	}),
	DOCK_STEAL_SIREN = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.85,
		pitch = 1.45,
		jitter = 0.03,
	}),
	MAGNET_SNATCH = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.65,
		pitch = 1.25,
		jitter = 0.06,
	}),
	ANOMALY_HIT = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.8,
		pitch = 0.55,
		jitter = 0.05,
	}),
	MYTHIC_DROP = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.85,
		pitch = 1.9,
		jitter = 0.02,
	}),
	JETPACK_BOOST = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.45,
		pitch = 1.15,
		jitter = 0.08,
	}),
	TITAN_IMPACT = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.9,
		pitch = 0.45,
		jitter = 0.03,
	}),
	ZIPLINE_WHOOSH = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.5,
		pitch = 1.4,
		jitter = 0.05,
	}),
	JUMP_PAD_BOUNCE = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.55,
		pitch = 1.6,
		jitter = 0.06,
	}),
	ABYSSAL_WHISPER = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.4,
		pitch = 0.5,
		jitter = 0.04,
	}),
	UI_CLICK = table.freeze({
		id = "rbxassetid://9114222045",
		volume = 0.3,
		pitch = 1.75,
		jitter = 0.04,
	}),
}) :: { [SoundKey]: SoundSpec }

return Sounds
