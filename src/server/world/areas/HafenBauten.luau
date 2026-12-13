--!strict
-- O77 Schrotthafen: Containerlager, Lagerhalle, Hafenamt, Wasserturm, Tanks
-- und das Ladeband. Jedes Gebaeude ist auch von hinten gestaltet.

local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))
local H = require(script.Parent:WaitForChild("HafenKit"))

local HafenBauten = {}

-- Container 20 x 8 x 8, Laengsachse = lokales X; open = rechte Stirnseite offen
function HafenBauten.container(parent: Instance, cf: CFrame, color: Color3, open: boolean?): Model
	local box = H.model(parent, "Container", cf)
	local build = H.builder(box, cf)
	build("Floor", Vector3.new(20, 0.6, 8), CFrame.new(0, 0.3, 0), H.NAVY)
	build("Roof", Vector3.new(20, 0.6, 8), CFrame.new(0, 7.7, 0), color)
	for _, side in { -1, 1 } do
		build("Side", Vector3.new(20, 6.8, 0.6), CFrame.new(0, 4, side * 3.7), color)
		for i = -3, 3 do
			local rib = CFrame.new(i * 2.7, 4, side * 4.15)
			build("Rib", Vector3.new(0.8, 6.8, 0.3), rib, color, false)
		end
		for _, x in { -9.7, 9.7 } do
			local corner = CFrame.new(x, 4, side * 3.85)
			build("CornerPost", Vector3.new(0.95, 8.1, 0.95), corner, H.NAVY, false)
		end
	end
	build("EndWall", Vector3.new(0.6, 6.8, 6.8), CFrame.new(-9.7, 4, 0), color)
	for _, side in { -1, 1 } do
		if open then
			-- Tuerfluegel stehen weit offen
			build(
				"Door",
				Vector3.new(3.4, 6.8, 0.4),
				CFrame.new(11.7, 4, side * 4.08),
				color,
				false
			)
		else
			build("Door", Vector3.new(0.6, 6.8, 3.35), CFrame.new(9.7, 4, side * 1.72), color)
			local bar = CFrame.new(10.1, 4, side * 1.2)
			build("DoorBar", Vector3.new(0.3, 6.4, 0.3), bar, H.STEEL, false)
		end
	end
	return box
end

local function _containers(folder: Instance): ()
	local C = HafenBauten.container
	C(folder, H.cf(-26, 0, -120, 6), H.RED)
	C(folder, H.cf(-26, 8, -120, -4), H.WATER)
	C(folder, H.cf(0, 0, -126, 0), H.RUST)
	C(folder, H.cf(1, 8, -126, 3), H.YELLOW)
	C(folder, H.cf(0.4, 16, -126, -5), H.RED)
	C(folder, H.cf(25, 0, -119, -12), H.WATER)
	C(folder, H.cf(-122, 0, -8, 82), H.YELLOW)
	C(folder, H.cf(-122, 8, -8, 90), H.RED)
	C(folder, H.cf(-116, 0, 26, 100), H.WATER)
	C(folder, H.cf(124, 0, 40, 78), H.RED)
	C(folder, H.cf(124, 8, 40, 84), H.RUST)
	C(folder, H.cf(52, 0, 118, -26), H.RUST)
end

local function _window(build: H.Box, offset: CFrame): ()
	build("WindowFrame", Vector3.new(4.2, 3.6, 0.3), offset, H.NAVY, false)
	build("WindowGlass", Vector3.new(3.4, 2.8, 0.5), offset, H.GLASS, false)
	build("WindowBar", Vector3.new(0.3, 2.6, 0.7), offset, H.WHITE, false)
end

