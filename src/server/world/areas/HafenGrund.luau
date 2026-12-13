--!strict
-- O77 Schrotthafen: Deckboden, Wege, Titan-Arena, Kaikante, Hafenbecken und Felsunterbau.

local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))
local H = require(script.Parent:WaitForChild("HafenKit"))

local HafenGrund = {}

local TOP = H.TOP
local RADIUS = H.RADIUS
local WATER_TOP = TOP - 3
local WATER_RADIUS = 184
local ARENA = H.at(0, 0, -20)

-- Winkel 90 Grad zeigt zur Heimatinsel (dort liegt der Pier)
local function _round(degrees: number, radius: number, y: number): Vector3
	local angle = math.rad(degrees)
	return H.at(math.cos(angle) * radius, y, math.sin(angle) * radius)
end

local function _facing(degrees: number, radius: number, y: number): CFrame
	local at = _round(degrees, radius, y)
	return CFrame.lookAt(at, Vector3.new(H.CENTER.X, at.Y, H.CENTER.Z))
end

local function _ground(folder: Instance): ()
	local ground = Scenery.disc(folder, "IslandGround", RADIUS, 4, H.CENTER, TOP, H.CONCRETE)
	ground.CanQuery = true
	-- Felsen traegt das Becken
	local rock = WATER_TOP - 2
	Scenery.disc(folder, "HarborRock", 170, 14, H.CENTER, rock, Scenery.ROCK)
	Scenery.disc(folder, "HarborRockMid", 112, 18, H.CENTER, rock - 14, Scenery.ROCK_DARK)
	Scenery.disc(folder, "HarborRockTip", 54, 22, H.CENTER, rock - 32, Scenery.ROCK)
	local water = Scenery.disc(folder, "Water", WATER_RADIUS, 2, H.CENTER, WATER_TOP, H.WATER)
	water.CastShadow = false
end

local function _paint(folder: Instance): ()
	local function strip(name: string, size: Vector2, x: number, z: number, y: number, c: Color3)
		H.part(folder, name, Vector3.new(size.X, 0.1, size.Y), H.cf(x, y - 0.05, z), c, false)
	end
	-- Hauptweg vom Pier zur Arena, Querwege zu Kran und Leuchtturm
	strip("Road", Vector2.new(20, 122), 0, 87, 0.02, H.CONCRETE_DARK)
	strip("RoadLeft", Vector2.new(70, 9), -45.5, 44, 0.04, H.CONCRETE_DARK)
	strip("RoadRight", Vector2.new(70, 9), 45.5, 64, 0.045, H.CONCRETE_DARK)
	for z = 36, 140, 13 do
		strip("RoadDash", Vector2.new(1.2, 6), 0, z, 0.11, H.YELLOW)
	end
	for _, x in { -10.6, 10.6 } do
		strip("RoadEdge", Vector2.new(0.8, 118), x, 89, 0.08, H.WHITE)
	end

	for i, ring in
		{
			{ "ArenaRing", 46, H.YELLOW },
			{ "ArenaFloor", 43, H.RUST },
			{ "ArenaInner", 20, H.RUST_DARK },
			{ "ArenaCore", 8, H.YELLOW },
		}
	do
		local paint = Scenery.disc(
			folder,
			ring[1] :: string,
			ring[2] :: number,
			0.1,
			ARENA,
			TOP + 0.04 + i * 0.025,
			ring[3] :: Color3
		)
		paint.CanCollide = false
	end
end

-- Betonplatten in zwei Toenen, damit der Boden keine leere Flaeche ist
local function _plates(folder: Instance): ()
	local light = Color3.fromRGB(152, 156, 162)
	local dark = Color3.fromRGB(122, 127, 138)
	local step, size = 26, 24
	for i = -6, 6 do
		for j = -6, 6 do
			local x, z = i * step, j * step
			local half = size / 2
			local nearArena = Vector2.new(x, z + 20).Magnitude < 46 + half * 1.42
			local onRoad = (math.abs(x) < 16 + half and z + half > 20)
				or (math.abs(x) < 82 + half and z + half > 38 and z - half < 70)
			if
				(i + j) % 2 == 0
				and not nearArena
				and not onRoad
				and Vector2.new(x, z).Magnitude < RADIUS - size
			then
				local color = if i % 2 == 0 then light else dark
				local at = H.cf(x, -0.033, z)
				H.part(folder, "DeckPlate", Vector3.new(size, 0.1, size), at, color, false)
			end
		end
	end
end

