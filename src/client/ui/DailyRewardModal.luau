--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local DailyWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("DailyWindow"))

local DailyRewardModal = {}

-- MainHud traegt hier ein, wie die Kisten-Ansicht aufgeht
DailyRewardModal.onOpenCrate = nil :: (() -> ())?

local function _setCardState(
	cardFrame: Frame,
	bgColor: Color3,
	borderColor: Color3,
	thickness: number,
	transparency: number
): ()
	cardFrame.BackgroundColor3 = bgColor
	local stroke = cardFrame:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = borderColor
		stroke.Thickness = thickness
		stroke.Transparency = transparency
	end
	local strip = cardFrame:FindFirstChild("RarityStrip")
	if strip and strip:IsA("Frame") then
		strip.BackgroundColor3 = borderColor
	end
end

function DailyRewardModal.create(parent: Instance)
	if FeatureFlags.NEW_HUD then
		return DailyWindow.create(parent, function()
			if DailyRewardModal.onOpenCrate then
				DailyRewardModal.onOpenCrate()
			end
		end) :: any
	end
	local shell = UiTheme.createModalShell(
		parent,
		"7-TAGE DAILY STREAK",
		UiTheme.COLORS.ACCENT_GOLD,
		UDim2.fromOffset(720, 440)
	)
	local body = shell.body

	local infoBanner = Instance.new("Frame")
	infoBanner.Name = "InfoBanner"
	infoBanner.Size = UDim2.new(1, 0, 0, 32)
	infoBanner.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	infoBanner.BackgroundTransparency = 0.08
	infoBanner.ZIndex = 33
	infoBanner.Parent = body
	Instance.new("UICorner", infoBanner).CornerRadius = UiTheme.RADII.MD

	local infoStroke = Instance.new("UIStroke")
	infoStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	infoStroke.Thickness = UiTheme.STROKES.HAIRLINE
	infoStroke.Transparency = 0.65
	infoStroke.Parent = infoBanner

	local infoLbl = Instance.new("TextLabel")
	infoLbl.Size = UDim2.new(1, -20, 1, 0)
	infoLbl.Position = UDim2.fromOffset(10, 0)
	infoLbl.BackgroundTransparency = 1
	infoLbl.Font = Enum.Font.GothamBold
	infoLbl.TextSize = 12
	infoLbl.TextTruncate = Enum.TextTruncate.AtEnd
	infoLbl.TextXAlignment = Enum.TextXAlignment.Left
	infoLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	infoLbl.Text =
		"Komm jeden Tag (UTC) zurück für stärkere Belohnungen & den exklusiven Tag-7-Kern!"
	infoLbl.ZIndex = 34
	infoLbl.Parent = infoBanner

	local gridFrame = Instance.new("Frame")
	gridFrame.Name = "DaysGrid"
	gridFrame.Size = UDim2.new(1, 0, 0, 166)
	gridFrame.Position = UDim2.fromOffset(0, 42)
	gridFrame.BackgroundTransparency = 1
	gridFrame.ZIndex = 33
	gridFrame.Parent = body

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.new(0.333, -7, 0, 78)
	gridLayout.CellPadding = UDim2.fromOffset(10, 10)
	gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	gridLayout.Parent = gridFrame

	type DayCardWidgets = {
		frame: Frame,
		statusLbl: TextLabel,
		accent: Color3,
	}
	local dayCards: { [number]: DayCardWidgets } = {}

	for day = 1, 6 do
		local def = DailyRewardConfig.DAYS[day]
		local card = UiTheme.createRarityCard(gridFrame, "Day_" .. tostring(day), def.color)
		card.LayoutOrder = day
		card.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED

		local dayLbl = Instance.new("TextLabel")
		dayLbl.Size = UDim2.new(0.45, -12, 0, 20)
		dayLbl.Position = UDim2.fromOffset(12, 6)
		dayLbl.BackgroundTransparency = 1
		dayLbl.Font = Enum.Font.GothamBlack
		dayLbl.TextSize = 12
		dayLbl.TextXAlignment = Enum.TextXAlignment.Left
		dayLbl.TextColor3 = def.color
		dayLbl.Text = "TAG " .. tostring(day)
		dayLbl.ZIndex = 35
		dayLbl.Parent = card

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Size = UDim2.new(0.55, -10, 0, 20)
		statusLbl.Position = UDim2.new(0.45, 0, 0, 6)
		statusLbl.BackgroundTransparency = 1
		statusLbl.Font = Enum.Font.GothamBlack
		statusLbl.TextSize = 11
		statusLbl.TextXAlignment = Enum.TextXAlignment.Right
		statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
		statusLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		statusLbl.Text = ""
		statusLbl.ZIndex = 35
		statusLbl.Parent = card

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -22, 0, 22)
		titleLbl.Position = UDim2.fromOffset(12, 28)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 14
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		titleLbl.Text = def.title
		titleLbl.ZIndex = 35
		titleLbl.Parent = card

		local subLbl = Instance.new("TextLabel")
		subLbl.Size = UDim2.new(1, -22, 0, 18)
		subLbl.Position = UDim2.fromOffset(12, 52)
		subLbl.BackgroundTransparency = 1
		subLbl.Font = Enum.Font.Gotham
		subLbl.TextSize = 11
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.TextTruncate = Enum.TextTruncate.AtEnd
		subLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		subLbl.Text = def.subtitle
		subLbl.ZIndex = 35
		subLbl.Parent = card

		dayCards[day] = {
			frame = card,
			statusLbl = statusLbl,
			accent = def.color,
		}
	end

	-- Tag 7 Hero-Karte
	local def7 = DailyRewardConfig.DAYS[7]
	local heroCard =
		UiTheme.createRarityCard(body, "Day_7_Hero", def7.color, UDim2.new(1, 0, 0, 86))
	heroCard.Position = UDim2.fromOffset(0, 218)
	heroCard.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
	heroCard.ZIndex = 33

	local heroDayLbl = Instance.new("TextLabel")
	heroDayLbl.Size = UDim2.new(0.5, -16, 0, 24)
	heroDayLbl.Position = UDim2.fromOffset(16, 10)
	heroDayLbl.BackgroundTransparency = 1
	heroDayLbl.Font = Enum.Font.GothamBlack
	heroDayLbl.TextSize = 14
	heroDayLbl.TextXAlignment = Enum.TextXAlignment.Left
	heroDayLbl.TextColor3 = def7.color
	heroDayLbl.Text = "TAG 7 — HAUPTPREIS"
	heroDayLbl.ZIndex = 35
	heroDayLbl.Parent = heroCard

	local heroStatusLbl = Instance.new("TextLabel")
	heroStatusLbl.Size = UDim2.new(0.5, -16, 0, 24)
	heroStatusLbl.Position = UDim2.new(0.5, 0, 0, 10)
	heroStatusLbl.BackgroundTransparency = 1
	heroStatusLbl.Font = Enum.Font.GothamBlack
	heroStatusLbl.TextSize = 13
	heroStatusLbl.TextXAlignment = Enum.TextXAlignment.Right
	heroStatusLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	heroStatusLbl.Text = ""
	heroStatusLbl.ZIndex = 35
	heroStatusLbl.Parent = heroCard

	local heroTitle = Instance.new("TextLabel")
	heroTitle.Size = UDim2.new(1, -32, 0, 32)
	heroTitle.Position = UDim2.fromOffset(16, 40)
	heroTitle.BackgroundTransparency = 1
	heroTitle.Font = Enum.Font.GothamBlack
	heroTitle.TextSize = 19
	heroTitle.TextXAlignment = Enum.TextXAlignment.Left
	heroTitle.TextTruncate = Enum.TextTruncate.AtEnd
	heroTitle.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	heroTitle.Text = def7.title .. "  (" .. def7.subtitle .. ")"
	heroTitle.ZIndex = 35
	heroTitle.Parent = heroCard

	dayCards[7] = {
		frame = heroCard,
		statusLbl = heroStatusLbl,
		accent = def7.color,
	}

	local claimBtn = UiTheme.createTacticalButton(
		body,
		"ClaimDailyButton",
		"BELOHNUNG ABHOLEN",
		UiTheme.COLORS.ACCENT_SUCCESS,
		UiTheme.COLORS.BG_VOID,
		UDim2.fromOffset(300, 46),
		UiTheme.COLORS.ACCENT_GOLD
	)
	claimBtn.Position = UDim2.new(0.5, -150, 1, -52)
	claimBtn.TextSize = 15
	claimBtn.ZIndex = 34

	claimBtn.Activated:Connect(function()
		Remotes.get("ClaimDailyReward"):FireServer()
	end)

	local function updateState(state: Remotes.PlayerStatePayload): ()
		local streak = state.dailyStreak or 0
		local canClaim = state.dailyCanClaim == true
		local nextDay = state.dailyNextDay or 1

		for day = 1, 7 do
			local card = dayCards[day]
			if canClaim and day == nextDay then
				card.statusLbl.Text = "VERFÜGBAR!"
				card.statusLbl.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
				_setCardState(
					card.frame,
					UiTheme.COLORS.BG_ELEVATED,
					UiTheme.COLORS.ACCENT_GOLD,
					UiTheme.STROKES.ACCENT,
					0
				)
			elseif (canClaim and day < nextDay) or (not canClaim and day <= streak) then
				card.statusLbl.Text = "ABGEHOLT ✓"
				card.statusLbl.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				_setCardState(
					card.frame,
					UiTheme.COLORS.BG_GLASS,
					UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.STROKES.HAIRLINE,
					0.2
				)
			else
				card.statusLbl.Text = "GESPERRT"
				card.statusLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
				_setCardState(
					card.frame,
					UiTheme.COLORS.BG_DARK,
					card.accent,
					UiTheme.STROKES.HAIRLINE,
					0.55
				)
			end
		end

		local btnStroke = claimBtn:FindFirstChildOfClass("UIStroke")
		if canClaim then
			claimBtn.Text = string.format("TAG %d ABHOLEN!", nextDay)
			claimBtn.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
			claimBtn.TextColor3 = UiTheme.COLORS.BG_VOID
			if btnStroke then
				btnStroke.Color = UiTheme.COLORS.ACCENT_GOLD
			end
		else
			claimBtn.Text = "Morgen wieder verfügbar!"
			claimBtn.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
			claimBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
			if btnStroke then
				btnStroke.Color = UiTheme.COLORS.BG_CARD
			end
		end
	end

	return {
		shell = shell,
		open = function(): ()
			shell.setVisible(true)
		end,
		updateState = updateState,
	}
end

return DailyRewardModal
