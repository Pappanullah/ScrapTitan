--!strict

-- O76 P6: sieben Tage als Karten, ein grosser Knopf.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

local DailyWindow = {}

local function _reward(def: DailyRewardConfig.DailyRewardDef): string
	if def.kind == "Cash" then
		return "$" .. tostring(def.amount)
	end
	return "Titan-Kern"
end

-- der neue Tag beginnt fuer alle um Mitternacht UTC (so rechnet auch der Server)
local function _untilNext(): string
	local left = 86400 - os.time() % 86400
	if left >= 3600 then
		return string.format("Neues Geschenk in %d Std", math.ceil(left / 3600))
	end
	return string.format("Neues Geschenk in %d Min", math.max(1, math.ceil(left / 60)))
end

function DailyWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"GESCHENK",
		UiTheme.COLORS.ACCENT_GOLD,
		UDim2.fromOffset(660, 386)
	)
	local body = shell.body

	-- 7-Segment-Streak-Leiste oben (Referenz: mockup_05_daily_playtime)
	local streakBar = Instance.new("Frame")
	streakBar.Name = "StreakBar"
	streakBar.Position = UDim2.fromOffset(4, 2)
	streakBar.Size = UDim2.new(1, -8, 0, 26)
	streakBar.BackgroundTransparency = 1
	streakBar.ZIndex = 34
	streakBar.Parent = body

	local streakLbl = WindowKit.label(streakBar, "Streak", 16, 0, 26)
	streakLbl.Position = UDim2.fromOffset(4, 0)
	streakLbl.Size = UDim2.fromOffset(68, 26)
	streakLbl.TextXAlignment = Enum.TextXAlignment.Left
	streakLbl.TextColor3 = StudsUiKit.PALETTE.ACCENT_GOLD

	local segments: { Frame } = {}
	for i = 1, 7 do
		local seg = Instance.new("Frame")
		seg.Name = "Seg" .. tostring(i)
		seg.Position = UDim2.fromOffset(74 + (i - 1) * 56, 5)
		seg.Size = UDim2.fromOffset(48, 16)
		seg.BackgroundColor3 = StudsUiKit.PALETTE.BG_VOID
		seg.BorderSizePixel = 0
		seg.ZIndex = 35
		seg.Parent = streakBar
		Instance.new("UICorner", seg).CornerRadius = UDim.new(0, 6)
		StudsUiKit.addOutline(seg, 2)
		segments[i] = seg
	end

	local streakCount = WindowKit.label(streakBar, "Tag 1 / 7", 15, 0, 26)
	streakCount.AnchorPoint = Vector2.new(1, 0)
	streakCount.Position = UDim2.new(1, -4, 0, 0)
	streakCount.Size = UDim2.fromOffset(100, 26)
	streakCount.TextXAlignment = Enum.TextXAlignment.Right
	streakCount.TextColor3 = StudsUiKit.PALETTE.TEXT_DIM

	local cards = {}
	for day, def in ipairs(DailyRewardConfig.DAYS) do
		local isJackpot = day == 7
		local card = WindowKit.box(body, UiTheme.COLORS.BG_CARD)
		card.ClipsDescendants = true
		if isJackpot then
			card.Position = UDim2.new(0.5, 4, 0, 146)
			card.Size = UDim2.new(0.5, -8, 0, 118)
			StudsUiKit.createSunburst(card, StudsUiKit.PALETTE.ACCENT_GOLD, 0.25, 34)
		elseif day <= 4 then
			card.Position = UDim2.new((day - 1) * 0.25, 4, 0, 32)
			card.Size = UDim2.new(0.25, -8, 0, 108)
		else
			card.Position = UDim2.new((day - 5) * 0.25, 4, 0, 146)
			card.Size = UDim2.new(0.25, -8, 0, 118)
		end
		WindowKit.outline(card)

		local iconKey = if isJackpot
			then "icon_crate_legendary"
			elseif def.kind ~= "Cash" then "icon_titan_core"
			elseif def.amount >= 600 then "icon_gift_box"
			else "icon_cash"

		if isJackpot then
			local dayTag = WindowKit.label(card, "Tag 7 · JACKPOT", 17, 6, 22)
			dayTag.Position = UDim2.fromOffset(92, 10)
			dayTag.Size = UDim2.new(1, -100, 0, 22)
			dayTag.TextXAlignment = Enum.TextXAlignment.Left
			dayTag.TextColor3 = StudsUiKit.PALETTE.ACCENT_GOLD
			dayTag.ZIndex = 36

			StudsUiKit.createIcon(
				card,
				iconKey,
				UDim2.fromOffset(74, 74),
				UDim2.fromOffset(12, 22),
				36
			)
			local rewardLbl = WindowKit.label(card, _reward(def), 26, 36, 32)
			rewardLbl.Position = UDim2.fromOffset(92, 38)
			rewardLbl.Size = UDim2.new(1, -100, 0, 32)
			rewardLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewardLbl.TextStrokeTransparency = 0.1
			rewardLbl.ZIndex = 36

			local stateLbl = WindowKit.label(card, "", 16, 74, 24)
			stateLbl.Position = UDim2.fromOffset(92, 74)
			stateLbl.Size = UDim2.new(1, -100, 0, 24)
			stateLbl.TextXAlignment = Enum.TextXAlignment.Left
			stateLbl.ZIndex = 36
			local stamp = StudsUiKit.createCheckmark(
				card,
				UDim2.fromOffset(30, 30),
				UDim2.new(1, -38, 0, 8),
				39
			)
			stamp.Visible = false
			cards[day] = { card = card, state = stateLbl, stamp = stamp, isJackpot = true }
		else
			local dayLbl = WindowKit.label(card, "Tag " .. tostring(day), 16, 4, 18)
			dayLbl.ZIndex = 36
			StudsUiKit.createIcon(
				card,
				iconKey,
				UDim2.fromOffset(42, 42),
				UDim2.new(0.5, -21, 0, 22),
				36
			)
			local rewardLbl = WindowKit.label(card, _reward(def), 20, 64, 22)
			rewardLbl.TextStrokeTransparency = 0.15
			rewardLbl.ZIndex = 36
			local stateLbl = WindowKit.label(card, "", 15, if day <= 4 then 85 else 91, 20)
			stateLbl.ZIndex = 36
			local stamp = StudsUiKit.createCheckmark(
				card,
				UDim2.fromOffset(24, 24),
				UDim2.new(1, -28, 0, 4),
				39
			)
			stamp.Visible = false
			cards[day] = { card = card, state = stateLbl, stamp = stamp, isJackpot = false }
		end
	end

	local claim = WindowKit.button(body, "", UiTheme.COLORS.ACCENT_SUCCESS)
	claim.Position = UDim2.new(0, 4, 1, -60)
	claim.Size = UDim2.new(1, -8, 0, 56)
	StudsUiKit.applyButtonGloss(claim, 0.65)
	StudsUiKit.applyBarStripes(claim, 0.85, 36)
	StudsUiKit.attachMotion(claim)
	claim.Activated:Connect(function()
		Remotes.get("ClaimDailyReward"):FireServer()
		local sg = parent:FindFirstAncestorOfClass("ScreenGui")
		if sg then
			StudsUiKit.playCoinBurst(sg, UDim2.fromScale(0.5, 0.72), UDim2.fromOffset(100, 96), 8)
		end
	end)

	-- Wartezeit ist Text, kein Knopf: ein Satz im Knopf sieht drueckbar aus
	local waiting = WindowKit.label(body, "", 20, 0, 56)
	waiting.Position = claim.Position

	local latest: Remotes.PlayerStatePayload? = nil
	local function render(): ()
		local state = latest
		local canClaim = state ~= nil and state.dailyCanClaim == true
		local nextDay = if state then state.dailyNextDay or 1 else 1
		local streak = if state then state.dailyStreak or 0 else 0
		streakCount.Text = string.format("Tag %d / 7", math.clamp(nextDay, 1, 7))
		for i, seg in ipairs(segments) do
			local segToday = canClaim and i == nextDay
			local segTaken = if canClaim then i < nextDay else i <= streak
			seg.BackgroundColor3 = if segToday
				then StudsUiKit.PALETTE.ACCENT_GOLD
				elseif segTaken then StudsUiKit.PALETTE.ACCENT_CASH
				else StudsUiKit.PALETTE.BG_VOID
		end
		for day, entry in cards do
			local today = canClaim and day == nextDay
			local taken = if canClaim then day < nextDay else day <= streak
			local core = DailyRewardConfig.DAYS[day].kind == "Core"
			entry.stamp.Visible = taken
			entry.state.Text = if today
				then "HEUTE"
				elseif taken then "Abgeholt"
				elseif core then "bringt Geld!"
				else ""
			entry.state.TextSize = 15
			entry.card.BackgroundColor3 = if today
				then UiTheme.COLORS.ACCENT_AMBER
				elseif taken then UiTheme.COLORS.ACCENT_SUCCESS
				elseif entry.isJackpot then Color3.fromRGB(48, 38, 22)
				else UiTheme.COLORS.BG_CARD
		end
		claim.Text = "Abholen!"
		claim.Visible = canClaim
		waiting.Text = _untilNext()
		waiting.Size = claim.Size
		waiting.Visible = not canClaim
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
			render()
			shell.setVisible(true)
		end,
	}
end

return DailyWindow
