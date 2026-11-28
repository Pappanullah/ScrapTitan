--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local IndexModal = {}

type IndexEntry = {
	key: string,
	name: string,
	category: string,
	color: Color3,
	kind: string,
}

local ENTRIES: { IndexEntry } = {
	{ key = "Mut_Normal", name = "Normal Mutation", category = "Mutation", color = MutationConfig.DEFINITIONS.Normal.color, kind = "Scrap" },
	{ key = "Mut_Verrostet", name = "Verrostet (1.2×)", category = "Mutation", color = MutationConfig.DEFINITIONS.Verrostet.color, kind = "Scrap" },
	{ key = "Mut_Ueberladen", name = "Überladen (1.8×)", category = "Mutation", color = MutationConfig.DEFINITIONS.Ueberladen.color, kind = "Scrap" },
	{ key = "Mut_Radioaktiv", name = "Radioaktiv (2.5×)", category = "Mutation", color = MutationConfig.DEFINITIONS.Radioaktiv.color, kind = "Scrap" },
	{ key = "Mut_Abyssal", name = "Abyssal (4.0×)", category = "Mutation", color = MutationConfig.DEFINITIONS.Abyssal.color, kind = "Core" },
	{ key = "TitanCore_MK1_RostKrake", name = "MK-I Krake Kern", category = "Kern", color = Color3.fromRGB(212, 155, 75), kind = "Core" },
	{ key = "TitanCore_MK2_UhrwerkEngel", name = "MK-II Engel Kern", category = "Kern", color = Color3.fromRGB(245, 200, 65), kind = "Core" },
	{ key = "TitanCore_MK3_AbyssalColossus", name = "MK-III Abyssal Kern", category = "Kern", color = Color3.fromRGB(190, 55, 255), kind = "Core" },
	{ key = "LegArmor_L", name = "Beinpanzerung", category = "Schrott", color = Color3.fromRGB(140, 145, 152), kind = "Scrap" },
	{ key = "KneeCoil_L", name = "Knie-Spule", category = "Schrott", color = Color3.fromRGB(205, 130, 60), kind = "Scrap" },
	{ key = "FuelTank_BL", name = "Treibstofftank", category = "Schrott", color = Color3.fromRGB(185, 85, 55), kind = "Scrap" },
	{ key = "ShoulderPod_L", name = "Schulter-Reaktor", category = "Schrott", color = Color3.fromRGB(215, 160, 50), kind = "Scrap" },
	{ key = "VentModule_T", name = "Kühler-Modul", category = "Schrott", color = Color3.fromRGB(95, 145, 175), kind = "Scrap" },
	{ key = "GoldWing_L", name = "Goldene Schwinge", category = "MK-II", color = Color3.fromRGB(245, 200, 65), kind = "Scrap" },
	{ key = "AbyssalDrum_L", name = "Reaktor-Trommel", category = "MK-III", color = Color3.fromRGB(100, 255, 95), kind = "Scrap" },
	{ key = "Fused_Abyssal", name = "Fusions-Abyssal-Kern", category = "Craft", color = Color3.fromRGB(195, 50, 255), kind = "Core" },
}

function IndexModal.create(parent: Instance)
	local shell = UiTheme.createModalShell(parent, "SAMMELBUCH — INDEX & MEILENSTEINE", UiTheme.COLORS.CYAN, UDim2.fromOffset(720, 470))
	local body = shell.body

	local milestoneLbl = Instance.new("TextLabel")
	milestoneLbl.Size = UDim2.new(1, 0, 0, 28)
	milestoneLbl.BackgroundTransparency = 1
	milestoneLbl.Text = "Entdeckt: 0/16 (0%) | Meilensteine: 25% (+10%) • 50% (+25%) • 100% (+50%)"
	milestoneLbl.TextColor3 = UiTheme.COLORS.CYAN
	milestoneLbl.TextScaled = true
	milestoneLbl.Font = Enum.Font.GothamBold
	milestoneLbl.Parent = body

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, -38)
	scroll.Position = UDim2.fromOffset(0, 34)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.Parent = body

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(162, 118)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.Parent = scroll

	local latestState: Remotes.PlayerStatePayload? = nil

	local function _render(): ()
		for _, child in ipairs(scroll:GetChildren()) do
			if not child:IsA("UIGridLayout") then
				child:Destroy()
			end
		end

		local discovered = if latestState and latestState.discoveredIndex then latestState.discoveredIndex else {}
		local foundCount = 0

		for _, entry in ipairs(ENTRIES) do
			local isFound = discovered[entry.key] == true
			if isFound then
				foundCount += 1
			end

			local card = Instance.new("Frame")
			card.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			card.Parent = scroll
			UiTheme.stylePanel(card, if isFound then entry.color else nil, 10)

			local vp = UiTheme.create3DPreview(
				card,
				if isFound then entry.color else Color3.fromRGB(30, 34, 42),
				entry.kind
			)
			vp.Position = UDim2.new(0.5, -32, 0, 8)

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, -10, 0, 26)
			nameLbl.Position = UDim2.fromOffset(5, 76)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Text = if isFound then entry.name else "???"
			nameLbl.TextColor3 = if isFound then UiTheme.COLORS.TEXT_MAIN else UiTheme.COLORS.TEXT_DIM
			nameLbl.TextScaled = true
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.Parent = card

			local catLbl = Instance.new("TextLabel")
			catLbl.Size = UDim2.new(1, -10, 0, 16)
			catLbl.Position = UDim2.fromOffset(5, 100)
			catLbl.BackgroundTransparency = 1
			catLbl.Text = entry.category
			catLbl.TextColor3 = if isFound then entry.color else UiTheme.COLORS.TEXT_DIM
			catLbl.TextScaled = true
			catLbl.Font = Enum.Font.Gotham
			catLbl.Parent = card
		end

		local pct = math.round((foundCount / #ENTRIES) * 100)
		local bonus = if latestState then latestState.indexBonusPercent else 0
		milestoneLbl.Text = string.format(
			"Entdeckt: %d/%d (%d%%) | Aktiver Index-Bonus: +%d%% Cash (25%%→+10%% • 50%%→+25%% • 100%%→+50%%)",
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
			_render()
		end,
	}
end

return IndexModal
