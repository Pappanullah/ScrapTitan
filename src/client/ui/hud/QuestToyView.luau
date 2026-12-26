--!strict

-- Spielzeug-Stil: Aufgaben (heute, Woche, Goldschrauben, Code). Nur Anzeige; Fortschritt, Belohnung
-- und Code prueft der Server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local GoldScrews = require(Shared:WaitForChild("config"):WaitForChild("GoldScrews"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local ToyUi = require(ui:WaitForChild("ToyUi"))
local ToyWindow = require(ui:WaitForChild("ToyWindow"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local FeedbackController =
	require(ui.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))

local QuestToyView = {}

local DAILY: { [string]: { text: string, icon: string, tone: string } } = {
	CutParts8 = { text = "Schneide 8 Teile", icon = "saege", tone = "cyan" },
	SellCargo3 = { text = "Verkaufe 3-mal", icon = "muenzstapel", tone = "violet" },
	DefeatTitan1 = { text = "Besiege 1 Titan", icon = "krake", tone = "orange" },
}

type Task = {
	id: string,
	root: Frame,
	fill: Frame,
	count: TextLabel,
	button: TextButton,
	glow: Frame,
	claimed: boolean?,
	ready: boolean,
}

local function _frame(parent: Instance, position: UDim2, size: UDim2, z: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = position
	frame.Size = size
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end

local function _text(parent: GuiObject, text: string, size: number, color: Color3?): TextLabel
	local label = ToyUi.label(parent, size, color)
	label.Text = text
	ToyUi.fit(label, size)
	return label
end

-- Geldbetraege erst beim Zeigen schreiben: beim Bauen steht die Sprache noch nicht fest
local _prices: { [TextLabel]: number } = {}

-- Muenze oder Stern mit Betrag, mittig
local function _reward(parent: GuiObject, icon: string, text: string, height: number): TextLabel
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 5)
	layout.Parent = parent
	ToyUi.icon(parent, icon, height).LayoutOrder = 1
	local label = ToyUi.label(parent, height - 4, ToyUi.GOLD_TEXT)
	label.LayoutOrder = 2
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromScale(0, 1)
	label.Text = text
	return label
end

local function _bar(parent: GuiObject, position: UDim2, size: UDim2): (Frame, TextLabel)
	local height = size.Y.Offset
	local track = _frame(parent, position, size, parent.ZIndex + 2)
	local fill = _frame(track, UDim2.new(), UDim2.fromScale(0, 1), track.ZIndex + 1)
	ToyUi.bar(track, fill, "green", height)
	local count = ToyUi.label(track, height - 5)
	count.ZIndex = track.ZIndex + 8
	return fill, count
end

-- goldener Schein hinter dem Knopf, solange etwas abzuholen ist
local function _glow(button: TextButton): Frame
	local glow = _frame(
		button.Parent :: Instance,
		button.Position + UDim2.fromOffset(-6, -6),
		button.Size + UDim2.fromOffset(12, 12),
		button.ZIndex - 1
	)
	glow.BackgroundColor3 = ToyUi.GOLD_TEXT
	glow.BackgroundTransparency = 0.15
	glow.Visible = false
	Instance.new("UICorner", glow).CornerRadius = UDim.new(0, 20)
	if ToyUi.motion() then
		TweenService:Create(
			glow,
			TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ BackgroundTransparency = 0.8 }
		):Play()
	end
	return glow
end

local function _claimButton(parent: GuiObject, position: UDim2, size: UDim2, id: string): TextButton
	local button = WindowKit.button(parent, "Offen", UiTheme.COLORS.BG_PANEL)
	button.Position = position
	button.Size = size
	button.ZIndex = parent.ZIndex + 3
	button.Activated:Connect(function()
		-- noch nichts abzuholen: sofort "nein" zeigen, die Meldung dazu kommt vom Server
		if button:GetAttribute("Ready") ~= true then
			FeedbackController.playSfx("UI_DENY")
			ToyUi.shake(button)
		end
		Remotes.get("ClaimQuest"):FireServer(id)
	end)
	return button
end

local function _dailyCard(page: Frame, index: number, id: string): Task
	local def = GadgetConfig.QUESTS[id :: any]
	local look = DAILY[id] or { text = def.displayName, icon = "ziel", tone = "cyan" }
	local card = _frame(page, UDim2.new((index - 1) / 3, 5, 0, 0), UDim2.new(1 / 3, -10, 1, -6), 34)
	ToyUi.plate(card, "blue", { radius = 18, height = 200 })

	local headH = UiTheme.phoneSize(92, 56)
	local head = _frame(card, UDim2.fromOffset(9, 9), UDim2.new(1, -18, 0, headH), 35)
	ToyUi.plate(head, look.tone, { radius = 14, height = headH })
	ToyUi.icon(head, look.icon, headH - 4)

	local y = headH + 12
	local title = _text(card, look.text, 23)
	title.Position = UDim2.fromOffset(6, y)
	title.Size = UDim2.new(1, -12, 0, UiTheme.phoneSize(28, 22))

	y += UiTheme.phoneSize(34, 24)
	local fill, count =
		_bar(card, UDim2.fromOffset(14, y), UDim2.new(1, -28, 0, UiTheme.phoneSize(28, 22)))

	y += UiTheme.phoneSize(34, 25)
	local rewardH = UiTheme.phoneSize(30, 22)
	local reward = _frame(card, UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, rewardH), 36)
	_prices[_reward(reward, "muenze", "", rewardH)] = def.rewardCash

	local buttonH = UiTheme.phoneSize(56, 54)
	local button =
		_claimButton(card, UDim2.new(0, 10, 1, -(buttonH + 12)), UDim2.new(1, -20, 0, buttonH), id)
	return {
		id = id,
		root = card,
		fill = fill,
		count = count,
		button = button,
		glow = _glow(button),
		claimed = nil,
		ready = false,
	}
end

local function _weekCard(page: Frame): (Task, TextLabel)
	local def = GadgetConfig.QUESTS.WeeklyTitan
	local card = _frame(page, UDim2.fromOffset(5, 0), UDim2.new(1, -10, 1, -6), 34)
	ToyUi.plate(card, "blue", { radius = 18, height = 200 })

	local tile = UiTheme.phoneSize(190, 130)
	local head = _frame(card, UDim2.fromOffset(12, 12), UDim2.new(0, tile, 1, -34), 35)
	ToyUi.plate(head, "orange", { radius = 16, height = 180 })
	ToyUi.icon(head, "krake", tile - 30)

	local x = tile + 26
	local function row(y: number, height: number): Frame
		return _frame(card, UDim2.fromOffset(x, y), UDim2.new(1, -(x + 12), 0, height), 36)
	end
	local y = UiTheme.phoneSize(12, 6)
	local title = _text(row(y, UiTheme.phoneSize(36, 26)), def.displayName, 30)
	title.TextXAlignment = Enum.TextXAlignment.Left
	y += UiTheme.phoneSize(40, 27)
	local left = _text(row(y, UiTheme.phoneSize(24, 20)), "", 20, ToyUi.GOLD_TEXT)
	left.TextXAlignment = Enum.TextXAlignment.Left
	y += UiTheme.phoneSize(32, 23)
	local barRow = row(y, UiTheme.phoneSize(32, 24))
	local fill, count = _bar(barRow, UDim2.new(), UDim2.new(1, 0, 0, UiTheme.phoneSize(32, 24)))
	y += UiTheme.phoneSize(44, 28)
	local rewardH = UiTheme.phoneSize(32, 24)
	local rewards = row(y, rewardH)
	local halfA = _frame(rewards, UDim2.new(), UDim2.fromScale(0.4, 1), 36)
	_prices[_reward(halfA, "muenze", "", rewardH)] = def.rewardCash
	local halfB = _frame(rewards, UDim2.fromScale(0.4, 0), UDim2.fromScale(0.6, 1), 36)
	_reward(halfB, "stern", string.format("+%d Talent-Punkte", def.skillPoints or 1), rewardH)

	local buttonH = UiTheme.phoneSize(58, 54)
	local button = _claimButton(
		card,
		UDim2.new(0, x, 1, -(buttonH + 14)),
		UDim2.new(1, -(x + 12), 0, buttonH),
		"WeeklyTitan"
	)
	return {
		id = "WeeklyTitan",
		root = card,
		fill = fill,
		count = count,
		button = button,
		glow = _glow(button),
		claimed = nil,
		ready = false,
	},
		left
end

local function _huntCard(page: Frame): () -> ()
	local card = _frame(page, UDim2.fromOffset(5, 0), UDim2.new(1, -10, 1, -6), 34)
	ToyUi.plate(card, "blue", { radius = 18, height = 200 })
	local total = #GoldScrews.POSITIONS

	local title = _text(card, "Versteckte Goldschrauben", 30)
	title.Position = UDim2.fromOffset(10, UiTheme.phoneSize(12, 6))
	title.Size = UDim2.new(1, -20, 0, UiTheme.phoneSize(36, 26))

	local size = UiTheme.phoneSize(52, 38)
	local slotRow =
		_frame(card, UDim2.fromOffset(0, UiTheme.phoneSize(58, 36)), UDim2.new(1, 0, 0, size), 35)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, UiTheme.phoneSize(6, 4))
	layout.Parent = slotRow
	local slots: { Frame } = {}
	for i = 1, total do
		local slot = _frame(slotRow, UDim2.new(), UDim2.fromOffset(size, size), 36)
		slot.LayoutOrder = i
		slots[i] = slot
	end

	local count = _text(card, "", 26, ToyUi.GOLD_TEXT)
	count.Position = UDim2.fromOffset(10, UiTheme.phoneSize(118, 78))
	count.Size = UDim2.new(1, -20, 0, UiTheme.phoneSize(32, 24))

	local rewardH = UiTheme.phoneSize(34, 26)
	local y = UiTheme.phoneSize(162, 108)
	local halves = {
		{ 0, "Je Fund", GoldScrews.REWARD },
		{ 0.5, "Alle gefunden", GoldScrews.ALL_REWARD },
	}
	for _, half in halves do
		local box = _frame(
			card,
			UDim2.new(half[1] :: number, 10, 0, y),
			UDim2.new(0.5, -20, 0, rewardH + UiTheme.phoneSize(24, 20)),
			35
		)
		local word = _text(box, half[2] :: string, 19)
		word.Size = UDim2.new(1, 0, 0, UiTheme.phoneSize(22, 19))
		local line = _frame(box, UDim2.new(0, 0, 1, -rewardH), UDim2.new(1, 0, 0, rewardH), 36)
		_prices[_reward(line, "muenze", "", rewardH)] = half[3] :: number
	end

	local hint = _text(card, "", 20)
	hint.Position = UDim2.new(0, 10, 1, -UiTheme.phoneSize(44, 34))
	hint.Size = UDim2.new(1, -20, 0, UiTheme.phoneSize(28, 22))

	local shown = -1
	return function(): ()
		local mask = Players.LocalPlayer:GetAttribute("Screws")
		local found = if type(mask) == "number" then GoldScrews.countMask(mask) else 0
		count.Text = string.format("%d / %d", found, total)
		hint.Text = if found >= GoldScrews.PET_AT[1]
			then "Roboter-Freund freigeschaltet!"
			else "3 Schrauben: Roboter-Freund!"
		if found == shown then
			return
		end
		shown = found
		for i, slot in slots do
			ToyUi.plate(slot, if i <= found then "gold" else "night", {
				radius = size // 2,
				height = size,
				lip = 3,
			})
			local old = slot:FindFirstChild("Screw")
			if old then
				old:Destroy()
			end
			if i <= found then
				local screw = _frame(slot, UDim2.new(), UDim2.fromScale(1, 1), slot.ZIndex + 6)
				screw.Name = "Screw"
				ShopIcons.draw(screw, "GoldScrew", 0)
			end
		end
	end
