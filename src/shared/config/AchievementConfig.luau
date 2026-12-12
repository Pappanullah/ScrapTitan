--!strict

local AchievementConfig = {}

export type AchievementDef = {
	id: string,
	name: string,
	desc: string,
	titleReward: string,
	cashReward: number,
	spReward: number,
	color: Color3,
}

AchievementConfig.LIST = {
	{
		id = "Cash10k",
		name = "Schrott-Händler",
		desc = "$10.000 Cash",
		titleReward = "<HÄNDLER>",
		cashReward = 500,
		spReward = 1,
		color = Color3.fromRGB(110, 235, 145),
	},
	{
		id = "Cash100k",
		name = "Schrott-Tycoon",
		desc = "$100.000 Cash",
		titleReward = "<TYCOON>",
		cashReward = 2500,
		spReward = 2,
		color = Color3.fromRGB(255, 210, 80),
	},
	{
		id = "Rebirth1",
		name = "Lizenz-Neuling",
		desc = "Rebirth I erreichen",
		titleReward = "<VETERAN>",
		cashReward = 1000,
		spReward = 1,
		color = Color3.fromRGB(95, 195, 255),
	},
	{
		id = "Rebirth5",
		name = "Abyssal-Lizenz",
		desc = "Rebirth V erreichen",
		titleReward = "<LEGENDE>",
		cashReward = 5000,
		spReward = 3,
		color = Color3.fromRGB(255, 95, 130),
	},
	{
		id = "SkillMaster",
		name = "Meister-Architekt",
		desc = "6+ Skills freischalten",
		titleReward = "<ARCHITEKT>",
		cashReward = 1500,
		spReward = 1,
		color = Color3.fromRGB(140, 165, 255),
	},
	{
		id = "RelicCollector",
		name = "Relikt-Jäger",
		desc = "5+ Relikte besitzen",
		titleReward = "<MYTHOS>",
		cashReward = 1500,
		spReward = 1,
		color = Color3.fromRGB(205, 120, 255),
	},
	{
		id = "SeasonTier10",
		name = "Pass-Elite",
		desc = "Scrap-Pass Tier 10",
		titleReward = "<ELITE>",
		cashReward = 2000,
		spReward = 2,
		color = Color3.fromRGB(255, 165, 70),
	},
	{
		id = "IndexHalf",
		name = "Sammler",
		desc = "14 verschiedene Teile gefunden",
		titleReward = "<SAMMLER>",
		cashReward = 1200,
		spReward = 1,
		color = Color3.fromRGB(90, 235, 215),
	},
} :: { AchievementDef }

local _byId: { [string]: AchievementDef } = {}
for _, def in ipairs(AchievementConfig.LIST) do
	_byId[def.id] = def
end

function AchievementConfig.get(id: string): AchievementDef?
	return _byId[id]
end

return AchievementConfig
