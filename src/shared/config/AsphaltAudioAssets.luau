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
	| "IonThunder"
	| "AcidHiss"
	| "BossTelegraph"
	| "OrbPickupChime"
	| "HangarTierUp"
	| "MusicCalm"
	| "MusicFight"
	| "MusicHarbor"
	| "VictorySting"
	| "CutSpark"
	| "PartBreak"
	| "SellCoins"

type SoundIdMap = {
	VoidPull: string,
	SolarFlare: string,
	CounterStrike: string,
	BossRushHorn: string,
	ChainHit: string,
	ChainApex: string,
	RailgunBlast: string,
	ShieldShatter: string,
	IonThunder: string,
	AcidHiss: string,
	BossTelegraph: string,
	OrbPickupChime: string,
	HangarTierUp: string,
	MusicCalm: string,
	MusicFight: string,
	MusicHarbor: string,
	VictorySting: string,
	CutSpark: string,
	PartBreak: string,
	SellCoins: string,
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
	IonThunder = "rbxassetid://97289334589322",
	AcidHiss = "rbxassetid://82942482980927",
	BossTelegraph = "rbxassetid://75867142472033",
	OrbPickupChime = "rbxassetid://107251337824690",
	HangarTierUp = "rbxassetid://90563946095266",
	-- O76: Creator Store, APM Music und Pro Sound Effects
	MusicCalm = "rbxassetid://1839578771",
	MusicFight = "rbxassetid://1845999518",
	-- APM Music "Holiday Islands": Schrotthafen
	MusicHarbor = "rbxassetid://1840125308",
	VictorySting = "rbxassetid://1836473422",
	CutSpark = "rbxassetid://9119992532",
	PartBreak = "rbxassetid://9120256647",
	SellCoins = "rbxassetid://9117243937",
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
	IonThunder = SOUND_IDS.IonThunder,
	AcidHiss = SOUND_IDS.AcidHiss,
	BossTelegraph = SOUND_IDS.BossTelegraph,
	OrbPickupChime = SOUND_IDS.OrbPickupChime,
	HangarTierUp = SOUND_IDS.HangarTierUp,
	MusicCalm = SOUND_IDS.MusicCalm,
	MusicFight = SOUND_IDS.MusicFight,
	MusicHarbor = SOUND_IDS.MusicHarbor,
	VictorySting = SOUND_IDS.VictorySting,
	CutSpark = SOUND_IDS.CutSpark,
	PartBreak = SOUND_IDS.PartBreak,
	SellCoins = SOUND_IDS.SellCoins,
}

function AsphaltAudioAssets.resolveSoundId(key: AudioKey, fallbackBuiltIn: string): string
	local id = (SOUND_IDS :: { [string]: string })[key]
	if type(id) == "string" and id ~= "" then
		return id
	end
	return fallbackBuiltIn
end

return table.freeze(AsphaltAudioAssets)