end

local function _codeCard(page: Frame): ()
	local card = _frame(page, UDim2.fromOffset(5, 0), UDim2.new(1, -10, 1, -6), 34)
	ToyUi.plate(card, "blue", { radius = 18, height = 200 })

	local size = UiTheme.phoneSize(100, 62)
	local gift = ToyUi.icon(card, "geschenk", size)
	gift.Position = UDim2.new(0.5, 0, 0, size // 2 + 8)

	local y = size + 16
	local field = _frame(card, UDim2.new(0.12, 0, 0, y), UDim2.new(0.76, 0, 0, 56), 35)
	ToyUi.plate(field, "night", { radius = 16, height = 56, lip = 3, gloss = false })
	local box = Instance.new("TextBox")
	box.BackgroundTransparency = 1
	box.Position = UDim2.fromOffset(10, 0)
	box.Size = UDim2.new(1, -20, 1, -4)
	box.Font = Enum.Font.FredokaOne
	box.PlaceholderText = "Code hier eingeben"
	box.PlaceholderColor3 = Color3.fromRGB(170, 175, 215)
	box.Text = ""
	box.TextSize = UiTheme.phoneSize(26, 24)
	box.TextColor3 = ToyUi.WHITE
	box.ClearTextOnFocus = false
	box.ZIndex = field.ZIndex + 8
	box.Parent = field

	local redeem = WindowKit.button(card, "Einlösen", UiTheme.COLORS.ACCENT_SUCCESS)
	redeem.Position = UDim2.new(0.25, 0, 0, y + 64)
	redeem.Size = UDim2.new(0.5, 0, 0, UiTheme.phoneSize(60, 54))
	redeem.ZIndex = card.ZIndex + 3
	redeem.Activated:Connect(function()
		if box.Text ~= "" then
			Remotes.get("RedeemCode"):FireServer(box.Text)
			box.Text = ""
		else
			-- leeres Feld: gleich hineinschreiben lassen statt nichts zu tun
			box:CaptureFocus()
		end
	end)
end

-- roter Punkt am Reiter: hier wartet eine Belohnung
local function _dot(tab: Instance): Frame?
	if not tab:IsA("GuiObject") then
		return nil
	end
	local dot = _frame(tab, UDim2.new(1, -16, 0, -6), UDim2.fromOffset(20, 20), tab.ZIndex + 9)
	dot.Name = "NewDot"
	ToyUi.plate(dot, "red", { radius = 10, height = 20, lip = 0, gloss = false, outline = 2.5 })
	dot.Visible = false
	return dot
end

function QuestToyView.build(shell: any)
	local body: Frame = shell.body
	local pill = ToyWindow.moneyPill(shell.header)

	local pages: { Frame } = {}
	for i = 1, 4 do
		local page = _frame(body, UDim2.fromOffset(0, 66), UDim2.new(1, 0, 1, -66), 33)
		page.Visible = i == 1
		pages[i] = page
	end

	local tasks: { Task } = {}
	for index, questId in ipairs(GadgetConfig.QUEST_ORDER) do
		table.insert(tasks, _dailyCard(pages[1], index, questId))
	end
	local week, weekLeft = _weekCard(pages[2])
	table.insert(tasks, week)
	local hunt = _huntCard(pages[3])
	_codeCard(pages[4])

	local choose = WindowKit.tabs(
		body,
		{ "HEUTE", "WOCHE", "SUCHE", "CODE" },
		UiTheme.COLORS.ACCENT_GOLD,
		function(index: number)
			for i, page in pages do
				page.Visible = i == index
			end
			ToyUi.pop(pages[index], 0.96)
		end
	)
	local dots = {
		_dot(body:FindFirstChild("Tab1") :: Instance),
		_dot(body:FindFirstChild("Tab2") :: Instance),
	}

	local latest: Remotes.PlayerStatePayload? = nil
	local cash: number? = nil

	local function money(value: number): ()
		local from = cash or value
		cash = value
		if from == value or not ToyUi.motion() then
			pill.Text = "$" .. WindowKit.money(value, true)
			return
		end
		task.spawn(function()
			for step = 1, 12 do
				if cash ~= value then
					return
				end
				pill.Text = "$" .. WindowKit.money(from + (value - from) * step / 12, true)
				task.wait(0.03)
			end
		end)
	end

	local function render(): ()
		local daysLeft = 7 - (math.floor(os.time() / 86400) + 3) % 7
		weekLeft.Text = if daysLeft == 1
			then "Endet heute"
			else string.format("Noch %d Tage", daysLeft)
		hunt()
		for label, value in _prices do
			label.Text = "$" .. WindowKit.money(value)
		end
		local waiting = { false, false }
		for _, entry in tasks do
			local def = GadgetConfig.QUESTS[entry.id :: any]
			local status = if latest and latest.quests then latest.quests[entry.id] else nil
			local done = if status then math.min(status.progress, def.target) else 0
			local claimed = status ~= nil and status.claimed
			local ready = done >= def.target and not claimed
			entry.count.Text = string.format("%d / %d", done, def.target)
			entry.fill.Size = UDim2.fromScale(math.clamp(done / math.max(1, def.target), 0, 1), 1)
			entry.fill.Visible = done > 0
			entry.button.Text = if claimed
				then "Fertig"
				elseif ready then "Abholen!"
				elseif done > 0 then "Läuft"
				else "Offen"
			entry.button.BackgroundColor3 = if ready
				then UiTheme.COLORS.ACCENT_SUCCESS
				elseif claimed then UiTheme.COLORS.ACCENT_GOLD
				else UiTheme.COLORS.BG_PANEL
			entry.glow.Visible = ready
			entry.ready = ready
			entry.button:SetAttribute("Ready", ready)
			if ready then
				waiting[if entry.id == "WeeklyTitan" then 2 else 1] = true
			end
			-- der Server hat die Belohnung bestaetigt
			if claimed and entry.claimed == false then
				FeedbackController.playSfx("CASH_SELL")
				ToyUi.burst(entry.root)
				ToyUi.coinsTo(entry.button, pill)
			end
			entry.claimed = claimed
		end
		for i, dot in dots do
			if dot then
				dot.Visible = waiting[i]
			end
		end
		money(if latest then latest.cash or 0 else 0)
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
			cash = nil
			render()
			-- gleich dorthin, wo etwas wartet
			local weekFirst = week.ready
			for _, entry in tasks do
				if entry.ready and entry.id ~= "WeeklyTitan" then
					weekFirst = false
				end
			end
			choose(if weekFirst then 2 else 1)
			shell.setVisible(true)
		end,
	}
end

return QuestToyView
