--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local DroneWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("DroneWindow"))

local DroneFusionModal = {}

local _localPlayer = Players.LocalPlayer

type DroneTierView = {
	tier: number,
	name: string,
	cost: number,
	costLabel: string,
	stats: string,
	accent: Color3,
}

local DRONE_TIERS: { DroneTierView } = {
	{
		tier = 1,
		name = "Scrap Scout",
		cost = 0,
		costLabel = "BASE",
		stats = "+10% Magnet-Radius",
		accent = UiTheme.COLORS.ACCENT_CYAN,
	},
	{
		tier = 2,
		name = "Overclocked Cutter",
		cost = 750,
		costLabel = "$750",
		stats = "+15% Salvage-Speed + Support-Laser-Tick",
		accent = UiTheme.COLORS.ACCENT_AMBER,
	},
	{
		tier = 3,
		name = "Neon Plasma Drone",
		cost = 3500,
		costLabel = "$3.500",
		stats = "+25% Salvage-Speed + +15% Mutation-Luck",
		accent = UiTheme.COLORS.ACCENT_MAGENTA,
	},
	{
		tier = 4,
		name = "Apex Solar Drone",
		cost = 12000,
		costLabel = "$12.000",
		stats = "+40% Salvage-Speed + +25% Mutation-Luck + Gold-Aura",
		accent = UiTheme.COLORS.ACCENT_GOLD,
	},
}

