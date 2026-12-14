--!strict
-- O76: Spielzeug-Dock. Legt eine Deko-Schicht auf das vorhandene Dock: gehoert sichtbar dem
-- Spieler, waechst in 4 Stufen und zeigt sein Geld. Nur Optik, die alten Teile bleiben.
--
-- Koordinaten: x/z wie die Plattform (-Z = vorne zur Inselmitte), y = 0 ist die Oberseite.

local Kit = require(script.Parent:WaitForChild("StationKit"))
local SceneryKit = require(script.Parent:WaitForChild("SceneryKit"))

export type DockInfo = { ownerName: string?, stage: number, cash: number, passivePerSec: number }

local IslandDock = {}

local DECOR_NAME = "IslandDockDecor"

local WHITE = Color3.fromRGB(250, 250, 246)
local GOLD = Color3.fromRGB(255, 200, 40)
local LAMP = Color3.fromRGB(255, 226, 130)
local DARK = Color3.fromRGB(52, 58, 76)
local FREE_PLATFORM = Color3.fromRGB(118, 126, 144)
local FREE_RAIL = Color3.fromRGB(92, 98, 114)

-- eine kraeftige Farbe je Dock-Nummer
local ACCENTS = {
	Color3.fromRGB(255, 138, 31),
	Color3.fromRGB(30, 167, 255),
	Color3.fromRGB(53, 201, 74),
	Color3.fromRGB(255, 92, 160),
	Color3.fromRGB(150, 100, 255),
	Color3.fromRGB(240, 70, 60),
	Color3.fromRGB(0, 196, 190),
	Color3.fromRGB(255, 190, 0),
	Color3.fromRGB(70, 110, 245),
	Color3.fromRGB(150, 205, 40),
	Color3.fromRGB(215, 80, 220),
	Color3.fromRGB(255, 112, 90),
}

type Ctx = { folder: Instance, base: CFrame, accent: Color3 }

local function _part(
	ctx: Ctx,
	parent: Instance,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	collide: boolean?
): Part
	local part = SceneryKit.deco(parent, name, size, ctx.base * offset, color)
	part.CanCollide = collide == true
	return part
end

local function _box(
	ctx: Ctx,
	name: string,
	size: Vector3,
	at: Vector3,
	color: Color3,
	collide: boolean?
): Part
	return _part(ctx, ctx.folder, name, size, CFrame.new(at), color, collide)
end

-- ArtDirectionService glaettet Neon ab 3 Studs Kantenlaenge: Lampen bleiben darunter
local function _neon(ctx: Ctx, parent: Instance, size: Vector3, at: Vector3, color: Color3): Part
	local part = _part(ctx, parent, "Lamp", size, CFrame.new(at), color)
	part.Material = Enum.Material.Neon
	part.CastShadow = false
	return part
end

-- Model mit eigenem Drehpunkt, damit der Client es als Ganzes bewegen kann
local function _rig(ctx: Ctx, name: string, pivot: Vector3): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = ctx.base * CFrame.new(pivot)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = ctx.folder
	return model
end

local function _label(
	gui: SurfaceGui,
	name: string,
	top: number,
	height: number,
	color: Color3
): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = UDim2.fromScale(0.03, top)
	label.Size = UDim2.fromScale(0.94, height)
	label.BackgroundTransparency = 1
	label.Text = ""
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = gui
	return label
end

local function _gui(board: BasePart, face: Enum.NormalId): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Gui" .. face.Name
	gui.Face = face
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = board
	return gui
end

local function _flag(ctx: Ctx, foot: Vector3, side: number, color: Color3, phase: number): ()
	local model = _rig(ctx, "Flag", foot)
	local function piece(name: string, size: Vector3, at: Vector3, tint: Color3): ()
		_part(ctx, model, name, size, CFrame.new(foot + at), tint)
	end
	piece("Pole", Vector3.new(0.3, 4, 0.3), Vector3.new(0, 2, 0), WHITE)
	piece("Cloth", Vector3.new(2.4, 1.6, 0.15), Vector3.new(side * 1.35, 3.1, 0), color)
	piece("Knob", Vector3.new(0.6, 0.6, 0.6), Vector3.new(0, 4.2, 0), GOLD)
	SceneryKit.swing(model, Vector3.new(0, 28, 0), 2.6, phase)
end

