--!strict

-- Ein eigenes Bild je Sammel-Teil: Teile und Kerne aus den echten 3D-Teilen der Titanen (in der Farbe,
-- die sie im Spiel haben), die Farben (Mutationen) als Symbol. Nicht gefunden: dunkler Umriss.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config")
local TitanConfig = require(Config:WaitForChild("TitanConfig"))
local TitanPalette = require(Config:WaitForChild("TitanPalette"))
local EnemyConfig = require(Config:WaitForChild("EnemyConfig"))
local FeatureFlags = require(Config:WaitForChild("FeatureFlags"))
local PetConfig = require(Config:WaitForChild("PetConfig"))

local ui = script.Parent.Parent
local ToyUi = require(ui:WaitForChild("ToyUi"))
local CompanionController =
	require(ui.Parent:WaitForChild("controllers"):WaitForChild("CompanionController"))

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

-- Modell in ein 3D-Bild setzen; die Kamera steht vorn oben. turn: um 180 Grad drehen
local function _show(holder: GuiObject, model: Model, has: boolean, turn: boolean): ()
	local boxCf, boxSize = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(boxCf.Position)
	model:PivotTo(if turn then CFrame.Angles(0, math.pi, 0) else CFrame.new())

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
	local from = if boxSize.Z > boxSize.X * 1.2
		then Vector3.new(1, 0.45, 0.5)
		else Vector3.new(0.45, 0.45, 1)
	-- Figuren schauen nach -Z, die gedrehten Titan-Teile nach +Z
	if not turn then
		from = Vector3.new(from.X, from.Y, -from.Z)
	end
	camera.CFrame = CFrame.lookAt(from.Unit * distance, Vector3.zero)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = holder
end

local function _asset(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	return if assets then assets:FindFirstChild(name) else nil
end

-- Farbe steht im Teilnamen: <Modell>__<Gruppe>__<HEX>
local function _paintByName(model: Instance): ()
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			local hex = string.match(desc.Name, "__(%x%x%x%x%x%x)%.?%d*$")
			if hex then
				desc.Color = Color3.fromHex(hex)
			end
			if desc:IsA("MeshPart") and desc.TextureID == "" then
				desc.Material = Enum.Material.SmoothPlastic
			end
		end
	end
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
	-- der Import dreht die Meshes um 180 Grad (wie beim Titan selbst)
	_show(holder, model, has, true)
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

function PartPictures.pet(holder: GuiObject, def: PetConfig.PetDef, has: boolean): ()
	_show(holder, CompanionController.buildModel(def), has, false)
end

-- wie im Spiel: das fertige Modell, sonst die Klotz-Form aus den Daten
function PartPictures.enemy(holder: GuiObject, def: EnemyConfig.EnemyDef, has: boolean): ()
	local template = if FeatureFlags.ENEMY_MODELS then _asset("BB_" .. def.id) else nil
	if template and template:IsA("Model") then
		local model = template:Clone()
		_paintByName(model)
		_show(holder, model, has, false)
		return
	end
	local model = Instance.new("Model")
	for _, spec in def.parts do
		local block = Instance.new("Part")
		block.Size = spec.size
		block.Color = if spec.color == "body"
			then def.body
			elseif spec.color == "dark" then def.body:Lerp(Color3.new(0, 0, 0), 0.55)
			else def.accent
		block.Material = if spec.color == "glow"
			then Enum.Material.Neon
			else Enum.Material.SmoothPlastic
		if spec.kind == "ball" then
			block.Shape = Enum.PartType.Ball
		elseif spec.kind == "cyl" then
			block.Shape = Enum.PartType.Cylinder
		end
		block.Anchored = true
		block.CFrame = CFrame.new(spec.offset)
		block.Parent = model
	end
	_show(holder, model, has, false)
end

function PartPictures.boss(holder: GuiObject, id: string, has: boolean): ()
	local template = _asset("BB_" .. id) or _asset(id)
	if template and template:IsA("Model") then
		local model = template:Clone()
		_paintByName(model)
		_show(holder, model, has, false)
		return
	elseif template and template:IsA("BasePart") then
		local model = Instance.new("Model")
		template:Clone().Parent = model
		_paintByName(model)
		_show(holder, model, has, false)
		return
	end
	ToyUi.icon(holder, "krake", holder.Size.X.Offset)
end

return PartPictures
