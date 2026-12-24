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

-- gezeichnetes Symbol (ShopIcons-Kennung) -> Bild
local ICON_FOR = {
	CutterPower = "CutterStufe5",
	CarryCapacity = "RucksackStufe2",
	WalkSpeed = "Stiefel",
	MagnetRadius = "Magnet",
	Scav_CutSpeed = "Saege",
	Scav_CritChance = "Kritisch",
	Scav_MutationLuck = "Glueck",
	Map = "Karte",
	Trophy = "Pokal",
	GoldScrew = "Goldschraube",
	Index = "IndexBuch",
	Quests = "Aufgabenliste",
	Daily = "Geschenk",
	Style = "Skin",
	Skills = "UpgradePfeil",
	Invite = "Einladung",
	Drone = "Drohne",
	Shop = "GeldBuendel",
	Gear = "Einstellungen",
	More = "Menue",
	GiftCoin = "Muenze",
	GiftCoins = "GeldBuendel",
	GiftCore = "TitanKern",
}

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

-- Farbe -> Knopfart der Bilder; nil = kein Bild dafuer, es bleibt der gezeichnete Knopf
function UiKit.kindForColor(color: Color3): string?
	local C = UiTheme.COLORS
	if color == C.ACCENT_SUCCESS then
		return "PrimaerGruen"
	elseif color == C.ACCENT_CYAN then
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
	return nil
end

local MIRROR = {
	"Text",
	"TextSize",
	"TextColor3",
	"TextStrokeTransparency",
	"TextStrokeColor3",
	"Font",
	"TextScaled",
}

-- Knopf mit Bild, oder nil (dann zeichnet WindowKit). Die Schrift liegt als Kind-Beschriftung ueber dem Bild
-- (im Sibling-Modus verdeckt ein Kind sonst den Text des Knopfes); button.Text bleibt die Wahrheit.
-- haengt Bild, gespiegelte Beschriftung und Zustaende an einen vorhandenen TextButton
local function _attachSkin(
	button: TextButton,
	kind: string,
	muted: boolean?,
	z: number,
	padText: boolean
): ()
	local skin = _newImage(button, "Knopf_" .. kind .. "_Normal") :: ImageLabel
	skin.ZIndex = z
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.ZIndex = z + 1
	label.TextWrapped = true
	-- Schrift haelt Abstand zum Rahmen des Bildes (mehrzeilige Texte liefen sonst ueber den Rand)
	if padText then
		local labelPad = Instance.new("UIPadding")
		labelPad.PaddingLeft = UDim.new(0, 12)
		labelPad.PaddingRight = UDim.new(0, 12)
		labelPad.PaddingTop = UDim.new(0, 5)
		labelPad.PaddingBottom = UDim.new(0, 7)
		labelPad.Parent = label
	end
	label.Parent = button
	local function sync(property: string): ()
		(label :: any)[property] = (button :: any)[property]
	end
	for _, property in MIRROR do
		sync(property)
		button:GetPropertyChangedSignal(property):Connect(function()
			sync(property)
		end)
	end
	button.TextTransparency = 1
	local limit = button:FindFirstChildOfClass("UITextSizeConstraint")
	if limit then
		limit:Clone().Parent = label
	end

	-- Das Gesperrt-Bild hat links ein Schloss: die Schrift rueckt daneben, sonst liegt sie darauf
	local lockPad = label:FindFirstChildOfClass("UIPadding")
	if not lockPad then
		lockPad = Instance.new("UIPadding")
		lockPad.Parent = label
	end
	local basePadLeft = (lockPad :: UIPadding).PaddingLeft
	local roundKind = kind == "Rund"
		or kind == "Plus"
		or kind == "Minus"
		or kind == "PfeilLinks"
		or kind == "PfeilRechts"
	local function setLockPad(locked: boolean): ()
		-- mehrzeilige Texte brauchen die volle Breite, sonst fehlt die letzte Zeile
		local pad = locked and not roundKind and string.find(button.Text, "\n") == nil
		local target = if pad then UDim.new(0.14, basePadLeft.Offset) else basePadLeft;
		(lockPad :: UIPadding).PaddingLeft = target
	end

	local isMuted = muted == true
	local function show(state: string): ()
		setLockPad(state == "Gesperrt")
		-- fehlender Zustand: beim Normal bleiben (kein Loch)
		local current = button:GetAttribute("SkinKind")
		local art = if typeof(current) == "string" then current else kind
		if not _paint(skin, "Knopf_" .. art .. "_" .. state) then
			_paint(skin, "Knopf_" .. art .. "_Normal")
		end
	end
	local hovering, pressing = false, false
	local flatApplied = false
	local function refresh(): ()
		-- Schloss nur bei echter Sperre; "noch nicht bezahlbar" bleibt ein grauer, normaler Knopf
		-- Schloss nur bei echter Sperre; "noch nicht bezahlbar" wird ein flacher, dunkler Knopf ohne Bild
		local flat = isMuted and button.Interactable
		if flat then
			skin.Visible = false
			button.BackgroundTransparency = 0
			if not button:FindFirstChild("FlatCorner") then
				local corner = Instance.new("UICorner")
				corner.Name = "FlatCorner"
				corner.CornerRadius = UDim.new(0, 10)
				corner.Parent = button
			end
			flatApplied = true
		elseif flatApplied then
			flatApplied = false
			skin.Visible = true
			button.BackgroundTransparency = 1
		end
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
	-- Fenster zeigen Zustaende ueber BackgroundColor3 (Farbe = bereit, Elevated = nicht bereit; bei Reitern: gewaehlt)
	button:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
		local color = button.BackgroundColor3
		if kind == "TabInaktiv" then
			button:SetAttribute(
				"SkinKind",
				if color == UiTheme.COLORS.BG_ELEVATED then "TabInaktiv" else "TabAktiv"
			)
			isMuted = false
		else
			local k = UiKit.kindForColor(color)
			-- ein Knopf mit fester Bildart (zum Beispiel Gold ohne Schloss) behaelt sie bei jeder Farbe
			local forced = button:GetAttribute("ForceSkinKind")
			if k and typeof(forced) == "string" then
				k = forced
			end
			if k then
				button:SetAttribute("SkinKind", k)
				isMuted = false
			else
				isMuted = true
			end
		end
		refresh()
	end)
