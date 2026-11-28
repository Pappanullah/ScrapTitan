--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local DebugHud = {}

type UpgradeRowRefs = {
	infoLabel: TextLabel,
	buyButton: TextButton,
}

local _localPlayer = Players.LocalPlayer
local _onCutHoldChanged: ((boolean) -> ())? = nil
local _onSnatchPressed: (() -> ())? = nil
local _onBoostPressed: (() -> ())? = nil
local _onGadgetPressed: ((GadgetConfig.GadgetId) -> ())? = nil

function DebugHud.init(
	onCutHoldChanged: (boolean) -> (),
	onSnatchPressed: (() -> ())?,
	onBoostPressed: (() -> ())?,
	onGadgetPressed: ((GadgetConfig.GadgetId) -> ())?
): ()
	_onCutHoldChanged = onCutHoldChanged
	_onSnatchPressed = onSnatchPressed
	_onBoostPressed = onBoostPressed
	_onGadgetPressed = onGadgetPressed

	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("ScrapTitanDebugHud")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ScrapTitanDebugHud"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = false
	screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screenGui.Parent = playerGui

	-- Dynamisches UIScale für Mobile / Tablet / Desktop
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = screenGui
	local function _updateScale(): ()
		local cam = workspace.CurrentCamera
		local width = if cam then cam.ViewportSize.X else 1280
		uiScale.Scale = if width < 820 then 0.76 elseif width < 1100 then 0.88 else 1.0
	end
	_updateScale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(_updateScale)
	end

	-- 1. Top Center: Titan Stabilitätsbalken
	local titanFrame = Instance.new("Frame")
	titanFrame.Name = "TitanStatus"
	titanFrame.Size = UDim2.fromOffset(380, 46)
	titanFrame.Position = UDim2.new(0.5, -190, 0, 12)
	titanFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	titanFrame.BackgroundTransparency = 0.2
	titanFrame.Parent = screenGui

	local titanCorner = Instance.new("UICorner")
	titanCorner.CornerRadius = UDim.new(0, 8)
	titanCorner.Parent = titanFrame

	local titanLabel = Instance.new("TextLabel")
	titanLabel.Size = UDim2.new(1, -16, 0.55, 0)
	titanLabel.Position = UDim2.fromOffset(8, 2)
	titanLabel.BackgroundTransparency = 1
	titanLabel.Text = "ROST-KOLOSS MK-I — 100%"
	titanLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
	titanLabel.TextScaled = true
	titanLabel.Font = Enum.Font.GothamBold
	titanLabel.Parent = titanFrame

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -16, 0.28, 0)
	barBg.Position = UDim2.new(0, 8, 0.62, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(45, 48, 56)
	barBg.BorderSizePixel = 0
	barBg.Parent = titanFrame

	local titanBarFill = Instance.new("Frame")
	titanBarFill.Size = UDim2.fromScale(1, 1)
	titanBarFill.BackgroundColor3 = Color3.fromRGB(255, 165, 55)
	titanBarFill.BorderSizePixel = 0
	titanBarFill.Parent = barBg

	-- 1b. Core-Alarm Banner unter TitanStatus
	local alarmBanner = Instance.new("TextLabel")
	alarmBanner.Name = "CoreAlarmBanner"
	alarmBanner.Size = UDim2.fromOffset(380, 24)
	alarmBanner.Position = UDim2.new(0.5, -190, 0, 62)
	alarmBanner.BackgroundColor3 = Color3.fromRGB(165, 25, 25)
	alarmBanner.BackgroundTransparency = 0.15
	alarmBanner.Text = "CORE ALARM AKTIV — WÄCHTER & KLAU-CHAOS!"
	alarmBanner.TextColor3 = Color3.fromRGB(255, 235, 235)
	alarmBanner.TextScaled = true
	alarmBanner.Font = Enum.Font.GothamBold
	alarmBanner.Visible = false
	alarmBanner.Parent = screenGui

	local alarmCorner = Instance.new("UICorner")
	alarmCorner.CornerRadius = UDim.new(0, 6)
	alarmCorner.Parent = alarmBanner

	-- 2. Top Left: Cash, Gewicht, Dock, Drop-Button, Schild-Toggle, Friend-Invite
	local statsFrame = Instance.new("Frame")
	statsFrame.Name = "StatsCard"
	statsFrame.Size = UDim2.fromOffset(235, 220)
	statsFrame.Position = UDim2.fromOffset(14, 14)
	statsFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	statsFrame.BackgroundTransparency = 0.2
	statsFrame.Parent = screenGui

	local statsCorner = Instance.new("UICorner")
	statsCorner.CornerRadius = UDim.new(0, 8)
	statsCorner.Parent = statsFrame

	local cashLabel = Instance.new("TextLabel")
	cashLabel.Size = UDim2.new(1, -16, 0, 28)
	cashLabel.Position = UDim2.fromOffset(8, 8)
	cashLabel.BackgroundTransparency = 1
	cashLabel.TextXAlignment = Enum.TextXAlignment.Left
	cashLabel.Text = "Cash: $0 (+$0/s)"
	cashLabel.TextColor3 = Color3.fromRGB(110, 255, 145)
	cashLabel.TextScaled = true
	cashLabel.Font = Enum.Font.GothamBold
	cashLabel.Parent = statsFrame

	local weightLabel = Instance.new("TextLabel")
	weightLabel.Size = UDim2.new(1, -16, 0, 22)
	weightLabel.Position = UDim2.fromOffset(8, 40)
	weightLabel.BackgroundTransparency = 1
	weightLabel.TextXAlignment = Enum.TextXAlignment.Left
	weightLabel.Text = "Gewicht: 0 / 30 kg"
	weightLabel.TextColor3 = Color3.fromRGB(220, 225, 235)
	weightLabel.TextScaled = true
	weightLabel.Font = Enum.Font.Gotham
	weightLabel.Parent = statsFrame

	local dockLabel = Instance.new("TextLabel")
	dockLabel.Size = UDim2.new(1, -16, 0, 20)
	dockLabel.Position = UDim2.fromOffset(8, 64)
	dockLabel.BackgroundTransparency = 1
	dockLabel.TextXAlignment = Enum.TextXAlignment.Left
	dockLabel.Text = "Dock: #-"
	dockLabel.TextColor3 = Color3.fromRGB(130, 210, 255)
	dockLabel.TextScaled = true
	dockLabel.Font = Enum.Font.Gotham
	dockLabel.Parent = statsFrame

	local itemsLabel = Instance.new("TextLabel")
	itemsLabel.Size = UDim2.new(1, -16, 0, 20)
	itemsLabel.Position = UDim2.fromOffset(8, 86)
	itemsLabel.BackgroundTransparency = 1
	itemsLabel.TextXAlignment = Enum.TextXAlignment.Left
	itemsLabel.Text = "Beute: 0 Teile"
	itemsLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
	itemsLabel.TextScaled = true
	itemsLabel.Font = Enum.Font.Gotham
	itemsLabel.Parent = statsFrame

	local dropButton = Instance.new("TextButton")
	dropButton.Size = UDim2.new(1, -16, 0, 28)
	dropButton.Position = UDim2.fromOffset(8, 112)
	dropButton.BackgroundColor3 = Color3.fromRGB(170, 75, 65)
	dropButton.Text = "Letztes Teil ablegen"
	dropButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	dropButton.TextScaled = true
	dropButton.Font = Enum.Font.GothamBold
	dropButton.Parent = statsFrame

	local dropCorner = Instance.new("UICorner")
	dropCorner.CornerRadius = UDim.new(0, 6)
	dropCorner.Parent = dropButton

	dropButton.Activated:Connect(function()
		Remotes.get("DropScrap"):FireServer()
	end)

	local shieldButton = Instance.new("TextButton")
	shieldButton.Name = "ShieldToggleButton"
	shieldButton.Size = UDim2.new(1, -16, 0, 28)
	shieldButton.Position = UDim2.fromOffset(8, 146)
	shieldButton.BackgroundColor3 = Color3.fromRGB(45, 135, 175)
	shieldButton.Text = "Schild: AN (1×)"
	shieldButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	shieldButton.TextScaled = true
	shieldButton.Font = Enum.Font.GothamBold
	shieldButton.Parent = statsFrame

	local shieldCorner = Instance.new("UICorner")
	shieldCorner.CornerRadius = UDim.new(0, 6)
	shieldCorner.Parent = shieldButton

	shieldButton.Activated:Connect(function()
		Remotes.get("ToggleDockShield"):FireServer()
	end)

	local inviteButton = Instance.new("TextButton")
	inviteButton.Name = "FriendInviteButton"
	inviteButton.Size = UDim2.new(1, -16, 0, 28)
	inviteButton.Position = UDim2.fromOffset(8, 182)
	inviteButton.BackgroundColor3 = Color3.fromRGB(60, 125, 200)
	inviteButton.Text = "Freunde: +0% [Einladen]"
	inviteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	inviteButton.TextScaled = true
	inviteButton.Font = Enum.Font.GothamBold
	inviteButton.Parent = statsFrame

	local inviteCorner = Instance.new("UICorner")
	inviteCorner.CornerRadius = UDim.new(0, 6)
	inviteCorner.Parent = inviteButton

	inviteButton.Activated:Connect(function()
		pcall(function()
			SocialService:PromptGameInvite(_localPlayer)
		end)
	end)

	-- 2b. Bottom Left: Crate-Spin (mit Odds & Pity) + Promo-Code
	local crateFrame = Instance.new("Frame")
	crateFrame.Name = "CrateCodePanel"
	crateFrame.Size = UDim2.fromOffset(250, 96)
	crateFrame.Position = UDim2.new(0, 14, 1, -110)
	crateFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	crateFrame.BackgroundTransparency = 0.2
	crateFrame.Parent = screenGui

	local crateCorner = Instance.new("UICorner")
	crateCorner.CornerRadius = UDim.new(0, 8)
	crateCorner.Parent = crateFrame

	local oddsLabel = Instance.new("TextLabel")
	oddsLabel.Size = UDim2.new(1, -12, 0, 18)
	oddsLabel.Position = UDim2.fromOffset(6, 4)
	oddsLabel.BackgroundTransparency = 1
	oddsLabel.Text = "Odds: 65% C | 25% R | 8% E | 2% M"
	oddsLabel.TextColor3 = Color3.fromRGB(185, 200, 220)
	oddsLabel.TextScaled = true
	oddsLabel.Font = Enum.Font.Gotham
	oddsLabel.Parent = crateFrame

	local spinCashButton = Instance.new("TextButton")
	spinCashButton.Size = UDim2.new(1, -12, 0, 32)
	spinCashButton.Position = UDim2.fromOffset(6, 24)
	spinCashButton.BackgroundColor3 = Color3.fromRGB(130, 80, 195)
	spinCashButton.Text = string.format("Spin $%d [E:0/10 M:0/40]", Monetization.CRATE_CONFIG.CASH_SPIN_COST)
	spinCashButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	spinCashButton.TextScaled = true
	spinCashButton.Font = Enum.Font.GothamBold
	spinCashButton.Parent = crateFrame

	local spinCorner = Instance.new("UICorner")
	spinCorner.CornerRadius = UDim.new(0, 6)
	spinCorner.Parent = spinCashButton

	spinCashButton.Activated:Connect(function()
		Remotes.get("RequestSpin"):FireServer("Cash")
	end)

	local codeBox = Instance.new("TextBox")
	codeBox.Size = UDim2.new(0.68, -8, 0, 28)
	codeBox.Position = UDim2.fromOffset(6, 62)
	codeBox.BackgroundColor3 = Color3.fromRGB(36, 40, 48)
	codeBox.PlaceholderText = "Code (z.B. LAUNCH100)"
	codeBox.Text = ""
	codeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	codeBox.TextScaled = true
	codeBox.Font = Enum.Font.Gotham
	codeBox.Parent = crateFrame

	local codeCorner = Instance.new("UICorner")
	codeCorner.CornerRadius = UDim.new(0, 6)
	codeCorner.Parent = codeBox

	local codeBtn = Instance.new("TextButton")
	codeBtn.Size = UDim2.new(0.32, -6, 0, 28)
	codeBtn.Position = UDim2.new(0.68, 2, 0, 62)
	codeBtn.BackgroundColor3 = Color3.fromRGB(55, 145, 85)
	codeBtn.Text = "OK"
	codeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	codeBtn.TextScaled = true
	codeBtn.Font = Enum.Font.GothamBold
	codeBtn.Parent = crateFrame

	local codeBtnCorner = Instance.new("UICorner")
	codeBtnCorner.CornerRadius = UDim.new(0, 6)
	codeBtnCorner.Parent = codeBtn

	codeBtn.Activated:Connect(function()
		if codeBox.Text ~= "" then
			Remotes.get("RedeemCode"):FireServer(codeBox.Text)
			codeBox.Text = ""
		end
	end)

	-- 3. Right Side: 4 Basis-Upgrades
	local upgradeFrame = Instance.new("Frame")
	upgradeFrame.Name = "UpgradePanel"
	upgradeFrame.Size = UDim2.fromOffset(240, 196)
	upgradeFrame.Position = UDim2.new(1, -254, 0.5, -98)
	upgradeFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	upgradeFrame.BackgroundTransparency = 0.2
	upgradeFrame.Parent = screenGui

	local upgCorner = Instance.new("UICorner")
	upgCorner.CornerRadius = UDim.new(0, 8)
	upgCorner.Parent = upgradeFrame

	local upgTitle = Instance.new("TextLabel")
	upgTitle.Size = UDim2.new(1, -12, 0, 24)
	upgTitle.Position = UDim2.fromOffset(6, 6)
	upgTitle.BackgroundTransparency = 1
	upgTitle.Text = "UPGRADES"
	upgTitle.TextColor3 = Color3.fromRGB(255, 210, 95)
	upgTitle.TextScaled = true
	upgTitle.Font = Enum.Font.GothamBold
	upgTitle.Parent = upgradeFrame

	local upgradeRows: { [Upgrades.UpgradeId]: UpgradeRowRefs } = {}
	for idx, upgradeId in ipairs(Upgrades.UPGRADE_ORDER) do
		local def = Upgrades.DEFINITIONS[upgradeId]
		local yPos = 34 + (idx - 1) * 39

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -12, 0, 34)
		row.Position = UDim2.fromOffset(6, yPos)
		row.BackgroundColor3 = Color3.fromRGB(34, 37, 45)
		row.Parent = upgradeFrame

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 6)
		rowCorner.Parent = row

		local infoLabel = Instance.new("TextLabel")
		infoLabel.Size = UDim2.new(0.58, -6, 1, -4)
		infoLabel.Position = UDim2.fromOffset(6, 2)
		infoLabel.BackgroundTransparency = 1
		infoLabel.TextXAlignment = Enum.TextXAlignment.Left
		infoLabel.Text = string.format("%s Lv.1 (%d %s)", def.displayName, def.values[1], def.unit)
		infoLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
		infoLabel.TextScaled = true
		infoLabel.Font = Enum.Font.Gotham
		infoLabel.Parent = row

		local buyButton = Instance.new("TextButton")
		buyButton.Size = UDim2.new(0.42, -6, 1, -6)
		buyButton.Position = UDim2.new(0.58, 2, 0, 3)
		buyButton.BackgroundColor3 = Color3.fromRGB(55, 145, 85)
		buyButton.Text = string.format("$%d", def.costs[2])
		buyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		buyButton.TextScaled = true
		buyButton.Font = Enum.Font.GothamBold
		buyButton.Parent = row

		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 5)
		btnCorner.Parent = buyButton

		buyButton.Activated:Connect(function()
			Remotes.get("BuyUpgrade"):FireServer(upgradeId)
		end)

		upgradeRows[upgradeId] = {
			infoLabel = infoLabel,
			buyButton = buyButton,
		}
	end

	-- 4. Bottom Right: Mobile/Maus Hold-Button zum Schneiden
	local cutButton = Instance.new("TextButton")
	cutButton.Name = "CutHoldButton"
	cutButton.Size = UDim2.fromOffset(120, 56)
	cutButton.Position = UDim2.new(1, -138, 1, -74)
	cutButton.BackgroundColor3 = Color3.fromRGB(235, 130, 40)
	cutButton.Text = "CUT [E]"
	cutButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	cutButton.TextScaled = true
	cutButton.Font = Enum.Font.GothamBold
	cutButton.Parent = screenGui

	local cutCorner = Instance.new("UICorner")
	cutCorner.CornerRadius = UDim.new(0, 10)
	cutCorner.Parent = cutButton

	cutButton.MouseButton1Down:Connect(function()
		if _onCutHoldChanged then
			_onCutHoldChanged(true)
		end
	end)
	cutButton.MouseButton1Up:Connect(function()
		if _onCutHoldChanged then
			_onCutHoldChanged(false)
		end
	end)
	cutButton.MouseLeave:Connect(function()
		if _onCutHoldChanged then
			_onCutHoldChanged(false)
		end
	end)

	-- 4b. Magnet-Haken Button links neben CUT [E]
	local magnetButton = Instance.new("TextButton")
	magnetButton.Name = "MagnetSnatchButton"
	magnetButton.Size = UDim2.fromOffset(120, 56)
	magnetButton.Position = UDim2.new(1, -268, 1, -74)
	magnetButton.BackgroundColor3 = Color3.fromRGB(40, 165, 215)
	magnetButton.Text = "MAGNET [F]"
	magnetButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	magnetButton.TextScaled = true
	magnetButton.Font = Enum.Font.GothamBold
	magnetButton.Parent = screenGui

	local magnetCorner = Instance.new("UICorner")
	magnetCorner.CornerRadius = UDim.new(0, 10)
	magnetCorner.Parent = magnetButton

	magnetButton.Activated:Connect(function()
		if _onSnatchPressed then
			_onSnatchPressed()
		end
	end)

	-- 4c. Jetpack/Boost Touch-Button über CUT [E]
	local boostButton = Instance.new("TextButton")
	boostButton.Name = "BoostButton"
	boostButton.Size = UDim2.fromOffset(120, 44)
	boostButton.Position = UDim2.new(1, -138, 1, -126)
	boostButton.BackgroundColor3 = Color3.fromRGB(220, 165, 45)
	boostButton.Text = "BOOST [SHIFT]"
	boostButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	boostButton.TextScaled = true
	boostButton.Font = Enum.Font.GothamBold
	boostButton.Parent = screenGui

	local boostCorner = Instance.new("UICorner")
	boostCorner.CornerRadius = UDim.new(0, 10)
	boostCorner.Parent = boostButton

	boostButton.Activated:Connect(function()
		if _onBoostPressed then
			_onBoostPressed()
		end
	end)

	-- 4e. Bottom Center: 5-Slot Gadget Hotbar + Combo-Anzeige
	local hotbarFrame = Instance.new("Frame")
	hotbarFrame.Name = "GadgetHotbar"
	hotbarFrame.Size = UDim2.fromOffset(420, 48)
	hotbarFrame.Position = UDim2.new(0.5, -210, 1, -112)
	hotbarFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	hotbarFrame.BackgroundTransparency = 0.2
	hotbarFrame.Parent = screenGui

	local hbCorner = Instance.new("UICorner")
	hbCorner.CornerRadius = UDim.new(0, 8)
	hbCorner.Parent = hotbarFrame

	local gadgetButtons: { [GadgetConfig.GadgetId]: TextButton } = {}
	for idx, gId in ipairs(GadgetConfig.GADGET_ORDER) do
		local def = GadgetConfig.GADGETS[gId]
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(78, 40)
		btn.Position = UDim2.fromOffset(6 + (idx - 1) * 82, 4)
		btn.BackgroundColor3 = Color3.fromRGB(42, 46, 56)
		btn.Text = string.format("[%s] %s\n$%d", def.hotkey, def.displayName, def.cost)
		btn.TextColor3 = Color3.fromRGB(240, 240, 245)
		btn.TextScaled = true
		btn.Font = Enum.Font.GothamBold
		btn.Parent = hotbarFrame

		local bCorner = Instance.new("UICorner")
		bCorner.CornerRadius = UDim.new(0, 6)
		bCorner.Parent = btn

		btn.Activated:Connect(function()
			if _onGadgetPressed then
				_onGadgetPressed(gId)
			end
		end)
		gadgetButtons[gId] = btn
	end

	-- 4f. Quick-Actions: Dock-Defense, Fusion & Quests links über Crate-Panel
	local quickFrame = Instance.new("Frame")
	quickFrame.Name = "QuickActions"
	quickFrame.Size = UDim2.fromOffset(250, 96)
	quickFrame.Position = UDim2.new(0, 14, 1, -214)
	quickFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	quickFrame.BackgroundTransparency = 0.2
	quickFrame.Parent = screenGui

	local qfCorner = Instance.new("UICorner")
	qfCorner.CornerRadius = UDim.new(0, 8)
	qfCorner.Parent = quickFrame

	local turretBtn = Instance.new("TextButton")
	turretBtn.Size = UDim2.new(0.5, -8, 0, 28)
	turretBtn.Position = UDim2.fromOffset(6, 6)
	turretBtn.BackgroundColor3 = Color3.fromRGB(45, 115, 165)
	turretBtn.Text = "Turret $320"
	turretBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	turretBtn.TextScaled = true
	turretBtn.Font = Enum.Font.GothamBold
	turretBtn.Parent = quickFrame
	Instance.new("UICorner", turretBtn).CornerRadius = UDim.new(0, 5)
	turretBtn.Activated:Connect(function()
		Remotes.get("BuyDockDefense"):FireServer("StunTurret")
	end)

	local vaultBtn = Instance.new("TextButton")
	vaultBtn.Size = UDim2.new(0.5, -8, 0, 28)
	vaultBtn.Position = UDim2.new(0.5, 2, 0, 6)
	vaultBtn.BackgroundColor3 = Color3.fromRGB(165, 130, 45)
	vaultBtn.Text = "Tresor $450"
	vaultBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	vaultBtn.TextScaled = true
	vaultBtn.Font = Enum.Font.GothamBold
	vaultBtn.Parent = quickFrame
	Instance.new("UICorner", vaultBtn).CornerRadius = UDim.new(0, 5)
	vaultBtn.Activated:Connect(function()
		Remotes.get("BuyDockDefense"):FireServer("VaultSocket")
	end)

	local fuseBtn = Instance.new("TextButton")
	fuseBtn.Size = UDim2.new(0.5, -8, 0, 26)
	fuseBtn.Position = UDim2.fromOffset(6, 38)
	fuseBtn.BackgroundColor3 = Color3.fromRGB(145, 55, 195)
	fuseBtn.Text = "3× Fusion"
	fuseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	fuseBtn.TextScaled = true
	fuseBtn.Font = Enum.Font.GothamBold
	fuseBtn.Parent = quickFrame
	Instance.new("UICorner", fuseBtn).CornerRadius = UDim.new(0, 5)
	fuseBtn.Activated:Connect(function()
		Remotes.get("FuseCores"):FireServer("Fuse3")
	end)

	local rerollBtn = Instance.new("TextButton")
	rerollBtn.Size = UDim2.new(0.5, -8, 0, 26)
	rerollBtn.Position = UDim2.new(0.5, 2, 0, 38)
	rerollBtn.BackgroundColor3 = Color3.fromRGB(115, 65, 165)
	rerollBtn.Text = "Reroll $350"
	rerollBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	rerollBtn.TextScaled = true
	rerollBtn.Font = Enum.Font.GothamBold
	rerollBtn.Parent = quickFrame
	Instance.new("UICorner", rerollBtn).CornerRadius = UDim.new(0, 5)
	rerollBtn.Activated:Connect(function()
		Remotes.get("FuseCores"):FireServer("RerollMutation")
	end)

	local questBtn = Instance.new("TextButton")
	questBtn.Size = UDim2.new(1, -12, 0, 24)
	questBtn.Position = UDim2.fromOffset(6, 68)
	questBtn.BackgroundColor3 = Color3.fromRGB(50, 130, 85)
	questBtn.Text = "Quests: 0/8 | Combo 1.0×"
	questBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	questBtn.TextScaled = true
	questBtn.Font = Enum.Font.GothamBold
	questBtn.Parent = quickFrame
	Instance.new("UICorner", questBtn).CornerRadius = UDim.new(0, 5)
	questBtn.Activated:Connect(function()
		for _, qId in ipairs(GadgetConfig.QUEST_ORDER) do
			Remotes.get("ClaimQuest"):FireServer(qId)
		end
	end)

	-- 4d. Optionales TopbarPlus-Menü (falls Wally-Package installiert ist)
	local packages = ReplicatedStorage:FindFirstChild("Packages")
	local topbarModule = if packages then packages:FindFirstChild("TopbarPlus") else nil
	if topbarModule and topbarModule:IsA("ModuleScript") then
		local okTop, Icon = pcall(require, topbarModule)
		if okTop and type(Icon) == "table" and type(Icon.new) == "function" then
			local upgIcon = Icon.new():setLabel("Upgrades")
			upgIcon:bindEvent("selected", function()
				upgradeFrame.Visible = true
			end)
			upgIcon:bindEvent("deselected", function()
				upgradeFrame.Visible = false
			end)

			local crateIcon = Icon.new():setLabel("Crate & Codes")
			crateIcon:bindEvent("selected", function()
				crateFrame.Visible = true
			end)
			crateIcon:bindEvent("deselected", function()
				crateFrame.Visible = false
			end)
		end
	end

	-- 5. Bottom Center: Toast-Meldungen
	local toastLabel = Instance.new("TextLabel")
	toastLabel.Name = "ToastLabel"
	toastLabel.Size = UDim2.fromOffset(440, 34)
	toastLabel.Position = UDim2.new(0.5, -220, 1, -60)
	toastLabel.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
	toastLabel.BackgroundTransparency = 0.2
	toastLabel.Text = ""
	toastLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	toastLabel.TextScaled = true
	toastLabel.Font = Enum.Font.GothamBold
	toastLabel.Visible = false
	toastLabel.Parent = screenGui

	local toastCorner = Instance.new("UICorner")
	toastCorner.CornerRadius = UDim.new(0, 8)
	toastCorner.Parent = toastLabel

	local toastToken = 0
	Remotes.get("Toast").OnClientEvent:Connect(function(payload: Remotes.ToastPayload)
		toastToken += 1
		local myToken = toastToken
		toastLabel.Text = payload.text
		toastLabel.TextColor3 = payload.color or Color3.fromRGB(255, 255, 255)
		toastLabel.Visible = true

		task.delay(2.6, function()
			if toastToken == myToken then
				toastLabel.Visible = false
			end
		end)
	end)

	-- Live Updates vom Server
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		cashLabel.Text = string.format("Cash: $%d (+$%d/s)", payload.cash, payload.passiveIncomePerSec)
		weightLabel.Text = string.format("Gewicht: %d / %d kg", payload.currentWeight, payload.maxWeight)
		dockLabel.Text = string.format("Dock: #%d", payload.dockIndex)

		local coreCount = 0
		for _, item in ipairs(payload.carriedItems) do
			if item.isCore then
				coreCount += 1
			end
		end
		itemsLabel.Text = string.format("Beute: %d Teile (%d Kern)", #payload.carriedItems, coreCount)

		if payload.shieldOutageRemaining > 0 then
			shieldButton.Text = string.format("Schild: AUSFALL (%ds)", payload.shieldOutageRemaining)
			shieldButton.BackgroundColor3 = Color3.fromRGB(185, 50, 50)
		elseif payload.overchargeActive then
			shieldButton.Text = "OVERCHARGE (2×) [AUS]"
			shieldButton.BackgroundColor3 = Color3.fromRGB(205, 155, 35)
		else
			shieldButton.Text = "Schild: AN (1×)"
			shieldButton.BackgroundColor3 = Color3.fromRGB(45, 135, 175)
		end

		if payload.snatchCooldownRemaining > 0 then
			magnetButton.Text = string.format("MAGNET (%ds)", payload.snatchCooldownRemaining)
			magnetButton.BackgroundColor3 = Color3.fromRGB(75, 80, 90)
		else
			magnetButton.Text = "MAGNET [F]"
			magnetButton.BackgroundColor3 = Color3.fromRGB(40, 165, 215)
		end

		inviteButton.Text = string.format("Freunde: +%d%% [Einladen]", payload.friendBonusPercent)
		spinCashButton.Text = string.format(
			"Spin $%d [E:%d/10 M:%d/40]",
			Monetization.CRATE_CONFIG.CASH_SPIN_COST,
			payload.pityEpic,
			payload.pityMythic
		)

		for _, gId in ipairs(GadgetConfig.GADGET_ORDER) do
			local btn = gadgetButtons[gId]
			local def = GadgetConfig.GADGETS[gId]
			if payload.ownedGadgets and payload.ownedGadgets[gId] then
				btn.Text = string.format("[%s] %s\nREADY", def.hotkey, def.displayName)
				btn.BackgroundColor3 = Color3.fromRGB(45, 135, 95)
			else
				btn.Text = string.format("[%s] %s\n$%d", def.hotkey, def.displayName, def.cost)
				btn.BackgroundColor3 = Color3.fromRGB(42, 46, 56)
			end
		end

		if payload.ownedDefenses and payload.ownedDefenses.StunTurret then
			turretBtn.Text = "Turret: AKTIV"
			turretBtn.BackgroundColor3 = Color3.fromRGB(50, 145, 90)
		end
		if payload.ownedDefenses and payload.ownedDefenses.VaultSocket then
			vaultBtn.Text = "Tresor: AKTIV"
			vaultBtn.BackgroundColor3 = Color3.fromRGB(50, 145, 90)
		end

		local cutQ = payload.quests and payload.quests.CutParts8
		local cutProg = if cutQ then cutQ.progress else 0
		questBtn.Text = string.format("Cut-Quest: %d/8 [Claim] | Combo %.1f×", cutProg, payload.comboMultiplier or 1.0)

		for _, upgradeId in ipairs(Upgrades.UPGRADE_ORDER) do
			local row = upgradeRows[upgradeId]
			local def = Upgrades.DEFINITIONS[upgradeId]
			local level = payload.upgrades[upgradeId] or 1
			local val = Upgrades.getValue(upgradeId, level)
			local nextCost = Upgrades.getNextCost(upgradeId, level)

			row.infoLabel.Text = string.format("%s Lv.%d (%d %s)", def.displayName, level, val, def.unit)
			if nextCost then
				row.buyButton.Text = string.format("$%d", nextCost)
				row.buyButton.BackgroundColor3 = if payload.cash >= nextCost
					then Color3.fromRGB(55, 155, 90)
					else Color3.fromRGB(80, 85, 95)
			else
				row.buyButton.Text = "MAX"
				row.buyButton.BackgroundColor3 = Color3.fromRGB(115, 95, 45)
			end
		end
	end)

	Remotes.get("CoreAlarmState").OnClientEvent:Connect(function(payload: Remotes.CoreAlarmPayload)
		alarmBanner.Visible = payload.active
	end)

	Remotes.get("TitanStateSync").OnClientEvent:Connect(function(payload: Remotes.TitanStatePayload)
		if payload.active then
			titanBarFill.Size = UDim2.fromScale(math.clamp(payload.integrityPercent / 100, 0, 1), 1)
			if payload.collapseCountdown > 0 then
				titanLabel.Text = string.format(
					"EINSTURZ IN %ds! (%s)",
					payload.collapseCountdown,
					payload.titanName
				)
				titanLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
				titanBarFill.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
			elseif payload.coreExposed then
				titanLabel.Text = string.format(
					"CORE EXPOSED! %s [%s] (%d/%d)",
					payload.titanName,
					payload.rarityLabel,
					payload.remainingBreakGroups,
					payload.totalBreakGroups
				)
				titanLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
				titanBarFill.BackgroundColor3 = Color3.fromRGB(0, 235, 255)
			else
				titanLabel.Text = string.format(
					"%s [%s] — %d%% (%d/%d)",
					payload.titanName,
					payload.rarityLabel,
					payload.integrityPercent,
					payload.remainingBreakGroups,
					payload.totalBreakGroups
				)
				titanLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
				titanBarFill.BackgroundColor3 = Color3.fromRGB(255, 165, 55)
			end
		else
			titanBarFill.Size = UDim2.fromScale(0, 1)
			titanLabel.Text = string.format("Neuer Titan in %ds...", payload.nextSpawnIn)
			titanLabel.TextColor3 = Color3.fromRGB(140, 220, 255)
		end

		if payload.acidRising then
			alarmBanner.Text = string.format("SÄURE STEIGT (Y=%.1f)! HOCH AUF GERÜSTE / ZIPLINES!", payload.acidLevel)
			alarmBanner.BackgroundColor3 = Color3.fromRGB(35, 130, 45)
			alarmBanner.Visible = true
		elseif payload.coreExposed then
			alarmBanner.Text = "CORE ALARM AKTIV — WÄCHTER & KLAU-CHAOS!"
			alarmBanner.BackgroundColor3 = Color3.fromRGB(165, 25, 25)
			alarmBanner.Visible = true
		else
			alarmBanner.Visible = false
		end
	end)
end

return DebugHud
