--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local CrateRouletteModal = {}

local TIER_COLORS: { [string]: Color3 } = {
	Common = Color3.fromRGB(165, 175, 190),
	Rare = Color3.fromRGB(65, 185, 255),
	Epic = Color3.fromRGB(0, 240, 255),
	Mythic = Color3.fromRGB(205, 65, 255),
}

function CrateRouletteModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(parent, "TITAN CRATE — ROULETTE", UiTheme.COLORS.PURPLE, UDim2.fromOffset(660, 390))
	local body = shell.body

	local oddsLbl = Instance.new("TextLabel")
	oddsLbl.Size = UDim2.new(1, 0, 0, 24)
	oddsLbl.BackgroundTransparency = 1
	oddsLbl.Text = "Chancen: 65% Common • 25% Rare • 8% Epic • 2% Mythic (Pity: Epic 10 / Mythic 40)"
	oddsLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	oddsLbl.TextScaled = true
	oddsLbl.Font = Enum.Font.Gotham
	oddsLbl.Parent = body

	-- Roulette Viewport
	local viewport = Instance.new("Frame")
	viewport.Size = UDim2.new(1, 0, 0, 124)
	viewport.Position = UDim2.fromOffset(0, 34)
	viewport.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	viewport.ClipsDescendants = true
	viewport.Parent = body
	UiTheme.stylePanel(viewport, UiTheme.COLORS.PURPLE, 10)

	local strip = Instance.new("Frame")
	strip.Size = UDim2.fromOffset(36 * 108, 104)
	strip.Position = UDim2.fromOffset(0, 10)
	strip.BackgroundTransparency = 1
	strip.Parent = viewport

	local needle = Instance.new("Frame")
	needle.Size = UDim2.new(0, 4, 1, 0)
	needle.Position = UDim2.new(0.5, -2, 0, 0)
	needle.BackgroundColor3 = UiTheme.COLORS.OCHRE
	needle.BorderSizePixel = 0
	needle.ZIndex = 10
	needle.Parent = viewport

	local tiles: { { frame: Frame, label: TextLabel } } = {}
	for i = 1, 36 do
		local tile = Instance.new("Frame")
		tile.Size = UDim2.fromOffset(100, 104)
		tile.Position = UDim2.fromOffset((i - 1) * 108, 0)
		tile.BackgroundColor3 = UiTheme.COLORS.BG_CARD
		tile.Parent = strip
		UiTheme.stylePanel(tile, TIER_COLORS.Common, 8)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -10, 1, -10)
		lbl.Position = UDim2.fromOffset(5, 5)
		lbl.BackgroundTransparency = 1
		lbl.Text = "CRATE"
		lbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Parent = tile
		table.insert(tiles, { frame = tile, label = lbl })
	end

	local resultLbl = Instance.new("TextLabel")
	resultLbl.Size = UDim2.new(1, 0, 0, 34)
	resultLbl.Position = UDim2.fromOffset(0, 170)
	resultLbl.BackgroundTransparency = 1
	resultLbl.Text = "Bereit zum Drehen!"
	resultLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	resultLbl.TextScaled = true
	resultLbl.Font = Enum.Font.GothamBold
	resultLbl.Parent = body

	local pityLbl = Instance.new("TextLabel")
	pityLbl.Size = UDim2.new(1, 0, 0, 24)
	pityLbl.Position = UDim2.fromOffset(0, 210)
	pityLbl.BackgroundTransparency = 1
	pityLbl.Text = "Pity: Epic 0/10 | Mythic 0/40"
	pityLbl.TextColor3 = UiTheme.COLORS.CYAN
	pityLbl.TextScaled = true
	pityLbl.Font = Enum.Font.Gotham
	pityLbl.Parent = body

	local cashBtn = Instance.new("TextButton")
	cashBtn.Size = UDim2.fromOffset(250, 48)
	cashBtn.Position = UDim2.new(0.5, -260, 1, -56)
	cashBtn.BackgroundColor3 = UiTheme.COLORS.PURPLE
	cashBtn.Text = string.format("SPIN ($%d)", Monetization.CRATE_CONFIG.CASH_SPIN_COST)
	cashBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	cashBtn.TextScaled = true
	cashBtn.Font = Enum.Font.GothamBold
	cashBtn.Parent = body
	Instance.new("UICorner", cashBtn).CornerRadius = UDim.new(0, 8)
	UiTheme.addButtonJuice(cashBtn)

	local robuxBtn = Instance.new("TextButton")
	robuxBtn.Size = UDim2.fromOffset(250, 48)
	robuxBtn.Position = UDim2.new(0.5, 10, 1, -56)
	robuxBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
	robuxBtn.Text = "SPIN (99 R$)"
	robuxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	robuxBtn.TextScaled = true
	robuxBtn.Font = Enum.Font.GothamBold
	robuxBtn.Parent = body
	Instance.new("UICorner", robuxBtn).CornerRadius = UDim.new(0, 8)
	UiTheme.addButtonJuice(robuxBtn)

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
		strip.Position = UDim2.fromOffset(0, 10)
		resultLbl.Text = "Dreht..."
		resultLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM

		local winIndex = 30
		for i, t in ipairs(tiles) do
			local tier = if i == winIndex then payload.tier else sampleTiers[rng:NextInteger(1, #sampleTiers)]
			t.label.Text = if i == winIndex then payload.displayName else string.upper(tier)
			local col = TIER_COLORS[tier] or TIER_COLORS.Common
			t.frame.BackgroundColor3 = col:Lerp(UiTheme.COLORS.BG_DARK, 0.55)
			local st = t.frame:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = col
			end
		end

		local centerOffset = viewport.AbsoluteSize.X * 0.5
		if centerOffset < 10 then
			centerOffset = 318
		end
		local targetX = -((winIndex - 1) * 108 + 50 - centerOffset + rng:NextInteger(-18, 18))

		local tw = TweenService:Create(
			strip,
			TweenInfo.new(3.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(targetX, 10) }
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
			resultLbl.Text = string.format("[%s] %s", string.upper(payload.tier), payload.displayName)
			resultLbl.TextColor3 = TIER_COLORS[payload.tier] or UiTheme.COLORS.TEXT_MAIN
			pityLbl.Text = string.format("Pity: Epic %d/10 | Mythic %d/40", payload.pityEpic, payload.pityMythic)
		end)
	end

	return {
		shell = shell,
		playResult = _playRoulette,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			pityLbl.Text = string.format("Pity: Epic %d/10 | Mythic %d/40", state.pityEpic, state.pityMythic)
			if (state.freeSpins or 0) > 0 then
				cashBtn.Text = string.format("GRATIS-SPIN (%d)", state.freeSpins)
				cashBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
			else
				cashBtn.Text = string.format("SPIN ($%d)", Monetization.CRATE_CONFIG.CASH_SPIN_COST)
				cashBtn.BackgroundColor3 = UiTheme.COLORS.PURPLE
			end
			-- Roblox ToS Pflicht: Robux-Spin ausblenden wenn Region gesperrt
			robuxBtn.Visible = not state.arePaidRandomItemsRestricted
		end,
		open = function(): ()
			shell.setVisible(true)
		end,
	}
end

return CrateRouletteModal
