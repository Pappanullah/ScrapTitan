--!strict
-- O77 Schrotthafen: Pier von der Heimatinsel zum Hafen mit zwei Foerderbaendern
-- (Abkuerzung in beide Richtungen), Haengebruecken-Pylonen und Tor am Anfang.

local Kit = require(script.Parent.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))
local H = require(script.Parent:WaitForChild("HafenKit"))

local HafenPier = {}

local TOP = H.TOP
local START_Z = -163
local END_Z = -372
local DECK_TOP = TOP + 0.04
local BELT_TOP = TOP + 0.36
local BELT_FROM = -180
local BELT_TO = -360
local BELT_SPEED = 36
local HOME_RAIL_RADIUS = 163

local function _deck(folder: Instance): ()
	local length = START_Z - END_Z
	local middle = (START_Z + END_Z) / 2
	-- heisst wie der Boden, damit die Bodenpruefung den Pier als Auflage kennt
	H.part(
		folder,
		"IslandGround",
		Vector3.new(24, 2, length),
		CFrame.new(0, DECK_TOP - 1, middle),
		H.CONCRETE
	)
	for _, side in { -1, 1 } do
		H.part(
			folder,
			"PierBeam",
			Vector3.new(2, 2.4, length - 6),
			CFrame.new(side * 9, DECK_TOP - 3.2, middle),
			H.RUST_DARK,
			false
		)
	end
	for z = START_Z - 10, END_Z + 10, -12 do
		H.part(
			folder,
			"DeckSeam",
			Vector3.new(9.6, 0.1, 0.5),
			CFrame.new(0, DECK_TOP + 0.05, z),
			H.CONCRETE_DARK,
			false
		)
	end
end

-- Band mit Schub; die Pfeile darauf zeigen und laufen in Fahrtrichtung
local function _belt(folder: Instance, x: number, direction: number, color: Color3): ()
	local length = BELT_FROM - BELT_TO
	local middle = (BELT_FROM + BELT_TO) / 2
	local height = BELT_TOP - DECK_TOP
	local belt = H.part(
		folder,
		"Belt",
		Vector3.new(5, height, length),
		CFrame.new(x, DECK_TOP + height / 2, middle),
		Color3.fromRGB(52, 58, 72)
	)
	belt.AssemblyLinearVelocity = Vector3.new(0, 0, direction * BELT_SPEED)
	belt:SetAttribute("Foerderband", true)

	for _, edge in { -2.8, 2.8 } do
		H.part(
			folder,
			"BeltRail",
			Vector3.new(0.6, 0.55, length),
			CFrame.new(x + edge, DECK_TOP + 0.275, middle),
			color,
			false
		)
	end
	for _, z in { BELT_FROM + 2, BELT_TO - 2 } do
		local roller = Vector3.new(x, DECK_TOP + 0.4, z)
		local side = Vector3.new(3.1, 0, 0)
		H.tube(folder, "BeltRoller", roller - side, roller + side, 1.6, H.STEEL, false)
	end

	local step = 15
	for i = 0, math.floor(length / step) - 1 do
		local from = if direction < 0 then BELT_FROM - i * step else BELT_TO + i * step
		local arrow = H.model(folder, "BeltArrow", CFrame.new(x, BELT_TOP, from))
		for _, side in { -1, 1 } do
			H.part(
				arrow,
				"Chevron",
				Vector3.new(2.2, 0.1, 0.6),
				CFrame.new(x + side * 0.75, BELT_TOP + 0.05 + (side + 1) * 0.012, from)
					* CFrame.Angles(0, math.rad(side * direction * 40), 0),
				H.YELLOW,
				false
			)
		end
		Scenery.ride(arrow, Vector3.new(0, 0, direction * step), step / BELT_SPEED)
	end
end

local function _rails(folder: Instance): ()
	local from = -168
	local segments = 20
	local length = (from - -370) / segments
	for _, side in { -1, 1 } do
		local x = side * 11.5
		for i = 0, segments - 1 do
			local a = Vector3.new(x, DECK_TOP, from - i * length)
			H.railing(folder, a, a - Vector3.new(0, 0, length))
		end
		H.post(folder, "RailPost", Vector3.new(x, DECK_TOP, -370), 4, 0.9, H.NAVY, false)
		H.wall(
			folder,
			CFrame.new(side * 12.4, DECK_TOP + 7, (-163 - 370) / 2),
			Vector3.new(0.8, 14, 207)
		)
		-- Ecke zwischen Pierwand und Inselgelaender hinter dem Torpfosten
		H.wall(folder, CFrame.new(side * 14.4, TOP + 20, -163.9), Vector3.new(4.4, 40, 0.8))
	end
end

