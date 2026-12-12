--!strict
-- Deko und Tiefe fuer die Schrottinsel: Grashuegel, Schrotthaufen, Baeume, kleine Nachbarinseln.
-- Nur Optik aus einfachen Teilen; Wege, Stationen, Arena und Docks bleiben frei.

local Kit = require(script.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent:WaitForChild("SceneryKit"))
local Landmarks = require(script.Parent:WaitForChild("IslandLandmarks"))

local IslandDecor = {}

local GRASS_DARK = Color3.fromRGB(78, 146, 70)
local GRASS_LIGHT = Color3.fromRGB(116, 186, 92)
local RUST = Color3.fromRGB(196, 92, 44)
local TIRE = Color3.fromRGB(44, 48, 58)

-- Winkelbereiche (Grad, 90 = Richtung Startpunkt), die frei bleiben
local function _isFree(x: number, z: number): boolean
	if math.abs(x) < 52 and z > 20 and z < 145 then
		return false
	end
	return true
end

local function _deco(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Kit.part(parent, name, size, cf, color)
	part.CanQuery = false
	part.CanTouch = false
	return part
end

local function _ground(part: Part): ()
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

local function _patches(folder: Folder, top: number, radius: number, rng: Random): ()
	for i = 1, 22 do
		local angle = (i / 22) * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
		local distance = rng:NextNumber(58, radius - 40)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		if _isFree(x, z) then
			local color = if i % 2 == 0 then GRASS_DARK else GRASS_LIGHT
			local size = rng:NextNumber(8, 17)
			local lift = 0.03 + (i % 5) * 0.012
			_ground(
				Kit.disc(folder, "GrassPatch", size, 0.1, Vector3.new(x, 0, z), top + lift, color)
			)
		end
	end
end

local function _scrapPile(folder: Folder, at: Vector3, rng: Random): ()
	local base = CFrame.new(at)
	for i = 1, 3 do
		local turn = CFrame.Angles(0, rng:NextNumber(0, math.pi), rng:NextNumber(-0.25, 0.25))
		local offset = Vector3.new(rng:NextNumber(-3, 3), 0.8 + i * 0.5, rng:NextNumber(-3, 3))
		local color = ({ RUST, Kit.METAL, Kit.ORANGE })[i]
		_deco(
			folder,
			"ScrapBeam",
			Vector3.new(7, 1.4, 1.6),
			base * CFrame.new(offset) * turn,
			color
		)
	end
	for i = 1, 2 do
		local tire = _deco(
			folder,
			"ScrapTire",
			Vector3.new(1.2, 4.4, 4.4),
			base
				* CFrame.new(if i == 1 then -3.5 else 3, 2.2, if i == 1 then 2 else -2.5)
				* CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
			TIRE
		)
		tire.Shape = Enum.PartType.Cylinder
	end
	local barrel = _deco(
		folder,
		"ScrapBarrel",
		Vector3.new(4, 2.8, 2.8),
		base * CFrame.new(0, 2, 3.5) * CFrame.Angles(0, 0, math.pi / 2),
		Kit.BLUE
	)
	barrel.Shape = Enum.PartType.Cylinder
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

-- Gestufte Huegel am Rand, genau zwischen den zwoelf Docks
local function _hills(folder: Folder, top: number, radius: number, rng: Random): ()
	for i = 0, 11 do
		local angle = math.rad(i * 30 + 16)
		local at = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (radius - 15)
		local height = if i % 3 == 0 then 3.2 else 2.2
		Scenery.disc(folder, "Hill", 12, height, at, top + height, Scenery.GRASS_DARK)
		Scenery.disc(folder, "HillTop", 8, height, at, top + height * 2, Scenery.GRASS_LIGHT)
		local peak = at + Vector3.new(0, top + height * 2, 0)
		Scenery.tree(folder, peak, rng:NextNumber(1, 1.5), i)
		local side = CFrame.lookAt(at, Vector3.zero).RightVector
		Scenery.rock(folder, at + side * 9 + Vector3.new(0, top + height, 0), 0.8, rng)
	end
end

local function _meadow(folder: Folder, top: number, radius: number, rng: Random): ()
	for i = 1, 44 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local distance = rng:NextNumber(52, radius - 42)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		if _isFree(x, z) then
			if i % 4 == 0 then
				Scenery.rock(folder, Vector3.new(x, top, z), rng:NextNumber(0.5, 0.9), rng)
			else
				Scenery.flowers(folder, Vector3.new(x, top, z), rng)
			end
		end
	end
end

function IslandDecor.build(island: Folder, top: number, radius: number): ()
	local folder = Instance.new("Folder")
	folder.Name = "Decor"
	local rng = Random.new(761)

	_patches(folder, top, radius, rng)
	for i = 1, 20 do
		local angle = math.rad(i * 18 + 9)
		local distance = if i % 2 == 0 then radius - 46 else radius - 64
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		if _isFree(x, z) then
			if i % 5 == 0 then
				_scrapPile(folder, Vector3.new(x, top, z), rng)
			else
				Scenery.tree(folder, Vector3.new(x, top, z), rng:NextNumber(0.9, 1.4), i)
			end
		end
	end
	_hills(folder, top, radius, rng)
	_meadow(folder, top, radius, rng)
	Scenery.cliffs(folder, top, radius, rng)
	_neighbours(folder, radius, rng)
	Landmarks.build(folder, rng)
	folder.Parent = island
end

return IslandDecor
