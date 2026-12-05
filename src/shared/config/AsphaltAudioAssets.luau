--!strict

export type AudioKey = "VoidPull" | "SolarFlare" | "CounterStrike" | "BossRushHorn"

local SOUND_IDS: { [AudioKey]: string } = table.freeze({
	VoidPull = "rbxassetid://120436308292192",
	SolarFlare = "rbxassetid://133011748814916",
	CounterStrike = "rbxassetid://109835901706381",
	BossRushHorn = "rbxassetid://138679884374286",
})

local AsphaltAudioAssets = {
	VoidPull = SOUND_IDS.VoidPull,
	SolarFlare = SOUND_IDS.SolarFlare,
	CounterStrike = SOUND_IDS.CounterStrike,
	BossRushHorn = SOUND_IDS.BossRushHorn,
}

function AsphaltAudioAssets.resolveSoundId(key: AudioKey, fallbackBuiltIn: string): string
	local id = SOUND_IDS[key]
	if type(id) == "string" and id ~= "" then
		return id
	end
	return fallbackBuiltIn
end

return table.freeze(AsphaltAudioAssets)
