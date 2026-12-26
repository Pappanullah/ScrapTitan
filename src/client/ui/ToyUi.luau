--!strict

-- Spielzeug-Stil: Platten, Knoepfe, Balken und Symbole direkt im Spiel gezeichnet (dicke Navy-Kontur,
-- Lippe unten, Verlauf, ein Glanzfleck). Symbole kommen aus dem Atlas (AsphaltPbrAssets.ToyAtlas);
-- solange der nicht hochgeladen ist, zeichnen die bisherigen Symbole. FeatureFlags.TOY_UI = false:
-- alles sieht wieder aus wie vorher.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config")
local FeatureFlags = require(Config:WaitForChild("FeatureFlags"))
local AsphaltPbrAssets = require(Config:WaitForChild("AsphaltPbrAssets"))
local ToySymbols = require(Config:WaitForChild("ToySymbols"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))
local UiKit = require(script.Parent:WaitForChild("UiKit"))
local StudsUi = require(script.Parent:WaitForChild("StudsUi"))
local ShopIcons = require(script.Parent:WaitForChild("hud"):WaitForChild("ShopIcons"))

local ToyUi = {}

ToyUi.INK = Color3.fromRGB(20, 19, 48)
ToyUi.WHITE = Color3.new(1, 1, 1)
ToyUi.GOLD_TEXT = Color3.fromRGB(255, 224, 102)

export type Tone = { light: Color3, mid: Color3, deep: Color3 }

local function _tone(light: string, mid: string, deep: string): Tone
	return table.freeze({
		light = Color3.fromHex(light),
		mid = Color3.fromHex(mid),
		deep = Color3.fromHex(deep),
	})
end

-- gleiche Bedeutung ueberall: gruen = kaufen, rot = schliessen, gold = Belohnung
ToyUi.TONES = table.freeze({
	red = _tone("FF7A68", "E4422E", "8D1F11"),
	orange = _tone("FFB455", "F08A1E", "955007"),
	gold = _tone("FFE066", "F5BE12", "957306"),
	green = _tone("86EC6A", "3FC22E", "1F6E12"),
	cyan = _tone("8FE2FF", "3BB4EA", "1F6488"),
	blue = _tone("5CC2FF", "1B8FE8", "065D94"),
	violet = _tone("D17BFF", "A222DD", "5C0F86"),
	gray = _tone("C3C8DC", "949DBE", "4B506D"),
	night = _tone("7482D6", "5361B2", "2A3174"),
	-- dunkler Kanal unter Fortschrittsbalken
	track = _tone("2C2A55", "34316A", "34316A"),
})

export type PlateOpts = {
	radius: number?,
	outline: number?,
	lip: number?,
	height: number?,
	gloss: boolean?,
	-- true: die Farbe bleibt in BackgroundColor3, der Verlauf schattiert nur (z. B. Schneide-Knopf)
	shade: boolean?,
	round: boolean?,
}

function ToyUi.on(): boolean
	return FeatureFlags.TOY_UI == true
end

-- "Ruhige Bilder" und "Sparmodus" stellen die Bewegung ab
function ToyUi.motion(): boolean
	if UiTheme.isLowGraphics() then
		return false
	end
	local player = Players.LocalPlayer
	return player:GetAttribute("LowVfxMode") ~= true
		and player:GetAttribute("ReducedMotion") ~= true
end

local REMOVE: { [string]: boolean } =
	{ _Lip = true, Skin = true, StudsSkin = true, ToyGloss = true }

-- alte Haut abnehmen; UIScale bleibt (Druck-Bewegung)
function ToyUi.clear(obj: GuiObject): ()
	for _, child in obj:GetChildren() do
		if
			child:IsA("UICorner")
			or child:IsA("UIStroke")
			or child:IsA("UIGradient")
			or child:IsA("UIPadding")
			or REMOVE[child.Name]
		then
			child:Destroy()
		end
	end
end

function ToyUi.outline(obj: GuiObject, thickness: number): ()
	local stroke = Instance.new("UIStroke")
	stroke.Name = "ToyInk"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = ToyUi.INK
	stroke.Thickness = thickness
	stroke.Parent = obj
