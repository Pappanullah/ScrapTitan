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

	-- 2-Spalten-Pet-Studio (Referenz: mockup_03_pets_drones)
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
	local MAT_ICON_MAP: { [string]: string } = {
		gear = "icon_mat_gear",
		sand = "icon_mat_sand",
		moor = "icon_mat_bog",
		boss = "icon_mat_boss_shard",
	}
	local selectedPetId: string = PetConfig.LIST[1].id

	local bestBtn = WindowKit.button(pages[1], "Beste ausrüsten", COLORS.ACCENT_SUCCESS)
	bestBtn.Name = "EquipBestPetBtn"
	bestBtn.AnchorPoint = Vector2.new(1, 0)
	bestBtn.Position = UDim2.new(1, -6, 0, 56)
	bestBtn.Size = UDim2.fromOffset(UiTheme.phoneSize(188, 150), 34)
	bestBtn.TextSize = UiTheme.phoneSize(15, 13)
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
			selectedPetId = bestId
			Remotes.get("PetAction"):FireServer("equip", bestId)
		end
	end)

	-- Linkes Grid (8 Begleiter als kompakte Kacheln)
	local petGrid = Instance.new("ScrollingFrame")
	petGrid.Name = "PetGrid"
	petGrid.Position = UDim2.fromOffset(0, 96)
	petGrid.Size = UDim2.new(0.56, -6, 1, -96)
	petGrid.BackgroundTransparency = 1
	petGrid.BorderSizePixel = 0
	petGrid.CanvasSize = UDim2.new()
	petGrid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	petGrid.ScrollBarThickness = 6
	petGrid.ZIndex = 34
	petGrid.Parent = pages[1]
	local pLayout = Instance.new("UIGridLayout")
	pLayout.CellSize = UDim2.new(0.25, -8, 0, UiTheme.phoneSize(96, 82))
	pLayout.CellPadding = UDim2.fromOffset(8, 8)
	pLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pLayout.Parent = petGrid
	local pPad = Instance.new("UIPadding")
	pPad.PaddingLeft = UDim.new(0, 4)
	pPad.PaddingTop = UDim.new(0, 4)
	pPad.Parent = petGrid

	-- Rechte Detail-Vorschau-Karte
	local preview = WindowKit.box(pages[1], StudsUiKit.PALETTE.BG_CARD)
	preview.Name = "PetPreviewCard"
	preview.Position = UDim2.new(0.56, 6, 0, 96)
	preview.Size = UDim2.new(0.44, -10, 1, -96)
	preview.ZIndex = 34
	WindowKit.outline(preview)

	local pvHead = WindowKit.box(preview, COLORS.ACCENT_GOLD)
	pvHead.Position = UDim2.fromOffset(8, 8)
	pvHead.Size = UDim2.new(1, -16, 0, UiTheme.phoneSize(116, 86))
	pvHead.ClipsDescendants = true
	pvHead.ZIndex = 35
	WindowKit.outline(pvHead)
	local pvBurst = StudsUiKit.createSunburst(pvHead, Color3.new(1, 1, 1), 0.3, 35)
	local pvIcon = StudsUiKit.createIcon(
		pvHead,
		PET_ICONS[selectedPetId] or "icon_pets",
		UDim2.fromOffset(UiTheme.phoneSize(86, 66), UiTheme.phoneSize(86, 66)),
		nil,
		37
	)
	pvIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	pvIcon.Position = UDim2.fromScale(0.5, 0.5)

	local pvName =
		WindowKit.label(preview, "", UiTheme.phoneSize(22, 18), UiTheme.phoneSize(128, 96), 26)
	pvName.ZIndex = 36
	local pvStat =
		WindowKit.label(preview, "", UiTheme.phoneSize(16, 14), UiTheme.phoneSize(156, 120), 22)
	pvStat.TextColor3 = StudsUiKit.PALETTE.TEXT_DIM
	pvStat.ZIndex = 36

	local pvMatRow = Instance.new("Frame")
	pvMatRow.BackgroundTransparency = 1
	pvMatRow.Position = UDim2.fromOffset(10, UiTheme.phoneSize(184, 144))
	pvMatRow.Size = UDim2.new(1, -20, 0, 28)
	pvMatRow.ZIndex = 36
	pvMatRow.Parent = preview
	local pvMatIcon = StudsUiKit.createIcon(
		pvMatRow,
		"icon_mat_gear",
		UDim2.fromOffset(24, 24),
		UDim2.new(0.5, -56, 0.5, -12),
		37
	)
	local pvMatLbl = WindowKit.label(pvMatRow, "", 14, 0, 28)
	pvMatLbl.Position = UDim2.new(0.5, -26, 0, 0)
	pvMatLbl.Size = UDim2.new(0.5, 22, 1, 0)
	pvMatLbl.TextXAlignment = Enum.TextXAlignment.Left
	pvMatLbl.ZIndex = 37

	local pvEquip = WindowKit.button(preview, "", COLORS.ACCENT_CYAN)
	pvEquip.Name = "PreviewEquipBtn"
	pvEquip.Position = UDim2.new(0, 8, 1, -54)
	pvEquip.Size = UDim2.new(0.5, -12, 0, 46)
	pvEquip.TextSize = UiTheme.phoneSize(16, 14)
	pvEquip.ZIndex = 37
	StudsUiKit.applyButtonGloss(pvEquip, 0.7)
	StudsUiKit.attachMotion(pvEquip)
	pvEquip.Activated:Connect(function()
		if pvEquip.Active then
			Remotes.get("PetAction"):FireServer("equip", selectedPetId)
		end
	end)

	local pvFeed = WindowKit.button(preview, "", COLORS.ACCENT_SUCCESS)
	pvFeed.Name = "PreviewFeedBtn"
	pvFeed.Position = UDim2.new(0.5, 4, 1, -54)
	pvFeed.Size = UDim2.new(0.5, -12, 0, 46)
	pvFeed.TextSize = UiTheme.phoneSize(16, 14)
	pvFeed.ZIndex = 37
	StudsUiKit.applyButtonGloss(pvFeed, 0.7)
	StudsUiKit.attachMotion(pvFeed)
	pvFeed.Activated:Connect(function()
		if pvFeed.Active then
			Remotes.get("PetAction"):FireServer("feed", selectedPetId)
		end
	end)

	local tileStrokes: { [string]: UIStroke } = {}
	local tileLevels: { [string]: TextLabel } = {}
	local tileStamps: { [string]: ImageLabel } = {}

	local function refreshPreview(): ()
		local def = PetConfig.BY_ID[selectedPetId] or PetConfig.LIST[1]
		local s = state
		local level = s and s.pets[def.id] or 0
		pvHead.BackgroundColor3 = def.color
		pvBurst.ImageColor3 = def.color:Lerp(Color3.new(1, 1, 1), 0.5)
		pvIcon.Image = require(Shared:WaitForChild("config"):WaitForChild("AsphaltUiAssets")).get(
			PET_ICONS[def.id] or "icon_pets"
		)
		pvName.Text = if level > 0 then string.format("%s · Lv.%d", def.name, level) else def.name
		pvName.TextColor3 = def.color
		local per = if def.percent
			then string.format("+%d%% %s", math.round(def.perLevel * 100), def.label)
			else string.format("+%g %s", def.perLevel, def.label)
		pvStat.Text = per .. " / Lv"
		local price, material, amount = PetConfig.cost(def, level)
		if price then
			pvMatRow.Visible = true
			pvMatIcon.Image =
				require(Shared:WaitForChild("config"):WaitForChild("AsphaltUiAssets")).get(
					MAT_ICON_MAP[material] or "icon_mat_gear"
				)
			pvMatLbl.Text = string.format("%d %s", amount, MATERIAL_NAMES[material] or material)
		else
			pvMatRow.Visible = false
		end
		local isActive = s ~= nil and s.active == def.id
		pvEquip.Visible = level > 0
		pvEquip.Active = level > 0
		pvEquip.Text = if isActive then "Dabei" else "Mitnehmen"
		pvEquip.BackgroundColor3 = if isActive then COLORS.BG_ELEVATED else COLORS.ACCENT_CYAN
		local locked = level == 0 and (not s or s.titans < def.needTitans)
		local can = s ~= nil
			and price ~= nil
			and not locked
			and s.cash >= price
			and (s.materials[material] or 0) >= amount
		pvFeed.Active = price ~= nil and not locked
		pvFeed.BackgroundColor3 = if can then COLORS.ACCENT_SUCCESS else COLORS.BG_ELEVATED
		pvFeed.Text = if not price
			then "MAX"
			elseif locked then string.format("ab %d Titanen", def.needTitans)
			else (if level == 0 then "Holen $" else "Futter $") .. WindowKit.money(price)

		for id, st in tileStrokes do
			st.Color = if id == selectedPetId
				then StudsUiKit.PALETTE.ACCENT_GOLD
				else StudsUiKit.PALETTE.OUTLINE
			st.Thickness = if id == selectedPetId then 3.5 else 2.5
		end
	end

	for index, def in ipairs(PetConfig.LIST) do
		local tile = Instance.new("TextButton")
		tile.Name = "PetTile_" .. def.id
		tile.LayoutOrder = index
		tile.AutoButtonColor = false
		tile.BackgroundColor3 = def.color
		tile.BorderSizePixel = 0
		tile.Text = ""
		tile.ClipsDescendants = true
		tile.ZIndex = 35
		tile.Parent = petGrid
		Instance.new("UICorner", tile).CornerRadius = UDim.new(0, 12)
		local stroke = StudsUiKit.addOutline(tile, 2.5)
		tileStrokes[def.id] = stroke
		StudsUiKit.createSunburst(tile, def.color:Lerp(Color3.new(1, 1, 1), 0.4), 0.38, 35)
		StudsUiKit.createIcon(
			tile,
			PET_ICONS[def.id] or "icon_pets",
			UDim2.fromOffset(56, 56),
			UDim2.new(0.5, -28, 0, 8),
			37
		)
		local lvlLbl = WindowKit.label(tile, "Lv.0", 13, 0, 20)
		lvlLbl.AnchorPoint = Vector2.new(0.5, 1)
		lvlLbl.Position = UDim2.new(0.5, 0, 1, -4)
		lvlLbl.Size = UDim2.new(1, -6, 0, 20)
		lvlLbl.TextStrokeTransparency = 0.1
		lvlLbl.ZIndex = 38
		tileLevels[def.id] = lvlLbl
		local stamp =
			StudsUiKit.createCheckmark(tile, UDim2.fromOffset(22, 22), UDim2.new(1, -24, 0, 2), 39)
		stamp.Visible = false
		tileStamps[def.id] = stamp
		StudsUiKit.attachMotion(tile)
		tile.Activated:Connect(function()
			selectedPetId = def.id
			refreshPreview()
		end)
	end

	table.insert(painters, function()
		local s = state
		for _, def in ipairs(PetConfig.LIST) do
			local level = s and s.pets[def.id] or 0
			tileLevels[def.id].Text = if level > 0 then ("Lv." .. tostring(level)) else def.name
			tileStamps[def.id].Visible = s ~= nil and s.active == def.id
		end
		refreshPreview()
	end)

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
