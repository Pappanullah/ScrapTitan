--!strict
-- Weltausbau W1: Inseln fuer Zonen aus WorldConfig (Zahnrad-Wueste, Saeure-Suempfe).
-- Nur Optik und Plaetze; Reise und Beute stehen im ZoneTravelService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local WorldConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldConfig"))

local Kit = require(script.Parent.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))

local ZoneIsland = {}

ZoneIsland.RADIUS = 90
-- Weg zur Heimatinsel: Platz dort und Platz hier
ZoneIsland.HOME_PAD_DISTANCE = 120
-- seitlicher Versatz je Zone: auf der Heimatinsel ausgemessene freie Plaetze
local HOME_PAD_SIDE: { [string]: number } = {
	GearDesert = 20,
	AcidSwamp = 20,
	IceFactory = -34,
	LavaForge = 20,
}

export type Layout = {
	zoneId: WorldConfig.ZoneId,
	center: Vector3,
	out: Vector3,
	towardHome: Vector3,
	homePad: Vector3,
	areaPad: Vector3,
	homeArrival: Vector3,
	areaArrival: Vector3,
	oreCenter: Vector3,
}

function ZoneIsland.layout(zoneId: WorldConfig.ZoneId): Layout
	local def = WorldConfig.get(zoneId)
	local center = def.center :: Vector3
	local flat = Vector3.new(center.X, 0, center.Z)
	local out = flat.Unit
	local toward = -out
	-- seitlich versetzt, damit der Platz nicht auf dem Startpunkt liegt
	local side = Vector3.new(-out.Z, 0, out.X)
	local offset = HOME_PAD_SIDE[zoneId] or 34
	local homePad = out * ZoneIsland.HOME_PAD_DISTANCE + side * offset + Vector3.new(0, 0.75, 0)
	local areaPad = center + toward * 62 + Vector3.new(0, 0, 0)
	return {
		zoneId = zoneId,
		center = center,
		out = out,
		towardHome = toward,
		homePad = homePad,
		areaPad = areaPad,
		homeArrival = homePad + toward * 0 + side * -12 + Vector3.new(0, 4, 0),
		areaArrival = areaPad + out * 12 + Vector3.new(0, 4, 0),
		oreCenter = center + out * 8,
	}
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
	local part = Scenery.disc(folder, name, radius, height, bottom, bottom.Y + height, color)
	if neon then
		part.Material = Enum.Material.Neon
		part.CastShadow = false
	end
	return part
end

