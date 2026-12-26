--!strict

-- Studs-Stil Welle 1: die hochgeladenen HUD-Teile als Haut auf bestehende Flaechen.
-- Fehlt ein Bild oder ist FeatureFlags.UI_BILDER aus, geben alle Funktionen nil/false zurueck und der
-- Aufrufer behaelt seine gezeichnete Version. Keine Tweens, keine Schleifen: Low-VFX-sicher.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config")
local FeatureFlags = require(Config:WaitForChild("FeatureFlags"))
local AsphaltPbrAssets = require(Config:WaitForChild("AsphaltPbrAssets"))

local StudsUi = {}

local _ids: { [string]: string } = AsphaltPbrAssets.StudsUi

-- Bildmasse in Bildpunkten; l = Eckbreite links/rechts, t = Eckhoehe oben/unten (ohne l: nur strecken)
local PARTS: { [string]: { w: number, h: number, l: number?, t: number?, r: number?, b: number? } } =
	{
		hud_pill_waehrung = { w = 1053, h = 353 },
		hud_pill_zeit = { w = 1086, h = 412, l = 215, t = 130 },
		hud_knopf_eckig = { w = 798, h = 788, l = 240, t = 250 },
		leiste_01 = { w = 708, h = 88, l = 44, t = 30 },
		leiste_02 = { w = 708, h = 90, l = 44, t = 30 },
		leiste_03 = { w = 708, h = 88, l = 44, t = 30 },
		leiste_04 = { w = 708, h = 89, l = 44, t = 30 },
		leiste_09 = { w = 707, h = 121, l = 44, t = 40 },
		leiste_10 = { w = 708, h = 122, l = 44, t = 40 },
		-- Symbole (nur Fit, keine Ecken) und Slots: Masse der hochgeladenen Bilder
		sym_menue_01 = { w = 532, h = 481 },
		sym_menue_02 = { w = 580, h = 483 },
		sym_menue_03 = { w = 416, h = 559 },
		sym_menue_04 = { w = 540, h = 468 },
		sym_menue_05 = { w = 517, h = 519 },
		sym_menue_06 = { w = 594, h = 450 },
		sym_menue_07 = { w = 492, h = 543 },
		sym_menue_08 = { w = 495, h = 565 },
		sym_wk_01 = { w = 458, h = 434 },
		sym_wk_02 = { w = 436, h = 434 },
		sym_wk_03 = { w = 308, h = 457 },
		sym_wk_05 = { w = 448, h = 443 },
		sym_wk_08 = { w = 382, h = 436 },
		sym_skill_01 = { w = 247, h = 245 },
		sym_skill_03 = { w = 246, h = 245 },
		sym_skill_05 = { w = 246, h = 244 },
		sym_selten_01 = { w = 330, h = 331 },
		slot_02 = { w = 345, h = 336 },
		slot_03 = { w = 347, h = 331 },
		slot_04 = { w = 349, h = 339 },
		slot_05 = { w = 348, h = 338 },
		-- noch nicht hochgeladen (Kennung fehlt, deshalb has() = false): gewoehnlich und Geheim
		slot_01 = { w = 341, h = 333 },
		slot_06 = { w = 342, h = 340 },
		-- Shop (Welle 2): Fenster mit Titelband oben (Einsatzflaeche x 36 bis 489, y 58 bis 344), Karte nur strecken
		fenster_01 = { w = 524, h = 380, l = 36, t = 58, r = 34, b = 35 },
		xknopf_01 = { w = 433, h = 432 },
		tab_01 = { w = 505, h = 206, l = 60, t = 60 },
		tab_04 = { w = 505, h = 207, l = 60, t = 60 },
		karte_01 = { w = 372, h = 527 },
		knopf_01 = { w = 298, h = 118, l = 40, t = 40 },
		-- Listenzeilen: links Ring fuer das Symbol (bis x 150), rechts Kapsel fuer den Knopf (letzte 240 px), dazwischen Kanal
		zeile_01 = { w = 1634, h = 175, l = 150, t = 30, r = 240, b = 30 },
		zeile_02 = { w = 1634, h = 175, l = 150, t = 30, r = 240, b = 30 },
		zeile_03 = { w = 1635, h = 176, l = 150, t = 30, r = 240, b = 30 },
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
		label.SliceCenter =
			Rect.new(part.l, part.t, part.w - (part.r or part.l), part.h - (part.b or part.t))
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

-- ZIndex der Haut: im Sibling-Modus 0 (Kinder ab 1 liegen darueber); im Global-Modus (z. B. GearGui) gilt die
-- Zahl bildschirmweit, dort bekommt die Haut den ZIndex der Flaeche selbst (Kind liegt ueber dem Elternteil)
local function _skinZ(frame: GuiObject): number
	local gui = frame:FindFirstAncestorOfClass("ScreenGui")
	if gui and gui.ZIndexBehavior == Enum.ZIndexBehavior.Global then
		return frame.ZIndex
	end
	return 0
end

-- Haut hinter den Inhalt einer bestehenden Flaeche; height = Zielhoehe in Pixeln
function StudsUi.skin(frame: GuiObject, key: string, height: number): ImageLabel?
	if not StudsUi.has(key) then
		return nil
	end
	local skin = Instance.new("ImageLabel")
	skin.Name = "StudsSkin"
	skin.Size = UDim2.fromScale(1, 1)
	skin.ZIndex = _skinZ(frame) -- Kinder liegen darueber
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

-- Symbol als eigenes Bild in einen Halter legen (Fit, Seitenverhaeltnis bleibt); false = Aufrufer zeichnet selbst
function StudsUi.icon(holder: GuiObject, key: string): boolean
	if not StudsUi.has(key) then
		return false
	end
	local image = Instance.new("ImageLabel")
	image.Name = "StudsIcon"
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.Size = UDim2.fromScale(1, 1)
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.Image = _ids[key]
	image.ScaleType = Enum.ScaleType.Fit
	image.ZIndex = holder.ZIndex + 2
	image.Parent = holder
	return true
end

-- Gezeichnetes Kachel-Symbol (TileIcon aus UiKit.iconTile) gegen das eigene Bild tauschen; Platz bleibt gleich
function StudsUi.swapTileIcon(button: GuiObject, key: string): boolean
	local old = button:FindFirstChild("TileIcon")
	if not old or not old:IsA("GuiObject") or not StudsUi.has(key) then
		return false
	end
	local image = Instance.new("ImageLabel")
	image.Name = "TileIcon"
	image.AnchorPoint = old.AnchorPoint
	image.Position = old.Position
	image.Size = old.Size
	image.ZIndex = old.ZIndex
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.Image = _ids[key]
	image.ScaleType = Enum.ScaleType.Fit
	old:Destroy()
	image.Parent = button
	return true
end

-- Bilder und Zierteile von einer bestehenden Flaeche entfernen, bevor die eigene Haut aufgelegt wird
function StudsUi.strip(frame: GuiObject): ()
	for _, child in frame:GetChildren() do
		if child:IsA("ImageLabel") or child.Name == "_Lip" then
			child:Destroy()
		end
	end
end

-- Fenster-Huelle (UiTheme.createModalShell) im Studs-Stil: Rahmen mit Titelband, roter X-Knopf, dunkle Schrift
-- im hellen Band. Das Fenster waechst um den dickeren Rahmen, der Inhalt rueckt nach innen.
function StudsUi.skinWindow(
	root: Frame,
	header: Frame,
	title: TextLabel,
	closeBtn: TextButton,
	body: Frame,
	ink: Color3,
	extraHeight: number?
): boolean
	if not (StudsUi.has("fenster_01") and StudsUi.has("xknopf_01")) then
		return false
	end
	for _, child in root:GetChildren() do
		if child ~= header and child ~= body and not child:IsA("UIScale") then
			child:Destroy()
		end
	end
	if not StudsUi.skin(root, "fenster_01", 304) then
		return false
	end
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, 0, 0, 46)
	for _, child in header:GetChildren() do
		if child ~= title and child ~= closeBtn then
			child:Destroy()
		end
	end
	title.TextColor3 = ink
	title.TextStrokeTransparency = 1
	title.Position = UDim2.fromOffset(34, 0)
	title.Size = UDim2.new(1, -112, 1, 0)
	for _, child in title:GetChildren() do
		if child:IsA("UIStroke") then
			child:Destroy()
		end
	end
	for _, child in closeBtn:GetChildren() do
		if not child:IsA("UIScale") then
			child:Destroy()
		end
	end
	closeBtn.Size = UDim2.fromOffset(52, 52)
	closeBtn.Position = UDim2.new(1, -62, 0, -3)
	StudsUi.skin(closeBtn, "xknopf_01", 52)
	body.Position = UDim2.fromOffset(33, 52)
	body.Size = UDim2.new(1, -66, 1, -83)
	root.Size =
		UDim2.fromOffset(root.Size.X.Offset + 42, root.Size.Y.Offset + 11 + (extraHeight or 0))
	return true
