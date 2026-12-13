--!strict
-- Gebiet 2 "Giesserei" (erste Fassung): Lavainsel mit Schmelzturm, Seilbahn zur Heimatinsel.
-- Nur Optik und Plaetze; Freischaltung und Glutbrocken stehen im FoundryService.

local Kit = require(script.Parent.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))

local Giesserei = {}

Giesserei.CENTER = Vector3.new(450, 0.75, -260)
Giesserei.RADIUS = 80

local TOWARD_HOME = -Vector3.new(Giesserei.CENTER.X, 0, Giesserei.CENTER.Z).Unit
local OUT = -TOWARD_HOME

-- Seilbahnplatz auf der Heimatinsel und in der Giesserei
Giesserei.HOME_PAD = Vector3.new(OUT.X * 72, 0.75, OUT.Z * 72)
Giesserei.AREA_PAD = Giesserei.CENTER + TOWARD_HOME * 56
-- Ankunft neben dem jeweiligen Platz, damit man nicht sofort zurueckfaehrt
Giesserei.HOME_ARRIVAL = Giesserei.HOME_PAD + TOWARD_HOME * 11 + Vector3.new(0, 4, 0)
Giesserei.AREA_ARRIVAL = Giesserei.AREA_PAD + OUT * 11 + Vector3.new(0, 4, 0)

-- Schmelzofen vor dem Ofentor, Ofenmund als Startpunkt der Ausbrueche
Giesserei.SMELT_PAD = Giesserei.CENTER + OUT * 12
Giesserei.FURNACE_TOP = Giesserei.CENTER + OUT * 34 + Vector3.new(0, 52, 0)

local GROUND = Color3.fromRGB(96, 74, 84)
local ROCK = Color3.fromRGB(70, 52, 62)
local BRICK = Color3.fromRGB(176, 70, 52)
local LAVA = Color3.fromRGB(255, 128, 28)
local GLOW = Color3.fromRGB(255, 214, 90)
local IRON = Color3.fromRGB(62, 68, 88)

local function _box(
	folder: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	neon: boolean?
): Part
	local part = Scenery.deco(folder, name, size, cf, color)
	if neon then
		part.Material = Enum.Material.Neon
		part.CastShadow = false
	end
	return part
end

local function _column(
	folder: Instance,
	name: string,
	radius: number,
	bottom: Vector3,
	height: number,
	color: Color3,
	neon: boolean?
): Part
	local part = Kit.disc(folder, name, radius, height, bottom, bottom.Y + height, color)
	part.CanQuery = false
	part.CanTouch = false
	part:SetAttribute("KeepColor", true)
	if neon then
		part.Material = Enum.Material.Neon
		part.CastShadow = false
	end
	return part
end

local function _smoke(folder: Instance, at: Vector3, rng: Random): ()
	for i = 0, 3 do
		local puff = Scenery.ball(
			folder,
			"Smoke",
			5 + i * 2.5,
			at + Vector3.new(rng:NextNumber(-2, 2) + i * 2, i * 5, rng:NextNumber(-2, 2)),
			Color3.fromRGB(214, 210, 222)
		)
		puff.Transparency = 0.15 + i * 0.1
		puff.CastShadow = false
	end
end

local function _furnace(folder: Instance, at: Vector3, rng: Random): ()
	_column(folder, "FurnaceBase", 17, at, 8, IRON)
	_column(folder, "FurnaceBody", 13, at + Vector3.new(0, 8, 0), 26, BRICK)
	_column(folder, "FurnaceNeck", 9, at + Vector3.new(0, 34, 0), 12, IRON)
	_column(folder, "FurnaceMouth", 11, at + Vector3.new(0, 46, 0), 3, BRICK)
	_column(folder, "FurnaceFire", 8.5, at + Vector3.new(0, 49, 0), 0.6, LAVA, true)
	for _, y in { 12, 22, 31 } do
		_column(folder, "FurnaceRing", 13.6, at + Vector3.new(0, y, 0), 1.4, IRON)
	end
	-- gluehendes Tor zur Ankunft hin
	local face = CFrame.lookAt(at, at + TOWARD_HOME)
	_box(folder, "DoorFrame", Vector3.new(11, 12, 2), face * CFrame.new(0, 6, -16.6), IRON)
	_box(folder, "DoorGlow", Vector3.new(8, 9, 0.6), face * CFrame.new(0, 5, -17.8), LAVA, true)
	for x = -2, 2, 2 do
		_box(folder, "DoorBar", Vector3.new(0.6, 9, 0.6), face * CFrame.new(x, 5, -18.2), IRON)
	end
	_smoke(folder, at + Vector3.new(0, 54, 0), rng)
end

local function _pool(folder: Instance, at: Vector3, radius: number, rng: Random): ()
	_column(folder, "PoolRim", radius + 1.6, at, 1, IRON)
	_column(folder, "Lava", radius, at, 1.15, LAVA, true)
	for _ = 1, 3 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local reach = rng:NextNumber(0, radius * 0.6)
		Scenery.ball(
			folder,
			"Bubble",
			rng:NextNumber(1, 2.2),
			at + Vector3.new(math.cos(angle) * reach, 1.2, math.sin(angle) * reach),
			GLOW
		).Material =
			Enum.Material.Neon
	end
end

local function _chimney(folder: Instance, at: Vector3, height: number, rng: Random): ()
	_column(folder, "Chimney", 4, at, height, BRICK)
	_column(folder, "ChimneyRing", 4.6, at + Vector3.new(0, height - 3, 0), 1.2, IRON)
	_column(folder, "ChimneyCap", 5, at + Vector3.new(0, height, 0), 1.5, IRON)
	_smoke(folder, at + Vector3.new(0, height + 4, 0), rng)
