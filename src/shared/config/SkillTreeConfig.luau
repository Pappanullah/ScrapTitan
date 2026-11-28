--!strict

local SkillTreeConfig = {}

export type SkillNodeDef = {
	id: string,
	path: "Scavenger" | "Phantom" | "Tycoon",
	tier: number,
	name: string,
	desc: string,
	cost: number,
	prereq: string?,
}

SkillTreeConfig.RESPEC_COST = 750
SkillTreeConfig.MAX_REBIRTH = 10

SkillTreeConfig.REBIRTH_COSTS = {
	5000,
	12000,
	25000,
	50000,
	90000,
	150000,
	240000,
	360000,
	520000,
	750000,
}

SkillTreeConfig.REBIRTH_ROMAN = {
	"I",
	"II",
	"III",
	"IV",
	"V",
	"VI",
	"VII",
	"VIII",
	"IX",
	"X",
}

SkillTreeConfig.PATHS = {
	"Scavenger",
	"Phantom",
	"Tycoon",
}

SkillTreeConfig.NODES = {
	-- Pfad A: Scavenger
	{
		id = "Scav_CutSpeed",
		path = "Scavenger",
		tier = 1,
		name = "Plasma-Taktung",
		desc = "+15% Schnitt-Tempo auf alle Titan-Teile.",
		cost = 1,
		prereq = nil,
	},
	{
		id = "Scav_CritChance",
		path = "Scavenger",
		tier = 2,
		name = "Sollbruch-Instinkt",
		desc = "20% Chance auf doppelten Krit-Schaden (2.0x).",
		cost = 1,
		prereq = "Scav_CutSpeed",
	},
	{
		id = "Scav_MutationLuck",
		path = "Scavenger",
		tier = 3,
		name = "Isotopen-Spürnase",
		desc = "+25% Mutations-Glück bei abgetrennten Drops.",
		cost = 1,
		prereq = "Scav_CritChance",
	},
	{
		id = "Scav_DoubleDrop",
		path = "Scavenger",
		tier = 4,
		name = "Doppel-Bergung",
		desc = "10% Chance auf einen zusätzlichen Schrott-Drop pro Teil.",
		cost = 1,
		prereq = "Scav_MutationLuck",
	},

	-- Pfad B: Phantom
	{
		id = "Phan_Cooldown",
		path = "Phantom",
		tier = 1,
		name = "Schnell-Kondensator",
		desc = "-25% Cooldown auf Magnet-Snatch & Grapple-Hook.",
		cost = 1,
		prereq = nil,
	},
	{
		id = "Phan_StealthDur",
		path = "Phantom",
		tier = 2,
		name = "Tarn-Matrix",
		desc = "+3s Dauer für Rauch-Nebelwerfer & Holo-Köder.",
		cost = 1,
		prereq = "Phan_Cooldown",
	},
	{
		id = "Phan_VaultBreak",
		path = "Phantom",
		tier = 3,
		name = "Tresor-Knacker",
		desc = "-50% Knackzeit am gegnerischen Tresor-Sockel (1.5s).",
		cost = 1,
		prereq = "Phan_StealthDur",
	},
	{
		id = "Phan_CoreSpeed",
		path = "Phantom",
		tier = 4,
		name = "Schwerelos-Träger",
		desc = "+15% Lauftempo beim Tragen von schweren Kernen.",
		cost = 1,
		prereq = "Phan_VaultBreak",
	},

	-- Pfad C: Tycoon
	{
		id = "Tyc_Passive",
		path = "Tycoon",
		tier = 1,
		name = "Dock-Subvention",
		desc = "+15% Passiv-Einkommen auf alle Dock-Sockel.",
		cost = 1,
		prereq = nil,
	},
	{
		id = "Tyc_TurretPower",
		path = "Tycoon",
		tier = 2,
		name = "Schweres Geschütz",
		desc = "Stun-Turrets erhalten 28 Studs Reichweite & 3.5s Slow.",
		cost = 1,
		prereq = "Tyc_Passive",
	},
	{
		id = "Tyc_Overcharge",
		path = "Tycoon",
		tier = 3,
		name = "Hyper-Reaktor",
		desc = "Overcharge-Bonus steigt von 2.0x auf 2.5x.",
		cost = 1,
		prereq = "Tyc_TurretPower",
	},
	{
		id = "Tyc_BonusSocket",
		path = "Tycoon",
		tier = 4,
		name = "Meister-Dock",
		desc = "Schaltet den 4. Bonus-Kern-Sockel an deinem Dock frei!",
		cost = 1,
		prereq = "Tyc_Overcharge",
	},
} :: { SkillNodeDef }

local byId: { [string]: SkillNodeDef } = {}
for _, node in ipairs(SkillTreeConfig.NODES) do
	byId[node.id] = node
end

function SkillTreeConfig.getNode(id: string): SkillNodeDef?
	return byId[id]
end

function SkillTreeConfig.isValidSkillId(id: string): boolean
	return byId[id] ~= nil
end

function SkillTreeConfig.getRebirthCost(currentRebirths: number): number
	local nextIndex = currentRebirths + 1
	if nextIndex < 1 or nextIndex > #SkillTreeConfig.REBIRTH_COSTS then
		return math.huge
	end
	return SkillTreeConfig.REBIRTH_COSTS[nextIndex]
end

function SkillTreeConfig.getRankLabel(rebirths: number): string
	if rebirths <= 0 then
		return ""
	end
	local idx = math.clamp(rebirths, 1, #SkillTreeConfig.REBIRTH_ROMAN)
	return "LIZENZ " .. SkillTreeConfig.REBIRTH_ROMAN[idx]
end

return SkillTreeConfig
