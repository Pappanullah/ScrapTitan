--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController =
	require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local CrateRouletteModal = {}

local TIER_COLORS: { [string]: Color3 } = {
	Common = Color3.fromRGB(165, 175, 190),
	Rare = Color3.fromRGB(65, 185, 255),
	Epic = UiTheme.COLORS.ACCENT_CYAN,
	Mythic = UiTheme.COLORS.ACCENT_MAGENTA,
}

function CrateRouletteModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"GLÜCKSRAD",
		UiTheme.COLORS.ACCENT_MAGENTA,
		UDim2.fromOffset(680, 418)
	)
	local body = shell.body

	local oddsBar = Instance.new("Frame")
	oddsBar.Name = "OddsBar"
	oddsBar.Size = UDim2.new(1, 0, 0, 28)
	oddsBar.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	oddsBar.BackgroundTransparency = 0.2
	oddsBar.ZIndex = 33
	oddsBar.Parent = body
	Instance.new("UICorner", oddsBar).CornerRadius = UiTheme.RADII.MD

	local oddsStroke = Instance.new("UIStroke")
	oddsStroke.Color = UiTheme.COLORS.BG_ELEVATED
	oddsStroke.Thickness = UiTheme.STROKES.HAIRLINE
	oddsStroke.Parent = oddsBar

	local oddsLbl = Instance.new("TextLabel")
	oddsLbl.Size = UDim2.new(1, -16, 1, 0)
	oddsLbl.Position = UDim2.fromOffset(8, 0)
	oddsLbl.BackgroundTransparency = 1
	oddsLbl.Text =
		"Chancen: 65% Common • 25% Rare • 8% Epic • 2% Mythic (Pity: Epic 10 / Mythic 40)"
	oddsLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	oddsLbl.TextSize = 12
	oddsLbl.TextTruncate = Enum.TextTruncate.AtEnd
	oddsLbl.Font = Enum.Font.GothamBold
	oddsLbl.ZIndex = 34
	oddsLbl.Parent = oddsBar

	-- Roulette Viewport
	local viewport = Instance.new("Frame")
	viewport.Name = "RouletteViewport"
	viewport.Size = UDim2.new(1, 0, 0, 130)
	viewport.Position = UDim2.fromOffset(0, 36)
	viewport.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	viewport.ClipsDescendants = true
	viewport.ZIndex = 33
	viewport.Parent = body
	Instance.new("UICorner", viewport).CornerRadius = UiTheme.RADII.MD

	local vpStroke = Instance.new("UIStroke")
	vpStroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	vpStroke.Thickness = UiTheme.STROKES.PANEL
	vpStroke.Transparency = 0.25
	vpStroke.Parent = viewport

	local strip = Instance.new("Frame")
	strip.Name = "Strip"
	strip.Size = UDim2.fromOffset(36 * 108, 108)
	strip.Position = UDim2.fromOffset(0, 11)
	strip.BackgroundTransparency = 1
	strip.ZIndex = 34
	strip.Parent = viewport

	local needle = Instance.new("Frame")
	needle.Name = "Needle"
	needle.Size = UDim2.new(0, 4, 1, 0)
	needle.Position = UDim2.new(0.5, -2, 0, 0)
	needle.BackgroundColor3 = UiTheme.COLORS.ACCENT_GOLD
	needle.BorderSizePixel = 0
	needle.ZIndex = 38
	needle.Parent = viewport

	local tiles: { { frame: Frame, label: TextLabel, stripBar: Frame } } = {}
	for i = 1, 36 do
		local tile = Instance.new("Frame")
		tile.Size = UDim2.fromOffset(100, 108)
		tile.Position = UDim2.fromOffset((i - 1) * 108, 0)
		tile.BackgroundColor3 = UiTheme.COLORS.BG_CARD
		tile.ZIndex = 34
		tile.Parent = strip
		Instance.new("UICorner", tile).CornerRadius = UiTheme.RADII.MD

		local tileStroke = Instance.new("UIStroke")
		tileStroke.Color = TIER_COLORS.Common
		tileStroke.Thickness = UiTheme.STROKES.HAIRLINE
		tileStroke.Transparency = 0.25
		tileStroke.Parent = tile

		local stripBar = Instance.new("Frame")
		stripBar.Name = "RarityStrip"
		stripBar.Size = UDim2.new(1, -12, 0, 4)
		stripBar.Position = UDim2.new(0, 6, 1, -8)
		stripBar.BackgroundColor3 = TIER_COLORS.Common
		stripBar.BorderSizePixel = 0
		stripBar.ZIndex = 35
		stripBar.Parent = tile
		Instance.new("UICorner", stripBar).CornerRadius = UiTheme.RADII.SM

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -12, 1, -20)
		lbl.Position = UDim2.fromOffset(6, 6)
		lbl.BackgroundTransparency = 1
		lbl.Text = "CRATE"
		lbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		lbl.TextSize = 13
		lbl.TextWrapped = true
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Font = Enum.Font.GothamBlack
		lbl.ZIndex = 35
		lbl.Parent = tile

		table.insert(tiles, { frame = tile, label = lbl, stripBar = stripBar })
	end

	local resultPanel = Instance.new("Frame")
	resultPanel.Name = "ResultPanel"
	resultPanel.Size = UDim2.new(1, 0, 0, 96)
	resultPanel.Position = UDim2.fromOffset(0, 174)
	resultPanel.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
	resultPanel.ZIndex = 33
	resultPanel.Parent = body
	Instance.new("UICorner", resultPanel).CornerRadius = UiTheme.RADII.MD

	local resStroke = Instance.new("UIStroke")
	resStroke.Color = UiTheme.COLORS.BG_CARD
	resStroke.Thickness = UiTheme.STROKES.HAIRLINE
	resStroke.Parent = resultPanel

	local resultLbl = Instance.new("TextLabel")
	resultLbl.Size = UDim2.new(1, -20, 0, 30)
	resultLbl.Position = UDim2.fromOffset(10, 6)
	resultLbl.BackgroundTransparency = 1
	resultLbl.Text = "Bereit zum Drehen!"
	resultLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	resultLbl.TextSize = 17
	resultLbl.TextTruncate = Enum.TextTruncate.AtEnd
	resultLbl.Font = Enum.Font.GothamBlack
	resultLbl.ZIndex = 34
	resultLbl.Parent = resultPanel

	local epicPityBg = Instance.new("Frame")
	epicPityBg.Name = "EpicPityBar"
	epicPityBg.Size = UDim2.new(0.5, -16, 0, 22)
	epicPityBg.Position = UDim2.fromOffset(10, 42)
	epicPityBg.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	epicPityBg.ClipsDescendants = true
	epicPityBg.ZIndex = 34
	epicPityBg.Parent = resultPanel
	Instance.new("UICorner", epicPityBg).CornerRadius = UiTheme.RADII.SM

	local epicPityStroke = Instance.new("UIStroke")
	epicPityStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	epicPityStroke.Thickness = 1.2
	epicPityStroke.Transparency = 0.25
	epicPityStroke.Parent = epicPityBg

	local epicPityFill = Instance.new("Frame")
	epicPityFill.Name = "Fill"
	epicPityFill.Size = UDim2.fromScale(0, 1)
	epicPityFill.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	epicPityFill.BackgroundTransparency = 0.45
	epicPityFill.BorderSizePixel = 0
	epicPityFill.ZIndex = 34
	epicPityFill.Parent = epicPityBg

	local epicPityLbl = Instance.new("TextLabel")
	epicPityLbl.Size = UDim2.new(1, -12, 1, 0)
	epicPityLbl.Position = UDim2.fromOffset(6, 0)
	epicPityLbl.BackgroundTransparency = 1
	epicPityLbl.Text = "EPIC PITY: 0/10"
	epicPityLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	epicPityLbl.TextSize = 11
	epicPityLbl.TextTruncate = Enum.TextTruncate.AtEnd
	epicPityLbl.Font = Enum.Font.GothamBlack
	epicPityLbl.ZIndex = 35
	epicPityLbl.Parent = epicPityBg

	local mythicPityBg = Instance.new("Frame")
	mythicPityBg.Name = "MythicPityBar"
	mythicPityBg.Size = UDim2.new(0.5, -16, 0, 22)
	mythicPityBg.Position = UDim2.new(0.5, 6, 0, 42)
	mythicPityBg.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	mythicPityBg.ClipsDescendants = true
	mythicPityBg.ZIndex = 34
	mythicPityBg.Parent = resultPanel
	Instance.new("UICorner", mythicPityBg).CornerRadius = UiTheme.RADII.SM

	local mythicPityStroke = Instance.new("UIStroke")
	mythicPityStroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	mythicPityStroke.Thickness = 1.2
	mythicPityStroke.Transparency = 0.25
	mythicPityStroke.Parent = mythicPityBg

	local mythicPityFill = Instance.new("Frame")
	mythicPityFill.Name = "Fill"
	mythicPityFill.Size = UDim2.fromScale(0, 1)
	mythicPityFill.BackgroundColor3 = UiTheme.COLORS.ACCENT_MAGENTA
	mythicPityFill.BackgroundTransparency = 0.45
	mythicPityFill.BorderSizePixel = 0
	mythicPityFill.ZIndex = 34
	mythicPityFill.Parent = mythicPityBg

	local mythicPityLbl = Instance.new("TextLabel")
	mythicPityLbl.Size = UDim2.new(1, -12, 1, 0)
	mythicPityLbl.Position = UDim2.fromOffset(6, 0)
	mythicPityLbl.BackgroundTransparency = 1
	mythicPityLbl.Text = "MYTHIC PITY: 0/40"
	mythicPityLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	mythicPityLbl.TextSize = 11
	mythicPityLbl.TextTruncate = Enum.TextTruncate.AtEnd
	mythicPityLbl.Font = Enum.Font.GothamBlack
	mythicPityLbl.ZIndex = 35
	mythicPityLbl.Parent = mythicPityBg

	local pityLbl = Instance.new("TextLabel")
	pityLbl.Size = UDim2.new(1, -20, 0, 18)
	pityLbl.Position = UDim2.fromOffset(10, 70)
	pityLbl.BackgroundTransparency = 1
	pityLbl.Text = "Garantiert Epic bei 10 Spins • Garantiert Mythic bei 40 Spins"
	pityLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	pityLbl.TextSize = 11
	pityLbl.TextTruncate = Enum.TextTruncate.AtEnd
	pityLbl.Font = Enum.Font.GothamBold
	pityLbl.ZIndex = 34
	pityLbl.Parent = resultPanel

	local function _updatePityBars(pityEpic: number, pityMythic: number): ()
		local epicVal = math.clamp(pityEpic, 0, 10)
		local mythicVal = math.clamp(pityMythic, 0, 40)
		epicPityFill.Size = UDim2.fromScale(epicVal / 10, 1)
		epicPityLbl.Text = string.format("EPIC PITY: %d/10", epicVal)
		mythicPityFill.Size = UDim2.fromScale(mythicVal / 40, 1)
		mythicPityLbl.Text = string.format("MYTHIC PITY: %d/40", mythicVal)
	end

	local cashBtn = UiTheme.createTacticalButton(
		body,
		"CashSpinBtn",
		string.format("SPIN ($%d)", Monetization.CRATE_CONFIG.CASH_SPIN_COST),
		UiTheme.COLORS.ACCENT_MAGENTA,
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.fromOffset(260, 48),
		UiTheme.COLORS.ACCENT_MAGENTA
	)
	cashBtn.Position = UDim2.new(0.5, -270, 1, -54)
	cashBtn.TextSize = 15
	cashBtn.TextTruncate = Enum.TextTruncate.AtEnd
	cashBtn.ZIndex = 36

	local robuxBtn = UiTheme.createTacticalButton(
		body,
		"RobuxSpinBtn",
		"SPIN (99 R$)",
		UiTheme.COLORS.ACCENT_SUCCESS,
		UiTheme.COLORS.BG_VOID,
		UDim2.fromOffset(260, 48),
		UiTheme.COLORS.ACCENT_SUCCESS
	)
	robuxBtn.Position = UDim2.new(0.5, 10, 1, -54)
	robuxBtn.TextSize = 15
	robuxBtn.TextTruncate = Enum.TextTruncate.AtEnd
	robuxBtn.ZIndex = 36
	-- ohne angelegtes Produkt kann man nichts kaufen, also zeigt sich der Knopf nicht
	local robuxReady = Monetization.DEV_PRODUCTS.SpinWheel1x.id > 0
	robuxBtn.Visible = robuxReady

	local _spinning = false
	cashBtn.Activated:Connect(function()
		if not _spinning then
			Remotes.get("RequestSpin"):FireServer("Cash")
		end
	end)
	robuxBtn.Activated:Connect(function()
		if not _spinning then
			Remotes.get("RequestSpin"):FireServer("Robux")
		end
	end)

	local rng = Random.new()
	local sampleTiers = { "Common", "Common", "Common", "Rare", "Rare", "Epic", "Mythic" }

	local function _playRoulette(payload: Remotes.SpinResultPayload): ()
		_spinning = true
		shell.setVisible(true)
		strip.Position = UDim2.fromOffset(0, 11)
		resultLbl.Text = "Dreht..."
		resultLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM

		local winIndex = 30
		for i, t in ipairs(tiles) do
			local tier = if i == winIndex
				then payload.tier
				else sampleTiers[rng:NextInteger(1, #sampleTiers)]
			t.label.Text = if i == winIndex then payload.displayName else string.upper(tier)
			local col = TIER_COLORS[tier] or TIER_COLORS.Common
			t.frame.BackgroundColor3 = col:Lerp(UiTheme.COLORS.BG_VOID, 0.65)
			t.stripBar.BackgroundColor3 = col
			local st = t.frame:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = col
			end
		end

		local centerOffset = viewport.AbsoluteSize.X * 0.5
		if centerOffset < 10 then
			centerOffset = 328
		end
		local targetX = -((winIndex - 1) * 108 + 50 - centerOffset + rng:NextInteger(-18, 18))

		local tw = TweenService:Create(
			strip,
			TweenInfo.new(3.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(targetX, 11) }
		)
		tw:Play()

		task.spawn(function()
			for step = 1, 14 do
				if not _spinning then
					break
				end
				FeedbackController.playSfx("UI_CLICK")
				task.wait(0.08 + step * 0.02)
			end
		end)

		tw.Completed:Connect(function()
			_spinning = false
			resultLbl.Text =
				string.format("[%s] %s", string.upper(payload.tier), payload.displayName)
			resultLbl.TextColor3 = TIER_COLORS[payload.tier] or UiTheme.COLORS.TEXT_MAIN
			_updatePityBars(payload.pityEpic, payload.pityMythic)
		end)
	end

	return {
		shell = shell,
		playResult = _playRoulette,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			_updatePityBars(state.pityEpic, state.pityMythic)
			if (state.freeSpins or 0) > 0 then
				cashBtn.Text = string.format("GRATIS-SPIN (%d)", state.freeSpins)
				cashBtn.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				cashBtn.TextColor3 = UiTheme.COLORS.BG_VOID
				local st = cashBtn:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = UiTheme.COLORS.ACCENT_SUCCESS
				end
			else
				cashBtn.Text = string.format("SPIN ($%d)", Monetization.CRATE_CONFIG.CASH_SPIN_COST)
				cashBtn.BackgroundColor3 = UiTheme.COLORS.ACCENT_MAGENTA
				cashBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				local st = cashBtn:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = UiTheme.COLORS.ACCENT_MAGENTA
				end
			end
			-- Roblox ToS Pflicht: Robux-Spin ausblenden wenn Region gesperrt
			robuxBtn.Visible = robuxReady and not state.arePaidRandomItemsRestricted
		end,
		open = function(): ()
			shell.setVisible(true)
		end,
	}
end

return CrateRouletteModal
