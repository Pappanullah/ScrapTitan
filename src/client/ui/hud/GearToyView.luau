--!strict

-- Spielzeug-Stil: die Werkstatt als sechs Karten (Teil, Stufe, vorher und nachher, Zutaten, Kaufen).
-- Nur Anzeige: gekauft wird ueber onUpgrade, geprueft wird auf dem Server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GearConfig = require(Shared:WaitForChild("config"):WaitForChild("GearConfig"))
local ToyUi = require(script.Parent.Parent:WaitForChild("ToyUi"))
local ToyWindow = require(script.Parent.Parent:WaitForChild("ToyWindow"))
local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local FeedbackController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController")
)

local GearToyView = {}

local COLORS = UiTheme.COLORS
local SOFT = Color3.fromRGB(196, 204, 255)

local PIECE_STYLE: { [string]: { tone: string, icon: string } } = {
	blade = { tone = "red", icon = "saege" },
	pack = { tone = "orange", icon = "gurt" },
	boots = { tone = "cyan", icon = "stiefel" },
	helmet = { tone = "blue", icon = "helm" },
	armor = { tone = "violet", icon = "ruestung" },
	charm = { tone = "gold", icon = "klee" },
}

local MATERIAL_ICON: { [string]: string } = {
	gear = "zahnrad",
	sand = "barren",
	moor = "harz",
	boss = "kristall",
}

type Chip = { root: Frame, word: TextLabel }

type Card = {
	root: Frame,
	rarity: TextLabel,
	pips: { Frame },
	now: TextLabel,
	arrow: Frame,
	after: TextLabel,
	gear: Chip,
	material: Chip,
	button: TextButton,
	coin: Frame,
	price: TextLabel,
	level: number?,
	enough: boolean,
}

