--!strict
-- Zehn versteckte Goldschrauben: Orte und Belohnung.

local GoldScrews = {}

GoldScrews.REWARD = 100
GoldScrews.ALL_REWARD = 2000
-- ab so vielen Funden: Roboter-Freund in Blau, Pink, Gold
GoldScrews.PET_AT = table.freeze({ 3, 6, 10 })
-- jede Stufe zieht Beute von etwas weiter an
GoldScrews.PET_MAGNET = 3

function GoldScrews.petTier(found: number): number
	local tier = 0
	for i, need in GoldScrews.PET_AT do
		if found >= need then
			tier = i
		end
	end
	return tier
end

function GoldScrews.countMask(mask: number): number
	local found = 0
	for i = 1, #GoldScrews.POSITIONS do
		if bit32.btest(mask, bit32.lshift(1, i - 1)) then
			found += 1
		end
	end
	return found
end

GoldScrews.POSITIONS = table.freeze({
	Vector3.new(-43, 3, 67), -- hinter der Schmiede
	Vector3.new(53, 3, 98), -- hinter der Drohnengarage
	Vector3.new(-45, 3, 121), -- hinter der Sammlung
	Vector3.new(42, 4, 128), -- hinter dem Freunde-Stand
	Vector3.new(-160, 3, 0), -- Westrand
	Vector3.new(0, 3, -160), -- Nordrand
	Vector3.new(0, 3, -375), -- Ende der Hafenbruecke
	Vector3.new(-60, 3, -520), -- im Schrotthafen
	Vector3.new(500, 4.5, -289), -- hinter dem Schmelzofen
	Vector3.new(457, 3, -324), -- hinter dem Schornstein
})

return GoldScrews