local function _box(folder: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	return Scenery.deco(folder, name, size, cf, color)
end

-- Seilbahn-Platz wie in der Giesserei: Scheibe, zwei Pfosten, Kabine
local function _gondola(folder: Instance, pad: Vector3, toward: Vector3, accent: Color3): ()
	local base = CFrame.lookAt(pad, pad + toward)
	Scenery.disc(folder, "LiftPad", 7, 0.4, pad, pad.Y + 0.4, accent).CanCollide = false
	for _, side in { -1, 1 } do
		_box(
			folder,
			"LiftPost",
			Vector3.new(1.4, 14, 1.4),
			base * CFrame.new(side * 6, 7, -4),
			Kit.METAL
		)
	end
	_box(folder, "LiftBeam", Vector3.new(14, 1.4, 1.4), base * CFrame.new(0, 14, -4), Kit.METAL)
	_box(folder, "Cabin", Vector3.new(7, 5, 5), base * CFrame.new(0, 7, -4), accent)
	_box(folder, "CabinRoof", Vector3.new(8, 1, 6), base * CFrame.new(0, 9.9, -4), Kit.METAL)
end

local function _ground(
	folder: Instance,
	center: Vector3,
	ground: Color3,
	rock: Color3,
	rim: Color3
): ()
	local flat = Vector3.new(center.X, 0, center.Z)
	local top = center.Y
	local radius = ZoneIsland.RADIUS
	Scenery.disc(folder, "Ground", radius, 4, flat, top, ground)
	Scenery.disc(folder, "RockUpper", radius * 0.8, 14, flat, top - 4, rock)
	Scenery.disc(folder, "RockLower", radius * 0.45, 22, flat, top - 18, rock)
	local segments = 36
	local length = 2 * math.pi * (radius - 1.5) / segments
	for i = 1, segments do
		local angle = (i / segments) * math.pi * 2
		local pos = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (radius - 1.5)
		local cf = CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
		_box(folder, "Rim", Vector3.new(length + 0.6, 2.2, 2.2), cf * CFrame.new(0, 1.1, 0), rim)
		local wall =
			Kit.part(folder, "Wall", Vector3.new(length + 1, 40, 1), cf * CFrame.new(0, 20, 0), rim)
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
		wall:SetAttribute("GewollteWand", true)
	end
end

local function _polar(center: Vector3, angle: number, reach: number): Vector3
	return center + Vector3.new(math.cos(angle) * reach, 0, math.sin(angle) * reach)
end

-- ZAHNRAD-WUESTE ---------------------------------------------------------

local SAND = Color3.fromRGB(236, 198, 120)
local SAND_DARK = Color3.fromRGB(214, 168, 92)
local BRASS = Color3.fromRGB(226, 160, 48)
local COPPER = Color3.fromRGB(200, 98, 56)
local OASIS = Color3.fromRGB(60, 190, 230)
local PALM = Color3.fromRGB(70, 180, 80)

local function _gear(
	folder: Instance,
	at: Vector3,
	radius: number,
	color: Color3,
	spin: boolean
): ()
	local body = _column(folder, "Gear", radius, at, 2.4, color)
	for i = 1, 10 do
		local angle = i / 10 * math.pi * 2
		local pos = _polar(at, angle, radius + 1.2) + Vector3.new(0, 1.2, 0)
		_box(
			folder,
			"Tooth",
			Vector3.new(3.4, 2.4, 2.6),
			CFrame.lookAt(pos, at + Vector3.new(0, 1.2, 0)),
			color
		)
	end
	_column(folder, "GearHub", radius * 0.28, at + Vector3.new(0, 2.4, 0), 1.4, COPPER)
	if spin then
		Scenery.spin(body, Vector3.new(0, 0.5, 0))
	end
end

local function _clockTower(folder: Instance, at: Vector3): ()
	_column(folder, "TowerBase", 12, at, 6, COPPER)
	_column(folder, "TowerBody", 8, at + Vector3.new(0, 6, 0), 34, BRASS)
	_column(folder, "TowerRing", 10, at + Vector3.new(0, 24, 0), 2, COPPER)
	_column(folder, "TowerTop", 9, at + Vector3.new(0, 40, 0), 3, COPPER)
	-- grosses Zifferblatt zur Heimat hin
	local face =
		_column(folder, "Dial", 7, at + Vector3.new(0, 30, 0), 1, Color3.fromRGB(250, 240, 214))
	face.CFrame = CFrame.new(at + Vector3.new(0, 30, -8))
		* CFrame.Angles(math.pi / 2, 0, math.pi / 2)
	_box(
		folder,
		"Hand",
		Vector3.new(0.8, 5, 0.6),
		CFrame.new(at + Vector3.new(0, 31.5, -8.8)),
		COPPER
	)
	local pendulum = _box(
		folder,
		"Pendulum",
		Vector3.new(1, 12, 1),
		CFrame.new(at + Vector3.new(0, 14, -8.5)),
		BRASS
	)
	Scenery.swing(pendulum, Vector3.new(0, 0, 25), 2)
end

local function _oasis(folder: Instance, at: Vector3, rng: Random): ()
	_column(folder, "OasisRim", 15, at, 0.8, SAND_DARK)
	local water = _column(folder, "OasisWater", 13.5, at, 1, OASIS)
	water.Material = Enum.Material.Glass
	water.Transparency = 0.25
	for i = 1, 5 do
		local angle = i / 5 * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
		local base = _polar(at, angle, 16)
		_column(
			folder,
			"PalmTrunk",
			0.8,
			base,
			9 + rng:NextNumber(0, 3),
			Color3.fromRGB(150, 100, 60)
		)
		for j = 1, 4 do
			local leaf = Scenery.ball(
				folder,
				"PalmLeaf",
				6,
				base + Vector3.new(math.cos(j * 1.57) * 2.4, 11, math.sin(j * 1.57) * 2.4),
				PALM
			)
			leaf.Size = Vector3.new(7, 1.2, 3)
		end
	end
end

local function _buildDesert(folder: Instance, layout: Layout): ()
	local rng = Random.new(2)
	local center = layout.center
	_ground(folder, center, SAND, SAND_DARK, BRASS)
	_gondola(folder, layout.areaPad, layout.towardHome, BRASS)
	if AssetRegistry.has("LAND_wueste") then
		AssetRegistry.cloneVisual("LAND_wueste", CFrame.new(center + layout.out * 22), folder, {
			anchored = true,
			canCollide = false,
			alignBottom = true,
			skipPbrAutoMap = true,
			maxExtent = 26,
		})
	end
	_clockTower(folder, center + layout.out * 18)
	_oasis(folder, center - layout.out * 6 + Vector3.new(34, 0, 0), rng)
	-- Zahnraeder, mehrere drehen sich
	for i = 1, 7 do
		local angle = i / 7 * math.pi * 2 + 0.3
		_gear(
			folder,
			_polar(center, angle, rng:NextNumber(40, 74)) + Vector3.new(0, 0.5, 0),
			rng:NextNumber(5, 11),
			if i % 2 == 0 then BRASS else COPPER,
			i % 3 ~= 0
		)
	end
	-- Duenen
	for _ = 1, 16 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(20, 78))
		local dune = Scenery.ball(
			folder,
			"Dune",
			rng:NextNumber(14, 26),
			pos + Vector3.new(0, -3, 0),
			if rng:NextNumber() > 0.5 then SAND else SAND_DARK
		)
		dune.Size = Vector3.new(dune.Size.X, dune.Size.Y * 0.35, dune.Size.Z * 1.3)
		dune.CanCollide = true
	end
	-- Kakteen-Rohre
	for _ = 1, 14 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(24, 70))
		_column(folder, "Cactus", 1.2, pos, rng:NextNumber(4, 8), PALM)
		_column(folder, "CactusArm", 0.8, pos + Vector3.new(1.5, 3, 0), 2.5, PALM)
	end