local function _getCurrentTier(): number
	local attr = _localPlayer:GetAttribute("DroneFusionTier")
	if typeof(attr) == "number" and attr >= 1 then
		return math.clamp(math.floor(attr), 1, #DRONE_TIERS)
	end
	return 1
end

local function _getRequestRemote(): RemoteEvent?
	local ok, remote = pcall(Remotes.getEvent, "RequestDroneFusion")
	if ok and remote and remote:IsA("RemoteEvent") then
		return remote
	end
	return nil
end

function DroneFusionModal.create(parent: Instance): { shell: UiTheme.ModalHandle, open: () -> () }
	if FeatureFlags.NEW_HUD then
		return DroneWindow.create(parent) :: any
	end
	local trove = Trove.new()
	local shell = UiTheme.createModalShell(
		parent,
		"◆ DRONE FUSION FORGE",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(680, 428)
	)

	shell.body.AncestryChanged:Connect(function()
		if not shell.body:IsDescendantOf(game) then
			trove:Destroy()
		end
	end)

	local headerBar = Instance.new("Frame")
	headerBar.Name = "DroneSummaryBar"
	headerBar.Size = UDim2.new(1, 0, 0, 42)
	headerBar.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	headerBar.BackgroundTransparency = 0.08
	headerBar.ZIndex = 33
	headerBar.Parent = shell.body
	Instance.new("UICorner", headerBar).CornerRadius = UiTheme.RADII.MD

	local headerStroke = Instance.new("UIStroke")
	headerStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	headerStroke.Thickness = UiTheme.STROKES.HAIRLINE
	headerStroke.Transparency = 0.35
	headerStroke.Parent = headerBar

	local summaryLabel = Instance.new("TextLabel")
	summaryLabel.Name = "SummaryLabel"
	summaryLabel.Size = UDim2.new(1, -24, 1, 0)
	summaryLabel.Position = UDim2.fromOffset(12, 0)
	summaryLabel.BackgroundTransparency = 1
	summaryLabel.Font = Enum.Font.GothamBold
	summaryLabel.TextSize = 13
	summaryLabel.TextXAlignment = Enum.TextXAlignment.Left
	summaryLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	summaryLabel.TextTruncate = Enum.TextTruncate.AtEnd
	summaryLabel.ZIndex = 34
	summaryLabel.Parent = headerBar

	local listFrame = Instance.new("ScrollingFrame")
	listFrame.Name = "TierList"
	listFrame.Size = UDim2.new(1, 0, 1, -52)
	listFrame.Position = UDim2.fromOffset(0, 50)
	listFrame.BackgroundTransparency = 1
	listFrame.BorderSizePixel = 0
	listFrame.ScrollBarThickness = 5
	listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	listFrame.ZIndex = 33
	listFrame.Parent = shell.body

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = listFrame

	type RowHandles = {
		badge: TextLabel,
		actionBtn: TextButton,
	}
	local rowHandles: { [number]: RowHandles } = {}

	for _, def in ipairs(DRONE_TIERS) do
		local card = UiTheme.createRarityCard(
			listFrame,
			string.format("DroneTierCard_%d", def.tier),
			def.accent,
			UDim2.new(1, -6, 0, 68)
		)
		card.LayoutOrder = def.tier

		local tierTitle = Instance.new("TextLabel")
		tierTitle.Name = "TierTitle"
		tierTitle.Size = UDim2.new(1, -300, 0, 24)
		tierTitle.Position = UDim2.fromOffset(14, 10)
		tierTitle.BackgroundTransparency = 1
		tierTitle.Font = Enum.Font.GothamBlack
		tierTitle.TextSize = 15
		tierTitle.TextXAlignment = Enum.TextXAlignment.Left
		tierTitle.TextColor3 = def.accent
		tierTitle.Text = string.format("TIER %d // %s", def.tier, string.upper(def.name))
		tierTitle.TextTruncate = Enum.TextTruncate.AtEnd
		tierTitle.ZIndex = 35
		tierTitle.Parent = card

		local statsLabel = Instance.new("TextLabel")
		statsLabel.Name = "StatsLabel"
		statsLabel.Size = UDim2.new(1, -300, 0, 20)
		statsLabel.Position = UDim2.fromOffset(14, 36)
		statsLabel.BackgroundTransparency = 1
		statsLabel.Font = Enum.Font.GothamMedium
		statsLabel.TextSize = 12
		statsLabel.TextXAlignment = Enum.TextXAlignment.Left
		statsLabel.TextColor3 = UiTheme.COLORS.TEXT_DIM
		statsLabel.Text = def.stats
		statsLabel.TextTruncate = Enum.TextTruncate.AtEnd
		statsLabel.ZIndex = 35
		statsLabel.Parent = card

		local badge = Instance.new("TextLabel")
		badge.Name = "TierBadge"
		badge.Size = UDim2.fromOffset(118, 26)
		badge.Position = UDim2.new(1, -280, 0.5, -13)
		badge.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
		badge.Font = Enum.Font.GothamBlack
		badge.TextSize = 11
		badge.TextColor3 = def.accent
		badge.TextTruncate = Enum.TextTruncate.AtEnd
		badge.ZIndex = 35
		badge.Parent = card
		Instance.new("UICorner", badge).CornerRadius = UiTheme.RADII.SM

		local actionBtn = Instance.new("TextButton")
		actionBtn.Name = "FusionActionBtn"
		actionBtn.Size = UDim2.fromOffset(148, 38)
		actionBtn.Position = UDim2.new(1, -156, 0.5, -19)
		actionBtn.AutoButtonColor = false
		actionBtn.Font = Enum.Font.GothamBlack
		actionBtn.TextSize = 12
		actionBtn.TextTruncate = Enum.TextTruncate.AtEnd
		actionBtn.ZIndex = 35
		actionBtn.Parent = card
		Instance.new("UICorner", actionBtn).CornerRadius = UiTheme.RADII.MD
		UiTheme.addButtonJuice(actionBtn)

		actionBtn.Activated:Connect(function()
			local current = _getCurrentTier()
			if def.tier ~= current + 1 then
				return
			end
			local remote = _getRequestRemote()
			if remote then
				remote:FireServer()
			end
		end)

		rowHandles[def.tier] = {
			badge = badge,
			actionBtn = actionBtn,
		}
	end

	local function _refresh(): ()
		local currentTier = _getCurrentTier()
		local currentDef = DRONE_TIERS[currentTier]
		summaryLabel.Text = string.format(
			"★ AKTUELLE DROHNE: TIER %d (%s)  |  %s",
			currentTier,
			currentDef.name,
			currentDef.stats
		)

		for _, def in ipairs(DRONE_TIERS) do
			local handles = rowHandles[def.tier]
			if not handles then
				continue
			end
			if def.tier == currentTier then
				handles.badge.Text = "★ AKTIV"
				handles.badge.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
				handles.actionBtn.Text = "✓ AKTIV"
				handles.actionBtn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
				handles.actionBtn.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
				handles.actionBtn.Active = false
			elseif def.tier < currentTier then
				handles.badge.Text = "✓ ERREICHT"
				handles.badge.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				handles.actionBtn.Text = "✓ FREI"
				handles.actionBtn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
				handles.actionBtn.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				handles.actionBtn.Active = false
			elseif def.tier == currentTier + 1 then
				handles.badge.Text = def.costLabel
				handles.badge.TextColor3 = def.accent
				handles.actionBtn.Text = string.format("⚡ FUSIONIEREN (%s)", def.costLabel)
				handles.actionBtn.BackgroundColor3 = def.accent
				handles.actionBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				handles.actionBtn.Active = true
			else
				handles.badge.Text = def.costLabel
				handles.badge.TextColor3 = UiTheme.COLORS.TEXT_DIM
				handles.actionBtn.Text = "■ GESPERRT"
				handles.actionBtn.BackgroundColor3 = UiTheme.COLORS.BG_DARK
				handles.actionBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
				handles.actionBtn.Active = false
			end
		end
	end

	trove:Connect(_localPlayer:GetAttributeChangedSignal("DroneFusionTier"), _refresh)

	local okFx, fxRemote = pcall(Remotes.getEvent, "DroneFusionFx")
	if okFx and fxRemote and fxRemote:IsA("RemoteEvent") then
		trove:Connect(fxRemote.OnClientEvent, function(payload: any)
			if type(payload) == "table" and payload.player == _localPlayer then
				_refresh()
			end
		end)
	end

	local function open(): ()
		_refresh()
		shell.setVisible(true)
	end

	_refresh()
	return {
		shell = shell,
		open = open,
	}
end

return DroneFusionModal
