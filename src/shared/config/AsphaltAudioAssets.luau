--!strict

export type AudioKey =
	"VoidPull"
	| "SolarFlare"
	| "CounterStrike"
	| "BossRushHorn"
	| "ChainHit"
	| "ChainApex"
	| "RailgunBlast"
	| "ShieldShatter"

type SoundIdMap = {
	VoidPull: string,
	SolarFlare: string,
	CounterStrike: string,
	BossRushHorn: string,
	ChainHit: string,
	ChainApex: string,
	RailgunBlast: string,
	ShieldShatter: string,
}

local SOUND_IDS: SoundIdMap = table.freeze({
	VoidPull = "rbxassetid://120436308292192",
	SolarFlare = "rbxassetid://133011748814916",
	CounterStrike = "rbxassetid://109835901706381",
	BossRushHorn = "rbxassetid://138679884374286",
	ChainHit = "rbxassetid://103223779593999",
	ChainApex = "rbxassetid://113506036465141",
	RailgunBlast = "rbxassetid://112872816490113",
	ShieldShatter = "rbxassetid://118543097993134",
})

local AsphaltAudioAssets = {
	VoidPull = SOUND_IDS.VoidPull,
	SolarFlare = SOUND_IDS.SolarFlare,
	CounterStrike = SOUND_IDS.CounterStrike,
	BossRushHorn = SOUND_IDS.BossRushHorn,
	ChainHit = SOUND_IDS.ChainHit,
	ChainApex = SOUND_IDS.ChainApex,
	RailgunBlast = SOUND_IDS.RailgunBlast,
	ShieldShatter = SOUND_IDS.ShieldShatter,
}

function AsphaltAudioAssets.resolveSoundId(key: AudioKey, fallbackBuiltIn: string): string
	local id = (SOUND_IDS :: { [string]: string })[key]
	if type(id) == "string" and id ~= "" then
		return id
	end
	return fallbackBuiltIn
end

return table.freeze(AsphaltAudioAssets)