end

-- SAEURE-SUEMPFE ---------------------------------------------------------

local MUD = Color3.fromRGB(74, 104, 62)
local MUD_DARK = Color3.fromRGB(52, 78, 50)
local ACID = Color3.fromRGB(130, 235, 70)
local WOOD = Color3.fromRGB(122, 92, 62)
local SHROOM = Color3.fromRGB(220, 90, 170)

local function _pool(folder: Instance, at: Vector3, radius: number, rng: Random): ()
	_column(folder, "PoolRim", radius + 1.4, at, 0.9, WOOD)
	local liquid = _column(folder, "AcidPool", radius, at, 1.1, ACID, true)
	liquid.Transparency = 0.2
	for _ = 1, 3 do
		local bubble = Scenery.ball(
			folder,
			"Bubble",
			rng:NextNumber(1, 2.4),
			_polar(at, rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, radius * 0.7))
				+ Vector3.new(0, 1.4, 0),
			ACID
		)
		bubble.Material = Enum.Material.Neon
		Scenery.bob(bubble, rng:NextNumber(0.4, 1.0), rng:NextNumber(1.6, 3))
	end
end

local function _deadTree(folder: Instance, at: Vector3, rng: Random): ()
	local height = rng:NextNumber(10, 17)
	_column(folder, "DeadTrunk", 1.2, at, height, WOOD)
	for i = 1, 3 do
		local branch = _box(
			folder,
			"DeadBranch",
			Vector3.new(0.8, 0.8, 6),
			CFrame.new(at + Vector3.new(0, height * (0.5 + i * 0.15), 0))
				* CFrame.Angles(0, i * 2.1, 0.5)
				* CFrame.new(0, 0, 2.5),
			WOOD
		)
		branch.CanCollide = false
	end
end