-- Zwei Pylonen-Paare auf Felsbrocken tragen den Pier sichtbar
local function _pylons(folder: Instance): ()
	for _, z in { -228, -304 } do
		local model = H.model(folder, "PierPylon", CFrame.new(0, TOP, z))
		for _, side in { -1, 1 } do
			local x = side * 13.2
			H.post(model, "Pylon", Vector3.new(x, -18, z), 40, 2.4, H.RUST, true)
			H.post(model, "PylonBand", Vector3.new(x, 12, z), 1.4, 3, H.YELLOW, false)
			H.ball(model, "PylonCap", 3.2, Vector3.new(x, 22.4, z), H.RED)
			for _, reach in { -34, -18, 18, 34 } do
				local high = Vector3.new(side * 13, 21, z)
				local low = Vector3.new(side * 11.8, DECK_TOP - 0.3, z + reach)
				H.rod(model, "Cable", high, low, 0.35, H.NAVY)
			end
		end
		H.part(
			model,
			"PylonBeam",
			Vector3.new(28, 1.6, 1.6),
			CFrame.new(0, 19, z),
			H.RUST_DARK,
			false
		)
		local rock = Vector3.new(0, -18, z)
		Scenery.disc(model, "PierRock", 17, 5, rock, -18, Scenery.ROCK)
		Scenery.disc(model, "PierRockLow", 11, 6, rock, -23, Scenery.ROCK_DARK)
		Scenery.disc(model, "PierRockTip", 5, 7, rock, -29, Scenery.ROCK)
	end
end

-- Schliesst die Luecke im Gelaender der Heimatinsel seitlich vom Pier
local function _homeRailEnds(folder: Instance): ()
	local function point(degrees: number): Vector3
		local angle = math.rad(degrees)
		return Vector3.new(
			math.cos(angle) * HOME_RAIL_RADIUS,
			TOP,
			math.sin(angle) * HOME_RAIL_RADIUS
		)
	end
	for _, span in { { 258.75, 264.3 }, { 275.7, 281.25 } } do
		local a, b = point(span[1]), point(span[2])
		local middle = (a + b) / 2
		H.railing(folder, a, middle)
		H.railing(folder, middle, b)
		H.post(folder, "RailPost", b, 4, 0.9, H.NAVY, false)
		H.wall(
			folder,
			CFrame.lookAt(middle, b) * CFrame.new(0, 20, 0),
			Vector3.new(1, 40, (b - a).Magnitude)
		)
	end
end

local function _gate(folder: Instance): ()
	local gate = H.model(folder, "HafenTor", CFrame.new(0, TOP, -171))
	-- etwas auf dem Pier: direkt am Inselrand steht Dock 10 im Weg
	local z = -171
	for _, side in { -1, 1 } do
		local x = side * 13.6
		H.part(gate, "GateFoot", Vector3.new(4, 2.2, 4), CFrame.new(x, TOP - 0.7, z), H.NAVY)
		H.post(gate, "GatePost", Vector3.new(x, TOP + 0.4, z), 18.5, 2.6, H.RED, true)
		for _, y in { 5, 9, 13 } do
			H.post(gate, "GateBand", Vector3.new(x, TOP + y, z), 1.2, 3, H.WHITE, false)
		end
		H.ball(gate, "GateBall", 3.4, Vector3.new(x, TOP + 19.8, z), H.YELLOW)
		H.lamp(
			gate,
			Vector3.new(1.2, 1.2, 0.8),
			CFrame.new(x, TOP + 15, z + 1.6),
			Color3.fromRGB(255, 236, 160)
		)
	end
	H.part(gate, "GateBeam", Vector3.new(26, 1.2, 1.6), CFrame.new(0, TOP + 18, z), H.NAVY, false)
	H.board(
		gate,
		CFrame.new(0, TOP + 15.2, z),
		Vector3.new(24.8, 4.4, 0.8),
		"⚙ SCHROTTHAFEN",
		Kit.ORANGE
	)
	H.board(
		gate,
		CFrame.new(0, TOP + 11.9, z),
		Vector3.new(12, 1.8, 0.6),
		"⇄ Schnell-Band",
		Kit.BLUE
	)
	for _, x in { -5, 5 } do
		H.rod(
			gate,
			"SignChain",
			Vector3.new(x, TOP + 12.7, z),
			Vector3.new(x, TOP + 13.1, z),
			0.3,
			H.NAVY
		)
	end
end

function HafenPier.build(parent: Instance): ()
	local folder = Instance.new("Folder")
	folder.Name = "Pier"
	folder.Parent = parent
	_deck(folder)
	-- links zum Hafen, rechts zurueck nach Hause
	_belt(folder, -7.5, -1, Kit.BLUE)
	_belt(folder, 7.5, 1, Kit.ORANGE)
	_rails(folder)
	_pylons(folder)
	_homeRailEnds(folder)
	_gate(folder)
end

return HafenPier