local function _warehouse(folder: Instance): ()
	local cf = H.cf(-72, 0, -92, 36)
	local house = H.model(folder, "Lagerhalle", cf)
	local build = H.builder(house, cf)
	local turned = CFrame.Angles(0, math.pi / 2, 0)
	build("HallBase", Vector3.new(34, 0.3, 24), CFrame.new(0, 0.15, 0), H.CONCRETE_DARK)
	build("HallBack", Vector3.new(32, 12, 1), CFrame.new(0, 6.3, -11), H.RUST)
	for _, side in { -1, 1 } do
		build("HallSide", Vector3.new(1, 12, 23), CFrame.new(side * 16.5, 6.3, 0), H.RUST)
		build("HallFront", Vector3.new(8, 12, 1), CFrame.new(side * 12, 6.3, 11), H.RUST)
		for _, z in { -11, 11 } do
			local pillar = CFrame.new(side * 16.5, 6.5, z)
			build("HallPillar", Vector3.new(1.8, 13, 1.8), pillar, H.WHITE)
		end
		for _, z in { -5, 5 } do
			_window(build, CFrame.new(side * 17.1, 7, z) * turned)
		end
		_window(build, CFrame.new(side * 8, 7, -11.6))
		-- Satteldach aus zwei schraegen Haelften
		build(
			"HallRoof",
			Vector3.new(18.6, 1, 26),
			CFrame.new(side * 8.6, 15, 0) * CFrame.Angles(0, 0, math.rad(-side * 18)),
			H.RED
		)
		for i, width in { 24, 14, 5 } do
			local gable = CFrame.new(0, 11.5 + i * 1.6, side * 11)
			build("Gable", Vector3.new(width, 1.6, 0.9), gable, H.RUST_DARK, false)
		end
	end
	build("HallRidge", Vector3.new(2, 1.6, 27), CFrame.new(0, 17.8, 0), H.YELLOW, false)
	build("HallLintel", Vector3.new(17, 2.4, 1.2), CFrame.new(0, 11.2, 11), H.YELLOW)
	H.board(house, cf * CFrame.new(0, 11.2, 11.9), Vector3.new(12, 2, 0.6), "LAGER 7", H.NAVY)
	H.lamp(house, Vector3.new(1.4, 0.6, 1.4), cf * CFrame.new(0, 9.7, 11), H.YELLOW)
	-- Kistenwand drinnen: dahinter liegt ein Geheimnis
	for _, x in { -11, -5.5, 0 } do
		build("ShelfCrate", Vector3.new(5, 5, 5), CFrame.new(x, 2.8, -3), H.WOOD)
		build("ShelfBand", Vector3.new(5.3, 0.7, 5.3), CFrame.new(x, 4.2, -3), H.WHITE, false)
	end
end

local function _office(folder: Instance): ()
	local cf = H.cf(-48, 0, 100, 0)
	local house = H.model(folder, "Hafenamt", cf)
	local build = H.builder(house, cf)
	local turned = CFrame.Angles(0, math.pi / 2, 0)
	build("OfficeFoot", Vector3.new(19, 1.2, 15), CFrame.new(0, 0.6, 0), H.NAVY)
	build("OfficeBody", Vector3.new(16, 9, 12), CFrame.new(0, 5.7, 0), H.WHITE)
	build("OfficeRoof", Vector3.new(19, 1.2, 15), CFrame.new(0, 10.8, 0), H.RED)
	build("OfficeTop", Vector3.new(10, 5, 8), CFrame.new(0, 13.9, 0), H.WATER)
	build("OfficeCap", Vector3.new(12, 1, 10), CFrame.new(0, 16.9, 0), H.YELLOW)
	for _, x in { -5, 5 } do
		_window(build, CFrame.new(x, 6, 6.1))
		_window(build, CFrame.new(x, 6, -6.1))
	end
	for _, side in { -1, 1 } do
		_window(build, CFrame.new(side * 8.1, 6, 0) * turned)
		_window(build, CFrame.new(side * 5.1, 13.8, 0) * turned)
	end
	build("OfficeDoor", Vector3.new(3.4, 5.4, 0.4), CFrame.new(0, 3.95, 6.1), H.RUST_DARK, false)
	H.board(house, cf * CFrame.new(0, 13.9, 4.3), Vector3.new(9, 2.6, 0.6), "HAFENAMT", H.NAVY)

	H.post(house, "VanePole", (cf * CFrame.new(-3, 17.4, 0)).Position, 4, 0.4, H.NAVY, false)
	local vaneAt = cf * CFrame.new(-3, 21.4, 0)
	local vane = H.model(house, "Wetterfahne", vaneAt)
	local onVane = H.builder(vane, vaneAt)
	onVane("VaneArrow", Vector3.new(5, 0.4, 0.3), CFrame.new(0, 0, 0), H.YELLOW, false)
	onVane("VaneTail", Vector3.new(1.4, 1.8, 0.2), CFrame.new(-2.4, 0, 0), H.RED, false)
	Scenery.spin(vane, Vector3.new(0, 35, 0))

	H.post(house, "RadarPole", (cf * CFrame.new(3, 17.4, 0)).Position, 2.6, 0.7, H.STEEL, false)
	local radarAt = cf * CFrame.new(3, 20.3, 0)
	local radar = H.model(house, "Radar", radarAt)
	local onRadar = H.builder(radar, radarAt)
	onRadar("RadarBar", Vector3.new(6, 1.4, 0.6), CFrame.new(0, 0, 0), H.WHITE, false)
	onRadar("RadarDot", Vector3.new(1, 1, 0.9), CFrame.new(0, 0, 0), H.RED, false)
	Scenery.spin(radar, Vector3.new(0, 90, 0))
end