local function _mushroom(folder: Instance, at: Vector3, rng: Random): ()
	local height = rng:NextNumber(3, 7)
	_column(folder, "Stem", 0.9, at, height, Color3.fromRGB(240, 230, 210))
	local cap = _column(
		folder,
		"Cap",
		rng:NextNumber(2.5, 4.5),
		at + Vector3.new(0, height, 0),
		1.4,
		SHROOM
	)
	cap.Material = Enum.Material.Neon
	cap.CastShadow = false
end

local function _boardwalk(folder: Instance, from: Vector3, to: Vector3): ()
	local length = (to - from).Magnitude
	local mid = (from + to) / 2 + Vector3.new(0, 0.3, 0)
	local walk =
		Kit.part(folder, "Boardwalk", Vector3.new(7, 0.6, length), CFrame.lookAt(mid, to), WOOD)
	walk:SetAttribute("KeepColor", true)
	walk.CanQuery = false
end

local function _hut(folder: Instance, at: Vector3): ()
	_box(folder, "HutFloor", Vector3.new(16, 1, 16), CFrame.new(at + Vector3.new(0, 4.5, 0)), WOOD)
	for _, x in { -7, 7 } do
		for _, z in { -7, 7 } do
			_column(folder, "HutStilt", 0.7, at + Vector3.new(x, 0, z), 5, WOOD)
		end
	end
	_box(
		folder,
		"HutBack",
		Vector3.new(16, 8, 1),
		CFrame.new(at + Vector3.new(0, 9, 7.5)),
		MUD_DARK
	)
	_box(
		folder,
		"HutRoof",
		Vector3.new(19, 1.2, 19),
		CFrame.new(at + Vector3.new(0, 14, 0)),
		Color3.fromRGB(88, 140, 70)
	)
	local lamp = Scenery.ball(folder, "HutLamp", 2.4, at + Vector3.new(0, 11, -6), ACID)
	lamp.Material = Enum.Material.Neon
	Scenery.bob(lamp, 0.5, 2)
end

local function _buildSwamp(folder: Instance, layout: Layout): ()
	local rng = Random.new(3)
	local center = layout.center
	_ground(folder, center, MUD, MUD_DARK, WOOD)
	_gondola(folder, layout.areaPad, layout.towardHome, ACID)
	_hut(folder, center + layout.out * 22)
	_boardwalk(folder, layout.areaPad + layout.out * 8, center + layout.out * 10)
	for i = 1, 6 do
		local angle = i / 6 * math.pi * 2 + 0.5
		_pool(
			folder,
			_polar(center, angle, rng:NextNumber(30, 62)) + Vector3.new(0, 0.75, 0),
			rng:NextNumber(7, 13),
			rng
		)
	end
	for _ = 1, 14 do
		_deadTree(
			folder,
			_polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(20, 80))
				+ Vector3.new(0, 0.75, 0),
			rng
		)
	end
	for _ = 1, 22 do
		_mushroom(
			folder,
			_polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(16, 82))
				+ Vector3.new(0, 0.75, 0),
			rng
		)
	end
end

-- EISFABRIK --------------------------------------------------------------

local SNOW = Color3.fromRGB(232, 244, 255)
local SNOW_DARK = Color3.fromRGB(190, 215, 240)
local ICE = Color3.fromRGB(130, 210, 255)
local STEEL = Color3.fromRGB(90, 110, 140)
local WARN = Color3.fromRGB(255, 190, 40)

