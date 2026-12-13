--!strict

export type GadgetId = "GrappleHook" | "EmpGrenade" | "SmokeLauncher" | "HoloDecoy" | "MagnetDrone"
export type DefenseId = "StunTurret" | "TripLaser" | "VaultSocket"
export type QuestId =
	"CutParts8"
	| "StealCore1"
	| "SurviveAlarm1"
	| "SellCargo3"
	| "DefeatTitan1"
	| "WeeklyTitan"

export type GadgetDef = {
	id: GadgetId,
	displayName: string,
	hotkey: string,
	cost: number,
	cooldown: number,
	range: number,
	duration: number,
	color: Color3,
}

export type DefenseDef = {
	id: DefenseId,
	displayName: string,
	slot: number,
	cost: number,
	description: string,
}

export type QuestDef = {
	id: QuestId,
	displayName: string,
	target: number,
	rewardCash: number,
	skillPoints: number?,
}

local GadgetConfig = {}

GadgetConfig.FUSION_REROLL_COST = 350

local gadgetOrder: { GadgetId } = {
	"GrappleHook",
	"EmpGrenade",
	"SmokeLauncher",
	"HoloDecoy",
	"MagnetDrone",
}
GadgetConfig.GADGET_ORDER = table.freeze(gadgetOrder)

GadgetConfig.GADGETS = table.freeze({
	GrappleHook = table.freeze({
		id = "GrappleHook",
		displayName = "Grapple",
		hotkey = "1",
		cost = 150,
		cooldown = 7,
		range = 65,
		duration = 0.45,
		color = Color3.fromRGB(255, 190, 60),
	}),
	EmpGrenade = table.freeze({
		id = "EmpGrenade",
		displayName = "EMP",
		hotkey = "2",
		cost = 280,
		cooldown = 14,
		range = 40,
		duration = 6,
		color = Color3.fromRGB(70, 215, 255),
	}),
	SmokeLauncher = table.freeze({
		id = "SmokeLauncher",
		displayName = "Rauch",
		hotkey = "3",
		cost = 220,
		cooldown = 15,
		range = 18,
		duration = 8,
		color = Color3.fromRGB(160, 170, 185),
	}),
	HoloDecoy = table.freeze({
		id = "HoloDecoy",
		displayName = "Holo-Köder",
		hotkey = "4",
		cost = 350,
		cooldown = 18,
		range = 25,
		duration = 8,
		color = Color3.fromRGB(0, 240, 255),
	}),
	MagnetDrone = table.freeze({
		id = "MagnetDrone",
		displayName = "Drohne",
		hotkey = "5",
		cost = 500,
		cooldown = 20,
		range = 24,
		duration = 16,
		color = Color3.fromRGB(115, 255, 150),
	}),
}) :: { [GadgetId]: GadgetDef }

local defenseOrder: { DefenseId } = {
	"StunTurret",
	"TripLaser",
	"VaultSocket",
}
GadgetConfig.DEFENSE_ORDER = table.freeze(defenseOrder)

GadgetConfig.DEFENSES = table.freeze({
	StunTurret = table.freeze({
		id = "StunTurret",
		displayName = "Stun-Turret",
		slot = 1,
		cost = 320,
		description = "Schießt Warn-Laser auf Diebe & verlangsamt sie.",
	}),
	TripLaser = table.freeze({
		id = "TripLaser",
		displayName = "Stolper-Laser",
		slot = 2,
		cost = 240,
		description = "Löst Alarm & Rückstoß bei Eindringlingen aus.",
	}),
	VaultSocket = table.freeze({
		id = "VaultSocket",
		displayName = "Tresor-Sockel",
		slot = 2,
		cost = 450,
		description = "Erhöht Diebstahl-Dauer um +3 Sek. Vorwarnzeit.",
	}),
}) :: { [DefenseId]: DefenseDef }

local questOrder: { QuestId } = {
	-- O76: alles allein schaffbar (Kern klauen und Alarm brauchen andere Spieler)
	"CutParts8",
	"SellCargo3",
	"DefeatTitan1",
}
GadgetConfig.QUEST_ORDER = table.freeze(questOrder)

GadgetConfig.QUESTS = table.freeze({
	CutParts8 = table.freeze({
		id = "CutParts8",
		displayName = "Trenne 8 Teile ab",
		target = 8,
		rewardCash = 180,
	}),
	SellCargo3 = table.freeze({
		id = "SellCargo3",
		displayName = "Verkaufe 3-mal",
		target = 3,
		rewardCash = 150,
	}),
	DefeatTitan1 = table.freeze({
		id = "DefeatTitan1",
		displayName = "Besiege 1 Titan",
		target = 1,
		rewardCash = 350,
	}),
	-- Wochenziel: bewusst nicht in QUEST_ORDER, es hat einen eigenen Reiter
	WeeklyTitan = table.freeze({
		id = "WeeklyTitan",
		displayName = "Besiege 10 Titanen",
		target = 10,
		rewardCash = 2500,
		skillPoints = 3,
	}),
	StealCore1 = table.freeze({
		id = "StealCore1",
		displayName = "Klaue 1 Titan-Kern",
		target = 1,
		rewardCash = 350,
	}),
	SurviveAlarm1 = table.freeze({
		id = "SurviveAlarm1",
		displayName = "Überlebe 1 Core-Alarm",
		target = 1,
		rewardCash = 250,
	}),
}) :: { [QuestId]: QuestDef }

function GadgetConfig.isValidGadgetId(id: string): boolean
	return GadgetConfig.GADGETS[id :: GadgetId] ~= nil
end

function GadgetConfig.isValidDefenseId(id: string): boolean
	return GadgetConfig.DEFENSES[id :: DefenseId] ~= nil
end

function GadgetConfig.isValidQuestId(id: string): boolean
	return GadgetConfig.QUESTS[id :: QuestId] ~= nil
end

return GadgetConfig
