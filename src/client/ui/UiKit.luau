--!strict

-- Phase E: das eine Bild-Kit. Fenster bauen Knoepfe, Rahmen, Karten, Slots, Balken und Symbole nur noch hier.
-- FeatureFlags.UI_BILDER aus oder Bild fehlt: es kommt die gezeichnete Version (WindowKit / ShopIcons) und
-- bei einem fehlenden Bild steht EINMAL eine Warnung in der Konsole. Nie ein leeres Feld.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config")
local FeatureFlags = require(Config:WaitForChild("FeatureFlags"))
local AsphaltPbrAssets = require(Config:WaitForChild("AsphaltPbrAssets"))
local Daten = require(script.Parent:WaitForChild("UiKitDaten"))
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("hud"):WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("hud"):WaitForChild("ShopIcons"))

local UiKit = {}

local _images: { [string]: string } = AsphaltPbrAssets.UiImages
local _warned: { [string]: boolean } = {}
local _forceOn = false -- nur fuer die Studio-Pruefung

-- Kurzname -> voller Name: "UI_Karte_SlotEpisch_01_256x256" heisst auch "Karte_SlotEpisch", Icons einfach "Muenze"
local _short: { [string]: string } = {}
for full in pairs(Daten) do
	local s = string.gsub(full, "^UI_", "")
	s = string.gsub(s, "_%d+x%d+$", "")
	s = string.gsub(s, "_01$", "")
	s = string.gsub(s, "_128$", "")
	_short[s] = full
	local icon = string.match(s, "^Icon_%d+_(.+)$")
	if icon then
		_short["Icon_" .. icon] = full
	end
end

function UiKit.enabled(): boolean
	return FeatureFlags.UI_BILDER or _forceOn
end

-- Test: Bilder von aussen setzen (Studio-Pruefung mit eingebauten Platzhalterbildern)
function UiKit.setImagesForTest(images: { [string]: string }): ()
	_images = images
	_forceOn = true
	table.clear(_warned)
end

local function _resolve(name: string): string?
	return if Daten[name] then name else _short[name]
end

-- Kennung des Bildes, oder nil (dann zeichnen). Warnt einmal je fehlendem Bild.
function UiKit.image(name: string): string?
	if not UiKit.enabled() then
		return nil
	end
	local full = _resolve(name)
	local id = if full then _images[full] else nil
	if not id then
		if not _warned[name] then
			_warned[name] = true
			warn("[UiKit] Bild fehlt, gezeichnete Version laeuft: " .. name)
		end
		return nil
	end
	return id
end

-- ImageLabel; mit Rand wird gedehnt (9-Slice), ohne bleibt es ein Bild
local function _paint(label: ImageLabel, name: string): boolean
	local id = UiKit.image(name)
	if not id then
		return false
	end
	local full = _resolve(name) :: string
	local d = Daten[full]
	label.Image = id
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	if d[3] and d[3] > 0 or d[5] and d[5] > 0 then
		label.ScaleType = Enum.ScaleType.Slice
		label.SliceCenter = Rect.new(d[3], d[5], d[1] - d[4], d[2] - d[6])
		label.SliceScale = 0.5
	else
		label.ScaleType = Enum.ScaleType.Fit
	end
	return true
end

local function _newImage(parent: Instance, name: string): ImageLabel?
	local label = Instance.new("ImageLabel")
	label.Name = "Skin"
	label.Size = UDim2.fromScale(1, 1)
	label.ZIndex = 34
	if not _paint(label, name) then
		label:Destroy()
		return nil
	end
	label.Parent = parent
	return label
end

-- Knopf --------------------------------------------------------------------------------------------

-- Farbe des Fallbacks -> Knopfart der Bilder
function UiKit.kindForColor(color: Color3): string
	local C = UiTheme.COLORS
	if color == C.ACCENT_CYAN then
		return "SekundaerCyan"
	elseif color == C.ACCENT_DANGER then
		return "GefahrRot"
	elseif color == C.ACCENT_MAGENTA then
		return "PremiumViolett"
	elseif color == C.ACCENT_GOLD then
		return "Entsperren"
	elseif color == C.ACCENT_AMBER then
		return "Pille"
	end
	return "PrimaerGruen"
end

-- kind: PrimaerGruen, SekundaerCyan, GefahrRot, PremiumViolett, Entsperren, Pille, Rund, TabAktiv, TabInaktiv ...
function UiKit.button(
	parent: Instance,
	text: string,
	kind: string,
	fallbackColor: Color3
): TextButton
	local normal = UiKit.image("Knopf_" .. kind .. "_Normal")
	if not normal then
		return WindowKit.button(parent, text, fallbackColor)
	end
	local button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.Font = Enum.Font.FredokaOne
	button.Text = text
	button.TextSize = 20
	button.TextWrapped = true
	button.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	button.TextStrokeTransparency = 0.2
	button.ZIndex = 36
	button.Parent = parent
	local skin = _newImage(button, "Knopf_" .. kind .. "_Normal") :: ImageLabel

	local function show(state: string): ()
		-- fehlender Zustand: beim Normal bleiben (kein Loch)
		_paint(skin, "Knopf_" .. kind .. "_" .. state)
	end
	local hovering, pressing = false, false
	local function refresh(): ()
		if not button.Interactable then
			show("Gesperrt")
		elseif pressing then
			show("Gedrueckt")
		elseif hovering then
			show("Hover")
		else
			show("Normal")
		end
	end
	button.MouseEnter:Connect(function()
		hovering = true
		refresh()
	end)
	button.MouseLeave:Connect(function()
		hovering, pressing = false, false
		refresh()
	end)
	button.MouseButton1Down:Connect(function()
		pressing = true
		refresh()
	end)
	button.MouseButton1Up:Connect(function()
		pressing = false
		refresh()
	end)
	button:GetPropertyChangedSignal("Interactable"):Connect(refresh)
	UiTheme.addButtonJuice(button)
	return button