local function _buildIce(folder: Instance, layout: Layout): ()
	local rng = Random.new(4)
	local center = layout.center
	_ground(folder, center, SNOW, SNOW_DARK, ICE)
	_gondola(folder, layout.areaPad, layout.towardHome, ICE)
	-- Fabrikhalle mit zwei Schornsteinen
	local hall = center + layout.out * 30
	_box(folder, "Hall", Vector3.new(30, 14, 18), CFrame.new(hall + Vector3.new(0, 7, 0)), STEEL)
	_box(folder, "HallRoof", Vector3.new(32, 2, 20), CFrame.new(hall + Vector3.new(0, 15, 0)), SNOW)
	for _, x in { -10, 10 } do
		_column(folder, "Chimney", 2.6, hall + Vector3.new(x, 16, 0), 16, STEEL)
		for i = 1, 3 do
			local puff =
				Scenery.ball(folder, "Puff", 4 + i, hall + Vector3.new(x, 32 + i * 4, 0), SNOW)
			puff.Transparency = 0.3
			puff.CanCollide = false
			Scenery.bob(puff, 1.5, 3 + i)
		end
	end
	-- Foerderband mit Kisten
	local belt = center - layout.out * 8 + Vector3.new(0, 0, 22)
	_box(folder, "Belt", Vector3.new(34, 1.4, 6), CFrame.new(belt + Vector3.new(0, 0.8, 0)), STEEL)
	for i = -2, 2 do
		_box(
			folder,
			"Crate",
			Vector3.new(3.4, 3.4, 3.4),
			CFrame.new(belt + Vector3.new(i * 6.5, 3.2, 0)),
			WARN
		)
	end
	-- Eiskristalle
	for _ = 1, 24 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(24, 80))
		local height = rng:NextNumber(4, 12)
		local crystal = _box(
			folder,
			"Crystal",
			Vector3.new(2, height, 2),
			CFrame.new(pos + Vector3.new(0, height / 2, 0))
				* CFrame.Angles(
					rng:NextNumber(-0.3, 0.3),
					rng:NextNumber(0, 3),
					rng:NextNumber(-0.3, 0.3)
				),
			ICE
		)
		crystal.Material = Enum.Material.Neon
		crystal.Transparency = 0.3
	end
	-- Schneehaufen
	for _ = 1, 12 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(20, 78))
		local heap = Scenery.ball(
			folder,
			"Snowheap",
			rng:NextNumber(8, 16),
			pos + Vector3.new(0, -2, 0),
			SNOW
		)
		heap.Size = Vector3.new(heap.Size.X, heap.Size.Y * 0.45, heap.Size.Z)
	end
end

-- LAVA-SCHMIEDE ----------------------------------------------------------

local BASALT = Color3.fromRGB(70, 54, 60)
local BASALT_DARK = Color3.fromRGB(46, 36, 44)
local LAVA = Color3.fromRGB(255, 110, 30)
local EMBER = Color3.fromRGB(255, 200, 60)

local function _buildLava(folder: Instance, layout: Layout): ()
	local rng = Random.new(5)
	local center = layout.center
	_ground(folder, center, BASALT, BASALT_DARK, LAVA)
	_gondola(folder, layout.areaPad, layout.towardHome, LAVA)
	-- Vulkan
	local volcano = center + layout.out * 30
	for i, radius in { 18, 14, 10, 7 } do
		_column(folder, "Volcano", radius, volcano + Vector3.new(0, (i - 1) * 7, 0), 7, BASALT_DARK)
	end
	_column(folder, "Crater", 5.6, volcano + Vector3.new(0, 28, 0), 1, LAVA, true)
	for i = 1, 4 do
		local spark = Scenery.ball(
			folder,
			"Spark",
			2.6,
			volcano + Vector3.new(math.cos(i * 1.6) * 3, 32 + i * 3, math.sin(i * 1.6) * 3),
			EMBER
		)
		spark.Material = Enum.Material.Neon
		spark.CanCollide = false
		Scenery.bob(spark, 3, 1.2 + i * 0.3)
	end
	-- Lavaseen (nur Aussehen)
	for i = 1, 5 do
		local angle = i / 5 * math.pi * 2 + 0.7
		local at = _polar(center, angle, rng:NextNumber(34, 62)) + Vector3.new(0, 0.75, 0)
		local radius = rng:NextNumber(6, 11)
		_column(folder, "LavaRim", radius + 1.4, at, 0.7, BASALT_DARK)
		_column(folder, "LavaPool", radius, at, 0.9, LAVA, true)
	end
	-- Amboss und Haemmer
	local anvil = center - layout.out * 10 + Vector3.new(18, 0, 0)
	_box(
		folder,
		"AnvilFoot",
		Vector3.new(6, 4, 4),
		CFrame.new(anvil + Vector3.new(0, 2, 0)),
		BASALT_DARK
	)
	_box(
		folder,
		"AnvilTop",
		Vector3.new(12, 3, 5),
		CFrame.new(anvil + Vector3.new(0, 5.5, 0)),
		Kit.METAL
	)
	local hammer = _box(
		folder,
		"Hammer",
		Vector3.new(4, 3, 3),
		CFrame.new(anvil + Vector3.new(0, 14, 0)),
		EMBER
	)
	Scenery.bob(hammer, 3.5, 1.4)
	-- Felsnadeln
	for _ = 1, 18 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(26, 80))
		_column(folder, "Spire", rng:NextNumber(1, 2.4), pos, rng:NextNumber(4, 12), BASALT_DARK)
	end
