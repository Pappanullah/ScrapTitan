--!strict

export type RaidMilestoneSpec = {
	tier: number,
	threshold: number,
	label: string,
	cashBonus: number,
	xpBonus: number,
	color: Color3,
}

local RAID_MILESTONES: { RaidMilestoneSpec } = table.freeze({
	table.freeze({
		tier = 1,
		threshold = 5000,
		label = "RAID MEILENSTEIN I — 5K DMG",
		cashBonus = 250,
		xpBonus = 40,
		color = Color3.fromRGB(45, 225, 255),
	}),
	table.freeze({
		tier = 2,
		threshold = 18000,
		label = "RAID MEILENSTEIN II — 18K DMG",
		cashBonus = 650,
		xpBonus = 90,
		color = Color3.fromRGB(255, 175, 42),
	}),
	table.freeze({
		tier = 3,
		threshold = 45000,
		label = "RAID MEILENSTEIN III — 45K DMG",
		cashBonus = 1500,
		xpBonus = 180,
		color = Color3.fromRGB(220, 75, 255),
	}),
})

local CoopEventConfig = {}

CoopEventConfig.RAID_MILESTONES = RAID_MILESTONES
CoopEventConfig.RARE_TITAN_ANNOUNCE_COOLDOWN_SEC = 15.0

function CoopEventConfig.computeSquadSynergyMult(activeSquadSize: number): number
	if activeSquadSize <= 1 then
		return 1.0
	elseif activeSquadSize == 2 then
		return 1.15
	elseif activeSquadSize == 3 then
		return 1.30
	end
	return 1.40
end

function CoopEventConfig.formatRareTitanBanner(
	titanName: string,
	rarityLabel: string,
	mult: number
): string
	return string.format(
		"★ SELTENER TITAN GESPAWNT: %s [%s %.1f×]!",
		titanName,
		rarityLabel,
		mult
	)
end

return CoopEventConfig
