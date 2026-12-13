--!strict
-- O76 Paket B2: grosse Fernziele hinter dem Titanen. Man sieht sie vom Start aus
-- (Schrottkran, Raketenwrack, Riesenzahnrad, Leuchtturm, Riesenrad, schlafender Roboter).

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
		onWheel(
			"Spoke",
			Vector3.new(44, 6, 3 + i * 0.05),
			turn,
			if i % 2 == 0 then GOLD else Kit.ORANGE
		)
		onWheel("Tooth", Vector3.new(7, 8, 3.4), turn * CFrame.new(24, 0, 0), GOLD)
		onWheel("Tooth", Vector3.new(7, 8, 3.4), turn * CFrame.new(-24, 0, 0), GOLD)
	end
	onWheel("Cap", Vector3.new(13, 13, 5), CFrame.Angles(0, 0, math.rad(45)), RED)
	-- Achse zeigt zum Betrachter (lokale Z-Achse des Modells)
	Scenery.spin(wheel, Vector3.new(0, 0, 14))
end

-- Rot-weisser Leuchtturm mit kreisendem Lichtstrahl
local function _lighthouse(folder: Instance, cf: CFrame): ()
	for i = 0, 5 do
		local radius = 11 - i
		local part = Scenery.deco(
			folder,
			"LightTower",
			Vector3.new(11, radius * 2, radius * 2),
			cf * CFrame.new(0, 5.5 + i * 11, 0) * CFrame.Angles(0, 0, math.pi / 2),
			if i % 2 == 0 then RED else CREAM
		)
		part.Shape = Enum.PartType.Cylinder
		part.CastShadow = false
	end
	local box = _builder(folder, cf)
	box("Deck", Vector3.new(17, 2, 17), CFrame.new(0, 67, 0), NAVY)
	_glow(box("Lamp", Vector3.new(8, 8, 8), CFrame.new(0, 72, 0), GOLD))
	box("Roof", Vector3.new(13, 3, 13), CFrame.new(0, 77.5, 0), RED)
	local top = cf * CFrame.new(0, 72, 0)
	local lamp = _model(folder, "LightBeam", top)
	for _, side in { -1, 1 } do
		local build = _builder(lamp, top)
		for step = 1, 3 do
			local beam = build(
				"Beam",
				Vector3.new(14, step * 4, step * 4),
				CFrame.new(side * (step * 14 - 3), 0, 0),
				GOLD
			)
			_glow(beam)
			beam.Shape = Enum.PartType.Cylinder
			beam.Transparency = 0.6 + step * 0.1
		end
	end
	Scenery.spin(lamp, Vector3.new(0, 30, 0))
end

-- Riesenrad mit bunten Gondeln
local function _wheel(folder: Instance, cf: CFrame): ()
	local box = _builder(folder, cf)
	for _, side in { -1, 1 } do
		box(
			"WheelLeg",
			Vector3.new(4, 52, 4),
			CFrame.new(side * 12, 23, -4) * CFrame.Angles(0, 0, math.rad(side * 28)),
			NAVY
		)
	end
	local hub = cf * CFrame.new(0, 46, 2)
	local wheel = _model(folder, "Wheel", hub)
	local onWheel = _builder(wheel, hub)
	local colors = { RED, GOLD, CYAN, Kit.ORANGE, Kit.BLUE, CREAM }
	for i = 0, 11 do
		local turn = CFrame.Angles(0, 0, math.rad(i * 30))
		if i < 6 then
			onWheel("Spoke", Vector3.new(64, 1.4, 1.4 + i * 0.05), turn, CREAM)
		end
		onWheel("Rim", Vector3.new(2.4, 17.6, 2.4), turn * CFrame.new(33, 0, 0), RED)
		onWheel("Cabin", Vector3.new(7, 7, 6), turn * CFrame.new(36, 0, 1), colors[i % 6 + 1])
	end
	onWheel("Axle", Vector3.new(9, 9, 5), CFrame.Angles(0, 0, math.rad(45)), GOLD)
	Scenery.spin(wheel, Vector3.new(0, 0, 9))
end

-- Riesiger Roboter, der bis zur Brust im Meer schlaeft; Kopf und Arme heben sich langsam
local function _sleeper(folder: Instance, cf: CFrame): ()
	local box = _builder(folder, cf)
	box("Chest", Vector3.new(40, 30, 20), CFrame.new(0, 8, 0), RUST)
	box("ChestPlate", Vector3.new(24, 16, 2), CFrame.new(0, 10, 11), NAVY)
	_glow(
		box(
			"Heart",
			Vector3.new(7, 7, 1),
			CFrame.new(0, 10, 12.4) * CFrame.Angles(0, 0, math.rad(45)),
			CYAN
		)
	)
	for _, side in { -1, 1 } do
		box("Shoulder", Vector3.new(16, 14, 16), CFrame.new(side * 28, 18, 0), Kit.ORANGE)
		box("Arm", Vector3.new(9, 30, 10), CFrame.new(side * 32, -2, 4), Kit.METAL)
		box("Fist", Vector3.new(14, 11, 15), CFrame.new(side * 32, -14, 10), GOLD)
	end
	local neck = cf * CFrame.new(0, 24, 0)
	local head = _model(folder, "SleeperHead", neck)
	local onHead = _builder(head, neck)
	onHead("Skull", Vector3.new(22, 18, 18), CFrame.new(0, 12, 0), Kit.METAL)
	onHead("Jaw", Vector3.new(16, 5, 4), CFrame.new(0, 6, 10), NAVY)
	-- geschlossene Augen: er schlaeft
	for _, side in { -1, 1 } do
		_glow(onHead("Eye", Vector3.new(6, 1.6, 1), CFrame.new(side * 5, 14, 9.6), CYAN))
	end
	onHead("Antenna", Vector3.new(1.4, 9, 1.4), CFrame.new(6, 25, 0), NAVY)
	_glow(onHead("Bulb", Vector3.new(3.4, 3.4, 3.4), CFrame.new(6, 30, 0), RED))
	Scenery.bob(head, 2.5, 6)
end

function IslandLandmarks.build(parent: Instance, rng: Random): ()
	local folder = Instance.new("Folder")
	folder.Name = "Landmarks"

	-- Winkel in Grad (270 = hinter dem Titanen, 90 = hinter dem Start), Abstand, Hoehe, Inselradius
	local spots = {
		{ 236, 330, -6, 34, _crane },
		{ 291, 350, -14, 30, _rocket },
		{ 318, 330, 4, 28, _gear },
		{ 22, 330, 0, 24, _lighthouse },
		{ 90, 360, -4, 34, _wheel },
		{ 168, 340, -8, 38, _sleeper },
	}
	for _, spot in spots do
		local angle = math.rad(spot[1] :: number)
		local distance = spot[2] :: number
		local at =
			Vector3.new(math.cos(angle) * distance, spot[3] :: number, math.sin(angle) * distance)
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
		model:ScaleTo(1.4) -- aus der Ferne sollen sie riesig wirken
	end

	folder.Parent = parent
end

return IslandLandmarks
