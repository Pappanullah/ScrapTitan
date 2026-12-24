--!strict

local BossConfig = require(script.Parent:WaitForChild("BossConfig"))
local EnemyConfig = require(script.Parent:WaitForChild("EnemyConfig"))
local GearConfig = require(script.Parent:WaitForChild("GearConfig"))
local PetConfig = require(script.Parent:WaitForChild("PetConfig"))

local AchievementConfig = {}

export type AchievementDef = {
	id: string,
	name: string,
	desc: string,
	titleReward: string,
	cashReward: number,
	spReward: number,
	color: Color3,
	-- Stufen-Erfolge: welcher Zaehler und wie viel noetig
	counter: string?,
	need: number?,
}

AchievementConfig.LIST = {
	{
		id = "Cash10k",
		name = "Schrott-Händler",
		desc = "$10.000 haben",
		titleReward = "<HÄNDLER>",
		cashReward = 500,
		spReward = 1,
		color = Color3.fromRGB(110, 235, 145),
	},
	{
		id = "Cash100k",
		name = "Schrott-Tycoon",
		desc = "$100.000 haben",
		titleReward = "<TYCOON>",
		cashReward = 2500,
		spReward = 2,
		color = Color3.fromRGB(255, 210, 80),
	},
	{
		id = "Rebirth1",
		name = "Lizenz-Neuling",
		desc = "1 Neustart",
		titleReward = "<VETERAN>",
		cashReward = 1000,
		spReward = 1,
		color = Color3.fromRGB(95, 195, 255),
	},
	{
		id = "Rebirth5",
		name = "Abyssal-Lizenz",
		desc = "5 Neustarts",
		titleReward = "<LEGENDE>",
		cashReward = 5000,
		spReward = 3,
		color = Color3.fromRGB(255, 120, 150),
	},
	{
		id = "SkillMaster",
		name = "Meister-Architekt",
		desc = "6+ Talente holen",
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
		color = Color3.fromRGB(220, 150, 255),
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
		desc = "14 Teile gefunden",
		titleReward = "<SAMMLER>",
		cashReward = 1200,
		spReward = 1,
		color = Color3.fromRGB(90, 235, 215),
	},
} :: { AchievementDef }

-- Weltausbau W7: Stufen-Erfolge (nur Geld als Belohnung, keine Talent-Punkte)
local TIER_REWARD = { 100, 400, 1500 }
local TIER_COLOR = {
	Color3.fromRGB(150, 220, 140),
	Color3.fromRGB(95, 195, 255),
	Color3.fromRGB(255, 205, 80),
}

local function tiers(
	counter: string,
	name: string,
	what: string,
	needs: { number },
	rewards: { number }?
)
	for index, need in needs do
		local rank = math.clamp(math.ceil(index * 3 / #needs), 1, 3)
		table.insert(AchievementConfig.LIST, {
			id = counter .. "_" .. tostring(need),
			name = string.format("%s %d", name, index),
			desc = string.format("%s: %d", what, need),
			titleReward = "",
			cashReward = if rewards then rewards[index] else TIER_REWARD[rank],
			spReward = 0,
			color = TIER_COLOR[rank],
			counter = counter,
			need = need,
		})
	end
end

for _, def in EnemyConfig.LIST do
	tiers("kill_" .. def.id, def.name, "Besiegt", { 10, 100, 500 })
end
for _, def in BossConfig.LIST do
	tiers("bosswin_" .. def.id, def.name, "Siege", { 1, 10, 50 }, { 1000, 4000, 12000 })
end
tiers("kills", "Gegner-Schreck", "Gegner besiegt", { 25, 100, 500, 2000, 10000 })
tiers(
	"titans",
	"Titanen-Bezwinger",
	"Titanen besiegt",
	{ 1, 3, 5, 10, 15, 20, 30, 40, 50, 75, 100 }
)
tiers(
	"cash",
	"Reichtum",
	"Kontostand",
	{ 1000, 50000, 500000, 1000000, 5000000, 10000000, 50000000, 100000000 }
)
tiers("rebirths", "Neuanfang", "Neustarts", { 2, 3, 10, 15, 20, 25 })
for _, piece in GearConfig.PIECES do
	tiers("gear_" .. piece.id, piece.name, "Werkstatt-Stufe", { 1, 2, 3, 4, 5 })
end
for _, def in PetConfig.LIST do
	tiers("pet_" .. def.id, def.name, "Begleiter-Stufe", { 1, 5, 10 })
end
tiers("zones", "Entdecker", "Inseln entdeckt", { 1, 2, 3, 4, 5 })

-- Stand eines Zaehlers aus dem Profil (Server)
function AchievementConfig.value(profile: any, counter: string): number
	local progress = profile.questProgress or {}
	if counter == "titans" then
		return profile.titanCount or 0
	elseif counter == "cash" then
		return profile.cash or 0
	elseif counter == "rebirths" then
		return profile.rebirths or 0
	elseif counter == "zones" then
		local mask = progress._zones
		local count = 0
		if type(mask) == "number" then
			for bit = 0, 15 do
				if bit32.btest(mask, bit32.lshift(1, bit)) then
					count += 1
				end
			end
		end
		return count
	end
	local value = progress[counter]
	return if type(value) == "number" then value else 0
end

local _byId: { [string]: AchievementDef } = {}
for _, def in ipairs(AchievementConfig.LIST) do
	_byId[def.id] = def
end

function AchievementConfig.get(id: string): AchievementDef?
	return _byId[id]
end

return AchievementConfig
