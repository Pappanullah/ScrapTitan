--!strict

-- O76 P6: gemeinsamer Baukasten der neuen Fenster (dicke Rander, grosse Karten, gruene Knopfe).

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local UiKit = require(script.Parent.Parent:WaitForChild("UiKit"))
local ToyUi = require(script.Parent.Parent:WaitForChild("ToyUi"))
local LanguageController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("LanguageController")
)

local WindowKit = {}

-- Farbe der Spiellogik -> Spielzeug-Ton (gruen = kaufen, rot = schliessen, gold = Belohnung)
local TONE_FOR: { { color: Color3, tone: string } } = {
	{ color = UiTheme.COLORS.ACCENT_SUCCESS, tone = "green" },
	{ color = UiTheme.COLORS.ACCENT_DANGER, tone = "red" },
	{ color = UiTheme.COLORS.ACCENT_GOLD, tone = "gold" },
	{ color = UiTheme.COLORS.ACCENT_AMBER, tone = "orange" },
	{ color = UiTheme.COLORS.ACCENT_CYAN, tone = "cyan" },
	{ color = UiTheme.COLORS.ACCENT_MAGENTA, tone = "violet" },
	{ color = UiTheme.COLORS.BG_ELEVATED, tone = "gray" },
}

local function _toneFor(color: Color3): string
	for _, pair in TONE_FOR do
		if pair.color == color then
			return pair.tone
		end
	end
	return "blue"
end

-- Knopf im Spielzeug-Stil. Die Spiellogik setzt weiter Text und Farbe am Knopf; die Schrift steht in
-- einem eigenen Schild, damit der Verlauf sie nicht einfaerbt.
local function _toyButton(parent: Instance, text: string, color: Color3): TextButton
	local button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.Font = Enum.Font.FredokaOne
	button.Text = text
	button.TextSize = 20
	button.TextColor3 = ToyUi.WHITE
	button.ZIndex = 35
	button.Parent = parent
	local function paint(): ()
		local wanted = button.BackgroundColor3
		if wanted == ToyUi.WHITE then
			return
		end
		local tone = _toneFor(wanted)
		if button:GetAttribute("ToyTone") == tone then
			button.BackgroundColor3 = ToyUi.WHITE
			return
		end
		button:SetAttribute("ToyTone", tone)
		ToyUi.plate(button, tone, { radius = 16, height = 54 })
	end
	button.BackgroundColor3 = color
	paint()
	button:GetPropertyChangedSignal("BackgroundColor3"):Connect(paint)

	local word = ToyUi.label(button, 22)
	word.Position = UDim2.fromOffset(6, 0)
	word.Size = UDim2.new(1, -12, 1, -6)
	word.TextWrapped = true
	ToyUi.fit(word, 22)
	ToyUi.mirror(button, word)
	button:GetPropertyChangedSignal("TextColor3"):Connect(function()
		word.TextColor3 = button.TextColor3
	end)
	UiTheme.addButtonJuice(button)
	return button
end

-- farbiges Kopffeld einer Karte
function WindowKit.head(parent: Instance, color: Color3): Frame
	local head = WindowKit.box(parent, color)
	if ToyUi.on() then
		ToyUi.plate(head, _toneFor(color), { radius = 12, height = 60, outline = 2.5 })
	end
	return head
end

function WindowKit.label(
	parent: Instance,
	text: string,
	size: number,
	y: number,
	height: number
): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(4, y)
	label.Size = UDim2.new(1, -8, 0, height)
	label.Font = Enum.Font.FredokaOne
	label.Text = text
	label.TextSize = size
	label.TextWrapped = true
	label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	label.ZIndex = 35
	label.Parent = parent
	return label
end

-- Karte: Box mit Rand, mit Bild wenn es eines gibt (name: Kurzname aus 12_KARTEN_SLOTS)
function WindowKit.card(parent: Instance, imageName: string): Frame
	if ToyUi.on() then
		local toy = WindowKit.box(parent, ToyUi.TONES.night.mid)
		ToyUi.plate(toy, "night", { radius = 16, height = 140, gloss = false, shade = true })
		toy.BackgroundColor3 = ToyUi.TONES.night.mid
		return toy
	end
	local card = WindowKit.box(parent, UiTheme.COLORS.BG_CARD)
	WindowKit.outline(card)
	UiKit.skinFrame(card, imageName)
	return card