end

function ToyUi.plate(obj: GuiObject, toneName: string, opts: PlateOpts?): ()
	local o: PlateOpts = opts or {}
	ToyUi.clear(obj)
	local tone: Tone = (ToyUi.TONES :: any)[toneName]
	local height = o.height or obj.Size.Y.Offset
	local lip = o.lip or math.max(3, math.floor(height * 0.1))
	local at = math.clamp(1 - lip / math.max(1, height), 0.6, 0.97)
	obj.BackgroundTransparency = 0
	obj.BorderSizePixel = 0
	local top, mid, deep = tone.light, tone.mid, tone.deep
	if o.shade then
		top, mid, deep = ToyUi.WHITE, Color3.fromRGB(226, 226, 226), Color3.fromRGB(140, 140, 140)
	else
		obj.BackgroundColor3 = ToyUi.WHITE
	end
	local gradient = Instance.new("UIGradient")
	gradient.Name = "ToyShade"
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, top),
		ColorSequenceKeypoint.new(0.55, mid),
		ColorSequenceKeypoint.new(at, mid),
		ColorSequenceKeypoint.new(at + 0.005, deep),
		ColorSequenceKeypoint.new(1, deep),
	})
	gradient.Parent = obj
	local corner = Instance.new("UICorner")
	corner.CornerRadius = if o.round then UDim.new(1, 0) else UDim.new(0, o.radius or 14)
	corner.Parent = obj
	ToyUi.outline(obj, o.outline or 3)
	if o.gloss ~= false and height >= 30 then
		local gloss = Instance.new("Frame")
		gloss.Name = "ToyGloss"
		gloss.AnchorPoint = Vector2.new(0.5, 0)
		gloss.Position = if o.round then UDim2.fromScale(0.5, 0.08) else UDim2.new(0.5, 0, 0, 4)
		gloss.Size = if o.round
			then UDim2.fromScale(0.46, 0.13)
			else UDim2.new(
				1,
				-math.floor(height * 0.5),
				0,
				math.max(4, math.floor(height * 0.15))
			)
		gloss.BackgroundColor3 = ToyUi.WHITE
		gloss.BackgroundTransparency = 0.72
		gloss.BorderSizePixel = 0
		gloss.ZIndex = obj.ZIndex + 1
		gloss.Parent = obj
		Instance.new("UICorner", gloss).CornerRadius = UDim.new(1, 0)
	end
end

-- weisse (oder farbige) Schrift mit Navy-Kontur
function ToyUi.ink(label: GuiObject, thickness: number): ()
	for _, child in label:GetChildren() do
		if child:IsA("UIStroke") then
			child:Destroy()
		end
	end
	local stroke = Instance.new("UIStroke")
	stroke.Name = "ToyTextInk"
	stroke.Color = ToyUi.INK
	stroke.Thickness = thickness
	stroke.Parent = label
end

