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
local WindowKit = require(ui:WaitForChild("hud"):WaitForChild("WindowKit"))
local StudsUiKit = require(ui:WaitForChild("hud"):WaitForChild("StudsUiKit"))

local GearController = {}

local COLORS = UiTheme.COLORS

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

	local stockBar = WindowKit.box(body, StudsUiKit.PALETTE.BG_PANEL)
	stockBar.Name = "StockBar"
	stockBar.Size = UDim2.new(1, 0, 0, stockH)
	stockBar.ZIndex = 34
	WindowKit.outline(stockBar)
	local MAT_ICON_MAP: { [string]: string } = {
		gear = "icon_mat_gear",
		sand = "icon_mat_sand",
		moor = "icon_mat_bog",
		boss = "icon_mat_boss_shard",
	}
	local matLabels: { [string]: TextLabel } = {}
	local matCount = #GearConfig.MATERIALS
	for i, material in ipairs(GearConfig.MATERIALS) do
		local slot = Instance.new("Frame")
		slot.BackgroundTransparency = 1
		slot.Position = UDim2.fromScale((i - 1) / matCount, 0)
		slot.Size = UDim2.fromScale(1 / matCount, 1)
		slot.ZIndex = 35
		slot.Parent = stockBar
		StudsUiKit.createIcon(
			slot,
			MAT_ICON_MAP[material.id] or "icon_gear",
			UDim2.fromOffset(26, 26),
			UDim2.new(0, 10, 0.5, -13),
			36
		)
		local ml = WindowKit.label(slot, "0", UiTheme.phoneSize(15, 13), 0, stockH)
		ml.Position = UDim2.fromOffset(38, 0)
		ml.Size = UDim2.new(1, -42, 1, 0)
		ml.TextXAlignment = Enum.TextXAlignment.Left
		ml.TextWrapped = false
		ml.TextTruncate = Enum.TextTruncate.AtEnd
		ml.TextScaled = true
		local mlLimit = Instance.new("UITextSizeConstraint")
		mlLimit.MaxTextSize = UiTheme.phoneSize(15, 13)
		mlLimit.MinTextSize = 11
		mlLimit.Parent = ml
		ml.ZIndex = 36
		matLabels[material.id] = ml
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

	local GEAR_ICONS: { [string]: string } = {
		blade = "icon_cutter_t3",
		gloves = "icon_cutter_t2",
		armor = "icon_shield",
		boots = "icon_boost_speed",
		bag = "icon_backpack",
		magnet = "icon_magnet",
	}
	local rowH = UiTheme.phoneSize(70, 62)
	local rows: { [string]: { title: TextLabel, detail: TextLabel, button: TextButton } } = {}
	for index, piece in GearConfig.PIECES do
		local row = WindowKit.box(list, COLORS.BG_CARD)
		row.Name = piece.id
		row.LayoutOrder = index
		row.Size = UDim2.new(1, -12, 0, rowH)
		WindowKit.outline(row)
		local badge = WindowKit.box(row, StudsUiKit.PALETTE.BG_PANEL)
		badge.AnchorPoint = Vector2.new(0, 0.5)
		badge.Position = UDim2.new(0, 8, 0.5, 0)
		badge.Size = UDim2.fromOffset(40, 40)
		badge.ZIndex = 35
		WindowKit.outline(badge)
		StudsUiKit.createIcon(
			badge,
			GEAR_ICONS[piece.id] or "icon_gear",
			UDim2.fromOffset(32, 32),
			UDim2.fromOffset(4, 4),
			36
		)
		local function text(y: number, color: Color3): TextLabel
			local label = WindowKit.label(row, "", 16, 0, 0)
			label.Position = UDim2.new(0, 56, y, 2)
			label.Size = UDim2.new(1, -(UiTheme.phoneSize(230, 190) + 64), 0.5, -4)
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
		button.Size = UDim2.fromOffset(UiTheme.phoneSize(224, 184), rowH - 12)
		button.TextScaled = true
		StudsUiKit.applyButtonGloss(button, 0.7)
		StudsUiKit.attachMotion(button)
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = UiTheme.phoneSize(18, 16)
		limit.Parent = button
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
		for _, material in GearConfig.MATERIALS do
			local ml = matLabels[material.id]
			if ml then
				ml.Text = string.format("%s: %d", material.name, have[material.id] or 0)
			end
		end
		for _, entry in payload.pieces do
			local piece = GearConfig.BY_ID[entry.id]
			local row = rows[entry.id]
			if not piece or not row then
				continue
			end
			local level = entry.level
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
				row.button.Text = "✓ Voll ausgebaut"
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

	local small = UiTheme.isSmallScreen()
	local open = Instance.new("TextButton")
	open.Name = "GearOpenButton"
	open.AnchorPoint = if small then Vector2.new(0, 0.5) else Vector2.new(0, 1)
	open.Position = if small then UDim2.new(0, 102, 0.5, 64) else UDim2.new(0, 112, 1, -12)
	open.Size = if small then UDim2.fromOffset(92, 52) else UDim2.fromOffset(96, 44)
	open.BackgroundColor3 = COLORS.ACCENT_AMBER
	open.Font = Enum.Font.FredokaOne
	open.Text = "GEAR"
	open.TextSize = 18
	open.TextScaled = false
	open.TextColor3 = COLORS.BG_VOID
	open.AutoButtonColor = false
	open.ZIndex = 10
	open.Parent = UiTheme.sideLayer("GearButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 12)
	local gearPad = Instance.new("UIPadding")
	gearPad.PaddingLeft = UDim.new(0, 28)
	gearPad.Parent = open
	local gearIc = StudsUiKit.createIcon(open, "icon_gear", UDim2.fromOffset(24, 24), nil, 12)
	gearIc.AnchorPoint = Vector2.new(0, 0.5)
	gearIc.Position = UDim2.new(0, -22, 0.5, 0)
	StudsUiKit.addOutline(open, 3)
	StudsUiKit.applyButtonGloss(open, 0.72)
	StudsUiKit.attachMotion(open)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 20
	limit.Parent = open
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)
	pad.Parent = open
	open.Activated:Connect(toggle)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == Enum.KeyCode.H then
			toggle()
		end
	end)
end

return GearController