end

-- Schloss als kleines Bild (Icon_16_Schloss); ohne Bild eine gezeichnete Ersatzform. Gleiche Kante breit und hoch.
function WindowKit.lockIcon(parent: Instance, size: number): GuiObject
	if UiKit.image("Icon_16_Schloss") then
		local picture = UiKit.icon(parent, "16_Schloss", "Gear", size)
		picture.Name = "LockIcon"
		return picture
	end
	local holder = Instance.new("Frame")
	holder.Name = "LockIcon"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size, size)
	holder.ZIndex = 36
	holder.Parent = parent
	local shackle = Instance.new("Frame")
	shackle.AnchorPoint = Vector2.new(0.5, 0)
	shackle.Position = UDim2.fromScale(0.5, 0.04)
	shackle.Size = UDim2.fromScale(0.5, 0.56)
	shackle.BackgroundTransparency = 1
	shackle.ZIndex = 36
	shackle.Parent = holder
	Instance.new("UICorner", shackle).CornerRadius = UDim.new(0.5, 0)
	local ring = Instance.new("UIStroke")
	ring.Thickness = math.max(2, size / 9)
	ring.Color = UiTheme.COLORS.TEXT_MAIN
	ring.Parent = shackle
	local body = Instance.new("Frame")
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromScale(0.5, 0.98)
	body.Size = UDim2.fromScale(0.84, 0.54)
	body.BackgroundColor3 = UiTheme.COLORS.ACCENT_GOLD
	body.BorderSizePixel = 0
	body.ZIndex = 37
	body.Parent = holder
	Instance.new("UICorner", body).CornerRadius = UDim.new(0.2, 0)
	local edge = Instance.new("UIStroke")
	edge.Thickness = math.max(1.5, size / 14)
	edge.Color = UiTheme.COLORS.OUTLINE
	edge.Parent = body
	return holder
end

function WindowKit.outline(target: GuiObject): ()
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = if ToyUi.on() then ToyUi.INK else UiTheme.COLORS.OUTLINE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

function WindowKit.box(parent: Instance, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.ZIndex = 34
	frame.Parent = parent
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
	return frame
end

-- kindOverride: feste Bildart statt der Art, die zur Farbe gehoert (Gold waere sonst "Entsperren" mit Schloss)
function WindowKit.button(
	parent: Instance,
	text: string,
	color: Color3,
	kindOverride: string?
): TextButton
	if ToyUi.on() then
		return _toyButton(parent, text, color)
	end
	-- Phase E: mit Bildern, wenn UI_BILDER an ist und es fuer diese Farbe ein Bild gibt
	local muted = color == UiTheme.COLORS.BG_ELEVATED
	local kind = if not UiKit.enabled()
		then nil
		elseif muted then "PrimaerGruen"
		elseif kindOverride then kindOverride
		else UiKit.kindForColor(color)
	if kind then
		local skinned = UiKit.skinButton(parent, text, kind, muted)
		if skinned then
			if kindOverride then
				skinned:SetAttribute("ForceSkinKind", kindOverride)
			end
			return skinned
		end
	end
	local button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.BackgroundColor3 = color
	button.Font = Enum.Font.FredokaOne
	button.Text = text
	button.TextSize = 20
	button.TextWrapped = true
	button.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	button.TextStrokeTransparency = 0.2
	button.ClipsDescendants = true
	button.ZIndex = 35
	button.Parent = parent
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 14)
	WindowKit.outline(button)
	UiTheme.addButtonJuice(button)
	return button
end

-- Was man nicht druecken kann, ist kein Knopf: ohne Flaeche und Rand, nur Schrift.
function WindowKit.setClickable(button: TextButton, on: boolean, flatColor: Color3?): ()
	button.Interactable = on
	local skin = button:FindFirstChild("Skin")
	if skin and skin:IsA("ImageLabel") then
		-- Bildknopf: ohne Klick nur Schrift, kein Bild
		skin.Visible = on
		local label = button:FindFirstChild("Label")
		if label and label:IsA("TextLabel") then
			label.TextStrokeTransparency = if on then button.TextStrokeTransparency else 1
		end
	end
	-- Bildknopf bleibt durchsichtig (sonst schauen die Ecken der Farbflaeche hinter dem Bild hervor)
	button.BackgroundTransparency = if on and not skin then 0 else 1
	button.TextColor3 = if on
		then UiTheme.COLORS.TEXT_MAIN
		else flatColor or UiTheme.COLORS.TEXT_DIM
	for _, part in button:GetDescendants() do
		if part:IsA("UIStroke") and part.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then
			part.Enabled = on
		elseif part:IsA("Frame") then
			part.Visible = on
		end
	end