end

-- Bild einer bestehenden Haut tauschen (gleiche Masse, z. B. Zeile normal gegen Zeile gewaehlt)
function StudsUi.swapImage(skin: ImageLabel, key: string): ()
	local id = _ids[key]
	if id and StudsUi.has(key) then
		skin.Image = id
	end
end

-- Knopf mit eigenem Text (z. B. "Hinreisen"): gruene Platte als Geschwister dahinter, dunkle Schrift darueber.
-- Gibt die Platte zurueck (Faerbung je Zustand); nil, wenn das Bild fehlt.
function StudsUi.skinTextButton(button: TextButton, ink: Color3, height: number): ImageLabel?
	if not StudsUi.has("knopf_01") then
		return nil
	end
	StudsUi.strip(button)
	local skin = StudsUi.skinBehind(button, "knopf_01", height)
	if not skin then
		return nil
	end
	button.TextColor3 = ink
	button.TextStrokeTransparency = 1
	-- der Kit-Knopf bringt ein eigenes Textfeld samt Kontur mit: dunkle Schrift ohne helle Kontur
	for _, child in button:GetDescendants() do
		if child:IsA("UIStroke") then
			child:Destroy()
		elseif child:IsA("TextLabel") then
			child.TextColor3 = ink
			child.TextStrokeTransparency = 1
		end
	end
	return skin
