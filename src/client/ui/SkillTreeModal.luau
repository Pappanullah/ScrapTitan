--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local SkillWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("SkillWindow"))

local SkillTreeModal = {}

export type SkillTreeModalHandle = {
	setVisible: (visible: boolean) -> (),
	isVisible: () -> boolean,
	updateState: (state: Remotes.PlayerStatePayload) -> (),
}

local PATH_COLORS: { [string]: Color3 } = {
	Scavenger = UiTheme.COLORS.ACCENT_AMBER,
	Phantom = UiTheme.COLORS.ACCENT_CYAN,
	Tycoon = UiTheme.COLORS.ACCENT_SUCCESS,
}

local function _applyGlassSurface(frame: Frame, accent: Color3, transparency: number?): ()
	frame.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	frame.BackgroundTransparency = transparency or 0.08
	Instance.new("UICorner", frame).CornerRadius = UiTheme.RADII.MD

	local stroke = Instance.new("UIStroke")
	stroke.Color = accent
	stroke.Thickness = UiTheme.STROKES.HAIRLINE
	stroke.Transparency = 0.35
	stroke.Parent = frame
end

local function _setButtonVisual(
	btn: TextButton,
	bg: Color3,
	textCol: Color3,
	borderCol: Color3,
	label: string
): ()
	btn.BackgroundColor3 = bg
	btn.TextColor3 = textCol
	btn.Text = label
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = borderCol
	end
end

local function _setNodeCardVisual(
	card: Frame,
	bg: Color3,
	borderCol: Color3,
	thickness: number,
	transparency: number
): ()
	card.BackgroundColor3 = bg
	local stroke = card:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = borderCol
		stroke.Thickness = thickness
		stroke.Transparency = transparency
	end
	local strip = card:FindFirstChild("RarityStrip")
	if strip and strip:IsA("Frame") then
		strip.BackgroundColor3 = borderCol
	end
end

