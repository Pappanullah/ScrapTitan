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
	fill: Frame,
	price: TextLabel,
}

local CARDS: { CardSpec } = {
	{
		id = "CutterPower",
		glyph = "⚡",
		name = "Stärke",
		unit = "Schaden",
		color = UiTheme.COLORS.ACCENT_DANGER,
	},
	{
		id = "CarryCapacity",
		glyph = "■",
		name = "Tasche",
		unit = "Kilo",
		color = UiTheme.COLORS.ACCENT_AMBER,
	},
	{
		id = "WalkSpeed",
		glyph = "⇄",
		name = "Tempo",
		unit = "Laufen",
		color = UiTheme.COLORS.ACCENT_CYAN,
	},
	{
		id = "MagnetRadius",
		glyph = "◈",
		name = "Magnet",
		unit = "Reichweite",
		color = UiTheme.COLORS.ACCENT_MAGENTA,
	},
}

local PASSES: { { id: string, name: string } } = {
	{ id = "DoubleCarrySpeed", name = "2× Tasche" },
	{ id = "AutoMagnet", name = "Riesen-Magnet" },
	{ id = "VIP", name = "VIP +20% Geld" },
	{ id = "DoubleLuck", name = "2× Glück" },
}

local function _label(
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
	label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	label.ZIndex = 35
	label.Parent = parent
	return label
end

local function _box(parent: Instance, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.ZIndex = 34
	frame.Parent = parent
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
	return frame
end

local function _outline(target: GuiObject): ()
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = UiTheme.COLORS.OUTLINE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

local function _greenButton(parent: Instance): (TextButton, Frame, TextLabel)
	local button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.Text = ""
	button.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	button.ClipsDescendants = true
	button.ZIndex = 35
	button.Parent = parent
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 14)
	_outline(button)
	UiTheme.addButtonJuice(button)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	fill.ZIndex = 36
	fill.Parent = button
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 14)

	local price = _label(button, "", 22, 0, 0)
	price.Size = UDim2.new(1, -8, 1, 0)
	price.TextStrokeTransparency = 0.2
	price.ZIndex = 37
	return button, fill, price
end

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

	local top = if #passes > 0 then 60 else 4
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
		local card = _box(upgradePage, UiTheme.COLORS.BG_CARD)
		card.Name = "Card_" .. spec.id
		card.Position = UDim2.new((index - 1) * 0.25, 4, 0, 0)
		card.Size = UDim2.new(0.25, -8, 1, -4)
		_outline(card)

		local head = _box(card, spec.color)
		head.Position = UDim2.fromOffset(8, 8)
		head.Size = UDim2.new(1, -16, 0, 96)
		_label(head, spec.glyph, 56, 6, 60)
		local title = _label(head, spec.name, 24, 62, 30)
		title.TextStrokeTransparency = 0.2

		local level = _label(card, "", 16, 112, 20)
		level.TextColor3 = UiTheme.COLORS.TEXT_DIM
		local values = _label(card, "", 30, 140, 40)
		local unit = _label(card, spec.unit, 16, 182, 20)
		unit.TextColor3 = UiTheme.COLORS.TEXT_DIM

		local button, fill, price = _greenButton(card)
		button.Name = "Buy"
		button.Position = UDim2.new(0, 8, 1, -68)
		button.Size = UDim2.new(1, -16, 0, 60)
		button.Activated:Connect(function()
			Remotes.get("BuyUpgrade"):FireServer(spec.id)
		end)

		cards[spec.id] = {
			root = card,
			level = level,
			values = values,
			button = button,
			fill = fill,
			price = price,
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
			if not cost then
				card.values.Text = tostring(now)
				card.button.BackgroundColor3 = UiTheme.COLORS.ACCENT_GOLD
				card.fill.Visible = false
				card.price.Text = "MAX"
				continue
			end
			card.values.Text = string.format("%d » %d", now, Upgrades.getValue(spec.id, lvl + 1))
			if cash >= cost then
				card.button.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				card.fill.Visible = false
				card.price.Text = "$" .. tostring(cost)
			else
				-- zu teuer: bleibt farbig, der Balken zeigt wie weit man ist
				card.button.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
				card.fill.Visible = true
				card.fill.Size = UDim2.fromScale(math.clamp(cash / cost, 0, 1), 1)
				card.price.Text = "noch $" .. tostring(cost - cash)
			end
		end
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
			local card = _box(robuxPage, UiTheme.COLORS.BG_CARD)
			card.Position = UDim2.new((index - 1) * 0.25, 4, 0, 0)
			card.Size = UDim2.new(0.25, -8, 1, -4)
			_outline(card)
			local name = _label(card, entry.name, 22, 40, 80)
			name.TextWrapped = true
			local button, fill, price = _greenButton(card)
			fill.Visible = false
			button.Position = UDim2.new(0, 8, 1, -68)
			button.Size = UDim2.new(1, -16, 0, 60)
			price.Text = string.format("%d R$", entry.def.priceRobux)
			button.Activated:Connect(function()
				MarketplaceService:PromptGamePassPurchase(player, entry.def.id)
			end)
		end

		for index, tab in ipairs({ { "UPGRADES", upgradePage }, { "ROBUX", robuxPage } }) do
			local button = Instance.new("TextButton")
			button.Position = UDim2.fromOffset(4 + (index - 1) * 164, 2)
			button.Size = UDim2.fromOffset(152, 48)
			button.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
			button.Font = Enum.Font.FredokaOne
			button.TextSize = 20
			button.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			button.Text = tab[1] :: string
			button.ZIndex = 35
			button.Parent = body
			Instance.new("UICorner", button).CornerRadius = UDim.new(0, 14)
			_outline(button)
			button.Activated:Connect(function()
				upgradePage.Visible = tab[2] == upgradePage
				robuxPage.Visible = tab[2] == robuxPage
			end)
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
			local robuxPage = body:FindFirstChild("Robux")
			if robuxPage and robuxPage:IsA("GuiObject") then
				robuxPage.Visible = false
			end
			shell.setVisible(true)
			render()
		end,
	}
end

return ShopWindow
