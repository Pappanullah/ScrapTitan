--!strict
-- Werkstatt-Fenster: Knopf neben der Karte, Taste H. Eigenes ScreenGui, damit MainHud unberuehrt bleibt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GearConfig = require(Shared:WaitForChild("config"):WaitForChild("GearConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local ui = script.Parent.Parent:WaitForChild("ui")
local UiTheme = require(ui:WaitForChild("UiTheme"))
local UiKit = require(ui:WaitForChild("UiKit"))
local WindowKit = require(ui:WaitForChild("hud"):WaitForChild("WindowKit"))

local GearController = {}

local COLORS = UiTheme.COLORS

-- Bild je Ausruestungsteil (UiKit.icon, sonst gezeichnetes Ersatzsymbol)
local PIECE_ICON: { [string]: string } = {
	blade = "Saege",
	pack = "RucksackStufe1",
	boots = "Stiefel",
	helmet = "Helm",
	armor = "Weste",
	charm = "Magnet",
}

-- Bild je Material: dieselben Symbole in der Vorratsleiste und in den Kosten
local MATERIAL_ICON: { [string]: string } = {
	gear = "ZahnradRessource",
	sand = "SandMaterial",
	moor = "MoorMaterial",
	boss = "BossSplitter",
}

type CostParts = {
	holder: Frame,
	price: TextLabel,
	gearIcon: GuiObject,
	gearCount: TextLabel,
	materialIcon: GuiObject,
	materialCount: TextLabel,
}

-- Kosten im Kaufknopf als kleine Bilder mit Zahl statt Fliesstext: Preis oben, Zutaten darunter
local function _buildCost(button: TextButton, materialId: string): CostParts
	local small = UiTheme.isSmallScreen()
	local priceH = if small then 22 else 26
	local iconSize = if small then 20 else 24
	local holder = Instance.new("Frame")
	holder.Name = "Cost"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	holder.ZIndex = 40
	holder.Parent = button
	local price = Instance.new("TextLabel")
	price.Name = "Price"
	price.BackgroundTransparency = 1
	price.Position = UDim2.fromOffset(4, 2)
	price.Size = UDim2.new(1, -8, 0, priceH)
	price.Font = Enum.Font.FredokaOne
	price.TextSize = if small then 17 else 20
	price.TextColor3 = COLORS.TEXT_MAIN
	price.TextStrokeColor3 = COLORS.OUTLINE
	price.TextStrokeTransparency = 0.3
	price.ZIndex = 41
	price.Parent = holder
	local line = Instance.new("Frame")
	line.Name = "Ingredients"
	line.BackgroundTransparency = 1
	line.Position = UDim2.fromOffset(0, priceH + 2)
	line.Size = UDim2.new(1, 0, 1, -(priceH + 4))
	line.ZIndex = 40
	line.Parent = holder
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = line
	local function ingredient(order: number, iconId: string): (GuiObject, TextLabel)
		local icon = UiKit.icon(line, MATERIAL_ICON[iconId] or "Muenze", "CutterPower", iconSize)
		icon.LayoutOrder = order * 2 - 1
		icon.ZIndex = 41
		local count = Instance.new("TextLabel")
		count.Name = "Count_" .. iconId
		count.LayoutOrder = order * 2
		count.BackgroundTransparency = 1
		count.AutomaticSize = Enum.AutomaticSize.X
		count.Size = UDim2.fromOffset(0, iconSize)
		count.Font = Enum.Font.FredokaOne
		count.TextSize = if small then 16 else 19
		count.TextColor3 = COLORS.TEXT_MAIN
		count.TextStrokeColor3 = COLORS.OUTLINE
		count.TextStrokeTransparency = 0.3
		count.ZIndex = 41
		count.Parent = line
		return icon, count
	end
	local gearIcon, gearCount = ingredient(1, "gear")
	-- Abstand zwischen den beiden Zutaten
	local gap = Instance.new("UIPadding")
	gap.PaddingRight = UDim.new(0, 8)
	gap.Parent = gearCount
	local materialIcon, materialCount = ingredient(2, materialId)
	return {
		holder = holder,
		price = price,
		gearIcon = gearIcon,
		gearCount = gearCount,
		materialIcon = materialIcon,
		materialCount = materialCount,
	}
end

-- Slot-Rahmen in Seltenheitsfarbe mit Teil-Symbol; wird bei jedem Stand neu gesetzt
local function _setSlot(row: Frame, pieceId: string, level: number, size: number): ()
	local old = row:FindFirstChild("SlotHolder")
	if old then
		old:Destroy()
	end
	local slot = UiKit.slot(row, if level > 0 then GearConfig.RARITY[level] else "Leer")
	slot.Name = "SlotHolder"
	slot.Size = UDim2.fromOffset(size, size)
	slot.Position = UDim2.new(0, 6, 0.5, -size / 2)
	local icon = UiKit.icon(slot, PIECE_ICON[pieceId] or "Hammer", "CutterPower", size - 14)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
end

function GearController.init(): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "GearGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 41
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local shell = UiTheme.createModalShell(
		gui,
		"WERKSTATT",
		COLORS.ACCENT_AMBER,
		UDim2.fromOffset(UiTheme.phoneSize(860, 580), UiTheme.phoneSize(540, 340))
	)
	local body = shell.body
	local stockH = UiTheme.phoneSize(46, 40)

	local stock = WindowKit.label(body, "", UiTheme.phoneSize(20, 16), 0, stockH)
	stock.Size = UDim2.new(1, 0, 0, stockH)
	stock.TextScaled = true
	local stockLimit = Instance.new("UITextSizeConstraint")
	stockLimit.MaxTextSize = UiTheme.phoneSize(20, 17)
	stockLimit.Parent = stock

	-- Vorrat als Bild und Zahl je Material, der Name klein darunter; ohne Bilder bleibt der Text
	local chipCounts: { [string]: TextLabel } = {}
	local useChips = UiKit.image("Icon_14_ZahnradRessource") ~= nil
	if useChips then
		local chips = Instance.new("Frame")
		chips.Name = "Vorrat"
		chips.BackgroundTransparency = 1
		chips.Size = UDim2.new(1, 0, 0, stockH)
		chips.ZIndex = 34
		chips.Parent = body
		local chipLayout = Instance.new("UIListLayout")
		chipLayout.FillDirection = Enum.FillDirection.Horizontal
		chipLayout.SortOrder = Enum.SortOrder.LayoutOrder
		chipLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		chipLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		chipLayout.Padding = UDim.new(0, UiTheme.phoneSize(18, 6))
		chipLayout.Parent = chips
		for order, material in GearConfig.MATERIALS do
			local chip = Instance.new("Frame")
			chip.Name = material.id
			chip.LayoutOrder = order
			chip.BackgroundTransparency = 1
			chip.Size = UDim2.fromOffset(UiTheme.phoneSize(150, 112), stockH)
			chip.Parent = chips
			local icon =
				UiKit.icon(chip, MATERIAL_ICON[material.id] or "Muenze", "CutterPower", stockH - 4)
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.fromScale(0, 0.5)
			local textX = stockH + 2
			local count = WindowKit.label(chip, "0", UiTheme.phoneSize(22, 18), 0, 0)
			count.Position = UDim2.fromOffset(textX, 0)
			count.Size = UDim2.new(1, -textX, 0.58, 0)
			count.TextXAlignment = Enum.TextXAlignment.Left
			count.TextColor3 = material.color
			count.TextStrokeTransparency = 0
			count.TextStrokeColor3 = COLORS.OUTLINE
			chipCounts[material.id] = count
			-- Materialname aus den Daten (die Sprachschicht uebersetzt ihn wie bisher)
			local name = WindowKit.label(chip, material.name, UiTheme.phoneSize(14, 12), 0, 0)
			name.Position = UDim2.new(0, textX, 0.56, 0)
			name.Size = UDim2.new(1, -textX, 0.44, 0)
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.TextYAlignment = Enum.TextYAlignment.Top
			name.TextColor3 = COLORS.TEXT_DIM
			name.TextScaled = true
			name.TextWrapped = false
			local nameLimit = Instance.new("UITextSizeConstraint")
			nameLimit.MaxTextSize = UiTheme.phoneSize(15, 12)
			nameLimit.MinTextSize = 8
			nameLimit.Parent = name
		end
	end

	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(0, stockH + 4)
	list.Size = UDim2.new(1, 0, 1, -(stockH + 4))
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 8
	list.ZIndex = 34
	list.Parent = body
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	WindowKit.scrollHint(list)

	local rowH = UiTheme.phoneSize(70, 62)
	local rows: {
		[string]: { title: TextLabel, detail: TextLabel, button: TextButton, cost: CostParts },
	} =
		{}
	for index, piece in GearConfig.PIECES do
		local row = WindowKit.box(list, COLORS.BG_CARD)
		row.Name = piece.id
		row.LayoutOrder = index
		row.Size = UDim2.new(1, -12, 0, rowH)
		WindowKit.outline(row)
		local function text(y: number, color: Color3): TextLabel
			local label = WindowKit.label(row, "", 16, 0, 0)
			label.Position = UDim2.new(0, rowH + 4, y, 2)
			label.Size = UDim2.new(1, -(UiTheme.phoneSize(230, 214) + 16 + rowH), 0.5, -4)
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextColor3 = color
			label.TextScaled = true
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = UiTheme.phoneSize(22, 18)
			limit.Parent = label
			return label
		end
		local title = text(0, COLORS.TEXT_MAIN)
		local detail = text(0.5, COLORS.TEXT_DIM)
		local button = WindowKit.button(row, "", COLORS.ACCENT_SUCCESS)
		button.AnchorPoint = Vector2.new(1, 0.5)
		button.Position = UDim2.new(1, -8, 0.5, 0)
		button.Size = UDim2.fromOffset(UiTheme.phoneSize(224, 208), rowH - 8)
		-- feste Groesse statt TextScaled: zwei Zeilen wurden am Handy auf etwa 11 px geschrumpft
		button.TextScaled = false
		button.TextSize = UiTheme.phoneSize(18, 15)
		button.Activated:Connect(function()
			Remotes.get("GearAction"):FireServer("upgrade", piece.id)
		end)
		local cost = _buildCost(button, piece.material)
		rows[piece.id] = { title = title, detail = detail, button = button, cost = cost }
	end

	Remotes.get("GearState").OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" then
			return
		end
		local have = payload.materials
		local parts = {}
		for _, material in GearConfig.MATERIALS do
			table.insert(parts, string.format("%s: %d", material.name, have[material.id] or 0))
		end
		if payload.setBonus > 0 then
			table.insert(parts, string.format("Set-Bonus: +%d%% Geld", payload.setBonus * 100))
		end
		if useChips then
			for id, label in chipCounts do
				label.Text = tostring(have[id] or 0)
			end
			stock.Text = if payload.setBonus > 0
				then string.format("Set-Bonus: +%d%% Geld", payload.setBonus * 100)
				else ""
			stock.Visible = payload.setBonus > 0
		else
			stock.Text = table.concat(parts, "   ")
		end
		for _, entry in payload.pieces do
			local piece = GearConfig.BY_ID[entry.id]
			local row = rows[entry.id]
			if not piece or not row then
				continue
			end
			local level = entry.level
			_setSlot(row.title.Parent :: Frame, entry.id, level, rowH - 10)
			local factor = if piece.perLevel < 1 then 100 else 1
			local function effect(at: number): string
				return string.format(piece.text, math.floor(piece.perLevel * at * factor + 0.5))
			end
			row.title.Text = if level > 0
				then string.format("%s (%s)", piece.name, GearConfig.RARITY[level])
				else piece.name
			row.title.TextColor3 = if level > 0
				then GearConfig.RARITY_COLOR[level]
				else COLORS.TEXT_MAIN
			local cost = row.cost
			if entry.cash then
				row.detail.Text = "Naechste Stufe: " .. effect(level + 1)
				-- Kosten als Bild und Zahl; fehlende Mengen rot. Daten kommen schon mit dem Stand.
				local haveGear = have.gear or 0
				local haveMaterial = have[piece.material] or 0
				local cashOk = payload.cash >= entry.cash
				local gearOk = haveGear >= entry.gear
				local materialOk = haveMaterial >= entry.amount
				row.button.Text = ""
				cost.holder.Visible = true
				cost.price.Text = "$" .. WindowKit.money(entry.cash)
				cost.price.TextColor3 = if cashOk then COLORS.TEXT_MAIN else COLORS.ACCENT_DANGER
				cost.gearCount.Text = tostring(entry.gear)
				cost.gearCount.TextColor3 = if gearOk
					then COLORS.TEXT_MAIN
					else COLORS.ACCENT_DANGER
				cost.materialCount.Text = tostring(entry.amount)
				cost.materialCount.TextColor3 = if materialOk
					then COLORS.TEXT_MAIN
					else COLORS.ACCENT_DANGER
				local enough = cashOk and gearOk and materialOk
				-- nicht bezahlbar: grauer, flacher Knopf; die rote Zahl zeigt, was fehlt
				row.button.BackgroundColor3 = if enough
					then COLORS.ACCENT_SUCCESS
					else COLORS.BG_ELEVATED
				row.button.TextColor3 = COLORS.TEXT_MAIN
			else
				row.detail.Text = effect(level)
				cost.holder.Visible = false
				row.button.Text = "Voll ausgebaut"
				row.button.BackgroundColor3 = COLORS.BG_ELEVATED
				row.button.TextColor3 = COLORS.TEXT_MAIN
			end
		end
	end)

	local function toggle(): ()
		if shell.isVisible() then
			shell.setVisible(false)
		else
			shell.setVisible(true)
			Remotes.get("GearAction"):FireServer("state")
		end
	end

	local open = Instance.new("TextButton")
	open.Name = "GearOpenButton"
	local tileW, tileH = UiKit.navTileSize()
	open.AnchorPoint = Vector2.new(0, 0.5)
	open.Position = UDim2.new(0, 12 + tileW, 0.5, 64)
	UiTheme.placeByOrientation(open, UDim2.fromOffset(12 + tileW, 312))
	open.Size = UDim2.fromOffset(tileW, tileH)
	open.BackgroundColor3 = COLORS.ACCENT_AMBER
	open.Font = Enum.Font.FredokaOne
	open.Text = "GEAR"
	open.TextScaled = true
	open.TextColor3 = COLORS.BG_VOID
	open.TextStrokeColor3 = COLORS.TEXT_MAIN
	open.TextStrokeTransparency = 0.5
	open.ZIndex = 10
	open.Parent = UiTheme.sideLayer("GearButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 12)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 20
	limit.Parent = open
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)
	pad.Parent = open
	UiKit.skinExisting(open, "Pille")
	open.Size = UDim2.fromOffset(tileW, tileH)
	UiKit.iconTile(open, "18_Ruestung", UiKit.navTileIconSize())
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("StudsUi")).swapTileIcon(
		open,
		"sym_menue_02"
	)
	UiTheme.revealAfterFirstTitan(open)
	open.Activated:Connect(toggle)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == Enum.KeyCode.H then
			toggle()
		end
	end)
end

return GearController
