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
	for _, y in { 12.7, 22.7, 31.7 } do
		for i = 1, 12 do
			local angle = i / 12 * math.pi * 2
			local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 13.7
			Scenery.ball(folder, "Rivet", 1.1, at + offset + Vector3.new(0, y, 0), GLOW)
		end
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

-- Deko, durch die man laufen kann (nichts, woran man haengen bleibt)
local function _soft(part: Part): Part
	part.CanCollide = false
	part.CastShadow = false
	return part
end

-- Boden: Eisenplatten in zwei Toenen und gluehende Risse vom Ofen weg
local function _floor(folder: Instance, rng: Random): ()
	local center = Giesserei.CENTER
	local top = center.Y
	local light = Color3.fromRGB(122, 96, 106)
	local dark = Color3.fromRGB(78, 60, 72)
	for i = -5, 5 do
		for j = -5, 5 do
			local x, z = i * 14, j * 14
			if (i + j) % 2 == 0 and x * x + z * z < 66 * 66 then
				local at = CFrame.new(center.X + x, top + 0.02, center.Z + z)
				local color = if i % 2 == 0 then light else dark
				_soft(_box(folder, "Plate", Vector3.new(12.6, 0.08, 12.6), at, color))
				_soft(
					_box(
						folder,
						"Bolt",
						Vector3.new(0.7, 0.2, 0.7),
						at * CFrame.new(5, 0.1, 5),
						IRON
					)
				)
			end
		end
	end
	local furnace = center + OUT * 34
	for i = 1, 7 do
		local angle = math.atan2(TOWARD_HOME.Z, TOWARD_HOME.X) + (i - 4) * 0.55
		local from = furnace + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 18
		for step = 1, 4 do
			local bend = angle + rng:NextNumber(-0.6, 0.6)
			local to = from + Vector3.new(math.cos(bend), 0, math.sin(bend)) * rng:NextNumber(6, 10)
			if (to - center).Magnitude > 68 then
				break
			end
			local mid = (from + to) / 2 + Vector3.new(0, 0.1 + i * 0.003, 0)
			local size = Vector3.new(1.3 - step * 0.2, 0.08, (to - from).Magnitude + 0.3)
			_soft(_box(folder, "Crack", size, CFrame.lookAt(mid, mid + (to - from)), LAVA, true))
			from = to
		end
	end
end

-- Kran mit pendelnder Gusspfanne: giesst Lava in das grosse Becken
local function _ladle(folder: Instance, pool: Vector3, side: Vector3): ()
	local mast = pool + side * 17
	_column(folder, "CraneFoot", 4, mast, 2, IRON)
	_column(folder, "CraneMast", 1.4, mast + Vector3.new(0, 2, 0), 28, Kit.ORANGE)
	for y = 6, 26, 5 do
		_column(folder, "CraneBand", 1.7, mast + Vector3.new(0, y, 0), 0.8, IRON)
	end
	local head = mast + Vector3.new(0, 30, 0)
	local tip = pool + Vector3.new(0, 30, 0)
	local span = (tip - head).Magnitude
	local beam = CFrame.lookAt((head + tip) / 2, tip)
	_box(folder, "CraneArm", Vector3.new(1.8, 1.8, span + 3), beam, Kit.ORANGE)
	_box(folder, "CraneWeight", Vector3.new(4, 4, 4), CFrame.new(head + side * 3), IRON)

	local ladle = Instance.new("Model")
	ladle.Name = "Ladle"
	ladle.WorldPivot = CFrame.lookAt(tip, tip + side)
	ladle.Parent = folder
	for _, x in { -3.2, 3.2 } do
		local at = tip + Vector3.new(0, -8, 0) + side:Cross(Vector3.yAxis) * x
		_box(ladle, "Chain", Vector3.new(0.4, 16, 0.4), CFrame.new(at), IRON)
	end
	_column(ladle, "Pot", 4.6, tip + Vector3.new(0, -21, 0), 6, IRON)
	_column(ladle, "PotBand", 5, tip + Vector3.new(0, -18.6, 0), 1, Kit.ORANGE)
	_column(ladle, "PotLava", 4, tip + Vector3.new(0, -15, 0), 0.4, GLOW, true)
	Scenery.swing(ladle, Vector3.new(0, 0, 7), 4)

	_soft(_column(folder, "Pour", 0.9, pool + Vector3.new(0, 1, 0), 8, LAVA, true))
	for i = 0, 2 do
		local drop = _soft(Scenery.ball(folder, "Drop", 2, pool + Vector3.new(0, 9, 0), GLOW))
		drop.Material = Enum.Material.Neon
		Scenery.ride(drop, Vector3.new(0, -8, 0), 0.9, i / 3)
	end
end

-- Foerderband bringt heisse Barren zum Ofen
local function _belt(folder: Instance, from: Vector3, to: Vector3): ()
	local lift = Vector3.new(0, 3, 0)
	local length = (to - from).Magnitude
	local look = CFrame.lookAt((from + to) / 2 + lift, to + lift)
	local dark = Color3.fromRGB(44, 46, 60)
	_box(folder, "Belt", Vector3.new(5, 0.8, length), look, dark).CanCollide = false
	for _, side in { -2.8, 2.8 } do
		local rail = look * CFrame.new(side, 0.3, 0)
		_soft(_box(folder, "BeltRail", Vector3.new(0.6, 1.2, length), rail, Kit.ORANGE))
	end
	for z = -length / 2 + 1, length / 2, 7 do
		local leg = look * CFrame.new(0, -1.7, z)
		_soft(_box(folder, "BeltLeg", Vector3.new(5.4, 2.6, 0.8), leg, IRON))
	end
	for i = 0, 4 do
		local start = CFrame.lookAt(from + lift, to + lift) * CFrame.new(0, 1.2, 0)
		local ingot = _soft(_box(folder, "Ingot", Vector3.new(2.6, 1.2, 1.6), start, GLOW, true))
		Scenery.ride(ingot, to - from, 7, i / 5)
	end
