--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local SeasonPassConfig = require(Shared:WaitForChild("config"):WaitForChild("SeasonPassConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))
local ShopModal = require(script.Parent:WaitForChild("ShopModal"))
local CrateRouletteModal = require(script.Parent:WaitForChild("CrateRouletteModal"))
local IndexModal = require(script.Parent:WaitForChild("IndexModal"))
local QuestAndCodesModal = require(script.Parent:WaitForChild("QuestAndCodesModal"))
local TradeModal = require(script.Parent:WaitForChild("TradeModal"))
local SkillTreeModal = require(script.Parent:WaitForChild("SkillTreeModal"))
local DailyRewardModal = require(script.Parent:WaitForChild("DailyRewardModal"))
local SettingsModal = require(script.Parent:WaitForChild("SettingsModal"))
local ActionFeedHud = require(script.Parent:WaitForChild("ActionFeedHud"))
local SeasonPassModal = require(script.Parent:WaitForChild("SeasonPassModal"))
local MinimapHud = require(script.Parent:WaitForChild("MinimapHud"))
local ComboBannerHud = require(script.Parent:WaitForChild("ComboBannerHud"))
local CustomizationModal = require(script.Parent:WaitForChild("CustomizationModal"))

local MainHud = {}
local _localPlayer = Players.LocalPlayer

function MainHud.init(
	onCutHoldChanged: (boolean) -> (),
	onSnatchPressed: () -> (),
	onBoostPressed: () -> (),
	onGadgetPressed: (GadgetConfig.GadgetId) -> ()
): ()
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false)

	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("ScrapTitanMainHud")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ScrapTitanMainHud"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screenGui.Parent = playerGui

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = screenGui
	local function _updateScale(): ()
		local cam = Workspace.CurrentCamera
		local w = if cam then cam.ViewportSize.X else 1280
		uiScale.Scale = if w < 820 then 0.75 elseif w < 1100 then 0.88 else 1.0
	end
	_updateScale()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(_updateScale)
	end

	-- Modals
	local shop = ShopModal.create(screenGui)
	local crate = CrateRouletteModal.create(screenGui)
	local indexModal = IndexModal.create(screenGui)
	local questsModal = QuestAndCodesModal.create(screenGui)
	local tradeModal = TradeModal.create(screenGui)
	local skillTreeModal = SkillTreeModal.create(screenGui)
	local dailyModal = DailyRewardModal.create(screenGui)
	local settingsModal = SettingsModal.create(screenGui)
	local seasonPassModal = SeasonPassModal.create(screenGui)
	local customModal = CustomizationModal.create(screenGui)
	ActionFeedHud.init(screenGui)
	MinimapHud.init(screenGui)
	ComboBannerHud.init(screenGui)
	local _dailyAutoScheduled = false
	local _latestDailyCanClaim = false
	local _latestOnboardingStep = 0

	local function _isAnyModalOpen(): boolean
		return shop.shell.isVisible()
			or crate.shell.isVisible()
			or indexModal.shell.isVisible()
			or questsModal.shell.isVisible()
			or tradeModal.shell.isVisible()
			or skillTreeModal.isVisible()
			or dailyModal.shell.isVisible()
			or settingsModal.shell.isVisible()
			or seasonPassModal.shell.isVisible()
			or customModal.shell.isVisible()
	end

	local function _openExclusive(target: string): ()
		shop.shell.setVisible(false)
		crate.shell.setVisible(false)
		indexModal.shell.setVisible(false)
		questsModal.shell.setVisible(false)
		tradeModal.shell.setVisible(false)
		skillTreeModal.setVisible(false)
		dailyModal.shell.setVisible(false)
		settingsModal.shell.setVisible(false)
		seasonPassModal.shell.setVisible(false)
		customModal.shell.setVisible(false)
		if target == "Shop" then
			shop.open()
		elseif target == "Crate" then
			crate.open()
		elseif target == "Index" then
			indexModal.open()
		elseif target == "Quests" then
			questsModal.open()
		elseif target == "Social" then
			tradeModal.open()
		elseif target == "Skills" then
			skillTreeModal.setVisible(true)
		elseif target == "Daily" then
			dailyModal.open()
		elseif target == "Settings" then
			settingsModal.open()
		elseif target == "Pass" then
			seasonPassModal.open()
		elseif target == "Style" then
			customModal.open()
		end
	end

	-- 1. Top Center: Titan Boss-Balken + Säure/Alarm-Banner
	local titanFrame = Instance.new("Frame")
	titanFrame.Size = UDim2.fromOffset(440, 50)
	titanFrame.Position = UDim2.new(0.5, -220, 0, 10)
	titanFrame.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	titanFrame.BackgroundTransparency = 0.15
	titanFrame.Parent = screenGui
	UiTheme.stylePanel(titanFrame, UiTheme.COLORS.OCHRE, 10)

	local titanLabel = Instance.new("TextLabel")
	titanLabel.Size = UDim2.new(1, -16, 0.56, 0)
	titanLabel.Position = UDim2.fromOffset(8, 2)
	titanLabel.BackgroundTransparency = 1
	titanLabel.Text = "ROST-KOLOSS — 100%"
	titanLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	titanLabel.TextScaled = true
	titanLabel.Font = Enum.Font.GothamBold
	titanLabel.Parent = titanFrame

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -18, 0.28, 0)
	barBg.Position = UDim2.new(0, 9, 0.64, 0)
	barBg.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	barBg.Parent = titanFrame
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 4)

	local titanBarFill = Instance.new("Frame")
	titanBarFill.Size = UDim2.fromScale(1, 1)
	titanBarFill.BackgroundColor3 = UiTheme.COLORS.OCHRE
	titanBarFill.Parent = barBg
	Instance.new("UICorner", titanBarFill).CornerRadius = UDim.new(0, 4)

	local titanShieldPill = Instance.new("TextLabel")
	titanShieldPill.Name = "TitanShieldPill"
	titanShieldPill.Size = UDim2.fromOffset(480, 28)
	titanShieldPill.Position = UDim2.new(0.5, -240, 0, 64)
	titanShieldPill.BackgroundColor3 = Color3.fromRGB(28, 16, 44)
	titanShieldPill.BackgroundTransparency = 0.12
	titanShieldPill.Text = "⚡ TITAN-SCHILD AKTIV (50%) — ZERSTÖRE PYLONE ODER NUTZE RAILGUNS!"
	titanShieldPill.TextColor3 = Color3.fromRGB(238, 198, 255)
	titanShieldPill.TextScaled = true
	titanShieldPill.Font = Enum.Font.GothamBold
	titanShieldPill.ZIndex = 12
	titanShieldPill.Visible = false
	titanShieldPill.Parent = screenGui
	UiTheme.stylePanel(titanShieldPill, UiTheme.COLORS.PURPLE, 8)

	local shieldPillPadding = Instance.new("UIPadding")
	shieldPillPadding.PaddingLeft = UDim.new(0, 10)
	shieldPillPadding.PaddingRight = UDim.new(0, 10)
	shieldPillPadding.Parent = titanShieldPill

	local shieldPillSizeConstraint = Instance.new("UITextSizeConstraint")
	shieldPillSizeConstraint.MaxTextSize = 13
	shieldPillSizeConstraint.MinTextSize = 9
	shieldPillSizeConstraint.Parent = titanShieldPill

	local shieldPillStroke = titanShieldPill:FindFirstChildOfClass("UIStroke")
	if shieldPillStroke then
		shieldPillStroke.Thickness = 2
		shieldPillStroke.Transparency = 0.05
	end

	local alarmBanner = Instance.new("TextLabel")
	alarmBanner.Size = UDim2.fromOffset(440, 26)
	alarmBanner.Position = UDim2.new(0.5, -220, 0, 66)
	alarmBanner.BackgroundColor3 = UiTheme.COLORS.RED
	alarmBanner.Text = "CORE ALARM AKTIV!"
	alarmBanner.TextColor3 = Color3.fromRGB(255, 255, 255)
	alarmBanner.TextScaled = true
	alarmBanner.Font = Enum.Font.GothamBold
	alarmBanner.Visible = false
	alarmBanner.Parent = screenGui
	Instance.new("UICorner", alarmBanner).CornerRadius = UDim.new(0, 6)

	local worldEventPill = Instance.new("TextLabel")
	worldEventPill.Size = UDim2.fromOffset(440, 24)
	worldEventPill.Position = UDim2.new(0.5, -220, 0, 96)
	worldEventPill.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	worldEventPill.Text = ""
	worldEventPill.TextColor3 = UiTheme.COLORS.OCHRE
	worldEventPill.TextScaled = true
	worldEventPill.Font = Enum.Font.GothamBold
	worldEventPill.Visible = false
	worldEventPill.Parent = screenGui
	UiTheme.stylePanel(worldEventPill, UiTheme.COLORS.OCHRE, 6)

	local function _layoutTopBanners(): ()
		local nextY = if titanShieldPill.Visible then 98 else 66
		alarmBanner.Position = UDim2.new(0.5, -220, 0, nextY)
		if alarmBanner.Visible then
			nextY += 30
		end
		worldEventPill.Position = UDim2.new(0.5, -220, 0, nextY)
	end

	local shieldPulseTween: Tween? = nil
	local function _updateTitanShieldPill(): ()
		local isActive = Workspace:GetAttribute("TitanShieldActive") == true
		titanShieldPill.Visible = isActive
		if shieldPulseTween then
			shieldPulseTween:Cancel()
			shieldPulseTween = nil
		end
		if isActive and shieldPillStroke then
			shieldPillStroke.Transparency = 0.05
			local tw = TweenService:Create(
				shieldPillStroke,
				TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Transparency = 0.45 }
			)
			shieldPulseTween = tw
			tw:Play()
		end
		_layoutTopBanners()
	end
	_updateTitanShieldPill()
	Workspace:GetAttributeChangedSignal("TitanShieldActive"):Connect(_updateTitanShieldPill)

	-- 2. Top Left: Player Card (Cash, Combo, Gewicht, Schild, Drop) — unterhalb Roblox Topbar
	local statsFrame = Instance.new("Frame")
	statsFrame.Size = UDim2.fromOffset(250, 152)
	statsFrame.Position = UDim2.fromOffset(14, 58)
	statsFrame.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	statsFrame.BackgroundTransparency = 0.15
	statsFrame.Parent = screenGui
	UiTheme.stylePanel(statsFrame, UiTheme.COLORS.CYAN, 10)

	local cashLabel = Instance.new("TextLabel")
	cashLabel.Size = UDim2.new(1, -16, 0, 28)
	cashLabel.Position = UDim2.fromOffset(10, 6)
	cashLabel.BackgroundTransparency = 1
	cashLabel.TextXAlignment = Enum.TextXAlignment.Left
	cashLabel.Text = "$0  (+$0/s)"
	cashLabel.TextColor3 = UiTheme.COLORS.GREEN
	cashLabel.TextScaled = true
	cashLabel.Font = Enum.Font.GothamBold
	cashLabel.Parent = statsFrame

	local comboLabel = Instance.new("TextLabel")
	comboLabel.Size = UDim2.new(1, -16, 0, 18)
	comboLabel.Position = UDim2.fromOffset(10, 34)
	comboLabel.BackgroundTransparency = 1
	comboLabel.TextXAlignment = Enum.TextXAlignment.Left
	comboLabel.Text = "Combo: 1.0× | Dock #-"
	comboLabel.TextColor3 = UiTheme.COLORS.OCHRE
	comboLabel.TextScaled = true
	comboLabel.Font = Enum.Font.GothamBold
	comboLabel.Parent = statsFrame

	local weightLabel = Instance.new("TextLabel")
	weightLabel.Size = UDim2.new(1, -16, 0, 18)
	weightLabel.Position = UDim2.fromOffset(10, 56)
	weightLabel.BackgroundTransparency = 1
	weightLabel.TextXAlignment = Enum.TextXAlignment.Left
	weightLabel.Text = "Traglast: 0 / 30 kg"
	weightLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	weightLabel.TextScaled = true
	weightLabel.Font = Enum.Font.Gotham
	weightLabel.Parent = statsFrame

	local wBg = Instance.new("Frame")
	wBg.Size = UDim2.new(1, -20, 0, 8)
	wBg.Position = UDim2.fromOffset(10, 78)
	wBg.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	wBg.Parent = statsFrame
	Instance.new("UICorner", wBg).CornerRadius = UDim.new(0, 4)

	local wFill = Instance.new("Frame")
	wFill.Size = UDim2.fromScale(0, 1)
	wFill.BackgroundColor3 = UiTheme.COLORS.CYAN
	wFill.Parent = wBg
	Instance.new("UICorner", wFill).CornerRadius = UDim.new(0, 4)

	local shieldBtn = Instance.new("TextButton")
	shieldBtn.Size = UDim2.new(0.56, -8, 0, 30)
	shieldBtn.Position = UDim2.fromOffset(10, 96)
	shieldBtn.BackgroundColor3 = Color3.fromRGB(40, 130, 175)
	shieldBtn.Text = "Schild: AN"
	shieldBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	shieldBtn.TextScaled = false
	shieldBtn.TextSize = 13
	shieldBtn.TextTruncate = Enum.TextTruncate.AtEnd
	shieldBtn.Font = Enum.Font.GothamBold
	shieldBtn.Parent = statsFrame
	Instance.new("UICorner", shieldBtn).CornerRadius = UDim.new(0, 6)
	local shieldBtnPadding = Instance.new("UIPadding")
	shieldBtnPadding.PaddingLeft = UDim.new(0, 4)
	shieldBtnPadding.PaddingRight = UDim.new(0, 4)
	shieldBtnPadding.Parent = shieldBtn
	UiTheme.addButtonJuice(shieldBtn)
	shieldBtn.Activated:Connect(function()
		Remotes.get("ToggleDockShield"):FireServer()
	end)

	local dropBtn = Instance.new("TextButton")
	dropBtn.Size = UDim2.new(0.44, -12, 0, 30)
	dropBtn.Position = UDim2.new(0.56, 4, 0, 96)
	dropBtn.BackgroundColor3 = Color3.fromRGB(165, 65, 65)
	dropBtn.Text = "Drop"
	dropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	dropBtn.TextScaled = false
	dropBtn.TextSize = 13
	dropBtn.TextTruncate = Enum.TextTruncate.AtEnd
	dropBtn.Font = Enum.Font.GothamBold
	dropBtn.Parent = statsFrame
	Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 6)
	local dropBtnPadding = Instance.new("UIPadding")
	dropBtnPadding.PaddingLeft = UDim.new(0, 4)
	dropBtnPadding.PaddingRight = UDim.new(0, 4)
	dropBtnPadding.Parent = dropBtn
	UiTheme.addButtonJuice(dropBtn)
	dropBtn.Activated:Connect(function()
		Remotes.get("DropScrap"):FireServer()
	end)

	-- 3. Left Menu Rail (Shop, Crate, Index, Quests, Social, Skills, Daily, Pass)
	local railFrame = Instance.new("Frame")
	railFrame.Size = UDim2.fromOffset(116, 272)
	railFrame.Position = UDim2.fromOffset(14, 218)
	railFrame.BackgroundTransparency = 1
	railFrame.Parent = screenGui

	local railLayout = Instance.new("UIListLayout")
	railLayout.Padding = UDim.new(0, 4)
	railLayout.Parent = railFrame

	local questNotifDot: Frame? = nil
	local spNotifDot: Frame? = nil
	local dailyNotifDot: Frame? = nil
	local dailyDotScale: UIScale? = nil
	local dailyDotPulseTween: Tween? = nil
	local passNotifDot: Frame? = nil
	local railItems = {
		{ id = "Shop", label = "SHOP", color = UiTheme.COLORS.OCHRE },
		{ id = "Crate", label = "CRATE", color = UiTheme.COLORS.PURPLE },
		{ id = "Index", label = "INDEX", color = UiTheme.COLORS.CYAN },
		{ id = "Quests", label = "QUESTS", color = UiTheme.COLORS.GREEN },
		{ id = "Social", label = "SOCIAL", color = Color3.fromRGB(115, 200, 255) },
		{ id = "Skills", label = "SKILLS", color = Color3.fromRGB(255, 215, 70) },
		{ id = "Daily", label = "DAILY", color = Color3.fromRGB(110, 245, 165) },
		{ id = "Pass", label = "PASS", color = Color3.fromRGB(0, 235, 255) },
	}
	for _, r in ipairs(railItems) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
		btn.Text = r.label
		btn.TextColor3 = r.color
		btn.TextSize = 15
		btn.Font = Enum.Font.GothamBold
		btn.Parent = railFrame
		UiTheme.stylePanel(btn, r.color, 8)
		UiTheme.addButtonJuice(btn)
		btn.Activated:Connect(function()
			_openExclusive(r.id)
		end)
		if r.id == "Quests" then
			local dot = Instance.new("Frame")
			dot.Size = UDim2.fromOffset(10, 10)
			dot.Position = UDim2.new(1, -14, 0, 4)
			dot.BackgroundColor3 = UiTheme.COLORS.GREEN
			dot.Visible = false
			dot.Parent = btn
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
			questNotifDot = dot
		elseif r.id == "Skills" then
			local dot = Instance.new("Frame")
			dot.Size = UDim2.fromOffset(10, 10)
			dot.Position = UDim2.new(1, -14, 0, 4)
			dot.BackgroundColor3 = Color3.fromRGB(255, 215, 70)
			dot.Visible = false
			dot.Parent = btn
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
			spNotifDot = dot
		elseif r.id == "Daily" then
			local dot = Instance.new("Frame")
			dot.Size = UDim2.fromOffset(10, 10)
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Position = UDim2.new(1, -9, 0, 9)
			dot.BackgroundColor3 = Color3.fromRGB(115, 255, 165)
			dot.Visible = false
			dot.Parent = btn
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
			local dotStroke = Instance.new("UIStroke")
			dotStroke.Color = Color3.fromRGB(220, 255, 230)
			dotStroke.Thickness = 1.5
			dotStroke.Transparency = 0.1
			dotStroke.Parent = dot
			local dotScale = Instance.new("UIScale")
			dotScale.Scale = 1
			dotScale.Parent = dot
			dailyDotScale = dotScale
			dailyNotifDot = dot
		elseif r.id == "Pass" then
			local dot = Instance.new("Frame")
			dot.Size = UDim2.fromOffset(10, 10)
			dot.Position = UDim2.new(1, -14, 0, 4)
			dot.BackgroundColor3 = UiTheme.COLORS.CYAN
			dot.Visible = false
			dot.Parent = btn
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
			passNotifDot = dot
		end
	end

	-- 4. Top Right: Style-Button + Settings-Button + Live Dock-Kompass (PlayerList deaktiviert)
	local styleBtn = Instance.new("TextButton")
	styleBtn.Size = UDim2.fromOffset(60, 44)
	styleBtn.Position = UDim2.new(1, -304, 0, 12)
	styleBtn.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	styleBtn.BackgroundTransparency = 0.15
	styleBtn.Text = "STYLE"
	styleBtn.TextSize = 13
	styleBtn.TextColor3 = Color3.fromRGB(220, 145, 255)
	styleBtn.Font = Enum.Font.GothamBlack
	styleBtn.Parent = screenGui
	UiTheme.stylePanel(styleBtn, UiTheme.COLORS.PURPLE, 10)
	UiTheme.addButtonJuice(styleBtn)
	styleBtn.Activated:Connect(function()
		_openExclusive("Style")
	end)

	local settingsBtn = Instance.new("TextButton")
	settingsBtn.Size = UDim2.fromOffset(44, 44)
	settingsBtn.Position = UDim2.new(1, -236, 0, 12)
	settingsBtn.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	settingsBtn.BackgroundTransparency = 0.15
	settingsBtn.Text = "⚙"
	settingsBtn.TextSize = 22
	settingsBtn.TextColor3 = UiTheme.COLORS.CYAN
	settingsBtn.Font = Enum.Font.GothamBold
	settingsBtn.Parent = screenGui
	UiTheme.stylePanel(settingsBtn, UiTheme.COLORS.CYAN, 10)
	UiTheme.addButtonJuice(settingsBtn)
	settingsBtn.Activated:Connect(function()
		_openExclusive("Settings")
	end)

	local compassFrame = Instance.new("Frame")
	compassFrame.Size = UDim2.fromOffset(170, 56)
	compassFrame.Position = UDim2.new(1, -184, 0, 12)
	compassFrame.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	compassFrame.BackgroundTransparency = 0.15
	compassFrame.Parent = screenGui
	UiTheme.stylePanel(compassFrame, UiTheme.COLORS.CYAN, 10)

	local compassArrow = Instance.new("TextLabel")
	compassArrow.Size = UDim2.fromOffset(36, 36)
	compassArrow.Position = UDim2.fromOffset(8, 10)
	compassArrow.BackgroundTransparency = 1
	compassArrow.Text = "^"
	compassArrow.TextColor3 = UiTheme.COLORS.CYAN
	compassArrow.TextScaled = true
	compassArrow.Font = Enum.Font.GothamBold
	compassArrow.Parent = compassFrame

	local compassText = Instance.new("TextLabel")
	compassText.Size = UDim2.new(1, -52, 1, -8)
	compassText.Position = UDim2.fromOffset(46, 4)
	compassText.BackgroundTransparency = 1
	compassText.Text = "DOCK #-\n--m"
	compassText.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	compassText.TextScaled = true
	compassText.Font = Enum.Font.GothamBold
	compassText.Parent = compassFrame

	-- 4b. Live Schwarzmarkt-Auktion Banner (Top Right unter Kompass)
	local auctionFrame = Instance.new("Frame")
	auctionFrame.Size = UDim2.fromOffset(230, 88)
	auctionFrame.Position = UDim2.new(1, -244, 0, 76)
	auctionFrame.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	auctionFrame.BackgroundTransparency = 0.12
	auctionFrame.Visible = false
	auctionFrame.Parent = screenGui
	UiTheme.stylePanel(auctionFrame, UiTheme.COLORS.PURPLE, 10)

	local auctionLbl = Instance.new("TextLabel")
	auctionLbl.Size = UDim2.new(1, -12, 0, 44)
	auctionLbl.Position = UDim2.fromOffset(6, 4)
	auctionLbl.BackgroundTransparency = 1
	auctionLbl.Text = "AUKTION"
	auctionLbl.TextColor3 = UiTheme.COLORS.PURPLE
	auctionLbl.TextScaled = true
	auctionLbl.Font = Enum.Font.GothamBold
	auctionLbl.Parent = auctionFrame

	local bid50Btn = Instance.new("TextButton")
	bid50Btn.Size = UDim2.new(0.5, -8, 0, 28)
	bid50Btn.Position = UDim2.fromOffset(6, 54)
	bid50Btn.BackgroundColor3 = UiTheme.COLORS.OCHRE
	bid50Btn.Text = "+$50"
	bid50Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	bid50Btn.TextScaled = true
	bid50Btn.Font = Enum.Font.GothamBold
	bid50Btn.Parent = auctionFrame
	Instance.new("UICorner", bid50Btn).CornerRadius = UDim.new(0, 6)
	UiTheme.addButtonJuice(bid50Btn)
	bid50Btn.Activated:Connect(function()
		Remotes.get("AuctionBid"):FireServer(50)
	end)

	local bid200Btn = Instance.new("TextButton")
	bid200Btn.Size = UDim2.new(0.5, -8, 0, 28)
	bid200Btn.Position = UDim2.new(0.5, 2, 0, 54)
	bid200Btn.BackgroundColor3 = UiTheme.COLORS.PURPLE
	bid200Btn.Text = "+$200"
	bid200Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	bid200Btn.TextScaled = true
	bid200Btn.Font = Enum.Font.GothamBold
	bid200Btn.Parent = auctionFrame
	Instance.new("UICorner", bid200Btn).CornerRadius = UDim.new(0, 6)
	UiTheme.addButtonJuice(bid200Btn)
	bid200Btn.Activated:Connect(function()
		Remotes.get("AuctionBid"):FireServer(200)
	end)

	-- 5. Bottom Center: 5-Slot Gadget Hotbar
	local hotbarFrame = Instance.new("Frame")
	hotbarFrame.Size = UDim2.fromOffset(420, 52)
	hotbarFrame.Position = UDim2.new(0.5, -210, 1, -92)
	hotbarFrame.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	hotbarFrame.BackgroundTransparency = 0.15
	hotbarFrame.Parent = screenGui
	UiTheme.stylePanel(hotbarFrame, nil, 10)

	local gadgetButtons: { [GadgetConfig.GadgetId]: TextButton } = {}
	for idx, gId in ipairs(GadgetConfig.GADGET_ORDER) do
		local def = GadgetConfig.GADGETS[gId]
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(78, 42)
		btn.Position = UDim2.fromOffset(6 + (idx - 1) * 82, 5)
		btn.BackgroundColor3 = UiTheme.COLORS.BG_CARD
		btn.Text = string.format("[%s] %s\n$%d", def.hotkey, def.displayName, def.cost)
		btn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		btn.TextScaled = true
		btn.Font = Enum.Font.GothamBold
		btn.Parent = hotbarFrame
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
		UiTheme.addButtonJuice(btn)
		btn.Activated:Connect(function()
			onGadgetPressed(gId)
		end)
		gadgetButtons[gId] = btn
	end

	-- 5b. Bottom Keybind & Season-XP Strip
	local keybindStrip = Instance.new("Frame")
	keybindStrip.Name = "KeybindSeasonXpStrip"
	keybindStrip.Size = UDim2.fromOffset(520, 22)
	keybindStrip.Position = UDim2.new(0.5, -260, 1, -26)
	keybindStrip.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	keybindStrip.BackgroundTransparency = 0.16
	keybindStrip.ZIndex = 12
	keybindStrip.Parent = screenGui
	UiTheme.stylePanel(keybindStrip, UiTheme.COLORS.CYAN, 6)

	local keybindStroke = keybindStrip:FindFirstChildOfClass("UIStroke")

	local hoverGlowBar = Instance.new("Frame")
	hoverGlowBar.Name = "HoverboardGlowBar"
	hoverGlowBar.Size = UDim2.new(1, -24, 0, 2)
	hoverGlowBar.Position = UDim2.fromOffset(12, 0)
	hoverGlowBar.BackgroundColor3 = UiTheme.COLORS.CYAN
	hoverGlowBar.BackgroundTransparency = 1
	hoverGlowBar.BorderSizePixel = 0
	hoverGlowBar.ZIndex = 14
	hoverGlowBar.Parent = keybindStrip
	local hoverGlowGrad = Instance.new("UIGradient")
	hoverGlowGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.2),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.75, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	hoverGlowGrad.Parent = hoverGlowBar

	local hoverDot = Instance.new("Frame")
	hoverDot.Name = "HoverboardActiveDot"
	hoverDot.Size = UDim2.fromOffset(6, 6)
	hoverDot.Position = UDim2.new(0, 6, 0.5, -4)
	hoverDot.BackgroundColor3 = UiTheme.COLORS.CYAN
	hoverDot.BackgroundTransparency = 1
	hoverDot.BorderSizePixel = 0
	hoverDot.Visible = false
	hoverDot.ZIndex = 14
	hoverDot.Parent = keybindStrip
	Instance.new("UICorner", hoverDot).CornerRadius = UDim.new(1, 0)

	local keybindLbl = Instance.new("TextLabel")
	keybindLbl.Size = UDim2.new(1, -24, 1, -4)
	keybindLbl.Position = UDim2.fromOffset(12, 0)
	keybindLbl.BackgroundTransparency = 1
	keybindLbl.Font = Enum.Font.GothamMedium
	keybindLbl.TextSize = 11
	keybindLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	keybindLbl.RichText = true
	keybindLbl.Text = "[R] Overdrive • [V] Hoverboard • [Q] Dash • [C] Slide • [G] Emote • [P] Clean-Clip"
	keybindLbl.TextTruncate = Enum.TextTruncate.AtEnd
	keybindLbl.ZIndex = 13
	keybindLbl.Parent = keybindStrip

	local hoverGlowTweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function _updateHoverboardGlow(): ()
		local active = _localPlayer:GetAttribute("HoverboardActive") == true
		if active then
			keybindLbl.Text = "[R] Overdrive • <font color=\"#00E4FF\"><b>[V] Hoverboard AN</b></font> • [Q] Dash • [C] Slide • [G] Emote • [P] Clean-Clip"
			keybindLbl.TextColor3 = Color3.fromRGB(205, 224, 238)
			hoverDot.Visible = true
			TweenService:Create(hoverDot, hoverGlowTweenInfo, { BackgroundTransparency = 0 }):Play()
			TweenService:Create(hoverGlowBar, hoverGlowTweenInfo, { BackgroundTransparency = 0.1 }):Play()
			TweenService:Create(keybindStrip, hoverGlowTweenInfo, {
				BackgroundColor3 = Color3.fromRGB(14, 34, 46),
				BackgroundTransparency = 0.08,
			}):Play()
			if keybindStroke then
				TweenService:Create(keybindStroke, hoverGlowTweenInfo, {
					Thickness = 2.4,
					Transparency = 0,
					Color = Color3.fromRGB(40, 245, 255),
				}):Play()
			end
		else
			keybindLbl.Text = "[R] Overdrive • [V] Hoverboard • [Q] Dash • [C] Slide • [G] Emote • [P] Clean-Clip"
			keybindLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			hoverDot.Visible = false
			hoverDot.BackgroundTransparency = 1
			TweenService:Create(hoverGlowBar, hoverGlowTweenInfo, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(keybindStrip, hoverGlowTweenInfo, {
				BackgroundColor3 = UiTheme.COLORS.BG_DARK,
				BackgroundTransparency = 0.16,
			}):Play()
			if keybindStroke then
				TweenService:Create(keybindStroke, hoverGlowTweenInfo, {
					Thickness = 1.6,
					Transparency = 0.2,
					Color = UiTheme.COLORS.CYAN,
				}):Play()
			end
		end
	end
	_updateHoverboardGlow()
	_localPlayer:GetAttributeChangedSignal("HoverboardActive"):Connect(_updateHoverboardGlow)

	local xpTrack = Instance.new("Frame")
	xpTrack.Size = UDim2.new(1, -12, 0, 3)
	xpTrack.Position = UDim2.new(0, 6, 1, -4)
	xpTrack.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	xpTrack.BorderSizePixel = 0
	xpTrack.ZIndex = 13
	xpTrack.Parent = keybindStrip
	Instance.new("UICorner", xpTrack).CornerRadius = UDim.new(1, 0)

	local xpFill = Instance.new("Frame")
	xpFill.Size = UDim2.fromScale(0, 1)
	xpFill.BackgroundColor3 = UiTheme.COLORS.CYAN
	xpFill.BorderSizePixel = 0
	xpFill.ZIndex = 14
	xpFill.Parent = xpTrack
	Instance.new("UICorner", xpFill).CornerRadius = UDim.new(1, 0)

	-- 6. Bottom Right: Action Cluster (CUT, MAGNET, BOOST)
	local cutBtn = Instance.new("TextButton")
	cutBtn.Size = UDim2.fromOffset(118, 56)
	cutBtn.Position = UDim2.new(1, -132, 1, -70)
	cutBtn.BackgroundColor3 = UiTheme.COLORS.OCHRE
	cutBtn.Text = "CUT [E]"
	cutBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	cutBtn.TextScaled = true
	cutBtn.Font = Enum.Font.GothamBold
	cutBtn.Parent = screenGui
	Instance.new("UICorner", cutBtn).CornerRadius = UDim.new(0, 12)
	cutBtn.MouseButton1Down:Connect(function()
		onCutHoldChanged(true)
	end)
	cutBtn.MouseButton1Up:Connect(function()
		onCutHoldChanged(false)
	end)
	cutBtn.MouseLeave:Connect(function()
		onCutHoldChanged(false)
	end)

	local magnetBtn = Instance.new("TextButton")
	magnetBtn.Size = UDim2.fromOffset(110, 56)
	magnetBtn.Position = UDim2.new(1, -250, 1, -70)
	magnetBtn.BackgroundColor3 = UiTheme.COLORS.CYAN
	magnetBtn.Text = "MAGNET [F]"
	magnetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	magnetBtn.TextScaled = true
	magnetBtn.Font = Enum.Font.GothamBold
	magnetBtn.Parent = screenGui
	Instance.new("UICorner", magnetBtn).CornerRadius = UDim.new(0, 12)
	UiTheme.addButtonJuice(magnetBtn)
	magnetBtn.Activated:Connect(onSnatchPressed)

	local boostBtn = Instance.new("TextButton")
	boostBtn.Size = UDim2.fromOffset(118, 42)
	boostBtn.Position = UDim2.new(1, -132, 1, -120)
	boostBtn.BackgroundColor3 = Color3.fromRGB(220, 115, 45)
	boostBtn.Text = "BOOST [SHIFT]"
	boostBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	boostBtn.TextScaled = true
	boostBtn.Font = Enum.Font.GothamBold
	boostBtn.Parent = screenGui
	Instance.new("UICorner", boostBtn).CornerRadius = UDim.new(0, 10)
	UiTheme.addButtonJuice(boostBtn)
	boostBtn.Activated:Connect(onBoostPressed)

	-- 7. Live Co-op Synergy Pill + Toast-Leiste
	local coopSynergyPill = Instance.new("TextLabel")
	coopSynergyPill.Name = "CoopSynergyPill"
	coopSynergyPill.Size = UDim2.fromOffset(420, 26)
	coopSynergyPill.Position = UDim2.new(0.5, -210, 1, -134)
	coopSynergyPill.BackgroundColor3 = Color3.fromRGB(12, 34, 24)
	coopSynergyPill.BackgroundTransparency = 0.12
	coopSynergyPill.Text = ""
	coopSynergyPill.TextColor3 = Color3.fromRGB(130, 255, 175)
	coopSynergyPill.TextScaled = true
	coopSynergyPill.Font = Enum.Font.GothamBold
	coopSynergyPill.ZIndex = 13
	coopSynergyPill.Visible = false
	coopSynergyPill.Parent = screenGui
	UiTheme.stylePanel(coopSynergyPill, UiTheme.COLORS.GREEN, 8)

	local coopPadding = Instance.new("UIPadding")
	coopPadding.PaddingLeft = UDim.new(0, 10)
	coopPadding.PaddingRight = UDim.new(0, 10)
	coopPadding.Parent = coopSynergyPill

	local coopSizeConstraint = Instance.new("UITextSizeConstraint")
	coopSizeConstraint.MaxTextSize = 13
	coopSizeConstraint.MinTextSize = 9
	coopSizeConstraint.Parent = coopSynergyPill

	local coopStroke = coopSynergyPill:FindFirstChildOfClass("UIStroke")
	if coopStroke then
		coopStroke.Color = Color3.fromRGB(70, 255, 145)
		coopStroke.Thickness = 2
		coopStroke.Transparency = 0.05
	end

	local toastLbl = Instance.new("TextLabel")
	toastLbl.Size = UDim2.fromOffset(460, 34)
	toastLbl.Position = UDim2.new(0.5, -230, 1, -134)
	toastLbl.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	toastLbl.BackgroundTransparency = 0.15
	toastLbl.Text = ""
	toastLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	toastLbl.TextScaled = true
	toastLbl.Font = Enum.Font.GothamBold
	toastLbl.Visible = false
	toastLbl.Parent = screenGui
	UiTheme.stylePanel(toastLbl, nil, 8)

	local coopPulseTween: Tween? = nil
	Remotes.get("CoopSynergyState").OnClientEvent:Connect(function(payload: Remotes.CoopSynergyPayload)
		local isActive = type(payload) == "table" and payload.active == true
		if isActive then
			local playerCount = payload.playerCount or 2
			local mult = payload.multiplier or 1.0
			coopSynergyPill.Text = string.format(
				"⚡ KOOP-SYNERGIE (%d SPIELER) — %.1f× SCHNITT & +LUCK!",
				playerCount,
				mult
			)
			coopSynergyPill.Visible = true
			if not coopPulseTween and coopStroke then
				coopStroke.Transparency = 0.05
				local tw = TweenService:Create(
					coopStroke,
					TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Transparency = 0.4 }
				)
				coopPulseTween = tw
				tw:Play()
			end
		else
			coopSynergyPill.Visible = false
			if coopPulseTween then
				coopPulseTween:Cancel()
				coopPulseTween = nil
			end
		end
		toastLbl.Position = UDim2.new(0.5, -230, 1, if isActive then -172 else -134)
	end)

	local toastToken = 0
	Remotes.get("Toast").OnClientEvent:Connect(function(payload: Remotes.ToastPayload)
		toastToken += 1
		local t = toastToken
		toastLbl.Text = payload.text
		toastLbl.TextColor3 = payload.color or UiTheme.COLORS.TEXT_MAIN
		toastLbl.Visible = true
		task.delay(2.5, function()
			if toastToken == t then
				toastLbl.Visible = false
			end
		end)
	end)

	-- Dock-Kompass Render-Loop
	local currentDockIndex = 0
	RunService.RenderStepped:Connect(function()
		if currentDockIndex <= 0 then
			return
		end
		local char = _localPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local cam = Workspace.CurrentCamera
		if not hrp or not hrp:IsA("BasePart") or not cam then
			return
		end
		local ang = ((currentDockIndex - 1) / TitanConfig.DOCK_COUNT) * math.pi * 2
		local dockPos = Vector3.new(math.cos(ang) * TitanConfig.DOCK_RADIUS, TitanConfig.DOCK_HEIGHT, math.sin(ang) * TitanConfig.DOCK_RADIUS)
		local toDock = dockPos - hrp.Position
		local dist = math.round(toDock.Magnitude)
		compassText.Text = string.format("DOCK #%d\n%dm", currentDockIndex, dist)

		local flatCam = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		local flatDock = Vector3.new(toDock.X, 0, toDock.Z)
		if flatCam.Magnitude > 0.05 and flatDock.Magnitude > 0.05 then
			local camAng = math.atan2(flatCam.Z, flatCam.X)
			local dockAng = math.atan2(flatDock.Z, flatDock.X)
			compassArrow.Rotation = math.deg(dockAng - camAng)
		end
	end)

	-- StateSync
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		currentDockIndex = payload.dockIndex
		cashLabel.Text = string.format("$%d  (+$%d/s)", payload.cash, payload.passiveIncomePerSec)
		comboLabel.Text = string.format("Combo: %.1f× | Dock #%d | Index +%d%%", payload.comboMultiplier or 1.0, payload.dockIndex, payload.indexBonusPercent or 0)
		weightLabel.Text = string.format("Traglast: %d / %d kg", payload.currentWeight, payload.maxWeight)

		local ratio = math.clamp(payload.currentWeight / math.max(1, payload.maxWeight), 0, 1)
		TweenService:Create(wFill, TweenInfo.new(0.2), { Size = UDim2.fromScale(ratio, 1) }):Play()
		wFill.BackgroundColor3 = if ratio > 0.85 then UiTheme.COLORS.RED else UiTheme.COLORS.CYAN

		if payload.shieldOutageRemaining > 0 then
			shieldBtn.Text = string.format("AUSFALL (%ds)", payload.shieldOutageRemaining)
			shieldBtn.BackgroundColor3 = UiTheme.COLORS.RED
		elseif payload.overchargeActive then
			shieldBtn.Text = "OVERCHARGE 2×"
			shieldBtn.BackgroundColor3 = UiTheme.COLORS.OCHRE
		else
			shieldBtn.Text = "Schild: AN"
			shieldBtn.BackgroundColor3 = Color3.fromRGB(40, 130, 175)
		end

		if payload.snatchCooldownRemaining > 0 then
			magnetBtn.Text = string.format("MAGNET\n(%ds)", payload.snatchCooldownRemaining)
			magnetBtn.BackgroundColor3 = Color3.fromRGB(70, 76, 90)
		else
			magnetBtn.Text = "MAGNET [F]"
			magnetBtn.BackgroundColor3 = UiTheme.COLORS.CYAN
		end

		for _, gId in ipairs(GadgetConfig.GADGET_ORDER) do
			local btn = gadgetButtons[gId]
			local def = GadgetConfig.GADGETS[gId]
			if payload.ownedGadgets and payload.ownedGadgets[gId] then
				btn.Text = string.format("[%s] %s\nREADY", def.hotkey, def.displayName)
				btn.BackgroundColor3 = Color3.fromRGB(45, 135, 90)
			else
				btn.Text = string.format("[%s] %s\n$%d", def.hotkey, def.displayName, def.cost)
				btn.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			end
		end

		if questNotifDot and payload.quests then
			local hasClaimable = false
			for _, q in pairs(payload.quests) do
				if q.progress >= q.target and not q.claimed then
					hasClaimable = true
					break
				end
			end
			questNotifDot.Visible = hasClaimable
		end

		if spNotifDot then
			spNotifDot.Visible = (payload.skillPoints or 0) > 0
		end
		if dailyNotifDot then
			local canClaim = payload.dailyCanClaim == true
			dailyNotifDot.Visible = canClaim
			if canClaim then
				if not dailyDotPulseTween and dailyDotScale then
					dailyDotScale.Scale = 1
					local tw = TweenService:Create(
						dailyDotScale,
						TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
						{ Scale = 1.45 }
					)
					dailyDotPulseTween = tw
					tw:Play()
				end
			elseif dailyDotPulseTween then
				dailyDotPulseTween:Cancel()
				dailyDotPulseTween = nil
				if dailyDotScale then
					dailyDotScale.Scale = 1
				end
			end
		end
		if passNotifDot then
			local hasPassClaim = false
			local curTier = payload.seasonTier or 0
			local claimedMap = payload.claimedPassTiers or {}
			for t = 1, curTier do
				if not claimedMap[tostring(t)] then
					hasPassClaim = true
					break
				end
			end
			passNotifDot.Visible = hasPassClaim
		end

		local _, curXp, needXp = SeasonPassConfig.getTierFromXp(payload.seasonXp or 0)
		local xpRatio = math.clamp(curXp / math.max(1, needXp), 0, 1)
		TweenService:Create(xpFill, TweenInfo.new(0.25), { Size = UDim2.fromScale(xpRatio, 1) }):Play()

		shop.updateState(payload)
		crate.updateState(payload)
		indexModal.updateState(payload)
		questsModal.updateState(payload)
		tradeModal.updatePlayerState(payload)
		skillTreeModal.updateState(payload)
		dailyModal.updateState(payload)
		seasonPassModal.updateState(payload)
		customModal.updateState(payload)

		_latestDailyCanClaim = payload.dailyCanClaim == true
		_latestOnboardingStep = payload.onboardingStep or 0

		if _latestDailyCanClaim and _latestOnboardingStep >= 4 and not _dailyAutoScheduled then
			_dailyAutoScheduled = true
			task.delay(4.5, function()
				if _latestDailyCanClaim and _latestOnboardingStep >= 4 and not _isAnyModalOpen() then
					_openExclusive("Daily")
				end
			end)
		end
	end)

	Remotes.get("TradeUpdate").OnClientEvent:Connect(function(payload: Remotes.TradeUpdatePayload)
		tradeModal.updateTrade(payload)
	end)

	Remotes.get("CrewUpdate").OnClientEvent:Connect(function(payload: Remotes.CrewUpdatePayload)
		tradeModal.updateCrew(payload)
	end)

	Remotes.get("AuctionUpdate").OnClientEvent:Connect(function(payload: Remotes.AuctionUpdatePayload)
		auctionFrame.Visible = payload.active
		if payload.active then
			auctionLbl.Text = string.format(
				"%s (+$%d/s)\nGebot: $%d (%s) | %ds",
				payload.itemName,
				payload.passiveCashPerSec,
				payload.highestBid,
				payload.highestBidderName,
				payload.remainingSeconds
			)
			auctionLbl.TextColor3 = payload.accentColor
		end
	end)

	Remotes.get("SpinResult").OnClientEvent:Connect(function(payload: Remotes.SpinResultPayload)
		crate.playResult(payload)
	end)

	Remotes.get("WorldEventState").OnClientEvent:Connect(function(payload: Remotes.WorldEventStatePayload)
		if payload.active then
			worldEventPill.Text = string.format("EVENT: %s (%ds) — %s", payload.displayName, payload.remainingSeconds, payload.subtitle)
			worldEventPill.TextColor3 = payload.accentColor
			local st = worldEventPill:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = payload.accentColor
			end
			worldEventPill.Visible = true
		else
			worldEventPill.Visible = false
		end
		_layoutTopBanners()
	end)

	Remotes.get("TitanStateSync").OnClientEvent:Connect(function(payload: Remotes.TitanStatePayload)
		if payload.active then
			TweenService:Create(
				titanBarFill,
				TweenInfo.new(0.25),
				{ Size = UDim2.fromScale(math.clamp(payload.integrityPercent / 100, 0, 1), 1) }
			):Play()
			if payload.collapseCountdown > 0 then
				titanLabel.Text = string.format("EINSTURZ IN %ds! (%s)", payload.collapseCountdown, payload.titanName)
				titanLabel.TextColor3 = UiTheme.COLORS.RED
				titanBarFill.BackgroundColor3 = UiTheme.COLORS.RED
			elseif payload.coreExposed then
				titanLabel.Text = string.format("CORE EXPOSED! %s [%s]", payload.titanName, payload.rarityLabel)
				titanLabel.TextColor3 = UiTheme.COLORS.CYAN
				titanBarFill.BackgroundColor3 = UiTheme.COLORS.CYAN
			else
				titanLabel.Text = string.format("%s [%s] — %d%%", payload.titanName, payload.rarityLabel, payload.integrityPercent)
				titanLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				titanBarFill.BackgroundColor3 = UiTheme.COLORS.OCHRE
			end
		else
			titanBarFill.Size = UDim2.fromScale(0, 1)
			titanLabel.Text = string.format("Neuer Titan in %ds...", payload.nextSpawnIn)
			titanLabel.TextColor3 = UiTheme.COLORS.CYAN
		end

		if payload.acidRising then
			alarmBanner.Text = string.format("SÄURE STEIGT (Y=%.1f)! HOCH AUF GERÜSTE / ZIPLINES!", payload.acidLevel)
			alarmBanner.BackgroundColor3 = Color3.fromRGB(35, 130, 45)
			alarmBanner.Visible = true
		elseif payload.coreExposed then
			alarmBanner.Text = "CORE ALARM AKTIV — WÄCHTER & KLAU-CHAOS!"
			alarmBanner.BackgroundColor3 = UiTheme.COLORS.RED
			alarmBanner.Visible = true
		else
			alarmBanner.Visible = false
		end
		_layoutTopBanners()
	end)
end

return MainHud