end

-- Unten an einer Liste: Marke mit gezeichnetem Pfeil, solange noch etwas folgt.
-- Erst nach Position und Groesse der Liste aufrufen.
function WindowKit.scrollHint(list: ScrollingFrame): ()
	local hint = WindowKit.box(list.Parent :: Instance, UiTheme.COLORS.ACCENT_AMBER)
	hint.Name = "ScrollHint"
	hint.AnchorPoint = Vector2.new(0.5, 1)
	hint.Position = UDim2.new(
		list.Position.X.Scale + list.Size.X.Scale / 2,
		list.Position.X.Offset + list.Size.X.Offset / 2,
		list.Position.Y.Scale + list.Size.Y.Scale,
		list.Position.Y.Offset + list.Size.Y.Offset
	)
	hint.Size = UDim2.fromOffset(72, 22)
	hint.ZIndex = 39
	WindowKit.outline(hint)
	for _, side in { -1, 1 } do
		local bar = WindowKit.box(hint, UiTheme.COLORS.TEXT_MAIN)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.new(0.5, side * 6, 0.5, 0)
		bar.Size = UDim2.fromOffset(18, 5)
		bar.Rotation = -side * 35
		bar.ZIndex = 40
	end
	local function update(): ()
		local rest = list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y - list.CanvasPosition.Y
		hint.Visible = list.Visible and rest > 8
	end
	for _, name in { "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize", "Visible" } do
		list:GetPropertyChangedSignal(name):Connect(update)
	end
	update()
end

-- Eine Einstellungszeile: Name links, Bedienung rechts.
function WindowKit.row(parent: Instance, title: string): Frame
	local row = WindowKit.box(parent, Color3.fromRGB(24, 62, 120))
	row.Name = "Row"
	if ToyUi.on() then
		ToyUi.plate(row, "night", { radius = 14, height = 44, gloss = false, shade = true })
		row.BackgroundColor3 = ToyUi.TONES.night.mid
	else
		WindowKit.outline(row)
	end
	local label = WindowKit.label(row, title, 20, 0, 0)
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, -150, 1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextStrokeTransparency = 0.3
	return row
end

-- Schiebeschalter: gruen AN, pink AUS. Die ganze Zeile ist die Trefferflaeche.
function WindowKit.toggle(row: Frame, read: () -> boolean, flip: () -> ()): () -> ()
	local track = WindowKit.box(row, Color3.new(1, 1, 1))
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.new(1, -10, 0.5, 0)
	track.Size = UDim2.fromOffset(96, 40)
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	WindowKit.outline(track)

	local state = WindowKit.label(track, "", 18, 0, 40)
	state.TextStrokeTransparency = 0.2

	local knob = WindowKit.box(track, Color3.new(1, 1, 1))
	knob.Size = UDim2.fromOffset(32, 32)
	knob.ZIndex = 36
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	WindowKit.outline(knob)

	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = 38
	hit.Parent = row

	local function paint(animate: boolean?): ()
		local on = read()
		track.BackgroundColor3 = if on
			then UiTheme.COLORS.ACCENT_SUCCESS
			else Color3.fromRGB(255, 92, 140)
		state.Text = if on then "AN" else "AUS"
		state.TextXAlignment = if on then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
		state.Position = UDim2.fromOffset(if on then 12 else -4, 0)
		local goal = UDim2.fromOffset(if on then 60 else 4, 4)
		if animate then
			TweenService
				:Create(knob, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Position = goal })
				:Play()
		else
			knob.Position = goal
		end
	end
	hit.Activated:Connect(function()
		flip()
		paint(true)
	end)
	paint()
	return function()
		paint()
	end
end