local function _frame(parent: Instance, x: number, y: number, w: number, h: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromOffset(x, y)
	frame.Size = UDim2.fromOffset(w, h)
	frame.ZIndex = 35
	frame.Parent = parent
	return frame
end

local function _left(
	parent: GuiObject,
	size: number,
	color: Color3,
	x: number,
	y: number
): TextLabel
	local word = ToyUi.label(parent, size, color)
	word.Position = UDim2.fromOffset(x, y)
	word.Size = UDim2.new(1, -(x + 8), 0, size + 6)
	word.TextXAlignment = Enum.TextXAlignment.Left
	return word
end

local function _chip(card: Frame, y: number, materialId: string): Chip
	local root = _frame(card, 9, y, 98, 22)
	-- dunkle Unterlage: Gruen und Rot bleiben so auf jeder Karte lesbar
	root.BackgroundTransparency = 0.25
	root.BackgroundColor3 = ToyUi.INK
	Instance.new("UICorner", root).CornerRadius = UDim.new(1, 0)
	ToyUi.icon(root, MATERIAL_ICON[materialId] or "zahnrad", 25).Position = UDim2.new(0, 12, 0.5, 0)
	local word = _left(root, 16, ToyUi.WHITE, 28, 0)
	word.Size = UDim2.new(1, -28, 1, 0)
	return { root = root, word = word }
end

local function _plate(button: TextButton, tone: string): ()
	if button:GetAttribute("ToyTone") ~= tone then
		button:SetAttribute("ToyTone", tone)
		ToyUi.plate(button, tone, { radius = 14, height = UiTheme.phoneSize(46, 52) })
	end
end

local function _card(
	list: Instance,
	order: number,
	piece: GearConfig.Piece,
	onUpgrade: (pieceId: string) -> ()
): Card
	local style = PIECE_STYLE[piece.id] or { tone = "blue", icon = "stern" }
	local root = _frame(list, 0, 0, 0, 0)
	root.Name = piece.id
	root.LayoutOrder = order
	root.ZIndex = 34
	ToyUi.plate(root, "night", { radius = 16, height = UiTheme.phoneSize(150, 156), gloss = false })

	local tile = _frame(root, 10, 10, 62, 62)
	ToyUi.plate(tile, style.tone, { radius = 14, height = 62, outline = 2.5 })
	ToyUi.icon(tile, style.icon, 56).Position = UDim2.new(0.5, 0, 0.5, -3)

	-- Stufe als fuenf Punkte in der Seltenheitsfarbe
	local pips = {}
	for i = 1, GearConfig.MAX_LEVEL do
		local pip = _frame(root, 10 + (i - 1) * 13, 80, 10, 10)
		pip.BackgroundTransparency = 0
		pip.BackgroundColor3 = ToyUi.INK
		Instance.new("UICorner", pip).CornerRadius = UDim.new(1, 0)
		ToyUi.outline(pip, 2)
		pips[i] = pip
	end

	local title = _left(root, 22, ToyUi.WHITE, 84, 5)
	title.Text = piece.name
	ToyUi.fit(title, 22)
	local rarity = _left(root, 15, SOFT, 84, 31)
	local stat = _left(root, 15, SOFT, 84, 50)
	stat.Text = string.match(piece.text, "^(.-)%s*[%+%-]%%d") or ""

	local row = _frame(root, 84, 66, 0, 28)
	row.Size = UDim2.new(1, -92, 0, 28)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = row
	local function value(at: number): TextLabel
		local word = ToyUi.label(row, 24, ToyUi.GOLD_TEXT)
		word.Size = UDim2.fromScale(0, 1)
		word.AutomaticSize = Enum.AutomaticSize.X
		word.LayoutOrder = at
		return word
	end
	local now = value(1)
	local arrow = ToyUi.arrow(row, row.ZIndex)
	arrow.LayoutOrder = 2
	local after = value(3)

	local gear = _chip(root, 98, "gear")
	local material = _chip(root, 122, piece.material)

	local button = Instance.new("TextButton")
	button.Name = "Buy"
	button.AutoButtonColor = false
	button.Text = ""
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(1, -8, 1, -8)
	button.Size = UDim2.new(1, -122, 0, UiTheme.phoneSize(46, 52))
	button.ZIndex = 35
	button.Parent = root
	_plate(button, "blue")
	UiTheme.addButtonJuice(button)
	local coin = ToyUi.icon(button, "muenze", 30)
	coin.Position = UDim2.new(0, 19, 0.5, -3)
	local price = ToyUi.label(button, 22)
	-- nur so hoch wie eine Zeile, sonst bricht der angepasste Text um
	price.AnchorPoint = Vector2.new(0, 0.5)
	ToyUi.fit(price, 22)

	local card: Card = {
		root = root,
		rarity = rarity,
		pips = pips,
		now = now,
		arrow = arrow,
		after = after,
		gear = gear,
		material = material,
		button = button,
		coin = coin,
		price = price,
		level = nil,
		enough = false,
	}
	button.Activated:Connect(function()
		-- fertig ausgebaut: der goldene Knopf ist nur noch Anzeige
		if not card.gear.root.Visible then
			return
		end
		-- zu wenig: wackeln und Nein-Ton; der Server entscheidet trotzdem selbst
		if not card.enough then
			FeedbackController.playSfx("UI_DENY")
			ToyUi.shake(button)
		end
		onUpgrade(piece.id)
	end)
	return card
end

local function _need(chip: Chip, have: number, need: number): boolean
	local ok = have >= need
	chip.word.Text = if ok then tostring(need) else string.format("%d/%d", have, need)
	chip.word.TextColor3 = if ok then COLORS.ACCENT_SUCCESS else COLORS.ACCENT_DANGER
	return ok
end

local function _paint(card: Card, piece: GearConfig.Piece, entry: any, payload: any): ()
	local level: number = entry.level
	local factor = if piece.perLevel < 1 then 100 else 1
	local pattern = string.match(piece.text, "([%+%-]%%d.*)$") or "%d"
	local function effect(at: number): string
		local text = string.format(pattern, math.floor(piece.perLevel * at * factor + 0.5))
		-- ohne Vorzeichen, solange noch nichts wirkt ("-0%" liest sich wie ein Fehler)
		return if at > 0 then text else (string.gsub(text, "^[%+%-]", ""))
	end
	card.rarity.Text = if level > 0 then GearConfig.RARITY[level] else "Stufe 0"
	card.rarity.TextColor3 = if level > 0 then GearConfig.RARITY_COLOR[level] else SOFT
	for i, pip in card.pips do
		pip.BackgroundColor3 = if i <= level then GearConfig.RARITY_COLOR[i] else ToyUi.INK
	end
	card.now.Text = effect(level)

	local open = entry.cash ~= nil
	card.arrow.Visible = open
	card.after.Visible = open
	card.gear.root.Visible = open
	card.material.root.Visible = open
	-- Muenze nur beim Preis; "noch $X" und "MAX" brauchen die ganze Breite
	local priced = open and payload.cash >= entry.cash
	card.coin.Visible = priced
	card.price.Position = UDim2.new(0, if priced then 34 else 6, 0.5, -3)
	card.price.Size = UDim2.new(1, if priced then -40 else -12, 0, 26)
	if open then
		local have = payload.materials
		card.after.Text = effect(level + 1)
		local gearOk = _need(card.gear, have.gear or 0, entry.gear)
		local materialOk = _need(card.material, have[piece.material] or 0, entry.amount)
		local cashOk = payload.cash >= entry.cash
		card.enough = gearOk and materialOk and cashOk
		-- zu wenig Geld: wie im Shop steht da, was noch fehlt (rote Schrift auf Blau las man schlecht)
		card.price.Text = if cashOk
			then "$" .. WindowKit.money(entry.cash)
			else "noch $" .. WindowKit.money(entry.cash - payload.cash)
		card.price.TextColor3 = ToyUi.WHITE
		-- Grau gibt es hier nicht: blau heisst "noch nicht", die roten Zahlen sagen, was fehlt
		_plate(card.button, if card.enough then "green" else "blue")
	else
		card.price.Text = "MAX"
		card.price.TextColor3 = ToyUi.WHITE
		_plate(card.button, "gold")
	end

	-- gerade ausgebaut: Karte huepft, Konfetti, Kaufklang
	if card.level and level > card.level then
		FeedbackController.playSfx("UPGRADE_BUY")
		ToyUi.pop(card.root, 0.92)
		ToyUi.burst(card.root)
	end
	card.level = level
end

-- shell: schon mit ToyWindow.skin bezogen. Gibt zurueck, womit man einen GearState-Stand anzeigt.
function GearToyView.build(shell: any, onUpgrade: (pieceId: string) -> ()): (payload: any) -> ()
	local body: Frame = shell.body
	local cashWord = ToyWindow.moneyPill(shell.header)

	-- Vorrat: je Material ein Schild mit Bild, Anzahl und Name
	local stock = _frame(body, 0, 0, 0, 46)
	stock.Size = UDim2.new(1, 0, 0, 46)
	local stockLayout = Instance.new("UIGridLayout")
	stockLayout.CellSize = UDim2.new(0.25, -8, 0, 42)
	stockLayout.CellPadding = UDim2.fromOffset(8, 0)
	stockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	stockLayout.SortOrder = Enum.SortOrder.LayoutOrder
	stockLayout.Parent = stock
	local counts: { [string]: TextLabel } = {}
	-- am Handy kleineres Bild, damit der Name lesbar bleibt
	local textX = UiTheme.phoneSize(42, 34)
	for order, material in GearConfig.MATERIALS do
		local pill = _frame(stock, 0, 0, 0, 0)
		pill.Name = material.id
		pill.LayoutOrder = order
		ToyUi.plate(pill, "night", { height = 42, radius = 14, gloss = false })
		ToyUi.icon(pill, MATERIAL_ICON[material.id] or "zahnrad", UiTheme.phoneSize(40, 32)).Position =
			UDim2.new(0, textX / 2 - 2, 0.5, -2)
		local count = _left(pill, 19, material.color, textX, 0)
		count.Size = UDim2.new(1, -(textX + 4), 0, 21)
		count.Text = "0"
		counts[material.id] = count
		local name = _left(pill, 13, SOFT, textX, 19)
		name.Size = UDim2.new(1, -(textX + 2), 0, 19)
		name.Text = material.name
		name.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 17
		limit.MinTextSize = 11
		limit.Parent = name
	end

	local bonus = ToyUi.label(body, 17, ToyUi.GOLD_TEXT)
	bonus.Position = UDim2.fromOffset(0, 46)
	bonus.Size = UDim2.new(1, 0, 0, 20)
	bonus.Visible = false

	local list = Instance.new("ScrollingFrame")
	list.Name = "Pieces"
	list.Position = UDim2.fromOffset(0, 50)
	list.Size = UDim2.new(1, 0, 1, -50)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = 6
	list.ZIndex = 34
	list.Parent = body
	-- Platz fuer die Kartenraender, sonst schneidet die Liste sie ab
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 3)
	pad.PaddingLeft = UDim.new(0, 3)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = list
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -5, 0, UiTheme.phoneSize(150, 156))
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = list
	WindowKit.scrollHint(list)

	local cards: { [string]: Card } = {}
	for order, piece in GearConfig.PIECES do
		cards[piece.id] = _card(list, order, piece, onUpgrade)
	end

	return function(payload: any): ()
		if type(payload) ~= "table" then
			return
		end
		local have = payload.materials
		for id, word in counts do
			word.Text = tostring(have[id] or 0)
		end
		cashWord.Text = "$" .. WindowKit.money(payload.cash, true)
		bonus.Visible = payload.setBonus > 0
		bonus.Text = string.format("Set-Bonus: +%d%% Geld", payload.setBonus * 100)
		local top = if bonus.Visible then 70 else 50
		list.Position = UDim2.fromOffset(0, top)
		list.Size = UDim2.new(1, 0, 1, -top)
		for _, entry in payload.pieces do
			local piece = GearConfig.BY_ID[entry.id]
			local card = cards[entry.id]
			if piece and card then
				_paint(card, piece, entry, payload)
			end
		end
	end
end

return GearToyView
