--!strict

-- Studs-Stil Welle 1: die hochgeladenen HUD-Teile als Haut auf bestehende Flaechen.
-- Fehlt ein Bild oder ist FeatureFlags.UI_BILDER aus, geben alle Funktionen nil/false zurueck und der
-- Aufrufer behaelt seine gezeichnete Version. Keine Tweens, keine Schleifen: Low-VFX-sicher.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config")
local FeatureFlags = require(Config:WaitForChild("FeatureFlags"))
local AsphaltPbrAssets = require(Config:WaitForChild("AsphaltPbrAssets"))

local StudsUi = {}

local _ids: { [string]: string } = AsphaltPbrAssets.StudsUi

-- Bildmasse in Bildpunkten; l = Eckbreite links/rechts, t = Eckhoehe oben/unten (ohne l: nur strecken)
local PARTS: { [string]: { w: number, h: number, l: number?, t: number? } } = {
	hud_pill_waehrung = { w = 1053, h = 353 },
	hud_pill_zeit = { w = 1086, h = 412, l = 215, t = 130 },
	hud_knopf_eckig = { w = 798, h = 788, l = 240, t = 250 },
	leiste_01 = { w = 708, h = 88, l = 44, t = 30 },
	leiste_02 = { w = 708, h = 90, l = 44, t = 30 },
	leiste_03 = { w = 708, h = 88, l = 44, t = 30 },
	leiste_04 = { w = 708, h = 89, l = 44, t = 30 },
	leiste_09 = { w = 707, h = 121, l = 44, t = 40 },
	leiste_10 = { w = 708, h = 122, l = 44, t = 40 },
}

-- Abstand des Kanals vom Leistenrand (Bildpunkte von 708 Breite) und Kanalhoehe als Anteil
StudsUi.BAR_INSET = 39 / 708
StudsUi.BAR_INNER = 0.56

function StudsUi.has(key: string): boolean
	return FeatureFlags.UI_BILDER and _ids[key] ~= nil and PARTS[key] ~= nil
end

-- Bild auf ein ImageLabel legen; height = Hoehe, auf der die Ecken ihre Naturgroesse haben sollen
local function _paint(label: ImageLabel, key: string, height: number): boolean
	local id = _ids[key]
	local part = PARTS[key]
	if not FeatureFlags.UI_BILDER or not id or not part then
		return false
	end
	label.Image = id
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	if part.l and part.t then
		label.ScaleType = Enum.ScaleType.Slice
		label.SliceCenter = Rect.new(part.l, part.t, part.w - part.l, part.h - part.t)
		label.SliceScale = math.max(0.05, height / part.h)
	else
		label.ScaleType = Enum.ScaleType.Stretch
	end
	return true
end

local function _clean(frame: GuiObject): ()
	frame.BackgroundTransparency = 1
	for _, child in frame:GetChildren() do
		if
			child:IsA("UICorner")
			or child:IsA("UIStroke")
			or child:IsA("UIGradient")
			or child.Name == "_Lip"
			or string.sub(child.Name, 1, 6) == "_Cyber"
		then
			child:Destroy()
		end
	end
end

-- Haut hinter den Inhalt einer bestehenden Flaeche; height = Zielhoehe in Pixeln
function StudsUi.skin(frame: GuiObject, key: string, height: number): ImageLabel?
	if not StudsUi.has(key) then
		return nil
	end
	local skin = Instance.new("ImageLabel")
	skin.Name = "StudsSkin"
	skin.Size = UDim2.fromScale(1, 1)
	skin.ZIndex = 0 -- Kinder (ZIndex ab 1) liegen darueber
	if not _paint(skin, key, height) then
		skin:Destroy()
		return nil
	end
	_clean(frame)
	skin.Parent = frame
	return skin
end

-- Wie skin, aber als Geschwister HINTER einem Text-Element: ein Kind wuerde den eigenen Text des Elternteils
-- ueberdecken. Position, Groesse, Sichtbarkeit und UIScale werden mitgefuehrt (UIScale muss schon da sein).
function StudsUi.skinBehind(target: GuiObject, key: string, height: number): ImageLabel?
	local parent = target.Parent
	if not parent or not StudsUi.has(key) then
		return nil
	end
	local skin = Instance.new("ImageLabel")
	skin.Name = "StudsSkin"
	if not _paint(skin, key, height) then
		skin:Destroy()
		return nil
	end
	_clean(target)
	skin.AnchorPoint = target.AnchorPoint
	skin.Position = target.Position
	skin.Size = target.Size
	skin.Visible = target.Visible
	skin.ZIndex = target.ZIndex
	target.ZIndex = target.ZIndex + 1
	skin.Parent = parent
	target:GetPropertyChangedSignal("Position"):Connect(function()
		skin.Position = target.Position
	end)
	target:GetPropertyChangedSignal("Size"):Connect(function()
		skin.Size = target.Size
	end)
	target:GetPropertyChangedSignal("Visible"):Connect(function()
		skin.Visible = target.Visible
	end)
	local scale = target:FindFirstChildOfClass("UIScale")
	if scale then
		local mirror = Instance.new("UIScale")
		mirror.Scale = scale.Scale
		mirror.Parent = skin
		scale:GetPropertyChangedSignal("Scale"):Connect(function()
			mirror.Scale = scale.Scale
		end)
	end
	return skin
end

export type Bar = { track: ImageLabel, images: { [string]: ImageLabel } }

-- Leiste: frame = Kanal (leere Leiste), clip = bestehende Fuellung (Groesse = Anteil, schneidet das Bild ab).
-- pick: Farbe der Fuellung -> Bildschluessel; die Fuellung wechselt mit clip.BackgroundColor3
function StudsUi.bar(
	frame: GuiObject,
	clip: GuiObject,
	emptyKey: string,
	fillKeys: { string },
	pick: (Color3) -> string,
	height: number
): Bar?
	if not StudsUi.has(emptyKey) then
		return nil
	end
	for _, key in fillKeys do
		if not StudsUi.has(key) then
			return nil
		end
	end
	local track = StudsUi.skin(frame, emptyKey, height)
	if not track then
		return nil
	end
	_clean(clip)
	clip.ClipsDescendants = true
	local images: { [string]: ImageLabel } = {}
	for _, key in fillKeys do
		local image = Instance.new("ImageLabel")
		image.Name = "Fill_" .. key
		image.ZIndex = 1
		image.Visible = false
		_paint(image, key, height)
		image.Parent = clip
		images[key] = image
	end
	local function size(): ()
		for _, image in images do
			image.Size = UDim2.new(0, frame.AbsoluteSize.X, 1, 0)
		end
	end
	local function show(): ()
		local wanted = pick(clip.BackgroundColor3)
		for key, image in images do
			image.Visible = key == wanted
		end
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	clip:GetPropertyChangedSignal("BackgroundColor3"):Connect(show)
	size()
	show()
	return { track = track, images = images }
end

return StudsUi
