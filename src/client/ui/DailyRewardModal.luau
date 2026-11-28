--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local DailyRewardModal = {}

function DailyRewardModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(parent, "7-TAGE DAILY STREAK", UiTheme.COLORS.OCHRE, UDim2.fromOffset(700, 420))
	local body = shell.body

	local infoLbl = Instance.new("TextLabel")
	infoLbl.Size = UDim2.new(1, 0, 0, 24)
	infoLbl.BackgroundTransparency = 1
	infoLbl.Font = Enum.Font.GothamBold
	infoLbl.TextSize = 13
	infoLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	infoLbl.Text = "Komm jeden Tag (UTC) zurück für stärkere Belohnungen & den exklusiven Tag-7-Kern!"
	infoLbl.Parent = body

	local gridFrame = Instance.new("Frame")
	gridFrame.Size = UDim2.new(1, 0, 0, 156)
	gridFrame.Position = UDim2.fromOffset(0, 32)
	gridFrame.BackgroundTransparency = 1
	gridFrame.Parent = body

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.new(0.333, -8, 0, 72)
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
		local card = Instance.new("Frame")
		card.LayoutOrder = day
		card.BackgroundColor3 = UiTheme.COLORS.BG_CARD
		card.Parent = gridFrame
		UiTheme.stylePanel(card, def.color, 8)

		local dayLbl = Instance.new("TextLabel")
		dayLbl.Size = UDim2.new(0.5, 0, 0, 20)
		dayLbl.Position = UDim2.fromOffset(8, 4)
		dayLbl.BackgroundTransparency = 1
		dayLbl.Font = Enum.Font.GothamBlack
		dayLbl.TextSize = 12
		dayLbl.TextXAlignment = Enum.TextXAlignment.Left
		dayLbl.TextColor3 = def.color
		dayLbl.Text = "TAG " .. tostring(day)
		dayLbl.Parent = card

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Size = UDim2.new(0.5, -8, 0, 20)
		statusLbl.Position = UDim2.new(0.5, 0, 0, 4)
		statusLbl.BackgroundTransparency = 1
		statusLbl.Font = Enum.Font.GothamBold
		statusLbl.TextSize = 11
		statusLbl.TextXAlignment = Enum.TextXAlignment.Right
		statusLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		statusLbl.Text = ""
		statusLbl.Parent = card

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -16, 0, 22)
		titleLbl.Position = UDim2.fromOffset(8, 26)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 15
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		titleLbl.Text = def.title
		titleLbl.Parent = card

		local subLbl = Instance.new("TextLabel")
		subLbl.Size = UDim2.new(1, -16, 0, 16)
		subLbl.Position = UDim2.fromOffset(8, 48)
		subLbl.BackgroundTransparency = 1
		subLbl.Font = Enum.Font.Gotham
		subLbl.TextSize = 11
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		subLbl.Text = def.subtitle
		subLbl.Parent = card

		dayCards[day] = {
			frame = card,
			statusLbl = statusLbl,
			accent = def.color,
		}
	end

	-- Tag 7 Hero-Karte
	local def7 = DailyRewardConfig.DAYS[7]
	local heroCard = Instance.new("Frame")
	heroCard.Size = UDim2.new(1, 0, 0, 84)
	heroCard.Position = UDim2.fromOffset(0, 198)
	heroCard.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	heroCard.Parent = body
	UiTheme.stylePanel(heroCard, def7.color, 10)

	local heroDayLbl = Instance.new("TextLabel")
	heroDayLbl.Size = UDim2.new(0.5, 0, 0, 24)
	heroDayLbl.Position = UDim2.fromOffset(14, 8)
	heroDayLbl.BackgroundTransparency = 1
	heroDayLbl.Font = Enum.Font.GothamBlack
	heroDayLbl.TextSize = 14
	heroDayLbl.TextXAlignment = Enum.TextXAlignment.Left
	heroDayLbl.TextColor3 = def7.color
	heroDayLbl.Text = "TAG 7 — HAUPTPREIS"
	heroDayLbl.Parent = heroCard

	local heroStatusLbl = Instance.new("TextLabel")
	heroStatusLbl.Size = UDim2.new(0.5, -14, 0, 24)
	heroStatusLbl.Position = UDim2.new(0.5, 0, 0, 8)
	heroStatusLbl.BackgroundTransparency = 1
	heroStatusLbl.Font = Enum.Font.GothamBlack
	heroStatusLbl.TextSize = 13
	heroStatusLbl.TextXAlignment = Enum.TextXAlignment.Right
	heroStatusLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	heroStatusLbl.Text = ""
	heroStatusLbl.Parent = heroCard

	local heroTitle = Instance.new("TextLabel")
	heroTitle.Size = UDim2.new(1, -28, 0, 28)
	heroTitle.Position = UDim2.fromOffset(14, 34)
	heroTitle.BackgroundTransparency = 1
	heroTitle.Font = Enum.Font.GothamBlack
	heroTitle.TextSize = 20
	heroTitle.TextXAlignment = Enum.TextXAlignment.Left
	heroTitle.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	heroTitle.Text = def7.title .. "  (" .. def7.subtitle .. ")"
	heroTitle.Parent = heroCard

	dayCards[7] = {
		frame = heroCard,
		statusLbl = heroStatusLbl,
		accent = def7.color,
	}

	local claimBtn = Instance.new("TextButton")
	claimBtn.Size = UDim2.fromOffset(290, 46)
	claimBtn.Position = UDim2.new(0.5, -145, 1, -52)
	claimBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
	claimBtn.Font = Enum.Font.GothamBlack
	claimBtn.TextSize = 16
	claimBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	claimBtn.Text = "BELOHNUNG ABHOLEN"
	claimBtn.Parent = body
	UiTheme.stylePanel(claimBtn, UiTheme.COLORS.GREEN, 10)
	UiTheme.addButtonJuice(claimBtn)

	claimBtn.Activated:Connect(function()
		Remotes.get("ClaimDailyReward"):FireServer()
	end)

	local function updateState(state: Remotes.PlayerStatePayload): ()
		local streak = state.dailyStreak or 0
		local canClaim = state.dailyCanClaim == true
		local nextDay = state.dailyNextDay or 1

		for day = 1, 7 do
			local card = dayCards[day]
			local stroke = card.frame:FindFirstChildOfClass("UIStroke")
			if canClaim and day == nextDay then
				card.statusLbl.Text = "HEUTE!"
				card.statusLbl.TextColor3 = Color3.fromRGB(255, 215, 70)
				card.frame.BackgroundColor3 = Color3.fromRGB(45, 62, 50)
				if stroke then
					stroke.Color = Color3.fromRGB(255, 215, 70)
				end
			elseif (canClaim and day < nextDay) or (not canClaim and day <= streak) then
				card.statusLbl.Text = "ABGEHOLT ✓"
				card.statusLbl.TextColor3 = UiTheme.COLORS.GREEN
				card.frame.BackgroundColor3 = Color3.fromRGB(26, 40, 32)
				if stroke then
					stroke.Color = UiTheme.COLORS.GREEN
				end
			else
				card.statusLbl.Text = "TAG " .. tostring(day)
				card.statusLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
				card.frame.BackgroundColor3 = if day == 7 then UiTheme.COLORS.BG_PANEL else UiTheme.COLORS.BG_CARD
				if stroke then
					stroke.Color = card.accent
				end
			end
		end

		if canClaim then
			claimBtn.Text = string.format("TAG %d ABHOLEN!", nextDay)
			claimBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
		else
			claimBtn.Text = "Morgen wieder verfügbar!"
			claimBtn.BackgroundColor3 = Color3.fromRGB(60, 64, 74)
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
