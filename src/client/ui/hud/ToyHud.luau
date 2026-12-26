--!strict

-- HUD im Spielzeug-Stil. Die Spiellogik bleibt, wo sie ist: hier werden nur die fertigen Elemente
-- umgezogen und angezogen. Am Handy stehen SHOP, MEHR, Karte, Gear und Buch in EINER Reihe unter
-- der Tasche, damit links weniger Welt verdeckt ist und nichts den Lauf-Stick beruehrt.

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local ToyUi = require(script.Parent.Parent:WaitForChild("ToyUi"))
local StudsUi = require(script.Parent.Parent:WaitForChild("StudsUi"))

local ToyHud = {}

-- Handy: Feld je Knopf in der Reihe
local TILE = 58
local GAP = 4
local ROW_Y = 148

local function _touch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function _rowX(order: number): number
	return 10 + order * (TILE + GAP)
end

-- Geld-Pille mit Muenze, darunter die Tasche mit Rucksack
function ToyHud.moneyCard(
	card: Frame,
	money: TextLabel,
	bar: Frame,
	fill: Frame,
	bagText: TextLabel
): ()
	local touch = _touch()
	local width = if touch then 164 else 240
	local height = if touch then 44 else 60
	local barHeight = if touch then 24 else 30
	for _, name in { "CoinIcon", "BagIcon" } do
		local old = card:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	ToyUi.clear(card)
	card.Size = UDim2.fromOffset(width, height)
	card.BackgroundTransparency = 1

	local pill = Instance.new("Frame")
	pill.Name = "ToyPill"
	pill.Position = UDim2.fromOffset(height / 2, 3)
	pill.Size = UDim2.fromOffset(width - height / 2, height - 6)
	pill.ZIndex = 1
	pill.Parent = card
	ToyUi.plate(pill, "night", { radius = math.floor((height - 6) / 2) })

	local coin = ToyUi.icon(card, "muenze", height + 8)
	coin.Name = "ToyCoin"
	coin.AnchorPoint = Vector2.new(0, 0.5)
	coin.Position = UDim2.new(0, -2, 0.5, 0)
	coin.ZIndex = 6

	money.AnchorPoint = Vector2.new(0, 0.5)
	money.Position = UDim2.new(0, height + 10, 0.5, -1)
	money.Size = UDim2.new(1, -height - 18, 0, height - 14)
	money.TextXAlignment = Enum.TextXAlignment.Center
	money.TextColor3 = ToyUi.GOLD_TEXT
	money.ZIndex = 6
	ToyUi.ink(money, 2.5)
	ToyUi.fit(money, if touch then 26 else 34)

	-- der Balken beginnt erst neben dem Rucksack, sonst verdeckt der die kleine Fuellung
	bar.Position = UDim2.fromOffset(barHeight + 16, height + 6)
	bar.Size = UDim2.fromOffset(width - barHeight - 16, barHeight)
	bar.ZIndex = 2
	ToyUi.bar(bar, fill, "orange", barHeight, true)
	fill.ZIndex = 3

	local pack = ToyUi.icon(card, "rucksack", barHeight + 14)
	pack.Name = "ToyPack"
	pack.AnchorPoint = Vector2.new(0, 0.5)
	pack.Position = UDim2.fromOffset(2, height + 6 + barHeight / 2)
	pack.ZIndex = 8

	bagText.Position = UDim2.fromOffset(4, 0)
	bagText.Size = UDim2.new(1, -8, 1, 0)
	bagText.Font = Enum.Font.FredokaOne
	bagText.TextColor3 = ToyUi.WHITE
	bagText.ZIndex = 6
	bagText.TextTruncate = Enum.TextTruncate.None
	ToyUi.ink(bagText, 2)
	ToyUi.fit(bagText, if touch then 16 else 18)
end

-- am Handy kein "Tasche" davor: der Rucksack steht daneben
function ToyHud.bagPrefix(): string
	return if _touch() then "" else "Tasche "
end