end

function UiKit.skinButton(
	parent: Instance,
	text: string,
	kind: string,
	muted: boolean?
): TextButton?
	if not UiKit.image("Knopf_" .. kind .. "_Normal") then
		return nil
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
	button.ZIndex = 35
	button.Parent = parent
	_attachSkin(button, kind, muted, 35, true)
	UiTheme.addButtonJuice(button)
	return button
end

-- vorhandener Knopf (zum Beispiel aus UiTheme.createTacticalButton) bekommt das Bild; false = bleibt gezeichnet
function UiKit.skinExisting(button: TextButton, kind: string): boolean
	if not UiKit.image("Knopf_" .. kind .. "_Normal") then
		return false
	end
	button.BackgroundTransparency = 1
	for _, child in button:GetChildren() do
		if child:IsA("UICorner") or child:IsA("UIStroke") or child.Name == "_Lip" then
			child:Destroy()
		end
	end
	_attachSkin(button, kind, false, button.ZIndex + 1, false)
	-- UIPadding (zum Beispiel fuer ein Symbol links) schiebt Kinder nach innen: das Bild gleicht das aus
	local pad = button:FindFirstChildOfClass("UIPadding")
	local skin = button:FindFirstChild("Skin")
	if pad and skin and skin:IsA("ImageLabel") then
		local l, r = pad.PaddingLeft.Offset, pad.PaddingRight.Offset
		local t, b = pad.PaddingTop.Offset, pad.PaddingBottom.Offset
		skin.Position = UDim2.fromOffset(-l, -t)
		skin.Size = UDim2.new(1, l + r, 1, t + b)
	end
	return true
end

-- Groesse der Rand-Kacheln MAP, GEAR, BOOK: am PC 88 x 84, am Handy 72 x 72 (Kinderfinger)
function UiKit.navTileSize(): (number, number)
	return UiTheme.phoneSize(88, 72), UiTheme.phoneSize(84, 72)
