--!strict

-- O76 P7: was wann aufgeht. Shop und Optionen sind immer offen.

local Unlocks = {}

export type Progress = {
	salesCount: number,
	titanCount: number,
	visitCount: number,
	discoveredIndex: { [string]: boolean },
}

-- Reihenfolge = Reihenfolge der "Neu:"-Meldungen
Unlocks.ORDER = { "More", "Quests", "Drone", "Style", "Catapult", "Skills", "Index", "Daily" }

Unlocks.NAMES = {
	More = "Mehr",
	Quests = "Aufgaben",
	Drone = "Drohnen",
	Style = "Stil",
	Catapult = "Katapult",
	Skills = "Skills",
	Index = "Sammlung",
	Daily = "Geschenk",
}

-- steht auf der gesperrten Kachel: hoechstens vier Woerter
Unlocks.HINTS = {
	Quests = "2x verkaufen",
	Drone = "3x verkaufen",
	Style = "5x verkaufen",
	Catapult = "1 Titan besiegen",
	Skills = "1 Titan besiegen",
	Index = "Seltenes Teil finden",
	Daily = "Morgen wiederkommen",
}

-- Fensternamen der Stationen und Menue-Kacheln, die an einer Freischaltung haengen
Unlocks.WINDOWS = {
	Quests = "Quests",
	DroneFusion = "Drone",
	Style = "Style",
	Skills = "Skills",
	Index = "Index",
	Daily = "Daily",
}

local function _hasRare(index: { [string]: boolean }): boolean
	for key in index do
		if
			(string.sub(key, 1, 4) == "Mut_" and key ~= "Mut_Normal")
			or string.sub(key, 1, 9) == "TitanCore"
		then
			return true
		end
	end
	return false
end

-- Verkaeufe bis zur Freischaltung; die Kachel zeigt, wie viele noch fehlen
Unlocks.SALES_NEEDED = { Quests = 2, Drone = 3, Style = 5 }

function Unlocks.hint(id: string, sales: number): string
	local needed = (Unlocks.SALES_NEEDED :: { [string]: number })[id]
	if needed and sales < needed then
		return string.format("noch %dx verkaufen", needed - sales)
	end
	return (Unlocks.HINTS :: { [string]: string })[id]
end

function Unlocks.compute(progress: Progress): { [string]: boolean }
	local sales = progress.salesCount
	local titans = progress.titanCount
	return {
		More = sales >= 1,
		Quests = sales >= Unlocks.SALES_NEEDED.Quests,
		Drone = sales >= Unlocks.SALES_NEEDED.Drone,
		Style = sales >= Unlocks.SALES_NEEDED.Style,
		Catapult = titans >= 1,
		Skills = titans >= 1,
		-- Rueckfall, falls lange nichts Seltenes faellt
		Index = sales >= 8 or _hasRare(progress.discoveredIndex),
		Daily = progress.visitCount >= 2,
	}
end

return Unlocks