end

-- HIMMELSSCHIFF-ARCHIPEL -------------------------------------------------

local CLOUD = Color3.fromRGB(245, 248, 255)
local SKY_GRASS = Color3.fromRGB(150, 220, 140)
local SKY_ROCK = Color3.fromRGB(150, 140, 180)
local BALLOONS = {
	Color3.fromRGB(255, 90, 100),
	Color3.fromRGB(255, 200, 50),
	Color3.fromRGB(80, 180, 255),
	Color3.fromRGB(190, 110, 255),
}

local function _buildSky(folder: Instance, layout: Layout): ()
	local rng = Random.new(6)
	local center = layout.center
	_ground(folder, center, SKY_GRASS, SKY_ROCK, CLOUD)
	_gondola(folder, layout.areaPad, layout.towardHome, BALLOONS[3])
	-- Ankermast
	local mast = center + layout.out * 28
	_column(folder, "Mast", 2, mast, 40, SKY_ROCK)
	-- Luftschiffe ueber der Insel
	for i = 1, 3 do
		local at = _polar(center, i * 2.1, 46) + Vector3.new(0, 30 + i * 6, 0)
		local hull = Scenery.ball(folder, "Airship", 10, at, BALLOONS[i])
		hull.Size = Vector3.new(22, 9, 9)
		hull.CanCollide = false
		local gondola = _box(
			folder,
			"Gondola",
			Vector3.new(8, 3, 4),
			CFrame.new(at - Vector3.new(0, 7, 0)),
			WOOD
		)
		gondola.CanCollide = false
		Scenery.bob(hull, 2, 3 + i)
		Scenery.bob(gondola, 2, 3 + i)
	end
	-- Ballons an Seilen
	for i = 1, 14 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(22, 80))
		local height = rng:NextNumber(9, 18)
		_column(folder, "String", 0.15, pos, height, CLOUD)
		local balloon = Scenery.ball(
			folder,
			"Balloon",
			5,
			pos + Vector3.new(0, height + 2, 0),
			BALLOONS[i % 4 + 1]
		)
		balloon.CanCollide = false
		Scenery.bob(balloon, 0.8, rng:NextNumber(2, 4))
	end
	-- Wolken am Rand
	for i = 1, 16 do
		local pos = _polar(center, i / 16 * math.pi * 2, 96)
			+ Vector3.new(0, rng:NextNumber(-10, 2), 0)
		local cloud = Scenery.ball(folder, "Cloud", rng:NextNumber(10, 18), pos, CLOUD)
		cloud.CanCollide = false
		cloud.Transparency = 0.15
	end
end

-- TIEFSEE-WRACKFELD ------------------------------------------------------

local DEEP = Color3.fromRGB(34, 70, 96)
local DEEP_DARK = Color3.fromRGB(22, 46, 70)
local GLOW = Color3.fromRGB(100, 250, 220)
local RUST = Color3.fromRGB(150, 84, 60)