end

function UiKit.navTileIconSize(): number
	return UiTheme.phoneSize(40, 32)
end

-- Kachel-Knopf wie im Referenzbild: gemaltes Symbol oben, Wort darunter (nur wenn das Bild da ist).
-- Die Schrift liegt ganz innerhalb der Kachel: unten bleibt Platz fuer den dicken Bildrand.
function UiKit.iconTile(button: TextButton, name: string, iconSize: number): boolean
	local label = button:FindFirstChild("Label")
	if not label or not label:IsA("TextLabel") or not UiKit.image("Icon_" .. name) then
		return false
	end
	if button:FindFirstChild("TileIcon") then
		return true
	end
	local icon = UiKit.icon(button, name, "Gear", iconSize)
	icon.Name = "TileIcon"
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.new(0.5, 0, 0, 6)
	icon.ZIndex = label.ZIndex + 1
	local pad = label:FindFirstChildOfClass("UIPadding")
	if not pad then
		pad = Instance.new("UIPadding")
		pad.Parent = label
	end
	pad.PaddingTop = UDim.new(0, iconSize + 8)
	pad.PaddingBottom = UDim.new(0, 12)
	return true
end

-- Reiter: gewaehlt = Aktiv-Bild der einen Knopfart, sonst Normal-Bild der anderen
function UiKit.setActive(
	button: TextButton,
	activeKind: string,
	idleKind: string,
	active: boolean
): ()
	local skin = button:FindFirstChild("Skin")
	if skin and skin:IsA("ImageLabel") then
		local art = if active then activeKind else idleKind
		button:SetAttribute("SkinKind", art)
		_paint(skin, "Knopf_" .. art .. "_Normal")
	end
end

-- bestehende Flaeche (Box mit Rand) bekommt das Kartenbild; ohne Bild bleibt sie, wie sie ist
function UiKit.skinFrame(frame: GuiObject, name: string): boolean
	local skin = _newImage(frame, name)
	if not skin then
		return false
	end
	skin.ZIndex = 33
	-- das Bild hat einen dicken Rand: es ragt nach aussen, damit der Inhalt seinen Platz behaelt
	skin.Position = UDim2.fromOffset(-6, -6)
	skin.Size = UDim2.new(1, 12, 1, 12)
	frame.BackgroundTransparency = 1
	for _, child in frame:GetChildren() do
		if child:IsA("UICorner") or child:IsA("UIStroke") then
			child:Destroy()
		end
	end
	return true
end

-- Balken: wie skinFrame, aber das Bild wird nur in die Breite gedehnt (Enden bleiben rund).
-- Ohne das zeigt "Fit" bei langen, flachen Balken nur ein kurzes Stueck in der Mitte.
function UiKit.skinBar(frame: GuiObject, name: string): boolean
	if not UiKit.skinFrame(frame, name) then
		return false
	end
	local skin = frame:FindFirstChild("Skin")
	local full = _resolve(name)
	local d = if full then Daten[full] else nil
	if skin and skin:IsA("ImageLabel") and d then
		skin.ScaleType = Enum.ScaleType.Slice
		skin.SliceCenter = Rect.new(d[1] * 0.12, d[2] * 0.2, d[1] * 0.88, d[2] * 0.8)
		skin.SliceScale = 0.4
	end
	return true
end

-- Rahmen, Karte, Slot ------------------------------------------------------------------------------

-- name: Kurzname aus 12_KARTEN_SLOTS, zum Beispiel "Karte_ShopAngebotNormal"
function UiKit.card(parent: Instance, name: string, fallbackColor: Color3): Frame
	local holder = Instance.new("Frame")
	holder.BorderSizePixel = 0
	holder.ZIndex = 34
	holder.Parent = parent
	local skin = _newImage(holder, name)
	if skin then
		holder.BackgroundTransparency = 1
	else
		holder.BackgroundColor3 = fallbackColor
		Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 14)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 3
		stroke.Color = UiTheme.COLORS.OUTLINE
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = holder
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

-- Fenster-Haut -------------------------------------------------------------------------------------

