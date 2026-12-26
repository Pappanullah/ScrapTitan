--!strict

-- Spielzeug-Stil: das Buch mit Begleitern, Gegnern und Erfolgen. Nur Anzeige und zwei Knoepfe;
-- Preise, Stufen und Belohnungen prueft der Server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local BossConfig = require(Shared:WaitForChild("config"):WaitForChild("BossConfig"))
local EnemyConfig = require(Shared:WaitForChild("config"):WaitForChild("EnemyConfig"))
local PetConfig = require(Shared:WaitForChild("config"):WaitForChild("PetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local ToyUi = require(ui:WaitForChild("ToyUi"))
local ToyWindow = require(ui:WaitForChild("ToyWindow"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local PartPictures = require(script.Parent:WaitForChild("PartPictures"))
local FeedbackController =
	require(ui.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))

local BookToyView = {}

local COLORS = UiTheme.COLORS
local MATERIAL_NAMES: { [string]: string } =
	{ gear = "Zahnrad", sand = "Sand", moor = "Moor", boss = "Splitter" }
local TABS = { "BEGLEITER", "GEGNER", "ERFOLGE" }

local function _frame(parent: Instance, position: UDim2, size: UDim2, z: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = position
	frame.Size = size
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end

local function _text(parent: GuiObject, size: number, color: Color3?): TextLabel
	local label = ToyUi.label(parent, size, color)
	ToyUi.fit(label, size)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

local function _bar(parent: GuiObject, position: UDim2, size: UDim2): (Frame, TextLabel)
	local height = size.Y.Offset
	local track = _frame(parent, position, size, parent.ZIndex + 2)
	local fill = _frame(track, UDim2.new(), UDim2.fromScale(0, 1), track.ZIndex + 1)
	ToyUi.bar(track, fill, "green", height)
	local count = ToyUi.label(track, height - 4)
	count.ZIndex = track.ZIndex + 8
	return fill, count
end

local function _fill(fill: Frame, value: number, max: number): ()
	fill.Size = UDim2.fromScale(math.clamp(value / math.max(1, max), 0, 1), 1)
	fill.Visible = value > 0
end

local function _scroll(page: GuiObject, top: number): ScrollingFrame
	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(0, top)
	scroll.Size = UDim2.new(1, 0, 1, -top)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 8
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.ZIndex = 33
	scroll.Parent = page
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 5)
	padding.PaddingRight = UDim.new(0, 12)
	padding.PaddingTop = UDim.new(0, 5)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.Parent = scroll
	return scroll
end

local function _list(scroll: ScrollingFrame): ()
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
end

function BookToyView.build(shell: any)
	local body: Frame = shell.body
	local money = ToyWindow.moneyPill(shell.header)

	local pages: { Frame } = {}
	for i = 1, #TABS do
		pages[i] = _frame(body, UDim2.fromOffset(0, 68), UDim2.new(1, 0, 1, -68), 33)
		pages[i].Visible = i == 1
	end

	local state: any = nil

	-- Begleiter
	local petScroll = _scroll(pages[1], 0)
	_list(petScroll)
	local petPainters: { () -> () } = {}
	local rowH = UiTheme.phoneSize(100, 96)
	local equipW = UiTheme.phoneSize(130, 112)
	local feedW = UiTheme.phoneSize(160, 138)
	for index, def in PetConfig.LIST do
		local row = _frame(petScroll, UDim2.new(), UDim2.new(1, 0, 0, rowH), 34)
		row.LayoutOrder = index
		ToyUi.plate(row, "blue", { radius = 18, height = rowH, gloss = false })

		local size = rowH - 14
		local halo = _frame(row, UDim2.fromOffset(7, 5), UDim2.fromOffset(size, size), 35)
		halo.BackgroundColor3 = def.color:Lerp(Color3.new(1, 1, 1), 0.45)
		halo.BackgroundTransparency = 0.3
		Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)
		local picture = _frame(row, halo.Position, halo.Size, 36)
		local drawn: boolean? = nil

		local x = size + 18
		local width = UDim2.new(1, -(x + equipW + feedW + 28), 0, 0)
		local title = _text(row, 24)
		title.Position = UDim2.fromOffset(x, 8)
		title.Size = width + UDim2.fromOffset(0, 28)
		local barH = UiTheme.phoneSize(18, 22)
		local fill, level = _bar(row, UDim2.fromOffset(x, 38), width + UDim2.fromOffset(0, barH))
		local detail = _text(row, UiTheme.phoneSize(16, 18), ToyUi.GOLD_TEXT)
		detail.Position = UDim2.fromOffset(x, 62)
		detail.Size = width + UDim2.fromOffset(0, rowH - 70)
		detail.TextWrapped = true

		local function action(right: number, buttonW: number, name: string): TextButton
			local button = WindowKit.button(row, "", COLORS.ACCENT_SUCCESS)
			button.Name = name .. "_" .. def.id
			button.AnchorPoint = Vector2.new(1, 0.5)
			button.Position = UDim2.new(1, -right, 0.5, -2)
			button.Size = UDim2.fromOffset(buttonW, 62)
			button.ZIndex = 38
			return button
		end
		local feed = action(10, feedW, "feed")
		local equip = action(feedW + 18, equipW, "equip")
		for _, button in { equip, feed } do
			local name = if button == equip then "equip" else "feed"
			button.Activated:Connect(function()
				if button:GetAttribute("Can") ~= true then
					FeedbackController.playSfx("UI_DENY")
					ToyUi.shake(button)
					-- beim Fuettern sagt der Server, was fehlt
					if name == "equip" then
						return
					end
				else
					FeedbackController.playSfx(if name == "feed" then "CASH_SELL" else "UI_CLICK")
					ToyUi.burst(button)
				end
				Remotes.get("PetAction"):FireServer(name, def.id)
			end)
		end

		table.insert(petPainters, function()
			local s = state
			local have = s and s.pets[def.id] or 0
			local price, material, amount = PetConfig.cost(def, have)
			local locked = have == 0 and (not s or s.titans < def.needTitans)
			-- Bild nur neu bauen, wenn sich "gesperrt" aendert
			if drawn ~= not locked then
				drawn = not locked
				picture:ClearAllChildren()
				PartPictures.pet(picture, def, not locked)
			end
			local per = if def.percent
				then string.format("+%d%% %s", math.round(def.perLevel * 100), def.label)
				else string.format("+%g %s", def.perLevel, def.label)
			title.Text = def.name
			_fill(fill, have, PetConfig.MAX_LEVEL)
			level.Text = string.format("%d/%d", have, PetConfig.MAX_LEVEL)
			detail.Text = if price
				then string.format(
					"%s je Stufe - %d %s",
					per,
					amount,
					MATERIAL_NAMES[material] or material
				)
				else per .. " je Stufe"

			local active = s ~= nil and s.active == def.id
			equip.Visible = have > 0
			equip.Text = if active then "Dabei" else "Mitnehmen"
			equip.BackgroundColor3 = if active then COLORS.ACCENT_GOLD else COLORS.ACCENT_CYAN
			equip:SetAttribute("Can", not active)

			local can = s ~= nil
				and price ~= nil
				and not locked
				and s.cash >= price
				and (s.materials[material] or 0) >= amount
			feed:SetAttribute("Can", can)
			feed.Active = price ~= nil and not locked
			feed.Interactable = price ~= nil and not locked
			feed.BackgroundColor3 = if not price
				then COLORS.ACCENT_GOLD
				elseif can then COLORS.ACCENT_SUCCESS
				else COLORS.BG_ELEVATED
			feed.Text = if not price
				then "MAX"
				elseif locked then string.format("ab %d Titanen", def.needTitans)
				else (if have == 0 then "Holen $" else "Futter $") .. WindowKit.money(price)
		end)
	end

	-- Gegner: Bosse zuerst, dann die Gegner der Zonen
	type Foe = { key: string, name: string, color: Color3, draw: (GuiObject, boolean) -> () }
	local foes: { Foe } = {}
	for _, def in BossConfig.LIST do
		table.insert(foes, {
			key = "bosswin_" .. def.id,
			name = def.name,
			color = def.accent,
			draw = function(holder: GuiObject, has: boolean)
				PartPictures.boss(holder, def.id, has)
			end,
		})
	end
	for _, def in EnemyConfig.LIST do
		table.insert(foes, {
			key = "kill_" .. def.id,
			name = def.name,
			color = def.accent,
			draw = function(holder: GuiObject, has: boolean)
				PartPictures.enemy(holder, def, has)
			end,
		})
	end
	local foeFill, foeCount = _bar(pages[2], UDim2.fromOffset(6, 0), UDim2.new(1, -12, 0, 30))
	local foeScroll = _scroll(pages[2], 36)
	local cardH = UiTheme.phoneSize(160, 144)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(1 / UiTheme.phoneSize(5, 4), -10, 0, cardH)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = foeScroll

	local foeShown = ""
	local foeRun = 0
	local function foeCard(foe: Foe, order: number, count: number): ()
		local has = count > 0
		local card = _frame(foeScroll, UDim2.new(), UDim2.new(), 35)
		-- besiegte zuerst, damit man den Fortschritt sofort sieht
		card.LayoutOrder = if has then order else order + 1000
		ToyUi.plate(
			card,
			if has then "blue" else "night",
			{ radius = 16, height = cardH, gloss = false }
		)
		local size = cardH - 62
		local halo = _frame(card, UDim2.new(0.5, 0, 0, 4), UDim2.fromOffset(size, size), 36)
		halo.AnchorPoint = Vector2.new(0.5, 0)
		halo.BackgroundColor3 = if has
			then foe.color:Lerp(Color3.new(1, 1, 1), 0.45)
			else ToyUi.WHITE
		halo.BackgroundTransparency = if has then 0.45 else 0.82
		Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)
		local picture = _frame(card, halo.Position, halo.Size, 37)
		picture.AnchorPoint = halo.AnchorPoint
		foe.draw(picture, has)
		if not has then
			local mark = ToyUi.label(picture, math.floor(size * 0.5))
			mark.Text = "?"
			mark.ZIndex = 45
		end
		local name = ToyUi.label(card, 20)
		name.Position = UDim2.new(0, 5, 1, -56)
		name.Size = UDim2.new(1, -10, 0, 26)
		name.Text = if has then foe.name else "???"
		ToyUi.fit(name, 20)
		name.ZIndex = 44
		local line = ToyUi.label(card, UiTheme.phoneSize(16, 18), ToyUi.GOLD_TEXT)
		line.Position = UDim2.new(0, 5, 1, -32)
		line.Size = UDim2.new(1, -10, 0, 22)
		line.Text = if has then string.format("Besiegt: %d", count) else "Noch nicht besiegt"
		ToyUi.fit(line, UiTheme.phoneSize(17, 18))
		line.ZIndex = 44
	end

	local function paintFoes(): ()
		local counts = state and state.counts or {}
		local found = 0
		local marks = {}
		for _, foe in foes do
			local count = counts[foe.key] or 0
			if count > 0 then
				found += 1
			end
			table.insert(marks, tostring(count))
		end
		_fill(foeFill, found, #foes)
		foeCount.Text = string.format("%d von %d geschafft", found, #foes)
		local signature = table.concat(marks, ",")
		if signature == foeShown then
			return
		end
		foeShown = signature
		foeRun += 1
		local run = foeRun
		for _, child in foeScroll:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		-- in kleinen Haeppchen bauen: ueber 50 Bilder auf einmal wuerden ruckeln
		task.spawn(function()
			for order, foe in foes do
				if run ~= foeRun then
					return
				end
				foeCard(foe, order, counts[foe.key] or 0)
				if order % 4 == 0 then
					task.wait()
				end
			end
		end)
	end

	-- Erfolge: die naechsten zuerst
	local doneFill, doneCount = _bar(pages[3], UDim2.fromOffset(6, 0), UDim2.new(1, -12, 0, 30))
	local goalScroll = _scroll(pages[3], 36)
	_list(goalScroll)
	local goalH = UiTheme.phoneSize(84, 84)
	local rewardW = UiTheme.phoneSize(170, 140)
	local goalPainters: { () -> () } = {}
	for index = 1, 30 do
		local row = _frame(goalScroll, UDim2.new(), UDim2.new(1, 0, 0, goalH), 34)
		row.LayoutOrder = index
		row.Visible = false
		ToyUi.plate(row, "blue", { radius = 16, height = goalH, gloss = false })
		ToyUi.icon(row, "pokal", 62).Position = UDim2.fromOffset(42, goalH / 2 - 2)
		local width = UDim2.new(1, -(84 + rewardW + 14), 0, 0)
		local title = _text(row, 22)
		title.Position = UDim2.fromOffset(84, 6)
		title.Size = width + UDim2.fromOffset(0, 24)
		local detail = _text(row, UiTheme.phoneSize(16, 18), ToyUi.GOLD_TEXT)
		detail.Position = UDim2.fromOffset(84, 31)
		detail.Size = width + UDim2.fromOffset(0, 20)
		local fill = _bar(row, UDim2.fromOffset(84, 55), width + UDim2.fromOffset(0, 16))
		local pill =
			_frame(row, UDim2.new(1, -(rewardW + 10), 0.5, -24), UDim2.fromOffset(rewardW, 46), 36)
		ToyUi.plate(pill, "night", { radius = 23, height = 46, gloss = false })
		ToyUi.icon(pill, "muenze", 44).Position = UDim2.new(0, 18, 0.5, -1)
		local pay = ToyUi.label(pill, 24, ToyUi.GOLD_TEXT)
		pay.Position = UDim2.fromOffset(42, -1)
		pay.Size = UDim2.new(1, -50, 1, -2)
		ToyUi.fit(pay, 24)

		table.insert(goalPainters, function()
			local goal = state and state.open[index]
			local def = goal and AchievementConfig.get(goal.id)
			row.Visible = def ~= nil
			if goal and def and def.need then
				title.Text = def.name
				detail.Text = string.format("%s  (%d/%d)", def.desc, goal.value, def.need)
				_fill(fill, goal.value, def.need)
				pay.Text = "+$" .. WindowKit.money(def.cashReward)
			end
		end)
	end

	local tab = 1
	local function paint(): ()
		if not state then
			return
		end
		money.Text = "$" .. WindowKit.money(state.cash)
		-- nur die sichtbare Seite malen: die Gegner-Bilder entstehen erst, wenn man sie ansieht
		if tab == 1 then
			for _, painter in petPainters do
				painter()
			end
		elseif tab == 2 then
			paintFoes()
		else
			for _, painter in goalPainters do
				painter()
			end
			_fill(doneFill, state.done, state.total)
			doneCount.Text = string.format("%d von %d geschafft", state.done, state.total)
		end
	end

	local chooseTab = WindowKit.tabs(body, TABS, COLORS.ACCENT_GOLD, function(index: number): ()
		tab = index
		for i, page in pages do
			page.Visible = i == index
		end
		paint()
	end)

	return {
		paint = function(payload: any): ()
			state = payload
			if shell.isVisible() then
				paint()
			end
		end,
		open = function(): ()
			shell.setVisible(true)
			chooseTab(1)
		end,
	}
end

return BookToyView