local function _buildAbyss(folder: Instance, layout: Layout): ()
	local rng = Random.new(7)
	local center = layout.center
	_ground(folder, center, DEEP, DEEP_DARK, GLOW)
	_gondola(folder, layout.areaPad, layout.towardHome, GLOW)
	-- grosses Wrack
	local wreck = center + layout.out * 28
	local hull = CFrame.new(wreck + Vector3.new(0, 7, 0)) * CFrame.Angles(0, 0.6, 0.25)
	_box(folder, "Hull", Vector3.new(16, 12, 40), hull, RUST)
	_box(folder, "Deck", Vector3.new(18, 1.5, 42), hull * CFrame.new(0, 6.5, 0), WOOD)
	for _, z in { -10, 10 } do
		_box(folder, "Mast", Vector3.new(1.4, 26, 1.4), hull * CFrame.new(0, 20, z), WOOD)
		for i = -1, 1 do
			local port = Scenery.ball(
				folder,
				"Porthole",
				3,
				(hull * CFrame.new(8.2, i * 3, z)).Position,
				GLOW
			)
			port.Material = Enum.Material.Neon
			port.CanCollide = false
		end
	end
	-- Korallen und Seegras
	for i = 1, 28 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(24, 82))
		local height = rng:NextNumber(3, 9)
		if i % 2 == 0 then
			local weed = _box(
				folder,
				"Seaweed",
				Vector3.new(0.8, height, 0.8),
				CFrame.new(pos + Vector3.new(0, height / 2, 0)),
				PALM
			)
			weed.CanCollide = false
			Scenery.swing(weed, Vector3.new(8, 0, 8), rng:NextNumber(2, 4))
		else
			_column(folder, "CoralStem", 0.9, pos, height, SHROOM)
			local head =
				Scenery.ball(folder, "CoralHead", 3.4, pos + Vector3.new(0, height, 0), GLOW)
			head.Material = Enum.Material.Neon
			head.CanCollide = false
		end
	end
	-- Blasen
	for i = 1, 14 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(10, 70))
		local bubble = Scenery.ball(
			folder,
			"Bubble",
			rng:NextNumber(1, 2.6),
			pos + Vector3.new(0, 8 + i, 0),
			CLOUD
		)
		bubble.Transparency = 0.5
		bubble.CanCollide = false
		Scenery.bob(bubble, 4, rng:NextNumber(3, 6))
	end
end

-- NEON-STADT-RUINE -------------------------------------------------------

local ASPHALT = Color3.fromRGB(46, 42, 66)
local ASPHALT_DARK = Color3.fromRGB(30, 28, 48)
local NEON_PINK = Color3.fromRGB(255, 70, 200)
local NEON_BLUE = Color3.fromRGB(60, 220, 255)

local function _buildNeon(folder: Instance, layout: Layout): ()
	local rng = Random.new(8)
	local center = layout.center
	_ground(folder, center, ASPHALT, ASPHALT_DARK, NEON_PINK)
	_gondola(folder, layout.areaPad, layout.towardHome, NEON_BLUE)
	-- kaputte Haeuser mit leuchtenden Fenstern
	for i = 1, 9 do
		local angle = i / 9 * math.pi * 2 + 0.2
		local pos = _polar(center, angle, rng:NextNumber(52, 72))
		local height = rng:NextNumber(14, 38)
		local turn = CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
		_box(
			folder,
			"Tower",
			Vector3.new(12, height, 10),
			turn * CFrame.new(0, height / 2, 0),
			ASPHALT_DARK
		)
		for y = 4, height - 3, 6 do
			local strip = _box(
				folder,
				"Window",
				Vector3.new(8, 1.6, 0.4),
				turn * CFrame.new(0, y, -5.2),
				if rng:NextNumber() > 0.5 then NEON_PINK else NEON_BLUE
			)
			strip.Material = Enum.Material.Neon
			strip.CanCollide = false
		end
	end
	-- Strassenlampen und Autos
	for i = 1, 8 do
		local pos = _polar(center, i / 8 * math.pi * 2, 34)
		_column(folder, "Lamp", 0.5, pos, 9, ASPHALT_DARK)
		local bulb = Scenery.ball(folder, "Bulb", 2.2, pos + Vector3.new(0, 10, 0), NEON_BLUE)
		bulb.Material = Enum.Material.Neon
		bulb.CanCollide = false
	end
	for _ = 1, 7 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(20, 46))
		local turn = CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
		_box(
			folder,
			"Car",
			Vector3.new(5, 2, 9),
			turn * CFrame.new(0, 1.6, 0),
			BALLOONS[rng:NextInteger(1, 4)]
		)
		_box(folder, "CarTop", Vector3.new(4.4, 1.6, 4), turn * CFrame.new(0, 3.4, 0), ASPHALT_DARK)
	end