end

local function _gear(folder: Instance, at: CFrame, size: number, color: Color3, speed: number): ()
	local model = Instance.new("Model")
	model.Name = "Gear"
	model.WorldPivot = at
	model.Parent = folder
	for i = 0, 5 do
		_box(
			model,
			"Tooth",
			Vector3.new(size * 0.28, size, 1.4),
			at * CFrame.Angles(0, 0, i * math.pi / 6),
			color
		)
	end
	_box(model, "Hub", Vector3.new(size * 0.22, size * 0.22, 2), at, IRON)
	Scenery.spin(model, Vector3.new(0, 0, speed))
end

local function _gondola(folder: Instance, pad: Vector3, toward: Vector3): ()
	local base = CFrame.lookAt(pad, pad + toward)
	Kit.disc(folder, "LiftPad", 7, 0.4, pad, pad.Y + 0.4, Kit.ORANGE).CanCollide = false
	for _, side in { -1, 1 } do
		_box(
			folder,
			"LiftPost",
			Vector3.new(1.4, 16, 1.4),
			base * CFrame.new(side * 6, 8, -4),
			IRON
		)
	end
	_box(folder, "LiftBeam", Vector3.new(14, 1.4, 1.4), base * CFrame.new(0, 16, -4), IRON)
	-- Seil steigt zum Nachbargebiet hin an
	local from = base:PointToWorldSpace(Vector3.new(0, 16.5, -4))
	local to = base:PointToWorldSpace(Vector3.new(0, 34, -60))
	_box(
		folder,
		"Rope",
		Vector3.new(0.4, 0.4, (to - from).Magnitude),
		CFrame.lookAt((from + to) / 2, to),
		IRON
	)
	_box(folder, "CabinArm", Vector3.new(0.5, 6, 0.5), base * CFrame.new(0, 13, -4), IRON)
	_box(folder, "Cabin", Vector3.new(7, 5, 5), base * CFrame.new(0, 7.5, -4), Kit.ORANGE)
	_box(folder, "CabinRoof", Vector3.new(8, 1, 6), base * CFrame.new(0, 10.4, -4), IRON)
	_box(folder, "CabinGlass", Vector3.new(5.6, 2.2, 5.2), base * CFrame.new(0, 8.3, -4), GLOW)
end

local function _ground(folder: Instance, rng: Random): ()
	local center = Giesserei.CENTER
	local top = center.Y
	local flat = Vector3.new(center.X, 0, center.Z)
	local radius = Giesserei.RADIUS
	Kit.disc(folder, "Ground", radius, 4, flat, top, GROUND)
	Kit.disc(folder, "RockUpper", radius * 0.8, 14, flat, top - 4, ROCK)
	Kit.disc(folder, "RockLower", radius * 0.45, 22, flat, top - 18, ROCK)
	local segments = 32
	local length = 2 * math.pi * (radius - 1.5) / segments
	for i = 1, segments do
		local angle = (i / segments) * math.pi * 2
		local pos = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (radius - 1.5)
		local cf = CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
		_box(folder, "Rim", Vector3.new(length + 0.6, 2.4, 2.4), cf * CFrame.new(0, 1.2, 0), IRON)
		if i % 4 == 0 then
			_box(
				folder,
				"RimLamp",
				Vector3.new(1.4, 1.4, 1.4),
				cf * CFrame.new(0, 3.2, 0),
				LAVA,
				true
			)
		end
		local wall = Kit.part(
			folder,
			"Wall",
			Vector3.new(length + 1, 40, 1),
			cf * CFrame.new(0, 20, 0),
			IRON
		)
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
		wall:SetAttribute("GewollteWand", true)
	end
	for _ = 1, 18 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local at = center
			+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * rng:NextNumber(58, 72)
		if (at - Giesserei.AREA_PAD).Magnitude > 20 then
			Scenery.rock(folder, at, rng:NextNumber(0.8, 1.5), rng)
		end
	end
end

function Giesserei.build(parent: Instance): Model
	local model = Instance.new("Model")
	model.Name = "Giesserei"
	-- von der Heimatinsel aus sichtbar: als Wahrzeichen immer geladen
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local rng = Random.new(2)
	local center = Giesserei.CENTER
	local right = OUT:Cross(Vector3.yAxis)

	_ground(model, rng)
	_furnace(model, center + OUT * 34, rng)
	_pool(model, center + right * 40 + OUT * 8, 11, rng)
	_pool(model, center - right * 42 + OUT * 2, 9, rng)
	_pool(model, center - right * 26 + OUT * 46, 7, rng)
	_chimney(model, center + right * 30 + OUT * 44, 34, rng)
	_chimney(model, center - right * 50 + OUT * 30, 26, rng)
	local wallFace = CFrame.lookAt(center, center + OUT)
	_gear(model, wallFace * CFrame.new(24, 12, -34), 18, Kit.ORANGE, 25)
	_gear(model, wallFace * CFrame.new(-26, 9, -30), 12, GLOW, -40)
	local smelt = Giesserei.SMELT_PAD
	Kit.disc(model, "SmeltRim", 7.5, 0.3, smelt, smelt.Y + 0.3, IRON).CanCollide = false
	Kit.disc(model, "SmeltPad", 6, 0.45, smelt, smelt.Y + 0.45, LAVA).CanCollide = false
	_gondola(model, Giesserei.AREA_PAD, TOWARD_HOME)
	_gondola(model, Giesserei.HOME_PAD, OUT)

	-- ArtDirectionService soll die Lavafarben nicht umrechnen
	for _, instance in model:GetDescendants() do
		if instance:IsA("BasePart") then
			instance:SetAttribute("KeepColor", true)
		end
	end
	model.Parent = parent
	return model
end

return Giesserei