-- SHOP / MEHR: PC breit mit Symbol links, Handy quadratisch mit Symbol oben
function ToyHud.menuButton(button: TextButton, tone: string, icon: string, order: number): ()
	local touch = _touch()
	local width = if touch then TILE else 136
	local height = if touch then TILE else 56
	button.Size = UDim2.fromOffset(width, height)
	button.Position = UDim2.fromOffset(order * (width + if touch then GAP else 10), 0)
	ToyUi.plate(button, tone, { radius = 14 })
	local picture = ToyUi.icon(button, icon, if touch then 34 else 62)
	local word = ToyUi.label(button, if touch then 15 else 24)
	if touch then
		picture.Position = UDim2.new(0.5, 0, 0, 20)
		word.Position = UDim2.new(0, 0, 1, -24)
		word.Size = UDim2.new(1, 0, 0, 18)
	else
		picture.Position = UDim2.new(0, 24, 0.5, -4)
		word.Position = UDim2.fromOffset(52, -2)
		word.Size = UDim2.new(1, -58, 1, 0)
	end
	ToyUi.fit(word, if touch then 15 else 24)
	ToyUi.mirror(button, word, ToyUi.chip(button))
end

function ToyHud.menuRow(row: Frame): ()
	if _touch() then
		row.Position = UDim2.fromOffset(10, ROW_Y)
		row.Size = UDim2.fromOffset(TILE * 2 + GAP, TILE)
	else
		row.Position = UDim2.new(0, 14, 1, -70)
		row.Size = UDim2.fromOffset(282, 56)
	end
end

function ToyHud.hereBubble(here: TextLabel): ()
	here.Position = if _touch()
		then UDim2.fromOffset(_rowX(0) + TILE / 2, ROW_Y + TILE + 42)
		else UDim2.new(0, 82, 1, -78)
	ToyUi.clear(here)
	ToyUi.plate(here, "gold", { radius = 12 })
	local word = ToyUi.label(here, 20)
	ToyUi.mirror(here, word)
end

local TILES: { [string]: { tone: string, icon: string, order: number, key: string? } } = {
	map = { tone = "cyan", icon = "karte", order = 0, key = "M" },
	gear = { tone = "orange", icon = "werkzeugkiste", order = 1, key = "H" },
	book = { tone = "violet", icon = "buch", order = 2 },
}

-- die drei Kacheln am Rand (Karte, Gear, Buch); sie liegen in eigenen Ebenen
function ToyHud.tile(button: TextButton, kind: string): ()
	local spec = TILES[kind]
	local touch = _touch()
	local width = if touch then TILE else 90
	local height = if touch then TILE else 90
	button.AutoButtonColor = false
	button.Size = UDim2.fromOffset(width, height)
	if touch then
		button.AnchorPoint = Vector2.zero
		button.Position = UDim2.fromOffset(_rowX(spec.order + 2), ROW_Y)
	else
		button.AnchorPoint = Vector2.new(0, 0.5)
		button.Position = UDim2.new(0, 14 + spec.order * (width + 8), 0.5, 64)
	end
	ToyUi.plate(button, spec.tone, { radius = 16 })
	local picture = ToyUi.icon(button, spec.icon, if touch then 36 else 58)
	picture.Position = UDim2.new(0.5, 0, 0, if touch then 21 else 33)
	local word = ToyUi.label(button, if touch then 15 else 20)
	word.Position = UDim2.new(0, 2, 1, if touch then -24 else -31)
	word.Size = UDim2.new(1, -4, 0, if touch then 18 else 24)
	ToyUi.fit(word, if touch then 15 else 20)
	ToyUi.mirror(button, word)
	UiTheme.addButtonJuice(button)
	-- am PC steht die Taste dabei
	if spec.key and not touch then
		ToyUi.chip(button)(spec.key)
	end
end

-- Zahnrad oben rechts
function ToyHud.gear(button: TextButton): ()
	local size = if _touch() then 50 else 52
	button.Size = UDim2.fromOffset(size, size)
	button.Position = UDim2.new(1, -size - 12, 0, 10)
	button.Text = ""
	ToyUi.plate(button, "cyan", { round = true, height = size })
	ToyUi.icon(button, "zahnrad", size - 14).Position = UDim2.new(0.5, 0, 0.5, -2)
end

-- grosser runder Schneide-Knopf; die Farbe je Zustand setzt weiter der CutterController
function ToyHud.cutSize(): number
	return if _touch() then 100 else 150
end

