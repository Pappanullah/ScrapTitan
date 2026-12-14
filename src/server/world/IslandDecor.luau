--!strict
-- Deko und Tiefe fuer die Schrottinsel: Grashuegel, Schrottplatz, Baeume, kleine Nachbarinseln.
-- Nur Optik aus einfachen Teilen; Wege, Stationen, Arena und Docks bleiben frei.

local Kit = require(script.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent:WaitForChild("SceneryKit"))
local Landmarks = require(script.Parent:WaitForChild("IslandLandmarks"))
local FerrisWheel = require(script.Parent:WaitForChild("FerrisWheel"))
local Playground = require(script.Parent:WaitForChild("Playground"))
local ScrapProps = require(script.Parent:WaitForChild("ScrapProps"))
local Kenney = require(script.Parent:WaitForChild("KenneyProps"))

local IslandDecor = {}

local GRASS_DARK = Color3.fromRGB(78, 146, 70)
local GRASS_LIGHT = Color3.fromRGB(116, 186, 92)

-- eine Stufe eines Huegels: Kreis mit Oberkante y
type Mound = { x: number, z: number, y: number, radius: number }

-- Winkelbereiche (Grad, 90 = Richtung Startpunkt), die frei bleiben
local function _atWheel(x: number, z: number): boolean
	return (x - FerrisWheel.X) ^ 2 + (z - FerrisWheel.Z) ^ 2 < 24 ^ 2
		or (x - Playground.X) ^ 2 + (z - Playground.Z) ^ 2 < 20 ^ 2
end

