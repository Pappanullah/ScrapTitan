--!strict

-- O76 Endspurt E: nach der Anleitung steht unten immer das naechste Ziel mit Fortschritt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))

local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local StudsUi = require(script.Parent.Parent:WaitForChild("StudsUi"))
local ToyUi = require(script.Parent.Parent:WaitForChild("ToyUi"))
local ToyHud = require(script.Parent:WaitForChild("ToyHud"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))

local NextGoalPill = {}

-- erst ab diesem Schritt ist die Anleitung fertig
local TUTORIAL_DONE_STEP = 4

local NAMES: { { id: Upgrades.UpgradeId, name: string } } = {
	{ id = "CutterPower", name = "Stärke" },
	{ id = "CarryCapacity", name = "Tasche" },
	{ id = "WalkSpeed", name = "Tempo" },
	{ id = "MagnetRadius", name = "Magnet" },
}

function NextGoalPill.init(screenGui: ScreenGui, openShop: () -> ()): ()
	local pill = Instance.new("TextButton")
	pill.Name = "NextGoalPill"
	pill.AnchorPoint = Vector2.new(0.5, 1)
	pill.Position = UDim2.new(0.5, 0, 1, UiTheme.phoneSize(-14, -6))
	-- hochkant: ueber Stick und Sprungknopf
	UiTheme.placeByOrientation(pill, UDim2.new(0.5, 0, 1, -150))
	pill.Size = UDim2.fromOffset(UiTheme.phoneSize(330, 270), 48)
	pill.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	pill.AutoButtonColor = false
	pill.Text = ""
	pill.Visible = false
	pill.ZIndex = 12
	pill.Parent = screenGui
	Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 12)

	local outline = Instance.new("UIStroke")
	outline.Thickness = 2
	outline.Color = UiTheme.COLORS.OUTLINE
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Parent = pill

	local bar = Instance.new("Frame")
	bar.Name = "Progress"
	bar.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	bar.BorderSizePixel = 0
	bar.Size = UDim2.fromScale(0, 1)
	bar.ZIndex = 12
	bar.Parent = pill
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 12)
	-- Studs-Stil: Leiste mit Kanal statt Pille; ohne Bild bleibt die gezeichnete Pille
	if not ToyUi.on() then
		StudsUi.fitBar(pill, bar, "leiste_03", { "leiste_02" }, function(): string
			return "leiste_02"
		end, 48)
	end

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(10, 0)
	label.Size = UDim2.new(1, -20, 1, 0)
	label.Font = Enum.Font.FredokaOne
	label.TextSize = UiTheme.phoneSize(21, 17)
	-- mit Preis wird der Text laenger: schrumpft bis 14, nie darunter
	label.TextScaled = true
	local labelLimit = Instance.new("UITextSizeConstraint")
	labelLimit.MaxTextSize = UiTheme.phoneSize(21, 17)
	labelLimit.MinTextSize = 14
	labelLimit.Parent = label
	label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	-- weisse Schrift mit dicker dunkler Kontur: auf dem gruenen Fortschrittsbalken gut lesbar
	label.TextStrokeColor3 = UiTheme.COLORS.OUTLINE
	label.TextStrokeTransparency = 1
	label.ZIndex = 13
	label.Parent = pill
	local labelStroke = Instance.new("UIStroke")
	labelStroke.Thickness = 2.5
	labelStroke.Color = UiTheme.COLORS.OUTLINE
	labelStroke.Parent = label

	-- Bild des naechsten Kaufs links in der Leiste
	local icons: { [string]: Frame } = {}
	for _, entry in NAMES do
		local holder = Instance.new("Frame")
		holder.Name = "Icon_" .. entry.id
		holder.AnchorPoint = Vector2.new(0, 0.5)
		holder.Position = UDim2.new(0, 2, 0.5, 0)
		holder.Size = UDim2.fromOffset(60, 56)
		holder.BackgroundTransparency = 1
		holder.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
		holder.Visible = false
		holder.ZIndex = 13
		holder.Parent = pill
		Instance.new("UIScale", holder).Scale = 0.68
		ShopIcons.draw(holder, entry.id, 0)
		icons[entry.name] = holder
	end
	label.Position = UDim2.fromOffset(44, 0)
	label.Size = UDim2.new(1, -54, 1, 0)
	if ToyUi.on() then
		ToyHud.goal(pill, bar, label, icons)
	end

	pill.Activated:Connect(openShop)

	Remotes.get("StateSync").OnClientEvent:Connect(function(state: Remotes.PlayerStatePayload)
		local bestName, bestCost = "", math.huge
		for _, entry in NAMES do
			local cost = Upgrades.getNextCost(entry.id, state.upgrades[entry.id] or 1)
			if cost and cost < bestCost then
				bestName, bestCost = entry.name, cost
			end
		end
		pill.Visible = state.onboardingStep >= TUTORIAL_DONE_STEP and bestCost < math.huge
		if not pill.Visible then
			return
		end
		bar.Size = UDim2.fromScale(math.clamp(state.cash / math.max(1, bestCost), 0, 1), 1)
		for name, holder in icons do
			holder.Visible = name == bestName
		end
		pill:SetAttribute("Affordable", state.cash >= bestCost)
		-- volle Tasche geht vor: erst verkaufen, dann kaufen
		if state.currentWeight >= 0.85 * math.max(1, state.maxWeight) then
			bar.Size = UDim2.fromScale(1, 1)
			for name, holder in icons do
				holder.Visible = name == "Tasche"
			end
			-- mit Kern im Beutel ist das Dock das Ziel, nicht der Verkauf
			local hasCore = false
			for _, item in ipairs(state.carriedItems) do
				if item.isCore then
					hasCore = true
					break
				end
			end
			label.Text = if hasCore then "Kern zum Dock!" else "Ab zum Verkauf!"
			return
		end
		label.Text = if state.cash >= bestCost
			then string.format("Upgrade: %s — $%s", bestName, WindowKit.money(bestCost))
			else string.format(
				"Ziel: %s — noch $%s",
				bestName,
				WindowKit.money(bestCost - state.cash)
			)
	end)
end

return NextGoalPill
