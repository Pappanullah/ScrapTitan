--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local IndexWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("IndexWindow"))

local IndexModal = {}

type IndexEntry = {
	key: string,
	name: string,
	category: string,
	color: Color3,
	kind: string,
}

local ENTRIES: { IndexEntry } = {
	{
		key = "Mut_Normal",
		name = "Normal · 1× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Normal.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Verrostet",
		name = "Rost · 1,2× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Verrostet.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Ueberladen",
		name = "Strom · 1,8× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Ueberladen.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Radioaktiv",
		name = "Gift · 2,5× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Radioaktiv.color,
		kind = "Scrap",
	},
	{
		key = "Mut_Abyssal",
		name = "Tiefsee · 4× Geld",
		category = "Mutation",
		color = MutationConfig.DEFINITIONS.Abyssal.color,
		kind = "Core",
	},
	{
		key = "TitanCore_MK1_RostKrake",
		name = "MK-I Krake Kern",
		category = "Kern",
		color = Color3.fromRGB(212, 155, 75),
		kind = "Core",
	},
	{
		key = "TitanCore_MK2_UhrwerkEngel",
		name = "MK-II Engel Kern",
		category = "Kern",
		color = Color3.fromRGB(70, 165, 255),
		kind = "Core",
	},
	{
		key = "TitanCore_MK3_AbyssalColossus",
		name = "MK-III Abyssal Kern",
		category = "Kern",
		color = Color3.fromRGB(92, 214, 64),
		kind = "Core",
	},
	{
		key = "TitanCore_MK4_AbyssalJuggernaut",
		name = "MK-IV ABYSSAL JUGGERNAUT",
		category = "◆ TIER IV",
		color = UiTheme.COLORS.ACCENT_MAGENTA,
		kind = "Core",
	},
	{
		key = "TitanCore_MK5_SolarBehemoth",
		name = "MK-V SOLAR BEHEMOTH",
		category = "★ TIER V",
		color = UiTheme.COLORS.ACCENT_GOLD,
		kind = "Core",
	},
	{
		key = "LegArmor_L",
		name = "Beinpanzerung",
		category = "Schrott",
		color = Color3.fromRGB(140, 145, 152),
		kind = "Scrap",
	},
	{
		key = "KneeCoil_L",
		name = "Knie-Spule",
		category = "Schrott",
		color = Color3.fromRGB(205, 130, 60),
		kind = "Scrap",
	},
	{
		key = "FuelTank_BL",
		name = "Treibstofftank",
		category = "Schrott",
		color = Color3.fromRGB(185, 85, 55),
		kind = "Scrap",
	},
	{
		key = "ShoulderPod_L",
		name = "Schulter-Reaktor",
		category = "Schrott",
		color = Color3.fromRGB(215, 160, 50),
		kind = "Scrap",
	},
	{
		key = "VentModule_T",
		name = "Kühler-Modul",
		category = "Schrott",
		color = Color3.fromRGB(95, 145, 175),
		kind = "Scrap",
	},
	{
		key = "GoldWing_L",
		name = "Goldene Schwinge",
		category = "MK-II",
		color = Color3.fromRGB(70, 165, 255),
		kind = "Scrap",
	},
	{
		key = "AbyssalDrum_L",
		name = "Reaktor-Trommel",
		category = "MK-III",
		color = Color3.fromRGB(100, 255, 95),
		kind = "Scrap",
	},
	{
		key = "Fused_Abyssal",
		name = "Fusions-Abyssal-Kern",
		category = "Craft",
		color = Color3.fromRGB(195, 50, 255),
		kind = "Core",
	},
}

-- Die Teile der Rost-Krake (erster Titan jedes Spielers) stehen vorn bei den Schrott-Teilen
do
	local at = #ENTRIES + 1
	for index, entry in ENTRIES do
		if entry.key == "LegArmor_L" then
			at = index
			break
		end
	end
	for offset, group in TitanConfig.TITAN_CLASSES.MK1_RostKrake.breakGroups do
		table.insert(ENTRIES, at + offset - 1, {
			key = group.id,
			name = group.name,
			category = "Schrott",
			color = group.color,
			kind = "Scrap",
		})
	end
end

