--!strict
-- O77 Schrotthafen: Kletter-Parcours, drei Geheimnisse und zwei Roboter.
-- Noch ohne Belohnung; die Spiellogik findet alles ueber Namen und Attribute.

local Kit = require(script.Parent.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))
local H = require(script.Parent:WaitForChild("HafenKit"))
local Bauten = require(script.Parent:WaitForChild("HafenBauten"))

local HafenSpiel = {}

-- Kletterplatte mit Stuetzen bis zum Boden
local function _platform(folder: Instance, x: number, top: number, z: number, color: Color3): ()
	local step = H.model(folder, "Kletterstufe", H.cf(x, 0, z))
	H.part(step, "StepTop", Vector3.new(6, 0.8, 6), H.cf(x, top - 0.4, z), color)
	H.part(step, "StepRim", Vector3.new(6.5, 0.3, 6.5), H.cf(x, top - 0.6, z), H.WHITE, false)
	for _, a in { -2.2, 2.2 } do
		for _, b in { -2.2, 2.2 } do
			H.post(step, "StepLeg", H.at(x + a, 0, z + b), top - 0.7, 0.8, H.NAVY, true)
		end
		local low = H.at(x - 2.2, 0.5, z + a)
		H.rod(step, "StepBrace", low, H.at(x + 2.2, top - 1, z + a), 0.35, H.STEEL)
	end
end

local function _parcours(folder: Instance): ()
	-- Kiste 3,5 - Fass 7 - Container 9 - Dachkiste 10,6 - dann aufwaerts bis 24,5
	local crate = H.model(folder, "Kletterkiste", H.cf(42, 0, -76))
	H.part(crate, "StartCrate", Vector3.new(5, 3.5, 5), H.cf(42, 1.75, -76), H.WOOD)
	H.part(crate, "StartLid", Vector3.new(5.4, 0.3, 5.4), H.cf(42, 3.5, -76), H.YELLOW)

	local barrel = H.model(folder, "Kletterfass", H.cf(50, 0, -82))
	H.post(barrel, "BigBarrel", H.at(50, 0, -82), 7, 5.4, H.RED, true)
	for _, y in { 1.4, 5 } do
		H.post(barrel, "BigBarrelBand", H.at(50, y, -82), 0.6, 5.8, H.YELLOW, false)
	end

	Bauten.container(folder, H.cf(64, 0, -88, 8), H.WATER)
	H.part(folder, "RoofStep", Vector3.new(4, 2.6, 4), H.cf(70, 9.3, -88.8), H.WOOD)
	_platform(folder, 80, 14, -86, H.RUST)
	_platform(folder, 89, 17.5, -77, H.YELLOW)
	_platform(folder, 98, 17.5, -62, H.WATER)
	-- schmaler Balken
	local from, to = H.at(90, 17.1, -75), H.at(97, 17.1, -64)
	H.rod(folder, "Balken", from, to, 1.4, H.RUST_DARK).CanCollide = true
	_platform(folder, 103, 21, -52, H.RED)

	local x, z = 100, -41
	local goal = H.model(folder, "Zielturm", H.cf(x, 0, z))
	_platform(goal, x, 24.5, z, H.YELLOW)
	H.post(goal, "GoalPole", H.at(x + 2.4, 24.5, z + 2.4), 9, 0.5, H.NAVY, false)
	H.part(goal, "GoalFlag", Vector3.new(4, 2.4, 0.2), H.cf(x + 0.3, 32, z + 2.4), H.RED, false)
	H.board(goal, H.cf(x, 23, z + 3.4), Vector3.new(5, 1.8, 0.4), "★ ZIEL", H.RED)
	local target =
		H.part(goal, "ParcoursZiel", Vector3.new(3, 0.3, 3), H.cf(x, 24.65, z), Kit.MONEY, false)
	target.CanTouch = true
	target.Material = Enum.Material.Neon
end

local function _secret(folder: Instance, id: string, cf: CFrame): ()
	local model = H.model(folder, "Versteck", cf)
	local build = H.builder(model, cf)
	build("ChestBase", Vector3.new(2.6, 0.3, 2), CFrame.new(0, 0.15, 0), H.NAVY, false)
	local body = CFrame.new(0, 0.95, 0)
	local chest = build("Secret", Vector3.new(2.2, 1.3, 1.6), body, H.YELLOW, false)
	chest:SetAttribute("SecretId", id)
	chest.CanTouch = true
	chest.CanQuery = true
	build("ChestLid", Vector3.new(2.4, 0.5, 1.8), CFrame.new(0, 1.82, 0), H.RUST, false)
	build("ChestBand", Vector3.new(0.4, 1.9, 1.9), CFrame.new(0, 1.15, 0), H.STEEL, false)
	H.lamp(model, Vector3.new(0.5, 0.5, 0.3), cf * CFrame.new(0, 1.2, 0.95), H.GLASS)
end

