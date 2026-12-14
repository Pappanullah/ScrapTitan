--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local FastTravelModal = {}

local _localPlayer = Players.LocalPlayer

type DestinationDef = {
	id: string,
	title: string,
	badge: string,
	hazard: string,
	accent: Color3,
	unlockRebirths: number,
}

local DESTINATIONS: { DestinationDef } = {
	{
		id = "SalvageCitadel",
		title = "SCHROTTSTADT",
		badge = "HUB",
		hazard = "SICHERE BASIS // DOCKS & MARKT",
		accent = UiTheme.COLORS.ACCENT_CYAN,
		unlockRebirths = 0,
	},
	{
		id = "DeepPit",
		title = "TITAN-GRUBE",
		badge = "ARENA",
		hazard = "HIER KÄMPFST DU GEGEN DEN TITAN",
		accent = UiTheme.COLORS.ACCENT_GOLD,
		unlockRebirths = 0,
	},
	{
		id = "RustCanyon",
		title = "ROST-SCHLUCHT",
		badge = "1.2x",
		hazard = "ROST-SCHLUCHT & SCHROTT-STURZ",
		accent = UiTheme.COLORS.ACCENT_AMBER,
		unlockRebirths = 0,
	},
	{
		id = "MoltenFoundry",
		title = "GLUT-GIESSEREI",
		badge = "1.8x",
		hazard = "SCHMELZTIEGEL & GLUTHITZE",
		accent = Color3.fromRGB(255, 110, 48),
		unlockRebirths = 1,
	},
	{
		id = "ReactorCore",
		title = "REAKTOR",
		badge = "2.5x",
		hazard = "HOCHSPANNUNG & PLASMA-BOGEN",
		accent = Color3.fromRGB(64, 224, 255),
		unlockRebirths = 2,
	},
	{
		id = "AbyssalGraveyard",
		title = "TITAN-FRIEDHOF",
		badge = "3.5x",
		hazard = "ABGRUND & SCHWARZE LÖCHER",
		accent = UiTheme.COLORS.ACCENT_MAGENTA,
		unlockRebirths = 3,
	},
}

local function _getFastTravelRemote(): RemoteEvent?
	local remotesTbl = Remotes :: any
	if type(remotesTbl.getEvent) == "function" then
		local ok, remote = pcall(remotesTbl.getEvent, "RequestFastTravel")
		if ok and remote and remote:IsA("RemoteEvent") then
			return remote
		end
	end
	if type(remotesTbl.get) == "function" then
		local ok, remote = pcall(remotesTbl.get, "RequestFastTravel")
		if ok and remote and remote:IsA("RemoteEvent") then
			return remote
		end
	end
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	if folder then
		local found = folder:FindFirstChild("RequestFastTravel")
		if found and found:IsA("RemoteEvent") then
			return found
		end
	end
	return nil
end

local function _isDestinationUnlocked(dest: DestinationDef): boolean
	if Workspace:GetAttribute("UnlockAllZonesForTest") == true then
		return true
	end
	if dest.unlockRebirths <= 0 then
		return true
	end
	local rebirthsAttr = _localPlayer:GetAttribute("Rebirths")
	local rebirths = if type(rebirthsAttr) == "number" then rebirthsAttr else 0
	return rebirths >= dest.unlockRebirths
end