local BAND_FOR = {
	{ UiTheme.COLORS.ACCENT_SUCCESS, "Rahmen_TitelbandGruen" },
	{ UiTheme.COLORS.ACCENT_CYAN, "Rahmen_TitelbandCyan" },
	{ UiTheme.COLORS.ACCENT_MAGENTA, "Rahmen_TitelbandViolett" },
	{ UiTheme.COLORS.ACCENT_DANGER, "Rahmen_TitelbandRot" },
}

local function _bandName(accent: Color3): string
	for _, pair in BAND_FOR do
		if pair[1] == accent then
			return pair[2] :: string
		end
	end
	return "Rahmen_TitelbandAmber"
end

-- Titelband als Bild und Schliessen-Knopf als Bild; fehlt ein Bild, bleibt alles gezeichnet
UiTheme.setShellSkinner(function(_root: Frame, header: Frame, closeBtn: TextButton, accent: Color3)
	if not UiKit.enabled() then
		return
	end
	local band = _newImage(header, _bandName(accent))
	if band then
		band.ZIndex = 32
		header.BackgroundTransparency = 1
		for _, child in header:GetChildren() do
			if child:IsA("Frame") or child:IsA("UICorner") or child:IsA("UIStroke") then
				child:Destroy()
			end
		end
	end
	local normal = UiKit.image("Rahmen_SchliessenNormal")
	local pressed = UiKit.image("Rahmen_SchliessenGedrueckt")
	if not normal then
		return
	end
	local hover = UiKit.image("Rahmen_SchliessenHover") or normal
	local skin = Instance.new("ImageLabel")
	skin.Name = "Skin"
	skin.BackgroundTransparency = 1
	skin.Size = UDim2.fromScale(1, 1)
	skin.Image = normal
	skin.ScaleType = Enum.ScaleType.Fit
	skin.ZIndex = 34
	skin.Parent = closeBtn
	closeBtn.BackgroundTransparency = 1
	for _, child in closeBtn:GetChildren() do
		if child ~= skin and not child:IsA("UIScale") then
			child:Destroy()
		end
	end
	closeBtn.MouseEnter:Connect(function()
		skin.Image = hover
	end)
	closeBtn.MouseLeave:Connect(function()
		skin.Image = normal
	end)
	closeBtn.MouseButton1Down:Connect(function()
		skin.Image = pressed or normal
	end)
	closeBtn.MouseButton1Up:Connect(function()
		skin.Image = hover
	end)
end)

-- nur die haeufigsten Knopf-Bilder vorladen (sonst poppen sie beim ersten Oeffnen auf); der Rest laedt bei Bedarf
task.defer(function()
	if not FeatureFlags.UI_BILDER then
		return
	end
	local list: { string } = {}
	for _, kind in
		{
			"PrimaerGruen",
			"SekundaerCyan",
			"GefahrRot",
			"TabAktiv",
			"TabInaktiv",
			"PremiumViolett",
			"Pille",
		}
	do
		for _, state in { "Normal", "Gedrueckt", "Gesperrt" } do
			local id = _images["UI_Knopf_" .. kind .. "_" .. state]
			if id then
				table.insert(list, id)
			end
		end
	end
	-- Fenster-Haut und Karten: jedes Fenster braucht sie sofort beim Oeffnen
	for name, id in _images do
		for _, prefix in
			{
				"UI_Rahmen_Titelband",
				"UI_Rahmen_Schliessen",
				"UI_Karte_ShopAngebot",
				"UI_Rahmen_Toast",
			}
		do
			if string.sub(name, 1, #prefix) == prefix then
				table.insert(list, id)
				break
			end
		end
	end
	local started = os.clock()
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(list)
	end)
	-- Messwert fuer MESSUNG.md: Anzahl und Dauer des Vorladens
	local player = game:GetService("Players").LocalPlayer
	if player then
		player:SetAttribute("UiPreloadCount", #list)
		player:SetAttribute("UiPreloadMs", math.floor((os.clock() - started) * 1000))
	end
end)

ShopIcons.setImageResolver(function(id: string): string?
	local name = ICON_FOR[id]
	return if name then UiKit.image("Icon_" .. name) else nil
end)

return UiKit
