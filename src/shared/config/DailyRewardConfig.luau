--!strict

local OnboardingConfig = require(script.Parent:WaitForChild("OnboardingConfig"))

local DailyRewardConfig = {}

export type DailyRewardDef = {
	day: number,
	kind: "Cash" | "FreeSpins" | "Core",
	amount: number,
	title: string,
	subtitle: string,
	color: Color3,
}

DailyRewardConfig.DAYS = {
	{
		day = 1,
		kind = "Cash",
		amount = 150,
		title = "$150",
		subtitle = "Starter-Cash",
		color = Color3.fromRGB(110, 235, 145),
	},
	{
		day = 2,
		kind = "Cash",
		amount = 300,
		title = "$300",
		subtitle = "Bergungs-Bonus",
		color = Color3.fromRGB(110, 235, 145),
	},
	{
		day = 3,
		kind = "FreeSpins",
		amount = 1,
		title = "1× Gratis-Spin",
		subtitle = "Titan Crate",
		color = Color3.fromRGB(190, 105, 255),
	},
	{
		day = 4,
		kind = "Cash",
		amount = 600,
		title = "$600",
		subtitle = "Werkstatt-Budget",
		color = Color3.fromRGB(110, 235, 145),
	},
	{
		day = 5,
		kind = "FreeSpins",
		amount = 2,
		title = "2× Gratis-Spins",
		subtitle = "2× Titan Crate",
		color = Color3.fromRGB(190, 105, 255),
	},
	{
		day = 6,
		kind = "Cash",
		amount = 1200,
		title = "$1.200",
		subtitle = "Großer Zahltag",
		color = Color3.fromRGB(255, 200, 65),
	},
	{
		day = 7,
		kind = "Core",
		amount = 18,
		title = "[ÜBERLADEN] Streak-Kern",
		subtitle = "+$18/s Passiv-Cash!",
		color = Color3.fromRGB(0, 240, 255),
	},
} :: { DailyRewardDef }

DailyRewardConfig.EMOTE_IDS = {
	"CoreFlex",
	"CutterSalute",
	"AlarmTaunt",
	"VictoryCheer",
}

local _validEmotes: { [string]: boolean } = {}
for _, id in ipairs(DailyRewardConfig.EMOTE_IDS) do
	_validEmotes[id] = true
end

function DailyRewardConfig.getEffectiveCashReward(day: number, streakDays: number): number
	local def = DailyRewardConfig.DAYS[math.clamp(math.floor(day), 1, #DailyRewardConfig.DAYS)]
	if def.kind ~= "Cash" then
		return 0
	end
	return math.round(def.amount * OnboardingConfig.getDailyStreakBonusMult(streakDays))
end

function DailyRewardConfig.isValidEmoteId(id: string): boolean
	return _validEmotes[id] == true
end

return DailyRewardConfig
