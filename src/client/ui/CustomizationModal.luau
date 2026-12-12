--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local DockSkinConfig = require(Shared:WaitForChild("config"):WaitForChild("DockSkinConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local StyleWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("StyleWindow"))

local CustomizationModal = {}

type TabId = "Skins" | "Achievements"

local function _readString(tbl: { [string]: any }, keys: { string }, fallback: string): string
	for _, key in ipairs(keys) do
		local val = tbl[key]
		if type(val) == "string" and val ~= "" then
			return val
		end
	end
	return fallback
end

local function _readNumber(tbl: { [string]: any }, keys: { string }, fallback: number): number
	for _, key in ipairs(keys) do
		local val = tbl[key]
		if type(val) == "number" then
			return val
		end
	end
	return fallback
end

local function _readColor(tbl: { [string]: any }, keys: { string }, fallback: Color3): Color3
	for _, key in ipairs(keys) do
		local val = tbl[key]
		if typeof(val) == "Color3" then
			return val
		end
	end
	return fallback
end

local function _formatAchievementReward(ach: { [string]: any }): string
	local rewardSummary = _readString(ach, { "rewardText", "rewardSummary" }, "")
	if rewardSummary ~= "" then
		return rewardSummary
	end

	local parts: { string } = {}
	local titleReward =
		_readString(ach, { "titleReward", "title", "rewardTitle", "prestigeTitle" }, "")
	if titleReward ~= "" then
		table.insert(parts, "Titel: " .. titleReward)
	end
	local cash = _readNumber(ach, { "cashReward", "rewardCash", "cash" }, 0)
	if cash > 0 then
		table.insert(parts, string.format("+$%d", cash))
	end
	local sp = _readNumber(ach, { "spReward" }, 0)
	if sp > 0 then
		table.insert(parts, string.format("+%d SP", sp))
	end
	local spins = _readNumber(ach, { "rewardSpins", "freeSpins" }, 0)
	if spins > 0 then
		table.insert(parts, string.format("+%d× Spin", spins))
	end

	if #parts == 0 then
		return "Prestige-Auszeichnung"
	end
	return table.concat(parts, " • ")
end

local function _setTacticalBtnState(
	btn: TextButton,
	text: string,
	bgColor: Color3,
	textColor: Color3,
	borderColor: Color3,
	active: boolean
): ()
	btn.Text = text
	btn.BackgroundColor3 = bgColor
	btn.TextColor3 = textColor
	btn.Active = active
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = borderColor
		stroke.Thickness = UiTheme.STROKES.HAIRLINE
		stroke.Transparency = if active then 0.2 else 0.4
	end
end

function CustomizationModal.create(parent: Instance)
	if FeatureFlags.NEW_HUD then
		return StyleWindow.create(parent) :: any
	end
	local shell = UiTheme.createModalShell(
		parent,
		"◈ DOCK-SKINS & PRESTIGE-TITEL",
		UiTheme.COLORS.ACCENT_MAGENTA,
		UDim2.fromOffset(740, 410)
	)
	local body = shell.body

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, 0, 0, 40)
	tabBar.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	tabBar.BackgroundTransparency = 0.2
	tabBar.ZIndex = 33
	tabBar.Parent = body
	Instance.new("UICorner", tabBar).CornerRadius = UiTheme.RADII.MD

	local tabBarStroke = Instance.new("UIStroke")
	tabBarStroke.Color = UiTheme.COLORS.BG_ELEVATED
	tabBarStroke.Thickness = UiTheme.STROKES.HAIRLINE
	tabBarStroke.Parent = tabBar

	local tabPadding = Instance.new("UIPadding")
	tabPadding.PaddingLeft = UDim.new(0, 4)
	tabPadding.PaddingRight = UDim.new(0, 4)
	tabPadding.PaddingTop = UDim.new(0, 4)
	tabPadding.PaddingBottom = UDim.new(0, 4)
	tabPadding.Parent = tabBar

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabBar

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -48)
	content.Position = UDim2.fromOffset(0, 48)
	content.BackgroundTransparency = 1
	content.ZIndex = 32
	content.Parent = body

	local activeTab: TabId = "Skins"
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
				then UiTheme.COLORS.ACCENT_MAGENTA
				else UiTheme.COLORS.BG_ELEVATED
			btn.TextColor3 = if isSelected then UiTheme.COLORS.BG_VOID else UiTheme.COLORS.TEXT_MAIN
			local stroke = btn:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = if isSelected
					then UiTheme.COLORS.ACCENT_MAGENTA
					else UiTheme.COLORS.BG_ELEVATED
				stroke.Thickness = UiTheme.STROKES.HAIRLINE
				stroke.Transparency = if isSelected then 0.15 else 0.4
			end
		end
	end

	local function _renderSkinsTab(state: Remotes.PlayerStatePayload?): ()
		local ownedSkins: { [string]: boolean } = if state and state.ownedDockSkins
			then state.ownedDockSkins
			else {}
		local equippedSkin = if state and state.equippedDockSkin
			then state.equippedDockSkin
			else "IndustrialDefault"

		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = "SkinsScroll"
		scroll.Size = UDim2.fromScale(1, 1)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 6
		scroll.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_MAGENTA
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.fromScale(0, 0)
		scroll.ZIndex = 32
		scroll.Parent = content

		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(224, 146)
		grid.CellPadding = UDim2.fromOffset(10, 10)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = scroll

		local padding = Instance.new("UIPadding")
		padding.PaddingTop = UDim.new(0, 2)
		padding.PaddingBottom = UDim.new(0, 6)
		padding.PaddingLeft = UDim.new(0, 2)
		padding.PaddingRight = UDim.new(0, 8)
		padding.Parent = scroll

		local list = (DockSkinConfig.LIST or {}) :: { { [string]: any } }
		for idx, skin in ipairs(list) do
			local skinId = _readString(skin, { "id" }, "Skin_" .. tostring(idx))
			local skinName = _readString(skin, { "name", "displayName", "title" }, skinId)
			local skinDesc = _readString(
				skin,
				{ "description", "desc", "subtitle" },
				"Taktisches Dock-Design & Kran-Finish"
			)
			local skinCost = _readNumber(skin, { "cost", "price" }, 0)
			local accent = _readColor(
				skin,
				{ "accentColor", "color", "primaryColor" },
				UiTheme.COLORS.ACCENT_MAGENTA
			)

			local isOwned = ownedSkins[skinId] == true or skinCost <= 0
			local isEquipped = equippedSkin == skinId
			local cardBorder = if isEquipped then UiTheme.COLORS.ACCENT_SUCCESS else accent

			local card = UiTheme.createRarityCard(
				scroll,
				skinId .. "_Card",
				cardBorder,
				UDim2.fromOffset(224, 146)
			)
			card.LayoutOrder = idx
			card.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
			card.BackgroundTransparency = 0.04
			card.ZIndex = 33

			local cardPad = Instance.new("UIPadding")
			cardPad.PaddingLeft = UDim.new(0, 12)
			cardPad.PaddingRight = UDim.new(0, 10)
			cardPad.PaddingTop = UDim.new(0, 10)
			cardPad.PaddingBottom = UDim.new(0, 10)
			cardPad.Parent = card

			local swatch = Instance.new("Frame")
			swatch.Name = "SwatchBar"
			swatch.Size = UDim2.new(1, 0, 0, 8)
			swatch.Position = UDim2.fromOffset(0, 0)
			swatch.BackgroundColor3 = accent
			swatch.BorderSizePixel = 0
			swatch.ZIndex = 34
			swatch.Parent = card
			Instance.new("UICorner", swatch).CornerRadius = UiTheme.RADII.SM

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, 0, 0, 22)
			nameLbl.Position = UDim2.fromOffset(0, 16)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBlack
			nameLbl.TextSize = 14
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			nameLbl.Text = skinName
			nameLbl.ZIndex = 34
			nameLbl.Parent = card

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.new(1, 0, 0, 38)
			descLbl.Position = UDim2.fromOffset(0, 40)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.Gotham
			descLbl.TextSize = 11
			descLbl.TextWrapped = true
			descLbl.TextTruncate = Enum.TextTruncate.AtEnd
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextYAlignment = Enum.TextYAlignment.Top
			descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			descLbl.Text = skinDesc
			descLbl.ZIndex = 34
			descLbl.Parent = card

			local actionBtn = UiTheme.createTacticalButton(
				card,
				"ActionBtn",
				"AUSRÜSTEN",
				UiTheme.COLORS.ACCENT_MAGENTA,
				UiTheme.COLORS.BG_VOID,
				UDim2.new(1, 0, 0, 34),
				UiTheme.COLORS.ACCENT_MAGENTA
			)
			actionBtn.Position = UDim2.new(0, 0, 1, -34)
			actionBtn.TextSize = 12
			actionBtn.TextTruncate = Enum.TextTruncate.AtEnd
			actionBtn.ZIndex = 34

			if isEquipped then
				_setTacticalBtnState(
					actionBtn,
					"✓ AKTIV",
					UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_SUCCESS,
					false
				)
			elseif isOwned then
				_setTacticalBtnState(
					actionBtn,
					"⇄ AUSRÜSTEN",
					UiTheme.COLORS.ACCENT_MAGENTA,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_MAGENTA,
					true
				)
				actionBtn.Activated:Connect(function()
					Remotes.get("BuyOrEquipDockSkin"):FireServer(skinId)
				end)
			else
				_setTacticalBtnState(
					actionBtn,
					string.format("◆ KAUFEN ($%d)", skinCost),
					UiTheme.COLORS.ACCENT_AMBER,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_GOLD,
					true
				)
				actionBtn.Activated:Connect(function()
					Remotes.get("BuyOrEquipDockSkin"):FireServer(skinId)
				end)
			end
		end
	end

	local function _renderAchievementsTab(state: Remotes.PlayerStatePayload?): ()
		local unlocked: { [string]: boolean } = if state and state.unlockedAchievements
			then state.unlockedAchievements
			else {}
		local equippedTitle = if state and state.equippedTitle then state.equippedTitle else ""

		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = "AchievementsScroll"
		scroll.Size = UDim2.fromScale(1, 1)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 6
		scroll.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_MAGENTA
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.fromScale(0, 0)
		scroll.ZIndex = 32
		scroll.Parent = content

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 8)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = scroll

		local padding = Instance.new("UIPadding")
		padding.PaddingTop = UDim.new(0, 2)
		padding.PaddingBottom = UDim.new(0, 6)
		padding.PaddingLeft = UDim.new(0, 2)
		padding.PaddingRight = UDim.new(0, 8)
		padding.Parent = scroll

		local list = (AchievementConfig.LIST or {}) :: { { [string]: any } }
		for idx, ach in ipairs(list) do
			local achId = _readString(ach, { "id" }, "Achievement_" .. tostring(idx))
			local achName = _readString(ach, { "name", "displayName", "title" }, achId)
			local achDesc = _readString(ach, { "description", "desc", "requirementText" }, "")
			local titleKey =
				_readString(ach, { "titleId", "titleReward", "title", "rewardTitle" }, achId)
			local achColor =
				_readColor(ach, { "color", "accentColor" }, UiTheme.COLORS.ACCENT_MAGENTA)
			local isUnlocked = unlocked[achId] == true
			local isEquipped = isUnlocked and (equippedTitle == achId or equippedTitle == titleKey)

			local cardBorder = if isEquipped
				then UiTheme.COLORS.ACCENT_SUCCESS
				elseif isUnlocked then achColor
				else UiTheme.COLORS.BG_ELEVATED

			local row = UiTheme.createRarityCard(
				scroll,
				achId .. "_Row",
				cardBorder,
				UDim2.new(1, 0, 0, 82)
			)
			row.LayoutOrder = idx
			row.BackgroundColor3 = if isUnlocked
				then UiTheme.COLORS.BG_ELEVATED
				else UiTheme.COLORS.BG_GLASS
			row.BackgroundTransparency = if isUnlocked then 0.04 else 0.14
			row.ZIndex = 33

			local rowPad = Instance.new("UIPadding")
			rowPad.PaddingLeft = UDim.new(0, 14)
			rowPad.PaddingRight = UDim.new(0, 12)
			rowPad.PaddingTop = UDim.new(0, 8)
			rowPad.PaddingBottom = UDim.new(0, 8)
			rowPad.Parent = row

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -172, 0, 22)
			titleLbl.Position = UDim2.fromOffset(0, 0)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBlack
			titleLbl.TextSize = 14
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.TextColor3 = if isUnlocked
				then UiTheme.COLORS.TEXT_MAIN
				else UiTheme.COLORS.TEXT_DIM
			titleLbl.Text = (if isUnlocked then "★ " else "■ ") .. achName
			titleLbl.ZIndex = 34
			titleLbl.Parent = row

			local statusLbl = Instance.new("TextLabel")
			statusLbl.Size = UDim2.fromOffset(156, 18)
			statusLbl.Position = UDim2.new(1, -156, 0, 2)
			statusLbl.BackgroundTransparency = 1
			statusLbl.Font = Enum.Font.GothamBold
			statusLbl.TextSize = 11
			statusLbl.TextXAlignment = Enum.TextXAlignment.Right
			statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
			statusLbl.TextColor3 = if isUnlocked
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.TEXT_DIM
			statusLbl.Text = if isUnlocked then "✓ FREIGESCHALTET" else "■ GESPERRT"
			statusLbl.ZIndex = 34
			statusLbl.Parent = row

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.new(1, -172, 0, 18)
			descLbl.Position = UDim2.fromOffset(0, 24)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.Gotham
			descLbl.TextSize = 12
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextTruncate = Enum.TextTruncate.AtEnd
			descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			descLbl.Text = achDesc
			descLbl.ZIndex = 34
			descLbl.Parent = row

			local rewardLbl = Instance.new("TextLabel")
			rewardLbl.Size = UDim2.new(1, -172, 0, 18)
			rewardLbl.Position = UDim2.fromOffset(0, 44)
			rewardLbl.BackgroundTransparency = 1
			rewardLbl.Font = Enum.Font.GothamBold
			rewardLbl.TextSize = 12
			rewardLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewardLbl.TextTruncate = Enum.TextTruncate.AtEnd
			rewardLbl.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
			rewardLbl.Text = "◆ Belohnung: " .. _formatAchievementReward(ach)
			rewardLbl.ZIndex = 34
			rewardLbl.Parent = row

			local equipBtn = UiTheme.createTacticalButton(
				row,
				"EquipTitleBtn",
				"GESPERRT",
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.TEXT_DIM,
				UDim2.fromOffset(156, 34),
				UiTheme.COLORS.BG_ELEVATED
			)
			equipBtn.Position = UDim2.new(1, -156, 1, -36)
			equipBtn.TextSize = 12
			equipBtn.TextTruncate = Enum.TextTruncate.AtEnd
			equipBtn.ZIndex = 34

			if isEquipped then
				_setTacticalBtnState(
					equipBtn,
					"✓ AKTIV",
					UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_SUCCESS,
					false
				)
			elseif isUnlocked then
				_setTacticalBtnState(
					equipBtn,
					"★ AUSRÜSTEN",
					UiTheme.COLORS.ACCENT_MAGENTA,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_MAGENTA,
					true
				)
				equipBtn.Activated:Connect(function()
					Remotes.get("EquipTitle"):FireServer(achId)
				end)
			else
				_setTacticalBtnState(
					equipBtn,
					"■ GESPERRT",
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.TEXT_DIM,
					UiTheme.COLORS.BG_ELEVATED,
					false
				)
			end
		end
	end

	local function _render(): ()
		_clearContent()
		if activeTab == "Skins" then
			_renderSkinsTab(latestState)
		else
			_renderAchievementsTab(latestState)
		end
	end

	local tabDefs: { { id: TabId, label: string } } = {
		{ id = "Skins", label = "◈ DOCK-SKINS" },
		{ id = "Achievements", label = "★ ERFOLGE & TITEL" },
	}

	for idx, def in ipairs(tabDefs) do
		local btn = UiTheme.createTacticalButton(
			tabBar,
			def.id .. "Tab",
			def.label,
			UiTheme.COLORS.BG_ELEVATED,
			UiTheme.COLORS.TEXT_MAIN,
			UDim2.fromOffset(210, 32),
			UiTheme.COLORS.ACCENT_MAGENTA
		)
		btn.LayoutOrder = idx
		btn.TextSize = 13
		btn.TextTruncate = Enum.TextTruncate.AtEnd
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

return CustomizationModal