end

-- Seltenheits-Slot (Stufe 1 gewoehnlich bis 5 mythisch, Stufe 0 = leer: der graue Rahmen, abgedunkelt): quadratischer Halter mit Rahmenbild und einem Innenfeld
-- fuer das Symbol (Rahmen ca. 13 Prozent). Gibt Halter und Innenfeld zurueck; nil, wenn fuer die Stufe kein Bild da ist.
function StudsUi.slot(parent: GuiObject, level: number, size: number): (Frame?, Frame?)
	local key = string.format("slot_%02d", math.max(level, 1))
	if not StudsUi.has(key) then
		return nil, nil
	end
	local holder = Instance.new("Frame")
	holder.Name = "StudsSlot"
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Size = UDim2.fromOffset(size, size)
	holder.ZIndex = 35
	holder.Parent = parent
	local skin = StudsUi.skin(holder, key, size)
	if not skin then
		holder:Destroy()
		return nil, nil
	end
	if level <= 0 then
		skin.ImageColor3 = Color3.fromRGB(95, 100, 118)
	end
	local inner = Instance.new("Frame")
	inner.Name = "Inner"
	inner.BackgroundTransparency = 1
	inner.BorderSizePixel = 0
	inner.Position = UDim2.fromScale(0.17, 0.17)
	inner.Size = UDim2.fromScale(0.66, 0.66)
	inner.ZIndex = 36
	inner.Parent = holder
	return holder, inner
end

-- Reiter: aktiv = orange Platte mit dunkler Schrift, ruhend = braune Platte mit heller Schrift.
-- Gibt eine Funktion zurueck, die den Zustand setzt; nil, wenn ein Bild fehlt.
function StudsUi.skinTab(button: TextButton, ink: Color3, light: Color3): ((active: boolean) -> ())?
	if not (StudsUi.has("tab_01") and StudsUi.has("tab_04")) then
		return nil
	end
	StudsUi.strip(button)
	local skin = StudsUi.skinBehind(button, "tab_04", 54)
	if not skin then
		return nil
	end
	button.TextStrokeTransparency = 1
	return function(active: boolean): ()
		skin.Image = _ids[if active then "tab_01" else "tab_04"]
		button.TextColor3 = if active then ink else light
	end
