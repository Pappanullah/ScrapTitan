--!strict

-- O76 P6: Shop mit vier grossen Karten. Robux steht getrennt und nur, wenn es etwas zu kaufen gibt.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUi = require(script.Parent.Parent:WaitForChild("StudsUi"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local BoostPage = require(script.Parent:WaitForChild("BoostPage"))
local ToyUi = require(script.Parent.Parent:WaitForChild("ToyUi"))
local ToyWindow = require(script.Parent.Parent:WaitForChild("ToyWindow"))
local FeedbackController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController")
)

local ShopWindow = {}

type CardSpec = {
	id: Upgrades.UpgradeId,
	name: string,
	unit: string,
	color: Color3,
	tone: string,
	icon: string,
}

type Card = {
	root: Frame,
	level: TextLabel,
	values: TextLabel,
	button: TextButton,
	maxed: TextLabel,
	setPrice: (cash: number, cost: number) -> (),
	step: (now: number, after: number, pattern: string?) -> (),
}

local CARDS: { CardSpec } = {
	{
		id = "CutterPower",
		name = "Stärke",
		unit = "Schnitt-Kraft",
		color = UiTheme.COLORS.ACCENT_DANGER,
		tone = "red",
		icon = "saege",
	},
	{
		id = "CarryCapacity",
		name = "Tasche",
		unit = "Kilo tragen",
		color = UiTheme.COLORS.ACCENT_AMBER,
		tone = "orange",
		icon = "rucksack",
	},
	{
		id = "WalkSpeed",
		name = "Tempo",
		unit = "schneller laufen",
		color = UiTheme.COLORS.ACCENT_CYAN,
		tone = "cyan",
		icon = "stiefel",
	},
	{
		id = "MagnetRadius",
		name = "Magnet",
		unit = "Meter Zieh-Weite",
		color = UiTheme.COLORS.ACCENT_MAGENTA,
		tone = "violet",
		icon = "magnet",
	},
}

local PASSES: { { id: string, name: string } } = {
	{ id = "DoubleCarrySpeed", name = "2× Tasche" },
	{ id = "AutoMagnet", name = "Riesen-Magnet" },
	{ id = "VIP", name = "VIP +20% Geld" },
	{ id = "DoubleLuck", name = "2× Glück" },
}

-- Geld oben im Fensterkopf: man sieht beim Kaufen, was man hat
local function _moneyPill(header: Frame): TextLabel
	local pill = Instance.new("Frame")
	pill.Name = "ToyMoney"
	pill.AnchorPoint = Vector2.new(1, 0)
	pill.Position = UDim2.new(1, -66, 0, 13)
	pill.Size = UDim2.fromOffset(160, 36)
	pill.ZIndex = 36
	pill.Parent = header
	ToyUi.plate(pill, "night", { height = 36, radius = 18, gloss = false })
	ToyUi.icon(pill, "muenze", 46).Position = UDim2.new(0, 14, 0.5, -1)
	local word = ToyUi.label(pill, 22, ToyUi.GOLD_TEXT)
	word.Name = "Cash"
	word.Position = UDim2.fromOffset(38, -1)
	word.Size = UDim2.new(1, -46, 1, -2)
	ToyUi.fit(word, 24)
	return word
end

-- Karte im Spielzeug-Stil: grosses Bild oben, darunter Name, Stufe, Werte, Zweck und der Kaufknopf
local function _dressCard(
	card: Frame,
	head: Frame,
	spec: CardSpec,
	title: TextLabel,
	level: TextLabel,
	values: TextLabel,
	unit: TextLabel,
	button: TextButton,
	maxed: TextLabel
): ()
	head.Position = UDim2.fromOffset(8, 8)
	head.Size = UDim2.new(1, -16, 0, 90)
	ToyUi.plate(head, spec.tone, { radius = 12, height = 90, outline = 2.5 })
	ToyUi.icon(head, spec.icon, 82).Position = UDim2.new(0.5, 0, 0.5, -3)

	title.Parent = card
	for _, row in
		{
			{ title, 101, 26, 24 },
			{ level, 126, 16, 15 },
			{ values, 143, 30, 30 },
			{ unit, 173, 18, 15 },
		}
	do
		local label = row[1] :: TextLabel
		label.Position = UDim2.fromOffset(6, row[2] :: number)
		label.Size = UDim2.new(1, -12, 0, row[3] :: number)
		label.TextSize = row[4] :: number
		label.TextStrokeTransparency = 1
		ToyUi.ink(label, if (row[4] :: number) >= 20 then 3 else 2)
	end
	level.TextColor3 = Color3.fromRGB(196, 204, 255)
	unit.TextColor3 = Color3.fromRGB(196, 204, 255)
	values.TextColor3 = ToyUi.GOLD_TEXT

	button.Position = UDim2.new(0, 8, 1, -66)
	button.Size = UDim2.new(1, -16, 0, 58)
	maxed.Position = button.Position
	maxed.Size = button.Size
	maxed.TextSize = 28
	maxed.TextColor3 = ToyUi.WHITE
	maxed.TextStrokeTransparency = 1
	maxed.ZIndex = 38
	ToyUi.ink(maxed, 3)
	local gold = Instance.new("Frame")
	gold.Name = "ToyMax"
	gold.Position = button.Position
	gold.Size = button.Size
	gold.ZIndex = 36
	gold.Visible = maxed.Visible
	gold.Parent = card
	ToyUi.plate(gold, "gold", { radius = 16, height = 58 })
	maxed:GetPropertyChangedSignal("Visible"):Connect(function()
		gold.Visible = maxed.Visible
	end)
end

-- zwei Werte mit gezeichnetem Pfeil dazwischen (keine Pfeil-Zeichen im Text). Ohne Spielzeug-Stil
-- steht der Zuwachs in Klammern.
local function _stepValues(
	values: TextLabel,
	toy: boolean
): (now: number, after: number, pattern: string?) -> ()
	if not toy then
		return function(now: number, after: number): ()
			values.Text = string.format("%d (+%d)", now, after - now)
		end
	end
	local row = Instance.new("Frame")
	row.Name = "ToyStep"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromScale(1, 1)
	row.ZIndex = values.ZIndex
	row.Parent = values
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = row
	local function number(order: number): TextLabel
		local word = ToyUi.label(row, 28, ToyUi.GOLD_TEXT)
		word.Size = UDim2.fromScale(0, 1)
		word.AutomaticSize = Enum.AutomaticSize.X
		word.LayoutOrder = order
		return word
	end
	local from = number(1)
	local arrow = Instance.new("Frame")
	arrow.Name = "Arrow"
	arrow.BackgroundTransparency = 1
	arrow.Size = UDim2.fromOffset(20, 18)
	arrow.LayoutOrder = 2
	arrow.Parent = row
	-- erst der dunkle Rand, dann die weisse Fuellung: Schaft und zwei schraege Striche als Spitze
	for _, layer in { { color = ToyUi.INK, grow = 5 }, { color = ToyUi.WHITE, grow = 0 } } do
		for _, part in { { 8, 9, 14, 0 }, { 13, 5.5, 11, 40 }, { 13, 12.5, 11, -40 } } do
			local bar = Instance.new("Frame")
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromOffset(part[1], part[2])
			bar.Size = UDim2.fromOffset(part[3] + layer.grow, 4 + layer.grow)
			bar.Rotation = part[4]
			bar.BackgroundColor3 = layer.color
			bar.BorderSizePixel = 0
			bar.ZIndex = values.ZIndex + (if layer.grow > 0 then 5 else 6)
			bar.Parent = arrow
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
		end
	end
	local to = number(3)
	-- ein einzelner Wert (Tempo in Prozent, MAX) verdraengt die Zeile
	values:GetPropertyChangedSignal("Text"):Connect(function()
		row.Visible = values.Text == ""
	end)
	row.Visible = false
	-- pattern: z. B. "%d%%" fuer Prozent-Werte, sonst die nackte Zahl
	return function(now: number, after: number, pattern: string?): ()
		from.Text = if pattern then string.format(pattern, now) else tostring(now)
		to.Text = if pattern then string.format(pattern, after) else tostring(after)
		-- Prozentzahlen sind breiter: kleiner, damit sie in der Karte bleiben
		from.TextSize = if pattern then 23 else 28
		to.TextSize = from.TextSize
		values.Text = ""
		row.Visible = true
	end
end

function ShopWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"SHOP",
		UiTheme.COLORS.ACCENT_AMBER,
		UDim2.fromOffset(700, 350)
	)
	-- Studs-Stil (Welle 2): Rahmen, X-Knopf, Reiter, Karten und Preis-Knopf aus den eigenen Bildern; fehlt eins, bleibt der alte Look
	local toy = ToyWindow.skin(shell, "gold", "wagen", 40)
	local cashWord = if toy then _moneyPill(shell.header) else nil
	local studsWindow = not toy
		and StudsUi.skinWindow(
			shell.root,
			shell.header,
			shell.title,
			shell.closeBtn,
			shell.body,
			UiTheme.COLORS.INK
		)
	local studsCard = studsWindow and StudsUi.has("karte_01") and StudsUi.has("knopf_01")
	local body = shell.body

	local passes = {}
	for _, entry in ipairs(PASSES) do
		local def = Monetization.GAMEPASSES[entry.id :: any]
		if def and def.id > 0 then
			table.insert(passes, { name = entry.name, def = def })
		end
	end

	local boosts = BoostPage.available()
	local top = if #passes > 0 or boosts then 60 else 4
	local upgradePage = Instance.new("Frame")
	upgradePage.Name = "Upgrades"
	upgradePage.BackgroundTransparency = 1
	upgradePage.Position = UDim2.fromOffset(0, top)
	upgradePage.Size = UDim2.new(1, 0, 1, -top)
	upgradePage.ZIndex = 33
	upgradePage.Parent = body

	local latest: Remotes.PlayerStatePayload? = nil
	local cards: { [string]: Card } = {}
	local shownLevels: { [string]: number } = {}

	for index, spec in ipairs(CARDS) do
		local card = WindowKit.card(upgradePage, "Karte_ShopAngebotNormal")
		if studsCard then
			StudsUi.strip(card)
			StudsUi.skin(card, "karte_01", 527)
		end
		card.Name = "Card_" .. spec.id
		card.Position = UDim2.new((index - 1) * 0.25, 4, 0, 0)
		card.Size = UDim2.new(0.25, -8, 1, -4)

		local head = WindowKit.box(card, spec.color)
		head.Position = if studsCard then UDim2.fromOffset(22, 20) else UDim2.fromOffset(8, 6)
		head.Size = if studsCard then UDim2.new(1, -44, 0, 54) else UDim2.new(1, -16, 0, 72)
		if not toy then
			ShopIcons.draw(head, spec.id, 2)
		end
		local icon = head:FindFirstChild("Icon")
		if icon then
			Instance.new("UIScale", icon).Scale = if studsCard then 0.55 else 0.78
		end
		local title = if studsCard
			then WindowKit.label(head, spec.name, 20, 32, 22)
			else WindowKit.label(head, spec.name, 22, 45, 26)
		title.TextStrokeTransparency = 0.2

		local level = WindowKit.label(card, "", 16, 80, 18)
		level.TextColor3 = UiTheme.COLORS.TEXT_DIM
		local values = WindowKit.label(card, "", 28, 98, 28)
		local unit = WindowKit.label(card, spec.unit, 16, 125, 16)
		unit.TextColor3 = UiTheme.COLORS.TEXT_DIM
		if studsCard then
			-- Text bleibt in der dunklen Einsatzflaeche der Karte (Rahmen links und rechts je 22 px)
			for _, row in { { level, 76, 16, 14 }, { values, 91, 26, 24 }, { unit, 118, 26, 14 } } do
				local label = row[1] :: TextLabel
				label.Position = UDim2.fromOffset(22, row[2] :: number)
				label.Size = UDim2.new(1, -44, 0, row[3] :: number)
				label.TextSize = row[4] :: number
			end
		end

		local button, setPrice = WindowKit.priceButton(card)
		button.Name = "Buy"
		button.Position = if studsCard then UDim2.new(0, 24, 1, -72) else UDim2.new(0, 8, 1, -58)
		button.Size = if studsCard then UDim2.new(1, -48, 0, 50) else UDim2.new(1, -16, 0, 54)
		local priceSkin = if studsCard then StudsUi.skinPrice(button, UiTheme.COLORS.INK) else nil
		if priceSkin then
			local rawSetPrice = setPrice
			setPrice = function(cash: number, cost: number): ()
				rawSetPrice(cash, cost)
				-- zu wenig Geld: dieselbe Platte, grau getoent
				priceSkin.ImageColor3 = if cash >= cost
					then Color3.new(1, 1, 1)
					else Color3.fromRGB(150, 155, 170)
			end
		end
		local maxed = WindowKit.label(card, "MAX", 26, 0, 0)
		maxed.Position = button.Position - UDim2.fromOffset(0, if studsCard then 0 else 14)
		maxed.Size = button.Size
		maxed.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
		if toy then
			_dressCard(card, head, spec, title, level, values, unit, button, maxed)
		end
		-- zwei schnelle Druecke sollen nicht zwei Stufen kaufen
		local waiting = false
		button.Activated:Connect(function()
			if waiting then
				return
			end
			-- zu wenig Geld: wackeln und Nein-Ton; der Server entscheidet trotzdem selbst
			local state = latest
			local cost = Upgrades.getNextCost(spec.id, shownLevels[spec.id] or 1)
			if toy and state and cost and state.cash < cost then
				FeedbackController.playSfx("UI_DENY")
				ToyUi.shake(button)
			end
			waiting = true
			Remotes.get("BuyUpgrade"):FireServer(spec.id)
			task.delay(0.5, function()
				waiting = false
			end)
		end)

		cards[spec.id] = {
			root = card,
			level = level,
			values = values,
			step = _stepValues(values, toy),
			button = button,
			maxed = maxed,
			setPrice = setPrice,
		}
	end

	-- gekauft: Karte huepft und es klingt, ohne Text ueber den Knoepfen
	local function celebrate(card: Frame): ()
		FeedbackController.playSfx("UPGRADE_BUY")
		local scale = card:FindFirstChildOfClass("UIScale")
		if not scale then
			local created = Instance.new("UIScale")
			created.Parent = card
			scale = created
		end
		local active = scale :: UIScale
		active.Scale = 1.08
		TweenService:Create(active, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		if toy then
			ToyUi.burst(card)
		end
	end

	local function render(): ()
		local state = latest
		if cashWord then
			cashWord.Text = "$" .. WindowKit.money(if state then state.cash else 0)
		end
		for _, spec in ipairs(CARDS) do
			local card = cards[spec.id]
			local lvl = if state then (state.upgrades[spec.id] or 1) else 1
			local now = Upgrades.getValue(spec.id, lvl)
			local cost = Upgrades.getNextCost(spec.id, lvl)
			local cash = if state then state.cash else 0
			card.level.Text = "Stufe " .. tostring(lvl)
			if shownLevels[spec.id] and lvl > shownLevels[spec.id] then
				celebrate(card.root)
			end
			shownLevels[spec.id] = lvl
			card.button.Visible = cost ~= nil
			-- der MAX-Stempel sitzt dort, wo sonst der Kaufknopf ist
			card.maxed.Visible = cost == nil
			if not cost then
				-- auch bei MAX dieselben Kilo wie in der Geldkarte
				card.values.Text = if spec.id == "CarryCapacity" and state
					then tostring(math.floor(state.maxWeight))
					else tostring(now)
				-- beim Tempo auch hier Prozent vom Start-Tempo statt einer rohen Zahl
				if spec.id == "WalkSpeed" then
					local base = Upgrades.getValue(spec.id, 1)
					card.values.Text = string.format("%d%%", math.round(now / base * 100))
				end
				continue
			end
			local nextValue = Upgrades.getValue(spec.id, lvl + 1)
			-- beim Tempo sagen rohe Zahlen nichts, deshalb Prozent vom Start-Tempo (vorher und nachher)
			if spec.id == "WalkSpeed" then
				local base = Upgrades.getValue(spec.id, 1)
				card.step(math.round(now / base * 100), math.round(nextValue / base * 100), "%d%%")
			else
				card.step(now, nextValue)
			end
			-- Tasche: dieselben Kilo wie in der Geldkarte zeigen (mit Boni)
			if spec.id == "CarryCapacity" and state then
				local bonus = state.maxWeight / now
				card.step(math.floor(state.maxWeight), math.floor(nextValue * bonus + 0.001))
			end
			card.setPrice(cash, cost)
		end
	end

	local tabs: { { name: string, page: Frame } } = { { name = "UPGRADES", page = upgradePage } }
	if boosts then
		local boostPage = Instance.new("Frame")
		boostPage.Name = "Boosts"
		boostPage.BackgroundTransparency = 1
		boostPage.Position = upgradePage.Position
		boostPage.Size = upgradePage.Size
		boostPage.Visible = false
		boostPage.ZIndex = 33
		boostPage.Parent = body
		BoostPage.build(boostPage)
		table.insert(tabs, { name = "BOOSTS", page = boostPage })
	end

	if #passes > 0 then
		local robuxPage = Instance.new("Frame")
		robuxPage.Name = "Robux"
		robuxPage.BackgroundTransparency = 1
		robuxPage.Position = upgradePage.Position
		robuxPage.Size = upgradePage.Size
		robuxPage.Visible = false
		robuxPage.ZIndex = 33
		robuxPage.Parent = body

		local player = Players.LocalPlayer
		for index, entry in ipairs(passes) do
			local card = WindowKit.card(robuxPage, "Karte_ShopAngebotBesteWahl")
			card.Position = UDim2.new((index - 1) * 0.25, 4, 0, 0)
			card.Size = UDim2.new(0.25, -8, 1, -4)
			local name = WindowKit.label(card, entry.name, 22, 40, 80)
			name.TextWrapped = true
			local button = WindowKit.button(
				card,
				string.format("%d R$", entry.def.priceRobux),
				UiTheme.COLORS.ACCENT_SUCCESS
			)
			button.Position = UDim2.new(0, 8, 1, -68)
			button.Size = UDim2.new(1, -16, 0, 60)
			button.Activated:Connect(function()
				MarketplaceService:PromptGamePassPurchase(player, entry.def.id)
			end)
		end

		table.insert(tabs, { name = "ROBUX", page = robuxPage })
	end

	local studsTabs: { [number]: (active: boolean) -> () } = {}
	local chooseTab: ((index: number) -> ())? = nil
	if #tabs > 1 then
		local names: { string } = {}
		for _, tab in tabs do
			table.insert(names, tab.name)
		end
		chooseTab = WindowKit.tabs(body, names, UiTheme.COLORS.ACCENT_AMBER, function(index: number)
			for i, other in tabs do
				-- die gewaehlte Seite gleitet herein
				if toy and i == index and not other.page.Visible and ToyUi.motion() then
					local home = UDim2.fromOffset(0, top)
					other.page.Position = home + UDim2.fromOffset(36, 0)
					TweenService:Create(
						other.page,
						TweenInfo.new(0.2, Enum.EasingStyle.Back),
						{ Position = home }
					):Play()
				end
				other.page.Visible = i == index
				local setTab = studsTabs[i]
				if setTab then
					setTab(i == index)
				end
			end
		end)
		if studsWindow then
			for i = 1, #tabs do
				local tabButton = body:FindFirstChild("Tab" .. tostring(i))
				local setTab = if tabButton and tabButton:IsA("TextButton")
					then StudsUi.skinTab(tabButton, UiTheme.COLORS.INK, UiTheme.COLORS.TEXT_MAIN)
					else nil
				if setTab then
					studsTabs[i] = setTab
				end
			end
		end
	end

	return {
		shell = shell,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latest = state
			if shell.isVisible() then
				render()
			end
		end,
		open = function(): ()
			-- immer mit den Upgrades beginnen, Robux ist nie vorausgewaehlt
			upgradePage.Visible = true
			for _, tab in tabs do
				tab.page.Visible = tab.page == upgradePage
			end
			if chooseTab then
				chooseTab(1)
			end
			shell.setVisible(true)
			render()
		end,
	}
end

return ShopWindow