function IndexModal.create(parent: Instance)
	if FeatureFlags.NEW_HUD then
		return IndexWindow.create(parent, ENTRIES) :: any
	end
	local shell = UiTheme.createModalShell(
		parent,
		"SAMMELBUCH — INDEX & MEILENSTEINE",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(740, 424)
	)
	local body = shell.body

	local milestoneBar = Instance.new("Frame")
	milestoneBar.Name = "MilestoneBar"
	milestoneBar.Size = UDim2.new(1, 0, 0, 32)
	milestoneBar.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	milestoneBar.BackgroundTransparency = 0.2
	milestoneBar.ClipsDescendants = true
	milestoneBar.ZIndex = 33
	milestoneBar.Parent = body
	Instance.new("UICorner", milestoneBar).CornerRadius = UiTheme.RADII.MD

	local milestoneFill = Instance.new("Frame")
	milestoneFill.Name = "MilestoneFill"
	milestoneFill.Size = UDim2.fromScale(0, 1)
	milestoneFill.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	milestoneFill.BackgroundTransparency = 0.78
	milestoneFill.BorderSizePixel = 0
	milestoneFill.ZIndex = 33
	milestoneFill.Parent = milestoneBar
	Instance.new("UICorner", milestoneFill).CornerRadius = UiTheme.RADII.MD

	local barStroke = Instance.new("UIStroke")
	barStroke.Color = UiTheme.COLORS.BG_ELEVATED
	barStroke.Thickness = UiTheme.STROKES.HAIRLINE
	barStroke.Parent = milestoneBar

	local milestoneLbl = Instance.new("TextLabel")
	milestoneLbl.Size = UDim2.new(1, -16, 1, 0)
	milestoneLbl.Position = UDim2.fromOffset(8, 0)
	milestoneLbl.BackgroundTransparency = 1
	milestoneLbl.Text = string.format(
		"◆ INDEX: 0/%d (0%%) | +0%% CASH (25%% -> +10%% | 50%% -> +25%% | 100%% -> +50%%)",
		#ENTRIES
	)
	milestoneLbl.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	milestoneLbl.TextSize = 12
	milestoneLbl.TextTruncate = Enum.TextTruncate.AtEnd
	milestoneLbl.Font = Enum.Font.GothamBlack
	milestoneLbl.ZIndex = 34
	milestoneLbl.Parent = milestoneBar

	local masteryBar = Instance.new("Frame")
	masteryBar.Name = "MutationMasteryBar"
	masteryBar.Size = UDim2.new(1, 0, 0, 26)
	masteryBar.Position = UDim2.fromOffset(0, 36)
	masteryBar.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	masteryBar.BackgroundTransparency = 0.2
	masteryBar.ClipsDescendants = true
	masteryBar.ZIndex = 33
	masteryBar.Parent = body
	Instance.new("UICorner", masteryBar).CornerRadius = UiTheme.RADII.MD

	local masteryFill = Instance.new("Frame")
	masteryFill.Name = "MasteryFill"
	masteryFill.Size = UDim2.fromScale(0, 1)
	masteryFill.BackgroundColor3 = UiTheme.COLORS.ACCENT_MAGENTA
	masteryFill.BackgroundTransparency = 0.75
	masteryFill.BorderSizePixel = 0
	masteryFill.ZIndex = 33
	masteryFill.Parent = masteryBar
	Instance.new("UICorner", masteryFill).CornerRadius = UiTheme.RADII.MD

	local masteryStroke = Instance.new("UIStroke")
	masteryStroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	masteryStroke.Thickness = UiTheme.STROKES.HAIRLINE
	masteryStroke.Parent = masteryBar

	local masteryLbl = Instance.new("TextLabel")
	masteryLbl.Size = UDim2.new(1, -16, 1, 0)
	masteryLbl.Position = UDim2.fromOffset(8, 0)
	masteryLbl.BackgroundTransparency = 1
	masteryLbl.Text = "◆ MUTATION MASTERY: 0 GEBROCHEN (+0% DMG | TOP: —)"
	masteryLbl.TextColor3 = UiTheme.COLORS.ACCENT_MAGENTA
	masteryLbl.TextSize = 12
	masteryLbl.TextTruncate = Enum.TextTruncate.AtEnd
	masteryLbl.Font = Enum.Font.GothamBlack
	masteryLbl.ZIndex = 34
	masteryLbl.Parent = masteryBar

	local function _updateMastery(): ()
		local totalRaw = Workspace:GetAttribute("MutationMasteryTotal")
		local total = if typeof(totalRaw) == "number" then math.floor(totalRaw) else 0
		local bonusRaw = Workspace:GetAttribute("MutationMasteryBonusPct")
		local bonusPct = if typeof(bonusRaw) == "number" then math.floor(bonusRaw) else 0
		local leaderRaw = Workspace:GetAttribute("MutationMasteryLeader")
		local leader = if typeof(leaderRaw) == "string" and leaderRaw ~= ""
			then leaderRaw
			else "—"

		masteryLbl.Text = string.format(
			"◆ MUTATION MASTERY: %d GEBROCHEN (+%d%% DMG | TOP: %s)",
			total,
			bonusPct,
			leader
		)
		masteryLbl.TextColor3 = if bonusPct > 0
			then UiTheme.COLORS.ACCENT_GOLD
			else UiTheme.COLORS.ACCENT_MAGENTA
		masteryFill.Size = UDim2.fromScale(math.clamp(total / 25, 0, 1), 1)
		masteryFill.BackgroundColor3 = if bonusPct > 0
			then UiTheme.COLORS.ACCENT_GOLD
			else UiTheme.COLORS.ACCENT_MAGENTA
	end

	Workspace:GetAttributeChangedSignal("MutationMasteryTotal"):Connect(_updateMastery)
	Workspace:GetAttributeChangedSignal("MutationMasteryBonusPct"):Connect(_updateMastery)
	Workspace:GetAttributeChangedSignal("MutationMasteryLeader"):Connect(_updateMastery)
	_updateMastery()

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "IndexGridScroll"
	scroll.Size = UDim2.new(1, 0, 1, -68)
	scroll.Position = UDim2.fromOffset(0, 68)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_CYAN
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.ZIndex = 33
	scroll.Parent = body

	local scrollPad = Instance.new("UIPadding")
	scrollPad.PaddingRight = UDim.new(0, 8)
	scrollPad.PaddingTop = UDim.new(0, 4)
	scrollPad.PaddingBottom = UDim.new(0, 6)
	scrollPad.Parent = scroll

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(166, 124)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local latestState: Remotes.PlayerStatePayload? = nil

	local function _render(): ()
		for _, child in ipairs(scroll:GetChildren()) do
			if not child:IsA("UIGridLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end

		local discovered = if latestState and latestState.discoveredIndex
			then latestState.discoveredIndex
			else {}
		local foundCount = 0

		for _, entry in ipairs(ENTRIES) do
			local isFound = discovered[entry.key] == true
			if isFound then
				foundCount += 1
			end

			local card = UiTheme.createRarityCard(
				scroll,
				"IndexCard_" .. entry.key,
				if isFound then entry.color else UiTheme.COLORS.BG_ELEVATED,
				UDim2.fromOffset(166, 124)
			)
			card.ClipsDescendants = true
			card.BackgroundColor3 = if isFound
				then UiTheme.COLORS.BG_CARD
				else UiTheme.COLORS.BG_GLASS

			local vp = UiTheme.create3DPreview(
				card,
				if isFound then entry.color else UiTheme.COLORS.BG_ELEVATED,
				entry.kind
			)
			vp.Position = UDim2.new(0.5, -32, 0, 8)
			vp.ZIndex = 35

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, -18, 0, 24)
			nameLbl.Position = UDim2.fromOffset(10, 76)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Text = if isFound then entry.name else "???"
			nameLbl.TextColor3 = if isFound
				then UiTheme.COLORS.TEXT_MAIN
				else UiTheme.COLORS.TEXT_DIM
			nameLbl.TextSize = 13
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.Font = Enum.Font.GothamBlack
			nameLbl.ZIndex = 35
			nameLbl.Parent = card

			local catLbl = Instance.new("TextLabel")
			catLbl.Size = UDim2.new(1, -18, 0, 18)
			catLbl.Position = UDim2.fromOffset(10, 100)
			catLbl.BackgroundTransparency = 1
			catLbl.Text = entry.category
			catLbl.TextColor3 = if isFound then entry.color else UiTheme.COLORS.TEXT_DIM
			catLbl.TextSize = 11
			catLbl.TextTruncate = Enum.TextTruncate.AtEnd
			catLbl.Font = Enum.Font.GothamBold
			catLbl.ZIndex = 35
			catLbl.Parent = card
		end

		local pct = math.round((foundCount / #ENTRIES) * 100)
		local bonus = if latestState then latestState.indexBonusPercent else 0
		milestoneFill.Size = UDim2.fromScale(math.clamp(foundCount / #ENTRIES, 0, 1), 1)
		milestoneLbl.Text = string.format(
			"◆ INDEX: %d/%d (%d%%) | +%d%% CASH (25%% -> +10%% | 50%% -> +25%% | 100%% -> +50%%)",
			foundCount,
			#ENTRIES,
			pct,
			bonus
		)
	end

	return {
		shell = shell,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latestState = state
			if shell.isVisible() then
				_render()
			end
		end,
		open = function(): ()
			shell.setVisible(true)
			_updateMastery()
			_render()
		end,
	}
end

return IndexModal
