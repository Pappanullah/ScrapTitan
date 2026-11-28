--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local SkillTreeModal = {}

export type SkillTreeModalHandle = {
	setVisible: (visible: boolean) -> (),
	isVisible: () -> boolean,
	updateState: (state: Remotes.PlayerStatePayload) -> (),
}

local PATH_COLORS: { [string]: Color3 } = {
	Scavenger = UiTheme.COLORS.OCHRE,
	Phantom = UiTheme.COLORS.CYAN,
	Tycoon = UiTheme.COLORS.GREEN,
}

function SkillTreeModal.create(parent: Instance): SkillTreeModalHandle
	local shell = UiTheme.createModalShell(
		parent,
		"SKILLS & LIZENZ-REBIRTH",
		UiTheme.COLORS.OCHRE,
		UDim2.fromOffset(740, 490)
	)

	local body = shell.body

	-- Top Tab-Leiste + SP-Anzeige
	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 38)
	topBar.BackgroundTransparency = 1
	topBar.Parent = body

	local tabSkillBtn = Instance.new("TextButton")
	tabSkillBtn.Size = UDim2.fromOffset(150, 34)
	tabSkillBtn.Position = UDim2.fromOffset(0, 2)
	tabSkillBtn.Text = "SKILL-TREE"
	tabSkillBtn.Font = Enum.Font.GothamBlack
	tabSkillBtn.TextSize = 13
	tabSkillBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	tabSkillBtn.BackgroundColor3 = UiTheme.COLORS.OCHRE
	tabSkillBtn.Parent = topBar
	UiTheme.stylePanel(tabSkillBtn, UiTheme.COLORS.OCHRE, 8)
	UiTheme.addButtonJuice(tabSkillBtn)

	local tabRebirthBtn = Instance.new("TextButton")
	tabRebirthBtn.Size = UDim2.fromOffset(170, 34)
	tabRebirthBtn.Position = UDim2.fromOffset(160, 2)
	tabRebirthBtn.Text = "LIZENZ-REBIRTH"
	tabRebirthBtn.Font = Enum.Font.GothamBlack
	tabRebirthBtn.TextSize = 13
	tabRebirthBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	tabRebirthBtn.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	tabRebirthBtn.Parent = topBar
	UiTheme.stylePanel(tabRebirthBtn, UiTheme.COLORS.PURPLE, 8)
	UiTheme.addButtonJuice(tabRebirthBtn)

	local spLabel = Instance.new("TextLabel")
	spLabel.Size = UDim2.new(0, 220, 1, 0)
	spLabel.Position = UDim2.new(1, -220, 0, 0)
	spLabel.BackgroundTransparency = 1
	spLabel.Font = Enum.Font.GothamBlack
	spLabel.TextSize = 15
	spLabel.TextXAlignment = Enum.TextXAlignment.Right
	spLabel.TextColor3 = Color3.fromRGB(255, 215, 70)
	spLabel.Text = "Skill-Punkte: 0 SP"
	spLabel.Parent = topBar

	-- Container für Tabs
	local treeFrame = Instance.new("Frame")
	treeFrame.Size = UDim2.new(1, 0, 1, -46)
	treeFrame.Position = UDim2.fromOffset(0, 46)
	treeFrame.BackgroundTransparency = 1
	treeFrame.Visible = true
	treeFrame.Parent = body

	local rebirthFrame = Instance.new("Frame")
	rebirthFrame.Size = UDim2.new(1, 0, 1, -46)
	rebirthFrame.Position = UDim2.fromOffset(0, 46)
	rebirthFrame.BackgroundTransparency = 1
	rebirthFrame.Visible = false
	rebirthFrame.Parent = body

	local function _setTab(tabName: "Tree" | "Rebirth"): ()
		treeFrame.Visible = tabName == "Tree"
		rebirthFrame.Visible = tabName == "Rebirth"
		tabSkillBtn.BackgroundColor3 = if tabName == "Tree" then UiTheme.COLORS.OCHRE else UiTheme.COLORS.BG_CARD
		tabRebirthBtn.BackgroundColor3 = if tabName == "Rebirth" then UiTheme.COLORS.PURPLE else UiTheme.COLORS.BG_CARD
	end

	tabSkillBtn.MouseButton1Click:Connect(function()
		_setTab("Tree")
	end)
	tabRebirthBtn.MouseButton1Click:Connect(function()
		_setTab("Rebirth")
	end)

	-- 3-Spalten-Grid im Skill-Tree
	local columnsHolder = Instance.new("Frame")
	columnsHolder.Size = UDim2.new(1, 0, 1, -44)
	columnsHolder.BackgroundTransparency = 1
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
		local accent = PATH_COLORS[pathName] or UiTheme.COLORS.OCHRE
		local col = Instance.new("Frame")
		col.Size = UDim2.new(0.333, -7, 1, 0)
		col.LayoutOrder = pIdx
		col.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
		col.Parent = columnsHolder
		UiTheme.stylePanel(col, accent, 10)

		local header = Instance.new("TextLabel")
		header.Size = UDim2.new(1, -12, 0, 26)
		header.Position = UDim2.fromOffset(6, 4)
		header.BackgroundTransparency = 1
		header.Font = Enum.Font.GothamBlack
		header.TextSize = 14
		header.TextColor3 = accent
		header.Text = string.upper(pathName)
		header.Parent = col

		local listFrame = Instance.new("Frame")
		listFrame.Size = UDim2.new(1, -12, 1, -34)
		listFrame.Position = UDim2.fromOffset(6, 30)
		listFrame.BackgroundTransparency = 1
		listFrame.Parent = col

		local vLayout = Instance.new("UIListLayout")
		vLayout.FillDirection = Enum.FillDirection.Vertical
		vLayout.Padding = UDim.new(0, 6)
		vLayout.SortOrder = Enum.SortOrder.LayoutOrder
		vLayout.Parent = listFrame

		for _, node in ipairs(SkillTreeConfig.NODES) do
			if node.path == pathName then
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, 0, 0, 74)
				card.LayoutOrder = node.tier
				card.BackgroundColor3 = UiTheme.COLORS.BG_CARD
				card.Parent = listFrame
				UiTheme.stylePanel(card, accent, 8)

				local titleLbl = Instance.new("TextLabel")
				titleLbl.Size = UDim2.new(1, -10, 0, 18)
				titleLbl.Position = UDim2.fromOffset(6, 4)
				titleLbl.BackgroundTransparency = 1
				titleLbl.Font = Enum.Font.GothamBold
				titleLbl.TextSize = 12
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				titleLbl.Text = string.format("T%d: %s", node.tier, node.name)
				titleLbl.Parent = card

				local descLbl = Instance.new("TextLabel")
				descLbl.Size = UDim2.new(1, -10, 0, 24)
				descLbl.Position = UDim2.fromOffset(6, 21)
				descLbl.BackgroundTransparency = 1
				descLbl.Font = Enum.Font.Gotham
				descLbl.TextSize = 10
				descLbl.TextWrapped = true
				descLbl.TextXAlignment = Enum.TextXAlignment.Left
				descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
				descLbl.Text = node.desc
				descLbl.Parent = card

				local unlockBtn = Instance.new("TextButton")
				unlockBtn.Size = UDim2.new(1, -12, 0, 22)
				unlockBtn.Position = UDim2.fromOffset(6, 47)
				unlockBtn.Font = Enum.Font.GothamBlack
				unlockBtn.TextSize = 11
				unlockBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				unlockBtn.BackgroundColor3 = accent
				unlockBtn.Text = "FREISCHALTEN (1 SP)"
				unlockBtn.Parent = card
				UiTheme.stylePanel(unlockBtn, accent, 6)
				UiTheme.addButtonJuice(unlockBtn)

				unlockBtn.MouseButton1Click:Connect(function()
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
	local respecBtn = Instance.new("TextButton")
	respecBtn.Size = UDim2.fromOffset(220, 34)
	respecBtn.Position = UDim2.new(1, -220, 1, -36)
	respecBtn.BackgroundColor3 = UiTheme.COLORS.RED
	respecBtn.Font = Enum.Font.GothamBlack
	respecBtn.TextSize = 12
	respecBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	respecBtn.Text = string.format("RESPEC SKILLS ($%d)", SkillTreeConfig.RESPEC_COST)
	respecBtn.Parent = treeFrame
	UiTheme.stylePanel(respecBtn, UiTheme.COLORS.RED, 8)
	UiTheme.addButtonJuice(respecBtn)

	respecBtn.MouseButton1Click:Connect(function()
		Remotes.get("RespecSkills"):FireServer()
	end)

	-- Tab 2: Lizenz-Rebirth
	local rebirthCard = Instance.new("Frame")
	rebirthCard.Size = UDim2.new(1, 0, 1, 0)
	rebirthCard.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	rebirthCard.Parent = rebirthFrame
	UiTheme.stylePanel(rebirthCard, UiTheme.COLORS.PURPLE, 12)

	local rankTitle = Instance.new("TextLabel")
	rankTitle.Size = UDim2.new(1, -24, 0, 36)
	rankTitle.Position = UDim2.fromOffset(12, 14)
	rankTitle.BackgroundTransparency = 1
	rankTitle.Font = Enum.Font.GothamBlack
	rankTitle.TextSize = 22
	rankTitle.TextColor3 = Color3.fromRGB(255, 215, 70)
	rankTitle.Text = "AKTUELLE LIZENZ: KEINE (0/10)"
	rankTitle.Parent = rebirthCard

	local bonusInfo = Instance.new("TextLabel")
	bonusInfo.Size = UDim2.new(1, -24, 0, 28)
	bonusInfo.Position = UDim2.fromOffset(12, 52)
	bonusInfo.BackgroundTransparency = 1
	bonusInfo.Font = Enum.Font.GothamBold
	bonusInfo.TextSize = 15
	bonusInfo.TextColor3 = UiTheme.COLORS.CYAN
	bonusInfo.Text = "Aktueller Rebirth-Multi: 1.00x | Dock Mini-Titan: Stufe 0"
	bonusInfo.Parent = rebirthCard

	local detailsLbl = Instance.new("TextLabel")
	detailsLbl.Size = UDim2.new(1, -36, 0, 140)
	detailsLbl.Position = UDim2.fromOffset(18, 92)
	detailsLbl.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	detailsLbl.Font = Enum.Font.Gotham
	detailsLbl.TextSize = 13
	detailsLbl.TextWrapped = true
	detailsLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	detailsLbl.Text = "BELOHNUNG PRO REBIRTH:\n• +35% permanenter Cash-Multiplikator\n• +2 Skill-Punkte für den Skill-Tree\n• Wachsende Mini-Titan-Statue auf deinem Dock + Rang-Tag + Cutter-Aura!\n\nBEHALTEN: Gadgets, Dock-Defenses, Gamepasses, Index, Sockel-Kerne & Skills.\nZURÜCKGESETZT: Cash ($0) & Basis-Upgrades (Stufe 1)."
	detailsLbl.Parent = rebirthCard
	UiTheme.stylePanel(detailsLbl, UiTheme.COLORS.PURPLE, 8)

	local nextCostLbl = Instance.new("TextLabel")
	nextCostLbl.Size = UDim2.new(1, -24, 0, 30)
	nextCostLbl.Position = UDim2.fromOffset(12, 248)
	nextCostLbl.BackgroundTransparency = 1
	nextCostLbl.Font = Enum.Font.GothamBlack
	nextCostLbl.TextSize = 16
	nextCostLbl.TextColor3 = UiTheme.COLORS.GREEN
	nextCostLbl.Text = "Nächster Rebirth: $5,000"
	nextCostLbl.Parent = rebirthCard

	local rebirthBtn = Instance.new("TextButton")
	rebirthBtn.Size = UDim2.fromOffset(290, 48)
	rebirthBtn.Position = UDim2.new(0.5, -145, 1, -68)
	rebirthBtn.BackgroundColor3 = UiTheme.COLORS.PURPLE
	rebirthBtn.Font = Enum.Font.GothamBlack
	rebirthBtn.TextSize = 16
	rebirthBtn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	rebirthBtn.Text = "REBIRTH AUSFÜHREN"
	rebirthBtn.Parent = rebirthCard
	UiTheme.stylePanel(rebirthBtn, Color3.fromRGB(255, 215, 70), 10)
	UiTheme.addButtonJuice(rebirthBtn)

	rebirthBtn.MouseButton1Click:Connect(function()
		Remotes.get("RequestRebirth"):FireServer()
	end)

	local function updateState(state: Remotes.PlayerStatePayload): ()
		local sp = state.skillPoints or 0
		local rebirths = state.rebirths or 0
		local unlocked = state.unlockedSkills or {}

		spLabel.Text = string.format("Skill-Punkte: %d SP", sp)

		for skillId, w in pairs(nodeWidgets) do
			local isUnlocked = unlocked[skillId] == true
			local prereqMet = w.node.prereq == nil or unlocked[w.node.prereq :: string] == true
			local accent = PATH_COLORS[w.node.path] or UiTheme.COLORS.OCHRE

			if isUnlocked then
				w.btn.Text = "AKTIV ✓"
				w.btn.BackgroundColor3 = Color3.fromRGB(45, 145, 85)
			elseif not prereqMet then
				w.btn.Text = "GESPERRT"
				w.btn.BackgroundColor3 = Color3.fromRGB(55, 58, 66)
			elseif sp >= w.node.cost then
				w.btn.Text = "FREISCHALTEN (1 SP)"
				w.btn.BackgroundColor3 = accent
			else
				w.btn.Text = "ZU WENIG SP"
				w.btn.BackgroundColor3 = Color3.fromRGB(70, 50, 50)
			end
		end

		local rankLabel = if rebirths > 0 then SkillTreeConfig.getRankLabel(rebirths) else "KEINE"
		rankTitle.Text = string.format("AKTUELLE LIZENZ: %s (%d/%d)", rankLabel, rebirths, SkillTreeConfig.MAX_REBIRTH)
		bonusInfo.Text = string.format(
			"Aktueller Rebirth-Multi: %.2fx | Dock Mini-Titan: Stufe %d",
			1 + rebirths * 0.35,
			rebirths
		)

		if rebirths >= SkillTreeConfig.MAX_REBIRTH then
			nextCostLbl.Text = "MAXIMALE LIZENZ X ERREICHT!"
			rebirthBtn.Text = "MAXIMAL-RANG"
			rebirthBtn.BackgroundColor3 = Color3.fromRGB(60, 65, 75)
		else
			local cost = SkillTreeConfig.getRebirthCost(rebirths)
			nextCostLbl.Text = string.format("Nächster Rebirth: $%d Cash", cost)
			if state.cash >= cost then
				rebirthBtn.Text = string.format("REBIRTH AUSFÜHREN ($%d)", cost)
				rebirthBtn.BackgroundColor3 = UiTheme.COLORS.PURPLE
			else
				rebirthBtn.Text = string.format("NOCH $%d NÖTIG", cost - state.cash)
				rebirthBtn.BackgroundColor3 = Color3.fromRGB(70, 55, 75)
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
