--!strict
-- O76 Paket B2: Spielzeug-Natur fuer die Insel (Baeume, Felsen, Blumen, Wolken, Klippen).
-- Nur Optik aus einfachen Teilen.

local CollectionService = game:GetService("CollectionService")

local Kit = require(script.Parent:WaitForChild("StationKit"))
local Kenney = require(script.Parent:WaitForChild("KenneyProps"))

local SceneryKit = {}

SceneryKit.GRASS = Color3.fromRGB(94, 165, 82)
SceneryKit.GRASS_DARK = Color3.fromRGB(78, 146, 70)
SceneryKit.GRASS_LIGHT = Color3.fromRGB(128, 200, 96)
SceneryKit.ROCK = Color3.fromRGB(196, 146, 108)
SceneryKit.ROCK_DARK = Color3.fromRGB(164, 114, 86)

local LEAF = Color3.fromRGB(46, 150, 74)
local LEAF_LIGHT = Color3.fromRGB(88, 184, 78)
local PINE = Color3.fromRGB(32, 126, 92)
local TRUNK = Color3.fromRGB(150, 98, 58)
local STONE = Color3.fromRGB(170, 178, 196)
local STONE_DARK = Color3.fromRGB(134, 142, 164)
local CLOUD = Color3.fromRGB(246, 251, 255)
local FLOWERS = {
	Color3.fromRGB(255, 214, 64),
	Color3.fromRGB(255, 120, 170),
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(150, 130, 255),
}

-- Deko: nicht anklickbar, nicht beruehrbar
function SceneryKit.deco(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3
): Part
	local part = Kit.part(parent, name, size, cf, color)
	part.CanQuery = false
	part.CanTouch = false
	-- ArtDirectionService soll diese Farben nicht umrechnen
	part:SetAttribute("KeepColor", true)
	return part
end

function SceneryKit.ball(
	parent: Instance,
	name: string,
	diameter: number,
	at: Vector3,
	color: Color3
): Part
	local part = SceneryKit.deco(parent, name, Vector3.one * diameter, CFrame.new(at), color)
	part.Shape = Enum.PartType.Ball
	part.CanCollide = false
	return part
end

function SceneryKit.disc(
	parent: Instance,
	name: string,
	radius: number,
	thickness: number,
	center: Vector3,
	top: number,
	color: Color3
): Part
	local part = Kit.disc(parent, name, radius, thickness, center, top, color)
	part.CanQuery = false
	part.CanTouch = false
	part:SetAttribute("KeepColor", true)
	return part
end

-- Der Client bewegt alles mit diesen Tags (SceneryController)
function SceneryKit.spin(target: Instance, axis: Vector3): ()
	target:SetAttribute("SpinAxis", axis)
	CollectionService:AddTag(target, "ScenerySpin")
end

function SceneryKit.bob(target: Instance, height: number, seconds: number): ()
	target:SetAttribute("BobHeight", height)
	target:SetAttribute("BobSeconds", seconds)
	CollectionService:AddTag(target, "SceneryBob")
end

-- Pendelt um den Pivot; degrees = groesster Ausschlag je Achse
function SceneryKit.swing(target: Instance, degrees: Vector3, seconds: number, phase: number?): ()
	target:SetAttribute("SwingDegrees", degrees)
	target:SetAttribute("SwingSeconds", seconds)
	target:SetAttribute("SwingPhase", phase or 0)
	CollectionService:AddTag(target, "ScenerySwing")
end

-- Faehrt immer wieder vom Startpunkt um "offset" weiter (Foerderband, Rauch)
function SceneryKit.ride(target: Instance, offset: Vector3, seconds: number, phase: number?): ()
	target:SetAttribute("RideOffset", offset)
	target:SetAttribute("RideSeconds", seconds)
	target:SetAttribute("RidePhase", phase or 0)
	CollectionService:AddTag(target, "SceneryRide")
