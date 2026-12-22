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
	local stockH = UiTheme.phoneSize(40, 34)

	local stock = WindowKit.label(body, "", UiTheme.phoneSize(20, 16), 0, stockH)
	stock.Size = UDim2.new(1, 0, 0, stockH)
	stock.TextScaled = true
	local stockLimit = Instance.new("UITextSizeConstraint")
	stockLimit.MaxTextSize = UiTheme.phoneSize(20, 17)
	stockLimit.Parent = stock

	-- Vorrat als Bild und Zahl je Material; ohne Bilder bleibt der Text
	local MATERIAL_ICON: { [string]: string } = {
		gear = "ZahnradRessource",
		sand = "SandMaterial",
		moor = "MoorMaterial",
		boss = "BossSplitter",
	}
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
		chipLayout.Padding = UDim.new(0, UiTheme.phoneSize(22, 10))
		chipLayout.Parent = chips
		for order, material in GearConfig.MATERIALS do
			local chip = Instance.new("Frame")
			chip.Name = material.id
			chip.LayoutOrder = order
			chip.BackgroundTransparency = 1
			chip.Size = UDim2.fromOffset(UiTheme.phoneSize(110, 82), stockH)
			chip.Parent = chips
			local icon =
				UiKit.icon(chip, MATERIAL_ICON[material.id] or "Muenze", "CutterPower", stockH - 2)
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.fromScale(0, 0.5)
			local count = WindowKit.label(chip, "0", UiTheme.phoneSize(22, 18), 0, stockH)
			count.Position = UDim2.fromOffset(stockH + 2, 0)
			count.Size = UDim2.new(1, -(stockH + 2), 1, 0)
			count.TextXAlignment = Enum.TextXAlignment.Left
			count.TextColor3 = material.color
			chipCounts[material.id] = count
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
	local rows: { [string]: { title: TextLabel, detail: TextLabel, button: TextButton } } = {}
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
		rows[piece.id] = { title = title, detail = detail, button = button }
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
			if entry.cash then
				row.detail.Text = "Naechste Stufe: " .. effect(level + 1)
				local materialName = piece.material
				for _, material in GearConfig.MATERIALS do
					if material.id == piece.material then
						materialName = material.name
					end
				end
				row.button.Text = string.format(
					"$%s\n%d Zahnraeder, %d %s",
					WindowKit.money(entry.cash),
					entry.gear,
					entry.amount,
					materialName
				)
				local enough = payload.cash >= entry.cash
					and (have.gear or 0) >= entry.gear
					and (have[piece.material] or 0) >= entry.amount
				row.button.BackgroundColor3 = if enough
					then COLORS.ACCENT_SUCCESS
					else COLORS.BG_ELEVATED
				row.button.TextColor3 = COLORS.TEXT_MAIN
			else
				row.detail.Text = effect(level)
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
	open.AnchorPoint = Vector2.new(0, 0.5)
	open.Position = UDim2.new(0, UiTheme.phoneSize(96, 74), 0.5, 64)
	UiTheme.placeByOrientation(open, UDim2.fromOffset(UiTheme.phoneSize(96, 74), 312))
	open.Size = UDim2.fromOffset(UiTheme.phoneSize(84, 62), UiTheme.phoneSize(52, 48))
	open.BackgroundColor3 = COLORS.ACCENT_AMBER
	open.Font = Enum.Font.FredokaOne
	open.Text = "GEAR"
	open.TextScaled = true
	open.TextColor3 = COLORS.BG_VOID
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
	open.Size = UDim2.fromOffset(UiTheme.phoneSize(84, 62), UiTheme.phoneSize(62, 58))
	UiKit.iconTile(open, "18_Ruestung", UiTheme.phoneSize(34, 28))
	UiTheme.revealAfterFirstTitan(open)
	open.Activated:Connect(toggle)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == Enum.KeyCode.H then
			toggle()
		end
	end)
end

return GearController