end

-- Inhalt einer Studs-Karte nach innen ruecken: volle Breiten (Beschriftungen, Knoepfe, Kopfflaechen) verlieren je Seite px,
-- damit nichts auf dem Metallrahmen liegt. Die Haut selbst und schmale Elemente bleiben unberuehrt.
function StudsUi.inset(card: GuiObject, px: number): ()
	for _, child in card:GetChildren() do
		if child:IsA("GuiObject") and child.Name ~= "StudsSkin" and child.Size.X.Scale >= 0.9 then
			child.Position = UDim2.new(
				child.Position.X.Scale,
				child.Position.X.Offset + px,
				child.Position.Y.Scale,
				child.Position.Y.Offset
			)
			child.Size = UDim2.new(
				child.Size.X.Scale,
				child.Size.X.Offset - 2 * px,
				child.Size.Y.Scale,
				child.Size.Y.Offset
			)
		end
	end
end

-- Knopf auf dem goldenen Schild unten in karte_01: durchsichtige Tippflaeche (hit px hoch) mit dunkler Schrift.
-- Zustandsfarben des Fensters (hell, gold, Hintergrund) werden bei jeder Aenderung zurueckgesetzt.
function StudsUi.cardButton(button: TextButton, ink: Color3, hit: number): ()
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.815)
	button.Size = UDim2.new(0.74, 0, 0, hit)
	for _, child in button:GetChildren() do
		if child:IsA("ImageLabel") then
			child:Destroy()
		end
	end
	local busy = false
	local function apply(): ()
		if busy then
			return
		end
		busy = true
		button.BackgroundTransparency = 1
		button.TextColor3 = ink
		button.TextStrokeTransparency = 1
		for _, part in button:GetDescendants() do
			if part:IsA("UIStroke") then
				part.Enabled = false
			elseif part:IsA("TextLabel") then
				part.TextColor3 = ink
				part.TextStrokeTransparency = 1
			end
		end
		busy = false
	end
	apply()
	for _, prop in { "TextColor3", "BackgroundTransparency", "TextStrokeTransparency" } do
		button:GetPropertyChangedSignal(prop):Connect(apply)
	end
end

-- Alle Reiter einer WindowKit.tabs-Reihe (Tab1..TabN im Body) auf einmal; Index -> Umschalter
function StudsUi.skinTabs(
	body: GuiObject,
	count: number,
	ink: Color3,
	light: Color3
): { [number]: (active: boolean) -> () }
	local result: { [number]: (active: boolean) -> () } = {}
	for i = 1, count do
		local tabButton = body:FindFirstChild("Tab" .. tostring(i))
		local setTab = if tabButton and tabButton:IsA("TextButton")
			then StudsUi.skinTab(tabButton, ink, light)
			else nil
		if setTab then
			result[i] = setTab
		end
	end
	return result
end

-- Preis-Knopf: gruene Platte als Haut; die Schrift bekommt die dunkle Farbe. Gibt die Haut zurueck (Faerbung je Zustand).
function StudsUi.skinPrice(button: TextButton, ink: Color3, height: number?): ImageLabel?
	StudsUi.strip(button)
	local skin = StudsUi.skin(button, "knopf_01", height or 44)
	if not skin then
		return nil
	end
	for _, child in button:GetChildren() do
		if child:IsA("TextLabel") then
			child.TextColor3 = ink
			child.TextStrokeTransparency = 1
		end
	end
	return skin
end

-- Kanal der leeren Leisten in Bildpunkten: linker/rechter Rand x, Oberkante y0, Unterkante y1
local CHANNEL: { [string]: { x: number, y0: number, y1: number } } = {
	leiste_01 = { x = 47, y0 = 24, y1 = 61 },
	leiste_03 = { x = 47, y0 = 24, y1 = 61 },
	leiste_09 = { x = 47, y0 = 27, y1 = 92 },
}