local function _waterTower(folder: Instance): ()
	local x, z = -108, -50
	local tower = H.model(folder, "Wasserturm", H.cf(x, 0, z))
	for _, a in { -1, 1 } do
		for _, b in { -1, 1 } do
			local foot = H.at(x + a * 7, 0, z + b * 7)
			local head = H.at(x + a * 5, 20, z + b * 5)
			H.tube(tower, "TowerLeg", foot, head, 1.4, H.STEEL, true)
		end
		local front = z + a * 6.5
		H.rod(tower, "TowerBrace", H.at(x - 6.6, 4, front), H.at(x + 5.4, 16, front), 0.5, H.NAVY)
		local flank = x + a * 6.5
		H.rod(tower, "TowerBrace", H.at(flank, 4, z - 6.6), H.at(flank, 16, z + 5.4), 0.5, H.NAVY)
	end
	H.post(tower, "TankBody", H.at(x, 19.6, z), 10, 14, H.WATER, true)
	for _, y in { 21, 27.4 } do
		H.post(tower, "TankHoop", H.at(x, y, z), 0.8, 14.6, H.WHITE, false)
	end
	H.post(tower, "TankLid", H.at(x, 29.6, z), 1.4, 12, H.RED, false)
	H.ball(tower, "TankKnob", 3, H.at(x, 31.8, z), H.YELLOW)
end

local function _tanks(folder: Instance): ()
	for i, spot in { { -116, 56 }, { -102, 76 } } do
		local x, z = spot[1], spot[2]
		local tank = H.model(folder, "Oeltank", H.cf(x, 0, z))
		local color = if i == 1 then H.RUST else H.YELLOW
		H.post(tank, "TankFoot", H.at(x, 0, z), 1.2, 14, H.NAVY, true)
		H.post(tank, "Tank", H.at(x, 1.2, z), 11, 12.4, color, true)
		for _, y in { 3, 9.6 } do
			H.post(tank, "TankBand", H.at(x, y, z), 0.9, 13, H.WHITE, false)
		end
		H.post(tank, "TankCap", H.at(x, 12.2, z), 1.2, 9, H.NAVY, false)
		H.ball(tank, "Valve", 2.2, H.at(x, 14.2, z), H.RED)
		for _, side in { -0.9, 0.9 } do
			local foot = H.at(x + 6.7, 0, z + side)
			H.rod(tank, "LadderRail", foot, foot + Vector3.yAxis * 13, 0.3, H.NAVY)
		end
		for step = 1, 9 do
			local at = H.at(x + 6.7, step * 1.3, z)
			local half = Vector3.new(0, 0, 0.9)
			H.rod(tank, "LadderStep", at - half, at + half, 0.26, H.STEEL)
		end
		H.rod(tank, "LadderHold", H.at(x + 6, 7.15, z), H.at(x + 6.7, 7.15, z), 0.3, H.NAVY)
	end
	local pipe = H.model(folder, "Rohrleitung", H.cf(-109, 0, 66))
	H.tube(pipe, "Pipe", H.at(-116, 5, 56), H.at(-102, 5, 76), 1.6, H.STEEL, false)
end

-- Ladeband am rechten Weg: Kisten fahren von Haus zu Haus
local function _loader(folder: Instance): ()
	local cf = H.cf(60, 0, 36, -40)
	local loader = H.model(folder, "Ladeband", cf)
	local build = H.builder(loader, cf)
	build("LoaderFrame", Vector3.new(5, 1.6, 30), CFrame.new(0, 0.8, 0), H.NAVY)
	build("LoaderBelt", Vector3.new(4, 0.3, 30), CFrame.new(0, 1.75, 0), H.CONCRETE_DARK)
	for _, side in { -2.4, 2.4 } do
		build("LoaderRail", Vector3.new(0.5, 0.6, 30), CFrame.new(side, 2, 0), H.YELLOW, false)
	end
	for _, z in { -17, 17 } do
		build("LoaderHouse", Vector3.new(7, 6, 5), CFrame.new(0, 3, z), H.WATER)
		build("LoaderRoof", Vector3.new(8, 0.8, 6), CFrame.new(0, 6.4, z), H.RED)
	end
	local colors = { H.WOOD, H.RED, H.YELLOW, H.RUST, H.WHITE }
	for i, color in colors do
		local start = cf * CFrame.new(0, 3.2, 15)
		local crate =
			H.part(loader, "BeltCrate", Vector3.one * (2.5 + i * 0.05), start, color, false)
		Scenery.ride(crate, cf.LookVector * 30, 10, (i - 1) / #colors)
	end
end

function HafenBauten.build(parent: Instance): ()
	local folder = Instance.new("Folder")
	folder.Name = "Bauten"
	folder.Parent = parent
	_containers(folder)
	_warehouse(folder)
	_office(folder)
	_waterTower(folder)
	_tanks(folder)
	_loader(folder)
end

return HafenBauten
