--!strict
-- Deko und Tiefe fuer die Schrottinsel: Grashuegel, Schrotthaufen, Baeume, kleine Nachbarinseln.
-- Nur Optik aus einfachen Teilen; Wege, Stationen, Arena und Docks bleiben frei.

local Kit = require(script.Parent:WaitForChild("StationKit"))

local IslandDecor = {}

local GRASS_DARK = Color3.fromRGB(78, 146, 70)
local GRASS_LIGHT = Color3.fromRGB(116, 186, 92)
local LEAF = Color3.fromRGB(46, 150, 74)
local TRUNK = Color3.fromRGB(150, 98, 58)
local ROCK = Color3.fromRGB(196, 146, 108)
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

local function _round(part: Part): ()
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	part.CanCollide = false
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

local function _tree(folder: Folder, at: Vector3, scale: number): ()
	local base = CFrame.new(at)
	_deco(
		folder,
		"Trunk",
		Vector3.new(1.6, 6, 1.6) * scale,
		base * CFrame.new(0, 3 * scale, 0),
		TRUNK
	)
	for i, offset in ipairs({
		Vector3.new(0, 8, 0),
		Vector3.new(2.2, 6.6, 0.8),
		Vector3.new(-1.8, 6.8, -1),
	}) do
		local size = (if i == 1 then 7 else 4.8) * scale
		local crown = _deco(
			folder,
			"Leaves",
			Vector3.new(size, size, size),
			base * CFrame.new(offset * scale),
			LEAF
		)
		_round(crown)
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
		local size = rng:NextNumber(18, 30)
		local grass = Kit.disc(folder, "SmallIsland", size, 4, at, at.Y, GRASS_LIGHT)
		local rock = Kit.disc(folder, "SmallIslandRock", size * 0.65, 12, at, at.Y - 4, ROCK)
		grass.CanCollide = false
		rock.CanCollide = false
		_tree(folder, at, size / 16)
	end
end

function IslandDecor.build(island: Folder, top: number, radius: number): ()
	local folder = Instance.new("Folder")
	folder.Name = "Decor"
	local rng = Random.new(761)

	_patches(folder, top, radius, rng)
	for i = 1, 16 do
		local angle = math.rad(i * 22.5 + 9)
		local distance = if i % 2 == 0 then radius - 46 else radius - 62
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		if _isFree(x, z) then
			if i % 3 == 0 then
				_scrapPile(folder, Vector3.new(x, top, z), rng)
			else
				_tree(folder, Vector3.new(x, top, z), rng:NextNumber(0.9, 1.4))
			end
		end
	end
	_neighbours(folder, radius, rng)
	folder.Parent = island
end

return IslandDecor