end

local function _ingots(folder: Instance, at: Vector3): ()
	local base = CFrame.lookAt(at, at + TOWARD_HOME)
	for row = 0, 2 do
		for i = 1, 3 - row do
			local cf = base * CFrame.new((i - 2) * 3.4 + row * 1.7, 0.8 + row * 1.5, 0)
			local color = if row == 2 then GLOW else Color3.fromRGB(232, 150, 52)
			_soft(_box(folder, "Stack", Vector3.new(3, 1.4, 1.8), cf, color, row == 2))
		end
	end
end

-- Roboter-Schmied am Amboss
local function _smith(folder: Instance, at: Vector3): ()
	local base = CFrame.lookAt(at, at + TOWARD_HOME)
	local blue = Color3.fromRGB(70, 150, 230)
	for _, x in { -1.1, 1.1 } do
		_soft(_box(folder, "Leg", Vector3.new(1.2, 3, 1.4), base * CFrame.new(x, 1.5, 0), IRON))
	end
	_soft(_box(folder, "Body", Vector3.new(4, 4, 2.6), base * CFrame.new(0, 5, 0), blue))
	_soft(
		_box(folder, "Belly", Vector3.new(2.2, 2, 0.2), base * CFrame.new(0, 5, -1.4), GLOW, true)
	)
	_soft(
		_box(folder, "Head", Vector3.new(2.8, 2.4, 2.4), base * CFrame.new(0, 8.3, 0), Kit.ORANGE)
	)
	for _, x in { -0.6, 0.6 } do
		local eye = base * CFrame.new(x, 8.5, -1.25)
		_soft(_box(folder, "Eye", Vector3.new(0.6, 0.6, 0.2), eye, Color3.new(1, 1, 1), true))
	end
	_soft(_box(folder, "Arm", Vector3.new(0.9, 3.4, 0.9), base * CFrame.new(-2.6, 4.8, 0), IRON))
	local anvil = base * CFrame.new(1.6, 0, -4)
	_soft(_box(folder, "AnvilFoot", Vector3.new(2, 2, 2), anvil * CFrame.new(0, 1, 0), IRON))
	_soft(_box(folder, "AnvilTop", Vector3.new(4, 1, 2.2), anvil * CFrame.new(0, 2.5, 0), IRON))
	_soft(
		_box(folder, "Work", Vector3.new(2, 0.5, 0.8), anvil * CFrame.new(0, 3.25, 0), LAVA, true)
	)

	local arm = Instance.new("Model")
	arm.Name = "HammerArm"
	local shoulder = base * CFrame.new(2.6, 6.2, 0)
	arm.WorldPivot = shoulder
	arm.Parent = folder
	_soft(_box(arm, "Upper", Vector3.new(0.9, 0.9, 3.6), shoulder * CFrame.new(0, 0, -1.8), IRON))
	_soft(
		_box(arm, "Handle", Vector3.new(0.5, 2.4, 0.5), shoulder * CFrame.new(0, -0.8, -3.6), BRICK)
	)
	_soft(
		_box(arm, "Hammer", Vector3.new(1.4, 1.4, 2.6), shoulder * CFrame.new(-0.4, -2, -3.8), IRON)
	)
	Scenery.swing(arm, Vector3.new(34, 0, 0), 1.1)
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
	_floor(model, rng)
	_furnace(model, center + OUT * 34, rng)
	_pool(model, center + right * 40 + OUT * 8, 11, rng)
	_pool(model, center - right * 42 + OUT * 2, 9, rng)
	_pool(model, center - right * 26 + OUT * 46, 7, rng)
	_chimney(model, center + right * 30 + OUT * 44, 34, rng)
	_chimney(model, center - right * 50 + OUT * 30, 26, rng)
	_ladle(model, center + right * 40 + OUT * 8, right)
	_belt(model, center - right * 34 + OUT * 14, center - right * 12 + OUT * 30)
	_ingots(model, center + right * 22 + OUT * 24)
	_ingots(model, center - right * 36 - OUT * 18)
	_smith(model, center - right * 22 - OUT * 4)
	local smelt = Giesserei.SMELT_PAD
	Kit.disc(model, "SmeltRim", 7.5, 0.3, smelt, smelt.Y + 0.3, IRON).CanCollide = false
	Kit.disc(model, "SmeltPad", 6, 0.45, smelt, smelt.Y + 0.45, LAVA).CanCollide = false
	_gondola(model, Giesserei.AREA_PAD, TOWARD_HOME)
	_gondola(model, Giesserei.HOME_PAD, OUT)

	-- Schlacke statt blassblauer Felsquader
	for _, instance in model:GetDescendants() do
		if instance:IsA("BasePart") and instance.Name == "Rock" then
			instance.Color = if instance.Size.X > 3.4 then ROCK else IRON
			instance.Material = Enum.Material.Slate
		end
	end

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