function ToyHud.cut(button: TextButton): ()
	local size = ToyHud.cutSize()
	button.Size = UDim2.fromOffset(size, size)
	ToyUi.plate(button, "red", {
		round = true,
		height = size,
		shade = true,
		outline = 4,
		lip = math.floor(size * 0.09),
	})
	local saw = ToyUi.icon(button, "saege", math.floor(size * 0.58))
	saw.Position = UDim2.fromScale(0.5, 0.39)
	local word = ToyUi.label(button, if _touch() then 18 else 22)
	word.Position = UDim2.fromScale(0.06, 0.62)
	word.Size = UDim2.fromScale(0.88, 0.24)
	ToyUi.fit(word, if _touch() then 18 else 22)
	ToyUi.mirror(button, word, ToyUi.chip(button))
	-- am runden Knopf sitzt die Plakette auf dem Rand, nicht in der leeren Ecke
	local chip = button:FindFirstChild("ToyKey")
	if chip and chip:IsA("GuiObject") then
		chip.Position = UDim2.fromScale(0.94, 0.94)
	end
	-- die Saege dreht sich, solange geschnitten wird
	local spin: Tween? = nil
	button.MouseButton1Down:Connect(function()
		if ToyUi.motion() then
			saw.Rotation = 0
			local tween = TweenService:Create(
				saw,
				TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
				{ Rotation = 360 }
			)
			spin = tween
			tween:Play()
		end
	end)
	local function stop(): ()
		if spin then
			spin:Cancel()
			spin = nil
			saw.Rotation = 0
		end
	end
	button.MouseButton1Up:Connect(stop)
	button.MouseLeave:Connect(stop)
end

-- Titan-Leiste oben: Kraken-Plakette links, Name und Zeit, darunter der Lebensbalken
function ToyHud.titanBar(
	host: Frame,
	label: TextLabel,
	barBg: Frame,
	fill: Frame,
	badge: TextLabel,
	cyan: Color3
): ()
	if not ToyUi.on() then
		StudsUi.titanBar(host, label, barBg, fill, badge, cyan)
		return
	end
	local touch = UiTheme.isSmallScreen()
	local height = if touch then 48 else 58
	ToyUi.clear(host)
	-- Breite und Lage setzt weiter das HUD-Layout; es liest die Hoehe aus diesem Attribut
	host:SetAttribute("BarHeight", height)
	host.Size = UDim2.fromOffset(host.Size.X.Offset, height)
	host.BackgroundTransparency = 1

	local plate = Instance.new("Frame")
	plate.Name = "ToyPill"
	plate.Position = UDim2.fromOffset(height / 2, 0)
	plate.Size = UDim2.new(1, -height / 2, 1, 0)
	plate.ZIndex = 1
	plate.Parent = host
	ToyUi.plate(plate, "night", { height = height, radius = 16, gloss = false })

	local medal = Instance.new("Frame")
	medal.Name = "ToyMedal"
	medal.AnchorPoint = Vector2.new(0, 0.5)
	medal.Position = UDim2.fromScale(0, 0.5)
	medal.Size = UDim2.fromOffset(height + 6, height + 6)
	medal.ZIndex = 6
	medal.Parent = host
	ToyUi.plate(medal, "red", { round = true, height = height + 6 })
	ToyUi.icon(medal, "krake", height - 6).Position = UDim2.new(0.5, 0, 0.5, -2)

	local left = height + 14
	label.Position = UDim2.fromOffset(left, 3)
	-- das HUD stellt die Breite bei jedem Wechsel der Stufen-Plakette neu ein: hier zurueckholen
	local want = UDim2.new(1, -left - 24, 0, if touch then 22 else 28)
	local function hold(): ()
		if label.Size ~= want then
			label.Size = want
		end
	end
	label:GetPropertyChangedSignal("Size"):Connect(hold)
	hold()
	label.ZIndex = 7
	label.Font = Enum.Font.FredokaOne
	label.TextStrokeTransparency = 1
	ToyUi.ink(label, 2)
	ToyUi.fit(label, if touch then 18 else 24)

	local barHeight = if touch then 15 else 22
	barBg.Position = UDim2.fromOffset(left, height - barHeight - 7)
	barBg.Size = UDim2.new(1, -left - 12, 0, barHeight)
	barBg.ZIndex = 7
	barBg.Visible = true
	ToyUi.bar(barBg, fill, "red", barHeight, true)
	badge.Position = UDim2.new(1, -90, 1, -4)
end

-- gruener Punkt am SHOP, solange etwas bezahlbar ist
local function _shopDot(pill: GuiObject, show: boolean): ()
	local screen = pill:FindFirstAncestorOfClass("ScreenGui")
	local row = screen and screen:FindFirstChild("StartMenuRow")
	local shop = row and row:FindFirstChild("StartShopBtn")
	if not shop or not shop:IsA("GuiObject") then
		return
	end
	local dot = shop:FindFirstChild("ToyDot") :: Frame?
	if not dot then
		local made = Instance.new("Frame")
		made.Name = "ToyDot"
		made.AnchorPoint = Vector2.new(0.5, 0.5)
		made.Position = UDim2.new(1, -7, 0, 4)
		made.Size = UDim2.fromOffset(18, 18)
		made.ZIndex = shop.ZIndex + 9
		made.Parent = shop
		ToyUi.plate(made, "green", { round = true, height = 18, gloss = false })
		dot = made
	end
	(dot :: Frame).Visible = show
