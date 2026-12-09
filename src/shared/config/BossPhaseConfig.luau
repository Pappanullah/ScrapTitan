--!strict

export type BossPhaseId = "ArmoredSiege" | "OverchargeSurge" | "AbyssalMeltdown"

export type BossPhaseSpec = {
	index: number,
	id: BossPhaseId,
	label: string,
	minHpRatio: number,
	attackCooldownMult: number,
	shieldNodeHpMult: number,
	accentColor: Color3,
}

local PHASES: { BossPhaseSpec } = table.freeze({
	table.freeze({
		index = 1,
		id = "ArmoredSiege" :: BossPhaseId,
		label = "PHASE 1 // ARMORED SIEGE",
		minHpRatio = 0.65,
		attackCooldownMult = 1.0,
		shieldNodeHpMult = 1.0,
		accentColor = Color3.fromRGB(45, 225, 255),
	}),
	table.freeze({
		index = 2,
		id = "OverchargeSurge" :: BossPhaseId,
		label = "PHASE 2 // OVERCHARGE SURGE",
		minHpRatio = 0.30,
		attackCooldownMult = 0.78,
		shieldNodeHpMult = 1.25,
		accentColor = Color3.fromRGB(255, 175, 42),
	}),
	table.freeze({
		index = 3,
		id = "AbyssalMeltdown" :: BossPhaseId,
		label = "PHASE 3 // ABYSSAL MELTDOWN",
		minHpRatio = 0.0,
		attackCooldownMult = 0.58,
		shieldNodeHpMult = 1.5,
		accentColor = Color3.fromRGB(220, 75, 255),
	}),
})

local BossPhaseConfig = {}

BossPhaseConfig.WEAKPOINT_COMBO_WINDOW_SEC = 4.5
BossPhaseConfig.WEAKPOINT_COMBO_MAX_STACKS = 5
BossPhaseConfig.WEAKPOINT_COMBO_STEP = 0.12
BossPhaseConfig.PHASES = PHASES

function BossPhaseConfig.getPhaseSpec(phaseIndex: number): BossPhaseSpec
	local idx = math.clamp(math.floor(phaseIndex), 1, #PHASES)
	return PHASES[idx]
end

function BossPhaseConfig.resolvePhase(hpRatio: number): BossPhaseSpec
	if hpRatio >= PHASES[1].minHpRatio then
		return PHASES[1]
	elseif hpRatio >= PHASES[2].minHpRatio then
		return PHASES[2]
	end
	return PHASES[3]
end

function BossPhaseConfig.computeWeakpointComboMult(comboCount: number): number
	local stacks = math.clamp(math.floor(comboCount), 0, BossPhaseConfig.WEAKPOINT_COMBO_MAX_STACKS)
	return 1 + stacks * BossPhaseConfig.WEAKPOINT_COMBO_STEP
end

return BossPhaseConfig