end

-- Aktiv-Zustand (zum Beispiel der gewaehlte Reiter)
function UiKit.setActive(button: TextButton, kind: string, active: boolean): ()
	local skin = button:FindFirstChild("Skin")
	if skin and skin:IsA("ImageLabel") then
		_paint(skin, "Knopf_" .. kind .. "_" .. (if active then "Aktiv" else "Normal"))
	end
end

-- Rahmen, Karte, Slot ------------------------------------------------------------------------------

-- name: Kurzname aus 12_KARTEN_SLOTS, zum Beispiel "Karte_ShopAngebotNormal"
function UiKit.card(parent: Instance, name: string, fallbackColor: Color3): Frame
	local holder = WindowKit.box(parent, fallbackColor)
	local skin = _newImage(holder, name)
	if skin then
		holder.BackgroundTransparency = 1
		for _, child in holder:GetChildren() do
			if child:IsA("UICorner") then
				child:Destroy()
			end
		end
	else
		WindowKit.outline(holder)
	end
	return holder
end

local RARITY_COLOR = {
	Gewoehnlich = Color3.fromRGB(150, 160, 180),
	Selten = Color3.fromRGB(60, 160, 255),
	Episch = Color3.fromRGB(180, 90, 255),
	Legendaer = Color3.fromRGB(255, 190, 40),
	Mythisch = Color3.fromRGB(255, 80, 60),
	Geheim = Color3.fromRGB(255, 120, 220),
	Leer = Color3.fromRGB(60, 70, 100),
	Gesperrt = Color3.fromRGB(60, 70, 100),
}

-- rarity: Gewoehnlich, Selten, Episch, Legendaer, Mythisch, Geheim, Leer, Gesperrt
function UiKit.slot(parent: Instance, rarity: string): Frame
	return UiKit.card(parent, "Karte_Slot" .. rarity, RARITY_COLOR[rarity] or RARITY_COLOR.Leer)
end

-- Symbol --------------------------------------------------------------------------------------------

-- name: Bildname ohne Satznummer ("Muenze"); fallbackId: bisheriges ShopIcons-Symbol
function UiKit.icon(parent: Instance, name: string, fallbackId: string, size: number?): GuiObject
	local label = Instance.new("ImageLabel")
	label.Name = "Icon"
	label.Size = UDim2.fromOffset(size or 48, size or 48)
	label.ZIndex = 36
	if _paint(label, "Icon_" .. name) then
		label.Parent = parent
		return label
	end
	label:Destroy()
	local holder = Instance.new("Frame")
	holder.Name = "Icon"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size or 48, size or 48)
	holder.Parent = parent
	ShopIcons.draw(holder, fallbackId, 0)
	return holder
end

-- Balken --------------------------------------------------------------------------------------------

export type Bar = { frame: Frame, setRatio: (ratio: number) -> () }

-- fill: Gruen, Gelb, Cyan, Rot, Violett, Amber
function UiKit.bar(parent: Instance, fill: string, fallbackColor: Color3): Bar
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.ZIndex = 34
	frame.Parent = parent
	local back = _newImage(frame, "Leiste_BalkenLeer")
	local clip = Instance.new("Frame")
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.ZIndex = 35
	clip.Parent = frame
	local image = _newImage(clip, "Leiste_Fuellung" .. fill)
	local plain: Frame? = nil
	if back and image then
		-- Fuellung sitzt im Rahmen: innen eingerueckt
		clip.Position = UDim2.fromOffset(6, 6)
		clip.Size = UDim2.new(0, 0, 1, -12)
		image.Size = UDim2.fromScale(0, 1)
	else
		if back then
			back:Destroy()
		end
		if image then
			image:Destroy()
		end
		frame.BackgroundTransparency = 0
		frame.BackgroundColor3 = UiTheme.COLORS.BG_VOID
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
		plain = Instance.new("Frame")
		plain.BackgroundColor3 = fallbackColor
		plain.ZIndex = 35
		plain.Parent = frame
		Instance.new("UICorner", plain).CornerRadius = UDim.new(0, 8)
	end
	local current = 0
	local function layout(): ()
		if plain then
			plain.Size = UDim2.fromScale(current, 1)
		elseif image then
			local inner = math.max(0, frame.AbsoluteSize.X - 12)
			clip.Size = UDim2.new(0, math.floor(inner * current), 1, -12)
			image.Size = UDim2.new(0, inner, 1, 0)
		end
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	return {
		frame = frame,
		setRatio = function(ratio: number): ()
			current = math.clamp(ratio, 0, 1)
			layout()
		end,
	}
end

return UiKit
