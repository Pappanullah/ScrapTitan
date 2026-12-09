--!strict

export type FtueStepSpec = {
	step: number,
	id: string,
	label: string,
	rewardCash: number,
	accentColor: Color3,
}

local FTUE_STEPS: { FtueStepSpec } = table.freeze({
	table.freeze({
		step = 1,
		id = "FirstCut",
		label = "◆ 1. SCHNEIDE EIN WRACK [E]",
		rewardCash = 40,
		accentColor = Color3.fromRGB(0, 235, 255),
	}),
	table.freeze({
		step = 2,
		id = "FirstPickup",
		label = "◆ 2. SAMMLE SCHROTT [F]",
		rewardCash = 55,
		accentColor = Color3.fromRGB(255, 195, 55),
	}),
	table.freeze({
		step = 3,
		id = "FirstBank",
		label = "◆ 3. BRING BEUTE ZUM DOCK",
		rewardCash = 75,
		accentColor = Color3.fromRGB(70, 255, 120),
	}),
	table.freeze({
		step = 4,
		id = "FirstUpgrade",
		label = "◆ 4. KAUFE 1. UPGRADE IM SHOP",
		rewardCash = 150,
		accentColor = Color3.fromRGB(255, 215, 70),
	}),
})

local OnboardingConfig = {}

OnboardingConfig.STARTER_COMPLETION_BONUS = 150
OnboardingConfig.FTUE_STEPS = FTUE_STEPS

function OnboardingConfig.getStepSpec(step: number): FtueStepSpec
	return FTUE_STEPS[math.clamp(math.floor(step), 1, #FTUE_STEPS)]
end

function OnboardingConfig.getDailyStreakBonusMult(streakDays: number): number
	if streakDays >= 7 then
		return 1.5
	elseif streakDays >= 5 then
		return 1.3
	elseif streakDays >= 3 then
		return 1.15
	end
	return 1.0
end

return OnboardingConfig
