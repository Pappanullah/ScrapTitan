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
local UiKit = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiKit"))
local WindowKit =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("WindowKit"))

local StudsUi = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("StudsUi"))
local ToyUi = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("ToyUi"))
local ToyWindow = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("ToyWindow"))
local BookToyView =
	require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("hud"):WaitForChild("BookToyView"))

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

-- Begleiter -> Roboterkopf (Icon_15_Begleiter1..8), nach Farbe des Begleiters gewaehlt
local PET_ICON: { [string]: string } = {
	Zahni = "Begleiter3",
	Packo = "Begleiter8",
	Flitz = "Begleiter1",
	Schnippi = "Begleiter5",
	Herzi = "Begleiter4",
	Jaeger = "Begleiter2",
	Schildi = "Begleiter7",
	Goldi = "Begleiter6",
}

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
	WindowKit.scrollHint(list)
	return list
end

local function _row(
	list: ScrollingFrame,
	order: number,
	height: number,
	buttonWidth: number
): (Frame, TextLabel, TextLabel)
	local row = WindowKit.box(list, COLORS.BG_CARD)
	row.LayoutOrder = order
	row.Size = UDim2.new(1, -12, 0, height)
	WindowKit.outline(row)
	-- Studs-Stil (Welle 9): Listenzeile mit Ring links; Text rueckt hinter den Ring
	local skinned = StudsUi.skin(row, "zeile_01", height) ~= nil
	local textX = if skinned then math.floor(height * 0.9) else 10
	local function text(y: number, color: Color3): TextLabel
		local label = WindowKit.label(row, "", 16, 0, 0)
		label.Position = UDim2.new(0, textX, y, 2)
		label.Size = UDim2.new(1, -(buttonWidth + 14 + textX), 0.5, -4)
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

-- alter Aufbau (Spielzeug-Stil aus): gleiche Schnittstelle wie BookToyView
local function _classic(shell: any)
	-- Studs-Stil (Welle 8): Rahmen, X-Knopf und Reiter aus den eigenen Bildern; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		COLORS.INK,
		UiTheme.phoneSize(30, 10)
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

	-- Begleiter
	local petList = _list(pages[1])
	local rowH = UiTheme.phoneSize(70, 62)
	local width = UiTheme.phoneSize(150, 118)
	for index, def in PetConfig.LIST do
		local row, title, detail = _row(petList, index, rowH, width * 2 + 8)
		local iconName = PET_ICON[def.id]
		if iconName and UiKit.image("Icon_" .. iconName) then
			local size = rowH - 12
			local icon = UiKit.icon(row, iconName, "CutterPower", size)
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 6, 0.5, 0)
			for _, label in { title, detail } do
				label.Position =
					UDim2.new(0, size + 14, label.Position.Y.Scale, label.Position.Y.Offset)
				label.Size = UDim2.new(1, -(width * 2 + 8 + 24 + size + 4), 0.5, -4)
			end
		end
		local function action(x: number, name: string): TextButton
			local button = WindowKit.button(row, "", COLORS.ACCENT_SUCCESS)
			button.Name = name .. "_" .. def.id
			button.Position = UDim2.new(1, x, 0, 6)
			button.Size = UDim2.new(0, width, 1, -12)
			button.TextSize = UiTheme.phoneSize(18, 15)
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
			equip.Text = if isActive then "Dabei" else "Mitnehmen"
			equip.BackgroundColor3 = COLORS.ACCENT_CYAN
			WindowKit.setClickable(
				equip,
				not isActive,
				if isActive then COLORS.ACCENT_GOLD else nil
			)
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
			WindowKit.setClickable(
				feed,
				price ~= nil and not locked,
				if not price then COLORS.ACCENT_GOLD else nil
			)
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
		local _, title, detail = _row(bookList, index, UiTheme.phoneSize(56, 48), 0)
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
	local _, total, totalDetail = _row(goalList, 0, UiTheme.phoneSize(56, 48), 0)
	table.insert(painters, function()
		total.Text = if state
			then string.format("%d von %d geschafft", state.done, state.total)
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

	local studsTabs: { [number]: (active: boolean) -> () } = {}
	local choose = WindowKit.tabs(
		body,
		{ "BEGLEITER", "GEGNER", "ERFOLGE" },
		COLORS.ACCENT_MAGENTA,
		function(index: number)
			for i, page in pages do
				page.Visible = i == index
			end
			for i, setTab in studsTabs do
				setTab(i == index)
			end
		end
	)
	if studsWindow then
		studsTabs = StudsUi.skinTabs(body, 3, COLORS.INK, COLORS.TEXT_MAIN)
	end

	return {
		paint = function(payload: State): ()
			state = payload
			if shell.isVisible() then
				paint()
			end
		end,
		open = function(): ()
			choose(1)
			shell.setVisible(true)
			paint()
		end,
	}
end

function CollectionController.init(): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "CollectionGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 42
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local toy = ToyUi.on()
	local shell = UiTheme.createModalShell(
		gui,
		"BUCH",
		COLORS.ACCENT_MAGENTA,
		if toy
			then UDim2.fromOffset(UiTheme.phoneSize(760, 640), UiTheme.phoneSize(500, 350))
			else UDim2.fromOffset(UiTheme.phoneSize(860, 580), UiTheme.phoneSize(540, 340))
	)
	local view = if ToyWindow.skin(shell, "violet", "buch")
		then BookToyView.build(shell)
		else _classic(shell)
	Remotes.get("PetState").OnClientEvent:Connect(function(payload: State)
		view.paint(payload)
	end)

	local open = Instance.new("TextButton")
	open.Name = "CollectionOpenButton"
	local tileW, tileH = UiKit.navTileSize()
	open.AnchorPoint = Vector2.new(0, 0.5)
	open.Position = UDim2.new(0, 18 + 2 * tileW, 0.5, 64)
	open.Size = UDim2.fromOffset(tileW, tileH)
	open.BackgroundColor3 = COLORS.ACCENT_MAGENTA
	open.Font = Enum.Font.FredokaOne
	open.Text = "BUCH"
	open.TextSize = UiTheme.phoneSize(20, 15)
	open.TextScaled = true
	open.TextColor3 = COLORS.TEXT_MAIN
	open.TextStrokeTransparency = 0.2
	open.Parent = UiTheme.sideLayer("CollectionButtonGui")
	Instance.new("UICorner", open).CornerRadius = UDim.new(0, 14)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 20
	limit.Parent = open
	local ui = script.Parent.Parent:WaitForChild("ui")
	if require(ui:WaitForChild("ToyUi")).on() then
		require(ui:WaitForChild("hud"):WaitForChild("ToyHud")).tile(open, "book")
	else
		UiKit.skinExisting(open, "PremiumViolett")
		open.Size = UDim2.fromOffset(tileW, tileH)
		UiKit.iconTile(open, "19_IndexBuch", UiKit.navTileIconSize())
		UiTheme.placeByOrientation(open, UDim2.fromOffset(18 + 2 * tileW, 312))
		require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("StudsUi")).swapTileIcon(
			open,
			"sym_menue_06"
		)
	end
	UiTheme.revealAfterFirstTitan(open)
	open.Activated:Connect(function()
		view.open()
		Remotes.get("PetAction"):FireServer("state")
	end)
end

return CollectionController