local function _isFree(x: number, z: number): boolean
	if _atWheel(x, z) then
		return false
	end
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
	local tones =
		{ GRASS_DARK, GRASS_LIGHT, Color3.fromRGB(128, 176, 74), Color3.fromRGB(136, 148, 82) }
	for i = 1, 130 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local distance = rng:NextNumber(50, radius - 34)
		local x, z = math.cos(angle) * distance, math.sin(angle) * distance
		-- Startweg (x um 0) und Weg zum Verkauf (z um 70) bleiben sauber
		local onPath = math.abs(x) < 17 and z > 0 or (x > 0 and x < 30 and math.abs(z - 70) < 15)
		if not onPath then
			local color = tones[(i % #tones) + 1]
			local size = rng:NextNumber(4, 11)
			local lift = 0.03 + (i % 5) * 0.012
			-- Flecken duerfen sich nicht ueberlappen, sonst flackern sie
			local free = true
			for _, other in patches do
				if
					(Vector2.new(x, z) - Vector2.new(other.X, other.Y)).Magnitude
					< (size + other.Z) / 2
				then
					free = false
				end
			end
			if free then
				table.insert(patches, Vector3.new(x, z, size))
				-- drei versetzte Kreise: unregelmaessiger Grasfleck statt Muenzform
				for n, blob in
					{
						{ 0, 0, 0.72 },
						{ 0.22, 0.12, 0.5 },
						{ -0.14, -0.2, 0.55 },
					}
				do
					_ground(
						Kit.disc(
							folder,
							"GrassPatch",
							size * blob[3],
							0.1,
							Vector3.new(x + size * blob[1], 0, z + size * blob[2]),
							top + lift + n * 0.003,
							color
						)
					)
				end
			end
		end
	end
end

local function _neighbours(folder: Folder, radius: number, rng: Random): ()
	for i = 1, 6 do
		-- eigener Zufall fuer die Palme, damit die Inseln bleiben, wo sie sind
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
		if i % 2 == 0 then
			local spot = CFrame.new(at + Vector3.new(-size * 0.4, 0, size * 0.35))
			Kenney.place(folder, "pirate_palm_detailed_bend", spot, { height = size * 0.8 })
		end
		Scenery.rock(folder, at + Vector3.new(size * 0.45, 0, size * 0.2), size / 22, rng)
	end
end

-- Hoehe der Oberflaeche (Boden oder Huegelstufe) an einer Stelle
local function _surface(mounds: { Mound }, top: number, x: number, z: number): number
	local height = top
	for _, mound in mounds do
		if (x - mound.x) ^ 2 + (z - mound.z) ^ 2 < mound.radius ^ 2 then
			height = math.max(height, mound.y)
		end
	end
	return height
end

-- Stehende Scheibe von y0 nach oben
local function _disc(
	folder: Folder,
	name: string,
	at: Vector3,
	y0: number,
	thick: number,
	radius: number,
	color: Color3
): Part
	local part = Scenery.deco(
		folder,
		name,
		Vector3.new(thick, radius * 2, radius * 2),
		CFrame.new(at.X, y0 + thick / 2, at.Z) * CFrame.Angles(0, 0, math.rad(90)),
		color
	)
	part.Shape = Enum.PartType.Cylinder
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	return part
end

-- Stufenhuegel wie aus dem Spielzeugkasten: Erde an der Seite, Gras obendrauf,
-- jede Stufe so niedrig, dass man hinauflaufen kann
local function _mound(
	folder: Folder,
	mounds: { Mound },
	top: number,
	at: Vector3,
	footprint: number,
	height: number,
	steps: number,
	color: Color3
): ()
	local rise = height / steps
	for level = 1, steps do
		local radius = footprint * (1 - (level - 1) / steps * 0.9)
		local y0 = top + (level - 1) * rise
		_disc(folder, "Hill", at, y0, rise - 0.35, radius - 0.45, Scenery.ROCK)
		local shade = if level % 2 == 0 then color:Lerp(Scenery.GRASS_LIGHT, 0.45) else color
		_disc(folder, "HillCap", at, y0 + rise - 0.4, 0.4, radius, shade)
		table.insert(mounds, { x = at.X, z = at.Z, y = y0 + rise, radius = radius })
	end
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
		local height = if big then 4.5 else 3.9
		_mound(folder, mounds, top, at, if big then 12.5 else 10, height, 3, Scenery.GRASS_DARK)
		local flank = if i % 2 == 0 then 1 else -1
		_mound(folder, mounds, top, at + side * (7 * flank), 7, 2.2, 2, Scenery.GRASS)
		if big then
			_mound(folder, mounds, top, at - side * (7 * flank), 5.5, 1.8, 2, Scenery.GRASS_LIGHT)
		end

		-- Steine und Blumen an der Flanke: kein glatter gruener Ball mehr
		local stone = at + side * (5 * flank) - at.Unit * 6
		Scenery.rock(
			folder,
			Vector3.new(stone.X, _surface(mounds, top, stone.X, stone.Z) - 0.8, stone.Z),
			0.6,
			rng
		)
		local bloom = at - side * (4 * flank) - at.Unit * 9
		Scenery.flowers(
			folder,
			Vector3.new(bloom.X, _surface(mounds, top, bloom.X, bloom.Z) - 0.2, bloom.Z),
			rng
		)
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

-- Wege, Arena, Stationen und Docks bleiben ohne Buesche
local BUSY = {
	{ -26, 71, 11 },
	{ 22, 70, 11 },
	{ 35, 98, 11 },
	{ -26, 117, 11 },
	{ 24, 124, 11 },
}

local function _openGrass(x: number, z: number, radius: number): boolean
	local distance = math.sqrt(x * x + z * z)
	if distance < 47 or distance > radius - 38 then
		return false
	end
	if math.abs(x) < 12 and z > 0 then
		return false
	end
	if x > 0 and x < 24 and math.abs(z - 70) < 9 then
		return false
	end
	for _, spot in BUSY do
		if (x - spot[1]) ^ 2 + (z - spot[2]) ^ 2 < spot[3] ^ 2 then
			return false
		end
	end
	return not ScrapProps.occupies(x, z) and not _atWheel(x, z)
end

-- Fundstuecke auf der Wiese: Name, Hoehe, Haeufigkeit je Runde
local WILD = {
	{ "nature_mushroom_redGroup", 2.4 },
	{ "nature_plant_bushLarge", 2.2 },
	{ "nature_rock_smallA", 1.8 },
	{ "nature_stump_round", 1.6 },
	{ "nature_plant_bushDetailed", 2.8 },
	{ "nature_log_stack", 2.4 },
	{ "nature_mushroom_redGroup", 3.2 },
	{ "nature_tree_plateau", 11 },
}

local function _wild(folder: Folder, mounds: { Mound }, top: number, radius: number): ()
	local rng = Random.new(764)
	local taken: { Vector2 } = {}
	local placed = 0
	for _ = 1, 1500 do
		if placed >= 72 then
			break
		end
		local x = rng:NextNumber(-radius, radius)
		local z = rng:NextNumber(-radius, radius)
		if not _openGrass(x, z, radius) or not _isFree(x, z) then
			continue
		end
		local here = Vector2.new(x, z)
		local crowded = false
		for _, other in taken do
			crowded = crowded or (here - other).Magnitude < 13
		end
		if crowded then
			continue
		end
		local entry = WILD[placed % #WILD + 1]
		local name = entry[1] :: string
		local height = (entry[2] :: number) * rng:NextNumber(0.85, 1.25)
		local at = Vector3.new(x, _surface(mounds, top, x, z) - 0.15, z)
		local base = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		if not Kenney.place(folder, name, base, { height = height }) then
			return
		end
		table.insert(taken, here)
		placed += 1
	end
end

-- Grasbueschel und vereinzelte Blumen, damit die Wiese nicht wie eine Platte aussieht
local function _tufts(folder: Folder, mounds: { Mound }, top: number, radius: number): ()
	local rng = Random.new(762)
	local placed = 0
	for _ = 1, 900 do
		if placed >= 130 then
			break
		end
		local x = rng:NextNumber(-radius, radius)
		local z = rng:NextNumber(-radius, radius)
		if not _openGrass(x, z, radius) then
			continue
		end
		placed += 1
		local at = Vector3.new(x, _surface(mounds, top, x, z), z)
		if placed % 6 == 0 then
			Scenery.flowers(folder, at, rng)
			continue
		end
		local color = if placed % 2 == 0 then GRASS_DARK else GRASS_LIGHT
		local turn = rng:NextNumber(0, math.pi)
		for blade = -1, 1 do
			local height = if blade == 0 then 2.4 else 1.7
			local cf = CFrame.new(at)
				* CFrame.Angles(0, turn, 0)
				* CFrame.new(blade * 0.45, height * 0.4, 0)
				* CFrame.Angles(0, 0, math.rad(-blade * 24))
			_ground(Scenery.deco(folder, "Tuft", Vector3.new(0.45, height, 0.2), cf, color))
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
	_tufts(folder, mounds, top, radius)
	_wild(folder, mounds, top, radius)
	ScrapProps.build(folder, top)
	Scenery.cliffs(folder, top, radius, rng)
	_neighbours(folder, radius, rng)
	Landmarks.build(folder, rng)
	FerrisWheel.build(folder, top)
	Playground.build(folder, top)
	folder.Parent = island
end

return IslandDecor
