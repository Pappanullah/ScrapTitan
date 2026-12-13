--!strict
-- Zehn versteckte Goldschrauben: Orte und Belohnung.

local GoldScrews = {}

GoldScrews.REWARD = 100
GoldScrews.ALL_REWARD = 2000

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
