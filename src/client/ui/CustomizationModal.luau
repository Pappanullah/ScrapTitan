--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local DockSkinConfig = require(Shared:WaitForChild("config"):WaitForChild("DockSkinConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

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
	local titleReward = _readString(ach, { "title", "rewardTitle", "prestigeTitle" }, "")
	if titleReward ~= "" then
		table.insert(parts, "Titel: " .. titleReward)
	end
	local cash = _readNumber(ach, { "rewardCash", "cash" }, 0)
	if cash > 0 then
		table.insert(parts, string.format("+$%d", cash))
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

function CustomizationModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"DOCK-SKINS & PRESTIGE-TITEL",
		UiTheme.COLORS.PURPLE,
		UDim2.fromOffset(740, 480)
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
			btn.BackgroundColor3 = if isSelected then UiTheme.COLORS.PURPLE else UiTheme.COLORS.BG_CARD
			btn.TextColor3 = if isSelected then UiTheme.COLORS.BG_DARK else UiTheme.COLORS.TEXT_MAIN
			local stroke = btn:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = if isSelected then UiTheme.COLORS.PURPLE else Color3.fromRGB(62, 72, 90)
			end
		end
	end

	local function _renderSkinsTab(state: Remotes.PlayerStatePayload?): ()
		local ownedSkins: { [string]: boolean } = if state and state.ownedDockSkins then state.ownedDockSkins else {}
		local equippedSkin = if state and state.equippedDockSkin then state.equippedDockSkin else "IndustrialDefault"

		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = "SkinsScroll"
		scroll.Size = UDim2.fromScale(1, 1)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 6
		scroll.ScrollBarImageColor3 = UiTheme.COLORS.PURPLE
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.fromScale(0, 0)
		scroll.ZIndex = 32
		scroll.Parent = content

		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(222, 152)
		grid.CellPadding = UDim2.fromOffset(10, 10)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = scroll

		local padding = Instance.new("UIPadding")
		padding.PaddingTop = UDim.new(0, 2)
		padding.PaddingBottom = UDim.new(0, 6)
		padding.PaddingLeft = UDim.new(0, 2)
		padding.Parent = scroll

		local list = (DockSkinConfig.LIST or {}) :: { { [string]: any } }
		for idx, skin in ipairs(list) do
			local skinId = _readString(skin, { "id" }, "Skin_" .. tostring(idx))
			local skinName = _readString(skin, { "name", "displayName", "title" }, skinId)
			local skinDesc = _readString(skin, { "description", "desc", "subtitle" }, "Dock-Design")
			local skinCost = _readNumber(skin, { "cost", "price" }, 0)
			local accent = _readColor(skin, { "accentColor", "color", "primaryColor" }, UiTheme.COLORS.PURPLE)

			local isOwned = ownedSkins[skinId] == true or skinCost <= 0
			local isEquipped = equippedSkin == skinId

			local card = Instance.new("Frame")
			card.Name = skinId .. "_Card"
			card.LayoutOrder = idx
			card.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
			card.ZIndex = 33
			card.Parent = scroll
			UiTheme.stylePanel(card, if isEquipped then UiTheme.COLORS.GREEN else accent, 10)

			local swatch = Instance.new("Frame")
			swatch.Size = UDim2.new(1, -16, 0, 12)
			swatch.Position = UDim2.fromOffset(8, 8)
			swatch.BackgroundColor3 = accent
			swatch.ZIndex = 34
			swatch.Parent = card
			Instance.new("UICorner", swatch).CornerRadius = UDim.new(0, 6)

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, -16, 0, 24)
			nameLbl.Position = UDim2.fromOffset(8, 26)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 15
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			nameLbl.Text = skinName
			nameLbl.ZIndex = 34
			nameLbl.Parent = card

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.new(1, -16, 0, 42)
			descLbl.Position = UDim2.fromOffset(8, 52)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.Gotham
			descLbl.TextSize = 12
			descLbl.TextWrapped = true
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextYAlignment = Enum.TextYAlignment.Top
			descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			descLbl.Text = skinDesc
			descLbl.ZIndex = 34
			descLbl.Parent = card

			local actionBtn = Instance.new("TextButton")
			actionBtn.Size = UDim2.new(1, -16, 0, 34)
			actionBtn.Position = UDim2.new(0, 8, 1, -42)
			actionBtn.Font = Enum.Font.GothamBold
			actionBtn.TextSize = 13
			actionBtn.ZIndex = 34
			actionBtn.Parent = card

			if isEquipped then
				actionBtn.Text = "AKTIV ✓"
				actionBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
				actionBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				actionBtn.Active = false
				UiTheme.stylePanel(actionBtn, UiTheme.COLORS.GREEN, 8)
			elseif isOwned then
				actionBtn.Text = "AUSRÜSTEN"
				actionBtn.BackgroundColor3 = UiTheme.COLORS.PURPLE
				actionBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				UiTheme.stylePanel(actionBtn, UiTheme.COLORS.PURPLE, 8)
				UiTheme.addButtonJuice(actionBtn)
				actionBtn.Activated:Connect(function()
					Remotes.get("BuyOrEquipDockSkin"):FireServer(skinId)
				end)
			else
				actionBtn.Text = string.format("KAUFEN ($%d)", skinCost)
				actionBtn.BackgroundColor3 = UiTheme.COLORS.OCHRE
				actionBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				UiTheme.stylePanel(actionBtn, UiTheme.COLORS.OCHRE, 8)
				UiTheme.addButtonJuice(actionBtn)
				actionBtn.Activated:Connect(function()
					Remotes.get("BuyOrEquipDockSkin"):FireServer(skinId)
				end)
			end
		end
	end

	local function _renderAchievementsTab(state: Remotes.PlayerStatePayload?): ()
		local unlocked: { [string]: boolean } = if state and state.unlockedAchievements then state.unlockedAchievements else {}
		local equippedTitle = if state and state.equippedTitle then state.equippedTitle else ""

		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = "AchievementsScroll"
		scroll.Size = UDim2.fromScale(1, 1)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 6
		scroll.ScrollBarImageColor3 = UiTheme.COLORS.PURPLE
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.fromScale(0, 0)
		scroll.ZIndex = 32
		scroll.Parent = content

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 8)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = scroll

		local list = (AchievementConfig.LIST or {}) :: { { [string]: any } }
		for idx, ach in ipairs(list) do
			local achId = _readString(ach, { "id" }, "Achievement_" .. tostring(idx))
			local achName = _readString(ach, { "name", "displayName", "title" }, achId)
			local achDesc = _readString(ach, { "description", "desc", "requirementText" }, "")
			local titleKey = _readString(ach, { "titleId", "title", "rewardTitle" }, achId)
			local isUnlocked = unlocked[achId] == true
			local isEquipped = isUnlocked and (equippedTitle == achId or equippedTitle == titleKey)

			local row = Instance.new("Frame")
			row.Name = achId .. "_Row"
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, -10, 0, 84)
			row.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
			row.ZIndex = 33
			row.Parent = scroll
			UiTheme.stylePanel(row, if isUnlocked then UiTheme.COLORS.PURPLE else Color3.fromRGB(62, 72, 90), 10)

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -188, 0, 22)
			titleLbl.Position = UDim2.fromOffset(12, 8)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 15
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.TextColor3 = if isUnlocked then UiTheme.COLORS.TEXT_MAIN else UiTheme.COLORS.TEXT_DIM
			titleLbl.Text = achName
			titleLbl.ZIndex = 34
			titleLbl.Parent = row

			local statusLbl = Instance.new("TextLabel")
			statusLbl.Size = UDim2.fromOffset(148, 20)
			statusLbl.Position = UDim2.new(1, -160, 0, 8)
			statusLbl.BackgroundTransparency = 1
			statusLbl.Font = Enum.Font.GothamBold
			statusLbl.TextSize = 11
			statusLbl.TextXAlignment = Enum.TextXAlignment.Right
			statusLbl.TextColor3 = if isUnlocked then UiTheme.COLORS.GREEN else UiTheme.COLORS.TEXT_DIM
			statusLbl.Text = if isUnlocked then "FREIGESCHALTET ✓" else "NOCH GESPERRT"
			statusLbl.ZIndex = 34
			statusLbl.Parent = row

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.new(1, -188, 0, 20)
			descLbl.Position = UDim2.fromOffset(12, 32)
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
			rewardLbl.Size = UDim2.new(1, -188, 0, 20)
			rewardLbl.Position = UDim2.fromOffset(12, 54)
			rewardLbl.BackgroundTransparency = 1
			rewardLbl.Font = Enum.Font.GothamBold
			rewardLbl.TextSize = 12
			rewardLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewardLbl.TextTruncate = Enum.TextTruncate.AtEnd
			rewardLbl.TextColor3 = UiTheme.COLORS.OCHRE
			rewardLbl.Text = "Belohnung: " .. _formatAchievementReward(ach)
			rewardLbl.ZIndex = 34
			rewardLbl.Parent = row

			local equipBtn = Instance.new("TextButton")
			equipBtn.Size = UDim2.fromOffset(148, 36)
			equipBtn.Position = UDim2.new(1, -160, 0, 36)
			equipBtn.Font = Enum.Font.GothamBold
			equipBtn.TextSize = 12
			equipBtn.ZIndex = 34
			equipBtn.Parent = row

			if isEquipped then
				equipBtn.Text = "AKTIV ✓"
				equipBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
				equipBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				equipBtn.Active = false
				UiTheme.stylePanel(equipBtn, UiTheme.COLORS.GREEN, 8)
			elseif isUnlocked then
				equipBtn.Text = "TITEL AUSRÜSTEN"
				equipBtn.BackgroundColor3 = UiTheme.COLORS.PURPLE
				equipBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				UiTheme.stylePanel(equipBtn, UiTheme.COLORS.PURPLE, 8)
				UiTheme.addButtonJuice(equipBtn)
				equipBtn.Activated:Connect(function()
					Remotes.get("EquipTitle"):FireServer(achId)
				end)
			else
				equipBtn.Text = "GESPERRT"
				equipBtn.BackgroundColor3 = UiTheme.COLORS.BG_CARD
				equipBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
				equipBtn.Active = false
				UiTheme.stylePanel(equipBtn, Color3.fromRGB(62, 72, 90), 8)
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
		{ id = "Skins", label = "DOCK-SKINS" },
		{ id = "Achievements", label = "ERFOLGE & TITEL" },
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
		UiTheme.stylePanel(btn, UiTheme.COLORS.PURPLE, 8)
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

return CustomizationModal
