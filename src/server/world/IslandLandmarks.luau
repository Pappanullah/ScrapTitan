--!strict
-- O76 Paket B2: grosse Fernziele hinter dem Titanen. Man sieht sie vom Start aus
-- (Titan-Schlaefer, Schrottkran, Raketenwrack, Riesenzahnrad).

local Kit = require(script.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent:WaitForChild("SceneryKit"))

local IslandLandmarks = {}

local CREAM = Color3.fromRGB(237, 232, 218)
local NAVY = Color3.fromRGB(40, 52, 82)
local RUST = Color3.fromRGB(196, 92, 44)
local RED = Color3.fromRGB(232, 72, 66)
local GOLD = Color3.fromRGB(255, 200, 61)
local CYAN = Color3.fromRGB(46, 230, 255)

type Box = (name: string, size: Vector3, offset: CFrame, color: Color3) -> Part

local function _builder(parent: Instance, cf: CFrame): Box
	return function(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		local part = Scenery.deco(parent, name, size, cf * offset, color)
		part.CastShadow = false
		return part
	end
end

local function _glow(part: Part): ()
	part.Material = Enum.Material.Neon
end

local function _model(parent: Instance, name: string, pivot: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = pivot
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = parent
	return model
end

-- Halb versunkener Riesenroboter: Kopf mit Kuppel und eine Hand, die aus dem Boden greift
local function _sleeper(folder: Instance, cf: CFrame): ()
	local head = cf * CFrame.new(-7, 0, 0) * CFrame.Angles(0, 0, math.rad(12))
	local box = _builder(folder, head)
	box("Neck", Vector3.new(16, 6, 16), CFrame.new(0, 1, 0), NAVY)
	box("Skull", Vector3.new(28, 20, 24), CFrame.new(0, 13, 0), CREAM)
	local dome = box("Dome", Vector3.new(29, 18, 25), CFrame.new(0, 23, 0), CREAM)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = dome
	box("Visor", Vector3.new(24, 9, 2), CFrame.new(0, 16, 12.2), NAVY)
	for _, side in { -1, 1 } do
		local tilt = CFrame.Angles(0, 0, math.rad(side * 16))
		_glow(box("Eye", Vector3.new(8, 3.2, 1), CFrame.new(side * 6, 16, 13.4) * tilt, CYAN))
		box("Bolt", Vector3.new(4, 9, 9), CFrame.new(side * 15.5, 13, 0), RUST)
		box("Antenna", Vector3.new(1.4, 14, 1.4), CFrame.new(side * 9, 36, 0) * tilt, NAVY)
		_glow(box("AntennaLight", Vector3.new(3.4, 3.4, 3.4), CFrame.new(side * 11, 43, 0), RED))
	end
	box("Mouth", Vector3.new(14, 6, 2), CFrame.new(0, 7, 12.2), NAVY)
	for i = -1, 1 do
		box("Grill", Vector3.new(1.6, 6, 0.6), CFrame.new(i * 3.6, 7, 13.4), GOLD)
	end

	local hand = cf * CFrame.new(23, 0, 8) * CFrame.Angles(0, 0, math.rad(-10))
	local onHand = _builder(folder, hand)
	onHand("Wrist", Vector3.new(7, 10, 7), CFrame.new(0, 4, 0), NAVY)
	onHand("Palm", Vector3.new(12, 9, 6), CFrame.new(0, 12, 0), Kit.ORANGE)
	for i = -1, 2 do
		onHand("Finger", Vector3.new(2.4, 10, 3), CFrame.new(i * 3.1 - 1.5, 21, 0), CREAM)
		onHand("Tip", Vector3.new(2.6, 3, 3.2), CFrame.new(i * 3.1 - 1.5, 27, 0), RUST)
	end
	onHand("Thumb", Vector3.new(3, 8, 3), CFrame.new(-8, 13, 0) * CFrame.Angles(0, 0, math.rad(40)), CREAM)
end

-- Schrottturm mit drehendem Kranarm und Magnet
local function _crane(folder: Instance, cf: CFrame): ()
	local box = _builder(folder, cf)
	local colors = { RUST, Kit.BLUE, Kit.ORANGE, Kit.METAL, RUST }
	for i, color in colors do
		box(
			"Crate",
			Vector3.new(20 - i * 1.8, 7, 18 - i * 1.6),
			CFrame.new(0, i * 7 - 3.5, 0) * CFrame.Angles(0, math.rad(i * 17), 0),
			color
		)
	end
	box("Mast", Vector3.new(4, 26, 4), CFrame.new(0, 48, 0), GOLD)
	local arm = _model(folder, "CraneArm", cf * CFrame.new(0, 62, 0))
	local onArm = _builder(arm, cf * CFrame.new(0, 62, 0))
	onArm("Jib", Vector3.new(46, 3.4, 3.4), CFrame.new(14, 0, 0), GOLD)
	onArm("Weight", Vector3.new(9, 7, 7), CFrame.new(-11, 0, 0), NAVY)
	onArm("Cable", Vector3.new(0.8, 16, 0.8), CFrame.new(34, -9, 0), NAVY)
	onArm("Magnet", Vector3.new(9, 4, 9), CFrame.new(34, -19, 0), RED)
	onArm("MagnetRim", Vector3.new(10, 1.2, 10), CFrame.new(34, -21.4, 0), CREAM)
	Scenery.spin(arm, Vector3.new(0, 11, 0))
end

-- Abgestuerzte Rakete, schraeg im Boden
local function _rocket(folder: Instance, cf: CFrame): ()
	local tilted = cf * CFrame.Angles(0, 0, math.rad(-18))
	local function tube(name: string, radius: number, length: number, y: number, color: Color3)
		local part = Scenery.deco(
			folder,
			name,
			Vector3.new(length, radius * 2, radius * 2),
			tilted * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2),
			color
		)
		part.Shape = Enum.PartType.Cylinder
		part.CastShadow = false
	end
	tube("Body", 9, 40, 20, CREAM)
	tube("Band", 9.4, 4, 34, RED)
	tube("Neck", 7, 7, 43.5, RED)
	tube("Tip", 4, 7, 50, RED)
	tube("Nozzle", 6, 5, -1, NAVY)
	local box = _builder(folder, tilted)
	box("FinLeft", Vector3.new(9, 14, 2), CFrame.new(-11, 8, 0), RED)
	box("FinRight", Vector3.new(9, 14, 2), CFrame.new(11, 8, 0), RED)
	box("Porthole", Vector3.new(7, 7, 2), CFrame.new(0, 26, 8.6), NAVY)
	_glow(box("Window", Vector3.new(4.6, 4.6, 1), CFrame.new(0, 26, 9.8), CYAN))
end

-- Turm mit langsam drehendem Riesenzahnrad
local function _gear(folder: Instance, cf: CFrame): ()
	local box = _builder(folder, cf)
	box("TowerFoot", Vector3.new(18, 8, 14), CFrame.new(0, 4, -4), NAVY)
	box("Tower", Vector3.new(8, 34, 7), CFrame.new(0, 23, -4), Kit.METAL)
	local hub = cf * CFrame.new(0, 38, 2)
	local wheel = _model(folder, "Gear", hub)
	local onWheel = _builder(wheel, hub)
	for i = 0, 5 do
		local turn = CFrame.Angles(0, 0, math.rad(i * 30))
		onWheel("Spoke", Vector3.new(44, 6, 3 + i * 0.05), turn, if i % 2 == 0 then GOLD else Kit.ORANGE)
		onWheel("Tooth", Vector3.new(7, 8, 3.4), turn * CFrame.new(24, 0, 0), GOLD)
		onWheel("Tooth", Vector3.new(7, 8, 3.4), turn * CFrame.new(-24, 0, 0), GOLD)
	end
	onWheel("Cap", Vector3.new(13, 13, 5), CFrame.Angles(0, 0, math.rad(45)), RED)
	-- Achse zeigt zum Betrachter (lokale Z-Achse des Modells)
	Scenery.spin(wheel, Vector3.new(0, 0, 14))
end

function IslandLandmarks.build(parent: Instance, rng: Random): ()
	local folder = Instance.new("Folder")
	folder.Name = "Landmarks"

	-- Winkel in Grad (270 = hinter dem Titanen), Abstand, Hoehe, Inselradius
	local spots = {
		{ 236, 330, -6, 34, _crane },
		{ 262, 390, 10, 40, _sleeper },
		{ 291, 350, -14, 30, _rocket },
		{ 318, 330, 4, 28, _gear },
	}
	for _, spot in spots do
		local angle = math.rad(spot[1] :: number)
		local distance = spot[2] :: number
		local at = Vector3.new(
			math.cos(angle) * distance,
			spot[3] :: number,
			math.sin(angle) * distance
		)
		local radius = spot[4] :: number
		local model = _model(folder, "Landmark", CFrame.new(at))
		Scenery.islet(model, at, radius)
		for i = 1, 4 do
			local a = rng:NextNumber(0, math.pi * 2)
			local edge = at + Vector3.new(math.cos(a), 0, math.sin(a)) * (radius * 0.78)
			Scenery.tree(model, edge, rng:NextNumber(1, 1.6), i)
		end
		-- Vorderseite zur Insel drehen (lokales +Z zeigt zur Mitte)
		local facing = CFrame.lookAt(at, Vector3.new(0, at.Y, 0)) * CFrame.Angles(0, math.pi, 0)
		local build = spot[5] :: (Instance, CFrame) -> ()
		build(model, facing)
	end

	folder.Parent = parent
end

return IslandLandmarks
