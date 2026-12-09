--!strict

export type ZoneEconomyProfile = {
	wreckCashMult: number,
	extractionRiskMult: number,
	recommendedCutterLevel: number,
}

local ZONE_PROFILES: { [string]: ZoneEconomyProfile } = table.freeze({
	SalvageCitadel = table.freeze({
		wreckCashMult = 1.0,
		extractionRiskMult = 1.0,
		recommendedCutterLevel = 1,
	}),
	DeepPit = table.freeze({
		wreckCashMult = 1.0,
		extractionRiskMult = 1.0,
		recommendedCutterLevel = 1,
	}),
	RustCanyon = table.freeze({
		wreckCashMult = 1.2,
		extractionRiskMult = 1.0,
		recommendedCutterLevel = 1,
	}),
	MoltenFoundry = table.freeze({
		wreckCashMult = 1.8,
		extractionRiskMult = 1.6,
		recommendedCutterLevel = 2,
	}),
	ReactorCore = table.freeze({
		wreckCashMult = 2.5,
		extractionRiskMult = 2.4,
		recommendedCutterLevel = 4,
	}),
	AbyssalGraveyard = table.freeze({
		wreckCashMult = 3.5,
		extractionRiskMult = 3.8,
		recommendedCutterLevel = 6,
	}),
})

local SOFT_CAP_START = 6.0
local HARD_CAP_MAX = 18.0

local EconomyConfig = {}
EconomyConfig.KO_LOSS_RATIO = 0.35
EconomyConfig.OVERLOAD_GREED_BONUS = 0.75
EconomyConfig.SOFT_CAP_START = SOFT_CAP_START
EconomyConfig.HARD_CAP_MAX = HARD_CAP_MAX
EconomyConfig.ZONE_PROFILES = ZONE_PROFILES

function EconomyConfig.applySoftCap(rawMultiplier: number): number
	local raw = math.max(0, rawMultiplier)
	if raw ~= raw then
		return 0
	end
	if raw <= SOFT_CAP_START then
		return raw
	end
	local span = HARD_CAP_MAX - SOFT_CAP_START
	return SOFT_CAP_START + span * (1 - math.exp(-(raw - SOFT_CAP_START) / 10.0))
end

function EconomyConfig.getRebirthCashBonus(rebirths: number): number
	return math.min(6.0, 1 + math.max(0, math.floor(rebirths)) * 0.35)
end

function EconomyConfig.getZoneExtractionMultiplier(zoneId: string, overloadActive: boolean): number
	local profile = ZONE_PROFILES[zoneId]
	local base = if profile then profile.extractionRiskMult else 1.0
	local bonus = if overloadActive then EconomyConfig.OVERLOAD_GREED_BONUS else 0
	return EconomyConfig.applySoftCap(base + bonus)
end

function EconomyConfig.getZoneWreckMultiplier(zoneId: string): number
	local profile = ZONE_PROFILES[zoneId]
	return if profile then profile.wreckCashMult else 1.0
end

function EconomyConfig.simulateProgressionSnapshot(): {
	softCapAt1: number,
	softCapAt6: number,
	softCapAt100: number,
	rebirthBonus0: number,
	rebirthBonus10: number,
	zoneCount: number,
}
	local zoneCount = 0
	for _ in pairs(ZONE_PROFILES) do
		zoneCount += 1
	end
	return {
		softCapAt1 = EconomyConfig.applySoftCap(1),
		softCapAt6 = EconomyConfig.applySoftCap(6),
		softCapAt100 = EconomyConfig.applySoftCap(100),
		rebirthBonus0 = EconomyConfig.getRebirthCashBonus(0),
		rebirthBonus10 = EconomyConfig.getRebirthCashBonus(10),
		zoneCount = zoneCount,
	}
end

return EconomyConfig
