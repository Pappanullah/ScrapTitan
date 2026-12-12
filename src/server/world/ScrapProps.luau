--!strict
-- Schrottplatz im Spielzeug-Stil: Foerderbaender, Rohre, Reifen, Kisten, Faesser, Zahnraeder.
-- Alles bleibt neben Heimweg, Verkaufsweg, Arena, Stationen und Docks.

local Kit = require(script.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent:WaitForChild("SceneryKit"))

local ScrapProps = {}

local NAVY = Color3.fromRGB(40, 52, 82)
local RED = Color3.fromRGB(232, 72, 66)
local GOLD = Color3.fromRGB(255, 200, 61)
local RUST = Color3.fromRGB(196, 92, 44)
local RUST_LIGHT = Color3.fromRGB(226, 126, 62)
local TIRE = Color3.fromRGB(44, 48, 58)

-- Belegte Kreise (x, z, Radius), damit keine Blumen und Felsen hineinwachsen
local AREAS = {
	{ 82, 0, 20 },
	{ -82, 0, 20 },
	{ 0, -82, 20 },
	{ 70, 55, 14 },
	{ -70, 52, 14 },
	{ -60, -60, 14 },
	{ 60, -60, 14 },
}

function ScrapProps.occupies(x: number, z: number): boolean
	for _, area in AREAS do
		if (x - area[1]) ^ 2 + (z - area[2]) ^ 2 < area[3] ^ 2 then
			return true
		end
	end
	return false
end

local function _solid(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3
): Part
	return Scenery.deco(parent, name, size, cf, color)
end