end

-- REAKTOR-KERN -----------------------------------------------------------

local PLATE = Color3.fromRGB(96, 96, 112)
local PLATE_DARK = Color3.fromRGB(58, 58, 74)
local CORE = Color3.fromRGB(255, 220, 60)
local RADIO = Color3.fromRGB(130, 255, 90)

local function _buildReactor(folder: Instance, layout: Layout): ()
	local rng = Random.new(9)
	local center = layout.center
	_ground(folder, center, PLATE, PLATE_DARK, CORE)
	_gondola(folder, layout.areaPad, layout.towardHome, CORE)
	-- Reaktor mit schwebendem Kern und Ringen
	local heart = center + layout.out * 26
	_column(folder, "ReactorBase", 14, heart, 4, PLATE_DARK)
	local ball = Scenery.ball(folder, "Core", 10, heart + Vector3.new(0, 18, 0), CORE)
	ball.Material = Enum.Material.Neon
	ball.CanCollide = false
	Scenery.bob(ball, 2, 3)
	for i = 1, 3 do
		for j = 1, 12 do
			local turn = CFrame.new(heart + Vector3.new(0, 18, 0))
				* CFrame.Angles(i * 1.1, i, 0)
				* CFrame.Angles(0, j / 12 * math.pi * 2, 0)
			local piece = _box(
				folder,
				"Ring",
				Vector3.new(4, 0.8, 0.8),
				turn * CFrame.new(0, 0, -7 - i * 2),
				PLATE
			)
			piece.CanCollide = false
		end
	end
	-- Kuehltuerme mit Dampf
	for _, angle in { 0.9, 2.6, 4.3, 5.6 } do
		local pos = _polar(center, angle, 64)
		_column(folder, "Cooling", 8, pos, 16, PLATE)
		_column(folder, "CoolingRim", 9, pos + Vector3.new(0, 16, 0), 2, PLATE_DARK)
		local steam = Scenery.ball(folder, "Steam", 12, pos + Vector3.new(0, 26, 0), CLOUD)
		steam.Transparency = 0.45
		steam.CanCollide = false
		Scenery.bob(steam, 2.5, rng:NextNumber(3, 5))
	end
	-- Faesser und Rohre
	for _ = 1, 22 do
		local pos = _polar(center, rng:NextNumber(0, math.pi * 2), rng:NextNumber(22, 80))
		_column(folder, "Barrel", 1.8, pos, 3.6, PLATE_DARK)
		local lid = _column(folder, "BarrelGlow", 1.4, pos + Vector3.new(0, 3.6, 0), 0.4, RADIO)
		lid.Material = Enum.Material.Neon
	end
end

local THEMES: { [string]: (Folder, Layout) -> () } = {
	GearDesert = _buildDesert,
	AcidSwamp = _buildSwamp,
	IceFactory = _buildIce,
	LavaForge = _buildLava,
	SkyArchipelago = _buildSky,
	AbyssWreck = _buildAbyss,
	NeonRuins = _buildNeon,
	ReactorCore = _buildReactor,
}

function ZoneIsland.build(parent: Instance, zoneId: WorldConfig.ZoneId): (Folder, Layout)
	local layout = ZoneIsland.layout(zoneId)
	local folder = Instance.new("Folder")
	folder.Name = "Zone_" .. zoneId
	THEMES[zoneId](folder, layout)
	-- Heimat-Seite: Seilbahn-Platz
	local accent = WorldConfig.get(zoneId).accent
	_gondola(folder, layout.homePad, layout.out, accent)
	for _, instance in folder:GetDescendants() do
		if
			instance:IsA("BasePart")
			and math.max(instance.Size.X, instance.Size.Y, instance.Size.Z) < 3
		then
			instance.CastShadow = false
		end
	end
	folder.Parent = parent
	return folder, layout
end

return ZoneIsland