-- Regler 0 bis 100 %. Gemeldet wird beim Ziehen, gespeichert erst beim Loslassen.
function WindowKit.slider(
	row: Frame,
	read: () -> number,
	change: (value: number, done: boolean) -> ()
): () -> ()
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AnchorPoint = Vector2.new(1, 0.5)
	hit.Position = UDim2.new(1, -62, 0.5, 0)
	hit.Size = UDim2.new(0, 110, 1, 0)
	hit.ZIndex = 38
	hit.Parent = row

	local track = WindowKit.box(hit, Color3.fromRGB(12, 30, 64))
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.fromScale(0, 0.5)
	track.Size = UDim2.new(1, 0, 0, 16)
	WindowKit.outline(track)

	local fill = WindowKit.box(track, UiTheme.COLORS.ACCENT_SUCCESS)
	fill.ZIndex = 35

	local knob = WindowKit.box(track, Color3.new(1, 1, 1))
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(30, 30)
	knob.ZIndex = 36
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	WindowKit.outline(knob)

	local percent = WindowKit.label(row, "", 17, 0, 0)
	percent.AnchorPoint = Vector2.new(1, 0)
	percent.Position = UDim2.new(1, -2, 0, 0)
	percent.Size = UDim2.new(0, 48, 1, 0)

	local value = read()
	local function paint(): ()
		fill.Size = UDim2.fromScale(value, 1)
		knob.Position = UDim2.fromScale(value, 0.5)
		percent.Text = string.format("%d%%", math.floor(value * 100 + 0.5))
	end

	local dragging: InputObject? = nil
	local function follow(x: number): ()
		value = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		value = math.floor(value * 20 + 0.5) / 20
		paint()
		change(value, false)
	end
	hit.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = input
			follow(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		local active = dragging
		if not active then
			return
		end
		if
			input == active
			or (
				active.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
			)
		then
			follow(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if dragging and input.UserInputType == dragging.UserInputType then
			dragging = nil
			change(value, true)
		end
	end)

	paint()
	return function()
		value = read()
		paint()
	end
end

-- Preisknopf: gruen wenn bezahlbar, sonst bleibt er farbig und der Balken zeigt wie weit man ist.
-- grosse Preise kurz: 20 Tsd. statt 20000 (aufgerundet, damit nie zu wenig dasteht)
-- down: fuer das eigene Geld abrunden wie oben links im HUD (nie mehr anzeigen, als man hat);
-- Preise werden aufgerundet
function WindowKit.money(value: number, down: boolean?): string
	local english = LanguageController.current() == "en"
	local round = if down then math.floor else math.ceil
	local unit, suffix = 1, ""
	if value >= 1e12 then
		unit, suffix = 1e12, if english then "T" else " Bio."
	elseif value >= 1e9 then
		unit, suffix = 1e9, if english then "B" else " Mrd."
	elseif value >= 1e6 then
		unit, suffix = 1e6, if english then "M" else " Mio."
	elseif value >= 1e4 then
		unit, suffix = 1e3, if english then "K" else " Tsd."
	else
		-- Tausender trennen: 1.500 (deutsch) bzw. 1,500 (englisch)
		local whole = round(value)
		if whole >= 1000 then
			local mark = if english then "," else "."
			return string.format("%d%s%03d", whole // 1000, mark, whole % 1000)
		end
		return tostring(whole)
	end
	-- 999.999 soll 1 Mio. heissen, nicht 1000 Tsd.
	if unit < 1e12 and round(value / unit * 10) / 10 >= 1000 then
		unit = unit * 1000
		suffix = if unit == 1e6
			then (if english then "M" else " Mio.")
			elseif unit == 1e9 then (if english then "B" else " Mrd.")
			else (if english then "T" else " Bio.")
	end
	local text = string.format("%.1f", round(value / unit * 10) / 10)
	text = string.gsub(text, "%.0$", "")
	return (if english then text else (string.gsub(text, "%.", ","))) .. suffix
end

function WindowKit.priceButton(parent: Instance): (TextButton, (cash: number, cost: number) -> ())
	local button = WindowKit.button(parent, "", UiTheme.COLORS.ACCENT_SUCCESS)

	-- Fortschritt als schmaler Streifen unten im Knopf (ein breiter gruener Block ueber dem Knopfbild sah kaputt aus)
	local track = Instance.new("Frame")
	track.BackgroundTransparency = 1
	track.Position = UDim2.new(0, 12, 1, -13)
	track.Size = UDim2.new(1, -24, 0, 6)
	track.ZIndex = 36
	track.Parent = button
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	fill.ZIndex = 36
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)

	local price = WindowKit.label(button, "", 22, 0, 0)
	price.Size = UDim2.new(1, -8, 1, 0)
	price.TextStrokeTransparency = 0.2
	price.ZIndex = 37
	local coin: GuiObject? = nil
	if ToyUi.on() then
		ToyUi.ink(price, 2.5)
		price.TextStrokeTransparency = 1
		price.TextWrapped = false
		ToyUi.fit(price, 24)
		coin = ToyUi.icon(button, "muenze", 34);
		(coin :: GuiObject).Position = UDim2.new(0, 22, 0.5, -3)
		-- dunkle Schiene, damit der goldene Stand auch bei wenigen Prozent als Balken zu lesen ist
		track.BackgroundTransparency = 0
		track.BackgroundColor3 = ToyUi.INK
		track.Position = UDim2.new(0, 12, 1, -17)
		track.Size = UDim2.new(1, -24, 0, 8)
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
		fill.BackgroundColor3 = ToyUi.GOLD_TEXT
	end

	return button,
		function(cash: number, cost: number): ()
			local enough = cash >= cost
			button.BackgroundColor3 = if enough
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
			fill.Visible = not enough
			if coin then
				-- zu wenig: "noch $..." braucht die ganze Breite, darunter der Balken
				coin.Visible = enough
				track.Visible = not enough
				price.Position = if enough
					then UDim2.fromOffset(36, -3)
					else UDim2.fromOffset(6, -8)
				price.Size = if enough then UDim2.new(1, -42, 1, 0) else UDim2.new(1, -12, 1, 0)
			end
			fill.Size = UDim2.fromScale(math.clamp(cash / math.max(1, cost), 0, 1), 1)
			price.Text = if enough
				then "$" .. WindowKit.money(cost)
				else "noch $" .. WindowKit.money(cost - cash)
		end
end

-- Zeigt genau eine Seite und hebt ihren Reiter hervor. Gibt zurueck, womit man die Seite waehlt.
function WindowKit.tabs(
	body: Frame,
	names: { string },
	accent: Color3,
	onSelect: (index: number) -> ()
): (index: number) -> ()
	local buttons: { TextButton } = {}
	local toy = ToyUi.on()
	local resting = if toy then ToyUi.TONES.blue.mid else UiTheme.COLORS.BG_ELEVATED
	if toy then
		accent = UiTheme.COLORS.ACCENT_GOLD
	end
	local function choose(index: number): ()
		for i, button in ipairs(buttons) do
			button.BackgroundColor3 = if i == index then accent else resting
			UiKit.setActive(button, "TabAktiv", "TabInaktiv", i == index)
		end
		onSelect(index)
	end
	for i, name in ipairs(names) do
		local button = if toy
			then WindowKit.button(body, name, resting)
			else UiKit.skinButton(body, name, "TabInaktiv") or WindowKit.button(
				body,
				name,
				UiTheme.COLORS.BG_ELEVATED
			)
		button.Name = "Tab" .. tostring(i)
		-- am Handy wird verkleinert: 16 hier sind dort noch gut 8 Pixel Abstand
		button.Position = UDim2.new((i - 1) / #names, 8, 0, 0)
		button.Size = UDim2.new(1 / #names, -16, 0, if toy then 58 else 54)
		button.Activated:Connect(function()
			choose(i)
		end)
		buttons[i] = button
	end
	return choose
end

-- Erst beim zweiten Druck (innerhalb von 3 s) passiert es: fuer Dinge, die man nicht zurueckholen kann.
function WindowKit.confirmClick(button: TextButton, action: () -> ()): ()
	local armed = 0
	button.Activated:Connect(function()
		if armed > os.clock() then
			armed = 0
			action()
			return
		end
		armed = os.clock() + 3
		local text = button.Text
		button.Text = "Sicher? Nochmal"
		task.delay(3, function()
			if armed <= os.clock() + 0.1 and armed ~= 0 then
				button.Text = text
			end
		end)
	end)
end

return WindowKit