function FastTravelModal.create(parent: Instance)
	local trove = Trove.new()

	local shell = UiTheme.createModalShell(
		parent,
		"⚡ SCHNELLREISE",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(760, UiTheme.phoneSize(422, 360))
	)
	local body = shell.body

	local infoStrip = Instance.new("Frame")
	infoStrip.Name = "InfoStrip"
	infoStrip.Size = UDim2.new(1, 0, 0, 28)
	infoStrip.Position = UDim2.fromOffset(0, 0)
	infoStrip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	infoStrip.BackgroundTransparency = 0.14
	infoStrip.ZIndex = 33
	infoStrip.Parent = body
	Instance.new("UICorner", infoStrip).CornerRadius = UiTheme.RADII.SM

	local infoStroke = Instance.new("UIStroke")
	infoStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	infoStroke.Thickness = UiTheme.STROKES.HAIRLINE
	infoStroke.Transparency = 0.35
	infoStroke.Parent = infoStrip

	local infoLabel = Instance.new("TextLabel")
	infoLabel.Name = "InfoLabel"
	infoLabel.Size = UDim2.new(1, -16, 1, 0)
	infoLabel.Position = UDim2.fromOffset(8, 0)
	infoLabel.BackgroundTransparency = 1
	infoLabel.Font = Enum.Font.GothamBold
	infoLabel.TextSize = 11
	infoLabel.TextXAlignment = Enum.TextXAlignment.Left
	infoLabel.TextColor3 = UiTheme.COLORS.TEXT_DIM
	infoLabel.Text = "◆ WÄHLE EIN ZIEL"
	infoLabel.TextTruncate = Enum.TextTruncate.AtEnd
	infoLabel.ZIndex = 34
	infoLabel.Parent = infoStrip

	local gridFrame = Instance.new("ScrollingFrame")
	gridFrame.BorderSizePixel = 0
	gridFrame.ScrollBarThickness = 8
	gridFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	gridFrame.CanvasSize = UDim2.fromScale(0, 0)
	gridFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	gridFrame.Name = "DestinationsGrid"
	gridFrame.Size = UDim2.new(1, 0, 1, -36)
	gridFrame.Position = UDim2.fromOffset(0, 36)
	gridFrame.BackgroundTransparency = 1
	gridFrame.ZIndex = 33
	gridFrame.Parent = body

	local gridLayout = Instance.new("UIGridLayout")
	local cardH = UiTheme.phoneSize(154, 176)
	local travelH = UiTheme.phoneSize(34, 58)
	gridLayout.CellSize = UDim2.fromOffset(238, cardH)
	gridLayout.CellPadding = UDim2.fromOffset(10, 10)
	gridLayout.FillDirection = Enum.FillDirection.Horizontal
	gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	gridLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	gridLayout.Parent = gridFrame

	type CardEntry = {
		dest: DestinationDef,
		statusLabel: TextLabel,
		travelBtn: TextButton,
		stroke: UIStroke?,
	}
	local cardEntries: { CardEntry } = {}

	for idx, dest in ipairs(DESTINATIONS) do
		local card = UiTheme.createRarityCard(
			gridFrame,
			"ZoneCard_" .. dest.id,
			dest.accent,
			UDim2.fromOffset(238, cardH)
		)
		card.LayoutOrder = idx
		card.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		card.BackgroundTransparency = 0.04
		card.ZIndex = 34

		local cardPad = Instance.new("UIPadding")
		cardPad.PaddingLeft = UDim.new(0, 10)
		cardPad.PaddingRight = UDim.new(0, 10)
		cardPad.PaddingTop = UDim.new(0, 8)
		cardPad.PaddingBottom = UDim.new(0, 8)
		cardPad.Parent = card

		local badge = Instance.new("TextLabel")
		badge.Name = "MultiplierBadge"
		badge.Size = UDim2.fromOffset(62, 22)
		badge.Position = UDim2.new(1, -62, 0, 0)
		badge.BackgroundColor3 = UiTheme.COLORS.BG_VOID
		badge.BackgroundTransparency = 0.08
		badge.Font = Enum.Font.GothamBlack
		badge.TextSize = 11
		badge.TextColor3 = dest.accent
		badge.Text = dest.badge
		badge.TextTruncate = Enum.TextTruncate.AtEnd
		badge.ZIndex = 36
		badge.Parent = card
		Instance.new("UICorner", badge).CornerRadius = UiTheme.RADII.SM

		local badgeStroke = Instance.new("UIStroke")
		badgeStroke.Color = dest.accent
		badgeStroke.Thickness = UiTheme.STROKES.HAIRLINE
		badgeStroke.Transparency = 0.25
		badgeStroke.Parent = badge

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "DestTitle"
		titleLbl.Size = UDim2.new(1, -68, 0, 22)
		titleLbl.Position = UDim2.fromOffset(0, 0)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 13
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		titleLbl.Text = dest.title
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.ZIndex = 35
		titleLbl.Parent = card

		local hazardLbl = Instance.new("TextLabel")
		hazardLbl.Name = "HazardLabel"
		hazardLbl.Size = UDim2.new(1, 0, 0, 34)
		hazardLbl.Position = UDim2.fromOffset(0, 28)
		hazardLbl.BackgroundTransparency = 1
		hazardLbl.Font = Enum.Font.GothamBold
		hazardLbl.TextSize = 11
		hazardLbl.TextXAlignment = Enum.TextXAlignment.Left
		hazardLbl.TextYAlignment = Enum.TextYAlignment.Top
		hazardLbl.TextWrapped = true
		hazardLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
		hazardLbl.Text = "◆ " .. dest.hazard
		hazardLbl.TextTruncate = Enum.TextTruncate.AtEnd
		hazardLbl.ZIndex = 35
		hazardLbl.Parent = card

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Name = "StatusLabel"
		statusLbl.Size = UDim2.new(1, 0, 0, 18)
		statusLbl.Position = UDim2.fromOffset(0, 68)
		statusLbl.BackgroundTransparency = 1
		statusLbl.Font = Enum.Font.GothamBold
		statusLbl.TextSize = 14
		statusLbl.TextXAlignment = Enum.TextXAlignment.Left
		statusLbl.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
		statusLbl.Text = "✓ BEREIT ZUR REISE"
		statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
		statusLbl.ZIndex = 35
		statusLbl.Parent = card

		local travelBtn = UiTheme.createTacticalButton(
			card,
			"TravelBtn_" .. dest.id,
			"⚡ REISEN",
			dest.accent,
			UiTheme.COLORS.BG_VOID,
			UDim2.new(1, 0, 0, travelH),
			UiTheme.COLORS.TEXT_MAIN
		)
		travelBtn.Position = UDim2.new(0, 0, 1, -travelH)
		travelBtn.TextSize = 13
		travelBtn.ZIndex = 36

		trove:Connect(travelBtn.Activated, function()
			local remote = _getFastTravelRemote()
			if remote then
				remote:FireServer(dest.id)
			end
			shell.setVisible(false)
		end)

		table.insert(cardEntries, {
			dest = dest,
			statusLabel = statusLbl,
			travelBtn = travelBtn,
			stroke = card:FindFirstChildOfClass("UIStroke"),
		})
	end

	local function _refresh(): ()
		local carryingCore = _localPlayer:GetAttribute("CarryingCore") == true
		if carryingCore then
			infoLabel.Text = "◆ KERN WIRD GETRAGEN — SCHNELLREISE VORÜBERGEHEND GESPERRT"
			infoLabel.TextColor3 = UiTheme.COLORS.ACCENT_AMBER
			infoStroke.Color = UiTheme.COLORS.ACCENT_AMBER
		else
			infoLabel.Text = "◆ WÄHLE EIN ZIEL"
			infoLabel.TextColor3 = UiTheme.COLORS.TEXT_DIM
			infoStroke.Color = UiTheme.COLORS.ACCENT_CYAN
		end

		for _, entry in ipairs(cardEntries) do
			local unlocked = _isDestinationUnlocked(entry.dest)
			if carryingCore then
				entry.statusLabel.Text = "■ KERN ERST AM DOCK ABLIEFERN"
				entry.statusLabel.TextColor3 = UiTheme.COLORS.ACCENT_AMBER
				entry.travelBtn.BackgroundColor3 = UiTheme.COLORS.BG_CARD
				entry.travelBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
				entry.travelBtn.Text = "■ GESPERRT"
			elseif unlocked then
				entry.statusLabel.Text = "✓ FREIGESCHALTET"
				entry.statusLabel.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				entry.travelBtn.BackgroundColor3 = entry.dest.accent
				entry.travelBtn.TextColor3 = UiTheme.COLORS.BG_VOID
				entry.travelBtn.Text = "⚡ REISEN"
			else
				entry.statusLabel.Text =
					string.format("■ AB REBIRTH %d", entry.dest.unlockRebirths)
				entry.statusLabel.TextColor3 = UiTheme.COLORS.ACCENT_DANGER
				entry.travelBtn.BackgroundColor3 = UiTheme.COLORS.BG_CARD
				entry.travelBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
				entry.travelBtn.Text = string.format("■ REBIRTH %d", entry.dest.unlockRebirths)
			end
		end
	end

	trove:Connect(Workspace:GetAttributeChangedSignal("UnlockAllZonesForTest"), _refresh)
	trove:Connect(_localPlayer:GetAttributeChangedSignal("CarryingCore"), _refresh)
	trove:Connect(_localPlayer:GetAttributeChangedSignal("Rebirths"), _refresh)
	trove:Connect(shell.backdrop.Destroying, function()
		trove:Destroy()
	end)

	local function open(): ()
		_refresh()
		shell.setVisible(true)
	end

	return {
		shell = shell,
		open = open,
	}
end

return FastTravelModal
