--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RelicConfig = require(Shared:WaitForChild("config"):WaitForChild("RelicConfig"))
local SeasonPassConfig = require(Shared:WaitForChild("config"):WaitForChild("SeasonPassConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))
local StudsUi = require(script.Parent:WaitForChild("StudsUi"))

local SeasonPassModal = {}

type TabId = "Pass" | "Relics"

function SeasonPassModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"PASS & SCHMIEDE",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(740, UiTheme.phoneSize(500, 360))
	)
	-- Studs-Stil (Welle 8): Rahmen und X-Knopf aus den eigenen Bildern; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK,
		UiTheme.phoneSize(30, 10)
	)
	local body = shell.body

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	local tabH = UiTheme.phoneSize(36, 58)
	tabBar.Size = UDim2.new(1, 0, 0, tabH)
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 33
	tabBar.Parent = body

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabBar

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -(tabH + 8))
	content.Position = UDim2.fromOffset(0, tabH + 8)
	content.BackgroundTransparency = 1
	content.ZIndex = 33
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
			btn.BackgroundColor3 = if isSelected
				then UiTheme.COLORS.ACCENT_CYAN
				else UiTheme.COLORS.BG_ELEVATED
			btn.TextColor3 = if isSelected then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN
			-- dunkle Schrift braucht keinen dunklen Rand, sonst verschmiert sie
			local outline = btn:FindFirstChild("_TextOutline")
			if outline and outline:IsA("UIStroke") then
				outline.Enabled = not isSelected
			end
			local stroke = btn:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = if isSelected
					then UiTheme.COLORS.ACCENT_CYAN
					else UiTheme.COLORS.BG_CARD
			end
		end
	end

	local function _renderPassTab(state: Remotes.PlayerStatePayload?): ()
		local seasonXp = if state then state.seasonXp else 0
		local currentTier, xpInTier, xpNeed = SeasonPassConfig.getTierFromXp(seasonXp)
		local isMaxTier = currentTier >= SeasonPassConfig.MAX_TIER

		local summaryCard = Instance.new("Frame")
		summaryCard.Name = "SummaryCard"
		summaryCard.Size = UDim2.new(1, 0, 0, 66)
		summaryCard.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		summaryCard.ZIndex = 33
		summaryCard.Parent = content
		Instance.new("UICorner", summaryCard).CornerRadius = UiTheme.RADII.MD

		local summaryStroke = Instance.new("UIStroke")
		summaryStroke.Color = UiTheme.COLORS.ACCENT_CYAN
		summaryStroke.Thickness = UiTheme.STROKES.HAIRLINE
		summaryStroke.Transparency = 0.25
		summaryStroke.Parent = summaryCard

		local tierLbl = Instance.new("TextLabel")
		tierLbl.Size = UDim2.new(0.5, -14, 0, 26)
		tierLbl.Position = UDim2.fromOffset(14, 8)
		tierLbl.BackgroundTransparency = 1
		tierLbl.Font = Enum.Font.GothamBlack
		tierLbl.TextSize = 18
		tierLbl.TextXAlignment = Enum.TextXAlignment.Left
		tierLbl.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
		tierLbl.Text = string.format("Tier %d / %d", currentTier, SeasonPassConfig.MAX_TIER)
		tierLbl.ZIndex = 34
		tierLbl.Parent = summaryCard

		local xpLbl = Instance.new("TextLabel")
		xpLbl.Size = UDim2.new(0.5, -14, 0, 26)
		xpLbl.Position = UDim2.new(0.5, 0, 0, 8)
		xpLbl.BackgroundTransparency = 1
		xpLbl.Font = Enum.Font.GothamBold
		xpLbl.TextSize = 14
		xpLbl.TextXAlignment = Enum.TextXAlignment.Right
		xpLbl.TextColor3 = if isMaxTier then UiTheme.COLORS.ACCENT_GOLD else UiTheme.COLORS.TEXT_DIM
		xpLbl.Text = if isMaxTier
			then "MAX TIER ERREICHT!"
			else string.format("%d / %d XP bis Tier %d", xpInTier, xpNeed, currentTier + 1)
		xpLbl.ZIndex = 34
		xpLbl.Parent = summaryCard

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -28, 0, 14)
		barBg.Position = UDim2.fromOffset(14, 42)
		barBg.BackgroundColor3 = UiTheme.COLORS.BG_VOID
		barBg.ZIndex = 34
		barBg.Parent = summaryCard
		Instance.new("UICorner", barBg).CornerRadius = UiTheme.RADII.PILL

		local fillRatio = if isMaxTier then 1 else math.clamp(xpInTier / math.max(1, xpNeed), 0, 1)
		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(fillRatio, 1)
		barFill.BackgroundColor3 = if isMaxTier
			then UiTheme.COLORS.ACCENT_GOLD
			else UiTheme.COLORS.ACCENT_CYAN
		barFill.ZIndex = 35
		barFill.Parent = barBg
		Instance.new("UICorner", barFill).CornerRadius = UiTheme.RADII.PILL

		local listScroll = Instance.new("ScrollingFrame")
		listScroll.Name = "TierList"
		listScroll.Size = UDim2.new(1, 0, 1, -74)
		listScroll.Position = UDim2.fromOffset(0, 74)
		listScroll.BackgroundTransparency = 1
		listScroll.BorderSizePixel = 0
		listScroll.ScrollBarThickness = 6
		listScroll.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_CYAN
		listScroll.CanvasSize = UDim2.fromScale(0, 0)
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

			local rowAccent = if canClaim
				then UiTheme.COLORS.ACCENT_GOLD
				elseif claimed then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED

			local row = UiTheme.createRarityCard(
				listScroll,
				"Tier_" .. tostring(t),
				rowAccent,
				UDim2.new(1, 0, 0, UiTheme.phoneSize(58, 68))
			)
			row.LayoutOrder = t
			row.BackgroundColor3 = if canClaim
				then UiTheme.COLORS.BG_ELEVATED
				elseif claimed then UiTheme.COLORS.BG_GLASS
				else UiTheme.COLORS.BG_DARK

			local rowStroke = row:FindFirstChildOfClass("UIStroke")
			if rowStroke then
				rowStroke.Thickness = if canClaim
					then UiTheme.STROKES.PANEL
					else UiTheme.STROKES.HAIRLINE
				rowStroke.Transparency = if canClaim then 0.05 elseif claimed then 0.25 else 0.55
			end

			-- Studs-Zeile: Ring links bleibt frei, Plakette und Text rutschen dahinter (ringX); der gelbe Streifen entfaellt
			local ringX = 0
			if studsWindow then
				local skin = StudsUi.skin(row, "zeile_01", UiTheme.phoneSize(58, 68))
				if skin then
					ringX = math.floor(UiTheme.phoneSize(58, 68) * 0.9)
					local strip = row:FindFirstChild("RarityStrip")
					if strip then
						strip:Destroy()
					end
					if not unlocked then
						skin.ImageTransparency = 0.45
					end
				end
			end

			local tierBadge = Instance.new("Frame")
			tierBadge.Size = UDim2.fromOffset(78, 36)
			tierBadge.Position = UDim2.new(0, 12 + ringX, 0.5, -18)
			tierBadge.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
			tierBadge.ZIndex = 35
			tierBadge.Parent = row
			Instance.new("UICorner", tierBadge).CornerRadius = UiTheme.RADII.SM

			local badgeStroke = Instance.new("UIStroke")
			badgeStroke.Color = reward.color
			badgeStroke.Thickness = UiTheme.STROKES.HAIRLINE
			badgeStroke.Transparency = 0.25
			badgeStroke.Parent = tierBadge

			local tierNumLbl = Instance.new("TextLabel")
			tierNumLbl.Size = UDim2.fromScale(1, 1)
			tierNumLbl.BackgroundTransparency = 1
			tierNumLbl.Font = Enum.Font.GothamBlack
			tierNumLbl.TextSize = 14
			tierNumLbl.TextColor3 = reward.color
			tierNumLbl.Text = "TIER " .. tostring(t)
			tierNumLbl.ZIndex = 36
			tierNumLbl.Parent = tierBadge

			local rewardLbl = Instance.new("TextLabel")
			rewardLbl.Size = UDim2.new(1, -252 - ringX, 1, 0)
			rewardLbl.Position = UDim2.fromOffset(102 + ringX, 0)
			rewardLbl.BackgroundTransparency = 1
			rewardLbl.Font = Enum.Font.GothamBold
			rewardLbl.TextSize = 15
			rewardLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewardLbl.TextTruncate = Enum.TextTruncate.AtEnd
			rewardLbl.TextColor3 = if unlocked
				then UiTheme.COLORS.TEXT_MAIN
				else UiTheme.COLORS.TEXT_DIM
			rewardLbl.Text = reward.title
			rewardLbl.ZIndex = 35
			rewardLbl.Parent = row

			local btnBg = if canClaim
				then UiTheme.COLORS.ACCENT_SUCCESS
				elseif claimed then UiTheme.COLORS.BG_PANEL
				else UiTheme.COLORS.BG_ELEVATED
			local btnTextCol = if canClaim
				then UiTheme.COLORS.BG_VOID
				elseif claimed then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.TEXT_DIM
			local btnBorder = if canClaim
				then UiTheme.COLORS.ACCENT_GOLD
				elseif claimed then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_CARD
			local btnText = if canClaim then "ABHOLEN" elseif claimed then "ABGEHOLT" else "GESPERRT"

			local statusBtn = UiTheme.createTacticalButton(
				row,
				"StatusButton",
				btnText,
				btnBg,
				btnTextCol,
				UDim2.fromOffset(132, UiTheme.phoneSize(36, 58)),
				btnBorder
			)
			statusBtn.Position = UDim2.new(1, -142, 0.5, -UiTheme.phoneSize(36, 58) / 2)
			statusBtn.TextSize = 14
			statusBtn.ZIndex = 36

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
		topBar.Size = UDim2.new(1, 0, 0, UiTheme.phoneSize(54, 62))
		topBar.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		topBar.ZIndex = 33
		topBar.Parent = content
		Instance.new("UICorner", topBar).CornerRadius = UiTheme.RADII.MD

		local topStroke = Instance.new("UIStroke")
		topStroke.Color = UiTheme.COLORS.ACCENT_CYAN
		topStroke.Thickness = UiTheme.STROKES.HAIRLINE
		topStroke.Transparency = 0.25
		topStroke.Parent = topBar

		local canAfford = if state then state.cash >= RelicConfig.CRAFT_COST else true
		local craftBtn = UiTheme.createTacticalButton(
			topBar,
			"CraftRelicButton",
			string.format("RELIKT SCHMIEDEN ($%d)", RelicConfig.CRAFT_COST),
			if canAfford then UiTheme.COLORS.ACCENT_AMBER else UiTheme.COLORS.BG_PANEL,
			if canAfford then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_DIM,
			UDim2.fromOffset(254, UiTheme.phoneSize(36, 58)),
			if canAfford then UiTheme.COLORS.ACCENT_GOLD else UiTheme.COLORS.BG_CARD
		)
		craftBtn.Position = UDim2.fromOffset(10, UiTheme.phoneSize(9, 2))
		craftBtn.TextSize = 14
		craftBtn.ZIndex = 35
		craftBtn.Activated:Connect(function()
			Remotes.get("CraftRelic"):FireServer()
		end)

		local equippedList = if state and state.equippedRelics then state.equippedRelics else {}
		local equippedCount = #equippedList

		local equippedLbl = Instance.new("TextLabel")
		equippedLbl.Size = UDim2.new(1, -284, 1, 0)
		equippedLbl.Position = UDim2.fromOffset(274, 0)
		equippedLbl.BackgroundTransparency = 1
		equippedLbl.Font = Enum.Font.GothamBold
		equippedLbl.TextSize = 15
		equippedLbl.TextXAlignment = Enum.TextXAlignment.Right
		equippedLbl.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
		equippedLbl.Text =
			string.format("Ausgerüstet: %d/%d  ", equippedCount, RelicConfig.MAX_EQUIPPED)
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
		relicScroll.Size = UDim2.new(1, 0, 1, -62)
		relicScroll.Position = UDim2.fromOffset(0, 62)
		relicScroll.BackgroundTransparency = 1
		relicScroll.BorderSizePixel = 0
		relicScroll.ScrollBarThickness = 6
		relicScroll.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_CYAN
		relicScroll.CanvasSize = UDim2.fromScale(0, 0)
		relicScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		relicScroll.ZIndex = 33
		relicScroll.Parent = content

		local gridLayout = Instance.new("UIGridLayout")
		gridLayout.CellSize = UDim2.fromOffset(224, 136)
		gridLayout.CellPadding = UDim2.fromOffset(10, 10)
		gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
		gridLayout.Parent = relicScroll

		local gridPad = Instance.new("UIPadding")
		gridPad.PaddingRight = UDim.new(0, 6)
		gridPad.PaddingBottom = UDim.new(0, 4)
		gridPad.Parent = relicScroll

		for idx, relic in ipairs(ownedRelics) do
			local isEquipped = table.find(equippedList, relic.uid) ~= nil
			local cardAccent = if isEquipped then UiTheme.COLORS.ACCENT_SUCCESS else relic.color

			local card = UiTheme.createRarityCard(
				relicScroll,
				"Relic_" .. relic.uid,
				cardAccent,
				UDim2.fromOffset(224, 136)
			)
			card.LayoutOrder = idx
			card.BackgroundColor3 = if isEquipped
				then UiTheme.COLORS.BG_ELEVATED
				else UiTheme.COLORS.BG_CARD

			local rarityLbl = Instance.new("TextLabel")
			rarityLbl.Size = UDim2.new(1, -22, 0, 18)
			rarityLbl.Position = UDim2.fromOffset(12, 8)
			rarityLbl.BackgroundTransparency = 1
			rarityLbl.Font = Enum.Font.GothamBlack
			rarityLbl.TextSize = 14
			rarityLbl.TextXAlignment = Enum.TextXAlignment.Left
			rarityLbl.TextColor3 = relic.color
			rarityLbl.Text = string.upper(relic.rarity)
			rarityLbl.ZIndex = 35
			rarityLbl.Parent = card

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, -22, 0, 22)
			nameLbl.Position = UDim2.fromOffset(12, 26)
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
			perkLbl.Size = UDim2.new(1, -22, 0, 30)
			perkLbl.Position = UDim2.fromOffset(12, 50)
			perkLbl.BackgroundTransparency = 1
			perkLbl.Font = Enum.Font.GothamBold
			perkLbl.TextSize = 14
			perkLbl.TextXAlignment = Enum.TextXAlignment.Left
			perkLbl.TextWrapped = true
			perkLbl.TextTruncate = Enum.TextTruncate.AtEnd
			perkLbl.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
			perkLbl.Text = RelicConfig.getPerkSummary(relic.relicId, relic.perkValue)
			perkLbl.ZIndex = 35
			perkLbl.Parent = card

			local equipBtn = UiTheme.createTacticalButton(
				card,
				"EquipButton",
				if isEquipped then "ABLEGEN" else "AUSRÜSTEN",
				if isEquipped then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.BG_GLASS,
				if isEquipped then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN,
				UDim2.new(1, -22, 0, 32),
				if isEquipped then UiTheme.COLORS.ACCENT_SUCCESS else UiTheme.COLORS.ACCENT_CYAN
			)
			equipBtn.Position = UDim2.new(0, 12, 1, -40)
			equipBtn.TextSize = 14
			equipBtn.ZIndex = 36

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
		local btn = UiTheme.createTacticalButton(
			tabBar,
			def.id .. "Tab",
			def.label,
			UiTheme.COLORS.BG_ELEVATED,
			UiTheme.COLORS.TEXT_MAIN,
			UDim2.fromOffset(220, tabH),
			UiTheme.COLORS.ACCENT_CYAN
		)
		btn.LayoutOrder = idx
		btn.TextSize = UiTheme.phoneSize(14, 18)
		btn.ZIndex = 34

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