function ToyUi.label(parent: GuiObject, size: number, color: Color3?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "ToyLabel"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.Text = ""
	label.TextSize = size
	label.TextColor3 = color or ToyUi.WHITE
	label.ZIndex = parent.ZIndex + 5
	ToyUi.ink(label, if size >= 20 then 2.5 else 2)
	label.Parent = parent
	return label
end

-- Text laenger als der Platz: schrumpft, nie unter 14. Die Obergrenze zaehlt in Bildschirm-Pixeln,
-- deshalb waechst sie am grossen Bildschirm mit (sonst bleibt die Schrift im vergroesserten HUD klein)
function ToyUi.fit(label: TextLabel, max: number): ()
	label.TextScaled = true
	for _, child in label:GetChildren() do
		if child:IsA("UITextSizeConstraint") then
			child:Destroy()
		end
	end
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 14
	local camera = workspace.CurrentCamera
	local grow = if camera then math.clamp(camera.ViewportSize.Y / 720, 1, 1.5) else 1
	limit.MaxTextSize = math.floor(max * grow)
	limit.Parent = label
end

-- Die Spiellogik schreibt weiter in source.Text; gezeigt wird die Schrift im label. Ein Tastenhinweis
-- "[B]" am Ende wandert in die kleine Plakette.
function ToyUi.mirror(source: GuiObject, label: TextLabel, onKey: ((string?) -> ())?): ()
	local from = source :: any
	local function sync(): ()
		local text: string = from.Text
		local key = string.match(text, "%[(%u)%]%s*$")
		if key then
			text = (string.gsub(text, "%s*%[%u%]%s*$", ""))
		end
		label.Text = text
		if onKey then
			onKey(key)
		end
	end
	source:GetPropertyChangedSignal("Text"):Connect(sync)
	from.TextTransparency = 1
	from.TextStrokeTransparency = 1
	sync()
end

-- kleine Plakette mit dem Tastenbuchstaben unten rechts (oben sitzt der rote Zaehler)
function ToyUi.chip(parent: GuiObject): (string?) -> ()
	local chip = Instance.new("TextLabel")
	chip.Name = "ToyKey"
	chip.AnchorPoint = Vector2.new(1, 1)
	chip.Position = UDim2.new(1, 7, 1, 8)
	chip.Size = UDim2.fromOffset(24, 24)
	chip.BackgroundColor3 = ToyUi.INK
	chip.BorderSizePixel = 0
	chip.Font = Enum.Font.FredokaOne
	chip.Text = ""
	chip.TextSize = 16
	chip.TextColor3 = ToyUi.WHITE
	chip.Visible = false
	chip.ZIndex = parent.ZIndex + 8
	chip.Parent = parent
	Instance.new("UICorner", chip).CornerRadius = UDim.new(0, 7)
	return function(key: string?): ()
		chip.Text = key or ""
		chip.Visible = key ~= nil
	end
end

local FALLBACK: { [string]: { studs: string?, kit: string?, shop: string? } } = {
	muenze = { kit = "14_Muenze", shop = "Gear" },
	rucksack = { shop = "CarryCapacity" },
	wagen = { studs = "sym_menue_01", shop = "Shop" },
	karte = { studs = "sym_menue_04", kit = "16_Karte" },
	werkzeugkiste = { studs = "sym_menue_02", kit = "18_Ruestung" },
	buch = { studs = "sym_menue_06", kit = "19_IndexBuch" },
	zahnrad = { studs = "sym_menue_05", shop = "Gear" },
	geschenk = { studs = "sym_menue_07", shop = "Daily" },
	saege = { studs = "sym_wk_05", shop = "CutterPower" },
	stiefel = { shop = "WalkSpeed" },
	magnet = { shop = "MagnetRadius" },
	krake = { kit = "18_BossKopfKrake", shop = "Gear" },
}

local function _atlas(name: string): (string?, { sheet: number, x: number, y: number }?)
	local cell = (ToySymbols :: any)[name]
	if not cell then
		return nil, nil
	end
	return (AsphaltPbrAssets.ToyAtlas :: { string })[cell.sheet], cell
end

-- Plus fuer "Mehr": weisses Kreuz mit Navy-Rand, solange der Atlas fehlt
local function _plus(holder: GuiObject, size: number): ()
	for _, layer in { { color = ToyUi.INK, grow = 7 }, { color = ToyUi.WHITE, grow = 0 } } do
		for _, turn in { 0, 90 } do
			local arm = Instance.new("Frame")
			arm.AnchorPoint = Vector2.new(0.5, 0.5)
			arm.Position = UDim2.fromScale(0.5, 0.5)
			local long, thick =
				math.floor(size * 0.72) + layer.grow, math.floor(size * 0.24) + layer.grow
			arm.Size = if turn == 0
				then UDim2.fromOffset(long, thick)
				else UDim2.fromOffset(thick, long)
			arm.BackgroundColor3 = layer.color
			arm.BorderSizePixel = 0
			arm.ZIndex = holder.ZIndex
			arm.Parent = holder
			Instance.new("UICorner", arm).CornerRadius = UDim.new(0, math.floor(size * 0.09))
		end
	end
end

function ToyUi.setIcon(holder: GuiObject, name: string): ()
	holder:ClearAllChildren()
	local size = holder.Size.X.Offset
	local sheet, cell = _atlas(name)
	if sheet and cell then
		local image = Instance.new("ImageLabel")
		image.Name = "ToyImage"
		image.BackgroundTransparency = 1
		image.Size = UDim2.fromScale(1, 1)
		image.Image = sheet
		image.ImageRectOffset = Vector2.new(cell.x, cell.y)
		image.ImageRectSize = Vector2.new(256, 256)
		image.ZIndex = holder.ZIndex
		image.Parent = holder
		return
	end
	if name == "plus" then
		_plus(holder, size)
		return
	end
	local old = FALLBACK[name]
	if not old then
		return
	end
	if old.studs and StudsUi.icon(holder, old.studs) then
		return
	end
	if old.kit and UiKit.image("Icon_" .. old.kit) then
		local picture = UiKit.icon(holder, old.kit, old.shop or "Gear", size)
		picture.ZIndex = holder.ZIndex
		return
	end
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(60, 56)
	box.Parent = holder
	Instance.new("UIScale", box).Scale = size / 58
	ShopIcons.draw(box, old.shop or "Gear", 0)
end

-- true, wenn es fuer den Namen ueberhaupt ein Bild gibt
function ToyUi.hasIcon(name: string): boolean
	return _atlas(name) ~= nil or FALLBACK[name] ~= nil or name == "plus"
end

function ToyUi.icon(parent: GuiObject, name: string, size: number): Frame
	local holder = Instance.new("Frame")
	holder.Name = "ToyIcon"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(size, size)
	holder.ZIndex = parent.ZIndex + 4
	holder.Parent = parent
	ToyUi.setIcon(holder, name)
	return holder
end

-- gezeichneter Pfeil "vorher / nachher" (Pfeil-Zeichen sind im Text verboten): erst der dunkle Rand,
-- dann die weisse Fuellung, Schaft und zwei schraege Striche als Spitze
function ToyUi.arrow(parent: GuiObject, zIndex: number): Frame
	local arrow = Instance.new("Frame")
	arrow.Name = "Arrow"
	arrow.BackgroundTransparency = 1
	arrow.Size = UDim2.fromOffset(20, 18)
	arrow.Parent = parent
	for _, layer in { { color = ToyUi.INK, grow = 5 }, { color = ToyUi.WHITE, grow = 0 } } do
		for _, part in { { 8, 9, 14, 0 }, { 13, 5.5, 11, 40 }, { 13, 12.5, 11, -40 } } do
			local bar = Instance.new("Frame")
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromOffset(part[1], part[2])
			bar.Size = UDim2.fromOffset(part[3] + layer.grow, 4 + layer.grow)
			bar.Rotation = part[4]
			bar.BackgroundColor3 = layer.color
			bar.BorderSizePixel = 0
			bar.ZIndex = zIndex + (if layer.grow > 0 then 5 else 6)
			bar.Parent = arrow
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
		end
	end
	return arrow
end

-- heller Glanzstreifen oben auf einer Fuellung
function ToyUi.shine(fill: GuiObject, height: number): ()
	local shine = Instance.new("Frame")
	shine.Name = "ToyShine"
	shine.AnchorPoint = Vector2.new(0.5, 0)
	shine.Position = UDim2.new(0.5, 0, 0, math.floor(height * 0.14))
	shine.Size = UDim2.new(1, -math.floor(height * 0.6), 0, math.max(3, math.floor(height * 0.22)))
	shine.BackgroundColor3 = ToyUi.WHITE
	shine.BackgroundTransparency = 0.55
	shine.BorderSizePixel = 0
	shine.ZIndex = fill.ZIndex
	shine.Parent = fill
	Instance.new("UICorner", shine).CornerRadius = UDim.new(1, 0)
end

-- Balken: dunkler Kanal mit Kontur, Fuellung mit Verlauf und Streifen. shade: Farbe setzt die Spiellogik.
function ToyUi.bar(
	track: GuiObject,
	fill: GuiObject,
	toneName: string,
	height: number,
	shade: boolean?
): ()
	local radius = math.floor(height / 2)
	ToyUi.plate(
		track,
		"track",
		{ height = height, radius = radius, lip = 0, gloss = false, outline = 2.5 }
	)
	fill.ZIndex = track.ZIndex + 1
	ToyUi.plate(fill, toneName, {
		height = height,
		radius = radius,
		gloss = false,
		outline = 0,
		shade = shade,
	})
	ToyUi.shine(fill, height)
end

-- Konfetti aus der Mitte eines Elements (Kauf, Belohnung)
function ToyUi.burst(parent: GuiObject): ()
	if not ToyUi.motion() then
		return
	end
	local tones = { "gold", "green", "cyan", "red", "violet" }
	for i = 1, 14 do
		local bit = Instance.new("Frame")
		bit.Name = "ToyConfetti"
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		bit.Position = UDim2.fromScale(0.5, 0.45)
		bit.Size = UDim2.fromOffset(13, 9)
		bit.BackgroundColor3 = (ToyUi.TONES :: any)[tones[1 + i % #tones]].mid
		bit.BorderSizePixel = 0
		bit.ZIndex = parent.ZIndex + 20
		bit.Parent = parent
		local angle = i / 14 * math.pi * 2
		local reach = 66 + (i % 3) * 26
		local goal = UDim2.new(0.5, math.cos(angle) * reach, 0.45, math.sin(angle) * reach + 34)
		local tween = TweenService:Create(
			bit,
			TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Position = goal,
				Rotation = if i % 2 == 0 then 220 else -220,
				BackgroundTransparency = 1,
			}
		)
		tween.Completed:Once(function()
			bit:Destroy()
		end)
		tween:Play()
	end
end

-- "nein": kurz wackeln (zu wenig Geld, gesperrt)
function ToyUi.shake(obj: GuiObject): ()
	if not ToyUi.motion() then
		return
	end
	obj.Rotation = -4
	TweenService:Create(
		obj,
		TweenInfo.new(0.35, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
		{ Rotation = 0 }
	):Play()
end

-- kurzes Aufploppen
function ToyUi.pop(obj: GuiObject, from: number?): ()
	if not ToyUi.motion() then
		return
	end
	local scale = obj:FindFirstChild("ToyPop") :: UIScale?
	if not scale then
		local made = Instance.new("UIScale")
		made.Name = "ToyPop"
		made.Parent = obj
		scale = made
	end
	local active = scale :: UIScale
	active.Scale = from or 0.7
	TweenService:Create(active, TweenInfo.new(0.28, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

-- Muenzen fliegen von einem Element zum Geld-Schild (Belohnung im offenen Fenster)
function ToyUi.coinsTo(from: GuiObject, goal: GuiObject): ()
	local source = from:FindFirstAncestorWhichIsA("ScreenGui")
	if not ToyUi.motion() or not source then
		return
	end
	-- eigene Ebene ohne UIScale: so stimmen die Bildschirm-Orte auf jedem Geraet
	local layer = Instance.new("ScreenGui")
	layer.Name = "ToyCoins"
	layer.IgnoreGuiInset = source.IgnoreGuiInset
	layer.DisplayOrder = source.DisplayOrder + 1
	layer.ResetOnSpawn = false
	layer.Parent = source.Parent
	local start = from.AbsolutePosition + from.AbsoluteSize / 2
	local stop = goal.AbsolutePosition + goal.AbsoluteSize / 2
	for i = 1, 8 do
		local coin = Instance.new("Frame")
		coin.BackgroundTransparency = 1
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Position =
			UDim2.fromOffset(start.X + math.random(-40, 40), start.Y + math.random(-18, 18))
		coin.Size = UDim2.fromOffset(34, 34)
		coin.Parent = layer
		ToyUi.icon(coin, "muenze", 34)
		TweenService:Create(
			coin,
			TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, i * 0.035),
			{ Position = UDim2.fromOffset(stop.X, stop.Y), Size = UDim2.fromOffset(22, 22) }
		):Play()
	end
	task.delay(0.75, function()
		layer:Destroy()
		ToyUi.pop(goal, 1.25)
	end)
end

return ToyUi