-- Kleinteile: ohne Kollision und Schatten
local function _trim(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Scenery.deco(parent, name, size, cf, color)
	part.CanCollide = false
	part.CastShadow = false
	return part
end

local function _upright(at: Vector3): CFrame
	return CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
end

-- Band vom einen Kasten in den anderen; die Kisten starten im ersten Kasten
local function _conveyor(folder: Instance, center: Vector3, direction: Vector3, color: Color3): ()
	local length = 30
	local cf = CFrame.lookAt(center, center + direction)
	_solid(folder, "BeltFrame", Vector3.new(5, 1.6, length), cf * CFrame.new(0, 0.8, 0), NAVY)
	_trim(folder, "Belt", Vector3.new(4, 0.3, length), cf * CFrame.new(0, 1.75, 0), TIRE)
	for _, side in { -2.4, 2.4 } do
		local railCf = cf * CFrame.new(side, 2, 0)
		_trim(folder, "BeltRail", Vector3.new(0.5, 0.6, length), railCf, color)
	end
	for _, z in { length / 2, -length / 2 } do
		_solid(folder, "BeltHouse", Vector3.new(7, 6, 5), cf * CFrame.new(0, 3, z), color)
		_trim(folder, "BeltRoof", Vector3.new(7.8, 0.8, 5.8), cf * CFrame.new(0, 6.4, z), GOLD)
	end

	local start = cf * CFrame.new(0, 3.4, length / 2)
	local colors = { Kit.WOOD, Kit.BLUE, Kit.MONEY, Kit.ORANGE }
	for i, crateColor in colors do
		local crate = _trim(folder, "BeltCrate", Vector3.new(3, 3, 3), start, crateColor)
		Scenery.ride(crate, cf.LookVector * length, 9, (i - 1) / #colors)
	end
end

local function _cylinder(
	parent: Instance,
	name: string,
	from: Vector3,
	to: Vector3,
	diameter: number,
	color: Color3
): Part
	local direction = (to - from).Unit
	local helper = if math.abs(direction.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
	local cf = CFrame.fromMatrix((from + to) / 2, direction, helper:Cross(direction).Unit)
	local size = Vector3.new((to - from).Magnitude, diameter, diameter)
	local part = _solid(parent, name, size, cf, color)
	part.Shape = Enum.PartType.Cylinder
	return part
end

local function _flange(folder: Instance, at: Vector3, direction: Vector3): ()
	local half = direction.Unit * 0.35
	local ring = _cylinder(folder, "Flange", at - half, at + half, 3.2, NAVY)
	ring.CanCollide = false
	ring.CastShadow = false
end

-- Rohrzug durch die Punkte: Kniestuecke an den Ecken, Flansche an den Enden
local function _pipe(folder: Instance, points: { Vector3 }, color: Color3): ()
	for i = 1, #points - 1 do
		local from, to = points[i], points[i + 1]
		_cylinder(folder, "Pipe", from, to, 2.2, color)
		local direction = (to - from).Unit
		_flange(folder, from + direction * 1.6, direction)
		if i == #points - 1 then
			_flange(folder, to - direction * 1.6, direction)
		end
		if i > 1 then
			local elbow = Scenery.ball(folder, "Elbow", 2.9, from, color)
			elbow.CanCollide = true
		end
	end
end

local function _tyres(folder: Instance, at: Vector3, count: number, cap: Color3): ()
	for i = 1, count do
		local shift = Vector3.new((i % 2) * 0.35, 0.65 + (i - 1) * 1.3, (i % 3) * 0.2)
		local tyre = _solid(folder, "Tyre", Vector3.new(1.3, 4.4, 4.4), _upright(at + shift), TIRE)
		tyre.Shape = Enum.PartType.Cylinder
	end
	local hubAt = at + Vector3.new((count % 2) * 0.35, count * 1.3 + 0.05, (count % 3) * 0.2)
	local hub = _trim(folder, "TyreHub", Vector3.new(0.2, 2.2, 2.2), _upright(hubAt), cap)
	hub.Shape = Enum.PartType.Cylinder
end

local function _crate(folder: Instance, at: Vector3, size: number, turn: number, color: Color3): ()
	local cf = CFrame.new(at + Vector3.new(0, size / 2, 0)) * CFrame.Angles(0, turn, 0)
	_solid(folder, "Crate", Vector3.one * size, cf, color)
	_trim(
		folder,
		"CrateLid",
		Vector3.new(size + 0.3, 0.5, size + 0.3),
		cf * CFrame.new(0, size / 2 - 0.2, 0),
		Kit.LIGHT
	)
end

local function _crateStack(folder: Instance, at: Vector3, color: Color3): ()
	_crate(folder, at, 4, 0.1, Kit.WOOD)
	_crate(folder, at + Vector3.new(4.6, 0, 0.6), 3.6, -0.25, color)
	_crate(folder, at + Vector3.new(0.6, 4, 0.2), 3, 0.5, color)
end

local function _barrels(folder: Instance, at: Vector3, colors: { Color3 }): ()
	local spots = { Vector3.zero, Vector3.new(3.3, 0, 0.8), Vector3.new(1.2, 0, 3.4) }
	for i, offset in spots do
		local middle = at + offset + Vector3.new(0, 2, 0)
		local color = colors[(i - 1) % #colors + 1]
		local barrel = _solid(folder, "Barrel", Vector3.new(4, 3, 3), _upright(middle), color)
		barrel.Shape = Enum.PartType.Cylinder
		local band = _trim(folder, "BarrelBand", Vector3.new(0.6, 3.3, 3.3), _upright(middle), GOLD)
		band.Shape = Enum.PartType.Cylinder
	end
end

-- Halb vergrabenes Zahnrad: nur die Zaehne ueber dem Boden
local function _gear(folder: Instance, at: Vector3, radius: number, turn: number, color: Color3): ()
	local cf = CFrame.new(at) * CFrame.Angles(0, turn, 0) * CFrame.Angles(math.rad(-10), 0, 0)
	local faceForward = CFrame.Angles(0, math.pi / 2, 0)
	local wheel = _solid(
		folder,
		"BuriedGear",
		Vector3.new(1.6, radius * 2, radius * 2),
		cf * faceForward,
		color
	)
	wheel.Shape = Enum.PartType.Cylinder
	local hub = _trim(
		folder,
		"BuriedGearHub",
		Vector3.new(2.2, radius * 0.7, radius * 0.7),
		cf * faceForward,
		NAVY
	)
	hub.Shape = Enum.PartType.Cylinder
	for i = 0, 6 do
		local around = CFrame.Angles(0, 0, math.rad(i * 30))
		_solid(
			folder,
			"BuriedGearTooth",
			Vector3.new(radius * 0.3, radius * 0.32, 1.5),
			cf * around * CFrame.new(radius * 1.08, 0, 0),
			color
		)
	end
end

function ScrapProps.build(parent: Instance, top: number): ()
	local folder = Instance.new("Folder")
	folder.Name = "ScrapProps"
	local function at(x: number, z: number, y: number?): Vector3
		return Vector3.new(x, top + (y or 0), z)
	end

	_conveyor(folder, at(82, 0), Vector3.zAxis, Kit.ORANGE)
	_conveyor(folder, at(-82, 0), -Vector3.zAxis, Kit.BLUE)
	_conveyor(folder, at(0, -82), Vector3.xAxis, RED)

	-- vorne rechts: Rohrbogen, Kisten, Faesser
	_pipe(folder, { at(78, 46), at(78, 46, 8), at(62, 62, 8), at(62, 62) }, Kit.ORANGE)
	_crateStack(folder, at(68, 50), Kit.BLUE)
	_barrels(folder, at(72, 60), { RED, Kit.BLUE, Kit.MONEY })

	-- vorne links: Rohrbogen, Reifen, Zahnrad
	_pipe(folder, { at(-78, 44), at(-78, 44, 8), at(-62, 60, 8), at(-62, 60) }, Kit.BLUE)
	_tyres(folder, at(-70, 50), 4, RED)
	_tyres(folder, at(-65, 46), 2, Kit.BLUE)
	_tyres(folder, at(-74, 56), 3, GOLD)
	_gear(folder, at(-62, 48, 0.6), 4, math.rad(50), RUST_LIGHT)

	-- hinten links: grosses Zahnradpaar, flaches Rohr, Faesser
	_gear(folder, at(-62, -58, 1), 6, math.rad(35), RUST)
	_gear(folder, at(-54, -66, 0.4), 3.5, math.rad(65), GOLD)
	_pipe(folder, { at(-72, -52), at(-72, -52, 3), at(-60, -70, 3), at(-60, -70) }, Kit.MONEY)
	_barrels(folder, at(-58, -52), { GOLD, RED, Kit.BLUE })

	-- hinten rechts: Kisten, Reifen, Zahnrad, flaches Rohr
	_crateStack(folder, at(52, -64), Kit.ORANGE)
	_tyres(folder, at(66, -55), 3, Kit.MONEY)
	_tyres(folder, at(62, -51), 2, GOLD)
	_gear(folder, at(62, -66, 0.6), 4.5, math.rad(-40), RUST)
	_pipe(folder, { at(52, -52), at(52, -52, 3), at(70, -61, 3), at(70, -61) }, GOLD)

	folder.Parent = parent
end

return ScrapProps
