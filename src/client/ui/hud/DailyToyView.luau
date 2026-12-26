--!strict

-- Spielzeug-Stil: taegliches Geschenk. Sechs Tage als Karten, Tag 7 gross daneben. Nur Anzeige;
-- ob und wie viel es gibt, entscheidet der Server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local ToyUi = require(ui:WaitForChild("ToyUi"))
local ToyWindow = require(ui:WaitForChild("ToyWindow"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local FeedbackController =
	require(ui.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))

local DailyToyView = {}

type Day = {
	day: number,
	card: Frame,
	picture: Frame,
	check: GuiObject,
	amount: TextLabel,
	head: TextLabel,
	glow: Frame,
	tone: string?,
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

local function _pulse(target: Frame, goal: { [string]: any }, seconds: number): ()
	if ToyUi.motion() then
		TweenService:Create(
			target,
			TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			goal
		):Play()
	end
end

-- goldener Schein hinter der heutigen Karte und dem Knopf
local function _glow(parent: Instance, position: UDim2, size: UDim2, z: number): Frame
	local glow =
		_frame(parent, position + UDim2.fromOffset(-5, -5), size + UDim2.fromOffset(10, 10), z)
	glow.BackgroundColor3 = ToyUi.GOLD_TEXT
	glow.BackgroundTransparency = 0.1
	glow.Visible = false
	Instance.new("UICorner", glow).CornerRadius = UDim.new(0, 20)
	_pulse(glow, { BackgroundTransparency = 0.75 }, 0.55)
	return glow
end

local function _iconFor(def: DailyRewardConfig.DailyRewardDef): string
	if def.kind ~= "Cash" then
		return "kristall"
	end
	return if def.amount >= 450 then "muenzstapel" else "muenze"
end

local function _card(body: Frame, day: number, position: UDim2, size: UDim2, height: number): Day
	local def = DailyRewardConfig.DAYS[day]
	local glow = _glow(body, position, size, 33)
	local card = _frame(body, position, size, 34)

	local headH = UiTheme.phoneSize(24, 22)
	local head = ToyUi.label(card, 19)
	head.Position = UDim2.fromOffset(4, 4)
	head.Size = UDim2.new(1, -8, 0, headH)
	ToyUi.fit(head, 19)

	local big = day == #DailyRewardConfig.DAYS
	local side = if big then 96 else height - headH - 40
	local holder = _frame(card, UDim2.new(0.5, 0, 0.5, -4), UDim2.fromOffset(side, side), 36)
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	ToyUi.icon(holder, _iconFor(def), side)

	local check = ToyUi.icon(card, "haken", math.min(side, 52))
	check.Position = UDim2.new(0.5, 0, 0.5, -4)
	check.ZIndex = 44
	check.Visible = false

	local amount = ToyUi.label(card, 22, ToyUi.GOLD_TEXT)
	amount.Position = UDim2.new(0, 4, 1, -34)
	amount.Size = UDim2.new(1, -8, 0, 26)
	ToyUi.fit(amount, 22)

	return {
		day = day,
		card = card,
		picture = holder,
		check = check,
		amount = amount,
		head = head,
		glow = glow,
		tone = nil,
	}
end

-- der neue Tag beginnt fuer alle um Mitternacht UTC (so rechnet auch der Server)
local function _untilNext(): string
	local left = 86400 - os.time() % 86400
	if left >= 3600 then
		return string.format("Neues Geschenk in %d Std", math.ceil(left / 3600))
	end
	return string.format("Neues Geschenk in %d Min", math.max(1, math.ceil(left / 60)))
end

function DailyToyView.build(shell: any)
	local body: Frame = shell.body
	local pill = ToyWindow.moneyPill(shell.header)

	local buttonH = UiTheme.phoneSize(60, 54)
	-- Hoehe der Kartenflaeche: Koerper minus Knopf und Abstaende
	local gridH = shell.root.Size.Y.Offset - 94 - buttonH - 10
	local rowH = (gridH - 8) // 2

	local days: { Day } = {}
	for day = 1, 6 do
		local column, row = (day - 1) % 3, (day - 1) // 3
		table.insert(
			days,
			_card(
				body,
				day,
				UDim2.new(column * 0.25, 4, 0, row * (rowH + 8)),
				UDim2.new(0.25, -8, 0, rowH),
				rowH
			)
		)
	end
	table.insert(
		days,
		_card(body, 7, UDim2.new(0.75, 4, 0, 0), UDim2.new(0.25, -8, 0, rowH * 2 + 8), rowH * 2)
	)

	local buttonPos = UDim2.new(0, 4, 1, -(buttonH + 4))
	local buttonSize = UDim2.new(1, -8, 0, buttonH)
	local glow = _glow(body, buttonPos, buttonSize, 33)
	local claim = WindowKit.button(body, "Abholen!", UiTheme.COLORS.ACCENT_SUCCESS)
	claim.Position = buttonPos
	claim.Size = buttonSize
	claim.Activated:Connect(function()
		Remotes.get("ClaimDailyReward"):FireServer()
	end)

	-- Wartezeit ist Text, kein Knopf: ein Satz im Knopf sieht drueckbar aus
	local waiting = ToyUi.label(body, 24)
	waiting.Position = buttonPos
	waiting.Size = buttonSize
	ToyUi.fit(waiting, 24)

	local latest: Remotes.PlayerStatePayload? = nil
	local couldClaim = false
	local today: Day? = nil

	local function paint(entry: Day, tone: string): ()
		if entry.tone == tone then
			return
		end
		entry.tone = tone
		ToyUi.plate(
			entry.card,
			tone,
			{ radius = 16, height = math.min(entry.card.Size.Y.Offset, 120) }
		)
	end

	local function render(): ()
		local state = latest
		local canClaim = state ~= nil and state.dailyCanClaim == true
		local nextDay = if state then state.dailyNextDay or 1 else 1
		local streak = if state then state.dailyStreak or 0 else 0
		local claimedNow = couldClaim and not canClaim
		today = nil
		for _, entry in days do
			local def = DailyRewardConfig.DAYS[entry.day]
			local isToday = canClaim and entry.day == nextDay
			local taken = if canClaim then entry.day < nextDay else entry.day <= streak
			paint(
				entry,
				if isToday
					then "gold"
					elseif taken then "green"
					elseif def.kind ~= "Cash" then "violet"
					else "blue"
			)
			entry.head.Text = if isToday then "HEUTE" else "Tag " .. tostring(entry.day)
			-- erst hier: beim Bauen steht die gewaehlte Sprache noch nicht fest.
			-- Betrag wie der Server ihn zahlt (mit Serien-Bonus)
			entry.amount.Text = if def.kind == "Cash"
				then "$" .. WindowKit.money(
					DailyRewardConfig.getEffectiveCashReward(entry.day, entry.day)
				)
				else string.format("+$%d/s", def.amount)
			entry.check.Visible = taken
			entry.picture.Visible = not taken
			entry.glow.Visible = isToday
			if isToday then
				today = entry
			end
		end
		claim.Visible = canClaim
		glow.Visible = canClaim
		waiting.Text = _untilNext()
		waiting.Visible = not canClaim
		pill.Text = "$" .. WindowKit.money(if state then state.cash or 0 else 0, true)

		-- der Server hat das Geschenk bestaetigt
		if claimedNow then
			FeedbackController.playSfx("CASH_SELL")
			local got = days[math.clamp(streak, 1, #days)]
			ToyUi.burst(got.card)
			ToyUi.pop(got.card, 1.15)
			ToyUi.coinsTo(got.card, pill)
		end
		couldClaim = canClaim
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
			couldClaim = false
			render()
			shell.setVisible(true)
			if today then
				ToyUi.pop(today.card, 0.85)
			end
		end,
	}
end

return DailyToyView