-- Leiste mit zugeschnittener Fuellung: host (Frame oder Knopf ohne eigenen Text, feste Hoehe height) zeigt die
-- leere Leiste; clip (bestehende Fuellung, Groesse = Anteil) sitzt in einem Kanal-Rahmen, und die Fuellbilder
-- sind auf die ganze Leiste gedehnt, sodass nur das Innere des Kanals zu sehen ist. Gibt den Kanal zurueck.
function StudsUi.fitBar(
	host: GuiObject,
	clip: GuiObject,
	emptyKey: string,
	fillKeys: { string },
	pick: (Color3) -> string,
	height: number
): Frame?
	local ch = CHANNEL[emptyKey]
	local part = PARTS[emptyKey]
	if not ch or not part or not StudsUi.has(emptyKey) then
		return nil
	end
	for _, key in fillKeys do
		if not StudsUi.has(key) then
			return nil
		end
	end
	if not StudsUi.skin(host, emptyKey, height) then
		return nil
	end
	local s = height / part.h
	local channel = Instance.new("Frame")
	channel.Name = "StudsChannel"
	channel.BackgroundTransparency = 1
	channel.BorderSizePixel = 0
	channel.Position = UDim2.fromOffset(ch.x * s, ch.y0 * s)
	channel.Size = UDim2.new(1, -2 * ch.x * s, 0, (ch.y1 - ch.y0) * s)
	channel.ZIndex = 1
	channel.Parent = host
	_clean(clip)
	clip.ClipsDescendants = true
	clip.Parent = channel
	local images: { [string]: ImageLabel } = {}
	for _, key in fillKeys do
		local image = Instance.new("ImageLabel")
		image.Name = "Fill_" .. key
		image.ZIndex = 1
		image.Visible = false
		_paint(image, key, height)
		image.Position = UDim2.fromOffset(-ch.x * s, -ch.y0 * s)
		image.Parent = clip
		images[key] = image
	end
	local function size(): ()
		-- AbsoluteSize ist mit dem UIScale des Bildschirms vergroessert: Einheit aus der festen Hoehe zurueckrechnen
		local unit = host.AbsoluteSize.Y / height
		if unit <= 0 then
			return
		end
		for _, image in images do
			image.Size = UDim2.fromOffset(host.AbsoluteSize.X / unit, height)
		end
	end
	local function show(): ()
		local wanted = pick(clip.BackgroundColor3)
		for key, image in images do
			image.Visible = key == wanted
		end
	end
	host:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	clip:GetPropertyChangedSignal("BackgroundColor3"):Connect(show)
	size()
	show()
	return channel
end

-- Titan-Leiste oben Mitte: Bild leiste_09 als Rahmen, Fuellung rot (Kern offen: cyan), Schrift im Kanal.
-- barBg (alter Kanal) wird versteckt, titanBarFill zieht in den neuen Kanal um. Gibt false zurueck, wenn ein Bild fehlt.
function StudsUi.titanBar(
	host: GuiObject,
	label: TextLabel,
	barBg: GuiObject,
	clip: GuiObject,
	badge: GuiObject?,
	cyan: Color3
): boolean
	local height = host.Size.Y.Offset
	local channel = StudsUi.fitBar(
		host,
		clip,
		"leiste_09",
		{ "leiste_10", "leiste_04" },
		function(color: Color3): string
			return if color == cyan then "leiste_04" else "leiste_10"
		end,
		height
	)
	if not channel then
		return false
	end
	barBg.Visible = false
	local middle = 0.5 * (CHANNEL.leiste_09.y0 + CHANNEL.leiste_09.y1) * height / PARTS.leiste_09.h
	label.ZIndex = 5
	label.Position = UDim2.fromOffset(8, math.floor(middle - label.Size.Y.Offset / 2))
	if badge then
		badge.Position = UDim2.new(1, -100, 0, math.floor(middle - badge.Size.Y.Offset / 2))
	end
	return true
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

-- Bilder vorladen, damit eine Fuellung nicht erst nach dem ersten Bild erscheint
if FeatureFlags.UI_BILDER then
	task.spawn(function()
		local list: { string } = {}
		for _, id in _ids do
			table.insert(list, id)
		end
		pcall(function()
			ContentProvider:PreloadAsync(list)
		end)
	end)
end

return StudsUi