local function _secrets(folder: Instance): ()
	-- 1: in der Lagerhalle hinter der Kistenwand
	_secret(folder, "hafen_1", H.cf(-72, 0.3, -92, 36) * CFrame.new(-9, 0, -8))
	-- 2: hinter dem Leuchtturm, von Blechen verdeckt
	_secret(folder, "hafen_2", H.cf(93, 0, 95, 45))
	local screen = H.model(folder, "Sichtschutz", H.cf(97, 0, 95))
	for i, spot in { { 99, 95, 5 }, { 95, 102, 4 }, { 102, 88, 6 } } do
		H.part(
			screen,
			"ScrapWall",
			Vector3.new(1, spot[3], 6),
			H.cf(spot[1], spot[3] / 2, spot[2], 45 + i * 9),
			if i == 2 then H.RUST else H.RUST_DARK
		)
	end
	-- 3: offener Container, Oeffnung zeigt von der Arena weg
	local container = H.cf(56, 0, -122, 62)
	local box = Bauten.container(folder, container, H.RUST_DARK, true)
	-- ohne feste Decke: sonst klemmt die Kamera im Inneren und man sieht nur rote Waende
	local roof = box:FindFirstChild("Roof")
	if roof and roof:IsA("BasePart") then
		roof.CanCollide = false
		roof.Transparency = 0.55
	end
	local inside = container * CFrame.new(-4, 0.6, 0) * CFrame.Angles(0, math.pi / 2, 0)
	_secret(folder, "hafen_3", inside)
end

-- Kleiner Roboter: Fuesse, Bauch, Kopf, der sich umschaut, und Namensschild
local function _robot(folder: Instance, cf: CFrame, id: string, name: string, color: Color3): ()
	local robot = H.model(folder, "Roboter", cf)
	robot:SetAttribute("NpcId", id)
	local build = H.builder(robot, cf)
	local function point(x: number, y: number, z: number): Vector3
		return (cf * CFrame.new(x, y, z)).Position
	end
	H.post(robot, "RobotPad", cf.Position, 0.4, 6, H.NAVY, true)
	for _, x in { -0.9, 0.9 } do
		build("RobotFoot", Vector3.new(1.4, 0.8, 2), CFrame.new(x, 0.8, 0), H.NAVY)
		build("RobotLeg", Vector3.new(0.7, 1.5, 0.7), CFrame.new(x, 1.9, 0), H.STEEL)
	end
	local body = build("RobotBody", Vector3.new(3.4, 3, 2.4), CFrame.new(0, 4.1, 0), color)
	body:SetAttribute("NpcId", id)
	build("RobotBelt", Vector3.new(3.6, 0.5, 2.6), CFrame.new(0, 3, 0), H.NAVY, false)
	build("RobotPanel", Vector3.new(2, 1.4, 0.3), CFrame.new(0, 4.3, -1.3), H.WHITE, false)
	H.lamp(robot, Vector3.new(0.5, 0.5, 0.2), cf * CFrame.new(0, 4.3, -1.5), Kit.MONEY)
	for _, side in { -1, 1 } do
		H.ball(robot, "Shoulder", 1.2, point(side * 2.1, 5, 0), H.NAVY)
		local hand = point(side * 2.8, 3, -0.4)
		H.tube(robot, "RobotArm", point(side * 2.2, 5, 0), hand, 0.7, H.STEEL, false)
		H.ball(robot, "Hand", 1.1, hand, color)
	end
	H.post(robot, "Neck", point(0, 5.5, 0), 0.6, 1, H.STEEL, false)

	local headAt = cf * CFrame.new(0, 7.2, 0)
	local head = H.model(robot, "Kopf", headAt)
	local onHead = H.builder(head, headAt)
	local skull = onHead("Head", Vector3.new(3, 2.4, 2.4), CFrame.new(0, 0, 0), H.WHITE, false)
	onHead("Face", Vector3.new(2.4, 1.4, 0.2), CFrame.new(0, 0, -1.25), H.NAVY, false)
	for _, x in { -0.55, 0.55 } do
		H.lamp(head, Vector3.new(0.5, 0.6, 0.2), cf * CFrame.new(x, 7.3, -1.4), H.GLASS)
	end
	onHead("Cap", Vector3.new(3.3, 0.6, 2.7), CFrame.new(0, 1.45, 0), color, false)
	onHead("Antenna", Vector3.new(0.2, 1.2, 0.2), CFrame.new(0, 2.3, 0), H.STEEL, false)
	H.lamp(head, Vector3.one * 0.6, cf * CFrame.new(0, 10.3, 0), H.RED)
	Scenery.swing(head, Vector3.new(0, 30, 0), 5)
	Kit.sign(skull, name, color, 4.8, 55)
end

function HafenSpiel.build(parent: Instance): ()
	local folder = Instance.new("Folder")
	folder.Name = "Spiel"
	folder.Parent = parent
	_parcours(folder)
	_secrets(folder)
	-- Vorderseite (lokales -Z) schaut zum Hauptweg
	_robot(folder, H.cf(-18, 0, 116, -90), "hafen_kapitaen", "Käpt'n Bolt", Kit.BLUE)
	_robot(folder, H.cf(-66, 0, 52, -130), "hafen_niete", "Niete", Kit.ORANGE)
end

return HafenSpiel