end

local function _trunk(folder: Instance, base: CFrame, height: number, scale: number): ()
	SceneryKit.deco(
		folder,
		"TrunkFoot",
		Vector3.new(2.4, 1.4, 2.4) * scale,
		base * CFrame.new(0, 0.7 * scale, 0),
		TRUNK
	)
	SceneryKit.deco(
		folder,
		"Trunk",
		Vector3.new(1.4 * scale, height, 1.4 * scale),
		base * CFrame.new(0, height / 2, 0),
		TRUNK
	)
end

local function _roundTree(folder: Instance, at: Vector3, scale: number, tint: Color3?): ()
	_trunk(folder, CFrame.new(at), 6 * scale, scale)
	local main = tint or LEAF
	local light = if tint then tint:Lerp(Color3.new(1, 1, 1), 0.35) else LEAF_LIGHT
	local crowns = {
		{ Vector3.new(0, 8.4, 0), 7, main },
		{ Vector3.new(2.4, 7, 0.9), 4.8, main },
		{ Vector3.new(-2.1, 7.2, -1.1), 4.8, main },
		{ Vector3.new(-0.8, 10.6, 0.9), 4.4, light },
	}
	for _, crown in crowns do
		SceneryKit.ball(
			folder,
			"Leaves",
			(crown[2] :: number) * scale,
			at + (crown[1] :: Vector3) * scale,
			crown[3] :: Color3
		)
	end
end

local function _pineTree(folder: Instance, at: Vector3, scale: number): ()
	_trunk(folder, CFrame.new(at), 5 * scale, scale)
	-- hohe Krone aus drei einfarbigen Ballen, leicht versetzt: kein Tortenstapel
	for _, puff in
		{
			{ Vector3.new(0, 6.4, 0), 6.6 },
			{ Vector3.new(0.5, 9.6, 0.3), 5 },
			{ Vector3.new(-0.2, 12.2, -0.2), 3.2 },
		}
	do
		SceneryKit.ball(
			folder,
			"PinePuff",
			(puff[2] :: number) * scale,
			at + (puff[1] :: Vector3) * scale,
			PINE
		)
	end
end

local function _bush(folder: Instance, at: Vector3, scale: number): ()
	SceneryKit.ball(folder, "Bush", 3.6 * scale, at + Vector3.new(0, 1.2, 0) * scale, LEAF)
	SceneryKit.ball(folder, "Bush", 2.6 * scale, at + Vector3.new(2, 0.8, 0.6) * scale, LEAF_LIGHT)
	SceneryKit.ball(
		folder,
		"Bush",
		2.4 * scale,
		at + Vector3.new(-1.8, 0.7, -0.4) * scale,
		LEAF_LIGHT
	)
end

local BLOSSOM = Color3.fromRGB(255, 140, 185)
local AUTUMN = Color3.fromRGB(255, 160, 50)

-- kind 1 = rund, 2 = Tanne, 3 = Busch, 4 = Bluetenbaum (rosa oder orange)
local ROUND_TREES = { "nature_tree_oak", "nature_tree_default", "nature_tree_detailed" }

