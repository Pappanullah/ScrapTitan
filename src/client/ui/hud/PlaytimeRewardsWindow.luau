--!strict

-- Playtime-Rewards-Modal: 8 Zeitstufen im 4x2-Studs-Grid mit Sunburst, Checkmark-Stamp & Live-Timer.

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

local PlaytimeRewardsWindow = {}

local TIERS = {
	{ minutes = 5, label = "5 min", reward = "$250", icon = "icon_cash" },
	{ minutes = 10, label = "10 min", reward = "$500", icon = "icon_cash" },
	{ minutes = 15, label = "15 min", reward = "Gift Box", icon = "icon_gift_box" },
	{ minutes = 25, label = "25 min", reward = "x2 Cash", icon = "icon_boost_cash" },
	{ minutes = 40, label = "40 min", reward = "$1.5K", icon = "icon_cash" },
	{ minutes = 60, label = "60 min", reward = "x2 Luck", icon = "icon_boost_luck" },
	{ minutes = 90, label = "90 min", reward = "Core", icon = "icon_titan_core" },
	{ minutes = 120, label = "120 min", reward = "Jackpot", icon = "icon_crate_legendary" },
}

function PlaytimeRewardsWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"ZEIT-BELOHNUNGEN",
		StudsUiKit.PALETTE.ACCENT_GOLD,
		UDim2.fromOffset(660, 386)
	)
	local body = shell.body

	local cards: {
		{
			card: Frame,
			stamp: ImageLabel,
			burst: ImageLabel,
			state: TextLabel,
		}
	} =
		{}

	for i, tier in ipairs(TIERS) do
		local col = (i - 1) % 4
		local row = (i - 1) // 4
		local card = WindowKit.box(body, StudsUiKit.PALETTE.BG_CARD)
		card.Name = "PlaytimeTier_" .. tostring(i)
		card.ClipsDescendants = true
		card.Position = UDim2.new(col * 0.25, 4, 0, 6 + row * 124)
		card.Size = UDim2.new(0.25, -8, 0, 116)
		WindowKit.outline(card)

		local burst = StudsUiKit.createSunburst(card, StudsUiKit.PALETTE.ACCENT_GOLD, 0.35, 34)
		burst.Visible = false

		local timeLbl = WindowKit.label(card, tier.label, 15, 4, 18)
		timeLbl.TextColor3 = StudsUiKit.PALETTE.TEXT_DIM
		timeLbl.ZIndex = 36

		StudsUiKit.createIcon(
			card,
			tier.icon,
			UDim2.fromOffset(44, 44),
			UDim2.new(0.5, -22, 0, 24),
			36
		)

		local rewardLbl = WindowKit.label(card, tier.reward, 18, 68, 22)
		rewardLbl.TextStrokeTransparency = 0.15
		rewardLbl.ZIndex = 36

		local stateLbl = WindowKit.label(card, "", 14, 90, 20)
		stateLbl.ZIndex = 36

		local stamp =
			StudsUiKit.createCheckmark(card, UDim2.fromOffset(26, 26), UDim2.new(1, -30, 0, 4), 39)
		stamp.Visible = false

		cards[i] = { card = card, stamp = stamp, burst = burst, state = stateLbl }
	end

	-- Fortschrittsbalken unten
	local barBack = WindowKit.box(body, StudsUiKit.PALETTE.BG_VOID)
	barBack.Position = UDim2.new(0, 4, 1, -50)
	barBack.Size = UDim2.new(1, -8, 0, 42)
	barBack.ZIndex = 34
	WindowKit.outline(barBack)

	local barFill = WindowKit.box(barBack, StudsUiKit.PALETTE.ACCENT_CASH)
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.ZIndex = 35
	StudsUiKit.applyBarStripes(barFill, 0.72, 36)

	local barText = WindowKit.label(barBack, "Nächstes Geschenk", 18, 0, 42)
	barText.ZIndex = 37
	barText.TextStrokeTransparency = 0.1

	local function update(elapsedSeconds: number, nextLeftSeconds: number): ()
		local elapsedMin = elapsedSeconds / 60
		local nextIdx = #TIERS
		for i, tier in ipairs(TIERS) do
			local entry = cards[i]
			local done = elapsedMin >= tier.minutes
			if not done and nextIdx == #TIERS then
				nextIdx = i
			end
			entry.stamp.Visible = done
			entry.burst.Visible = not done and i == nextIdx
			entry.card.BackgroundColor3 = if done
				then Color3.fromRGB(28, 72, 46)
				elseif i == nextIdx then Color3.fromRGB(58, 48, 22)
				else StudsUiKit.PALETTE.BG_CARD
			entry.state.Text = if done
				then "Abgeholt"
				elseif i == nextIdx then "Nächstes Geschenk"
				else string.format("%d min", tier.minutes)
			entry.state.TextColor3 = if done
				then StudsUiKit.PALETTE.ACCENT_CASH
				elseif i == nextIdx then StudsUiKit.PALETTE.ACCENT_GOLD
				else StudsUiKit.PALETTE.TEXT_DIM
		end
		local ratio = math.clamp(elapsedMin / TIERS[#TIERS].minutes, 0, 1)
		barFill.Size = UDim2.fromScale(ratio, 1)
		if nextLeftSeconds > 0 then
			local m = nextLeftSeconds // 60
			local s = nextLeftSeconds % 60
			barText.Text = string.format("Nächstes Geschenk: %d:%02d", m, s)
		else
			barText.Text = "Bonus bereit!"
		end
	end

	update(0, 300)

	return {
		shell = shell,
		update = update,
		toggle = function(): ()
			shell.setVisible(not shell.isVisible())
		end,
	}
end

return PlaytimeRewardsWindow
