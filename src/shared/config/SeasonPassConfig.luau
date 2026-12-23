--!strict

local SeasonPassConfig = {}

export type PassRewardDef = {
	tier: number,
	kind: "Cash" | "SkillPoints" | "Core",
	amount: number,
	title: string,
	color: Color3,
}

SeasonPassConfig.MAX_TIER = 30

-- M-0539: die ersten Stufen kommen schnell (Stufe 1 nach 3 Schnitten a 12 XP, Stufe 2 nach rund 7 weiteren),
-- damit der erste Level-Up-Moment in den ersten Sekunden kommt. Ab Stufe 3 wie bisher. Keine neuen Speicherfelder:
-- die Stufe wird immer aus der Gesamt-XP berechnet.
local EARLY_TIER_XP = { 30, 80 }

function SeasonPassConfig.getXpForTier(tier: number): number
	return EARLY_TIER_XP[tier] or (100 + tier * 35)
end

function SeasonPassConfig.getTierFromXp(totalXp: number): (number, number, number)
	local remaining = math.max(0, math.floor(totalXp))
	local tier = 0
	for t = 1, SeasonPassConfig.MAX_TIER do
		local need = SeasonPassConfig.getXpForTier(t)
		if remaining >= need then
			remaining -= need
			tier = t
		else
			return tier, remaining, need
		end
	end
	return SeasonPassConfig.MAX_TIER, 1, 1
end

local REWARDS: { PassRewardDef } = {}
for t = 1, SeasonPassConfig.MAX_TIER do
	if t == 30 then
		REWARDS[t] = {
			tier = 30,
			kind = "Core",
			amount = 30,
			title = "[MYTHIC] Saison-Titan-Kern (+$30/s)",
			color = Color3.fromRGB(205, 65, 255),
		}
	elseif t % 5 == 0 then
		REWARDS[t] = {
			tier = t,
			kind = "Cash",
			amount = if t >= 20 then 900 else 450,
			title = string.format("$%d Bonus", if t >= 20 then 900 else 450),
			color = Color3.fromRGB(185, 100, 255),
		}
	elseif t % 3 == 0 then
		REWARDS[t] = {
			tier = t,
			kind = "SkillPoints",
			amount = 1,
			title = "+1 Talent-Punkt",
			color = Color3.fromRGB(255, 215, 70),
		}
	else
		local cash = 150 + t * 65
		REWARDS[t] = {
			tier = t,
			kind = "Cash",
			amount = cash,
			title = string.format("$%d", cash),
			color = Color3.fromRGB(105, 235, 145),
		}
	end
end

SeasonPassConfig.REWARDS = table.freeze(REWARDS)

return SeasonPassConfig
