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
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))
local BoostPage = require(script.Parent:WaitForChild("BoostPage"))
local FeedbackController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController")
)

local ShopWindow = {}

type CardSpec = {
	id: Upgrades.UpgradeId,
	glyph: string,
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
		glyph = "⚡",
		name = "Stärke",
		unit = "Schnitt-Kraft",
		color = UiTheme.COLORS.ACCENT_DANGER,
	},
	{
		id = "CarryCapacity",
		glyph = "■",
		name = "Tasche",
		unit = "Kilo tragen",
		color = UiTheme.COLORS.ACCENT_AMBER,
	},
	{
		id = "WalkSpeed",
		glyph = "⇄",
		name = "Tempo",
		unit = "schneller laufen",
		color = UiTheme.COLORS.ACCENT_CYAN,
	},
	{
		id = "MagnetRadius",
		glyph = "◆",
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
		local card = WindowKit.box(upgradePage, UiTheme.COLORS.BG_CARD)
		card.Name = "Card_" .. spec.id
		card.Position = UDim2.new((index - 1) * 0.25, 4, 0, 0)
		card.Size = UDim2.new(0.25, -8, 1, -4)
		WindowKit.outline(card)

		local head = WindowKit.box(card, spec.color)
		head.Position = UDim2.fromOffset(8, 8)
		head.Size = UDim2.new(1, -16, 0, 96)
		head.ClipsDescendants = true
		StudsUiKit.createSunburst(head, Color3.new(1, 1, 1), 0.65, 34)
		if not ShopIcons.draw(head, spec.id, 6) then
			WindowKit.label(head, spec.glyph, 56, 6, 60)
		end
		local title = WindowKit.label(head, spec.name, 24, 62, 30)
		title.TextStrokeTransparency = 0.2

		local level = WindowKit.label(card, "", 16, 112, 20)
		level.TextColor3 = UiTheme.COLORS.TEXT_DIM
		local values = WindowKit.label(card, "", 30, 140, 40)
		local unit = WindowKit.label(card, spec.unit, 16, 182, 20)
		unit.TextColor3 = UiTheme.COLORS.TEXT_DIM

		local button, setPrice = WindowKit.priceButton(card)
		button.Name = "Buy"
		button.Position = UDim2.new(0, 8, 1, -68)
		button.Size = UDim2.new(1, -16, 0, 60)
		local maxed = WindowKit.label(card, "MAX", 26, 0, 0)
		maxed.Position = button.Position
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
		local sg = parent:FindFirstAncestorOfClass("ScreenGui")
		if sg then
			StudsUiKit.playCoinBurst(sg, UDim2.fromScale(0.5, 0.55), UDim2.fromOffset(100, 96), 6)
		end
	end

	-- "TIPP" Ribbon fuer das guenstigste kaufbare Upgrade
	local tipBadges: { [string]: ImageLabel } = {}
	for _, spec in ipairs(CARDS) do
		local c = cards[spec.id]
		local ribbon = StudsUiKit.createIcon(
			c.root,
			"tex_badge_ribbon_hot",
			UDim2.fromOffset(58, 26),
			UDim2.new(1, -60, 0, -8),
			40
		)
		ribbon.Rotation = 8
		ribbon.Visible = false
		local rl = WindowKit.label(ribbon, "TIPP", 11, 0, 26)
		rl.ZIndex = 41
		tipBadges[spec.id] = ribbon
	end

	local function render(): ()
		local state = latest
		local bestId: string? = nil
		local bestCost = math.huge
		if state then
			for _, spec in ipairs(CARDS) do
				local lvl = state.upgrades[spec.id] or 1
				local cost = Upgrades.getNextCost(spec.id, lvl)
				if cost and state.cash >= cost and cost < bestCost then
					bestCost = cost
					bestId = spec.id
				end
			end
		end
		for _, spec in ipairs(CARDS) do
			if tipBadges[spec.id] then
				tipBadges[spec.id].Visible = spec.id == bestId
			end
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
			local card = WindowKit.box(robuxPage, UiTheme.COLORS.BG_CARD)
			card.Position = UDim2.new((index - 1) * 0.25, 4, 0, 0)
			card.Size = UDim2.new(0.25, -8, 1, -4)
			WindowKit.outline(card)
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

	for index, tab in (if #tabs > 1 then tabs else {}) do
		local button = Instance.new("TextButton")
		button.Name = "Tab_" .. tab.name
		button.Position = UDim2.fromOffset(4 + (index - 1) * 164, 2)
		button.Size = UDim2.fromOffset(152, 48)
		button.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		button.Font = Enum.Font.FredokaOne
		button.TextSize = 20
		button.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		button.Text = tab.name
		button.ZIndex = 35
		button.Parent = body
		Instance.new("UICorner", button).CornerRadius = UDim.new(0, 14)
		WindowKit.outline(button)
		button.Activated:Connect(function()
			for _, other in tabs do
				other.page.Visible = other == tab
			end
		end)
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
			shell.setVisible(true)
			render()
		end,
	}
end

return ShopWindow