end

-- "Naechstes Ziel" unten mittig; gibt die Bild-Halter je Ziel zurueck
function ToyHud.goal(pill: TextButton, bar: Frame, label: TextLabel, icons: { [string]: Frame }): ()
	local touch = UiTheme.isSmallScreen()
	local width = if touch then 280 else 420
	local height = if touch then 46 else 56
	pill.Size = UDim2.fromOffset(width, height)
	ToyUi.clear(pill)
	ToyUi.plate(pill, "night", { height = height, radius = math.floor(height / 2), gloss = false })

	local track = Instance.new("Frame")
	track.Name = "ToyTrack"
	track.Position = UDim2.fromOffset(height - 6, 7)
	track.Size = UDim2.new(1, -height - 2, 1, -18)
	track.ZIndex = pill.ZIndex + 1
	track.Parent = pill
	bar.Parent = track
	bar.ZIndex = pill.ZIndex + 2
	for _, child in bar:GetChildren() do
		child:Destroy()
	end
	ToyUi.bar(track, bar, "green", height - 18)

	label.Position = UDim2.fromOffset(height - 2, -2)
	label.Size = UDim2.new(1, -height - 10, 1, 0)
	label.ZIndex = pill.ZIndex + 5
	ToyUi.ink(label, 2.5)
	ToyUi.fit(label, if touch then 18 else 24)

	local names: { [string]: string } = {
		["Icon_CutterPower"] = "saege",
		["Icon_CarryCapacity"] = "rucksack",
		["Icon_WalkSpeed"] = "stiefel",
		["Icon_MagnetRadius"] = "magnet",
	}
	for _, holder in icons do
		local name = names[holder.Name]
		if name then
			local size = height + 10
			for _, child in holder:GetChildren() do
				child:Destroy()
			end
			holder.AnchorPoint = Vector2.new(0, 0.5)
			holder.Position = UDim2.new(0, -12, 0.5, 0)
			holder.Size = UDim2.fromOffset(size, size)
			holder.ZIndex = pill.ZIndex + 6
			ToyUi.setIcon(holder, name)
		end
	end
	UiTheme.addButtonJuice(pill)

	-- leistbar (Balken voll): das Symbol huepft, damit der naechste Schritt auffaellt
	local pulses: { { scale: UIScale, tween: Tween } } = {}
	for _, holder in icons do
		local scale = Instance.new("UIScale")
		scale.Parent = holder
		local info =
			TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
		local tween = TweenService:Create(scale, info, { Scale = 1.16 })
		table.insert(pulses, { scale = scale, tween = tween })
	end
	local function pulse(): ()
		local ready = pill.Visible and bar.Size.X.Scale >= 1 and ToyUi.motion()
		for _, entry in pulses do
			if ready then
				entry.tween:Play()
			else
				entry.tween:Cancel()
				entry.scale.Scale = 1
			end
		end
	end
	bar:GetPropertyChangedSignal("Size"):Connect(pulse)
	pill:GetPropertyChangedSignal("Visible"):Connect(pulse)
	pulse()

	local function dot(): ()
		_shopDot(pill, pill:GetAttribute("Affordable") == true)
	end
	pill:GetAttributeChangedSignal("Affordable"):Connect(dot)
	dot()
end

-- Bonus-Uhr oben rechts
function ToyHud.bonus(label: TextLabel): ()
	ToyUi.clear(label)
	label.Size = UDim2.fromOffset(172, 42)
	ToyUi.plate(label, "night", { height = 42, radius = 21, gloss = false })
	local max = if _touch() then 18 else 22
	local word = ToyUi.label(label, max, ToyUi.GOLD_TEXT)
	word.Position = UDim2.fromOffset(34, -1)
	word.Size = UDim2.new(1, -40, 1, 0)
	ToyUi.fit(word, max)
	ToyUi.mirror(label, word)
	local gift = ToyUi.icon(label, "geschenk", 52)
	gift.Position = UDim2.new(0, 10, 0.5, -3)
end

return ToyHud