-- Oelflecken und Rost, damit die Platten benutzt aussehen
local function _stains(folder: Instance): ()
	local rng = Random.new(91)
	local oil = Color3.fromRGB(70, 74, 92)
	local rust = Color3.fromRGB(150, 104, 80)
	for i = 1, 60 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local distance = rng:NextNumber(50, RADIUS - 14)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance - 20
		if math.abs(x) > 16 or z < 10 then
			local color = if i % 3 == 0 then rust else oil
			local at = H.CENTER + Vector3.new(x, 0, z)
			local spot = Scenery.disc(
				folder,
				"Stain",
				rng:NextNumber(2, 6),
				0.1,
				at,
				TOP + 0.02 + (i % 7) * 0.006,
				color
			)
			spot.CanCollide = false
			spot.CastShadow = false
		end
	end
end

-- Warnstreifen, Poller und Reifen-Puffer entlang der Kante
local function _quay(folder: Instance): ()
	local count = 60
	for i = 0, count - 1 do
		local degrees = i * 360 / count + 3
		if math.abs(degrees - 90) < 8 then
			continue
		end
		local length = 2 * math.pi * (RADIUS - 4) / count * 0.94
		H.part(
			folder,
			"QuayStripe",
			Vector3.new(length, 0.1, 3),
			_facing(degrees, RADIUS - 2, -0.02),
			if i % 2 == 0 then H.YELLOW else H.NAVY,
			false
		)
		-- steinerne Kaimauer unter der Kante
		H.part(
			folder,
			"QuayWall",
			Vector3.new(length, 3.6, 1.4),
			_facing(degrees, RADIUS - 0.2, -2.05),
			H.CONCRETE_DARK,
			false
		)
		if i % 4 == 0 then
			local foot = _round(degrees, RADIUS - 5, 0)
			H.post(folder, "Bollard", foot, 2.2, 1.8, H.NAVY, true)
			H.post(folder, "BollardHead", foot + Vector3.new(0, 2.2, 0), 0.8, 2.6, H.RED, true)
		elseif i % 4 == 2 then
			local out = _facing(degrees, RADIUS + 0.9, -1.4)
			local half = out.LookVector * 0.6
			H.tube(
				folder,
				"FenderTyre",
				out.Position - half,
				out.Position + half,
				3.2,
				H.NAVY,
				false
			)
		end
	end
end

local function _walls(folder: Instance): ()
	local gap = math.deg(math.asin(12 / (RADIUS - 1))) + 0.1
	local count = 46
	local span = (360 - 2 * gap) / count
	local length = 2 * (RADIUS - 1) * math.sin(math.rad(span / 2)) + 0.6
	for i = 1, count do
		local degrees = 90 + gap + (i - 0.5) * span
		H.wall(folder, _facing(degrees, RADIUS - 1, 20), Vector3.new(length, 40, 1))
		H.railing(
			folder,
			_round(degrees - span / 2, RADIUS - 1, 0),
			_round(degrees + span / 2, RADIUS - 1, 0)
		)
	end
	H.post(folder, "RailPost", _round(90 - gap, RADIUS - 1, 0), 4, 0.9, H.NAVY, false)
end

-- Molensteine halten das Wasser; Schaumstreifen wiegen davor
local function _basin(folder: Instance): ()
	local count = 56
	for i = 1, count do
		local degrees = i * 360 / count
		local length = 2 * math.pi * 180 / count * 0.97
		local high = if i % 3 == 0 then 5.6 else 4.2
		local y = WATER_TOP - TOP - 2.2 + high / 2
		-- am Pier bleibt die Mole offen
		if math.abs(degrees - 90) < 7 then
			continue
		end
		H.part(
			folder,
			"Breakwater",
			Vector3.new(length, high, 5),
			_facing(degrees, 182.5, y),
			if i % 2 == 0 then Scenery.ROCK else Scenery.ROCK_DARK,
			false
		)
	end
	for i = 1, 14 do
		local degrees = i * 360 / 14 + 7
		local base = _facing(degrees, 178, WATER_TOP - TOP + 0.1)
		local model = H.model(folder, "Wave", base)
		for _, offset in { -3, 3 } do
			H.part(
				model,
				"Foam",
				Vector3.new(5, 0.5, 0.9),
				base * CFrame.new(offset, 0, offset * 0.4),
				H.FOAM,
				false
			)
		end
		Scenery.bob(model, 0.22, 3 + (i % 4) * 0.6)
	end
end

function HafenGrund.build(parent: Instance): ()
	local folder = Instance.new("Folder")
	folder.Name = "Grund"
	folder.Parent = parent
	_ground(folder)
	_paint(folder)
	_plates(folder)
	_stains(folder)
	_quay(folder)
	_walls(folder)
	_basin(folder)
end

return HafenGrund
