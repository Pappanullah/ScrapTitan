--!strict

-- Ein eigenes Bild je Sammel-Teil: Teile und Kerne aus den echten 3D-Teilen der Titanen (in der Farbe,
-- die sie im Spiel haben), die Farben (Mutationen) als Symbol. Nicht gefunden: dunkler Umriss.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config")
local TitanConfig = require(Config:WaitForChild("TitanConfig"))
local TitanPalette = require(Config:WaitForChild("TitanPalette"))

local ui = script.Parent.Parent
local ToyUi = require(ui:WaitForChild("ToyUi"))

local PartPictures = {}

-- Kern -> Bauteil und Titan, aus dem die Farben kommen
local CORES: { [string]: { part: string, class: string } } = {
	TitanCore_MK1_RostKrake = { part = "KrakeCore", class = "MK1_RostKrake" },
	TitanCore_MK2_UhrwerkEngel = { part = "HaloCondenser", class = "MK2_UhrwerkEngel" },
	TitanCore_MK3_AbyssalColossus = { part = "CraneBeacon_T", class = "MK3_AbyssalColossus" },
	TitanCore_MK4_AbyssalJuggernaut = { part = "JuggernautCrown", class = "MK4_AbyssalJuggernaut" },
	TitanCore_MK5_SolarBehemoth = { part = "HeliosCrown_T", class = "MK5_SolarBehemoth" },
	Fused_Abyssal = { part = "CoreShield_F", class = "MK4_AbyssalJuggernaut" },
}

local SYMBOLS: { [string]: string } = {
	Mut_Normal = "zahnrad",
	Mut_Verrostet = "barren",
	Mut_Ueberladen = "magnet",
	Mut_Radioaktiv = "flasche",
	Mut_Abyssal = "anker",
}

local function _colors(key: string, className: string, tint: Color3): { [string]: Color3 }
	local classes = TitanConfig.TITAN_CLASSES :: any
	local colors = TitanPalette.get(classes[className])
	-- die gemeinsamen Teile ab MK-II: jedes in seiner eigenen Farbe, sonst sehen alle gleich aus
	if not CORES[key] and not string.match(key, "^Krake") then
		colors.cream = tint:Lerp(Color3.new(1, 1, 1), 0.2)
		colors.orange = tint
	end
	return colors
end

local function _model(holder: GuiObject, key: string, tint: Color3, has: boolean): boolean
	local core = CORES[key]
	local part = if core then core.part else key
	local className = if core
		then core.class
		elseif string.match(key, "^Krake") then "MK1_RostKrake"
		else "MK2_UhrwerkEngel"
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local template = if assets then assets:FindFirstChild("TitanV2_" .. part) else nil
	if not template or not template:IsA("Model") then
		return false
	end
	local colors = _colors(key, className, tint)
	local model = template:Clone()
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			local paint = string.match(desc.Name, "__(%a+)") or "cream"
			desc.Color = colors[paint] or TitanPalette.CREAM
			desc.Material = if paint == "glow"
				then Enum.Material.Neon
				else Enum.Material.SmoothPlastic
		end
	end
	local boxCf, boxSize = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(boxCf.Position)
	-- der Import dreht die Meshes um 180 Grad (wie beim Titan selbst)
	model:PivotTo(CFrame.Angles(0, math.pi, 0))

	local view = Instance.new("ViewportFrame")
	view.Name = "PartView"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.ZIndex = holder.ZIndex
	view.Ambient = Color3.fromRGB(170, 170, 190)
	view.LightColor = Color3.new(1, 1, 1)
	view.LightDirection = Vector3.new(-0.5, -0.8, -0.6)
	view.ImageColor3 = if has then Color3.new(1, 1, 1) else ToyUi.INK
	model.Parent = view

	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local distance = boxSize.Magnitude / 2 / math.sin(math.rad(15)) * 0.9
	-- lange Teile von der Seite zeigen, sonst sieht man nur die Stirnflaeche
	local from = if boxSize.Z > boxSize.X
		then Vector3.new(1, 0.5, 0.45)
		else Vector3.new(0.45, 0.5, 1)
	camera.CFrame = CFrame.lookAt(from.Unit * distance, Vector3.zero)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = holder
	return true
end

-- holder: quadratische Flaeche in Pixeln; size: Kantenlaenge
function PartPictures.draw(
	holder: GuiObject,
	key: string,
	tint: Color3,
	size: number,
	has: boolean
): ()
	local symbol = SYMBOLS[key]
	if not symbol and _model(holder, key, tint, has) then
		return
	end
	local icon = ToyUi.icon(holder, symbol or "kristall", size)
	if not has then
		for _, child in icon:GetDescendants() do
			if child:IsA("ImageLabel") then
				child.ImageColor3 = ToyUi.INK
			end
		end
	end
end

return PartPictures