-- freie Docks sind Werkstaetten, die auf jemanden warten: drei Aufbauten im Wechsel
local function _round(ctx: Ctx, name: string, size: Vector3, at: Vector3, color: Color3): Part
	local part = _box(ctx, name, size, at, color)
	part.Shape = Enum.PartType.Cylinder
	part.CFrame = part.CFrame * CFrame.Angles(0, 0, math.pi / 2)
	return part
end

local function _freeCrane(ctx: Ctx): ()
	local accent = ctx.accent
	_box(ctx, "CraneFoot", Vector3.new(3, 0.8, 3), Vector3.new(8, 0.4, 8), DARK, true)
	_box(ctx, "CraneMast", Vector3.new(1, 11, 1), Vector3.new(8, 5.9, 8), accent, true)
	_box(ctx, "CraneArm", Vector3.new(9, 0.9, 0.9), Vector3.new(4.2, 11.4, 8), GOLD)
	_box(ctx, "CraneCab", Vector3.new(2.2, 2, 2.2), Vector3.new(8, 12.4, 8), WHITE)
	local hook = _rig(ctx, "CraneHook", Vector3.new(1, 11, 8))
	local function piece(name: string, size: Vector3, at: Vector3, color: Color3): ()
		_part(ctx, hook, name, size, CFrame.new(at), color)
	end
	piece("Rope", Vector3.new(0.15, 4.4, 0.15), Vector3.new(1, 8.8, 8), DARK)
	piece("Load", Vector3.new(2.6, 2.2, 2.6), Vector3.new(1, 5.6, 8), accent)
	piece("LoadBand", Vector3.new(2.8, 0.4, 2.8), Vector3.new(1, 5.6, 8), WHITE)
	SceneryKit.swing(hook, Vector3.new(0, 0, 8), 3.4, 0)
end

local function _freeStack(ctx: Ctx): ()
	local accent = ctx.accent
	_box(ctx, "Crate", Vector3.new(3.4, 3.4, 3.4), Vector3.new(8.4, 1.7, 8.4), Kit.WOOD, true)
	_box(ctx, "CrateLid", Vector3.new(3.8, 0.4, 3.8), Vector3.new(8.4, 3.6, 8.4), accent)
	_box(ctx, "Crate", Vector3.new(2.4, 2.4, 2.4), Vector3.new(8.2, 5, 8.6), Kit.WOOD)
	for i, spot in { Vector3.new(4.8, 1.5, 9.2), Vector3.new(8.8, 1.5, 4.6) } do
		_round(ctx, "Barrel", Vector3.new(3, 2.4, 2.4), spot, if i == 1 then accent else GOLD)
		_round(ctx, "BarrelBand", Vector3.new(0.4, 2.7, 2.7), spot, WHITE)
	end
	_box(ctx, "Bench", Vector3.new(6, 0.5, 2.4), Vector3.new(-7, 2.4, 9), WHITE, true)
	for _, x in { -9.6, -4.4 } do
		_box(ctx, "BenchLeg", Vector3.new(0.5, 2.2, 2), Vector3.new(x, 1.1, 9), DARK)
	end
	_box(ctx, "Toolbox", Vector3.new(2, 1.1, 1.2), Vector3.new(-7.8, 3.2, 9), accent)
	_round(ctx, "SawBlade", Vector3.new(0.3, 1.8, 1.8), Vector3.new(-5.6, 2.9, 9), GOLD)
end

local function _freeRobot(ctx: Ctx): ()
	local accent = ctx.accent
	_round(ctx, "Stand", Vector3.new(0.8, 5.6, 5.6), Vector3.new(7.6, 0.4, 7.6), DARK)
	for _, side in { -1, 1 } do
		_box(ctx, "RobotLeg", Vector3.new(1, 2, 1), Vector3.new(7.6 + side, 1.8, 7.6), WHITE)
		_box(
			ctx,
			"RobotArm",
			Vector3.new(0.8, 2.8, 0.8),
			Vector3.new(7.6 + side * 2.4, 4.4, 7.6),
			DARK
		)
	end
	_box(ctx, "RobotBody", Vector3.new(3.6, 3, 2.6), Vector3.new(7.6, 4.3, 7.6), accent, true)
	_neon(ctx, ctx.folder, Vector3.new(1.2, 1.2, 0.3), Vector3.new(7.6, 4.5, 6.2), LAMP)
	-- der Kopf liegt noch daneben: hier wird gebaut
	_box(ctx, "RobotHead", Vector3.new(2.4, 2, 2.2), Vector3.new(3.2, 1, 8.6), WHITE)
	_box(ctx, "RobotFace", Vector3.new(1.8, 1, 0.2), Vector3.new(3.2, 1.1, 7.4), DARK)
	_round(ctx, "Gear", Vector3.new(0.6, 3, 3), Vector3.new(-7.5, 0.3, 8.5), GOLD)
	_round(ctx, "GearHub", Vector3.new(0.9, 1.2, 1.2), Vector3.new(-7.5, 0.45, 8.5), accent)
