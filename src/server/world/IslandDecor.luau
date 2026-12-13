--!strict
-- Deko und Tiefe fuer die Schrottinsel: Grashuegel, Schrottplatz, Baeume, kleine Nachbarinseln.
-- Nur Optik aus einfachen Teilen; Wege, Stationen, Arena und Docks bleiben frei.

local Kit = require(script.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent:WaitForChild("SceneryKit"))
local Landmarks = require(script.Parent:WaitForChild("IslandLandmarks"))
local ScrapProps = require(script.Parent:WaitForChild("ScrapProps"))

local IslandDecor = {}

local GRASS_DARK = Color3.fromRGB(78, 146, 70)
local GRASS_LIGHT = Color3.fromRGB(116, 186, 92)

type Mound = { x: number, z: number, y: number, radius: number }

-- Winkelbereiche (Grad, 90 = Richtung Startpunkt), die frei bleiben
local function _isFree(x: number, z: number): boolean
	if math.abs(x) < 52 and z > 20 and z < 145 then
		return false
	end
	return true
end

local function _ground(part: Part): ()
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

local function _patches(folder: Folder, top: number, radius: number, rng: Random): ()
	local patches: { Vector3 } = {}
	for i = 1, 22 do
		local angle = (i / 22) * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
		local distance = rng:NextNumber(58, radius - 40)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		if _isFree(x, z) then
			local color = if i % 2 == 0 then GRASS_DARK else GRASS_LIGHT
			local size = rng:NextNumber(8, 17)
			local lift = 0.03 + (i % 5) * 0.012
			-- Flecken duerfen sich nicht ueberlappen, sonst flackern sie
			local free = true
			for _, other in patches do
				if (Vector2.new(x, z) - Vector2.new(other.X, other.Y)).Magnitude < (size + other.Z) / 2 then
					free = false
				end
			end
			if free then
				table.insert(patches, Vector3.new(x, z, size))
				_ground(
					Kit.disc(folder, "GrassPatch", size, 0.1, Vector3.new(x, 0, z), top + lift, color)
				)
			end
		end
	end
end

local function _neighbours(folder: Folder, radius: number, rng: Random): ()
	for i = 1, 6 do
		local angle = math.rad(i * 60 + 12)
		local distance = radius + rng:NextNumber(90, 160)
		local at = Vector3.new(
			math.cos(angle) * distance,
			rng:NextNumber(-24, 14),
			math.sin(angle) * distance
		)
		local size = rng:NextNumber(16, 26)
		Scenery.islet(folder, at, size)
		Scenery.tree(folder, at, size / 16, i)
		Scenery.rock(folder, at + Vector3.new(size * 0.45, 0, size * 0.2), size / 22, rng)
	end
end

-- Hoehe der Oberflaeche (Boden oder Kuppe) an einer Stelle
local function _surface(mounds: { Mound }, top: number, x: number, z: number): number
	local height = top
	for _, mound in mounds do
		local rest = mound.radius ^ 2 - (x - mound.x) ^ 2 - (z - mound.z) ^ 2
		if rest > 0 then
			height = math.max(height, mound.y + math.sqrt(rest))
		end
	end
	return height
end

-- Grosse Kugel, tief versenkt: nur eine sanfte, begehbare Kuppe schaut heraus
local function _mound(
	folder: Folder,
	mounds: { Mound },
	top: number,
	at: Vector3,
	diameter: number,
	height: number,
	color: Color3
): ()
	local radius = diameter / 2
	local center = Vector3.new(at.X, top + height - radius, at.Z)
	local part = Scenery.deco(folder, "Hill", Vector3.one * diameter, CFrame.new(center), color)
	part.Shape = Enum.PartType.Ball
	part.CastShadow = false
	-- matt, sonst spiegeln die Kuppen wie Plastik
	part.Material = Enum.Material.Grass
	table.insert(mounds, { x = center.X, z = center.Z, y = center.Y, radius = radius })
end

-- Runde Huegel am Rand, genau zwischen den zwoelf Docks
local function _hills(folder: Folder, top: number, radius: number, rng: Random): { Mound }
	local mounds: { Mound } = {}
	for i = 0, 11 do
		-- bei 75 und 105 Grad stehen Stationen, bei 270 Grad beginnt der Pier
		if i == 2 or i == 3 or i == 4 or i == 9 then
			continue
		end
		local angle = math.rad(i * 30)
		local at = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (radius - 33)
		local side = CFrame.lookAt(at, Vector3.zero).RightVector
		local big = i % 3 == 0
		local height = if big then 5 else 3.8
		_mound(folder, mounds, top, at, if big then 34 else 28, height, Scenery.GRASS_DARK)
		local flank = if i % 2 == 0 then 1 else -1
		_mound(folder, mounds, top, at + side * (6 * flank), 18, 2.8, Scenery.GRASS)
		if big then
			_mound(folder, mounds, top, at - side * (6 * flank), 14, 2.2, Scenery.GRASS_LIGHT)
		end

		local peak = Vector3.new(at.X, _surface(mounds, top, at.X, at.Z) - 0.2, at.Z)
		Scenery.tree(folder, peak, rng:NextNumber(1, 1.5), i)
		local spot = at - side * (8 * flank)
		local ground = _surface(mounds, top, spot.X, spot.Z) - 0.3
		Scenery.rock(folder, Vector3.new(spot.X, ground, spot.Z), 0.8, rng)
	end
	return mounds
end

local function _meadow(
	folder: Folder,
	mounds: { Mound },
	top: number,
	radius: number,
	rng: Random
): ()
	for i = 1, 44 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local distance = rng:NextNumber(52, radius - 42)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		if _isFree(x, z) and not ScrapProps.occupies(x, z) then
			local at = Vector3.new(x, _surface(mounds, top, x, z), z)
			if i % 4 == 0 then
				Scenery.rock(folder, at, rng:NextNumber(0.5, 0.9), rng)
			else
				Scenery.flowers(folder, at, rng)
			end
		end
	end
end

function IslandDecor.build(island: Folder, top: number, radius: number): ()
	local folder = Instance.new("Folder")
	folder.Name = "Decor"
	local rng = Random.new(761)

	_patches(folder, top, radius, rng)
	local mounds = _hills(folder, top, radius, rng)
	for i = 1, 20 do
		local angle = math.rad(i * 18 + 9)
		local distance = if i % 2 == 0 then radius - 46 else radius - 64
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		if _isFree(x, z) then
			local at = Vector3.new(x, _surface(mounds, top, x, z) - 0.2, z)
			Scenery.tree(folder, at, rng:NextNumber(0.9, 1.4), i)
		end
	end
	_meadow(folder, mounds, top, radius, rng)
	ScrapProps.build(folder, top)
	Scenery.cliffs(folder, top, radius, rng)
	_neighbours(folder, radius, rng)
	Landmarks.build(folder, rng)
	folder.Parent = island
end

return IslandDecor