local function _meshTree(folder: Instance, at: Vector3, scale: number, kind: number): boolean
	-- feste Drehung je Standort, damit nicht alle gleich stehen
	local base = CFrame.new(at) * CFrame.Angles(0, math.rad((at.X * 13 + at.Z * 7) % 360), 0)
	local name = ROUND_TREES[kind % #ROUND_TREES + 1]
	local height = 13 * scale
	local tint: Color3? = nil
	if kind % 4 == 2 then
		name = if kind % 8 == 2 then "nature_tree_pineRoundA" else "nature_tree_pineRoundC"
		height = 14 * scale
	elseif kind % 4 == 3 then
		name = "nature_plant_bushDetailed"
		height = 3.4 * scale
	elseif kind % 4 == 0 then
		-- "tree_fat" sah eingefaerbt wie ein Kristallklotz aus
		name = "nature_tree_detailed"
		tint = if kind % 8 == 0 then BLOSSOM else AUTUMN
		height = 11 * scale
	end
	local placed = Kenney.place(folder, name, base, { height = height, tint = tint })
	if not placed then
		return false
	end
	if kind % 4 ~= 3 then
		-- die Modelle selbst sind durchlaessig, nur der Stamm haelt auf
		local trunk = SceneryKit.deco(
			placed,
			"TrunkBlock",
			Vector3.new(1.6 * scale, 5 * scale, 1.6 * scale),
			CFrame.new(at + Vector3.new(0, 2.5 * scale, 0)),
			TRUNK
		)
		trunk.Transparency = 1
		trunk.CastShadow = false
	end
	return true
end

function SceneryKit.tree(folder: Instance, at: Vector3, scale: number, kind: number): ()
	if _meshTree(folder, at, scale, kind) then
		return
	end
	if kind % 4 == 1 then
		_roundTree(folder, at, scale)
	elseif kind % 4 == 2 then
		_pineTree(folder, at, scale)
	elseif kind % 4 == 3 then
		_bush(folder, at, scale)
	else
		_roundTree(folder, at, scale, if kind % 8 == 0 then BLOSSOM else AUTUMN)
	end
end

local ROCKS = { "nature_rock_largeA", "nature_rock_largeC", "nature_rock_tallB" }

function SceneryKit.rock(folder: Instance, at: Vector3, scale: number, rng: Random): ()
	local turn = CFrame.new(at - Vector3.new(0, 0.3 * scale, 0))
		* CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	local name = ROCKS[rng:NextInteger(1, #ROCKS)]
	local width = if name == "nature_rock_tallB" then 4.6 * scale else 6.6 * scale
	if Kenney.place(folder, name, turn, { length = width, solid = true }) then
		return
	end
	for i = 1, 3 do
		local size = Vector3.new(
			rng:NextNumber(2.6, 4.4),
			rng:NextNumber(2, 3.6),
			rng:NextNumber(2.4, 4)
		) * scale * (if i == 1 then 1.3 else 0.75)
		local offset = if i == 1
			then Vector3.zero
			else Vector3.new(rng:NextNumber(-3, 3), -0.3, rng:NextNumber(-3, 3)) * scale
		SceneryKit.deco(
			folder,
			"Rock",
			size,
			CFrame.new(at + offset + Vector3.new(0, size.Y * 0.3, 0))
				* CFrame.Angles(
					rng:NextNumber(-0.35, 0.35),
					rng:NextNumber(0, math.pi),
					rng:NextNumber(-0.35, 0.35)
				),
			if i == 2 then STONE_DARK else STONE
		)
	end
end

local function _meshFlowers(folder: Instance, at: Vector3, color: Color3, rng: Random): boolean
	local name = if rng:NextInteger(1, 2) == 1
		then "nature_flower_redA"
		else "nature_flower_yellowA"
	for _ = 1, 3 do
		local foot = at + Vector3.new(rng:NextNumber(-2.5, 2.5), 0, rng:NextNumber(-2.5, 2.5))
		local base = CFrame.new(foot) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		local options = { height = rng:NextNumber(1.4, 2.1), tint = color, noShadow = true }
		if not Kenney.place(folder, name, base, options) then
			return false
		end
	end
	return true
end

function SceneryKit.flowers(folder: Instance, at: Vector3, rng: Random): ()
	local color = FLOWERS[rng:NextInteger(1, #FLOWERS)]
	if _meshFlowers(folder, at, color, rng) then
		return
	end
	for _ = 1, 3 do
		local foot = at + Vector3.new(rng:NextNumber(-2.5, 2.5), 0, rng:NextNumber(-2.5, 2.5))
		local height = rng:NextNumber(1.1, 1.8)
		local width = rng:NextNumber(1.2, 1.7)
		local stem = SceneryKit.deco(
			folder,
			"Stem",
			Vector3.new(0.18, height, 0.18),
			CFrame.new(foot + Vector3.new(0, height / 2, 0)),
			LEAF
		)
		local turn = CFrame.new(foot + Vector3.new(0, height, 0))
			* CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
		local petals =
			SceneryKit.deco(folder, "Petals", Vector3.new(width, 0.2, width * 0.45), turn, color)
		local cross = SceneryKit.deco(
			folder,
			"Petals",
			Vector3.new(width * 0.45, 0.2, width),
			turn * CFrame.new(0, 0.01, 0),
			color
		)
		local heart = SceneryKit.deco(
			folder,
			"Heart",
			Vector3.new(0.45, 0.3, 0.45),
			turn * CFrame.new(0, 0.1, 0),
			Color3.fromRGB(255, 176, 40)
		)
		for _, part in { stem, petals, cross, heart } do
			part.CanCollide = false
			part.CastShadow = false
		end
	end
end

-- Bauschige Wolke aus mehreren Kugeln, wiegt sich langsam
function SceneryKit.cloud(folder: Instance, at: Vector3, scale: number, rng: Random): ()
	local model = Instance.new("Model")
	model.Name = "Cloud"
	model:SetAttribute("SchwebtGewollt", true)
	for i, offset in
		{
			Vector3.new(0, 0, 0),
			Vector3.new(13, -2, 2),
			Vector3.new(-12, -3, -1),
			Vector3.new(5, 5, -3),
			Vector3.new(-5, 3, 4),
		}
	do
		local size = (if i == 1 then 22 else rng:NextNumber(12, 17)) * scale
		local puff = SceneryKit.ball(model, "Puff", size, at + offset * scale, CLOUD)
		puff.CastShadow = false
	end
	model.WorldPivot = CFrame.new(at)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = folder
	SceneryKit.bob(model, rng:NextNumber(1.5, 3.5), rng:NextNumber(9, 16))
end

-- Felsige Kante rund um die Insel: unregelmaessige Bloecke unter der Graskante
function SceneryKit.cliffs(folder: Instance, top: number, radius: number, rng: Random): ()
	local count = 44
	for i = 1, count do
		local angle = (i / count) * math.pi * 2
		local outward = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local height = rng:NextNumber(9, 24)
		local width = 2 * math.pi * radius / count
		local pos = outward * (radius - rng:NextNumber(3, 6))
		local block = SceneryKit.deco(
			folder,
			"Cliff",
			Vector3.new(width * rng:NextNumber(0.8, 1.1), height, rng:NextNumber(9, 13)),
			CFrame.lookAt(
				pos + Vector3.new(0, top - 3 - height / 2, 0),
				Vector3.new(0, top - 3 - height / 2, 0)
			) * CFrame.Angles(0, rng:NextNumber(-0.18, 0.18), rng:NextNumber(-0.08, 0.08)),
			if i % 2 == 0 then SceneryKit.ROCK else SceneryKit.ROCK_DARK
		)
		block.CastShadow = false
	end
end

-- Schwebende Nebeninsel mit Grasdeckel und spitzem Felsboden
function SceneryKit.islet(folder: Instance, at: Vector3, radius: number): ()
	SceneryKit.disc(folder, "IsletGrass", radius, 4, at, at.Y, SceneryKit.GRASS_LIGHT)
	local y = at.Y - 4
	for i, factor in { 0.85, 0.6, 0.36, 0.16 } do
		local thickness = radius * 0.28
		local color = if i % 2 == 0 then SceneryKit.ROCK_DARK else SceneryKit.ROCK
		local layer = SceneryKit.disc(folder, "IsletRock", radius * factor, thickness, at, y, color)
		layer.CastShadow = false
		y -= thickness
	end
end

return SceneryKit
