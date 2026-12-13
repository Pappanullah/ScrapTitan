--!strict
-- O77 Schrotthafen: gemeinsame Bausteine. Ortsangaben sind relativ zur Hafenmitte,
-- x nach rechts, y ueber dem Boden, z Richtung Heimatinsel (+) oder offene See (-).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local Kit = require(script.Parent.Parent:WaitForChild("StationKit"))
local Scenery = require(script.Parent.Parent:WaitForChild("SceneryKit"))

local HafenKit = {}

HafenKit.TOP = TitanConfig.ISLAND_TOP
HafenKit.RADIUS = 150
HafenKit.CENTER = Vector3.new(0, TitanConfig.ISLAND_TOP, -520)

HafenKit.WATER = Color3.fromRGB(46, 150, 214)
HafenKit.FOAM = Color3.fromRGB(196, 236, 250)
HafenKit.RUST = Color3.fromRGB(226, 112, 46)
HafenKit.RUST_DARK = Color3.fromRGB(164, 78, 42)
HafenKit.RED = Color3.fromRGB(214, 62, 58)
HafenKit.YELLOW = Color3.fromRGB(255, 204, 44)
HafenKit.CONCRETE = Color3.fromRGB(184, 188, 190)
HafenKit.CONCRETE_DARK = Color3.fromRGB(150, 156, 166)
HafenKit.WHITE = Kit.LIGHT
HafenKit.NAVY = Kit.OUTLINE
HafenKit.STEEL = Kit.METAL
HafenKit.WOOD = Kit.WOOD
HafenKit.GLASS = Color3.fromRGB(120, 214, 255)

function HafenKit.at(x: number, y: number, z: number): Vector3
	return HafenKit.CENTER + Vector3.new(x, y, z)
end

-- yaw in Grad: 0 = lokales -Z zeigt zur offenen See
function HafenKit.cf(x: number, y: number, z: number, yaw: number?): CFrame
	return CFrame.new(HafenKit.at(x, y, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0)
end

-- Persistent: bewegte Dinge und Wahrzeichen verschwinden nicht beim Streaming
function HafenKit.model(parent: Instance, name: string, pivot: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = pivot
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = parent
	return model
end

function HafenKit.part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	collide: boolean?
): Part
	local part = Scenery.deco(parent, name, size, cf, color)
	part.CanCollide = collide ~= false
	return part
end

export type Box = (
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	collide: boolean?
) -> Part

-- Bauhelfer relativ zu einem Standort
function HafenKit.builder(parent: Instance, base: CFrame): Box
	return function(
		name: string,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		collide: boolean?
	): Part
		return HafenKit.part(parent, name, size, base * offset, color, collide)
	end
end

local function _along(from: Vector3, to: Vector3): CFrame
	local direction = (to - from).Unit
	local up = if math.abs(direction.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	return CFrame.lookAt((from + to) / 2, to, up)
end

-- Vierkant-Strebe zwischen zwei Punkten
function HafenKit.rod(
	parent: Instance,
	name: string,
	from: Vector3,
	to: Vector3,
	thick: number,
	color: Color3
): Part
	local size = Vector3.new(thick, thick, (to - from).Magnitude)
	return HafenKit.part(parent, name, size, _along(from, to), color, false)
end

-- Rundstab (Zylinder) zwischen zwei Punkten
function HafenKit.tube(
	parent: Instance,
	name: string,
	from: Vector3,
	to: Vector3,
	diameter: number,
	color: Color3,
	collide: boolean?
): Part
	local size = Vector3.new((to - from).Magnitude, diameter, diameter)
	local cf = _along(from, to) * CFrame.Angles(0, math.pi / 2, 0)
	local part = HafenKit.part(parent, name, size, cf, color, collide)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- Stehender Zylinder mit Fuss auf "foot"
function HafenKit.post(
	parent: Instance,
	name: string,
	foot: Vector3,
	height: number,
	diameter: number,
	color: Color3,
	collide: boolean?
): Part
	local top = foot + Vector3.new(0, height, 0)
	return HafenKit.tube(parent, name, foot, top, diameter, color, collide)
end

function HafenKit.ball(
	parent: Instance,
	name: string,
	diameter: number,
	at: Vector3,
	color: Color3
): Part
	return Scenery.ball(parent, name, diameter, at, color)
end

-- Kleine Leuchte; Kanten hoechstens 3 Studs
function HafenKit.lamp(parent: Instance, size: Vector3, cf: CFrame, color: Color3): Part
	local part = HafenKit.part(parent, "Lamp", size, cf, color, false)
	part.Material = Enum.Material.Neon
	part.CastShadow = false
	return part
end

-- Beschriftete Tafel, Vorder- und Rueckseite
function HafenKit.board(
	parent: Instance,
	cf: CFrame,
	size: Vector3,
	text: string,
	color: Color3
): Part
	local board = HafenKit.part(parent, "SignBoard", size, cf, color, false)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Gui" .. face.Name
		gui.Face = face
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 30
		gui.Parent = board

		local label = Instance.new("TextLabel")
		label.Position = UDim2.fromScale(0.04, 0.08)
		label.Size = UDim2.fromScale(0.92, 0.84)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeColor3 = HafenKit.NAVY
		label.TextStrokeTransparency = 0
		label.TextScaled = true
		label.Font = Enum.Font.GothamBlack
		label.Parent = gui
	end
	return board
end

-- Unsichtbare Randwand: niemand faellt ins Wasser oder ins Leere
function HafenKit.wall(parent: Instance, cf: CFrame, size: Vector3): ()
	local wall = HafenKit.part(parent, "EdgeWall", size, cf, HafenKit.STEEL, true)
	wall.Transparency = 1
	wall.CastShadow = false
	wall:SetAttribute("GewollteWand", true)
end

-- Gelaenderstueck zwischen zwei Bodenpunkten: Pfosten am Anfang, zwei Holme
function HafenKit.railing(parent: Instance, from: Vector3, to: Vector3): ()
	local up = Vector3.new(0, 1, 0)
	HafenKit.post(parent, "RailPost", from, 4, 0.9, HafenKit.NAVY, false)
	HafenKit.rod(parent, "RailBar", from + up * 3.6, to + up * 3.6, 0.6, HafenKit.YELLOW)
	HafenKit.rod(parent, "RailBarLow", from + up * 1.9, to + up * 1.9, 0.4, HafenKit.WHITE)
	HafenKit.ball(parent, "RailKnob", 1.1, from + up * 4.2, HafenKit.RED)
end

return HafenKit
