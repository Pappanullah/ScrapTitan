--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RelicConfig = require(Shared:WaitForChild("config"):WaitForChild("RelicConfig"))
local SeasonPassConfig = require(Shared:WaitForChild("config"):WaitForChild("SeasonPassConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local SeasonPassModal = {}

type TabId = "Pass" | "Relics"

function SeasonPassModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"SCRAP-PASS & RELIKT-SCHMIEDE",
		UiTheme.COLORS.CYAN,
		UDim2.fromOffset(740, 490)
	)
	local body = shell.body

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, 0, 0, 36)
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 32
	tabBar.Parent = body

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabBar

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -44)
	content.Position = UDim2.fromOffset(0, 44)
	content.BackgroundTransparency = 1
	content.ZIndex = 32
	content.Parent = body

	local activeTab: TabId = "Pass"
	local latestState: Remotes.PlayerStatePayload? = nil
	local tabButtons: { [TabId]: TextButton } = {}

	local function _clearContent(): ()
		for _, child in ipairs(content:GetChildren()) do
			child:Destroy()
		end
	end

	local function _updateTabStyles(): ()
		for id, btn in pairs(tabButtons) do
			local isSelected = id == activeTab
			btn.BackgroundColor3 = if isSelected then UiTheme.COLORS.CYAN else UiTheme.COLORS.BG_CARD
			btn.TextColor3 = if isSelected then UiTheme.COLORS.BG_DARK else UiTheme.COLORS.TEXT_MAIN
			local stroke = btn:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = if isSelected then UiTheme.COLORS.CYAN else Color3.fromRGB(62, 72, 90)
			end
		end
	end

	local function _renderPassTab(state: Remotes.PlayerStatePayload?): ()
		local seasonXp = if state then state.seasonXp else 0
		local currentTier, xpInTier, xpNeed = SeasonPassConfig.getTierFromXp(seasonXp)
		local isMaxTier = currentTier >= SeasonPassConfig.MAX_TIER

		local summaryCard = Instance.new("Frame")
		summaryCard.Name = "SummaryCard"
		summaryCard.Size = UDim2.new(1, 0, 0, 64)
		summaryCard.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
		summaryCard.ZIndex = 33
		summaryCard.Parent = content
		UiTheme.stylePanel(summaryCard, UiTheme.COLORS.CYAN, 10)

		local tierLbl = Instance.new("TextLabel")
		tierLbl.Size = UDim2.new(0.5, -12, 0, 26)
		tierLbl.Position = UDim2.fromOffset(14, 8)
		tierLbl.BackgroundTransparency = 1
		tierLbl.Font = Enum.Font.GothamBlack
		tierLbl.TextSize = 18
		tierLbl.TextXAlignment = Enum.TextXAlignment.Left
		tierLbl.TextColor3 = UiTheme.COLORS.CYAN
		tierLbl.Text = string.format("Tier %d / %d", currentTier, SeasonPassConfig.MAX_TIER)
		tierLbl.ZIndex = 34
		tierLbl.Parent = summaryCard

		local xpLbl = Instance.new("TextLabel")
		xpLbl.Size = UDim2.new(0.5, -14, 0, 26)
		xpLbl.Position = UDim2.new(0.5, 0, 0, 8)
		xpLbl.BackgroundTransparency = 1
		xpLbl.Font = Enum.Font.GothamBold
		xpLbl.TextSize = 13
		xpLbl.TextXAlignment = Enum.TextXAlignment.Right
		xpLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		xpLbl.Text = if isMaxTier
			then "MAX TIER ERREICHT!"
			else string.format("%d / %d XP bis Tier %d", xpInTier, xpNeed, currentTier + 1)
		xpLbl.ZIndex = 34
		xpLbl.Parent = summaryCard

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -28, 0, 14)
		barBg.Position = UDim2.fromOffset(14, 40)
		barBg.BackgroundColor3 = UiTheme.COLORS.BG_DARK
		barBg.ZIndex = 34
		barBg.Parent = summaryCard
		Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 7)

		local fillRatio = if isMaxTier then 1 else math.clamp(xpInTier / math.max(1, xpNeed), 0, 1)
		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(fillRatio, 1)
		barFill.BackgroundColor3 = UiTheme.COLORS.CYAN
		barFill.ZIndex = 35
		barFill.Parent = barBg
		Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 7)

		local listScroll = Instance.new("ScrollingFrame")
		listScroll.Name = "TierList"
		listScroll.Size = UDim2.new(1, 0, 1, -72)
		listScroll.Position = UDim2.fromOffset(0, 72)
		listScroll.BackgroundTransparency = 1
		listScroll.BorderSizePixel = 0
		listScroll.ScrollBarThickness = 6
		listScroll.ScrollBarImageColor3 = UiTheme.COLORS.CYAN
		listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listScroll.ZIndex = 33
		listScroll.Parent = content

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 8)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = listScroll

		local listPad = Instance.new("UIPadding")
		listPad.PaddingRight = UDim.new(0, 8)
		listPad.PaddingBottom = UDim.new(0, 4)
		listPad.Parent = listScroll

		local claimedMap = if state and state.claimedPassTiers then state.claimedPassTiers else nil

		for t = 1, SeasonPassConfig.MAX_TIER do
			local reward = SeasonPassConfig.REWARDS[t]
			local unlocked = currentTier >= t
			local claimed = if claimedMap then claimedMap[tostring(t)] == true else false
			local canClaim = unlocked and not claimed

			local row = Instance.new("Frame")
			row.Name = "Tier_" .. tostring(t)
			row.LayoutOrder = t
			row.Size = UDim2.new(1, 0, 0, 56)
			row.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			row.ZIndex = 34
			row.Parent = listScroll
			local rowAccent = if canClaim
				then UiTheme.COLORS.GREEN
				elseif claimed then reward.color
				else nil
			UiTheme.stylePanel(row, rowAccent, 8)

			local tierBadge = Instance.new("Frame")
			tierBadge.Size = UDim2.fromOffset(76, 36)
			tierBadge.Position = UDim2.new(0, 10, 0.5, -18)
			tierBadge.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
			tierBadge.ZIndex = 35
			tierBadge.Parent = row
			UiTheme.stylePanel(tierBadge, reward.color, 6)

			local tierNumLbl = Instance.new("TextLabel")
			tierNumLbl.Size = UDim2.fromScale(1, 1)
			tierNumLbl.BackgroundTransparency = 1
			tierNumLbl.Font = Enum.Font.GothamBlack
			tierNumLbl.TextSize = 13
			tierNumLbl.TextColor3 = reward.color
			tierNumLbl.Text = "TIER " .. tostring(t)
			tierNumLbl.ZIndex = 36
			tierNumLbl.Parent = tierBadge

			local rewardLbl = Instance.new("TextLabel")
			rewardLbl.Size = UDim2.new(1, -246, 1, 0)
			rewardLbl.Position = UDim2.fromOffset(98, 0)
			rewardLbl.BackgroundTransparency = 1
			rewardLbl.Font = Enum.Font.GothamBold
			rewardLbl.TextSize = 15
			rewardLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewardLbl.TextTruncate = Enum.TextTruncate.AtEnd
			rewardLbl.TextColor3 = if unlocked then UiTheme.COLORS.TEXT_MAIN else UiTheme.COLORS.TEXT_DIM
			rewardLbl.Text = reward.title
			rewardLbl.ZIndex = 35
			rewardLbl.Parent = row

			local statusBtn = Instance.new("TextButton")
			statusBtn.Size = UDim2.fromOffset(132, 36)
			statusBtn.Position = UDim2.new(1, -142, 0.5, -18)
			statusBtn.Font = Enum.Font.GothamBold
			statusBtn.TextSize = 13
			statusBtn.ZIndex = 35
			statusBtn.Parent = row

			if claimed then
				statusBtn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
				statusBtn.TextColor3 = UiTheme.COLORS.GREEN
				statusBtn.Text = "ABGEHOLT ✓"
				UiTheme.stylePanel(statusBtn, UiTheme.COLORS.GREEN, 8)
			elseif canClaim then
				statusBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
				statusBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				statusBtn.Text = "ABHOLEN"
				UiTheme.stylePanel(statusBtn, UiTheme.COLORS.GREEN, 8)
			else
				statusBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 70)
				statusBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
				statusBtn.Text = "GESPERRT"
				UiTheme.stylePanel(statusBtn, nil, 8)
			end
			UiTheme.addButtonJuice(statusBtn)

			statusBtn.Activated:Connect(function()
				if canClaim then
					Remotes.get("ClaimPassTier"):FireServer(t)
				end
			end)
		end
	end

	local function _renderRelicsTab(state: Remotes.PlayerStatePayload?): ()
		local topBar = Instance.new("Frame")
		topBar.Name = "RelicTopBar"
		topBar.Size = UDim2.new(1, 0, 0, 52)
		topBar.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
		topBar.ZIndex = 33
		topBar.Parent = content
		UiTheme.stylePanel(topBar, UiTheme.COLORS.CYAN, 10)

		local canAfford = if state then state.cash >= RelicConfig.CRAFT_COST else true
		local craftBtn = Instance.new("TextButton")
		craftBtn.Name = "CraftRelicButton"
		craftBtn.Size = UDim2.fromOffset(250, 36)
		craftBtn.Position = UDim2.fromOffset(10, 8)
		craftBtn.BackgroundColor3 = if canAfford then UiTheme.COLORS.OCHRE else Color3.fromRGB(68, 74, 86)
		craftBtn.TextColor3 = if canAfford then UiTheme.COLORS.BG_DARK else UiTheme.COLORS.TEXT_DIM
		craftBtn.Font = Enum.Font.GothamBlack
		craftBtn.TextSize = 14
		craftBtn.Text = string.format("RELIKT SCHMIEDEN ($%d)", RelicConfig.CRAFT_COST)
		craftBtn.ZIndex = 34
		craftBtn.Parent = topBar
		UiTheme.stylePanel(craftBtn, if canAfford then UiTheme.COLORS.OCHRE else nil, 8)
		UiTheme.addButtonJuice(craftBtn)
		craftBtn.Activated:Connect(function()
			Remotes.get("CraftRelic"):FireServer()
		end)

		local equippedList = if state and state.equippedRelics then state.equippedRelics else {}
		local equippedCount = #equippedList

		local equippedLbl = Instance.new("TextLabel")
		equippedLbl.Size = UDim2.new(1, -280, 1, 0)
		equippedLbl.Position = UDim2.fromOffset(270, 0)
		equippedLbl.BackgroundTransparency = 1
		equippedLbl.Font = Enum.Font.GothamBold
		equippedLbl.TextSize = 15
		equippedLbl.TextXAlignment = Enum.TextXAlignment.Right
		equippedLbl.TextColor3 = UiTheme.COLORS.CYAN
		equippedLbl.Text = string.format("Ausgerüstet: %d/%d  ", equippedCount, RelicConfig.MAX_EQUIPPED)
		equippedLbl.ZIndex = 34
		equippedLbl.Parent = topBar

		local ownedRelics = if state and state.ownedRelics then state.ownedRelics else {}
		if #ownedRelics == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.Size = UDim2.new(1, 0, 1, -64)
			emptyLbl.Position = UDim2.fromOffset(0, 64)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Font = Enum.Font.GothamBold
			emptyLbl.TextSize = 15
			emptyLbl.TextWrapped = true
			emptyLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			emptyLbl.Text = string.format(
				"Noch keine Relikte geschmiedet.\nKlicke auf RELIKT SCHMIEDEN ($%d), um dein erstes Relikt zu erhalten!",
				RelicConfig.CRAFT_COST
			)
			emptyLbl.ZIndex = 33
			emptyLbl.Parent = content
			return
		end

		local relicScroll = Instance.new("ScrollingFrame")
		relicScroll.Name = "RelicGrid"
		relicScroll.Size = UDim2.new(1, 0, 1, -60)
		relicScroll.Position = UDim2.fromOffset(0, 60)
		relicScroll.BackgroundTransparency = 1
		relicScroll.BorderSizePixel = 0
		relicScroll.ScrollBarThickness = 6
		relicScroll.ScrollBarImageColor3 = UiTheme.COLORS.CYAN
		relicScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		relicScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		relicScroll.ZIndex = 33
		relicScroll.Parent = content

		local gridLayout = Instance.new("UIGridLayout")
		gridLayout.CellSize = UDim2.fromOffset(224, 134)
		gridLayout.CellPadding = UDim2.fromOffset(10, 10)
		gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
		gridLayout.Parent = relicScroll

		local gridPad = Instance.new("UIPadding")
		gridPad.PaddingRight = UDim.new(0, 6)
		gridPad.PaddingBottom = UDim.new(0, 4)
		gridPad.Parent = relicScroll

		for idx, relic in ipairs(ownedRelics) do
			local isEquipped = table.find(equippedList, relic.uid) ~= nil

			local card = Instance.new("Frame")
			card.Name = "Relic_" .. relic.uid
			card.LayoutOrder = idx
			card.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			card.ZIndex = 34
			card.Parent = relicScroll
			UiTheme.stylePanel(card, if isEquipped then UiTheme.COLORS.GREEN else relic.color, 10)

			local rarityLbl = Instance.new("TextLabel")
			rarityLbl.Size = UDim2.new(1, -16, 0, 18)
			rarityLbl.Position = UDim2.fromOffset(8, 8)
			rarityLbl.BackgroundTransparency = 1
			rarityLbl.Font = Enum.Font.GothamBlack
			rarityLbl.TextSize = 11
			rarityLbl.TextXAlignment = Enum.TextXAlignment.Left
			rarityLbl.TextColor3 = relic.color
			rarityLbl.Text = string.upper(relic.rarity)
			rarityLbl.ZIndex = 35
			rarityLbl.Parent = card

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, -16, 0, 24)
			nameLbl.Position = UDim2.fromOffset(8, 26)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 14
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			nameLbl.Text = relic.name
			nameLbl.ZIndex = 35
			nameLbl.Parent = card

			local perkLbl = Instance.new("TextLabel")
			perkLbl.Size = UDim2.new(1, -16, 0, 28)
			perkLbl.Position = UDim2.fromOffset(8, 52)
			perkLbl.BackgroundTransparency = 1
			perkLbl.Font = Enum.Font.GothamBold
			perkLbl.TextSize = 13
			perkLbl.TextXAlignment = Enum.TextXAlignment.Left
			perkLbl.TextWrapped = true
			perkLbl.TextColor3 = UiTheme.COLORS.CYAN
			perkLbl.Text = RelicConfig.getPerkSummary(relic.relicId, relic.perkValue)
			perkLbl.ZIndex = 35
			perkLbl.Parent = card

			local equipBtn = Instance.new("TextButton")
			equipBtn.Size = UDim2.new(1, -16, 0, 32)
			equipBtn.Position = UDim2.new(0, 8, 1, -40)
			equipBtn.Font = Enum.Font.GothamBold
			equipBtn.TextSize = 13
			equipBtn.ZIndex = 35
			equipBtn.Parent = card

			if isEquipped then
				equipBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
				equipBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				equipBtn.Text = "ABLEGEN ✓"
				UiTheme.stylePanel(equipBtn, UiTheme.COLORS.GREEN, 8)
			else
				equipBtn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
				equipBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				equipBtn.Text = "AUSRÜSTEN"
				UiTheme.stylePanel(equipBtn, UiTheme.COLORS.CYAN, 8)
			end
			UiTheme.addButtonJuice(equipBtn)

			equipBtn.Activated:Connect(function()
				Remotes.get("EquipRelic"):FireServer(relic.uid)
			end)
		end
	end

	local function _render(): ()
		_clearContent()
		if activeTab == "Pass" then
			_renderPassTab(latestState)
		else
			_renderRelicsTab(latestState)
		end
	end

	local tabDefs: { { id: TabId, label: string } } = {
		{ id = "Pass", label = "SCRAP-PASS (1-30)" },
		{ id = "Relics", label = "RELIKT-SCHMIEDE" },
	}

	for idx, def in ipairs(tabDefs) do
		local btn = Instance.new("TextButton")
		btn.Name = def.id .. "Tab"
		btn.LayoutOrder = idx
		btn.Size = UDim2.fromOffset(220, 34)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 14
		btn.Text = def.label
		btn.ZIndex = 33
		btn.Parent = tabBar
		UiTheme.stylePanel(btn, UiTheme.COLORS.CYAN, 8)
		UiTheme.addButtonJuice(btn)

		btn.Activated:Connect(function()
			if activeTab ~= def.id then
				activeTab = def.id
				_updateTabStyles()
				_render()
			end
		end)

		tabButtons[def.id] = btn
	end

	_updateTabStyles()

	return {
		shell = shell,
		open = function(): ()
			shell.setVisible(true)
			_render()
		end,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latestState = state
			if shell.isVisible() then
				_render()
			end
		end,
	}
end

return SeasonPassModal