function SkillTreeModal.create(parent: Instance): SkillTreeModalHandle
	if FeatureFlags.NEW_HUD then
		return SkillWindow.create(parent) :: any
	end
	local shell = UiTheme.createModalShell(
		parent,
		"SKILLS & LIZENZ-REBIRTH",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(760, 426)
	)

	local body = shell.body

	-- Top Tab-Leiste + SP-Anzeige
	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, 34)
	topBar.BackgroundTransparency = 1
	topBar.ZIndex = 33
	topBar.Parent = body

	local tabSkillBtn = UiTheme.createTacticalButton(
		topBar,
		"SkillTreeTab",
		"SKILL-TREE",
		UiTheme.COLORS.ACCENT_CYAN,
		UiTheme.COLORS.BG_VOID,
		UDim2.fromOffset(156, 32),
		UiTheme.COLORS.ACCENT_CYAN
	)
	tabSkillBtn.Position = UDim2.fromOffset(0, 1)
	tabSkillBtn.TextSize = 13
	tabSkillBtn.TextTruncate = Enum.TextTruncate.AtEnd
	tabSkillBtn.ZIndex = 34

	local tabRebirthBtn = UiTheme.createTacticalButton(
		topBar,
		"RebirthTab",
		"LIZENZ-REBIRTH",
		UiTheme.COLORS.BG_ELEVATED,
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.fromOffset(172, 32),
		UiTheme.COLORS.ACCENT_MAGENTA
	)
	tabRebirthBtn.Position = UDim2.fromOffset(166, 1)
	tabRebirthBtn.TextSize = 13
	tabRebirthBtn.TextTruncate = Enum.TextTruncate.AtEnd
	tabRebirthBtn.ZIndex = 34

	local spBadge = Instance.new("Frame")
	spBadge.Name = "SpBadge"
	spBadge.Size = UDim2.fromOffset(210, 32)
	spBadge.Position = UDim2.new(1, -210, 0, 1)
	spBadge.ZIndex = 34
	spBadge.Parent = topBar
	_applyGlassSurface(spBadge, UiTheme.COLORS.ACCENT_GOLD, 0.06)

	local spLabel = Instance.new("TextLabel")
	spLabel.Size = UDim2.new(1, -16, 1, 0)
	spLabel.Position = UDim2.fromOffset(8, 0)
	spLabel.BackgroundTransparency = 1
	spLabel.Font = Enum.Font.GothamBlack
	spLabel.TextSize = 14
	spLabel.TextXAlignment = Enum.TextXAlignment.Center
	spLabel.TextTruncate = Enum.TextTruncate.AtEnd
	spLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	spLabel.Text = "Talent-Punkte: 0 SP"
	spLabel.ZIndex = 35
	spLabel.Parent = spBadge

	-- Container für Tabs
	local treeFrame = Instance.new("Frame")
	treeFrame.Name = "TreeFrame"
	treeFrame.Size = UDim2.new(1, 0, 1, -40)
	treeFrame.Position = UDim2.fromOffset(0, 40)
	treeFrame.BackgroundTransparency = 1
	treeFrame.Visible = true
	treeFrame.ZIndex = 33
	treeFrame.Parent = body

	local rebirthFrame = Instance.new("Frame")
	rebirthFrame.Name = "RebirthFrame"
	rebirthFrame.Size = UDim2.new(1, 0, 1, -40)
	rebirthFrame.Position = UDim2.fromOffset(0, 40)
	rebirthFrame.BackgroundTransparency = 1
	rebirthFrame.Visible = false
	rebirthFrame.ZIndex = 33
	rebirthFrame.Parent = body

	local function _setTab(tabName: "Tree" | "Rebirth"): ()
		treeFrame.Visible = tabName == "Tree"
		rebirthFrame.Visible = tabName == "Rebirth"
		if tabName == "Tree" then
			_setButtonVisual(
				tabSkillBtn,
				UiTheme.COLORS.ACCENT_CYAN,
				UiTheme.COLORS.BG_VOID,
				UiTheme.COLORS.ACCENT_CYAN,
				"SKILL-TREE"
			)
			_setButtonVisual(
				tabRebirthBtn,
				UiTheme.COLORS.BG_ELEVATED,
				UiTheme.COLORS.TEXT_MAIN,
				UiTheme.COLORS.ACCENT_MAGENTA,
				"LIZENZ-REBIRTH"
			)
		else
			_setButtonVisual(
				tabSkillBtn,
				UiTheme.COLORS.BG_ELEVATED,
				UiTheme.COLORS.TEXT_MAIN,
				UiTheme.COLORS.ACCENT_CYAN,
				"SKILL-TREE"
			)
			_setButtonVisual(
				tabRebirthBtn,
				UiTheme.COLORS.ACCENT_MAGENTA,
				UiTheme.COLORS.TEXT_MAIN,
				UiTheme.COLORS.ACCENT_MAGENTA,
				"LIZENZ-REBIRTH"
			)
		end
	end

	tabSkillBtn.Activated:Connect(function()
		_setTab("Tree")
	end)
	tabRebirthBtn.Activated:Connect(function()
		_setTab("Rebirth")
	end)

	-- 3-Spalten-Grid im Skill-Tree
	local columnsHolder = Instance.new("Frame")
	columnsHolder.Size = UDim2.new(1, 0, 1, -38)
	columnsHolder.BackgroundTransparency = 1
	columnsHolder.ZIndex = 33
	columnsHolder.Parent = treeFrame

	local colLayout = Instance.new("UIListLayout")
	colLayout.FillDirection = Enum.FillDirection.Horizontal
	colLayout.Padding = UDim.new(0, 10)
	colLayout.SortOrder = Enum.SortOrder.LayoutOrder
	colLayout.Parent = columnsHolder

	type NodeWidgets = {
		card: Frame,
		btn: TextButton,
		node: SkillTreeConfig.SkillNodeDef,
	}
	local nodeWidgets: { [string]: NodeWidgets } = {}

	for pIdx, pathName in ipairs(SkillTreeConfig.PATHS) do
		local accent = PATH_COLORS[pathName] or UiTheme.COLORS.ACCENT_AMBER
		local col = Instance.new("Frame")
		col.Name = pathName .. "_Col"
		col.Size = UDim2.new(0.333, -7, 1, 0)
		col.LayoutOrder = pIdx
		col.ZIndex = 33
		col.Parent = columnsHolder
		_applyGlassSurface(col, accent, 0.08)

		local header = Instance.new("TextLabel")
		header.Size = UDim2.new(1, -16, 0, 22)
		header.Position = UDim2.fromOffset(8, 4)
		header.BackgroundTransparency = 1
		header.Font = Enum.Font.GothamBlack
		header.TextSize = 13
		header.TextTruncate = Enum.TextTruncate.AtEnd
		header.TextColor3 = accent
		header.Text = string.upper(pathName)
		header.ZIndex = 34
		header.Parent = col

		local listFrame = Instance.new("ScrollingFrame")
		listFrame.Size = UDim2.new(1, -12, 1, -28)
		listFrame.Position = UDim2.fromOffset(6, 28)
		listFrame.BackgroundTransparency = 1
		listFrame.BorderSizePixel = 0
		listFrame.ScrollBarThickness = 4
		listFrame.ScrollBarImageColor3 = accent
		listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listFrame.CanvasSize = UDim2.fromScale(0, 0)
		listFrame.ZIndex = 34
		listFrame.Parent = col

		local vLayout = Instance.new("UIListLayout")
		vLayout.FillDirection = Enum.FillDirection.Vertical
		vLayout.Padding = UDim.new(0, 5)
		vLayout.SortOrder = Enum.SortOrder.LayoutOrder
		vLayout.Parent = listFrame

		for _, node in ipairs(SkillTreeConfig.NODES) do
			if node.path == pathName then
				local card = UiTheme.createRarityCard(
					listFrame,
					"Node_" .. node.id,
					accent,
					UDim2.new(1, -4, 0, 62)
				)
				card.LayoutOrder = node.tier
				card.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED

				local titleLbl = Instance.new("TextLabel")
				titleLbl.Size = UDim2.new(1, -18, 0, 16)
				titleLbl.Position = UDim2.fromOffset(12, 3)
				titleLbl.BackgroundTransparency = 1
				titleLbl.Font = Enum.Font.GothamBold
				titleLbl.TextSize = 11
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				titleLbl.Text = string.format("T%d: %s", node.tier, node.name)
				titleLbl.ZIndex = 35
				titleLbl.Parent = card

				local descLbl = Instance.new("TextLabel")
				descLbl.Size = UDim2.new(1, -18, 0, 16)
				descLbl.Position = UDim2.fromOffset(12, 20)
				descLbl.BackgroundTransparency = 1
				descLbl.Font = Enum.Font.Gotham
				descLbl.TextSize = 10
				descLbl.TextWrapped = false
				descLbl.TextTruncate = Enum.TextTruncate.AtEnd
				descLbl.TextXAlignment = Enum.TextXAlignment.Left
				descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
				descLbl.Text = node.desc
				descLbl.ZIndex = 35
				descLbl.Parent = card

				local unlockBtn = UiTheme.createTacticalButton(
					card,
					"UnlockBtn",
					"FREISCHALTEN (1 SP)",
					accent,
					UiTheme.COLORS.BG_VOID,
					UDim2.new(1, -24, 0, 20),
					accent
				)
				unlockBtn.Position = UDim2.fromOffset(12, 38)
				unlockBtn.TextSize = 10
				unlockBtn.TextTruncate = Enum.TextTruncate.AtEnd
				unlockBtn.ZIndex = 36

				unlockBtn.Activated:Connect(function()
					Remotes.get("UnlockSkill"):FireServer(node.id)
				end)

				nodeWidgets[node.id] = {
					card = card,
					btn = unlockBtn,
					node = node,
				}
			end
		end
	end

	-- Respec Button unten
	local respecBtn = UiTheme.createTacticalButton(
		treeFrame,
		"RespecButton",
		string.format("RESPEC SKILLS ($%d)", SkillTreeConfig.RESPEC_COST),
		UiTheme.COLORS.ACCENT_DANGER,
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.fromOffset(220, 30),
		UiTheme.COLORS.ACCENT_DANGER
	)
	respecBtn.Position = UDim2.new(1, -220, 1, -32)
	respecBtn.TextSize = 12
	respecBtn.TextTruncate = Enum.TextTruncate.AtEnd
	respecBtn.ZIndex = 34

	respecBtn.Activated:Connect(function()
		Remotes.get("RespecSkills"):FireServer()
	end)

	-- Tab 2: Lizenz-Rebirth
	local rebirthCard = Instance.new("Frame")
	rebirthCard.Name = "RebirthCard"
	rebirthCard.Size = UDim2.fromScale(1, 1)
	rebirthCard.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
	rebirthCard.ZIndex = 33
	rebirthCard.Parent = rebirthFrame
	Instance.new("UICorner", rebirthCard).CornerRadius = UiTheme.RADII.MD

	local rebirthStroke = Instance.new("UIStroke")
	rebirthStroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	rebirthStroke.Thickness = UiTheme.STROKES.HAIRLINE
	rebirthStroke.Transparency = 0.25
	rebirthStroke.Parent = rebirthCard

	local rankTitle = Instance.new("TextLabel")
	rankTitle.Size = UDim2.new(1, -28, 0, 28)
	rankTitle.Position = UDim2.fromOffset(14, 8)
	rankTitle.BackgroundTransparency = 1
	rankTitle.Font = Enum.Font.GothamBlack
	rankTitle.TextSize = 19
	rankTitle.TextTruncate = Enum.TextTruncate.AtEnd
	rankTitle.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	rankTitle.Text = "AKTUELLE LIZENZ: KEINE (0/10)"
	rankTitle.ZIndex = 34
	rankTitle.Parent = rebirthCard

	local bonusInfo = Instance.new("TextLabel")
	bonusInfo.Size = UDim2.new(1, -28, 0, 22)
	bonusInfo.Position = UDim2.fromOffset(14, 38)
	bonusInfo.BackgroundTransparency = 1
	bonusInfo.Font = Enum.Font.GothamBold
	bonusInfo.TextSize = 13
	bonusInfo.TextTruncate = Enum.TextTruncate.AtEnd
	bonusInfo.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	bonusInfo.Text = "Aktueller Rebirth-Multi: 1.00x | Dock Mini-Titan: Stufe 0"
	bonusInfo.ZIndex = 34
	bonusInfo.Parent = rebirthCard

	local detailsPanel = Instance.new("Frame")
	detailsPanel.Name = "DetailsPanel"
	detailsPanel.Size = UDim2.new(1, -36, 0, 136)
	detailsPanel.Position = UDim2.fromOffset(18, 66)
	detailsPanel.ZIndex = 34
	detailsPanel.Parent = rebirthCard
	_applyGlassSurface(detailsPanel, UiTheme.COLORS.ACCENT_MAGENTA, 0.08)

	local detailsPad = Instance.new("UIPadding")
	detailsPad.PaddingLeft = UDim.new(0, 14)
	detailsPad.PaddingRight = UDim.new(0, 14)
	detailsPad.PaddingTop = UDim.new(0, 10)
	detailsPad.PaddingBottom = UDim.new(0, 10)
	detailsPad.Parent = detailsPanel

	local detailsLbl = Instance.new("TextLabel")
	detailsLbl.Size = UDim2.fromScale(1, 1)
	detailsLbl.BackgroundTransparency = 1
	detailsLbl.Font = Enum.Font.Gotham
	detailsLbl.TextSize = 13
	detailsLbl.TextWrapped = true
	detailsLbl.TextYAlignment = Enum.TextYAlignment.Top
	detailsLbl.TextTruncate = Enum.TextTruncate.AtEnd
	detailsLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	detailsLbl.Text =
		"BELOHNUNG PRO REBIRTH:\n◆ +35% permanenter Cash-Multiplikator\n◆ +2 Talent-Punkte für den Skill-Tree\n◆ Wachsende Mini-Titan-Statue auf deinem Dock + Rang-Tag + Cutter-Aura!\n\nBEHALTEN: Gadgets, Dock-Defenses, Gamepasses, Index, Sockel-Kerne & Skills.\nZURÜCKGESETZT: Cash ($0) & Basis-Upgrades (Stufe 1)."
	detailsLbl.ZIndex = 35
	detailsLbl.Parent = detailsPanel

	local nextCostLbl = Instance.new("TextLabel")
	nextCostLbl.Size = UDim2.new(1, -28, 0, 24)
	nextCostLbl.Position = UDim2.fromOffset(14, 210)
	nextCostLbl.BackgroundTransparency = 1
	nextCostLbl.Font = Enum.Font.GothamBlack
	nextCostLbl.TextSize = 15
	nextCostLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nextCostLbl.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	nextCostLbl.Text = "Nächster Rebirth: $5,000"
	nextCostLbl.ZIndex = 34
	nextCostLbl.Parent = rebirthCard

	local rebirthBtn = UiTheme.createTacticalButton(
		rebirthCard,
		"RebirthButton",
		"REBIRTH AUSFÜHREN",
		UiTheme.COLORS.ACCENT_MAGENTA,
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.fromOffset(300, 42),
		UiTheme.COLORS.ACCENT_GOLD
	)
	rebirthBtn.Position = UDim2.new(0.5, -150, 1, -50)
	rebirthBtn.TextSize = 14
	rebirthBtn.TextTruncate = Enum.TextTruncate.AtEnd
	rebirthBtn.ZIndex = 35

	rebirthBtn.Activated:Connect(function()
		Remotes.get("RequestRebirth"):FireServer()
	end)

	local function updateState(state: Remotes.PlayerStatePayload): ()
		local sp = state.skillPoints or 0
		local rebirths = state.rebirths or 0
		local unlocked = state.unlockedSkills or {}

		spLabel.Text = string.format("Talent-Punkte: %d SP", sp)

		for skillId, w in pairs(nodeWidgets) do
			local isUnlocked = unlocked[skillId] == true
			local prereqMet = w.node.prereq == nil or unlocked[w.node.prereq :: string] == true

			if isUnlocked then
				_setButtonVisual(
					w.btn,
					UiTheme.COLORS.ACCENT_SUCCESS,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_GOLD,
					"AKTIV ✓"
				)
				_setNodeCardVisual(
					w.card,
					UiTheme.COLORS.BG_ELEVATED,
					UiTheme.COLORS.ACCENT_GOLD,
					UiTheme.STROKES.PANEL,
					0.08
				)
			elseif not prereqMet then
				_setButtonVisual(
					w.btn,
					UiTheme.COLORS.BG_GLASS,
					UiTheme.COLORS.TEXT_DIM,
					UiTheme.COLORS.BG_CARD,
					"GESPERRT"
				)
				_setNodeCardVisual(
					w.card,
					UiTheme.COLORS.BG_DARK,
					UiTheme.COLORS.BG_CARD,
					UiTheme.STROKES.HAIRLINE,
					0.55
				)
			elseif sp >= w.node.cost then
				_setButtonVisual(
					w.btn,
					UiTheme.COLORS.ACCENT_CYAN,
					UiTheme.COLORS.BG_VOID,
					UiTheme.COLORS.ACCENT_CYAN,
					"FREISCHALTEN (1 SP)"
				)
				_setNodeCardVisual(
					w.card,
					UiTheme.COLORS.BG_ELEVATED,
					UiTheme.COLORS.ACCENT_CYAN,
					2.4,
					0
				)
			else
				_setButtonVisual(
					w.btn,
					UiTheme.COLORS.BG_PANEL,
					UiTheme.COLORS.TEXT_DIM,
					UiTheme.COLORS.BG_CARD,
					"ZU WENIG SP"
				)
				_setNodeCardVisual(
					w.card,
					UiTheme.COLORS.BG_DARK,
					UiTheme.COLORS.BG_CARD,
					UiTheme.STROKES.HAIRLINE,
					0.48
				)
			end
		end

		local rankLabel = if rebirths > 0 then SkillTreeConfig.getRankLabel(rebirths) else "KEINE"
		rankTitle.Text = string.format(
			"AKTUELLE LIZENZ: %s (%d/%d)",
			rankLabel,
			rebirths,
			SkillTreeConfig.MAX_REBIRTH
		)
		bonusInfo.Text = string.format(
			"Aktueller Rebirth-Multi: %.2fx | Dock Mini-Titan: Stufe %d",
			1 + rebirths * 0.35,
			rebirths
		)

		if rebirths >= SkillTreeConfig.MAX_REBIRTH then
			nextCostLbl.Text = "MAXIMALE LIZENZ X ERREICHT!"
			nextCostLbl.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
			_setButtonVisual(
				rebirthBtn,
				UiTheme.COLORS.BG_PANEL,
				UiTheme.COLORS.TEXT_DIM,
				UiTheme.COLORS.BG_CARD,
				"MAXIMAL-RANG"
			)
		else
			local cost = SkillTreeConfig.getRebirthCost(rebirths)
			nextCostLbl.Text = string.format("Nächster Rebirth: $%d Cash", cost)
			if state.cash >= cost then
				nextCostLbl.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				_setButtonVisual(
					rebirthBtn,
					UiTheme.COLORS.ACCENT_MAGENTA,
					UiTheme.COLORS.TEXT_MAIN,
					UiTheme.COLORS.ACCENT_GOLD,
					string.format("REBIRTH AUSFÜHREN ($%d)", cost)
				)
			else
				nextCostLbl.TextColor3 = UiTheme.COLORS.ACCENT_AMBER
				_setButtonVisual(
					rebirthBtn,
					UiTheme.COLORS.BG_PANEL,
					UiTheme.COLORS.TEXT_DIM,
					UiTheme.COLORS.ACCENT_MAGENTA,
					string.format("NOCH $%d NÖTIG", cost - state.cash)
				)
			end
		end
	end

	return {
		setVisible = shell.setVisible,
		isVisible = shell.isVisible,
		updateState = updateState,
	}
end

return SkillTreeModal