end

local FREE_SETS: { (ctx: Ctx) -> () } = { _freeCrane, _freeStack, _freeRobot }

local function _buildFree(ctx: Ctx, index: number): ()
	FREE_SETS[(index - 1) % #FREE_SETS + 1](ctx)
	_box(ctx, "FreePost", Vector3.new(0.6, 3.6, 0.6), Vector3.new(8.25, 1.8, -11.3), DARK)
	local board = _box(
		ctx,
		"SignBoard",
		Vector3.new(4.6, 1.8, 0.4),
		Vector3.new(8.25, 4.5, -11.3),
		ctx.accent:Lerp(DARK, 0.25)
	)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		_label(_gui(board, face), "NameText", 0.1, 0.8, WHITE).Text = "FREI"
	end
end

local function _buildTrim(ctx: Ctx): ()
	local accent = ctx.accent
	for _, side in { -1, 1 } do
		_box(ctx, "Trim", Vector3.new(24, 0.2, 1), Vector3.new(0, 0.1, side * 11.5), accent)
		_box(ctx, "Trim", Vector3.new(1, 0.2, 22), Vector3.new(side * 11.5, 0.1, 0), accent)
		for _, depth in { -1, 1 } do
			_box(
				ctx,
				"TrimCorner",
				Vector3.new(1.9, 0.35, 1.9), -- ragt ueber die Leiste, sonst flackern die Kanten
				Vector3.new(side * 11.1, 0.175, depth * 11.1),
				WHITE
			)
		end
	end
	_box(ctx, "WelcomeMat", Vector3.new(12, 0.12, 1.4), Vector3.new(0, 0.06, -10), accent)
end

-- Tor an der Vorderkante: Durchgang 15 breit und 9,4 hoch
local function _buildArch(ctx: Ctx, ownerName: string): ()
	local accent = ctx.accent
	for _, side in { -1, 1 } do
		local x = side * 8.25
		_box(
			ctx,
			"ArchPost",
			Vector3.new(1.5, 13.7, 1.5),
			Vector3.new(x, 6.85, -11.4),
			accent,
			true
		)
		_box(ctx, "ArchFoot", Vector3.new(2.2, 1, 2.2), Vector3.new(x, 0.5, -11.4), DARK, true)
		for _, y in { 4, 7 } do
			_box(ctx, "ArchBand", Vector3.new(1.7, 1.2, 1.7), Vector3.new(x, y, -11.4), WHITE)
		end
		_box(ctx, "ArchCap", Vector3.new(2, 0.6, 2), Vector3.new(x, 14, -11.4), WHITE)
	end

	local board =
		_box(ctx, "SignBoard", Vector3.new(15, 3.6, 0.8), Vector3.new(0, 11.9, -11.4), Kit.OUTLINE)
	_box(ctx, "SignEdge", Vector3.new(15, 0.4, 1.1), Vector3.new(0, 13.9, -11.4), accent)
	_box(ctx, "SignEdge", Vector3.new(15, 0.4, 1.1), Vector3.new(0, 9.9, -11.4), accent)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = _gui(board, face)
		_label(gui, "NameText", 0.03, 0.53, WHITE).Text = ownerName
		_label(gui, "MoneyText", 0.56, 0.41, Color3.fromRGB(110, 240, 110))
	end
end

-- Schild ueber den drei Sockeln: ohne Lesen klar, wohin ein Kern gehoert
local function _buildCoreSign(ctx: Ctx): ()
	for _, x in { 0.4, 6.8 } do
		_box(ctx, "CorePost", Vector3.new(0.4, 6, 0.4), Vector3.new(x, 3, -3.4), WHITE)
	end
	local board =
		_box(ctx, "CoreSign", Vector3.new(7.6, 3.4, 0.4), Vector3.new(3.6, 6.4, -3.4), Kit.OUTLINE)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		_label(_gui(board, face), "CoreText", 0.06, 0.88, Color3.fromRGB(120, 240, 255))
	end
	for _, x in { 1.5, 5.3, 9.1 } do
		_round(ctx, "CoreRing", Vector3.new(0.25, 4.2, 4.2), Vector3.new(x, 0.13, -5.5), GOLD)
	end
end

-- Stufe 2: Garage hinten rechts (die Mitte gehoert dem Hangar) und Neonlampen
local function _buildGarage(ctx: Ctx): ()
	local accent = ctx.accent
	local x = 8.6
	_box(ctx, "GarageFloor", Vector3.new(6, 0.2, 7.4), Vector3.new(x, 0.1, 7.9), DARK)
	_box(ctx, "GarageBack", Vector3.new(6, 6, 0.6), Vector3.new(x, 3, 11.3), WHITE, true)
	for _, side in { -1, 1 } do
		local wall = x + side * 2.75
		_box(ctx, "GarageWall", Vector3.new(0.5, 6, 6.4), Vector3.new(wall, 3, 7.8), WHITE, true)
		_box(
			ctx,
			"GaragePillar",
			Vector3.new(0.8, 6.2, 0.8),
			Vector3.new(wall, 3.1, 4.6),
			accent,
			true
		)
		_neon(ctx, ctx.folder, Vector3.new(0.9, 0.9, 0.9), Vector3.new(wall, 5, 4), LAMP)
		_neon(ctx, ctx.folder, Vector3.new(1, 1, 0.5), Vector3.new(side * 8.25, 8.6, -12.3), LAMP)
	end
	-- gestreiftes Dach, vorne leicht abfallend
	for i = 1, 6 do
		_part(
			ctx,
			ctx.folder,
			"RoofStripe",
			Vector3.new(1.05, 0.5, 8),
			CFrame.new(x - 3.675 + i * 1.05, 6.7, 7.8) * CFrame.Angles(math.rad(-7), 0, 0),
			if i % 2 == 1 then accent else WHITE,
			true
		)
	end
	_box(ctx, "Workbench", Vector3.new(3.6, 1.6, 1.4), Vector3.new(x - 0.6, 0.9, 10.2), Kit.WOOD)
	_box(ctx, "Barrel", Vector3.new(1.4, 2.2, 1.4), Vector3.new(x + 1.8, 1.3, 10), Kit.BLUE)
	_box(ctx, "Toolwall", Vector3.new(3, 1.4, 0.2), Vector3.new(x, 3.8, 10.95), Kit.METAL)
end

local function _buildTower(ctx: Ctx): ()
	local accent = ctx.accent
	local x, z = -9.2, 9.6
	_box(ctx, "TowerBase", Vector3.new(4.2, 1.2, 4.2), Vector3.new(x, 0.6, z), DARK, true)
	_box(ctx, "TowerShaft", Vector3.new(3.2, 11, 3.2), Vector3.new(x, 6.7, z), WHITE, true)
	for _, y in { 3, 11.2 } do
		_box(ctx, "TowerStripe", Vector3.new(3.5, 1.1, 3.5), Vector3.new(x, y, z), accent)
	end
	_box(ctx, "TowerRoof", Vector3.new(4.4, 0.8, 4.4), Vector3.new(x, 12.6, z), accent)
	_box(ctx, "TowerRoofTop", Vector3.new(2.6, 0.8, 2.6), Vector3.new(x, 13.4, z), accent)
	for _, y in { 4.2, 10.4 } do
		_neon(ctx, ctx.folder, Vector3.new(1.4, 0.9, 0.2), Vector3.new(x, y, z - 1.65), LAMP)
	end

	local center = Vector3.new(x, 7.4, z - 2)
	local gear = _rig(ctx, "Gear", center)
	for i = 0, 7 do
		local turn = CFrame.new(center) * CFrame.Angles(0, 0, i * math.pi / 4)
		local tooth = turn * CFrame.new(0, 2, 0)
		_part(ctx, gear, "Tooth", Vector3.new(0.9, 1, 0.5), tooth, GOLD)
	end
	for _, angle in { 0, math.pi / 4 } do
		local face = CFrame.new(center) * CFrame.Angles(0, 0, angle)
		local depth = 0.6 + angle * 0.05
		_part(ctx, gear, "GearBody", Vector3.new(2.8, 2.8, depth), face, GOLD)
	end
	_part(ctx, gear, "GearHub", Vector3.new(1, 1, 1), CFrame.new(center), DARK)
	SceneryKit.spin(gear, Vector3.new(0, 0, 50))
end

-- Band auf der linken Seite, die Kisten fahren zum Schmelzer
local function _buildConveyor(ctx: Ctx): ()
	local x = -9.6
	_box(ctx, "Belt", Vector3.new(2.2, 0.4, 7.4), Vector3.new(x, 1.3, 3.5), DARK, true)
	for _, side in { -1, 1 } do
		local edge = Vector3.new(x + side * 1.2, 1.45, 3.5)
		_box(ctx, "BeltRail", Vector3.new(0.25, 0.5, 7.4), edge, ctx.accent)
	end
	for _, z in { 0.4, 6.6 } do
		_box(ctx, "BeltLeg", Vector3.new(1.8, 1.1, 0.5), Vector3.new(x, 0.55, z), Kit.METAL)
	end
	local travel = ctx.base:VectorToWorldSpace(Vector3.new(0, 0, -6))
	for i = 0, 2 do
		local crate = _box(
			ctx,
			"Crate",
			Vector3.new(1.3, 1.1, 1.1),
			Vector3.new(x, 2.05, 6.5),
			if i == 1 then ctx.accent else Kit.WOOD
		)
		SceneryKit.ride(crate, travel, 3.6, i / 3)
	end
end

-- fuenfzackiger Stern aus je zwei Keilen pro Zacke
local function _buildStar(ctx: Ctx, center: Vector3): ()
	local star = _rig(ctx, "Star", center)
	local outer, inner = 3, 1.3
	local half = inner * math.tan(math.rad(36))
	local height = outer - inner
	for i = 0, 4 do
		local point = ctx.base * CFrame.new(center) * CFrame.Angles(0, 0, i * math.pi * 2 / 5)
		for _, side in { -1, 1 } do
			local wedge = Instance.new("WedgePart")
			wedge.Name = "StarPoint"
			wedge.Size = Vector3.new(0.8, height, half)
			wedge.CFrame = point
				* CFrame.new(side * half / 2, inner + height / 2, 0)
				* CFrame.Angles(0, side * math.pi / 2, 0)
			wedge.Color = GOLD
			wedge.Material = Enum.Material.SmoothPlastic
			wedge.Anchored = true
			wedge.CanCollide = false
			wedge.CanQuery = false
			wedge.CanTouch = false
			wedge:SetAttribute("KeepColor", true)
			wedge.Parent = star
		end
	end
	local core = _part(
		ctx,
		star,
		"StarCore",
		Vector3.new(0.9, inner * 2.3, inner * 2.3),
		CFrame.new(center) * CFrame.Angles(0, math.pi / 2, 0),
		GOLD
	)
	core.Shape = Enum.PartType.Cylinder
	_neon(ctx, star, Vector3.new(1.1, 1.1, 1.2), center, LAMP)
	SceneryKit.spin(star, Vector3.new(0, 45, 0))
end

local function _buildCrown(ctx: Ctx): ()
	_box(ctx, "StarPost", Vector3.new(0.6, 1.4, 0.6), Vector3.new(0, 14.7, -11.4), WHITE)
	_buildStar(ctx, Vector3.new(0, 17, -11.4))
	for _, side in { -1, 1 } do
		_flag(ctx, Vector3.new(side * 8.25, 14.3, -11.4), side, ctx.accent, side * 0.15)
		_box(ctx, "GoldBand", Vector3.new(1.8, 0.6, 1.8), Vector3.new(side * 8.25, 10, -11.4), GOLD)
		_neon(ctx, ctx.folder, Vector3.new(1, 1, 1), Vector3.new(side * 5.5, 14.6, -11.4), LAMP)
	end
	_flag(ctx, Vector3.new(-9.2, 13.8, 9.6), 1, GOLD, 0.4)
	_flag(ctx, Vector3.new(8.6, 7.2, 10.4), -1, GOLD, 0.7)
	_box(ctx, "GoldRoofSign", Vector3.new(4, 1, 0.4), Vector3.new(8.6, 6.9, 4.2), GOLD)
end

local function _build(
	folder: Instance,
	base: CFrame,
	accent: Color3,
	name: string?,
	stage: number,
	index: number
)
	local ctx: Ctx = { folder = folder, base = base, accent = accent }
	if not name then
		_buildFree(ctx, index)
		return
	end
	_buildTrim(ctx)
	_buildArch(ctx, name)
	_buildCoreSign(ctx)
	if stage >= 2 then
		_buildGarage(ctx)
	end
	if stage >= 3 then
		_buildTower(ctx)
		_buildConveyor(ctx)
	end
	if stage >= 4 then
		_buildCrown(ctx)
	end
end

-- Kurzform mit deutschem Komma: 950, 12,3K, 4M
local function _short(value: number): string
	local units = { { 1e12, " Bio." }, { 1e9, " Mrd." }, { 1e6, " Mio." }, { 1e4, " Tsd." } }
	for _, unit in units do
		local size = unit[1] :: number
		if value >= size then
			local per = if size == 1e4 then 1e3 else size
			local text = string.format("%.1f", math.floor(value / per * 10) / 10)
			text = string.gsub(string.gsub(text, "%.0$", ""), "%.", ",")
			return text .. (unit[2] :: string)
		end
	end
	return tostring(math.floor(value))
end

local function _updateTexts(folder: Instance, info: DockInfo): ()
	local core = folder:FindFirstChild("CoreSign")
	if core then
		local text = if info.passivePerSec > 0
			then "KERNE\n+$" .. _short(math.max(1, info.passivePerSec)) .. "/s"
			else "TITAN-KERN\n= GELD"
		for _, gui in core:GetChildren() do
			local label = gui:FindFirstChild("CoreText")
			if label and label:IsA("TextLabel") then
				label.Text = text
			end
		end
	end
	local board = folder:FindFirstChild("SignBoard")
	if not board or not info.ownerName then
		return
	end
	local text = "$" .. _short(info.cash)
	if info.passivePerSec > 0 then
		text ..= "   +$" .. _short(math.max(1, info.passivePerSec)) .. "/s"
	end
	for _, gui in board:GetChildren() do
		local money = gui:FindFirstChild("MoneyText")
		if money and money:IsA("TextLabel") then
			money.Text = text
		end
	end
end

-- auch freie Docks tragen ihre Farbe, nur blasser: so sehen die zwoelf nicht gleich aus
local function _paint(dockModel: Model, platform: BasePart, accent: Color3, owned: boolean): ()
	platform.Color = if owned then accent:Lerp(WHITE, 0.6) else accent:Lerp(FREE_PLATFORM, 0.55)
	platform:SetAttribute("KeepColor", true)
	for _, child in dockModel:GetChildren() do
		if child.Name == "SafetyRail" and child:IsA("BasePart") then
			child.Color = if owned then accent else accent:Lerp(FREE_RAIL, 0.3)
			child:SetAttribute("KeepColor", true)
		end
	end
end

function IslandDock.update(dockModel: Model, info: DockInfo): ()
	local platform = dockModel:FindFirstChild("Platform")
	if not platform or not platform:IsA("BasePart") then
		return
	end
	local index = tonumber(string.match(dockModel.Name, "%d+")) or 1
	local accent = ACCENTS[(index - 1) % #ACCENTS + 1]
	local owner = info.ownerName
	local stage = if owner then math.clamp(math.floor(info.stage), 1, 4) else 0
	_paint(dockModel, platform, accent, owner ~= nil)

	local folder = dockModel:FindFirstChild(DECOR_NAME)
	if
		not folder
		or folder:GetAttribute("BuiltOwner") ~= (owner or "")
		or folder:GetAttribute("BuiltStage") ~= stage
	then
		if folder then
			folder:Destroy()
		end
		local fresh = Instance.new("Folder")
		fresh.Name = DECOR_NAME
		fresh:SetAttribute("BuiltOwner", owner or "")
		fresh:SetAttribute("BuiltStage", stage)
		local base = platform.CFrame * CFrame.new(0, platform.Size.Y / 2, 0)
		_build(fresh, base, accent, owner, stage, index)
		fresh.Parent = dockModel
		folder = fresh
	end
	_updateTexts(folder :: Instance, info)
end

return IslandDock
