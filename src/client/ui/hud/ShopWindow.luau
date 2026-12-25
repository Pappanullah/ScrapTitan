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
local FeedbackController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController")
)

local ShopWindow = {}

type CardSpec = {
	id: Upgrades.UpgradeId,
	name: string,
	unit: string,
	color: Color3,
}

type Card = {
	root: Frame,
	level: TextLabel,
	values: TextLabel,
	button: TextButton,
	maxed: TextLabel,
	setPrice: (cash: number, cost: number) -> (),
}

local CARDS: { CardSpec } = {
	{
		id = "CutterPower",
		name = "Stärke",
		unit = "Schnitt-Kraft",
		color = UiTheme.COLORS.ACCENT_DANGER,
	},
	{
		id = "CarryCapacity",
		name = "Tasche",
		unit = "Kilo tragen",
		color = UiTheme.COLORS.ACCENT_AMBER,
	},
	{
		id = "WalkSpeed",
		name = "Tempo",
		unit = "schneller laufen",
		color = UiTheme.COLORS.ACCENT_CYAN,
	},
	{
		id = "MagnetRadius",
		name = "Magnet",
		unit = "Meter Zieh-Weite",
		color = UiTheme.COLORS.ACCENT_MAGENTA,
	},
}

local PASSES: { { id: string, name: string } } = {
	{ id = "DoubleCarrySpeed", name = "2× Tasche" },
	{ id = "AutoMagnet", name = "Riesen-Magnet" },
	{ id = "VIP", name = "VIP +20% Geld" },
	{ id = "DoubleLuck", name = "2× Glück" },
}

function ShopWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"SHOP",
		UiTheme.COLORS.ACCENT_AMBER,
		UDim2.fromOffset(700, 350)
	)
	-- Studs-Stil (Welle 2): Rahmen, X-Knopf, Reiter, Karten und Preis-Knopf aus den eigenen Bildern; fehlt eins, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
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
		ShopIcons.draw(head, spec.id, 2)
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
		-- zwei schnelle Druecke sollen nicht zwei Stufen kaufen
		local waiting = false
		button.Activated:Connect(function()
			if waiting then
				return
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
			button = button,
			maxed = maxed,
			setPrice = setPrice,
		}
	end

	local shownLevels: { [string]: number } = {}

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
	end

	local function render(): ()
		local state = latest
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
				-- beim Tempo auch hier der Gewinn statt einer rohen Zahl
				if spec.id == "WalkSpeed" then
					local base = Upgrades.getValue(spec.id, 1)
					card.values.Text = string.format("+%d%%", math.round((now / base - 1) * 100))
				end
				continue
			end
			local nextValue = Upgrades.getValue(spec.id, lvl + 1)
			-- beim Tempo sagen rohe Zahlen nichts, deshalb der Gewinn in Prozent
			card.values.Text = if spec.id == "WalkSpeed"
				then string.format("+%d%%", math.round((nextValue / now - 1) * 100))
				else string.format("%d » %d", now, nextValue)
			-- Tasche: dieselben Kilo wie in der Geldkarte zeigen (mit Boni)
			if spec.id == "CarryCapacity" and state then
				local bonus = state.maxWeight / now
				card.values.Text = string.format(
					"%d » %d",
					math.floor(state.maxWeight),
					math.floor(nextValue * bonus + 0.001)
				)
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
