--!strict
-- Weltausbau W7: Fenster SAMMLUNG mit Begleitern, Gegner-Buch und Erfolgen. Eigenes ScreenGui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local BossConfig = require(Shared:WaitForChild("config"):WaitForChild("BossConfig"))
local EnemyConfig = require(Shared:WaitForChild("config"):WaitForChild("EnemyConfig"))
local PetConfig = require(Shared:WaitForChild("config"):WaitForChild("PetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local StudsUiKit =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("StudsUiKit"))
local WindowKit =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("WindowKit"))

local CollectionController = {}

local COLORS = UiTheme.COLORS

type State = {
	pets: { [string]: number },
	active: string?,
	titans: number,
	cash: number,
	materials: { [string]: number },
	counts: { [string]: number },
	open: { { id: string, value: number } },
	done: number,
	total: number,
}

local MATERIAL_NAMES: { [string]: string } =
	{ gear = "Zahnrad", sand = "Sand", moor = "Moor", boss = "Splitter" }

local function _list(parent: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(0, 58)
	list.Size = UDim2.new(1, 0, 1, -58)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 8
	list.ZIndex = 34
	list.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	return list
end

local function _row(
	list: ScrollingFrame,
	order: number,
	height: number,
	buttonWidth: number,
	leftPad: number?
): (Frame, TextLabel, TextLabel)
	local pad = leftPad or 10
	local row = WindowKit.box(list, COLORS.BG_CARD)
	row.LayoutOrder = order
	row.Size = UDim2.new(1, -12, 0, height)
	WindowKit.outline(row)
	local function text(y: number, color: Color3): TextLabel
		local label = WindowKit.label(row, "", 16, 0, 0)
		label.Position = UDim2.new(0, pad, y, 2)
		label.Size = UDim2.new(1, -(buttonWidth + pad + 14), 0.5, -4)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = color
		label.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = UiTheme.phoneSize(20, 17)
		limit.Parent = label
		return label
	end
	return row, text(0, COLORS.TEXT_MAIN), text(0.5, COLORS.TEXT_DIM)
end

function CollectionController.init(): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "CollectionGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 42
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local shell = UiTheme.createModalShell(
		gui,
		"SAMMLUNG",
		COLORS.ACCENT_MAGENTA,
		UDim2.fromOffset(UiTheme.phoneSize(860, 580), UiTheme.phoneSize(540, 340))
	)
	local body = shell.body

	local pages: { Frame } = {}
	for i = 1, 3 do
		local page = Instance.new("Frame")
		page.BackgroundTransparency = 1
		page.Size = UDim2.fromScale(1, 1)
		page.ZIndex = 33
		page.Visible = i == 1
		page.Parent = body
		pages[i] = page
	end

	local state: State? = nil
	local painters: { () -> () } = {}

	-- Begleiter (8 individuelle Paket-6-Icons + Beste ausruesten Button)
	local PET_ICONS: { [string]: string } = {
		Zahni = "icon_pet_zahni",
		Packo = "icon_pet_packo",
		Flitz = "icon_pet_flitz",
		Schnippi = "icon_pet_schnippi",
		Herzi = "icon_pet_herzi",
		Jaeger = "icon_pet_jaeger",
		Schildi = "icon_pet_schildi",
		Goldi = "icon_pet_goldi",
	}
	local bestBtn = WindowKit.button(pages[1], "Beste ausrüsten", COLORS.ACCENT_SUCCESS)
	bestBtn.Name = "EquipBestPetBtn"
	bestBtn.AnchorPoint = Vector2.new(1, 0)
	bestBtn.Position = UDim2.new(1, -6, 0, 56)
	bestBtn.Size = UDim2.fromOffset(UiTheme.phoneSize(188, 150), 36)
	bestBtn.TextSize = UiTheme.phoneSize(16, 14)
	bestBtn.ZIndex = 38
	StudsUiKit.applyButtonGloss(bestBtn, 0.65)
	StudsUiKit.attachMotion(bestBtn)
	bestBtn.Activated:Connect(function()
		if not state then
			return
		end
		local bestId: string? = nil
		local bestScore = -1
		for idx, def in ipairs(PetConfig.LIST) do
			local lvl = state.pets[def.id] or 0
			if lvl > 0 then
				local score = idx * 100 + lvl
				if score > bestScore then
					bestScore = score
					bestId = def.id
				end
			end
		end
		if bestId then
			Remotes.get("PetAction"):FireServer("equip", bestId)
		end
	end)

	local petList = _list(pages[1])
	petList.Position = UDim2.fromOffset(0, 96)
	petList.Size = UDim2.new(1, 0, 1, -96)
	local rowH = UiTheme.phoneSize(70, 62)
	local width = UiTheme.phoneSize(150, 118)
	for index, def in PetConfig.LIST do
		local row, title, detail = _row(petList, index, rowH, width * 2 + 8, 56)
		local badge = WindowKit.box(row, def.color)
		badge.AnchorPoint = Vector2.new(0, 0.5)
		badge.Position = UDim2.new(0, 8, 0.5, 0)
		badge.Size = UDim2.fromOffset(42, 42)
		badge.ZIndex = 35
		WindowKit.outline(badge)
		StudsUiKit.createIcon(
			badge,
			PET_ICONS[def.id] or "icon_pets",
			UDim2.fromOffset(36, 36),
			UDim2.fromOffset(3, 3),
			36
		)
		local activeStamp = StudsUiKit.createCheckmark(
			badge,
			UDim2.fromOffset(18, 18),
			UDim2.new(1, -12, 0, -4),
			38
		)
		activeStamp.Visible = false
		local function action(x: number, name: string): TextButton
			local button = WindowKit.button(row, "", COLORS.ACCENT_SUCCESS)
			button.Name = name .. "_" .. def.id
			button.Position = UDim2.new(1, x, 0, 6)
			button.Size = UDim2.new(0, width, 1, -12)
			button.TextSize = UiTheme.phoneSize(18, 15)
			StudsUiKit.applyButtonGloss(button, 0.7)
			StudsUiKit.attachMotion(button)
			button.Activated:Connect(function()
				if button.Active then
					Remotes.get("PetAction"):FireServer(name, def.id)
				end
			end)
			return button
		end
		local equip = action(-(width * 2 + 8), "equip")
		local feed = action(-width - 4, "feed")
		table.insert(painters, function()
			local s = state
			local level = s and s.pets[def.id] or 0
			local per = if def.percent
				then string.format("+%d%% %s", math.round(def.perLevel * 100), def.label)
				else string.format("+%g %s", def.perLevel, def.label)
			title.Text = if level > 0
				then string.format("%s  Stufe %d", def.name, level)
				else def.name
			title.TextColor3 = def.color
			local price, material, amount = PetConfig.cost(def, level)
			detail.Text = if price
				then string.format(
					"%s je Stufe - %d %s",
					per,
					amount,
					MATERIAL_NAMES[material] or material
				)
				else per .. " je Stufe"
			equip.Visible = level > 0
			equip.Active = level > 0
			local isActive = s ~= nil and s.active == def.id
			activeStamp.Visible = isActive
			equip.Text = if isActive then "Dabei" else "Mitnehmen"
			equip.BackgroundColor3 = if isActive then COLORS.BG_ELEVATED else COLORS.ACCENT_CYAN
			local locked = level == 0 and (not s or s.titans < def.needTitans)
			local can = s ~= nil
				and price ~= nil
				and not locked
				and s.cash >= price
				and (s.materials[material] or 0) >= amount
			feed.Active = price ~= nil and not locked
			feed.BackgroundColor3 = if can then COLORS.ACCENT_SUCCESS else COLORS.BG_ELEVATED
			feed.Text = if not price
				then "MAX"
				elseif locked then string.format("ab %d Titanen", def.needTitans)
				else (if level == 0 then "Holen $" else "Futter $") .. WindowKit.money(price)
		end)
	end

	-- Gegner-Buch
	local bookList = _list(pages[2])
	local entries: { { key: string, name: string, color: Color3 } } = {}
	for _, def in BossConfig.LIST do
		table.insert(entries, { key = "bosswin_" .. def.id, name = def.name, color = def.accent })
	end
	for _, def in EnemyConfig.LIST do
		table.insert(entries, { key = "kill_" .. def.id, name = def.name, color = def.accent })
	end
	for index, entry in entries do
		local row, title, detail = _row(bookList, index, UiTheme.phoneSize(56, 48), 0, 50)
		local isBoss = string.sub(entry.key, 1, 8) == "bosswin_"
		local badge = WindowKit.box(row, StudsUiKit.PALETTE.BG_PANEL)
		badge.AnchorPoint = Vector2.new(0, 0.5)
		badge.Position = UDim2.new(0, 8, 0.5, 0)
		badge.Size = UDim2.fromOffset(34, 34)
		badge.ZIndex = 35
		WindowKit.outline(badge)
		StudsUiKit.createIcon(
			badge,
			if isBoss then "icon_boss_kraken" else "icon_combo_flame",
			UDim2.fromOffset(26, 26),
			UDim2.fromOffset(4, 4),
			36
		)
		title.TextColor3 = entry.color
		table.insert(painters, function()
			local count = state and state.counts[entry.key] or 0
			-- unbekannt bleibt geheim, bis man ihn einmal besiegt hat
			title.Text = if count > 0 then entry.name else "???"
			detail.Text = if count > 0
				then string.format("Besiegt: %d", count)
				else "Noch nicht besiegt"
		end)
	end

	-- Erfolge: die naechsten zuerst
	local goalList = _list(pages[3])
	local totalRow, total, totalDetail = _row(goalList, 0, UiTheme.phoneSize(56, 48), 0, 50)
	local totalBadge = WindowKit.box(totalRow, StudsUiKit.PALETTE.BG_PANEL)
	totalBadge.AnchorPoint = Vector2.new(0, 0.5)
	totalBadge.Position = UDim2.new(0, 8, 0.5, 0)
	totalBadge.Size = UDim2.fromOffset(34, 34)
	totalBadge.ZIndex = 35
	WindowKit.outline(totalBadge)
	StudsUiKit.createIcon(
		totalBadge,
		"icon_leaderboard",
		UDim2.fromOffset(26, 26),
		UDim2.fromOffset(4, 4),
		36
	)
	table.insert(painters, function()
		total.Text = if state
			then string.format("★ %d von %d geschafft", state.done, state.total)
			else ""
		totalDetail.Text = "Die naechsten Ziele"
	end)
	local reward = UiTheme.phoneSize(110, 90)
	for index = 1, 30 do
		local row, title, detail = _row(goalList, index, UiTheme.phoneSize(62, 54), reward)
		local pay = WindowKit.label(row, "", 18, 0, 0)
		pay.Position = UDim2.new(1, -reward - 4, 0, 0)
		pay.Size = UDim2.new(0, reward, 1, 0)
		pay.TextColor3 = COLORS.ACCENT_GOLD
		pay.TextStrokeTransparency = 0.15
		table.insert(painters, function()
			local goal = state and state.open[index]
			local def = goal and AchievementConfig.get(goal.id)
			row.Visible = def ~= nil
			if goal and def and def.need then
				title.Text = def.name
				detail.Text = string.format("%s  (%d/%d)", def.desc, goal.value, def.need)
				pay.Text = "+$" .. WindowKit.money(def.cashReward)
			end
		end)
	end

	local function paint(): ()
		for _, painter in painters do
			painter()
		end
	end

	local choose = WindowKit.tabs(
		body,
		{ "BEGLEITER", "GEGNER", "ERFOLGE" },
		COLORS.ACCENT_MAGENTA,
		function(index: number)
			for i, page in pages do
				page.Visible = i == index
			end
		end
	)

	Remotes.get("PetState").OnClientEvent:Connect(function(payload: State)
		state = payload
		if shell.isVisible() then
			paint()
		end
	end)

	local small = UiTheme.isSmallScreen()
	local open = Instance.new("TextButton")
	open.Name = "CollectionOpenButton"
	open.AnchorPoint = if small then Vector2.new(0, 0.5) else Vector2.new(0, 1)
	open.Position = if small then UDim2.new(0, 200, 0.5, 64) else UDim2.new(0, 214, 1, -12)
	open.Size = if small then UDim2.fromOffset(92, 48) else UDim2.fromOffset(96, 44)
	open.BackgroundColor3 = COLORS.ACCENT_MAGENTA
	open.Font = Enum.Font.FredokaOne
	open.Text = "BOOK"
	open.TextSize = 18
	open.TextColor3 = COLORS.TEXT_MAIN
	open.TextStrokeTransparency = 0.2
	open.AutoButtonColor = false
	open.Parent = UiTheme.sideLayer("CollectionButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 14)
	local bookPad = Instance.new("UIPadding")
	bookPad.PaddingLeft = UDim.new(0, 28)
	bookPad.Parent = open
	local bookIc = StudsUiKit.createIcon(open, "icon_index", UDim2.fromOffset(24, 24), nil, 12)
	bookIc.AnchorPoint = Vector2.new(0, 0.5)
	bookIc.Position = UDim2.new(0, -22, 0.5, 0)
	StudsUiKit.addOutline(open, 3)
	StudsUiKit.applyButtonGloss(open, 0.72)
	StudsUiKit.attachMotion(open)
	open.Activated:Connect(function()
		choose(1)
		shell.setVisible(true)
		paint()
		Remotes.get("PetAction"):FireServer("state")
	end)
end

return CollectionController
