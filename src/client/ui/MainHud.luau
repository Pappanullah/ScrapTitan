--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local SeasonPassConfig = require(Shared:WaitForChild("config"):WaitForChild("SeasonPassConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local BossPhaseConfig = require(Shared:WaitForChild("config"):WaitForChild("BossPhaseConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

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
local FastTravelModal = require(script.Parent:WaitForChild("FastTravelModal"))
local DroneFusionModal = require(script.Parent:WaitForChild("DroneFusionModal"))

local MainHud = {}
local _localPlayer = Players.LocalPlayer
local _combatStatusPillTray: Frame? = nil
MainHud._combatStatusPillTray = nil :: Frame?

-- O42: Gekapselter Helper außerhalb MainHud.init() (schützt Luau 200-Register-Limit)
local function _initMonumentPrestigePill(combatStatusPillTray: Frame): ()
	local monumentPrestigePill = Instance.new("Frame")
	monumentPrestigePill.Name = "MonumentPrestigePill"
	monumentPrestigePill.LayoutOrder = 4
	monumentPrestigePill.Size = UDim2.fromOffset(224, 26)
	monumentPrestigePill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	monumentPrestigePill.BackgroundTransparency = 0.08
	monumentPrestigePill.Visible = false
	monumentPrestigePill.ZIndex = 13
	monumentPrestigePill.Parent = combatStatusPillTray
	Instance.new("UICorner", monumentPrestigePill).CornerRadius = UiTheme.RADII.MD

	local monumentPrestigeStroke = Instance.new("UIStroke")
	monumentPrestigeStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	monumentPrestigeStroke.Thickness = UiTheme.STROKES.ACCENT
	monumentPrestigeStroke.Transparency = 0.12
	monumentPrestigeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	monumentPrestigeStroke.Parent = monumentPrestigePill

	local monumentPrestigeLabel = Instance.new("TextLabel")
	monumentPrestigeLabel.Name = "MonumentPrestigeLabel"
	monumentPrestigeLabel.Size = UDim2.new(1, -16, 1, 0)
	monumentPrestigeLabel.Position = UDim2.fromOffset(8, 0)
	monumentPrestigeLabel.BackgroundTransparency = 1
	monumentPrestigeLabel.Font = Enum.Font.GothamBlack
	monumentPrestigeLabel.TextSize = 12
	monumentPrestigeLabel.TextScaled = false
	monumentPrestigeLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	monumentPrestigeLabel.Text = "★ PRESTIGE +15%"
	monumentPrestigeLabel.TextTruncate = Enum.TextTruncate.AtEnd
	monumentPrestigeLabel.ZIndex = 14
	monumentPrestigeLabel.Parent = monumentPrestigePill

	local monumentBuffEndsAt = 0
	local function _getRemaining(untilTime: number): number
		if untilTime <= 0 then
			return 0
		end
		local now = if untilTime > 1_000_000_000 then Workspace:GetServerTimeNow() else os.clock()
		return untilTime - now
	end

	local function _syncMonumentBuffFromWorkspace(): ()
		local attr = Workspace:GetAttribute("MonumentBuffUntil")
		if type(attr) == "number" then
			local remaining = _getRemaining(attr)
			if remaining > 0 then
				monumentBuffEndsAt = attr
				monumentPrestigeLabel.Text = string.format("★ PRESTIGE +15%% (%.0fs)", remaining)
				monumentPrestigePill.Visible = true
				return
			end
		end
		monumentBuffEndsAt = 0
		monumentPrestigeLabel.Text = "★ PRESTIGE +15%"
		monumentPrestigePill.Visible = false
	end

	_syncMonumentBuffFromWorkspace()
	Workspace:GetAttributeChangedSignal("MonumentBuffUntil"):Connect(_syncMonumentBuffFromWorkspace)

	RunService.Heartbeat:Connect(function()
		if monumentPrestigePill.Visible then
			local remaining = _getRemaining(monumentBuffEndsAt)
			if remaining <= 0 then
				monumentBuffEndsAt = 0
				monumentPrestigeLabel.Text = "★ PRESTIGE +15%"
				monumentPrestigePill.Visible = false
			else
				monumentPrestigeLabel.Text = string.format("★ PRESTIGE +15%% (%.0fs)", remaining)
			end
		end
	end)
end

local _magneticSurgeBanner: TextLabel? = nil
local _magneticSurgeConn: RBXScriptConnection? = nil
local _magneticSurgePulseTween: Tween? = nil

-- O43: Gekapselter Helper außerhalb MainHud.init() (schützt Luau 200-Register-Limit)
-- Weit weg von der Arena (z.B. im Hafen) stoert die Titan-Leiste nur
local function _hideFarFromArena(frame: GuiObject): ()
	task.spawn(function()
		while frame.Parent do
			local character = Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				frame.Visible = Vector2.new(root.Position.X, root.Position.Z).Magnitude < 220
			end
			task.wait(0.5)
		end
	end)
end

local function _initMagneticSurgeBanner(screenGui: ScreenGui, onLayoutNeeded: () -> ()): ()
	if _magneticSurgeConn then
		_magneticSurgeConn:Disconnect()
		_magneticSurgeConn = nil
	end
	if _magneticSurgePulseTween then
		_magneticSurgePulseTween:Cancel()
		_magneticSurgePulseTween = nil
	end

	local banner = Instance.new("TextLabel")
	banner.Name = "MagneticSurgeBanner"
	banner.Size = UDim2.fromOffset(440, 24)
	banner.Position = UDim2.new(0.5, -220, 0, 166)
	banner.BackgroundColor3 = Color3.fromRGB(58, 36, 10)
	banner.BackgroundTransparency = 0.1
	banner.Text = ""
	banner.TextColor3 = Color3.fromRGB(255, 226, 156)
	banner.TextScaled = false
	banner.TextSize = 12
	banner.TextTruncate = Enum.TextTruncate.AtEnd
	banner.Font = Enum.Font.GothamBold
	banner.ZIndex = 12
	banner.Visible = false
	banner.Parent = screenGui
	UiTheme.stylePanel(banner, Color3.fromRGB(255, 178, 42), 6)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = banner

	local stroke = banner:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Thickness = 2
		stroke.Transparency = 0.08
	end

	_magneticSurgeBanner = banner

	local function _syncMagneticSurgeBanner(): ()
		if not banner.Parent then
			return
		end
		if _magneticSurgePulseTween then
			_magneticSurgePulseTween:Cancel()
			_magneticSurgePulseTween = nil
		end

		local state = Workspace:GetAttribute("MagneticSurgeState")
		if state == "Charging" then
			banner.Text = "⚡ MAGNETIC SURGE — LÄDT AUF!"
			banner.BackgroundColor3 = Color3.fromRGB(58, 36, 10)
			banner.TextColor3 = Color3.fromRGB(255, 226, 156)
			if stroke then
				stroke.Color = Color3.fromRGB(255, 178, 42)
				stroke.Transparency = 0.06
				local tw = TweenService:Create(
					stroke,
					TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Transparency = 0.45 }
				)
				_magneticSurgePulseTween = tw
				tw:Play()
			end
			banner.Visible = true
		elseif state == "Surge" then
			banner.Text = "⚡ MAGNETIC SURGE — AB IN DIE LUFT (+20%)!"
			banner.BackgroundColor3 = Color3.fromRGB(20, 28, 54)
			banner.TextColor3 = Color3.fromRGB(186, 244, 255)
			if stroke then
				stroke.Color = Color3.fromRGB(92, 214, 255)
				stroke.Transparency = 0.04
				local tw = TweenService:Create(
					stroke,
					TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Transparency = 0.4 }
				)
				_magneticSurgePulseTween = tw
				tw:Play()
			end
			banner.Visible = true
		else
			banner.Visible = false
		end

		onLayoutNeeded()
	end

	_syncMagneticSurgeBanner()
	_magneticSurgeConn = Workspace:GetAttributeChangedSignal("MagneticSurgeState")
		:Connect(_syncMagneticSurgeBanner)
end

local _endgameAttackBanner: TextLabel? = nil
local _endgameAttackConns: { RBXScriptConnection } = {}
local _endgameAttackPulseTween: Tween? = nil

-- O45: Gekapselter Helper außerhalb MainHud.init() (schützt Luau 200-Register-Limit)
local function _initEndgameAttackBanner(screenGui: ScreenGui, onLayoutNeeded: (() -> ())?): ()
	for _, conn in ipairs(_endgameAttackConns) do
		conn:Disconnect()
	end
	table.clear(_endgameAttackConns)
	if _endgameAttackPulseTween then
		_endgameAttackPulseTween:Cancel()
		_endgameAttackPulseTween = nil
	end

	local banner = Instance.new("TextLabel")
	banner.Name = "EndgameAttackBanner"
	banner.Size = UDim2.fromOffset(440, 24)
	banner.Position = UDim2.new(0.5, -220, 0, 194)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	banner.BackgroundTransparency = 0.08
	banner.Text = ""
	banner.TextColor3 = UiTheme.COLORS.ACCENT_MAGENTA
	banner.TextScaled = false
	banner.TextSize = 12
	banner.TextTruncate = Enum.TextTruncate.AtEnd
	banner.Font = Enum.Font.GothamBold
	banner.ZIndex = 12
	banner.Visible = false
	banner.Parent = screenGui
	Instance.new("UICorner", banner).CornerRadius = UiTheme.RADII.SM

	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 0.08
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = banner

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = banner

	_endgameAttackBanner = banner

	local activeMode = ""
	local activeUntil = 0

	local function _getRemaining(untilTime: number): number
		if untilTime <= 0 then
			return 0
		end
		local now = if untilTime > 1_000_000_000 then Workspace:GetServerTimeNow() else os.clock()
		return untilTime - now
	end

	local function _formatModeText(mode: string, rem: number): string
		if mode == "VoidPull" then
			return string.format("◆ VOID PULL — COUNTER-NODE [E] (%.1fs)", rem)
		elseif mode == "SolarFlareSweep" then
			return string.format("★ SOLAR FLARE — AIRBORNE / NODE [E] (%.1fs)", rem)
		elseif mode == "CounterStrike" then
			return string.format("⚡ COUNTER-STRIKE +25%% (%.1fs)", rem)
		end
		return ""
	end

	local function _syncEndgameAttackBanner(): ()
		if not banner.Parent then
			return
		end

		local kindAttr = Workspace:GetAttribute("EndgameAttackKind")
		local untilAttr = Workspace:GetAttribute("EndgameAttackUntil")
		local counterAttr = Workspace:GetAttribute("EndgameAttackCounterUntil")

		local nextMode = ""
		local nextUntil = 0
		local rem = 0

		if
			(kindAttr == "VoidPull" or kindAttr == "SolarFlareSweep")
			and type(untilAttr) == "number"
		then
			local attackRem = _getRemaining(untilAttr)
			if attackRem > 0 then
				nextMode = kindAttr
				nextUntil = untilAttr
				rem = attackRem
			end
		end

		if nextMode == "" and type(counterAttr) == "number" then
			local counterRem = _getRemaining(counterAttr)
			if counterRem > 0 then
				nextMode = "CounterStrike"
				nextUntil = counterAttr
				rem = counterRem
			end
		end

		local wasVisible = banner.Visible
		local modeChanged = nextMode ~= activeMode
		activeMode = nextMode
		activeUntil = nextUntil

		if modeChanged then
			if _endgameAttackPulseTween then
				_endgameAttackPulseTween:Cancel()
				_endgameAttackPulseTween = nil
			end

			if nextMode ~= "" then
				local accent = if nextMode == "VoidPull"
					then UiTheme.COLORS.ACCENT_MAGENTA
					elseif nextMode == "SolarFlareSweep" then UiTheme.COLORS.ACCENT_GOLD
					else UiTheme.COLORS.ACCENT_CYAN
				banner.TextColor3 = accent
				stroke.Color = accent
				stroke.Transparency = 0.06
				local tw = TweenService:Create(
					stroke,
					TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Transparency = 0.42 }
				)
				_endgameAttackPulseTween = tw
				tw:Play()
			end
		end

		if nextMode ~= "" then
			banner.Text = _formatModeText(nextMode, rem)
			banner.Visible = true
		else
			banner.Text = ""
			banner.Visible = false
		end

		if banner.Visible ~= wasVisible and onLayoutNeeded then
			onLayoutNeeded()
		end
	end

	_syncEndgameAttackBanner()
	table.insert(
		_endgameAttackConns,
		Workspace:GetAttributeChangedSignal("EndgameAttackKind"):Connect(_syncEndgameAttackBanner)
	)
	table.insert(
		_endgameAttackConns,
		Workspace:GetAttributeChangedSignal("EndgameAttackUntil"):Connect(_syncEndgameAttackBanner)
	)
	table.insert(
		_endgameAttackConns,
		Workspace:GetAttributeChangedSignal("EndgameAttackCounterUntil")
			:Connect(_syncEndgameAttackBanner)
	)
	table.insert(
		_endgameAttackConns,
		RunService.Heartbeat:Connect(function()
			if activeMode == "" or not banner.Parent then
				return
			end
			local rem = _getRemaining(activeUntil)
			if rem <= 0 then
				_syncEndgameAttackBanner()
			else
				banner.Text = _formatModeText(activeMode, rem)
			end
		end)
	)
end

local _bossRushBanner: TextLabel? = nil
local _bossRushConns: { RBXScriptConnection } = {}
local _bossRushPulseTween: Tween? = nil

-- O46: Gekapselter Helper außerhalb MainHud.init() (schützt Luau 200-Register-Limit)
local function _initBossRushBanner(screenGui: ScreenGui, onLayoutNeeded: (() -> ())?): ()
	for _, conn in ipairs(_bossRushConns) do
		conn:Disconnect()
	end
	table.clear(_bossRushConns)
	if _bossRushPulseTween then
		_bossRushPulseTween:Cancel()
		_bossRushPulseTween = nil
	end

	local banner = Instance.new("TextLabel")
	banner.Name = "BossRushBanner"
	banner.Size = UDim2.fromOffset(440, 24)
	banner.Position = UDim2.new(0.5, -220, 0, 222)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	banner.BackgroundTransparency = 0.08
	banner.Text = ""
	banner.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	banner.TextScaled = false
	banner.TextSize = 12
	banner.TextTruncate = Enum.TextTruncate.AtEnd
	banner.Font = Enum.Font.GothamBold
	banner.ZIndex = 12
	banner.Visible = false
	banner.Parent = screenGui
	Instance.new("UICorner", banner).CornerRadius = UiTheme.RADII.SM

	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_GOLD
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 0.08
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = banner

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = banner

	_bossRushBanner = banner

	local activeState = ""
	local activeStage = 1
	local activeUntil = 0
	local activeVisualKey = ""
	local lastDisplayedSec = -1

	local function _getRemaining(untilTime: number): number
		if untilTime <= 0 then
			return 0
		end
		local now = if untilTime > 1_000_000_000 then Workspace:GetServerTimeNow() else os.clock()
		return math.max(0, untilTime - now)
	end

	local function _formatActiveText(stage: number, rem: number): string
		return string.format("★ BOSS RUSH %d/3 — +35%% CASH (%.0fs)", stage, math.max(0, rem))
	end

	local function _syncBossRushBanner(): ()
		if not banner.Parent then
			return
		end

		local stateAttr = Workspace:GetAttribute("BossRushState")
		local stageAttr = Workspace:GetAttribute("BossRushStage")
		local untilAttr = Workspace:GetAttribute("BossRushUntil")

		local nextState = if type(stateAttr) == "string" then stateAttr else ""
		local nextStage = if type(stageAttr) == "number"
			then math.clamp(math.floor(stageAttr), 1, 3)
			else 1
		local nextUntil = if type(untilAttr) == "number" then untilAttr else 0

		local wasVisible = banner.Visible
		local nextVisualKey = if nextState == "Active"
			then "Active:" .. tostring(nextStage)
			elseif nextState == "Victory" then "Victory"
			else ""

		activeState = nextState
		activeStage = nextStage
		activeUntil = nextUntil
		lastDisplayedSec = -1

		if nextVisualKey ~= activeVisualKey then
			activeVisualKey = nextVisualKey
			if _bossRushPulseTween then
				_bossRushPulseTween:Cancel()
				_bossRushPulseTween = nil
			end

			if nextState == "Active" then
				local accent = if nextStage == 2
					then UiTheme.COLORS.ACCENT_MAGENTA
					else UiTheme.COLORS.ACCENT_GOLD
				banner.TextColor3 = accent
				stroke.Color = accent
				if nextStage >= 3 then
					stroke.Transparency = 0.06
					local tw = TweenService:Create(
						stroke,
						TweenInfo.new(
							0.6,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
						{ Transparency = 0.42 }
					)
					_bossRushPulseTween = tw
					tw:Play()
				else
					stroke.Transparency = 0.08
				end
			elseif nextState == "Victory" then
				banner.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
				stroke.Color = UiTheme.COLORS.ACCENT_SUCCESS
				stroke.Transparency = 0.08
			end
		end

		if nextState == "Active" then
			local rem = _getRemaining(nextUntil)
			lastDisplayedSec = math.floor(rem + 0.5)
			banner.Text = _formatActiveText(nextStage, rem)
			banner.Visible = true
		elseif nextState == "Victory" then
			banner.Text = "✓ BOSS RUSH ABGESCHLOSSEN — PRESTIGE BONUS!"
			banner.Visible = true
		else
			banner.Text = ""
			banner.Visible = false
		end

		if banner.Visible ~= wasVisible and onLayoutNeeded then
			onLayoutNeeded()
		end
	end

	_syncBossRushBanner()
	table.insert(
		_bossRushConns,
		Workspace:GetAttributeChangedSignal("BossRushState"):Connect(_syncBossRushBanner)
	)
	table.insert(
		_bossRushConns,
		Workspace:GetAttributeChangedSignal("BossRushStage"):Connect(_syncBossRushBanner)
	)
	table.insert(
		_bossRushConns,
		Workspace:GetAttributeChangedSignal("BossRushUntil"):Connect(_syncBossRushBanner)
	)
	table.insert(
		_bossRushConns,
		RunService.Heartbeat:Connect(function()
			if activeState ~= "Active" or not banner.Parent then
				return
			end
			local rem = _getRemaining(activeUntil)
			local rounded = math.floor(rem + 0.5)
			if rounded ~= lastDisplayedSec then
				lastDisplayedSec = rounded
				banner.Text = _formatActiveText(activeStage, rem)
			end
		end)
	)
end

local _finisherChainBadge: TextLabel? = nil
local _finisherChainConns: { RBXScriptConnection } = {}
local _finisherChainPulseTween: Tween? = nil

-- O50: Gekapselter Helper außerhalb MainHud.init() (schützt Luau 200-Register-Limit)
local function _initFinisherChainBadge(screenGui: ScreenGui, onLayoutNeeded: (() -> ())?): ()
	for _, conn in ipairs(_finisherChainConns) do
		conn:Disconnect()
	end
	table.clear(_finisherChainConns)
	if _finisherChainPulseTween then
		_finisherChainPulseTween:Cancel()
		_finisherChainPulseTween = nil
	end

	local badge = Instance.new("TextLabel")
	badge.Name = "FinisherChainBadge"
	badge.Size = UDim2.fromOffset(440, 24)
	badge.Position = UDim2.new(0.5, -220, 0, 250)
	badge.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	badge.BackgroundTransparency = 0.08
	badge.Text = ""
	badge.TextColor3 = UiTheme.COLORS.ACCENT_AMBER
	badge.TextScaled = false
	badge.TextSize = 12
	badge.TextTruncate = Enum.TextTruncate.AtEnd
	badge.Font = Enum.Font.GothamBold
	badge.ZIndex = 12
	badge.Visible = false
	badge.Parent = screenGui
	Instance.new("UICorner", badge).CornerRadius = UiTheme.RADII.SM

	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_AMBER
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 0.08
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = badge

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = badge

	_finisherChainBadge = badge

	local activeCount = 0
	local activeUntil = 0
	local activeVisualKey = ""
	local lastDisplayedTenth = -1

	local function _getRemaining(untilTime: number): number
		if untilTime <= 0 then
			return 0
		end
		local now = if untilTime > 1_000_000_000 then Workspace:GetServerTimeNow() else os.clock()
		return math.max(0, untilTime - now)
	end

	local function _formatBadgeText(count: number, rem: number): string
		if count >= 5 then
			return string.format("★ FÜNFER-KETTE (+40%% VOLLTREFFER | %.1fs)", math.max(0, rem))
		end
		return string.format(
			"⚡ FINISHER CHAIN ×%d (+%d%% CRIT | %.1fs)",
			count,
			count * 8,
			math.max(0, rem)
		)
	end

	local function _syncFinisherChainBadge(): ()
		if not badge.Parent then
			return
		end

		local countAttr = Workspace:GetAttribute("FinisherChainCount")
		local untilAttr = Workspace:GetAttribute("FinisherChainUntil")

		local nextCount = if type(countAttr) == "number"
			then math.clamp(math.floor(countAttr), 0, 5)
			else 0
		local nextUntil = if type(untilAttr) == "number" then untilAttr else 0
		local rem = _getRemaining(nextUntil)
		local isActive = nextCount >= 1 and rem > 0 and not FeatureFlags.NEW_CUT

		local wasVisible = badge.Visible

		if isActive then
			local nextVisualKey = if nextCount >= 5
				then "apex"
				elseif nextCount == 4 then "tier4"
				else "tier1_3"

			activeCount = nextCount
			activeUntil = nextUntil

			if nextVisualKey ~= activeVisualKey then
				activeVisualKey = nextVisualKey
				if _finisherChainPulseTween then
					_finisherChainPulseTween:Cancel()
					_finisherChainPulseTween = nil
				end

				if nextCount >= 5 then
					badge.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
					stroke.Color = UiTheme.COLORS.ACCENT_GOLD
					stroke.Transparency = 0.06
					local tw = TweenService:Create(
						stroke,
						TweenInfo.new(
							0.55,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
						{ Transparency = 0.42 }
					)
					_finisherChainPulseTween = tw
					tw:Play()
				elseif nextCount == 4 then
					badge.TextColor3 = UiTheme.COLORS.ACCENT_MAGENTA
					stroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
					stroke.Transparency = 0.08
				else
					badge.TextColor3 = UiTheme.COLORS.ACCENT_AMBER
					stroke.Color = UiTheme.COLORS.ACCENT_AMBER
					stroke.Transparency = 0.08
				end
			end

			lastDisplayedTenth = math.floor(rem * 10 + 0.5)
			badge.Text = _formatBadgeText(nextCount, rem)
			badge.Visible = true
		else
			activeCount = 0
			activeUntil = 0
			activeVisualKey = ""
			lastDisplayedTenth = -1
			if _finisherChainPulseTween then
				_finisherChainPulseTween:Cancel()
				_finisherChainPulseTween = nil
			end
			badge.Text = ""
			badge.Visible = false
		end

		if badge.Visible ~= wasVisible and onLayoutNeeded then
			onLayoutNeeded()
		end
	end

	_syncFinisherChainBadge()
	table.insert(
		_finisherChainConns,
		Workspace:GetAttributeChangedSignal("FinisherChainCount"):Connect(_syncFinisherChainBadge)
	)
	table.insert(
		_finisherChainConns,
		Workspace:GetAttributeChangedSignal("FinisherChainUntil"):Connect(_syncFinisherChainBadge)
	)
	table.insert(
		_finisherChainConns,
		RunService.Heartbeat:Connect(function()
			if activeCount <= 0 or not badge.Visible or not badge.Parent then
				return
			end
			local rem = _getRemaining(activeUntil)
			if rem <= 0 then
				activeCount = 0
				activeUntil = 0
				activeVisualKey = ""
				lastDisplayedTenth = -1
				if _finisherChainPulseTween then
					_finisherChainPulseTween:Cancel()
					_finisherChainPulseTween = nil
				end
				badge.Text = ""
				badge.Visible = false
				if onLayoutNeeded then
					onLayoutNeeded()
				end
				return
			end
			local tenths = math.floor(rem * 10 + 0.5)
			if tenths ~= lastDisplayedTenth then
				lastDisplayedTenth = tenths
				badge.Text = _formatBadgeText(activeCount, rem)
			end
		end)
	)
end

local _flashDealConns: { RBXScriptConnection } = {}

-- O51: Gekapselter Helper außerhalb MainHud.init() (schützt Luau 200-Register-Limit)
local function _initFlashDealTicker(screenGui: ScreenGui): ()
	for _, conn in ipairs(_flashDealConns) do
		conn:Disconnect()
	end
	table.clear(_flashDealConns)

	local tickerPill = Instance.new("Frame")
	tickerPill.Name = "FlashDealTickerPill"
	tickerPill.Position = UDim2.new(1, -294, 0, 66)
	tickerPill.Size = UDim2.fromOffset(280, 26)
	tickerPill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	tickerPill.BackgroundTransparency = 0.08
	tickerPill.Visible = false
	tickerPill.ZIndex = 12
	tickerPill.Parent = screenGui
	Instance.new("UICorner", tickerPill).CornerRadius = UiTheme.RADII.MD

	local tickerStroke = Instance.new("UIStroke")
	tickerStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	tickerStroke.Thickness = UiTheme.STROKES.ACCENT
	tickerStroke.Transparency = 0.12
	tickerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	tickerStroke.Parent = tickerPill

	local tickerLabel = Instance.new("TextLabel")
	tickerLabel.Name = "FlashDealTickerLabel"
	tickerLabel.Size = UDim2.new(1, -16, 1, 0)
	tickerLabel.Position = UDim2.fromOffset(8, 0)
	tickerLabel.BackgroundTransparency = 1
	tickerLabel.Font = Enum.Font.GothamBlack
	tickerLabel.TextSize = 12
	tickerLabel.TextScaled = false
	tickerLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	tickerLabel.TextXAlignment = Enum.TextXAlignment.Left
	tickerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	tickerLabel.Text = ""
	tickerLabel.ZIndex = 13
	tickerLabel.Parent = tickerPill

	local activeTitle = ""
	local activeBonusText = ""
	local activeUntil = 0
	local lastDisplayedSec = -1

	local function _getRemaining(untilTime: number): number
		if untilTime <= 0 then
			return 0
		end
		local now = if untilTime > 1_000_000_000 then Workspace:GetServerTimeNow() else os.clock()
		return math.max(0, untilTime - now)
	end

	local function _formatTickerText(title: string, bonusText: string, wholeSecs: number): string
		local mins = math.floor(wholeSecs / 60)
		local secs = wholeSecs % 60
		local timerStr = string.format("%02d:%02d", mins, secs)
		if bonusText ~= "" then
			return string.format("◆ FLASH DEAL: %s — %s (%s)", title, bonusText, timerStr)
		end
		return string.format("◆ FLASH DEAL: %s (%s)", title, timerStr)
	end

	local function _syncFlashDealTicker(): ()
		if not tickerPill.Parent then
			return
		end

		local titleAttr = Workspace:GetAttribute("FlashDealTitle")
		local bonusAttr = Workspace:GetAttribute("FlashDealBonusText")
		local untilAttr = Workspace:GetAttribute("FlashDealUntil")

		local nextTitle = if type(titleAttr) == "string" then titleAttr else ""
		local nextBonus = if type(bonusAttr) == "string" then bonusAttr else ""
		local nextUntil = if type(untilAttr) == "number" then untilAttr else 0
		local rem = _getRemaining(nextUntil)

		if nextTitle ~= "" and rem > 0 then
			activeTitle = nextTitle
			activeBonusText = nextBonus
			activeUntil = nextUntil
			local wholeSecs = math.max(0, math.floor(rem))
			lastDisplayedSec = wholeSecs
			tickerLabel.Text = _formatTickerText(activeTitle, activeBonusText, wholeSecs)
			tickerPill.Visible = true
		else
			activeTitle = ""
			activeBonusText = ""
			activeUntil = 0
			lastDisplayedSec = -1
			tickerLabel.Text = ""
			tickerPill.Visible = false
		end
	end

	_syncFlashDealTicker()
	table.insert(
		_flashDealConns,
		Workspace:GetAttributeChangedSignal("FlashDealTitle"):Connect(_syncFlashDealTicker)
	)
	table.insert(
		_flashDealConns,
		Workspace:GetAttributeChangedSignal("FlashDealBonusText"):Connect(_syncFlashDealTicker)
	)
	table.insert(
		_flashDealConns,
		Workspace:GetAttributeChangedSignal("FlashDealUntil"):Connect(_syncFlashDealTicker)
	)
	table.insert(
		_flashDealConns,
		RunService.Heartbeat:Connect(function()
			if not tickerPill.Visible or not tickerPill.Parent then
				return
			end
			local rem = _getRemaining(activeUntil)
			if rem <= 0 then
				activeTitle = ""
				activeBonusText = ""
				activeUntil = 0
				lastDisplayedSec = -1
				tickerLabel.Text = ""
				tickerPill.Visible = false
				return
			end
			local wholeSecs = math.max(0, math.floor(rem))
			if wholeSecs ~= lastDisplayedSec then
				lastDisplayedSec = wholeSecs
				tickerLabel.Text = _formatTickerText(activeTitle, activeBonusText, wholeSecs)
			end
		end)
	)
end

local _rareDropConns: { RBXScriptConnection } = {}

local function _initRareDropBanner(screenGui: ScreenGui): ()
	for _, conn in ipairs(_rareDropConns) do
		conn:Disconnect()
	end
	table.clear(_rareDropConns)

	local banner = Instance.new("Frame")
	banner.Name = "RareDropBanner"
	banner.Size = UDim2.fromOffset(420, 56)
	banner.Position = UDim2.new(0.5, -210, 1, -258)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	banner.BackgroundTransparency = 0.06
	banner.Visible = false
	banner.ZIndex = 25
	banner.Parent = screenGui
	UiTheme.stylePanel(banner, UiTheme.COLORS.ACCENT_GOLD, 10)

	local bannerScale = Instance.new("UIScale")
	bannerScale.Scale = 0.88
	bannerScale.Parent = banner

	local bannerStroke = banner:FindFirstChildOfClass("UIStroke")

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "RareDropTitle"
	titleLbl.Size = UDim2.new(1, -24, 0, 24)
	titleLbl.Position = UDim2.fromOffset(12, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.TextSize = 15
	titleLbl.TextScaled = false
	titleLbl.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	titleLbl.Text = ""
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.ZIndex = 26
	titleLbl.Parent = banner

	local subLbl = Instance.new("TextLabel")
	subLbl.Name = "RareDropSubtitle"
	subLbl.Size = UDim2.new(1, -24, 0, 18)
	subLbl.Position = UDim2.fromOffset(12, 31)
	subLbl.BackgroundTransparency = 1
	subLbl.Font = Enum.Font.GothamBold
	subLbl.TextSize = 11
	subLbl.TextScaled = false
	subLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	subLbl.Text = ""
	subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	subLbl.ZIndex = 26
	subLbl.Parent = banner

	local showToken = 0
	local function _showCelebration(titleText: string, subText: string, accent: Color3): ()
		if not banner.Parent then
			return
		end
		showToken += 1
		local myToken = showToken

		titleLbl.Text = titleText
		titleLbl.TextColor3 = accent
		subLbl.Text = subText
		if bannerStroke then
			bannerStroke.Color = accent
		end

		banner.Position = UDim2.new(0.5, -210, 1, -236)
		banner.BackgroundTransparency = 0.35
		bannerScale.Scale = 0.86
		banner.Visible = true

		TweenService
			:Create(banner, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, -210, 1, -258),
				BackgroundTransparency = 0.06,
			})
			:Play()
		TweenService
			:Create(
				bannerScale,
				TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					Scale = 1.0,
				}
			)
			:Play()

		task.delay(3.0, function()
			if showToken ~= myToken or not banner.Parent then
				return
			end
			local outTween = TweenService:Create(
				banner,
				TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{
					Position = UDim2.new(0.5, -210, 1, -236),
					BackgroundTransparency = 1,
				}
			)
			outTween:Play()
			outTween.Completed:Once(function()
				if showToken == myToken then
					banner.Visible = false
				end
			end)
		end)
	end

	local function _bindRemoteSafe(remoteName: string, handler: (...any) -> ()): ()
		task.spawn(function()
			local folder = ReplicatedStorage:FindFirstChild("Remotes")
			if not folder then
				folder = ReplicatedStorage:WaitForChild("Remotes", 10)
			end
			if not folder or not banner.Parent then
				return
			end
			local remote = folder:FindFirstChild(remoteName)
			if not remote then
				remote = folder:WaitForChild(remoteName, 10)
			end
			if remote and remote:IsA("RemoteEvent") and banner.Parent then
				table.insert(_rareDropConns, remote.OnClientEvent:Connect(handler))
			end
		end)
	end

	_bindRemoteSafe("RareDropBanner", function(payload: any)
		local title = "★ SELTENER FUND!"
		local subtitle = "NEUER TITAN-KERN GEBORGEN"
		local accent = UiTheme.COLORS.ACCENT_GOLD
		if type(payload) == "string" and payload ~= "" then
			title = "★ " .. string.upper(payload)
		elseif type(payload) == "table" then
			local itemName =
				tostring(payload.title or payload.itemName or payload.name or "TITAN KERN")
			title = "★ SELTENER FUND: " .. string.upper(itemName)
			if type(payload.subtitle) == "string" and payload.subtitle ~= "" then
				subtitle = payload.subtitle
			elseif type(payload.rarity) == "string" then
				local val = if type(payload.value) == "number"
					then string.format(" · +%d$", math.floor(payload.value))
					else ""
				subtitle = string.upper(payload.rarity) .. val
			end
			if typeof(payload.color) == "Color3" then
				accent = payload.color
			end
		end
		local popups =
			require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("PopupQueue"))
		popups.push(3.2, function()
			_showCelebration(title, subtitle, accent)
		end)
	end)

	_bindRemoteSafe("HangarUpgradeFx", function(payload: any)
		-- auf der neuen Insel gibt es keinen Hangar: das Schild lag nur ueber "VERKAUFT!"
		if FeatureFlags.NEW_ISLAND then
			return
		end
		local title = "⚡ HANGAR-UPGRADE AKTIV!"
		local subtitle = "SYSTEME VERBESSERT — BEREIT FÜR DEN TITAN"
		local accent = UiTheme.COLORS.ACCENT_CYAN
		if type(payload) == "string" and payload ~= "" then
			title = "⚡ " .. string.upper(payload)
		elseif type(payload) == "table" then
			if type(payload.title) == "string" and payload.title ~= "" then
				title = payload.title
			elseif payload.upgradeName then
				local lvl = tonumber(payload.level) or 1
				title = string.format(
					"⚡ HANGAR-UPGRADE: %s LV.%d",
					string.upper(tostring(payload.upgradeName)),
					lvl
				)
			elseif type(payload.label) == "string" and payload.label ~= "" then
				title = "⚡ " .. payload.label
			end
			if type(payload.subtitle) == "string" and payload.subtitle ~= "" then
				subtitle = payload.subtitle
			end
			if typeof(payload.color) == "Color3" then
				accent = payload.color
			end
		end
		local popups =
			require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("PopupQueue"))
		popups.push(3.2, function()
			_showCelebration(title, subtitle, accent)
		end)
	end)
end

-- O54: Gekapselte Helper außerhalb MainHud.init() (schützt Luau 200-Register-Limit)
local _lastDisplayedCash: number? = nil

local function _updateCashLabel(cashLabel: TextLabel, cash: number, passiveIncomePerSec: number): ()
	local prev = _lastDisplayedCash
	_lastDisplayedCash = cash
	if prev == nil or prev == cash then
		cashLabel.Text = string.format("$%d  (+$%d/s)", cash, passiveIncomePerSec)
		return
	end
	UiTheme.animateCounter(cashLabel, prev, cash, function(val: number): string
		return string.format("$%d  (+$%d/s)", math.round(val), passiveIncomePerSec)
	end, 0.35)
end

type ZoneMeta = {
	id: string,
	name: string,
	shortLabel: string,
	subtitle: string,
	accent: Color3,
}

local ZONE_METAS: { [string]: ZoneMeta } = {
	CITADEL = {
		id = "CITADEL",
		name = "SCHROTTSTADT",
		shortLabel = "◆ HUB // CITADEL",
		subtitle = "SICHERE BASIS // DOCKS & BAZAAR",
		accent = UiTheme.COLORS.ACCENT_CYAN,
	},
	ZONE1 = {
		id = "ZONE1",
		name = "ZONE 1 // ROST-SCHLUCHT",
		shortLabel = "◆ Z1 // ROST-SCHLUCHT",
		subtitle = "GEFAHR: SCHROTT-STURZ & ROST-SCHLUCHT",
		accent = UiTheme.COLORS.ACCENT_AMBER,
	},
	ZONE2 = {
		id = "ZONE2",
		name = "ZONE 2 // GLUT-GIESSEREI",
		shortLabel = "◆ Z2 // GLUT-GIESSEREI",
		subtitle = "GEFAHR: SCHMELZTIEGEL & GLUTHITZE",
		accent = Color3.fromRGB(255, 110, 48),
	},
	ZONE3 = {
		id = "ZONE3",
		name = "ZONE 3 // REAKTOR",
		shortLabel = "◆ Z3 // REAKTOR",
		subtitle = "GEFAHR: HOCHSPANNUNG & PLASMA-LICHTBOGEN",
		accent = Color3.fromRGB(64, 224, 255),
	},
	ZONE4 = {
		id = "ZONE4",
		name = "ZONE 4 // TITAN-FRIEDHOF",
		shortLabel = "◆ Z4 // TITAN-FRIEDHOF",
		subtitle = "GEFAHR: ABGRUND & VOID-ANOMALIEN",
		accent = UiTheme.COLORS.ACCENT_MAGENTA,
	},
	PIT = {
		id = "PIT",
		name = "TITAN-GRUBE // ARENA",
		shortLabel = "◆ ARENA // DEEP PIT",
		subtitle = "KAMPFZONE: TITAN-ZERLEGUNG & SÄURE",
		accent = UiTheme.COLORS.ACCENT_GOLD,
	},
}

local function _resolveZoneMeta(pos: Vector3): ZoneMeta
	if FeatureFlags.NEW_ISLAND then
		if pos.Z < -340 then
			return {
				id = "HAFEN",
				name = "SCHROTTHAFEN",
				shortLabel = "◆ SCHROTTHAFEN",
				subtitle = "KRANE, SCHIFFE UND VERSTECKE",
				accent = UiTheme.COLORS.ACCENT_CYAN,
			}
		end
		return {
			id = "HEIMAT",
			name = "HEIMATINSEL",
			shortLabel = "◆ HEIMATINSEL",
			subtitle = "HIER WARTET DIE ROSTKRAKE",
			accent = UiTheme.COLORS.ACCENT_GOLD,
		}
	end
	if pos.Z < -130 then
		return ZONE_METAS.CITADEL
	elseif pos.X < -155 and pos.Z <= 130 then
		return ZONE_METAS.ZONE1
	elseif pos.X > 155 and pos.Z <= 130 then
		return ZONE_METAS.ZONE2
	elseif pos.X < 0 and pos.Z > 145 then
		return ZONE_METAS.ZONE3
	elseif pos.X >= 0 and pos.Z > 145 then
		return ZONE_METAS.ZONE4
	end
	return ZONE_METAS.PIT
end

local function _initZoneBannerHud(screenGui: ScreenGui): ()
	-- Compact non-overlapping Zone Indicator Pill directly below NavTileGrid (Y=412..438, safe on 1920x1080 & 1920x477)
	local pill = Instance.new("Frame")
	pill.Name = "ZoneIndicatorPill"
	pill.Size = UDim2.fromOffset(182, 26)
	pill.Position = UDim2.fromOffset(14, 412)
	pill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	pill.BackgroundTransparency = 0.08
	pill.ZIndex = 12
	pill.Parent = screenGui
	Instance.new("UICorner", pill).CornerRadius = UiTheme.RADII.SM

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	pillStroke.Thickness = UiTheme.STROKES.HAIRLINE
	pillStroke.Transparency = 0.2
	pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pillStroke.Parent = pill

	local pillLabel = Instance.new("TextLabel")
	pillLabel.Name = "ZonePillLabel"
	pillLabel.Size = UDim2.new(1, -14, 1, 0)
	pillLabel.Position = UDim2.fromOffset(7, 0)
	pillLabel.BackgroundTransparency = 1
	pillLabel.Font = Enum.Font.GothamBold
	pillLabel.TextSize = 11
	pillLabel.TextScaled = false
	pillLabel.TextXAlignment = Enum.TextXAlignment.Left
	pillLabel.TextTruncate = Enum.TextTruncate.AtEnd
	pillLabel.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	pillLabel.Text = ZONE_METAS.CITADEL.shortLabel
	pillLabel.ZIndex = 13
	pillLabel.Parent = pill

	-- Sleek animated slide-in Zone Banner on zone transition
	local banner = Instance.new("Frame")
	banner.Name = "ZoneTransitionBanner"
	banner.Size = UDim2.fromOffset(320, 50)
	banner.Position = UDim2.new(0.5, -160, 0, 132)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	banner.BackgroundTransparency = 0.06
	banner.Visible = false
	banner.ZIndex = 24
	banner.Parent = screenGui
	UiTheme.stylePanel(banner, UiTheme.COLORS.ACCENT_CYAN, 10)

	local bannerScale = Instance.new("UIScale")
	bannerScale.Scale = 0.92
	bannerScale.Parent = banner

	local bannerStroke = banner:FindFirstChildOfClass("UIStroke")

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "ZoneTitle"
	titleLbl.Size = UDim2.new(1, -24, 0, 24)
	titleLbl.Position = UDim2.fromOffset(12, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.TextSize = 16
	titleLbl.TextScaled = false
	titleLbl.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	titleLbl.Text = ""
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.ZIndex = 25
	titleLbl.Parent = banner

	local subLbl = Instance.new("TextLabel")
	subLbl.Name = "ZoneSubtitle"
	subLbl.Size = UDim2.new(1, -24, 0, 18)
	subLbl.Position = UDim2.fromOffset(12, 31)
	subLbl.BackgroundTransparency = 1
	subLbl.Font = Enum.Font.GothamBold
	subLbl.TextSize = 11
	subLbl.TextScaled = false
	subLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
	subLbl.Text = ""
	subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	subLbl.ZIndex = 25
	subLbl.Parent = banner

	local currentZoneId = ""
	local bannerToken = 0

	local function _showZoneBanner(meta: ZoneMeta): ()
		bannerToken += 1
		local myToken = bannerToken

		pillLabel.Text = meta.shortLabel
		pillLabel.TextColor3 = meta.accent
		pillStroke.Color = meta.accent

		titleLbl.Text = "◆ " .. meta.name
		titleLbl.TextColor3 = meta.accent
		subLbl.Text = meta.subtitle
		if bannerStroke then
			bannerStroke.Color = meta.accent
		end

		banner.Position = UDim2.new(0.5, -160, 0, 112)
		banner.BackgroundTransparency = 0.35
		bannerScale.Scale = 0.92
		banner.Visible = true

		TweenService
			:Create(banner, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, -160, 0, 132),
				BackgroundTransparency = 0.06,
			})
			:Play()
		TweenService
			:Create(
				bannerScale,
				TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					Scale = 1.0,
				}
			)
			:Play()

		task.delay(1.8, function()
			if bannerToken ~= myToken or not banner.Parent then
				return
			end
			local outTween = TweenService:Create(
				banner,
				TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{
					Position = UDim2.new(0.5, -160, 0, 112),
					BackgroundTransparency = 1,
				}
			)
			outTween:Play()
			outTween.Completed:Once(function()
				if bannerToken == myToken then
					banner.Visible = false
				end
			end)
		end)
	end

	task.spawn(function()
		while screenGui.Parent do
			local char = _localPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			if hrp and hrp:IsA("BasePart") then
				local meta = _resolveZoneMeta(hrp.Position)
				if meta.id ~= currentZoneId then
					local wasEmpty = currentZoneId == ""
					currentZoneId = meta.id
					if wasEmpty then
						pillLabel.Text = meta.shortLabel
						pillLabel.TextColor3 = meta.accent
						pillStroke.Color = meta.accent
					else
						_showZoneBanner(meta)
					end
				end
			end
			task.wait(0.25)
		end
	end)
end

local function _resolveHazardDeathInfo(payload: any): (string, Color3)
	local raw = ""
	if type(payload) == "string" then
		raw = payload
	elseif type(payload) == "table" then
		raw = tostring(payload.kind or payload.reason or payload.label or "")
	end
	local lower = string.lower(raw)
	if
		string.find(lower, "molten", 1, true)
		or string.find(lower, "slag", 1, true)
		or string.find(lower, "lava", 1, true)
		or string.find(lower, "verbrannt", 1, true)
	then
		return "VERBRANNT IN MOLTEN SLAG", Color3.fromRGB(255, 92, 36)
	elseif
		string.find(lower, "volt", 1, true)
		or string.find(lower, "electric", 1, true)
		or string.find(lower, "spannung", 1, true)
		or string.find(lower, "reactor", 1, true)
	then
		return "HOCHSPANNUNGS-SCHLAG", Color3.fromRGB(64, 224, 255)
	elseif
		string.find(lower, "barrier", 1, true)
		or string.find(lower, "sicherheits", 1, true)
		or string.find(lower, "laser", 1, true)
	then
		return "SICHERHEITSBARRIERE", Color3.fromRGB(245, 68, 78)
	elseif
		string.find(lower, "acid", 1, true)
		or string.find(lower, "saeure", 1, true)
		or string.find(lower, "toxic", 1, true)
	then
		return "SÄURE-TOD", Color3.fromRGB(110, 240, 85)
	end
	return "ABGRUND", UiTheme.COLORS.ACCENT_MAGENTA
end

local function _initHazardDeathOverlay(screenGui: ScreenGui): ()
	local vignette = Instance.new("Frame")
	vignette.Name = "HazardDeathVignette"
	vignette.Size = UDim2.fromScale(1, 1)
	vignette.BackgroundColor3 = Color3.fromRGB(220, 40, 40)
	vignette.BackgroundTransparency = 1
	vignette.BorderSizePixel = 0
	vignette.Visible = false
	vignette.ZIndex = 48
	vignette.Parent = screenGui

	local card = Instance.new("Frame")
	card.Name = "HazardDeathBanner"
	card.Size = UDim2.fromOffset(460, 74)
	card.Position = UDim2.fromScale(0.5, 0.42)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	card.BackgroundTransparency = 0.08
	card.Visible = false
	card.ZIndex = 49
	card.Parent = screenGui
	UiTheme.stylePanel(card, UiTheme.COLORS.ACCENT_DANGER, 12)

	local cardScale = Instance.new("UIScale")
	cardScale.Scale = 0.86
	cardScale.Parent = card

	local cardStroke = card:FindFirstChildOfClass("UIStroke")

	local deathTitle = Instance.new("TextLabel")
	deathTitle.Name = "DeathTitle"
	deathTitle.Size = UDim2.new(1, -24, 0, 32)
	deathTitle.Position = UDim2.fromOffset(12, 10)
	deathTitle.BackgroundTransparency = 1
	deathTitle.Font = Enum.Font.GothamBlack
	deathTitle.TextSize = 20
	deathTitle.TextScaled = false
	deathTitle.TextColor3 = UiTheme.COLORS.ACCENT_DANGER
	deathTitle.Text = "⚡ GEFAHRENTOD"
	deathTitle.TextTruncate = Enum.TextTruncate.AtEnd
	deathTitle.ZIndex = 50
	deathTitle.Parent = card

	local deathSub = Instance.new("TextLabel")
	deathSub.Name = "DeathSub"
	deathSub.Size = UDim2.new(1, -24, 0, 18)
	deathSub.Position = UDim2.fromOffset(12, 44)
	deathSub.BackgroundTransparency = 1
	deathSub.Font = Enum.Font.GothamBold
	deathSub.TextSize = 12
	deathSub.TextScaled = false
	deathSub.TextColor3 = UiTheme.COLORS.TEXT_DIM
	deathSub.Text = "NOTFALL-TELEPORT ZURÜCK ZUM DOCK..."
	deathSub.TextTruncate = Enum.TextTruncate.AtEnd
	deathSub.ZIndex = 50
	deathSub.Parent = card

	local deathToken = 0

	local function _fadeOutOverlay(): ()
		if not vignette.Visible and not card.Visible then
			return
		end
		deathToken += 1
		local myToken = deathToken
		local vTween = TweenService:Create(
			vignette,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				BackgroundTransparency = 1,
			}
		)
		vTween:Play()
		local cTween = TweenService:Create(
			card,
			TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{
				BackgroundTransparency = 1,
			}
		)
		cTween:Play()
		TweenService
			:Create(
				cardScale,
				TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{
					Scale = 0.92,
				}
			)
			:Play()
		cTween.Completed:Once(function()
			if deathToken == myToken then
				vignette.Visible = false
				card.Visible = false
			end
		end)
	end

	local function _triggerOverlay(payload: any): ()
		deathToken += 1
		local myToken = deathToken
		local titleText, accent = _resolveHazardDeathInfo(payload)

		vignette.BackgroundColor3 = accent
		vignette.BackgroundTransparency = 0.42
		vignette.Visible = true

		deathTitle.Text = "⚡ " .. titleText
		deathTitle.TextColor3 = accent
		if cardStroke then
			cardStroke.Color = accent
		end
		card.BackgroundTransparency = 0.08
		cardScale.Scale = 0.85
		card.Visible = true

		TweenService
			:Create(
				vignette,
				TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = 0.72,
				}
			)
			:Play()
		TweenService
			:Create(
				cardScale,
				TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					Scale = 1.0,
				}
			)
			:Play()

		task.delay(3.5, function()
			if deathToken == myToken then
				_fadeOutOverlay()
			end
		end)
	end

	_localPlayer.CharacterAdded:Connect(function()
		_fadeOutOverlay()
	end)

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
		if not remotesFolder then
			return
		end
		local function _hookRemote(inst: Instance): ()
			if inst.Name == "HazardDeathFx" and inst:IsA("RemoteEvent") then
				inst.OnClientEvent:Connect(_triggerOverlay)
			end
		end
		local existing = remotesFolder:FindFirstChild("HazardDeathFx")
		if existing then
			_hookRemote(existing)
		else
			remotesFolder.ChildAdded:Connect(_hookRemote)
		end
	end)
end

local _qaOpenExclusiveFn: ((string) -> ())? = nil
local _qaModalConn: RBXScriptConnection? = nil
local _coreExtractionConns: { RBXScriptConnection } = {}
local _coreExtractionPulseTween: Tween? = nil
local _bossCounterBanner: TextLabel? = nil
local _bossCounterConns: { RBXScriptConnection } = {}
local _bossCounterPulseTween: Tween? = nil

local function _normalizeQaModalName(raw: any): string
	if typeof(raw) ~= "string" then
		return ""
	end
	if raw == "SkillTree" or raw == "Skills" then
		return "Skills"
	end
	return raw
end

local function _formatCashDot(amount: number): string
	local n = math.max(0, math.floor(amount))
	local s = tostring(n)
	local out = s
	while true do
		local replaced, count = string.gsub(out, "^(-?%d+)(%d%d%d)", "%1.%2")
		out = replaced
		if count == 0 then
			break
		end
	end
	return out
end

local function _initQaModalListener(): ()
	if _qaModalConn then
		_qaModalConn:Disconnect()
		_qaModalConn = nil
	end

	local function _applyQaModal(): ()
		if _qaOpenExclusiveFn then
			_qaOpenExclusiveFn(_normalizeQaModalName(_localPlayer:GetAttribute("QAOpenModal")))
		end
	end

	_qaModalConn = _localPlayer:GetAttributeChangedSignal("QAOpenModal"):Connect(_applyQaModal)
	local initial = _localPlayer:GetAttribute("QAOpenModal")
	if typeof(initial) == "string" and initial ~= "" then
		_applyQaModal()
	end
end

function MainHud.openModalForTest(modalName: string?): ()
	local normalized = _normalizeQaModalName(modalName)
	_localPlayer:SetAttribute("QAOpenModal", modalName or "")
	if _qaOpenExclusiveFn then
		_qaOpenExclusiveFn(normalized)
	end
end

local function _initCoreExtractionHud(screenGui: ScreenGui): ()
	for _, conn in ipairs(_coreExtractionConns) do
		conn:Disconnect()
	end
	table.clear(_coreExtractionConns)
	if _coreExtractionPulseTween then
		_coreExtractionPulseTween:Cancel()
		_coreExtractionPulseTween = nil
	end

	local pill = Instance.new("Frame")
	pill.Name = "CoreExtractionPill"
	pill.Size = UDim2.fromOffset(240, 30)
	-- links unter Geld (PC) bzw. unter den Knoepfen (Handy), die Mitte bleibt frei
	pill.Position = UDim2.fromOffset(
		10,
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 258 else 142
	)
	pill.BackgroundColor3 = Color3.fromRGB(14, 24, 34)
	pill.BackgroundTransparency = 0.06
	pill.Visible = false
	pill.ZIndex = 24
	pill.Parent = screenGui
	UiTheme.stylePanel(pill, UiTheme.COLORS.ACCENT_GOLD, 8)

	local stroke = pill:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Thickness = 1.8
		stroke.Transparency = 0.08
	end

	local label = Instance.new("TextLabel")
	label.Name = "CoreExtractionLabel"
	label.Size = UDim2.new(1, -18, 1, 0)
	label.Position = UDim2.fromOffset(9, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	label.Text = "◆ KERN!"
	do
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 12
		limit.MinTextSize = 9
		limit.Parent = label
	end
	label.ZIndex = 25
	label.Parent = pill

	local function _getDockSellPos(dockIndex: number): Vector3?
		if dockIndex <= 0 then
			return nil
		end
		local arena = Workspace:FindFirstChild("ScrapTitanArena")
		local dockModel = if arena
			then arena:FindFirstChild("Dock_" .. tostring(dockIndex))
			else nil
		local sellZone = if dockModel then dockModel:FindFirstChild("SellZone") else nil
		if sellZone and sellZone:IsA("BasePart") then
			return sellZone.Position
		end
		return nil
	end

	local function _updateText(): ()
		local carrying = _localPlayer:GetAttribute("CarryingCore") == true
		if not carrying then
			if pill.Visible then
				pill.Visible = false
				if _coreExtractionPulseTween then
					_coreExtractionPulseTween:Cancel()
					_coreExtractionPulseTween = nil
				end
			end
			return
		end

		local dockAttr = _localPlayer:GetAttribute("DockIndex")
		local dockIndex = if typeof(dockAttr) == "number" then math.floor(dockAttr) else 0
		local valAttr = _localPlayer:GetAttribute("CarriedCoreValue")
		local coreValue = if typeof(valAttr) == "number" then math.floor(valAttr) else 0

		local distText = ""
		local char = _localPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local sellPos = _getDockSellPos(dockIndex)
		if hrp and hrp:IsA("BasePart") and sellPos then
			local dist = math.max(0, math.round((sellPos - hrp.Position).Magnitude))
			distText = string.format(" (%dm)", dist)
		end

		local dockStr = if dockIndex > 0 then string.format("Dock%s", distText) else "Dock"
		label.Text =
			string.format("◆ KERN! Bring ihn zum %s · +$%s", dockStr, _formatCashDot(coreValue))

		if not pill.Visible then
			pill.Visible = true
			if stroke and not _coreExtractionPulseTween then
				local tw = TweenService:Create(
					stroke,
					TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Transparency = 0.45 }
				)
				_coreExtractionPulseTween = tw
				tw:Play()
			end
		end
	end

	_updateText()
	table.insert(
		_coreExtractionConns,
		_localPlayer:GetAttributeChangedSignal("CarryingCore"):Connect(_updateText)
	)
	table.insert(
		_coreExtractionConns,
		_localPlayer:GetAttributeChangedSignal("CarriedCoreValue"):Connect(_updateText)
	)
	table.insert(
		_coreExtractionConns,
		_localPlayer:GetAttributeChangedSignal("DockIndex"):Connect(_updateText)
	)

	local accum = 0
	table.insert(
		_coreExtractionConns,
		RunService.Heartbeat:Connect(function(dt: number)
			if not pill.Visible then
				return
			end
			accum += dt
			if accum >= 0.15 then
				accum = 0
				_updateText()
			end
		end)
	)
end

local function _initBossCounterBanner(screenGui: ScreenGui, onLayoutNeeded: (() -> ())?): ()
	for _, conn in ipairs(_bossCounterConns) do
		conn:Disconnect()
	end
	table.clear(_bossCounterConns)
	if _bossCounterPulseTween then
		_bossCounterPulseTween:Cancel()
		_bossCounterPulseTween = nil
	end

	local banner = Instance.new("TextLabel")
	banner.Name = "BossCounterBanner"
	banner.Size = UDim2.fromOffset(440, 24)
	banner.Position = UDim2.new(0.5, -220, 0, 140)
	banner.BackgroundColor3 = Color3.fromRGB(16, 36, 52)
	banner.BackgroundTransparency = 0.08
	banner.Text = "⚡ VOLLTREFFER ×2.5!"
	banner.TextColor3 = Color3.fromRGB(255, 224, 110)
	banner.TextScaled = false
	banner.TextSize = 12
	banner.TextTruncate = Enum.TextTruncate.AtEnd
	banner.Font = Enum.Font.GothamBlack
	banner.ZIndex = 13
	banner.Visible = false
	banner.Parent = screenGui
	UiTheme.stylePanel(banner, UiTheme.COLORS.ACCENT_GOLD, 6)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = banner

	local stroke = banner:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Thickness = 2
		stroke.Transparency = 0.06
	end

	_bossCounterBanner = banner

	local function _syncBanner(): ()
		if not banner.Parent then
			return
		end
		local untilRaw = Workspace:GetAttribute("BossCounterWindowUntil")
		local untilClock = if typeof(untilRaw) == "number" then untilRaw else 0
		local rem = untilClock - os.clock()
		if rem > 0.05 then
			banner.Text = string.format("⚡ VOLLTREFFER ×2.5! (%.1fs)", rem)
			if not banner.Visible then
				banner.Visible = true
				if stroke and not _bossCounterPulseTween then
					local tw = TweenService:Create(
						stroke,
						TweenInfo.new(
							0.45,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
						{ Transparency = 0.45 }
					)
					_bossCounterPulseTween = tw
					tw:Play()
				end
				if onLayoutNeeded then
					onLayoutNeeded()
				end
			end
		else
			if banner.Visible then
				banner.Visible = false
				if _bossCounterPulseTween then
					_bossCounterPulseTween:Cancel()
					_bossCounterPulseTween = nil
				end
				if onLayoutNeeded then
					onLayoutNeeded()
				end
			end
		end
	end

	_syncBanner()
	table.insert(
		_bossCounterConns,
		Workspace:GetAttributeChangedSignal("BossCounterWindowUntil"):Connect(_syncBanner)
	)

	local accum = 0
	table.insert(
		_bossCounterConns,
		RunService.Heartbeat:Connect(function(dt: number)
			if not banner.Visible then
				return
			end
			accum += dt
			if accum >= 0.1 then
				accum = 0
				_syncBanner()
			end
		end)
	)
end

local _fastTravelModal: { shell: UiTheme.ModalHandle, open: () -> () }? = nil
local _fastTravelKeyConn: RBXScriptConnection? = nil
local _raidTrackerFrame: Frame? = nil
local _raidTrackerConns: { RBXScriptConnection } = {}
local _raidMvpConns: { RBXScriptConnection } = {}

local function _initFastTravelHud(screenGui: ScreenGui, openExclusive: (string) -> ()): ()
	if _fastTravelKeyConn then
		_fastTravelKeyConn:Disconnect()
		_fastTravelKeyConn = nil
	end

	_fastTravelModal = FastTravelModal.create(screenGui)

	local mapBtn = Instance.new("TextButton")
	mapBtn.Name = "FastTravelMapBtn"
	mapBtn.Size = UDim2.fromOffset(72, 46)
	mapBtn.Position = UDim2.new(1, -398, 0, 12)
	mapBtn.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	mapBtn.BackgroundTransparency = 0.12
	mapBtn.AutoButtonColor = false
	mapBtn.Text = "⚡ MAP"
	mapBtn.TextSize = 12
	mapBtn.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	mapBtn.Font = Enum.Font.GothamBlack
	mapBtn.TextTruncate = Enum.TextTruncate.AtEnd
	mapBtn.ZIndex = 12
	mapBtn.Parent = screenGui
	Instance.new("UICorner", mapBtn).CornerRadius = UiTheme.RADII.MD

	local mapStroke = Instance.new("UIStroke")
	mapStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	mapStroke.Thickness = UiTheme.STROKES.HAIRLINE
	mapStroke.Transparency = 0.25
	mapStroke.Parent = mapBtn
	UiTheme.addButtonJuice(mapBtn)

	mapBtn.Activated:Connect(function()
		if _fastTravelModal and _fastTravelModal.shell.isVisible() then
			_fastTravelModal.shell.setVisible(false)
		else
			openExclusive("FastTravel")
		end
	end)

	_fastTravelKeyConn = UserInputService.InputBegan:Connect(
		function(input: InputObject, gameProcessed: boolean)
			if gameProcessed or not screenGui.Parent then
				return
			end
			if input.KeyCode == Enum.KeyCode.M then
				if _fastTravelModal and _fastTravelModal.shell.isVisible() then
					_fastTravelModal.shell.setVisible(false)
				else
					openExclusive("FastTravel")
				end
			end
		end
	)
end

local _droneFusionModal: { shell: UiTheme.ModalHandle, open: () -> () }? = nil

local function _initDroneFusionHud(screenGui: ScreenGui, openExclusive: (string) -> ()): ()
	_droneFusionModal = DroneFusionModal.create(screenGui)

	local droneBtn = Instance.new("TextButton")
	droneBtn.Name = "DroneFusionBtn"
	droneBtn.Size = UDim2.fromOffset(90, 26)
	droneBtn.Position = UDim2.new(1, -392, 0, 66)
	droneBtn.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	droneBtn.BackgroundTransparency = 0.12
	droneBtn.AutoButtonColor = false
	droneBtn.Text = "◆ DRONE"
	droneBtn.TextSize = 12
	droneBtn.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	droneBtn.Font = Enum.Font.GothamBlack
	droneBtn.TextTruncate = Enum.TextTruncate.AtEnd
	droneBtn.ZIndex = 12
	droneBtn.Parent = screenGui
	Instance.new("UICorner", droneBtn).CornerRadius = UiTheme.RADII.MD

	local droneStroke = Instance.new("UIStroke")
	droneStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	droneStroke.Thickness = UiTheme.STROKES.HAIRLINE
	droneStroke.Transparency = 0.25
	droneStroke.Parent = droneBtn
	UiTheme.addButtonJuice(droneBtn)

	droneBtn.Activated:Connect(function()
		if _droneFusionModal and _droneFusionModal.shell.isVisible() then
			_droneFusionModal.shell.setVisible(false)
		else
			openExclusive("DroneFusion")
		end
	end)
end

local _serverOverdriveConn: RBXScriptConnection? = nil
local _serverOverdriveTickConn: RBXScriptConnection? = nil

local function _initServerOverdriveHud(screenGui: ScreenGui): ()
	if _serverOverdriveConn then
		_serverOverdriveConn:Disconnect()
		_serverOverdriveConn = nil
	end
	if _serverOverdriveTickConn then
		_serverOverdriveTickConn:Disconnect()
		_serverOverdriveTickConn = nil
	end

	local banner = Instance.new("Frame")
	banner.Name = "ServerOverdriveBanner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 52)
	banner.Size = UDim2.fromOffset(490, 38)
	banner.BackgroundColor3 = Color3.fromRGB(14, 20, 30)
	banner.BackgroundTransparency = 0.06
	banner.Visible = false
	banner.ZIndex = 24
	banner.Parent = screenGui
	Instance.new("UICorner", banner).CornerRadius = UiTheme.RADII.MD

	local bannerGrad = Instance.new("UIGradient")
	bannerGrad.Color = ColorSequence.new(Color3.fromRGB(36, 30, 14), Color3.fromRGB(12, 34, 46))
	bannerGrad.Parent = banner

	local bannerStroke = Instance.new("UIStroke")
	bannerStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	bannerStroke.Thickness = UiTheme.STROKES.ACCENT
	bannerStroke.Transparency = 0.1
	bannerStroke.Parent = banner

	local bannerLabel = Instance.new("TextLabel")
	bannerLabel.Name = "BannerLabel"
	bannerLabel.Size = UDim2.new(1, -24, 1, 0)
	bannerLabel.Position = UDim2.fromOffset(12, 0)
	bannerLabel.BackgroundTransparency = 1
	bannerLabel.Font = Enum.Font.GothamBlack
	bannerLabel.TextSize = 14
	bannerLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	bannerLabel.Text = "★ SERVER OVERDRIVE! +50%% LUCK"
	bannerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	bannerLabel.ZIndex = 25
	bannerLabel.Parent = banner

	local pill = Instance.new("Frame")
	pill.Name = "ServerOverdrivePill"
	pill.AnchorPoint = Vector2.new(0, 1)
	pill.Size = UDim2.fromOffset(230, 26)
	pill.Position = UDim2.new(0, 224, 1, -14)
	pill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	pill.BackgroundTransparency = 0.08
	pill.Visible = false
	pill.ZIndex = 13
	pill.Parent = screenGui
	Instance.new("UICorner", pill).CornerRadius = UiTheme.RADII.MD

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	pillStroke.Thickness = UiTheme.STROKES.ACCENT
	pillStroke.Transparency = 0.15
	pillStroke.Parent = pill

	local pillLabel = Instance.new("TextLabel")
	pillLabel.Name = "PillLabel"
	pillLabel.Size = UDim2.new(1, -16, 1, 0)
	pillLabel.Position = UDim2.fromOffset(8, 0)
	pillLabel.BackgroundTransparency = 1
	pillLabel.Font = Enum.Font.GothamBlack
	pillLabel.TextSize = 12
	pillLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	pillLabel.Text = "★ OVERDRIVE +50%% LUCK"
	pillLabel.TextTruncate = Enum.TextTruncate.AtEnd
	pillLabel.ZIndex = 14
	pillLabel.Parent = pill

	local overdriveEndsAt = 0
	local bannerHideAt = 0

	local okRemote, overdriveRemote = pcall(Remotes.get, "ServerOverdriveFx")
	if okRemote and overdriveRemote and overdriveRemote:IsA("RemoteEvent") then
		_serverOverdriveConn = overdriveRemote.OnClientEvent:Connect(function(payload: any)
			if type(payload) ~= "table" then
				return
			end
			if payload.active == true then
				local remaining = if type(payload.remainingSeconds) == "number"
					then math.max(1, payload.remainingSeconds)
					else 30
				local activator = if type(payload.activatorName) == "string"
						and payload.activatorName ~= ""
					then payload.activatorName
					else "SPIELER"
				overdriveEndsAt = os.clock() + remaining
				bannerHideAt = os.clock() + 5.0
				bannerLabel.Text = string.format(
					"★ %s AKTIVIERTE SERVER OVERDRIVE! +50%% LUCK",
					string.upper(activator)
				)
				banner.Visible = true
				pillLabel.Text = string.format("★ OVERDRIVE +50%% LUCK (%.0fs)", remaining)
				pill.Visible = true
			else
				overdriveEndsAt = 0
				bannerHideAt = 0
				banner.Visible = false
				pill.Visible = false
			end
		end)
	end

	_serverOverdriveTickConn = RunService.Heartbeat:Connect(function()
		if not screenGui.Parent then
			return
		end
		local now = os.clock()
		if banner.Visible and now >= bannerHideAt then
			banner.Visible = false
		end
		if pill.Visible then
			local remaining = overdriveEndsAt - now
			if remaining <= 0 then
				pill.Visible = false
				overdriveEndsAt = 0
			else
				pillLabel.Text = string.format("★ OVERDRIVE +50%% LUCK (%.0fs)", remaining)
			end
		end
	end)
end

local _volatileHudConns: { RBXScriptConnection } = {}
local _serverBountyHudConns: { RBXScriptConnection } = {}

local function _initVolatileCargoHud(screenGui: ScreenGui): ()
	for _, conn in ipairs(_volatileHudConns) do
		conn:Disconnect()
	end
	table.clear(_volatileHudConns)

	local chip = Instance.new("Frame")
	chip.Name = "VolatileCargoChip"
	chip.AnchorPoint = Vector2.new(0, 0)
	chip.Position = UDim2.fromOffset(220, 258)
	chip.Size = UDim2.fromOffset(196, 30)
	chip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	chip.BackgroundTransparency = 0.08
	chip.Visible = false
	chip.ZIndex = 13
	chip.Parent = screenGui
	Instance.new("UICorner", chip).CornerRadius = UiTheme.RADII.MD

	local chipStroke = Instance.new("UIStroke")
	chipStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	chipStroke.Thickness = UiTheme.STROKES.ACCENT
	chipStroke.Transparency = 0.15
	chipStroke.Parent = chip

	local chipLabel = Instance.new("TextLabel")
	chipLabel.Name = "ChipLabel"
	chipLabel.Size = UDim2.new(1, -16, 1, 0)
	chipLabel.Position = UDim2.fromOffset(8, 0)
	chipLabel.BackgroundTransparency = 1
	chipLabel.Font = Enum.Font.GothamBlack
	chipLabel.TextSize = 12
	chipLabel.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	chipLabel.Text = "⚡ VOLATILE: $0 (1.0×)"
	chipLabel.TextTruncate = Enum.TextTruncate.AtEnd
	chipLabel.ZIndex = 14
	chipLabel.Parent = chip

	local banner = Instance.new("Frame")
	banner.Name = "ExtractionJackpotBanner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 154)
	banner.Size = UDim2.fromOffset(470, 40)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	banner.BackgroundTransparency = 0.06
	banner.Visible = false
	banner.ZIndex = 24
	banner.Parent = screenGui
	Instance.new("UICorner", banner).CornerRadius = UiTheme.RADII.MD

	local bannerStroke = Instance.new("UIStroke")
	bannerStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	bannerStroke.Thickness = UiTheme.STROKES.ACCENT
	bannerStroke.Transparency = 0.1
	bannerStroke.Parent = banner

	local bannerLabel = Instance.new("TextLabel")
	bannerLabel.Name = "BannerLabel"
	bannerLabel.Size = UDim2.new(1, -24, 1, 0)
	bannerLabel.Position = UDim2.fromOffset(12, 0)
	bannerLabel.BackgroundTransparency = 1
	bannerLabel.Font = Enum.Font.GothamBlack
	bannerLabel.TextSize = 14
	bannerLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	bannerLabel.Text = "★ EXTRAHIERT! +$0 (1.00×)!"
	bannerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	bannerLabel.ZIndex = 25
	bannerLabel.Parent = banner

	local function _refreshChip(): ()
		local cash = (_localPlayer:GetAttribute("VolatileCargoCash") :: number?) or 0
		local mult = (_localPlayer:GetAttribute("VolatileZoneMult") :: number?)
			or (_localPlayer:GetAttribute("VolatileCargoMult") :: number?)
			or 1.0
		local qaForce = _localPlayer:GetAttribute("QAForceVolatileHud") == true
		local show = (cash > 0 and not FeatureFlags.NEW_HUD) or qaForce
		chip.Visible = show
		if not show then
			return
		end

		local accent = UiTheme.COLORS.ACCENT_CYAN
		if mult >= 2.0 or cash >= 1000 then
			accent = UiTheme.COLORS.ACCENT_GOLD
		elseif mult >= 1.5 or cash >= 500 then
			accent = UiTheme.COLORS.ACCENT_MAGENTA
		elseif mult >= 1.2 or cash >= 200 then
			accent = UiTheme.COLORS.ACCENT_AMBER
		end

		chipStroke.Color = accent
		chipLabel.TextColor3 = accent
		chipLabel.Text = string.format("⚡ VOLATILE: $%d (%.1f×)", math.floor(cash), mult)
	end

	_refreshChip()
	table.insert(
		_volatileHudConns,
		_localPlayer:GetAttributeChangedSignal("VolatileCargoCash"):Connect(_refreshChip)
	)
	table.insert(
		_volatileHudConns,
		_localPlayer:GetAttributeChangedSignal("VolatileZoneMult"):Connect(_refreshChip)
	)
	table.insert(
		_volatileHudConns,
		_localPlayer:GetAttributeChangedSignal("QAForceVolatileHud"):Connect(_refreshChip)
	)

	local bannerHideAt = 0
	local okRemote, jackpotRemote = pcall(Remotes.get, "ExtractionJackpotFx")
	if okRemote and jackpotRemote and jackpotRemote:IsA("RemoteEvent") then
		table.insert(
			_volatileHudConns,
			jackpotRemote.OnClientEvent:Connect(function(payload: any)
				if type(payload) ~= "table" then
					return
				end
				if payload.player ~= nil and payload.player ~= _localPlayer then
					return
				end
				local amount = if type(payload.amount) == "number"
					then math.floor(payload.amount)
					else 0
				local mult = if type(payload.multiplier) == "number"
					then payload.multiplier
					else 1.0
				bannerLabel.Text = string.format("★ EXTRAHIERT! +$%d (%.2f×)!", amount, mult)
				bannerHideAt = os.clock() + 4.2
				banner.Visible = true
			end)
		)
	end

	table.insert(
		_volatileHudConns,
		RunService.Heartbeat:Connect(function()
			if not screenGui.Parent then
				return
			end
			if banner.Visible and os.clock() >= bannerHideAt then
				banner.Visible = false
			end
		end)
	)
end

local function _initServerBountyHud(screenGui: ScreenGui): ()
	for _, conn in ipairs(_serverBountyHudConns) do
		conn:Disconnect()
	end
	table.clear(_serverBountyHudConns)

	local chip = Instance.new("Frame")
	chip.Name = "ServerBountyChip"
	chip.AnchorPoint = Vector2.new(0, 0)
	chip.Position = UDim2.fromOffset(220, 206)
	chip.Size = UDim2.fromOffset(196, 46)
	chip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	chip.BackgroundTransparency = 0.08
	chip.Visible = false
	chip.ZIndex = 13
	chip.Parent = screenGui
	Instance.new("UICorner", chip).CornerRadius = UiTheme.RADII.MD

	local chipStroke = Instance.new("UIStroke")
	chipStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	chipStroke.Thickness = UiTheme.STROKES.ACCENT
	chipStroke.Transparency = 0.15
	chipStroke.Parent = chip

	local line1 = Instance.new("TextLabel")
	line1.Name = "HeaderLabel"
	line1.Size = UDim2.new(1, -16, 0, 16)
	line1.Position = UDim2.fromOffset(8, 3)
	line1.BackgroundTransparency = 1
	line1.Font = Enum.Font.GothamBlack
	line1.TextSize = 11
	line1.TextXAlignment = Enum.TextXAlignment.Left
	line1.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	line1.Text = "★ SERVER BOUNTY · +$650"
	line1.TextTruncate = Enum.TextTruncate.AtEnd
	line1.ZIndex = 14
	line1.Parent = chip

	local line2 = Instance.new("TextLabel")
	line2.Name = "ProgressLabel"
	line2.Size = UDim2.new(1, -16, 0, 15)
	line2.Position = UDim2.fromOffset(8, 19)
	line2.BackgroundTransparency = 1
	line2.Font = Enum.Font.GothamBold
	line2.TextSize = 11
	line2.TextXAlignment = Enum.TextXAlignment.Left
	line2.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	line2.Text = "Bounty (0/6)"
	line2.TextTruncate = Enum.TextTruncate.AtEnd
	line2.ZIndex = 14
	line2.Parent = chip

	local barBg = Instance.new("Frame")
	barBg.Name = "ProgressBarBg"
	barBg.Size = UDim2.new(1, -16, 0, 4)
	barBg.Position = UDim2.fromOffset(8, 36)
	barBg.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 14
	barBg.Parent = chip
	Instance.new("UICorner", barBg).CornerRadius = UiTheme.RADII.SM

	local barFill = Instance.new("Frame")
	barFill.Name = "ProgressBarFill"
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 15
	barFill.Parent = barBg
	Instance.new("UICorner", barFill).CornerRadius = UiTheme.RADII.SM

	local banner = Instance.new("Frame")
	banner.Name = "ServerBountyBanner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 154)
	banner.Size = UDim2.fromOffset(470, 40)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	banner.BackgroundTransparency = 0.06
	banner.Visible = false
	banner.ZIndex = 24
	banner.Parent = screenGui
	Instance.new("UICorner", banner).CornerRadius = UiTheme.RADII.MD

	local bannerStroke = Instance.new("UIStroke")
	bannerStroke.Color = UiTheme.COLORS.ACCENT_SUCCESS
	bannerStroke.Thickness = UiTheme.STROKES.ACCENT
	bannerStroke.Transparency = 0.1
	bannerStroke.Parent = banner

	local bannerLabel = Instance.new("TextLabel")
	bannerLabel.Name = "BannerLabel"
	bannerLabel.Size = UDim2.new(1, -24, 1, 0)
	bannerLabel.Position = UDim2.fromOffset(12, 0)
	bannerLabel.BackgroundTransparency = 1
	bannerLabel.Font = Enum.Font.GothamBlack
	bannerLabel.TextSize = 14
	bannerLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	bannerLabel.Text = "★ SERVER BOUNTY ERFÜLLT! +$650"
	bannerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	bannerLabel.ZIndex = 25
	bannerLabel.Parent = banner

	local bannerHideAt = 0
	local popups =
		require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("PopupQueue"))

	local function _applyState(
		title: string,
		progress: number,
		target: number,
		rewardCash: number,
		completed: boolean
	): ()
		if title == "" or target <= 0 then
			chip.Visible = false
			return
		end
		chip.Visible = true
		line1.Text = string.format("★ SERVER BOUNTY · +$%d", math.floor(rewardCash))
		line2.Text = string.format("%s (%d/%d)", title, math.floor(progress), math.floor(target))
		local ratio = math.clamp(progress / math.max(1, target), 0, 1)
		barFill.Size = UDim2.fromScale(ratio, 1)
		barFill.BackgroundColor3 = if completed
			then UiTheme.COLORS.ACCENT_SUCCESS
			else UiTheme.COLORS.ACCENT_CYAN
		chipStroke.Color = if completed
			then UiTheme.COLORS.ACCENT_SUCCESS
			else UiTheme.COLORS.ACCENT_GOLD

		if completed then
			popups.push(3.6, function()
				bannerLabel.Text =
					string.format("★ BOUNTY ERFÜLLT: %s (+$%d)!", title, math.floor(rewardCash))
				bannerHideAt = os.clock() + 3.6
				banner.Visible = true
			end)
		end
	end

	local initialTitle = Workspace:GetAttribute("ServerBountyTitle")
	local initialProgress = Workspace:GetAttribute("ServerBountyProgress")
	local initialTarget = Workspace:GetAttribute("ServerBountyTarget")
	local initialReward = Workspace:GetAttribute("ServerBountyReward")
	if
		type(initialTitle) == "string"
		and type(initialProgress) == "number"
		and type(initialTarget) == "number"
		and type(initialReward) == "number"
	then
		_applyState(initialTitle, initialProgress, initialTarget, initialReward, false)
	end

	local okRemote, bountyRemote = pcall(Remotes.get, "ServerBountySync")
	if okRemote and bountyRemote and bountyRemote:IsA("RemoteEvent") then
		table.insert(
			_serverBountyHudConns,
			bountyRemote.OnClientEvent:Connect(function(payload: any)
				if type(payload) ~= "table" then
					return
				end
				local title = if type(payload.title) == "string" then payload.title else ""
				local progress = if type(payload.progress) == "number" then payload.progress else 0
				local target = if type(payload.target) == "number" then payload.target else 1
				local rewardCash = if type(payload.rewardCash) == "number"
					then payload.rewardCash
					else 0
				local completed = payload.completed == true
				_applyState(title, progress, target, rewardCash, completed)
			end)
		)
	end

	table.insert(
		_serverBountyHudConns,
		RunService.Heartbeat:Connect(function()
			if not screenGui.Parent then
				return
			end
			if banner.Visible and os.clock() >= bannerHideAt then
				banner.Visible = false
			end
		end)
	)
end

local function _initRaidTrackerHud(screenGui: ScreenGui, onLayoutNeeded: (() -> ())?): ()
	for _, conn in ipairs(_raidTrackerConns) do
		conn:Disconnect()
	end
	table.clear(_raidTrackerConns)

	local frame = Instance.new("Frame")
	frame.Name = "RaidTrackerFrame"
	frame.Size = UDim2.fromOffset(240, 54)
	frame.Position = UDim2.new(1, -254, 0, 152)
	frame.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	frame.BackgroundTransparency = 0.08
	frame.Visible = false
	frame.ZIndex = 12
	frame.Parent = screenGui
	Instance.new("UICorner", frame).CornerRadius = UiTheme.RADII.MD

	local actionFeed = screenGui:FindFirstChild("ActionFeedFrame")
	if actionFeed and actionFeed:IsA("GuiObject") then
		actionFeed.ClipsDescendants = true
		actionFeed.Size = UDim2.fromOffset(250, 82)
	end

	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_GOLD
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 0.16
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = frame

	local headerLbl = Instance.new("TextLabel")
	headerLbl.Name = "RaidTrackerHeader"
	headerLbl.Size = UDim2.new(1, -16, 0, 18)
	headerLbl.Position = UDim2.fromOffset(8, 6)
	headerLbl.BackgroundTransparency = 1
	headerLbl.Font = Enum.Font.GothamBlack
	headerLbl.TextSize = 11
	headerLbl.TextXAlignment = Enum.TextXAlignment.Left
	headerLbl.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	headerLbl.Text = "★ RAID-SCHADEN"
	headerLbl.TextTruncate = Enum.TextTruncate.AtEnd
	headerLbl.ZIndex = 13
	headerLbl.Parent = frame

	local summaryLbl = Instance.new("TextLabel")
	summaryLbl.Name = "RaidTrackerSummary"
	summaryLbl.Size = UDim2.new(1, -16, 1, -28)
	summaryLbl.Position = UDim2.fromOffset(8, 24)
	summaryLbl.BackgroundTransparency = 1
	summaryLbl.Font = Enum.Font.GothamBold
	summaryLbl.TextSize = 11
	summaryLbl.TextXAlignment = Enum.TextXAlignment.Left
	summaryLbl.TextYAlignment = Enum.TextYAlignment.Top
	summaryLbl.TextWrapped = true
	summaryLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	summaryLbl.Text = ""
	summaryLbl.TextTruncate = Enum.TextTruncate.AtEnd
	summaryLbl.ZIndex = 13
	summaryLbl.Parent = frame

	_raidTrackerFrame = frame

	local function _syncRaidTracker(): ()
		local summaryAttr = Workspace:GetAttribute("RaidTopSummary")
		local totalAttr = Workspace:GetAttribute("RaidTotalDamage")
		local wasVisible = frame.Visible

		if type(summaryAttr) == "string" and summaryAttr ~= "" then
			summaryLbl.Text = summaryAttr
			if type(totalAttr) == "number" and totalAttr > 0 then
				headerLbl.Text = string.format("★ Dein Schaden: %s", _formatCashDot(totalAttr))
			else
				headerLbl.Text = "★ RAID-SCHADEN"
			end
			frame.Visible = true
		else
			summaryLbl.Text = ""
			frame.Visible = false
		end

		if wasVisible ~= frame.Visible and onLayoutNeeded then
			onLayoutNeeded()
		end
	end

	_syncRaidTracker()
	table.insert(
		_raidTrackerConns,
		Workspace:GetAttributeChangedSignal("RaidTopSummary"):Connect(_syncRaidTracker)
	)
	table.insert(
		_raidTrackerConns,
		Workspace:GetAttributeChangedSignal("RaidTotalDamage"):Connect(_syncRaidTracker)
	)
end

local function _initRaidMvpBanner(screenGui: ScreenGui): ()
	for _, conn in ipairs(_raidMvpConns) do
		conn:Disconnect()
	end
	table.clear(_raidMvpConns)

	local banner = Instance.new("Frame")
	banner.Name = "RaidMvpBanner"
	banner.Size = UDim2.fromOffset(420, 80)
	banner.Position = UDim2.new(0.5, -210, 1, -258)
	banner.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	banner.BackgroundTransparency = 0.06
	banner.Visible = false
	banner.ZIndex = 27
	banner.Parent = screenGui
	UiTheme.stylePanel(banner, UiTheme.COLORS.ACCENT_GOLD, 10)

	local bannerScale = Instance.new("UIScale")
	bannerScale.Scale = 0.86
	bannerScale.Parent = banner

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "RaidMvpTitle"
	titleLbl.Size = UDim2.new(1, -24, 0, 34)
	titleLbl.Position = UDim2.fromOffset(12, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.TextSize = 28
	titleLbl.TextScaled = false
	titleLbl.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	titleLbl.Text = ""
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.ZIndex = 28
	titleLbl.Parent = banner

	local subLbl = Instance.new("TextLabel")
	subLbl.Name = "RaidMvpSubtitle"
	subLbl.Size = UDim2.new(1, -24, 0, 28)
	subLbl.Position = UDim2.fromOffset(12, 44)
	subLbl.BackgroundTransparency = 1
	subLbl.Font = Enum.Font.GothamBold
	subLbl.TextSize = 20
	subLbl.TextScaled = false
	subLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	subLbl.Text = ""
	subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	subLbl.ZIndex = 28
	subLbl.Parent = banner

	local showToken = 0
	local function _showMvpBanner(titleText: string, subText: string): ()
		if not banner.Parent then
			return
		end
		showToken += 1
		local myToken = showToken

		titleLbl.Text = titleText
		subLbl.Text = subText

		-- schmale Schirme: schmaler und unter den Knoepfen SHOP und MEHR
		local narrow = screenGui.AbsoluteSize.X < 900
		local width = if narrow then 300 else 420
		local rest = if narrow then -168 else -258
		banner.Size = UDim2.fromOffset(width, 80)
		banner.Position = UDim2.new(0.5, -width / 2, 1, rest + 26)
		banner.BackgroundTransparency = 0.35
		bannerScale.Scale = 0.84
		banner.Visible = true

		TweenService
			:Create(banner, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, -width / 2, 1, rest),
				BackgroundTransparency = 0.06,
			})
			:Play()
		TweenService
			:Create(
				bannerScale,
				TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					Scale = 1.0,
				}
			)
			:Play()

		task.delay(3.6, function()
			if showToken ~= myToken or not banner.Parent then
				return
			end
			local outTween = TweenService:Create(
				banner,
				TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{
					Position = UDim2.new(0.5, -width / 2, 1, rest + 26),
					BackgroundTransparency = 1,
				}
			)
			outTween:Play()
			outTween.Completed:Once(function()
				if showToken == myToken then
					banner.Visible = false
				end
			end)
		end)
	end

	task.spawn(function()
		local folder = ReplicatedStorage:FindFirstChild("Remotes")
		if not folder then
			folder = ReplicatedStorage:WaitForChild("Remotes", 10)
		end
		if not folder or not banner.Parent then
			return
		end
		local remote = folder:FindFirstChild("RaidMvpBanner")
		if not remote then
			remote = folder:WaitForChild("RaidMvpBanner", 10)
		end
		if remote and remote:IsA("RemoteEvent") and banner.Parent then
			table.insert(
				_raidMvpConns,
				remote.OnClientEvent:Connect(function(payload: any)
					local titleText = "★ TITAN MVP — SIEG!"
					local subText = "★ TOP-SCHADEN IM RAID · +1 GRATIS-CRATE SPIN"
					if type(payload) == "string" and payload ~= "" then
						titleText = "★ TITAN MVP: " .. string.upper(payload)
					elseif type(payload) == "table" then
						local mvpName = tostring(
							payload.mvpName or payload.name or payload.displayName or "TITAN JAEGER"
						)
						-- der Server schickt mvpDamage/totalDamage und die Praemie je Sieger
						local total = tonumber(payload.totalDamage) or 0
						local dmgPct = if total > 0
							then 100 * (tonumber(payload.mvpDamage) or 0) / total
							else 0
						local winners = payload.winners
						local first = if type(winners) == "table" then winners[1] else nil
						local bonusCash = if type(first) == "table"
							then tonumber(first.bonusCash) or 0
							else 0
						titleText = string.format(
							"★ TITAN MVP: %s — %d%% Schaden! +$%s",
							string.upper(mvpName),
							math.round(dmgPct),
							_formatCashDot(bonusCash)
						)
						if type(payload.title) == "string" and payload.title ~= "" then
							titleText = payload.title
						end
						if type(payload.subtitle) == "string" and payload.subtitle ~= "" then
							subText = payload.subtitle
						elseif
							type(payload.topSummary) == "string" and payload.topSummary ~= ""
						then
							subText = payload.topSummary
						end
					end
					local popups = require(
						script.Parent.Parent:WaitForChild("controllers"):WaitForChild("PopupQueue")
					)
					popups.push(3.9, function()
						_showMvpBanner(titleText, subText)
					end)
				end)
			)
		end
	end)
end

local _bossPhaseHudConns: { RBXScriptConnection } = {}
local BOSS_PHASE_CHIP_TEXT: { string } = {
	"⚡ PHASE 1 // SIEGE",
	"⚡ PHASE 2 // SURGE",
	"⚡ PHASE 3 // MELTDOWN",
}

local function _initBossPhaseHud(screenGui: ScreenGui): ()
	for _, conn in ipairs(_bossPhaseHudConns) do
		conn:Disconnect()
	end
	table.clear(_bossPhaseHudConns)

	local chip = Instance.new("Frame")
	chip.Name = "BossPhaseChip"
	chip.AnchorPoint = Vector2.new(0, 0)
	chip.Position = UDim2.fromOffset(220, 294)
	chip.Size = UDim2.fromOffset(196, 26)
	chip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	chip.BackgroundTransparency = 0.08
	chip.ZIndex = 13
	chip.Parent = screenGui
	Instance.new("UICorner", chip).CornerRadius = UiTheme.RADII.MD

	local chipStroke = Instance.new("UIStroke")
	chipStroke.Thickness = UiTheme.STROKES.ACCENT
	chipStroke.Transparency = 0.15
	chipStroke.Parent = chip

	local chipScale = Instance.new("UIScale")
	chipScale.Parent = chip

	local chipLabel = Instance.new("TextLabel")
	chipLabel.Name = "ChipLabel"
	chipLabel.Size = UDim2.new(1, -16, 1, 0)
	chipLabel.Position = UDim2.fromOffset(8, 0)
	chipLabel.BackgroundTransparency = 1
	chipLabel.Font = Enum.Font.GothamBlack
	chipLabel.TextSize = 12
	chipLabel.TextTruncate = Enum.TextTruncate.AtEnd
	chipLabel.ZIndex = 14
	chipLabel.Parent = chip

	local function _refresh(pulse: boolean): ()
		local raw = Workspace:GetAttribute("BossPhaseIndex")
		local phaseIdx = if type(raw) == "number" then raw else 1
		local spec = BossPhaseConfig.getPhaseSpec(phaseIdx)
		chipStroke.Color = spec.accentColor
		chipLabel.TextColor3 = spec.accentColor
		chipLabel.Text = BOSS_PHASE_CHIP_TEXT[spec.index] or BOSS_PHASE_CHIP_TEXT[1]
		if pulse then
			chipScale.Scale = 1.14
			TweenService:Create(
				chipScale,
				TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1.0 }
			):Play()
		end
	end

	_refresh(false)
	table.insert(
		_bossPhaseHudConns,
		Workspace:GetAttributeChangedSignal("BossPhaseIndex"):Connect(function()
			_refresh(true)
		end)
	)
end

-- Titan-Meldungen gehoeren nur in die Naehe der Grube
local function _nearTitan(): boolean
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return false
	end
	local offset = (root.Position - TitanConfig.PIT_CENTER) * Vector3.new(1, 0, 1)
	return offset.Magnitude < 75
end

local function _coreHealth(): number
	local titan = Workspace:FindFirstChild("ActiveTitan")
	local core = if titan then titan:FindFirstChild("TitanCore") else nil
	local hp = if core then core:GetAttribute("Hp") else nil
	local maxHp = if core then core:GetAttribute("MaxHp") else nil
	if type(hp) == "number" and type(maxHp) == "number" and maxHp > 0 then
		return math.clamp(hp / maxHp, 0, 1)
	end
	return 1
end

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
	local _onViewportResize: (() -> ())? = nil
	local function _updateScale(): ()
		local cam = Workspace.CurrentCamera
		local h = if cam then cam.ViewportSize.Y else 720
		-- nie unter 1: sonst sind die Knoepfe am Handy kleiner als ein Daumen.
		-- Am grossen Bildschirm waechst alles mit, sonst wirkt es winzig.
		uiScale.Scale = math.clamp(h / 720, 1, 1.5)
		if _onViewportResize then
			_onViewportResize()
		end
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

	-- Weekly Contracts Modal ("WEEKLY CONTRACTS — BAZAAR AUFTRÄGE")
	local contractsShell = UiTheme.createModalShell(
		screenGui,
		"WOCHEN-AUFTRÄGE",
		UiTheme.COLORS.OCHRE,
		UDim2.fromOffset(620, UiTheme.phoneSize(456, 360))
	)
	local contractsBody = contractsShell.body

	local contractsStatusHeader = Instance.new("Frame")
	contractsStatusHeader.Name = "ContractsStatusHeader"
	contractsStatusHeader.Size = UDim2.new(1, 0, 0, 56)
	contractsStatusHeader.Position = UDim2.fromOffset(0, 0)
	contractsStatusHeader.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	contractsStatusHeader.BackgroundTransparency = 0.1
	contractsStatusHeader.ZIndex = 33
	contractsStatusHeader.Parent = contractsBody
	Instance.new("UICorner", contractsStatusHeader).CornerRadius = UiTheme.RADII.MD

	local contractsHeaderStroke = Instance.new("UIStroke")
	contractsHeaderStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	contractsHeaderStroke.Thickness = UiTheme.STROKES.ACCENT
	contractsHeaderStroke.Transparency = 0.18
	contractsHeaderStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	contractsHeaderStroke.Parent = contractsStatusHeader

	local contractsHeaderBar = Instance.new("Frame")
	contractsHeaderBar.Name = "AccentBar"
	contractsHeaderBar.Size = UDim2.new(0, 4, 1, -14)
	contractsHeaderBar.Position = UDim2.fromOffset(8, 7)
	contractsHeaderBar.BackgroundColor3 = UiTheme.COLORS.ACCENT_GOLD
	contractsHeaderBar.BorderSizePixel = 0
	contractsHeaderBar.ZIndex = 34
	contractsHeaderBar.Parent = contractsStatusHeader
	Instance.new("UICorner", contractsHeaderBar).CornerRadius = UiTheme.RADII.SM

	local contractsHeaderTitle = Instance.new("TextLabel")
	contractsHeaderTitle.Name = "ContractsStatusTitle"
	contractsHeaderTitle.Size = UDim2.new(1, -242, 0, 20)
	contractsHeaderTitle.Position = UDim2.fromOffset(20, 8)
	contractsHeaderTitle.BackgroundTransparency = 1
	contractsHeaderTitle.Font = Enum.Font.GothamBlack
	contractsHeaderTitle.TextSize = 12
	contractsHeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
	contractsHeaderTitle.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	contractsHeaderTitle.Text = "★ BAZAAR CONTRACTS — WOCHEN-STATUS"
	contractsHeaderTitle.TextTruncate = Enum.TextTruncate.AtEnd
	contractsHeaderTitle.ZIndex = 34
	contractsHeaderTitle.Parent = contractsStatusHeader

	local contractsHeaderInfo = Instance.new("TextLabel")
	contractsHeaderInfo.Name = "ContractsResetLabel"
	contractsHeaderInfo.Size = UDim2.new(1, -242, 0, 18)
	contractsHeaderInfo.Position = UDim2.fromOffset(20, 30)
	contractsHeaderInfo.BackgroundTransparency = 1
	contractsHeaderInfo.Font = Enum.Font.GothamMedium
	contractsHeaderInfo.TextSize = 11
	contractsHeaderInfo.TextXAlignment = Enum.TextXAlignment.Left
	contractsHeaderInfo.TextColor3 = UiTheme.COLORS.TEXT_DIM
	contractsHeaderInfo.Text = "◆ Wöchentliche Bazaar-Aufträge — Geld & exklusive Titel"
	contractsHeaderInfo.TextTruncate = Enum.TextTruncate.AtEnd
	contractsHeaderInfo.ZIndex = 34
	contractsHeaderInfo.Parent = contractsStatusHeader

	local contractsBadgeRow = Instance.new("Frame")
	contractsBadgeRow.Name = "WeeklyBadgeRow"
	contractsBadgeRow.Size = UDim2.fromOffset(212, 28)
	contractsBadgeRow.Position = UDim2.new(1, -220, 0.5, -14)
	contractsBadgeRow.BackgroundTransparency = 1
	contractsBadgeRow.ZIndex = 34
	contractsBadgeRow.Parent = contractsStatusHeader

	local contractsBadgeLayout = Instance.new("UIListLayout")
	contractsBadgeLayout.FillDirection = Enum.FillDirection.Horizontal
	contractsBadgeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	contractsBadgeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	contractsBadgeLayout.SortOrder = Enum.SortOrder.LayoutOrder
	contractsBadgeLayout.Padding = UDim.new(0, 6)
	contractsBadgeLayout.Parent = contractsBadgeRow

	local weeklyProgressBadge = Instance.new("TextLabel")
	weeklyProgressBadge.Name = "WeeklyProgressBadge"
	weeklyProgressBadge.LayoutOrder = 1
	weeklyProgressBadge.Size = UDim2.fromOffset(92, 26)
	weeklyProgressBadge.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	weeklyProgressBadge.BackgroundTransparency = 0.08
	weeklyProgressBadge.Font = Enum.Font.GothamBlack
	weeklyProgressBadge.TextSize = 11
	weeklyProgressBadge.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	weeklyProgressBadge.Text = "✓ 0 / 0"
	weeklyProgressBadge.TextTruncate = Enum.TextTruncate.AtEnd
	weeklyProgressBadge.ZIndex = 35
	weeklyProgressBadge.Parent = contractsBadgeRow
	Instance.new("UICorner", weeklyProgressBadge).CornerRadius = UiTheme.RADII.PILL

	local weeklyProgressStroke = Instance.new("UIStroke")
	weeklyProgressStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	weeklyProgressStroke.Thickness = UiTheme.STROKES.HAIRLINE
	weeklyProgressStroke.Transparency = 0.2
	weeklyProgressStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	weeklyProgressStroke.Parent = weeklyProgressBadge

	local trophySummaryPill = Instance.new("TextLabel")
	trophySummaryPill.Name = "TrophyShowcaseSummary"
	trophySummaryPill.LayoutOrder = 2
	trophySummaryPill.Size = UDim2.fromOffset(114, 26)
	trophySummaryPill.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	trophySummaryPill.BackgroundTransparency = 0.08
	trophySummaryPill.Font = Enum.Font.GothamBlack
	trophySummaryPill.TextSize = 11
	trophySummaryPill.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	trophySummaryPill.Text = "★ 0/4 DOCK"
	trophySummaryPill.TextTruncate = Enum.TextTruncate.AtEnd
	trophySummaryPill.ZIndex = 35
	trophySummaryPill.Parent = contractsBadgeRow
	Instance.new("UICorner", trophySummaryPill).CornerRadius = UiTheme.RADII.PILL

	local trophySummaryStroke = Instance.new("UIStroke")
	trophySummaryStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	trophySummaryStroke.Thickness = UiTheme.STROKES.HAIRLINE
	trophySummaryStroke.Transparency = 0.2
	trophySummaryStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trophySummaryStroke.Parent = trophySummaryPill

	local contractsListFrame = Instance.new("ScrollingFrame")
	contractsListFrame.Name = "ContractsList"
	contractsListFrame.Size = UDim2.new(1, 0, 1, -64)
	contractsListFrame.Position = UDim2.fromOffset(0, 64)
	contractsListFrame.BackgroundTransparency = 1
	contractsListFrame.BorderSizePixel = 0
	contractsListFrame.ScrollBarThickness = 4
	contractsListFrame.ScrollBarImageColor3 = UiTheme.COLORS.ACCENT_GOLD
	contractsListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	contractsListFrame.CanvasSize = UDim2.fromScale(0, 0)
	contractsListFrame.ZIndex = 33
	contractsListFrame.Parent = contractsBody

	local contractsListLayout = Instance.new("UIListLayout")
	contractsListLayout.FillDirection = Enum.FillDirection.Vertical
	contractsListLayout.Padding = UDim.new(0, 8)
	contractsListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	contractsListLayout.Parent = contractsListFrame

	local _latestContracts: Remotes.ContractSyncPayload? = nil
	local _contractsProgressCache: { [string]: number } = {}
	local _unlockedTrophies: { [string]: boolean } = {}
	local contractsBtnDot: Frame? = nil

	local function _countUnlockedTrophiesFromMap(): number
		local count = 0
		for _, isUnlocked in pairs(_unlockedTrophies) do
			if isUnlocked then
				count += 1
			end
		end
		return count
	end

	local function _renderContractsModal(): ()
		for _, child in ipairs(contractsListFrame:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end

		local payload = _latestContracts
		if not payload or type(payload.contracts) ~= "table" or #payload.contracts == 0 then
			local mapCount = math.min(4, _countUnlockedTrophiesFromMap())
			weeklyProgressBadge.Text = "✓ 0 / 0"
			trophySummaryPill.Text = string.format("★ %d/4 DOCK", mapCount)
			contractsHeaderInfo.Text = "◆ Warte auf Server-Sync..."
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.LayoutOrder = 1
			emptyLbl.Size = UDim2.new(1, 0, 0, 72)
			emptyLbl.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			emptyLbl.Font = Enum.Font.GothamBold
			emptyLbl.TextSize = 14
			emptyLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			emptyLbl.Text = "Derzeit keine aktiven Weekly Contracts geladen."
			emptyLbl.TextTruncate = Enum.TextTruncate.AtEnd
			emptyLbl.ZIndex = 34
			emptyLbl.Parent = contractsListFrame
			UiTheme.stylePanel(emptyLbl, Color3.fromRGB(58, 70, 92), 10)
			return
		end

		if type(payload.resetLabel) == "string" and payload.resetLabel ~= "" then
			contractsHeaderInfo.Text = string.format("◆ %s", payload.resetLabel)
		else
			contractsHeaderInfo.Text =
				"◆ Wöchentliche Bazaar-Aufträge — Geld & exklusive Titel"
		end

		local anyClaimable = false
		local unlockedTrophyCount = 0
		local claimedContractCount = 0
		for idx, entry in ipairs(payload.contracts) do
			local targetVal = math.max(1, entry.target or 1)
			local progressVal = math.max(0, entry.progress or 0)
			local ratio = math.clamp(progressVal / targetVal, 0, 1)
			local isClaimed = entry.claimed == true
			if isClaimed then
				claimedContractCount += 1
			end
			local isReady = progressVal >= targetVal and not isClaimed
			if isReady then
				anyClaimable = true
			end

			local hasRewardTitle = type(entry.rewardTitle) == "string" and entry.rewardTitle ~= ""
			local isTrophyUnlocked = (
				hasRewardTitle and _unlockedTrophies[entry.rewardTitle] == true
			) or isClaimed
			if isTrophyUnlocked then
				unlockedTrophyCount += 1
			end

			local accent = if isClaimed
				then Color3.fromRGB(72, 82, 98)
				elseif isReady then UiTheme.COLORS.GREEN
				else UiTheme.COLORS.OCHRE

			local card = Instance.new("Frame")
			card.Name = "ContractCard_" .. entry.id
			card.LayoutOrder = idx
			card.Size = UDim2.new(1, 0, 0, 108)
			card.BackgroundColor3 = UiTheme.COLORS.BG_CARD
			card.ZIndex = 34
			card.Parent = contractsListFrame
			UiTheme.stylePanel(card, accent, 10)

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -156, 0, 20)
			titleLbl.Position = UDim2.fromOffset(14, 6)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 14
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextColor3 = if isClaimed
				then UiTheme.COLORS.TEXT_DIM
				else UiTheme.COLORS.TEXT_MAIN
			titleLbl.Text = string.format(
				"%s  (%d / %d)",
				entry.title,
				math.min(progressVal, targetVal),
				targetVal
			)
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.ZIndex = 35
			titleLbl.Parent = card

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.new(1, -156, 0, 16)
			descLbl.Position = UDim2.fromOffset(14, 26)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.Gotham
			descLbl.TextSize = 11
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			descLbl.Text = entry.desc
			descLbl.TextTruncate = Enum.TextTruncate.AtEnd
			descLbl.ZIndex = 35
			descLbl.Parent = card

			local rewardText = if hasRewardTitle
				then string.format(
					"Belohnung: $%d + Titel: %s",
					entry.rewardCash,
					entry.rewardTitle
				)
				else string.format("Belohnung: $%d", entry.rewardCash)

			local rewardLbl = Instance.new("TextLabel")
			rewardLbl.Size = UDim2.new(1, -156, 0, 16)
			rewardLbl.Position = UDim2.fromOffset(14, 43)
			rewardLbl.BackgroundTransparency = 1
			rewardLbl.Font = Enum.Font.GothamBold
			rewardLbl.TextSize = 11
			rewardLbl.TextXAlignment = Enum.TextXAlignment.Left
			rewardLbl.TextColor3 = if isClaimed
				then UiTheme.COLORS.TEXT_DIM
				else UiTheme.COLORS.OCHRE
			rewardLbl.Text = rewardText
			rewardLbl.TextTruncate = Enum.TextTruncate.AtEnd
			rewardLbl.ZIndex = 35
			rewardLbl.Parent = card

			local trophyBadge = Instance.new("TextLabel")
			trophyBadge.Name = "TrophyBadgePill"
			trophyBadge.Size = UDim2.new(1, -156, 0, 20)
			trophyBadge.Position = UDim2.fromOffset(14, 62)
			trophyBadge.Font = Enum.Font.GothamBold
			trophyBadge.TextSize = 11
			trophyBadge.TextXAlignment = Enum.TextXAlignment.Left
			trophyBadge.TextTruncate = Enum.TextTruncate.AtEnd
			trophyBadge.ZIndex = 35
			trophyBadge.Parent = card
			Instance.new("UICorner", trophyBadge).CornerRadius = UDim.new(0, 6)

			local trophyBadgePadding = Instance.new("UIPadding")
			trophyBadgePadding.PaddingLeft = UDim.new(0, 8)
			trophyBadgePadding.PaddingRight = UDim.new(0, 8)
			trophyBadgePadding.Parent = trophyBadge

			local trophyBadgeStroke = Instance.new("UIStroke")
			trophyBadgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			trophyBadgeStroke.Parent = trophyBadge

			if isTrophyUnlocked then
				trophyBadge.BackgroundColor3 = Color3.fromRGB(16, 46, 36)
				trophyBadge.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
				trophyBadge.Text = "★ DOCK-TROPHÄE FREIGESCHALTET"
				trophyBadgeStroke.Color = Color3.fromRGB(120, 245, 168)
				trophyBadgeStroke.Thickness = 1.4
				trophyBadgeStroke.Transparency = 0.08
				local badgeGrad = Instance.new("UIGradient")
				badgeGrad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 245, 160)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 222, 102)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 245, 160)),
				})
				badgeGrad.Parent = trophyBadgeStroke
			else
				trophyBadge.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
				trophyBadge.TextColor3 = Color3.fromRGB(196, 180, 140)
				trophyBadge.Text = if hasRewardTitle
					then ("◆ Dock-Trophäe: " .. entry.rewardTitle)
					else "◆ Dock-Trophäe"
				trophyBadgeStroke.Color = Color3.fromRGB(115, 102, 74)
				trophyBadgeStroke.Thickness = 1.1
				trophyBadgeStroke.Transparency = 0.32
			end

			local progBg = Instance.new("Frame")
			progBg.Size = UDim2.new(1, -156, 0, 12)
			progBg.Position = UDim2.fromOffset(14, 88)
			progBg.BackgroundColor3 = UiTheme.COLORS.BG_DARK
			progBg.BorderSizePixel = 0
			progBg.ZIndex = 35
			progBg.Parent = card
			Instance.new("UICorner", progBg).CornerRadius = UDim.new(0, 6)

			local prevRatio = _contractsProgressCache[entry.id] or 0
			local progFill = Instance.new("Frame")
			progFill.Size = UDim2.fromScale(prevRatio, 1)
			progFill.BackgroundColor3 = if isClaimed
				then Color3.fromRGB(95, 110, 128)
				elseif isReady then UiTheme.COLORS.GREEN
				else UiTheme.COLORS.OCHRE
			progFill.BorderSizePixel = 0
			progFill.ZIndex = 36
			progFill.Parent = progBg
			Instance.new("UICorner", progFill).CornerRadius = UDim.new(0, 6)
			TweenService:Create(
				progFill,
				TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(ratio, 1) }
			):Play()
			_contractsProgressCache[entry.id] = ratio

			local claimBtn = Instance.new("TextButton")
			claimBtn.Size = UDim2.fromOffset(124, UiTheme.phoneSize(42, 60))
			claimBtn.Position = UDim2.new(1, -138, 0.5, -UiTheme.phoneSize(42, 60) / 2)
			claimBtn.Font = Enum.Font.GothamBlack
			claimBtn.TextSize = 13
			claimBtn.TextTruncate = Enum.TextTruncate.AtEnd
			claimBtn.ZIndex = 35
			claimBtn.Parent = card
			Instance.new("UICorner", claimBtn).CornerRadius = UDim.new(0, 8)

			if isClaimed then
				claimBtn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
				claimBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
				claimBtn.Text = "ABGEHOLT ✓"
				claimBtn.AutoButtonColor = false
			elseif isReady then
				claimBtn.BackgroundColor3 = UiTheme.COLORS.GREEN
				claimBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				claimBtn.Text = "ABHOLEN"
				UiTheme.addButtonJuice(claimBtn)
				local contractId = entry.id
				claimBtn.Activated:Connect(function()
					Remotes.get("ClaimContract"):FireServer(contractId)
				end)
			else
				claimBtn.BackgroundColor3 = Color3.fromRGB(58, 66, 80)
				claimBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
				claimBtn.Text = string.format("%d%%", math.floor(ratio * 100))
				claimBtn.AutoButtonColor = false
			end
		end

		local totalContracts = #payload.contracts
		weeklyProgressBadge.Text =
			string.format("✓ %d / %d", claimedContractCount, totalContracts)
		local totalSlots = math.max(4, totalContracts)
		local displayUnlocked =
			math.min(totalSlots, math.max(unlockedTrophyCount, _countUnlockedTrophiesFromMap()))
		trophySummaryPill.Text = string.format("★ %d/%d DOCK", displayUnlocked, totalSlots)

		if contractsBtnDot then
			contractsBtnDot.Visible = anyClaimable
		end
	end

	-- Dock Prestige Showcase Visitor Inspection Modal
	local INSPECT_TROPHY_TITLES: { string } = {
		"Kanonen-Schlächter",
		"Overload-Bändiger",
		"Bazaar-Kontraktor",
		"Luft-Chirurg",
	}

	local inspectShowcaseShell = UiTheme.createModalShell(
		screenGui,
		"POKALE",
		UiTheme.COLORS.OCHRE,
		UDim2.fromOffset(580, 408)
	)
	local inspectShowcaseBody = inspectShowcaseShell.body

	local inspectSummaryBanner = Instance.new("TextLabel")
	inspectSummaryBanner.Name = "InspectSummaryBanner"
	inspectSummaryBanner.Size = UDim2.new(1, 0, 0, 32)
	inspectSummaryBanner.Position = UDim2.fromOffset(0, 0)
	inspectSummaryBanner.BackgroundColor3 = Color3.fromRGB(22, 34, 38)
	inspectSummaryBanner.Font = Enum.Font.GothamBold
	inspectSummaryBanner.TextSize = 13
	inspectSummaryBanner.TextColor3 = Color3.fromRGB(255, 226, 126)
	inspectSummaryBanner.Text = "Dock-Showcase wird geladen..."
	inspectSummaryBanner.TextTruncate = Enum.TextTruncate.AtEnd
	inspectSummaryBanner.ZIndex = 33
	inspectSummaryBanner.Parent = inspectShowcaseBody
	UiTheme.stylePanel(inspectSummaryBanner, Color3.fromRGB(218, 178, 72), 8)

	local inspectSummaryPad = Instance.new("UIPadding")
	inspectSummaryPad.PaddingLeft = UDim.new(0, 10)
	inspectSummaryPad.PaddingRight = UDim.new(0, 10)
	inspectSummaryPad.Parent = inspectSummaryBanner

	local inspectCardsFrame = Instance.new("Frame")
	inspectCardsFrame.Name = "InspectTrophyCards"
	inspectCardsFrame.Size = UDim2.new(1, 0, 1, -42)
	inspectCardsFrame.Position = UDim2.fromOffset(0, 42)
	inspectCardsFrame.BackgroundTransparency = 1
	inspectCardsFrame.ZIndex = 33
	inspectCardsFrame.Parent = inspectShowcaseBody

	local inspectCardsLayout = Instance.new("UIListLayout")
	inspectCardsLayout.FillDirection = Enum.FillDirection.Vertical
	inspectCardsLayout.Padding = UDim.new(0, 8)
	inspectCardsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	inspectCardsLayout.Parent = inspectCardsFrame

	local function _renderInspectShowcaseModal(payload: Remotes.InspectDockShowcasePayload): ()
		for _, child in ipairs(inspectCardsFrame:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end

		local unlockedList = if type(payload.unlockedTrophies) == "table"
			then payload.unlockedTrophies
			else {}
		local unlockedSet: { [string]: boolean } = {}
		for _, title in ipairs(unlockedList) do
			if type(title) == "string" and title ~= "" then
				unlockedSet[title] = true
			end
		end

		inspectSummaryBanner.Text = string.format(
			"%s · Dock #%d · %s (%d Rebirths) · %d / %d Trophäen",
			payload.ownerName,
			payload.dockIndex,
			payload.rankLabel,
			payload.rebirths,
			#unlockedList,
			payload.totalSlots
		)

		for idx, trophyTitle in ipairs(INSPECT_TROPHY_TITLES) do
			local isUnlocked = unlockedSet[trophyTitle] == true

			local card = Instance.new("Frame")
			card.Name = "InspectTrophyCard_" .. tostring(idx)
			card.LayoutOrder = idx
			card.Size = UDim2.new(1, 0, 0, 64)
			card.BackgroundColor3 = if isUnlocked
				then Color3.fromRGB(24, 38, 36)
				else UiTheme.COLORS.BG_CARD
			card.ZIndex = 34
			card.Parent = inspectCardsFrame
			UiTheme.stylePanel(
				card,
				if isUnlocked then Color3.fromRGB(120, 245, 168) else Color3.fromRGB(72, 82, 102),
				10
			)

			local titleLabel = Instance.new("TextLabel")
			titleLabel.Name = "TrophyTitle"
			titleLabel.Size = UDim2.new(1, -210, 0, 26)
			titleLabel.Position = UDim2.fromOffset(14, 10)
			titleLabel.BackgroundTransparency = 1
			titleLabel.Font = Enum.Font.GothamBlack
			titleLabel.TextSize = 15
			titleLabel.TextXAlignment = Enum.TextXAlignment.Left
			titleLabel.TextColor3 = if isUnlocked
				then Color3.fromRGB(255, 232, 148)
				else UiTheme.COLORS.TEXT_MAIN
			titleLabel.Text = trophyTitle
			titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
			titleLabel.ZIndex = 35
			titleLabel.Parent = card

			local subLabel = Instance.new("TextLabel")
			subLabel.Name = "TrophySlotLabel"
			subLabel.Size = UDim2.new(1, -210, 0, 18)
			subLabel.Position = UDim2.fromOffset(14, 36)
			subLabel.BackgroundTransparency = 1
			subLabel.Font = Enum.Font.GothamMedium
			subLabel.TextSize = 11
			subLabel.TextXAlignment = Enum.TextXAlignment.Left
			subLabel.TextColor3 = UiTheme.COLORS.TEXT_DIM
			subLabel.Text = string.format("Dock-Prestige-Trophäe #%d", idx)
			subLabel.ZIndex = 35
			subLabel.Parent = card

			local statusBadge = Instance.new("TextLabel")
			statusBadge.Name = "StatusBadge"
			statusBadge.Size = UDim2.fromOffset(176, 30)
			statusBadge.Position = UDim2.new(1, -190, 0.5, -15)
			statusBadge.Font = Enum.Font.GothamBold
			statusBadge.TextSize = 12
			statusBadge.TextTruncate = Enum.TextTruncate.AtEnd
			statusBadge.ZIndex = 35
			statusBadge.Parent = card
			Instance.new("UICorner", statusBadge).CornerRadius = UDim.new(0, 7)

			local badgeStroke = Instance.new("UIStroke")
			badgeStroke.Parent = statusBadge

			if isUnlocked then
				statusBadge.BackgroundColor3 = Color3.fromRGB(22, 54, 42)
				statusBadge.TextColor3 = Color3.fromRGB(255, 224, 118)
				statusBadge.Text = "★ FREIGESCHALTET"
				badgeStroke.Color = Color3.fromRGB(120, 245, 168)
				badgeStroke.Thickness = 1.5
				badgeStroke.Transparency = 0.08
				local grad = Instance.new("UIGradient")
				grad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(96, 238, 158)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 206, 82)),
				})
				grad.Parent = badgeStroke
			else
				statusBadge.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
				statusBadge.TextColor3 = Color3.fromRGB(168, 178, 195)
				statusBadge.Text = "■ GESPERRT"
				badgeStroke.Color = Color3.fromRGB(82, 94, 116)
				badgeStroke.Thickness = 1.1
				badgeStroke.Transparency = 0.28
			end
		end
	end

	-- Inject Audio Mute Toggle into existing Settings Modal (MuteAudio attribute -> AudioEngineController)
	if not FeatureFlags.NEW_HUD then
		settingsModal.shell.root.Size = UDim2.fromOffset(460, 426)
		local audioRow = UiTheme.createRarityCard(
			settingsModal.shell.body,
			"AudioMuteRow",
			UiTheme.COLORS.ACCENT_CYAN,
			UDim2.new(1, 0, 0, 50)
		)
		audioRow.LayoutOrder = 5
		audioRow.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		audioRow.BackgroundTransparency = 0.04
		audioRow.ZIndex = 33

		local audioPad = Instance.new("UIPadding")
		audioPad.PaddingLeft = UDim.new(0, 14)
		audioPad.PaddingRight = UDim.new(0, 12)
		audioPad.Parent = audioRow

		local audioTitle = Instance.new("TextLabel")
		audioTitle.Size = UDim2.new(1, -132, 0, 22)
		audioTitle.Position = UDim2.fromOffset(0, 8)
		audioTitle.BackgroundTransparency = 1
		audioTitle.Font = Enum.Font.GothamBold
		audioTitle.TextSize = 14
		audioTitle.TextXAlignment = Enum.TextXAlignment.Left
		audioTitle.TextTruncate = Enum.TextTruncate.AtEnd
		audioTitle.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		audioTitle.Text = "Adaptives Audio"
		audioTitle.ZIndex = 34
		audioTitle.Parent = audioRow

		local audioDesc = Instance.new("TextLabel")
		audioDesc.Size = UDim2.new(1, -132, 0, 16)
		audioDesc.Position = UDim2.fromOffset(0, 31)
		audioDesc.BackgroundTransparency = 1
		audioDesc.Font = Enum.Font.Gotham
		audioDesc.TextSize = 11
		audioDesc.TextXAlignment = Enum.TextXAlignment.Left
		audioDesc.TextTruncate = Enum.TextTruncate.AtEnd
		audioDesc.TextColor3 = UiTheme.COLORS.TEXT_DIM
		audioDesc.Text = "Soundscape & dynamische Kampf-Audio"
		audioDesc.ZIndex = 34
		audioDesc.Parent = audioRow

		local audioBtn = UiTheme.createTacticalButton(
			audioRow,
			"AudioMuteToggleBtn",
			"✓ AN",
			UiTheme.COLORS.ACCENT_SUCCESS,
			UiTheme.COLORS.BG_VOID,
			UDim2.fromOffset(118, 36),
			UiTheme.COLORS.ACCENT_SUCCESS
		)
		audioBtn.Position = UDim2.new(1, -118, 0.5, -18)
		audioBtn.TextSize = 13
		audioBtn.TextTruncate = Enum.TextTruncate.AtEnd
		audioBtn.ZIndex = 34

		local isAudioMuted = _localPlayer:GetAttribute("MuteAudio") == true
		local function _applyAudioMute(): ()
			_localPlayer:SetAttribute("MuteAudio", isAudioMuted)
			audioBtn.Text = if isAudioMuted then "■ STUMM" else "✓ AN"
			audioBtn.BackgroundColor3 = if isAudioMuted
				then UiTheme.COLORS.ACCENT_DANGER
				else UiTheme.COLORS.ACCENT_SUCCESS
			audioBtn.TextColor3 = UiTheme.COLORS.BG_VOID
			local stroke = audioBtn:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = if isAudioMuted
					then UiTheme.COLORS.ACCENT_DANGER
					else UiTheme.COLORS.ACCENT_SUCCESS
				stroke.Thickness = UiTheme.STROKES.HAIRLINE
				stroke.Transparency = 0.2
			end
		end
		_applyAudioMute()
		audioBtn.Activated:Connect(function()
			isAudioMuted = not isAudioMuted
			_applyAudioMute()
		end)
	end

	ActionFeedHud.init(screenGui)
	MinimapHud.init(screenGui)
	if not FeatureFlags.NEW_HUD then
		ComboBannerHud.init(screenGui)
	end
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
			or contractsShell.isVisible()
			or inspectShowcaseShell.isVisible()
			or (_fastTravelModal ~= nil and _fastTravelModal.shell.isVisible())
			or (_droneFusionModal ~= nil and _droneFusionModal.shell.isVisible())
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
		contractsShell.setVisible(false)
		inspectShowcaseShell.setVisible(false)
		if _fastTravelModal then
			_fastTravelModal.shell.setVisible(false)
		end
		if _droneFusionModal then
			_droneFusionModal.shell.setVisible(false)
		end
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
		elseif target == "Contracts" then
			contractsShell.setVisible(true)
			_renderContractsModal()
		elseif target == "InspectShowcase" then
			inspectShowcaseShell.setVisible(true)
		elseif target == "FastTravel" then
			if _fastTravelModal then
				_fastTravelModal.open()
			end
		elseif target == "DroneFusion" then
			if _droneFusionModal then
				_droneFusionModal.open()
			end
		end
	end
	_qaOpenExclusiveFn = _openExclusive
	DailyRewardModal.onOpenCrate = function()
		_openExclusive("Crate")
	end
	_initQaModalListener()

	-- Inject "WEEKLY CONTRACTS" quick-switch button into Quests modal header
	if not FeatureFlags.NEW_HUD then
		for _, child in ipairs(questsModal.shell.root:GetChildren()) do
			if child:IsA("Frame") and child ~= questsModal.shell.body then
				local contractsQuickBtn = Instance.new("TextButton")
				contractsQuickBtn.Name = "WeeklyContractsHeaderBtn"
				contractsQuickBtn.Size = UDim2.fromOffset(156, 30)
				contractsQuickBtn.Position = UDim2.new(1, -206, 0.5, -15)
				contractsQuickBtn.BackgroundColor3 = UiTheme.COLORS.OCHRE
				contractsQuickBtn.Font = Enum.Font.GothamBlack
				contractsQuickBtn.TextSize = 12
				contractsQuickBtn.TextColor3 = UiTheme.COLORS.BG_DARK
				contractsQuickBtn.Text = "WEEKLY CONTRACTS"
				contractsQuickBtn.TextTruncate = Enum.TextTruncate.AtEnd
				contractsQuickBtn.ZIndex = 34
				contractsQuickBtn.Parent = child
				Instance.new("UICorner", contractsQuickBtn).CornerRadius = UDim.new(0, 8)
				UiTheme.addButtonJuice(contractsQuickBtn)
				contractsQuickBtn.Activated:Connect(function()
					_openExclusive("Contracts")
				end)

				local dot = Instance.new("Frame")
				dot.Size = UDim2.fromOffset(9, 9)
				dot.Position = UDim2.new(1, -11, 0, -3)
				dot.BackgroundColor3 = UiTheme.COLORS.GREEN
				dot.Visible = false
				dot.ZIndex = 35
				dot.Parent = contractsQuickBtn
				Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
				contractsBtnDot = dot
				break
			end
		end
	end

	-- 1. Top Center: Titan Boss-Balken + Schulterkanonen + Schild/Alarm-Banner
	local titanFrame = Instance.new("Frame")
	titanFrame.Name = "TitanBossFrame"
	titanFrame.Size = UDim2.fromOffset(440, 38)
	titanFrame.Position = UDim2.new(0.5, -220, 0, 6)
	titanFrame.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	titanFrame.BackgroundTransparency = 0.14
	titanFrame.Parent = screenGui
	_hideFarFromArena(titanFrame)
	UiTheme.stylePanel(titanFrame, UiTheme.COLORS.OCHRE, 10)

	local titanLabel = Instance.new("TextLabel")
	titanLabel.Size = UDim2.new(1, -16, 0, 20)
	titanLabel.Position = UDim2.fromOffset(8, 2)
	titanLabel.BackgroundTransparency = 1
	titanLabel.Text = "ROST-KOLOSS — 100%"
	titanLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	titanLabel.TextScaled = true
	do
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 15
		limit.MinTextSize = 10
		limit.Parent = titanLabel
	end
	titanLabel.Font = Enum.Font.GothamBold
	titanLabel.Parent = titanFrame

	local tierBadge = Instance.new("TextLabel")
	tierBadge.Name = "EndgameTierBadge"
	tierBadge.Size = UDim2.fromOffset(82, 18)
	tierBadge.Position = UDim2.new(1, -90, 0, 3)
	tierBadge.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	tierBadge.BackgroundTransparency = 0.08
	tierBadge.Font = Enum.Font.GothamBlack
	tierBadge.TextScaled = false
	tierBadge.TextSize = 11
	tierBadge.Text = ""
	tierBadge.TextColor3 = UiTheme.COLORS.ACCENT_MAGENTA
	tierBadge.TextTruncate = Enum.TextTruncate.AtEnd
	tierBadge.ZIndex = 12
	tierBadge.Visible = false
	tierBadge.Parent = titanFrame
	Instance.new("UICorner", tierBadge).CornerRadius = UDim.new(0, 5)

	local tierBadgeStroke = Instance.new("UIStroke")
	tierBadgeStroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	tierBadgeStroke.Thickness = 1.4
	tierBadgeStroke.Transparency = 0.1
	tierBadgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	tierBadgeStroke.Parent = tierBadge

	local _isTitanActiveForTierBadge = true
	local function _updateEndgameTierBadge(): ()
		local rawTier = Workspace:GetAttribute("TitanEndgameTier")
		local tier = if type(rawTier) == "number" then rawTier else 0
		if not _isTitanActiveForTierBadge or tier < 4 then
			tierBadge.Visible = false
			titanLabel.Size = UDim2.new(1, -16, 0, 20)
			return
		end
		local accent = if tier >= 5
			then UiTheme.COLORS.ACCENT_GOLD
			else UiTheme.COLORS.ACCENT_MAGENTA
		tierBadge.Text = if tier >= 5 then "★ SELTEN" else "◆ SELTEN"
		tierBadge.TextColor3 = accent
		tierBadge.BackgroundColor3 = UiTheme.COLORS.BG_CARD:Lerp(accent, 0.2)
		tierBadgeStroke.Color = accent
		tierBadge.Visible = true
		titanLabel.Size = UDim2.new(1, -102, 0, 20)
	end
	_updateEndgameTierBadge()
	Workspace:GetAttributeChangedSignal("TitanEndgameTier"):Connect(_updateEndgameTierBadge)

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -18, 0, 8)
	barBg.Position = UDim2.fromOffset(9, 24)
	barBg.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	barBg.Parent = titanFrame
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 4)

	local titanBarFill = Instance.new("Frame")
	titanBarFill.Size = UDim2.fromScale(1, 1)
	titanBarFill.BackgroundColor3 = UiTheme.COLORS.OCHRE
	titanBarFill.Parent = barBg
	Instance.new("UICorner", titanBarFill).CornerRadius = UDim.new(0, 4)

	-- 1b. Twin Destructible Shoulder Cannon Sub-Bars (Y = 48..68)
	local cannonSubBarRow = Instance.new("Frame")
	cannonSubBarRow.Name = "CannonSubBarRow"
	cannonSubBarRow.AnchorPoint = Vector2.new(0.5, 0)
	cannonSubBarRow.Position = UDim2.new(0.5, 0, 0, 48)
	cannonSubBarRow.Size = UDim2.fromOffset(390, 20)
	cannonSubBarRow.BackgroundTransparency = 1
	cannonSubBarRow.ZIndex = 11
	cannonSubBarRow.Visible = true
	cannonSubBarRow.Parent = screenGui

	type CannonPillRefs = {
		frame: Frame,
		fill: Frame,
		label: TextLabel,
		stroke: UIStroke,
	}

	local function _createCannonPill(
		name: string,
		xOffset: number,
		defaultText: string
	): CannonPillRefs
		local pill = Instance.new("Frame")
		pill.Name = name
		pill.Position = UDim2.fromOffset(xOffset, 0)
		pill.Size = UDim2.fromOffset(188, 20)
		pill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
		pill.BackgroundTransparency = 0.14
		pill.ClipsDescendants = true
		pill.ZIndex = 11
		pill.Parent = cannonSubBarRow
		Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 6)

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(245, 118, 48)
		stroke.Thickness = 1.4
		stroke.Transparency = 0.18
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = pill

		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundColor3 = Color3.fromRGB(240, 102, 42)
		fill.BackgroundTransparency = 0.18
		fill.BorderSizePixel = 0
		fill.ZIndex = 12
		fill.Parent = pill
		Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

		local fillGrad = Instance.new("UIGradient")
		fillGrad.Rotation = 90
		fillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 195, 145)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 72, 45)),
		})
		fillGrad.Parent = fill

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, -10, 1, 0)
		lbl.Position = UDim2.fromOffset(5, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextScaled = false
		lbl.TextSize = 11
		lbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		lbl.Text = defaultText
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.ZIndex = 13
		lbl.Parent = pill

		return {
			frame = pill,
			fill = fill,
			label = lbl,
			stroke = stroke,
		}
	end

	local leftCannonPill = _createCannonPill("LeftCannonPill", 0, "L-KANONE 100%")
	local rightCannonPill = _createCannonPill("RightCannonPill", 202, "R-KANONE 100%")

	local mortarDisabledPill = Instance.new("TextLabel")
	mortarDisabledPill.Name = "MortarDisabledPill"
	mortarDisabledPill.AnchorPoint = Vector2.new(0.5, 0)
	mortarDisabledPill.Position = UDim2.fromScale(0.5, 0)
	mortarDisabledPill.Size = UDim2.fromOffset(310, 20)
	mortarDisabledPill.BackgroundColor3 = Color3.fromRGB(16, 42, 32)
	mortarDisabledPill.BackgroundTransparency = 0.1
	mortarDisabledPill.Font = Enum.Font.GothamBold
	mortarDisabledPill.TextScaled = false
	mortarDisabledPill.TextSize = 11
	mortarDisabledPill.TextColor3 = Color3.fromRGB(215, 255, 192)
	mortarDisabledPill.Text = "✓ SCHULTERKANONEN ZERSTÖRT — MÖRSER AUS!"
	mortarDisabledPill.TextTruncate = Enum.TextTruncate.AtEnd
	mortarDisabledPill.ZIndex = 12
	mortarDisabledPill.Visible = false
	mortarDisabledPill.Parent = cannonSubBarRow
	Instance.new("UICorner", mortarDisabledPill).CornerRadius = UDim.new(0, 6)

	local mortarDisabledStroke = Instance.new("UIStroke")
	mortarDisabledStroke.Color = Color3.fromRGB(115, 245, 155)
	mortarDisabledStroke.Thickness = 1.6
	mortarDisabledStroke.Transparency = 0.08
	mortarDisabledStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	mortarDisabledStroke.Parent = mortarDisabledPill

	local mortarDisabledGrad = Instance.new("UIGradient")
	mortarDisabledGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 255, 185)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 232, 130)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 255, 185)),
	})
	mortarDisabledGrad.Parent = mortarDisabledStroke

	-- 1b2. Titan Mutator Badge Pill (integrated inside _layoutTopBanners, zero overlap)
	local mutatorBadgePill = Instance.new("TextLabel")
	mutatorBadgePill.Name = "MutatorBadgePill"
	mutatorBadgePill.AnchorPoint = Vector2.new(0.5, 0)
	mutatorBadgePill.Size = UDim2.fromOffset(360, 18)
	mutatorBadgePill.Position = UDim2.new(0.5, 0, 0, 72)
	mutatorBadgePill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	mutatorBadgePill.BackgroundTransparency = 0.12
	mutatorBadgePill.Font = Enum.Font.GothamBold
	mutatorBadgePill.TextScaled = false
	mutatorBadgePill.TextSize = 11
	mutatorBadgePill.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	mutatorBadgePill.Text = ""
	mutatorBadgePill.TextTruncate = Enum.TextTruncate.AtEnd
	mutatorBadgePill.ZIndex = 12
	mutatorBadgePill.Visible = false
	mutatorBadgePill.Parent = screenGui
	Instance.new("UICorner", mutatorBadgePill).CornerRadius = UDim.new(0, 6)

	local mutatorBadgePadding = Instance.new("UIPadding")
	mutatorBadgePadding.PaddingLeft = UDim.new(0, 8)
	mutatorBadgePadding.PaddingRight = UDim.new(0, 8)
	mutatorBadgePadding.Parent = mutatorBadgePill

	local mutatorBadgeStroke = Instance.new("UIStroke")
	mutatorBadgeStroke.Color = UiTheme.COLORS.OCHRE
	mutatorBadgeStroke.Thickness = 1.6
	mutatorBadgeStroke.Transparency = 0.08
	mutatorBadgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	mutatorBadgeStroke.Parent = mutatorBadgePill

	-- 1b3. Resonance Stagger Bar & Breach Link Anticipation Pill (integrated in _layoutTopBanners)
	local titanStaggerBar = Instance.new("Frame")
	titanStaggerBar.Name = "TitanStaggerBar"
	titanStaggerBar.AnchorPoint = Vector2.new(0.5, 0)
	titanStaggerBar.Size = UDim2.fromOffset(440, 26)
	titanStaggerBar.Position = UDim2.new(0.5, 0, 0, 104)
	titanStaggerBar.BackgroundColor3 = Color3.fromRGB(16, 24, 34)
	titanStaggerBar.BackgroundTransparency = 0.08
	titanStaggerBar.ClipsDescendants = true
	titanStaggerBar.ZIndex = 13
	titanStaggerBar.Visible = false
	titanStaggerBar.Parent = screenGui
	Instance.new("UICorner", titanStaggerBar).CornerRadius = UDim.new(0, 8)

	local titanStaggerScale = Instance.new("UIScale")
	titanStaggerScale.Scale = 1
	titanStaggerScale.Parent = titanStaggerBar

	local titanStaggerStroke = Instance.new("UIStroke")
	titanStaggerStroke.Color = Color3.fromRGB(85, 245, 255)
	titanStaggerStroke.Thickness = 2
	titanStaggerStroke.Transparency = 0.05
	titanStaggerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	titanStaggerStroke.Parent = titanStaggerBar

	local titanStaggerLabel = Instance.new("TextLabel")
	titanStaggerLabel.Name = "StaggerLabel"
	titanStaggerLabel.Size = UDim2.new(1, -16, 1, -6)
	titanStaggerLabel.Position = UDim2.fromOffset(8, 1)
	titanStaggerLabel.BackgroundTransparency = 1
	titanStaggerLabel.Font = Enum.Font.GothamBold
	titanStaggerLabel.TextScaled = false
	titanStaggerLabel.TextSize = 12
	titanStaggerLabel.TextColor3 = Color3.fromRGB(255, 248, 225)
	titanStaggerLabel.TextStrokeColor3 = Color3.fromRGB(12, 18, 28)
	titanStaggerLabel.TextStrokeTransparency = 0.45
	titanStaggerLabel.Text = "⚡ TITAN WANKT! 1.5× SCHADEN"
	titanStaggerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	titanStaggerLabel.ZIndex = 15
	titanStaggerLabel.Parent = titanStaggerBar

	local titanStaggerTrack = Instance.new("Frame")
	titanStaggerTrack.Name = "CountdownTrack"
	titanStaggerTrack.Size = UDim2.new(1, -12, 0, 4)
	titanStaggerTrack.Position = UDim2.new(0, 6, 1, -5)
	titanStaggerTrack.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
	titanStaggerTrack.BorderSizePixel = 0
	titanStaggerTrack.ZIndex = 14
	titanStaggerTrack.Parent = titanStaggerBar
	Instance.new("UICorner", titanStaggerTrack).CornerRadius = UDim.new(1, 0)

	local titanStaggerFill = Instance.new("Frame")
	titanStaggerFill.Name = "CountdownFill"
	titanStaggerFill.Size = UDim2.fromScale(1, 1)
	titanStaggerFill.BackgroundColor3 = Color3.fromRGB(255, 210, 75)
	titanStaggerFill.BorderSizePixel = 0
	titanStaggerFill.ZIndex = 15
	titanStaggerFill.Parent = titanStaggerTrack
	Instance.new("UICorner", titanStaggerFill).CornerRadius = UDim.new(1, 0)

	local titanStaggerGrad = Instance.new("UIGradient")
	titanStaggerGrad.Rotation = 0
	titanStaggerGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 60)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 232, 110)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(85, 245, 255)),
	})
	titanStaggerGrad.Parent = titanStaggerFill

	local breachLinkPill = Instance.new("Frame")
	breachLinkPill.Name = "BreachLinkPill"
	breachLinkPill.AnchorPoint = Vector2.new(0.5, 0)
	breachLinkPill.Size = UDim2.fromOffset(270, 22)
	breachLinkPill.Position = UDim2.new(0.5, 0, 0, 104)
	breachLinkPill.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
	breachLinkPill.BackgroundTransparency = 0.12
	breachLinkPill.ClipsDescendants = true
	breachLinkPill.ZIndex = 13
	breachLinkPill.Visible = false
	breachLinkPill.Parent = screenGui
	Instance.new("UICorner", breachLinkPill).CornerRadius = UDim.new(0, 8)

	local breachLinkStroke = Instance.new("UIStroke")
	breachLinkStroke.Color = Color3.fromRGB(120, 225, 255)
	breachLinkStroke.Thickness = 1.6
	breachLinkStroke.Transparency = 0.08
	breachLinkStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	breachLinkStroke.Parent = breachLinkPill

	local breachLinkLabel = Instance.new("TextLabel")
	breachLinkLabel.Name = "LinkLabel"
	breachLinkLabel.Size = UDim2.new(1, -14, 1, -3)
	breachLinkLabel.Position = UDim2.fromOffset(7, 0)
	breachLinkLabel.BackgroundTransparency = 1
	breachLinkLabel.Font = Enum.Font.GothamBold
	breachLinkLabel.TextScaled = false
	breachLinkLabel.TextSize = 11
	breachLinkLabel.TextColor3 = Color3.fromRGB(220, 245, 255)
	breachLinkLabel.Text = "⚡ 1 VON 2 TREFFERN (3.5s)"
	breachLinkLabel.TextTruncate = Enum.TextTruncate.AtEnd
	breachLinkLabel.ZIndex = 14
	breachLinkLabel.Parent = breachLinkPill

	local breachLinkTrack = Instance.new("Frame")
	breachLinkTrack.Name = "CountdownTrack"
	breachLinkTrack.Size = UDim2.new(1, -12, 0, 2)
	breachLinkTrack.Position = UDim2.new(0, 6, 1, -3)
	breachLinkTrack.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
	breachLinkTrack.BorderSizePixel = 0
	breachLinkTrack.ZIndex = 14
	breachLinkTrack.Parent = breachLinkPill
	Instance.new("UICorner", breachLinkTrack).CornerRadius = UDim.new(1, 0)

	local breachLinkFill = Instance.new("Frame")
	breachLinkFill.Name = "CountdownFill"
	breachLinkFill.Size = UDim2.fromScale(1, 1)
	breachLinkFill.BackgroundColor3 = Color3.fromRGB(120, 225, 255)
	breachLinkFill.BorderSizePixel = 0
	breachLinkFill.ZIndex = 15
	breachLinkFill.Parent = breachLinkTrack
	Instance.new("UICorner", breachLinkFill).CornerRadius = UDim.new(1, 0)

	-- 1c. Titan Shield Banner (Y = 80..104)
	local titanShieldPill = Instance.new("TextLabel")
	titanShieldPill.Name = "TitanShieldPill"
	titanShieldPill.Size = UDim2.fromOffset(480, 28)
	titanShieldPill.Position = UDim2.new(0.5, -240, 0, 80)
	titanShieldPill.BackgroundColor3 = Color3.fromRGB(28, 16, 44)
	titanShieldPill.BackgroundTransparency = 0.12
	titanShieldPill.Text = "⚡ SCHILD AN! Zerschneide die Kristalle!"
	titanShieldPill.TextColor3 = Color3.fromRGB(238, 198, 255)
	titanShieldPill.TextScaled = false
	titanShieldPill.TextSize = 15
	titanShieldPill.TextTruncate = Enum.TextTruncate.AtEnd
	titanShieldPill.Font = Enum.Font.GothamBold
	titanShieldPill.ZIndex = 12
	titanShieldPill.Visible = false
	titanShieldPill.Parent = screenGui
	UiTheme.stylePanel(titanShieldPill, UiTheme.COLORS.PURPLE, 8)

	local shieldPillPadding = Instance.new("UIPadding")
	shieldPillPadding.PaddingLeft = UDim.new(0, 10)
	shieldPillPadding.PaddingRight = UDim.new(0, 10)
	shieldPillPadding.Parent = titanShieldPill

	local shieldPillStroke = titanShieldPill:FindFirstChildOfClass("UIStroke")
	if shieldPillStroke then
		shieldPillStroke.Thickness = 2
		shieldPillStroke.Transparency = 0.05
	end

	-- 1d. Overload Phase & 3× Heat Vent Pill (integrated in _layoutTopBanners, zero overlap)
	local overloadPhasePill = Instance.new("Frame")
	overloadPhasePill.Name = "OverloadPhasePill"
	overloadPhasePill.AnchorPoint = Vector2.new(0.5, 0.5)
	overloadPhasePill.Size = UDim2.fromOffset(480, 24)
	overloadPhasePill.Position = UDim2.new(0.5, 0, 0, 92)
	overloadPhasePill.BackgroundColor3 = Color3.fromRGB(74, 34, 12)
	overloadPhasePill.BackgroundTransparency = 0.1
	overloadPhasePill.ClipsDescendants = true
	overloadPhasePill.ZIndex = 12
	overloadPhasePill.Visible = false
	overloadPhasePill.Parent = screenGui
	Instance.new("UICorner", overloadPhasePill).CornerRadius = UDim.new(0, 12)

	local overloadPhaseScale = Instance.new("UIScale")
	overloadPhaseScale.Scale = 0.9
	overloadPhaseScale.Parent = overloadPhasePill

	local overloadPhaseStroke = Instance.new("UIStroke")
	overloadPhaseStroke.Color = Color3.fromRGB(255, 162, 42)
	overloadPhaseStroke.Thickness = 2
	overloadPhaseStroke.Transparency = 0.05
	overloadPhaseStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	overloadPhaseStroke.Parent = overloadPhasePill

	local overloadVentFill = Instance.new("Frame")
	overloadVentFill.Name = "VentFillBar"
	overloadVentFill.Size = UDim2.fromScale(0, 1)
	overloadVentFill.BackgroundColor3 = Color3.fromRGB(255, 152, 34)
	overloadVentFill.BackgroundTransparency = 0.14
	overloadVentFill.BorderSizePixel = 0
	overloadVentFill.ZIndex = 13
	overloadVentFill.Visible = false
	overloadVentFill.Parent = overloadPhasePill
	Instance.new("UICorner", overloadVentFill).CornerRadius = UDim.new(0, 12)

	local overloadVentGrad = Instance.new("UIGradient")
	overloadVentGrad.Rotation = 0
	overloadVentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 118, 22)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 178, 42)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 224, 108)),
	})
	overloadVentGrad.Parent = overloadVentFill

	local overloadPhaseLabel = Instance.new("TextLabel")
	overloadPhaseLabel.Name = "Label"
	overloadPhaseLabel.Size = UDim2.new(1, -20, 1, 0)
	overloadPhaseLabel.Position = UDim2.fromOffset(10, 0)
	overloadPhaseLabel.BackgroundTransparency = 1
	overloadPhaseLabel.Font = Enum.Font.GothamBold
	overloadPhaseLabel.TextScaled = false
	overloadPhaseLabel.TextSize = 12
	overloadPhaseLabel.TextColor3 = Color3.fromRGB(255, 246, 220)
	overloadPhaseLabel.TextStrokeColor3 = Color3.fromRGB(36, 14, 4)
	overloadPhaseLabel.TextStrokeTransparency = 0.55
	overloadPhaseLabel.Text = "⚡ OVERLOAD-PHASE (<40%) — HITZEVENT & GEYSIRE AKTIV!"
	overloadPhaseLabel.TextTruncate = Enum.TextTruncate.AtEnd
	overloadPhaseLabel.ZIndex = 14
	overloadPhaseLabel.Parent = overloadPhasePill

	-- 1e. Overheat Zone Pill (Active during OverloadPhaseState.active == true, zero overlap)
	local overheatZonePill = Instance.new("Frame")
	overheatZonePill.Name = "OverheatZonePill"
	overheatZonePill.AnchorPoint = Vector2.new(1, 1)
	overheatZonePill.Size = UDim2.fromOffset(272, 24)
	overheatZonePill.Position = UDim2.new(0.5, -222, 1, -44)
	overheatZonePill.BackgroundColor3 = Color3.fromRGB(68, 26, 8)
	overheatZonePill.BackgroundTransparency = 0.1
	overheatZonePill.ClipsDescendants = true
	overheatZonePill.ZIndex = 12
	overheatZonePill.Visible = false
	overheatZonePill.Parent = screenGui
	Instance.new("UICorner", overheatZonePill).CornerRadius = UDim.new(0, 12)

	local overheatZoneScale = Instance.new("UIScale")
	overheatZoneScale.Scale = 0.85
	overheatZoneScale.Parent = overheatZonePill

	local overheatZoneStroke = Instance.new("UIStroke")
	overheatZoneStroke.Color = Color3.fromRGB(255, 138, 24)
	overheatZoneStroke.Thickness = 2
	overheatZoneStroke.Transparency = 0.05
	overheatZoneStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	overheatZoneStroke.Parent = overheatZonePill

	local overheatZoneLabel = Instance.new("TextLabel")
	overheatZoneLabel.Name = "Label"
	overheatZoneLabel.Size = UDim2.new(1, -16, 1, 0)
	overheatZoneLabel.Position = UDim2.fromOffset(8, 0)
	overheatZoneLabel.BackgroundTransparency = 1
	overheatZoneLabel.Font = Enum.Font.GothamBold
	overheatZoneLabel.TextScaled = false
	overheatZoneLabel.TextSize = 11
	overheatZoneLabel.TextColor3 = Color3.fromRGB(255, 240, 200)
	overheatZoneLabel.TextStrokeColor3 = Color3.fromRGB(40, 12, 2)
	overheatZoneLabel.TextStrokeTransparency = 0.5
	overheatZoneLabel.Text = "⚡ REAKTOR-HITZE +25% SCHADEN!"
	overheatZoneLabel.TextTruncate = Enum.TextTruncate.AtEnd
	overheatZoneLabel.ZIndex = 13
	overheatZoneLabel.Parent = overheatZonePill

	local alarmBanner = Instance.new("TextLabel")
	alarmBanner.Size = UDim2.fromOffset(440, 26)
	alarmBanner.Position = UDim2.new(0.5, -220, 0, 108)
	alarmBanner.BackgroundColor3 = UiTheme.COLORS.RED
	alarmBanner.Text = "CORE ALARM AKTIV!"
	alarmBanner.TextColor3 = Color3.fromRGB(255, 255, 255)
	alarmBanner.TextScaled = false
	alarmBanner.TextSize = 12
	alarmBanner.TextTruncate = Enum.TextTruncate.AtEnd
	alarmBanner.Font = Enum.Font.GothamBold
	alarmBanner.Visible = false
	alarmBanner.Parent = screenGui
	Instance.new("UICorner", alarmBanner).CornerRadius = UDim.new(0, 6)

	local worldEventPill = Instance.new("TextLabel")
	worldEventPill.Name = "WorldEventPill"
	worldEventPill.Size = UDim2.fromOffset(440, 24)
	worldEventPill.Position = UDim2.new(0.5, -220, 0, 138)
	worldEventPill.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	worldEventPill.Text = ""
	worldEventPill.TextColor3 = UiTheme.COLORS.OCHRE
	worldEventPill.TextScaled = false
	worldEventPill.TextSize = 15
	worldEventPill.TextTruncate = Enum.TextTruncate.AtEnd
	worldEventPill.TextWrapped = true
	worldEventPill.Font = Enum.Font.GothamBold
	worldEventPill.Visible = false
	worldEventPill.Parent = screenGui
	UiTheme.stylePanel(worldEventPill, UiTheme.COLORS.OCHRE, 6)

	local function _getTutorialBannerBounds(): (boolean, number, number)
		local tutGui = playerGui:FindFirstChild("ScrapTitanTutorialGui")
		local tutBanner = if tutGui then tutGui:FindFirstChild("TutorialBanner") else nil
		-- neues HUD: das Ziel steht unten und braucht oben keinen Platz
		if
			not FeatureFlags.NEW_HUD
			and tutBanner
			and tutBanner:IsA("GuiObject")
			and tutBanner.Visible
		then
			local topY = tutBanner.Position.Y.Offset
			local height = tutBanner.Size.Y.Offset
			return true, topY, topY + height
		end
		return false, 96, 132
	end

	local function _layoutOverheatZonePill(): boolean
		local cam = Workspace.CurrentCamera
		local vpSize = if cam then cam.ViewportSize else Vector2.new(1280, 720)
		local scale = math.max(uiScale.Scale, 0.01)
		local guiWidth = if screenGui.AbsoluteSize.X > 0
			then (screenGui.AbsoluteSize.X / scale)
			else (vpSize.X / scale)

		if guiWidth >= 1160 then
			overheatZonePill.AnchorPoint = Vector2.new(1, 1)
			overheatZonePill.Position = UDim2.new(0.5, -222, 1, -44)
			return true
		end

		overheatZonePill.AnchorPoint = Vector2.new(0.5, 0.5)
		return false
	end

	local function _getGuiMetrics(): (number, number)
		local cam = Workspace.CurrentCamera
		local vpSize = if cam then cam.ViewportSize else Vector2.new(1280, 720)
		local scale = math.max(uiScale.Scale, 0.01)
		local guiWidth = if screenGui.AbsoluteSize.X > 0
			then (screenGui.AbsoluteSize.X / scale)
			else (vpSize.X / scale)
		local guiHeight = if screenGui.AbsoluteSize.Y > 0
			then (screenGui.AbsoluteSize.Y / scale)
			else (vpSize.Y / scale)
		return guiWidth, guiHeight
	end

	local function _layoutTopBanners(): ()
		local guiWidth, guiHeight = _getGuiMetrics()
		local titanW = if guiWidth < 1080
			then math.clamp(math.floor(guiWidth - 660), 260, 440)
			else 440
		titanFrame.Size = UDim2.fromOffset(titanW, 38)
		titanFrame.Position = UDim2.new(0.5, -math.floor(titanW * 0.5), 0, 6)

		local nextY = if cannonSubBarRow.Visible then 72 else 48
		if mutatorBadgePill.Visible then
			mutatorBadgePill.Position = UDim2.new(0.5, 0, 0, nextY)
			nextY += 20
		end
		if titanStaggerBar.Visible then
			titanStaggerBar.Position = UDim2.new(0.5, 0, 0, nextY)
			nextY += 30
		elseif breachLinkPill.Visible then
			breachLinkPill.Position = UDim2.new(0.5, 0, 0, nextY)
			nextY += 26
		end

		local tutGui = playerGui:FindFirstChild("ScrapTitanTutorialGui")
		local tutBanner = if tutGui then tutGui:FindFirstChild("TutorialBanner") else nil

		-- O75: ein einziger Meldungs-Slot unter der Titan-Leiste (hoechstens 2 Elemente oben Mitte)
		local slotTaken = false
		local function claim(obj: GuiObject?, height: number, position: UDim2): ()
			if not obj or not obj.Visible then
				return
			end
			if slotTaken then
				obj.Position = UDim2.new(0.5, position.X.Offset, -1, 0)
				return
			end
			slotTaken = true
			obj.Position = position
			nextY += height + 4
		end

		-- Das Ziel hat immer Vorrang und verschwindet nie
		if not FeatureFlags.NEW_HUD and tutBanner and tutBanner:IsA("GuiObject") then
			claim(
				tutBanner,
				tutBanner.Size.Y.Offset,
				UDim2.new(0.5, -math.floor(tutBanner.Size.X.Offset * 0.5), 0, nextY)
			)
		end

		claim(
			screenGui:FindFirstChild("BossWarnPill") :: GuiObject?,
			44,
			UDim2.new(0.5, 0, 0, nextY)
		)
		claim(alarmBanner, 26, UDim2.new(0.5, -220, 0, nextY))
		claim(overloadPhasePill, 24, UDim2.new(0.5, 0, 0, nextY + 12))

		if overheatZonePill.Visible and not _layoutOverheatZonePill() then
			claim(overheatZonePill, 24, UDim2.new(0.5, 0, 0, nextY + 12))
		end
		-- schmal genug, dass Geld-Feld und Bonus frei bleiben
		local shieldW = math.clamp(math.floor(guiWidth - 440), 230, 480)
		local shieldH = if shieldW < 300 then 40 else 28
		titanShieldPill.TextWrapped = true
		titanShieldPill.TextSize = 15 -- unter 14 ist am Handy nicht lesbar
		titanShieldPill.Size = UDim2.fromOffset(shieldW, shieldH)
		claim(titanShieldPill, shieldH, UDim2.new(0.5, -math.floor(shieldW / 2), 0, nextY))
		local eventBanners: { GuiObject? } = {
			_bossCounterBanner,
			_bossRushBanner,
			_endgameAttackBanner,
			_magneticSurgeBanner,
			_finisherChainBadge,
		}
		-- am Handy schmaler und zweizeilig, sonst liegt das Geld-Feld darueber
		local pillW = math.clamp(math.floor(guiWidth - 440), 230, 440)
		local pillH = if pillW < 440 then 46 else 36
		for i = 1, 5 do
			local banner = eventBanners[i]
			if banner then
				banner.Size = UDim2.fromOffset(pillW, pillH)
				if banner:IsA("TextLabel") then
					banner.TextWrapped = true
					banner.TextSize = 15
				end
				claim(banner, pillH, UDim2.new(0.5, -math.floor(pillW / 2), 0, nextY))
			end
		end
		worldEventPill.Size = UDim2.fromOffset(pillW, pillH)
		claim(worldEventPill, pillH, UDim2.new(0.5, -math.floor(pillW / 2), 0, nextY))

		local comboBanner = screenGui:FindFirstChild("ComboBannerPill")

		if comboBanner and comboBanner:IsA("GuiObject") then
			local comboTopY = math.max(196, nextY + 4)
			local bottomLimitY = guiHeight - 148
			if comboTopY + 44 > bottomLimitY and guiWidth >= 1420 then
				comboBanner.Position = UDim2.new(0.5, 224, 0, 112)
			else
				comboBanner.Position =
					UDim2.new(0.5, -170, 0, math.min(comboTopY, math.max(112, bottomLimitY - 46)))
			end
		end

		local radar = screenGui:FindFirstChild("TacticalRadar")
		local actionFeed = screenGui:FindFirstChild("ActionFeedFrame")
		if guiHeight < 520 then
			if radar and radar:IsA("GuiObject") then
				radar.Position = if _raidTrackerFrame and _raidTrackerFrame.Visible
					then UDim2.new(1, -146, 1, -245)
					else UDim2.new(1, -146, 1, -252)
			end
			if actionFeed and actionFeed:IsA("GuiObject") then
				actionFeed.ClipsDescendants = true
				actionFeed.Size = UDim2.fromOffset(250, 82)
			end
		else
			if radar and radar:IsA("GuiObject") then
				radar.Position = UDim2.new(1, -146, 1, -264)
			end
			if actionFeed and actionFeed:IsA("GuiObject") then
				actionFeed.ClipsDescendants = true
				actionFeed.Size = UDim2.fromOffset(250, 82)
			end
		end
	end

	screenGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == "BossWarnPill" and child:IsA("GuiObject") then
			child:GetPropertyChangedSignal("Visible"):Connect(function()
				task.defer(_layoutTopBanners)
			end)
		end
	end)

	local shieldPulseTween: Tween? = nil
	local function _updateTitanShieldPill(): ()
		local isActive = Workspace:GetAttribute("TitanShieldActive") == true
			and Workspace:GetAttribute("TitanCoreExposed") ~= true
			and _nearTitan()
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
	task.spawn(function()
		while screenGui.Parent do
			task.wait(0.5)
			local active = Workspace:GetAttribute("TitanShieldActive") == true
				and Workspace:GetAttribute("TitanCoreExposed") ~= true
				and _nearTitan()
			if active ~= titanShieldPill.Visible then
				_updateTitanShieldPill()
			end
		end
	end)
	_updateTitanShieldPill()
	Workspace:GetAttributeChangedSignal("TitanShieldActive"):Connect(_updateTitanShieldPill)
	Workspace:GetAttributeChangedSignal("TitanCoreExposed"):Connect(_updateTitanShieldPill)

	_initMagneticSurgeBanner(screenGui, function()
		if _onViewportResize then
			_onViewportResize()
		else
			_layoutTopBanners()
		end
	end)

	_initEndgameAttackBanner(screenGui, function()
		if _onViewportResize then
			_onViewportResize()
		else
			_layoutTopBanners()
		end
	end)

	_initBossRushBanner(screenGui, function()
		if _onViewportResize then
			_onViewportResize()
		else
			_layoutTopBanners()
		end
	end)

	_initFinisherChainBadge(screenGui, function()
		if _onViewportResize then
			_onViewportResize()
		else
			_layoutTopBanners()
		end
	end)
	_initFlashDealTicker(screenGui)
	_initRareDropBanner(screenGui)
	_initZoneBannerHud(screenGui)
	_initHazardDeathOverlay(screenGui)
	_initCoreExtractionHud(screenGui)
	_initBossCounterBanner(screenGui, function()
		if _onViewportResize then
			_onViewportResize()
		else
			_layoutTopBanners()
		end
	end)
	_initFastTravelHud(screenGui, _openExclusive)
	_initDroneFusionHud(screenGui, _openExclusive)
	_initServerOverdriveHud(screenGui)
	_initVolatileCargoHud(screenGui)
	_initBossPhaseHud(screenGui)
	_initServerBountyHud(screenGui)
	require(script.Parent:WaitForChild("Overhaul72Hud")).init(screenGui) -- O72: 0 neue Locals
	_initRaidTrackerHud(screenGui, function()
		if _onViewportResize then
			_onViewportResize()
		else
			_layoutTopBanners()
		end
	end)
	_initRaidMvpBanner(screenGui)

	-- 2. Top Left: Player Card (Cash, Combo, Gewicht, Schild, Drop) — unterhalb Roblox Topbar
	local statsFrame = Instance.new("Frame")
	statsFrame.Name = "StatsCard"
	statsFrame.Size = UDim2.fromOffset(250, 152)
	statsFrame.Position = UDim2.fromOffset(14, 58)
	statsFrame.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	statsFrame.BackgroundTransparency = 0.08
	statsFrame.ZIndex = 12
	statsFrame.Parent = screenGui
	Instance.new("UICorner", statsFrame).CornerRadius = UiTheme.RADII.MD

	local statsStroke = Instance.new("UIStroke")
	statsStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	statsStroke.Thickness = UiTheme.STROKES.HAIRLINE
	statsStroke.Transparency = 0.25
	statsStroke.Parent = statsFrame

	local statsTopAccent = Instance.new("Frame")
	statsTopAccent.Name = "TopAccent"
	statsTopAccent.Size = UDim2.new(1, -20, 0, 2)
	statsTopAccent.Position = UDim2.fromOffset(10, 0)
	statsTopAccent.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	statsTopAccent.BorderSizePixel = 0
	statsTopAccent.ZIndex = 13
	statsTopAccent.Parent = statsFrame

	local cashLabel = Instance.new("TextLabel")
	cashLabel.Name = "CashLabel"
	cashLabel.Size = UDim2.new(1, -20, 0, 26)
	cashLabel.Position = UDim2.fromOffset(10, 8)
	cashLabel.BackgroundTransparency = 1
	cashLabel.TextXAlignment = Enum.TextXAlignment.Left
	cashLabel.Text = "$0  (+$0/s)"
	cashLabel.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	cashLabel.TextScaled = true
	cashLabel.Font = Enum.Font.GothamBlack
	cashLabel.ZIndex = 13
	cashLabel.Parent = statsFrame

	local cashSizeConstraint = Instance.new("UITextSizeConstraint")
	cashSizeConstraint.MaxTextSize = 22
	cashSizeConstraint.MinTextSize = 12
	cashSizeConstraint.Parent = cashLabel

	local comboLabel = Instance.new("TextLabel")
	comboLabel.Name = "ComboDockLabel"
	comboLabel.Size = UDim2.new(1, -20, 0, 18)
	comboLabel.Position = UDim2.fromOffset(10, 36)
	comboLabel.BackgroundTransparency = 1
	comboLabel.TextXAlignment = Enum.TextXAlignment.Left
	comboLabel.Text = "Kombo: 1.0× | Dock #-"
	comboLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	comboLabel.TextSize = 12
	comboLabel.TextTruncate = Enum.TextTruncate.AtEnd
	comboLabel.Font = Enum.Font.GothamBold
	comboLabel.ZIndex = 13
	comboLabel.Parent = statsFrame

	local weightLabel = Instance.new("TextLabel")
	weightLabel.Name = "WeightLabel"
	weightLabel.Size = UDim2.new(1, -20, 0, 16)
	weightLabel.Position = UDim2.fromOffset(10, 58)
	weightLabel.BackgroundTransparency = 1
	weightLabel.TextXAlignment = Enum.TextXAlignment.Left
	weightLabel.Text = "Traglast: 0 / 30 kg"
	weightLabel.TextColor3 = UiTheme.COLORS.TEXT_DIM
	weightLabel.TextSize = 12
	weightLabel.TextTruncate = Enum.TextTruncate.AtEnd
	weightLabel.Font = Enum.Font.GothamBold
	weightLabel.ZIndex = 13
	weightLabel.Parent = statsFrame

	local wBg = Instance.new("Frame")
	wBg.Name = "WeightTrack"
	wBg.Size = UDim2.new(1, -20, 0, 8)
	wBg.Position = UDim2.fromOffset(10, 78)
	wBg.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	wBg.BorderSizePixel = 0
	wBg.ZIndex = 13
	wBg.Parent = statsFrame
	Instance.new("UICorner", wBg).CornerRadius = UiTheme.RADII.PILL

	local wFill = Instance.new("Frame")
	wFill.Name = "WeightFill"
	wFill.Size = UDim2.fromScale(0, 1)
	wFill.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
	wFill.BorderSizePixel = 0
	wFill.ZIndex = 14
	wFill.Parent = wBg
	Instance.new("UICorner", wFill).CornerRadius = UiTheme.RADII.PILL

	local shieldBtn = UiTheme.createTacticalButton(
		statsFrame,
		"ShieldBtn",
		"Schild: AN",
		Color3.fromRGB(24, 72, 102),
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.new(0.56, -12, 0, 34),
		UiTheme.COLORS.ACCENT_CYAN
	)
	shieldBtn.Position = UDim2.fromOffset(10, 102)
	shieldBtn.TextSize = 12
	shieldBtn.TextTruncate = Enum.TextTruncate.AtEnd
	local shieldBtnPadding = Instance.new("UIPadding")
	shieldBtnPadding.PaddingLeft = UDim.new(0, 4)
	shieldBtnPadding.PaddingRight = UDim.new(0, 4)
	shieldBtnPadding.Parent = shieldBtn
	shieldBtn.Activated:Connect(function()
		Remotes.get("ToggleDockShield"):FireServer()
	end)

	local dropBtn = UiTheme.createTacticalButton(
		statsFrame,
		"DropBtn",
		"Drop",
		Color3.fromRGB(110, 34, 42),
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.new(0.44, -12, 0, 34),
		UiTheme.COLORS.ACCENT_DANGER
	)
	dropBtn.Position = UDim2.new(0.56, 2, 0, 102)
	dropBtn.TextSize = 12
	dropBtn.TextTruncate = Enum.TextTruncate.AtEnd
	local dropBtnPadding = Instance.new("UIPadding")
	dropBtnPadding.PaddingLeft = UDim.new(0, 4)
	dropBtnPadding.PaddingRight = UDim.new(0, 4)
	dropBtnPadding.Parent = dropBtn
	dropBtn.Activated:Connect(function()
		Remotes.get("DropScrap"):FireServer()
	end)

	-- 3. Left 2x4 Industrial Icon-Tile Grid (Shop, Crate, Index, Quests, Social, Skills, Daily, Pass)
	local railFrame = Instance.new("Frame")
	railFrame.Name = "NavTileGrid"
	railFrame.Size = UDim2.fromOffset(182, 186)
	railFrame.Position = UDim2.fromOffset(14, 218)
	railFrame.BackgroundTransparency = 1
	railFrame.ZIndex = 12
	railFrame.Parent = screenGui

	local railGridLayout = Instance.new("UIGridLayout")
	railGridLayout.CellSize = UDim2.fromOffset(88, 42)
	railGridLayout.CellPadding = UDim2.fromOffset(6, 6)
	railGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	railGridLayout.FillDirection = Enum.FillDirection.Horizontal
	railGridLayout.FillDirectionMaxCells = 2
	railGridLayout.Parent = railFrame

	local navTiles: { [string]: UiTheme.NavTileHandle } = {}
	local dailyDotScale: UIScale? = nil
	local dailyDotPulseTween: Tween? = nil
	local railItems = {
		{ id = "Shop", glyph = "⚙", label = "SHOP", color = UiTheme.COLORS.ACCENT_AMBER },
		{ id = "Crate", glyph = "■", label = "CRATE", color = UiTheme.COLORS.ACCENT_MAGENTA },
		{ id = "Index", glyph = "◆", label = "INDEX", color = UiTheme.COLORS.ACCENT_CYAN },
		{ id = "Quests", glyph = "✓", label = "QUESTS", color = UiTheme.COLORS.ACCENT_SUCCESS },
		{ id = "Social", glyph = "⇄", label = "SOCIAL", color = Color3.fromRGB(115, 200, 255) },
		{ id = "Skills", glyph = "⚡", label = "SKILLS", color = UiTheme.COLORS.ACCENT_DANGER },
		{ id = "Daily", glyph = "★", label = "DAILY", color = UiTheme.COLORS.ACCENT_SUCCESS },
		{ id = "Pass", glyph = "◆", label = "PASS", color = UiTheme.COLORS.ACCENT_CYAN },
	}
	local railHoverTween = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for idx, r in ipairs(railItems) do
		local tile =
			UiTheme.createNavTile(railFrame, "NavTile_" .. r.id, r.glyph, r.label, r.color, idx)
		navTiles[r.id] = tile

		local btn = tile.button
		local railStroke = btn:FindFirstChildOfClass("UIStroke")
		local baseBg = btn.BackgroundColor3
		local hoverBg = baseBg:Lerp(Color3.new(1, 1, 1), 0.18)

		btn.MouseEnter:Connect(function()
			TweenService:Create(btn, railHoverTween, { BackgroundColor3 = hoverBg }):Play()
			if railStroke then
				TweenService:Create(railStroke, railHoverTween, {
					Transparency = 0.05,
					Thickness = UiTheme.STROKES.PANEL,
				}):Play()
			end
		end)
		btn.MouseLeave:Connect(function()
			TweenService:Create(btn, railHoverTween, { BackgroundColor3 = baseBg }):Play()
			if railStroke then
				TweenService:Create(railStroke, railHoverTween, {
					Transparency = 0.35,
					Thickness = UiTheme.STROKES.HAIRLINE,
				}):Play()
			end
		end)
		btn.Activated:Connect(function()
			_openExclusive(r.id)
		end)

		if r.id == "Daily" then
			local dotScale = Instance.new("UIScale")
			dotScale.Scale = 1
			dotScale.Parent = tile.badge
			dailyDotScale = dotScale
		end
	end

	-- 4. Top Right: Style-Button + Settings-Button + Live Dock-Kompass (PlayerList deaktiviert)
	local styleBtn = Instance.new("TextButton")
	styleBtn.Name = "StyleTopBtn"
	styleBtn.Size = UDim2.fromOffset(74, 46)
	styleBtn.Position = UDim2.new(1, -320, 0, 12)
	styleBtn.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	styleBtn.BackgroundTransparency = 0.12
	styleBtn.AutoButtonColor = false
	styleBtn.Text = "◆ STYLE"
	styleBtn.TextSize = 12
	styleBtn.TextColor3 = UiTheme.COLORS.ACCENT_MAGENTA
	styleBtn.Font = Enum.Font.GothamBlack
	styleBtn.TextTruncate = Enum.TextTruncate.AtEnd
	styleBtn.ZIndex = 12
	styleBtn.Parent = screenGui
	Instance.new("UICorner", styleBtn).CornerRadius = UiTheme.RADII.MD
	local styleStroke = Instance.new("UIStroke")
	styleStroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	styleStroke.Thickness = UiTheme.STROKES.HAIRLINE
	styleStroke.Transparency = 0.25
	styleStroke.Parent = styleBtn
	UiTheme.addButtonJuice(styleBtn)
	styleBtn.Activated:Connect(function()
		_openExclusive("Style")
	end)

	local settingsBtn = Instance.new("TextButton")
	settingsBtn.Name = "SettingsTopBtn"
	settingsBtn.Size = UDim2.fromOffset(46, 46)
	settingsBtn.Position = UDim2.new(1, -238, 0, 12)
	settingsBtn.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	settingsBtn.BackgroundTransparency = 0.12
	settingsBtn.AutoButtonColor = false
	settingsBtn.Text = "⚙"
	settingsBtn.TextSize = 20
	settingsBtn.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	settingsBtn.Font = Enum.Font.GothamBold
	settingsBtn.ZIndex = 12
	settingsBtn.Parent = screenGui
	Instance.new("UICorner", settingsBtn).CornerRadius = UiTheme.RADII.MD
	local settingsStroke = Instance.new("UIStroke")
	settingsStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	settingsStroke.Thickness = UiTheme.STROKES.HAIRLINE
	settingsStroke.Transparency = 0.25
	settingsStroke.Parent = settingsBtn
	UiTheme.addButtonJuice(settingsBtn)
	UiTheme.addIconJump(settingsBtn, settingsBtn) -- O73: Settings-Zahnrad huepft (0 neue Locals)
	settingsBtn.Activated:Connect(function()
		_openExclusive("Settings")
	end)

	local compassFrame = Instance.new("Frame")
	compassFrame.Name = "DockCompassPill"
	compassFrame.Size = UDim2.fromOffset(170, 46)
	compassFrame.Position = UDim2.new(1, -184, 0, 12)
	compassFrame.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	compassFrame.BackgroundTransparency = 0.12
	compassFrame.ZIndex = 12
	compassFrame.Parent = screenGui
	Instance.new("UICorner", compassFrame).CornerRadius = UiTheme.RADII.MD
	local compassStroke = Instance.new("UIStroke")
	compassStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	compassStroke.Thickness = UiTheme.STROKES.HAIRLINE
	compassStroke.Transparency = 0.25
	compassStroke.Parent = compassFrame

	local compassArrow = Instance.new("TextLabel")
	compassArrow.Size = UDim2.fromOffset(32, 32)
	compassArrow.Position = UDim2.fromOffset(8, 7)
	compassArrow.BackgroundTransparency = 1
	compassArrow.Text = "^"
	compassArrow.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	compassArrow.TextScaled = true
	compassArrow.Font = Enum.Font.GothamBold
	compassArrow.ZIndex = 13
	compassArrow.Parent = compassFrame

	local compassText = Instance.new("TextLabel")
	compassText.Size = UDim2.new(1, -48, 1, -6)
	compassText.Position = UDim2.fromOffset(42, 3)
	compassText.BackgroundTransparency = 1
	compassText.Text = "DOCK #-\n--m"
	compassText.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	compassText.TextScaled = true
	compassText.Font = Enum.Font.GothamBold
	compassText.ZIndex = 13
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
	hotbarFrame.Name = "GadgetHotbar"
	hotbarFrame.Size = UDim2.fromOffset(420, 52)
	hotbarFrame.Position = UDim2.new(0.5, -210, 1, -92)
	hotbarFrame.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	hotbarFrame.BackgroundTransparency = 0.08
	hotbarFrame.ZIndex = 12
	hotbarFrame.Parent = screenGui
	Instance.new("UICorner", hotbarFrame).CornerRadius = UiTheme.RADII.MD

	local hotbarStroke = Instance.new("UIStroke")
	hotbarStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	hotbarStroke.Thickness = UiTheme.STROKES.HAIRLINE
	hotbarStroke.Transparency = 0.25
	hotbarStroke.Parent = hotbarFrame

	local gadgetButtons: { [GadgetConfig.GadgetId]: TextButton } = {}
	for idx, gId in ipairs(GadgetConfig.GADGET_ORDER) do
		local def = GadgetConfig.GADGETS[gId]
		local btn = Instance.new("TextButton")
		btn.Name = "Gadget_" .. gId
		btn.Size = UDim2.fromOffset(78, 42)
		btn.Position = UDim2.fromOffset(6 + (idx - 1) * 82, 5)
		btn.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
		btn.AutoButtonColor = false
		btn.Text = string.format("[%s] %s\n$%d", def.hotkey, def.displayName, def.cost)
		btn.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		btn.TextScaled = true
		btn.Font = Enum.Font.GothamBold
		btn.ZIndex = 13
		btn.Parent = hotbarFrame
		Instance.new("UICorner", btn).CornerRadius = UiTheme.RADII.SM

		local slotStroke = Instance.new("UIStroke")
		slotStroke.Color = UiTheme.COLORS.ACCENT_CYAN
		slotStroke.Thickness = UiTheme.STROKES.HAIRLINE
		slotStroke.Transparency = 0.55
		slotStroke.Parent = btn

		local slotConstraint = Instance.new("UITextSizeConstraint")
		slotConstraint.MaxTextSize = 12
		slotConstraint.MinTextSize = 9
		slotConstraint.Parent = btn

		UiTheme.addButtonJuice(btn)
		btn.Activated:Connect(function()
			onGadgetPressed(gId)
		end)
		gadgetButtons[gId] = btn
	end

	-- 5a. Aerial Ready Pill (Adaptive Safe-Area HUD Indicator above Gadget Hotbar)
	local aerialReadyPill = Instance.new("Frame")
	aerialReadyPill.Name = "AerialReadyPill"
	aerialReadyPill.AnchorPoint = Vector2.new(0.5, 1)
	aerialReadyPill.Position = UDim2.new(0.5, 0, 1, -102)
	aerialReadyPill.Size = UDim2.fromOffset(348, 28)
	aerialReadyPill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	aerialReadyPill.BackgroundTransparency = 0.14
	aerialReadyPill.Visible = false
	aerialReadyPill.ZIndex = 12
	aerialReadyPill.Parent = screenGui
	Instance.new("UICorner", aerialReadyPill).CornerRadius = UDim.new(0, 8)

	local aerialPillScale = Instance.new("UIScale")
	aerialPillScale.Scale = 1
	aerialPillScale.Parent = aerialReadyPill

	local aerialStroke = Instance.new("UIStroke")
	aerialStroke.Color = Color3.fromRGB(85, 240, 255)
	aerialStroke.Thickness = 1.6
	aerialStroke.Transparency = 0.08
	aerialStroke.Parent = aerialReadyPill

	local aerialLabel = Instance.new("TextLabel")
	aerialLabel.Name = "AerialReadyLabel"
	aerialLabel.Size = UDim2.new(1, -12, 1, -5)
	aerialLabel.Position = UDim2.fromOffset(6, 0)
	aerialLabel.BackgroundTransparency = 1
	aerialLabel.Font = Enum.Font.GothamBold
	aerialLabel.TextSize = 12
	aerialLabel.TextScaled = false
	aerialLabel.TextColor3 = Color3.fromRGB(242, 250, 255)
	aerialLabel.Text = "◆ Luft-Schnitt: 1.6× Schaden"
	aerialLabel.TextTruncate = Enum.TextTruncate.AtEnd
	aerialLabel.ZIndex = 13
	aerialLabel.Parent = aerialReadyPill

	local aerialBarTrack = Instance.new("Frame")
	aerialBarTrack.Name = "CountdownTrack"
	aerialBarTrack.Size = UDim2.new(1, -12, 0, 3)
	aerialBarTrack.Position = UDim2.new(0, 6, 1, -4)
	aerialBarTrack.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
	aerialBarTrack.BackgroundTransparency = 0.25
	aerialBarTrack.BorderSizePixel = 0
	aerialBarTrack.ZIndex = 13
	aerialBarTrack.Parent = aerialReadyPill
	Instance.new("UICorner", aerialBarTrack).CornerRadius = UDim.new(0, 2)

	local aerialBarFill = Instance.new("Frame")
	aerialBarFill.Name = "CountdownFill"
	aerialBarFill.Size = UDim2.fromScale(1, 1)
	aerialBarFill.BackgroundColor3 = Color3.fromRGB(85, 240, 255)
	aerialBarFill.BorderSizePixel = 0
	aerialBarFill.ZIndex = 14
	aerialBarFill.Parent = aerialBarTrack
	Instance.new("UICorner", aerialBarFill).CornerRadius = UDim.new(0, 2)

	-- 5a2. CombatStatusPillTray (zentriert oberhalb GadgetHotbar, für RailgunOvercharge + O38 ShieldBreak + O39 SynergyOverdrive)
	local combatStatusPillTray = Instance.new("Frame")
	combatStatusPillTray.Name = "CombatStatusPillTray"
	combatStatusPillTray.AnchorPoint = Vector2.new(0.5, 1)
	combatStatusPillTray.Position = UDim2.new(0.5, 0, 1, -100)
	combatStatusPillTray.Size = UDim2.fromOffset(0, 28)
	combatStatusPillTray.AutomaticSize = Enum.AutomaticSize.X
	combatStatusPillTray.BackgroundTransparency = 1
	combatStatusPillTray.Visible = false
	combatStatusPillTray.ZIndex = 13
	combatStatusPillTray.Parent = screenGui
	_combatStatusPillTray = combatStatusPillTray
	MainHud._combatStatusPillTray = combatStatusPillTray

	local combatTrayScale = Instance.new("UIScale")
	combatTrayScale.Scale = 1
	combatTrayScale.Parent = combatStatusPillTray

	local combatTrayLayout = Instance.new("UIListLayout")
	combatTrayLayout.FillDirection = Enum.FillDirection.Horizontal
	combatTrayLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	combatTrayLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	combatTrayLayout.SortOrder = Enum.SortOrder.LayoutOrder
	combatTrayLayout.Padding = UDim.new(0, 8)
	combatTrayLayout.Parent = combatStatusPillTray

	-- Railgun Overcharge Indicator Pill (in CombatStatusPillTray during TitanStaggerState)
	local railgunOverchargePill = Instance.new("Frame")
	railgunOverchargePill.Name = "RailgunOverchargePill"
	railgunOverchargePill.LayoutOrder = 1
	railgunOverchargePill.Size = UDim2.fromOffset(252, 26)
	railgunOverchargePill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	railgunOverchargePill.BackgroundTransparency = 0.08
	railgunOverchargePill.Visible = false
	railgunOverchargePill.ZIndex = 13
	railgunOverchargePill.Parent = combatStatusPillTray
	Instance.new("UICorner", railgunOverchargePill).CornerRadius = UiTheme.RADII.MD

	local railgunOverchargeStroke = Instance.new("UIStroke")
	railgunOverchargeStroke.Color = UiTheme.COLORS.ACCENT_GOLD
	railgunOverchargeStroke.Thickness = UiTheme.STROKES.ACCENT
	railgunOverchargeStroke.Transparency = 0.12
	railgunOverchargeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	railgunOverchargeStroke.Parent = railgunOverchargePill

	local railgunOverchargeLabel = Instance.new("TextLabel")
	railgunOverchargeLabel.Name = "RailgunOverchargeLabel"
	railgunOverchargeLabel.Size = UDim2.new(1, -16, 1, 0)
	railgunOverchargeLabel.Position = UDim2.fromOffset(8, 0)
	railgunOverchargeLabel.BackgroundTransparency = 1
	railgunOverchargeLabel.Font = Enum.Font.GothamBlack
	railgunOverchargeLabel.TextSize = 12
	railgunOverchargeLabel.TextScaled = false
	railgunOverchargeLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	railgunOverchargeLabel.Text = "⚡ RAILGUN OVERCHARGE BEREIT"
	railgunOverchargeLabel.TextTruncate = Enum.TextTruncate.AtEnd
	railgunOverchargeLabel.ZIndex = 14
	railgunOverchargeLabel.Parent = railgunOverchargePill

	-- O38: Shield Break Indicator Pill (in CombatStatusPillTray during 6.0s Shield Break window)
	local shieldBreakPill = Instance.new("Frame")
	shieldBreakPill.Name = "ShieldBreakPill"
	shieldBreakPill.LayoutOrder = 2
	shieldBreakPill.Size = UDim2.fromOffset(224, 26)
	shieldBreakPill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	shieldBreakPill.BackgroundTransparency = 0.08
	shieldBreakPill.Visible = false
	shieldBreakPill.ZIndex = 13
	shieldBreakPill.Parent = combatStatusPillTray
	Instance.new("UICorner", shieldBreakPill).CornerRadius = UiTheme.RADII.MD

	local shieldBreakStroke = Instance.new("UIStroke")
	shieldBreakStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	shieldBreakStroke.Thickness = UiTheme.STROKES.ACCENT
	shieldBreakStroke.Transparency = 0.12
	shieldBreakStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	shieldBreakStroke.Parent = shieldBreakPill

	local shieldBreakLabel = Instance.new("TextLabel")
	shieldBreakLabel.Name = "ShieldBreakLabel"
	shieldBreakLabel.Size = UDim2.new(1, -16, 1, 0)
	shieldBreakLabel.Position = UDim2.fromOffset(8, 0)
	shieldBreakLabel.BackgroundTransparency = 1
	shieldBreakLabel.Font = Enum.Font.GothamBlack
	shieldBreakLabel.TextSize = 12
	shieldBreakLabel.TextScaled = false
	shieldBreakLabel.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
	shieldBreakLabel.Text = "⚡ SCHILD WEG +20%"
	shieldBreakLabel.TextTruncate = Enum.TextTruncate.AtEnd
	shieldBreakLabel.ZIndex = 14
	shieldBreakLabel.Parent = shieldBreakPill

	-- O39: Synergy Overdrive Indicator Pill (in CombatStatusPillTray during Synergy Overdrive window)
	local synergyOverdrivePill = Instance.new("Frame")
	synergyOverdrivePill.Name = "SynergyOverdrivePill"
	synergyOverdrivePill.LayoutOrder = 3
	synergyOverdrivePill.Size = UDim2.fromOffset(256, 26)
	synergyOverdrivePill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	synergyOverdrivePill.BackgroundTransparency = 0.08
	synergyOverdrivePill.Visible = false
	synergyOverdrivePill.ZIndex = 13
	synergyOverdrivePill.Parent = combatStatusPillTray
	Instance.new("UICorner", synergyOverdrivePill).CornerRadius = UiTheme.RADII.MD

	local synergyOverdriveStroke = Instance.new("UIStroke")
	synergyOverdriveStroke.Color = UiTheme.COLORS.ACCENT_SUCCESS
	synergyOverdriveStroke.Thickness = UiTheme.STROKES.ACCENT
	synergyOverdriveStroke.Transparency = 0.12
	synergyOverdriveStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	synergyOverdriveStroke.Parent = synergyOverdrivePill

	local synergyOverdriveLabel = Instance.new("TextLabel")
	synergyOverdriveLabel.Name = "SynergyOverdriveLabel"
	synergyOverdriveLabel.Size = UDim2.new(1, -16, 1, 0)
	synergyOverdriveLabel.Position = UDim2.fromOffset(8, 0)
	synergyOverdriveLabel.BackgroundTransparency = 1
	synergyOverdriveLabel.Font = Enum.Font.GothamBlack
	synergyOverdriveLabel.TextSize = 12
	synergyOverdriveLabel.TextScaled = false
	synergyOverdriveLabel.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	synergyOverdriveLabel.Text = "⚡ SYNERGY OVERDRIVE +25%"
	synergyOverdriveLabel.TextTruncate = Enum.TextTruncate.AtEnd
	synergyOverdriveLabel.ZIndex = 14
	synergyOverdriveLabel.Parent = synergyOverdrivePill

	-- O42: Monument Prestige Pill (in CombatStatusPillTray during MonumentBuffUntil window)
	_initMonumentPrestigePill(combatStatusPillTray)

	-- 5b. Bottom Keybind & Season-XP Strip
	local keybindStrip = Instance.new("Frame")
	keybindStrip.Name = "KeybindSeasonXpStrip"
	keybindStrip.Size = UDim2.fromOffset(520, 22)
	keybindStrip.Position = UDim2.new(0.5, -260, 1, -26)
	keybindStrip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	keybindStrip.BackgroundTransparency = 0.08
	keybindStrip.ZIndex = 12
	keybindStrip.Parent = screenGui
	Instance.new("UICorner", keybindStrip).CornerRadius = UiTheme.RADII.MD

	local keybindStroke = Instance.new("UIStroke")
	keybindStroke.Color = UiTheme.COLORS.ACCENT_CYAN
	keybindStroke.Thickness = UiTheme.STROKES.HAIRLINE
	keybindStroke.Transparency = 0.25
	keybindStroke.Parent = keybindStrip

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
	keybindLbl.Text =
		"[R] Overdrive • [V] Hoverboard • [Q] Dash • [C] Slide • [G] Emote • [P] Clean-Clip"
	keybindLbl.TextTruncate = Enum.TextTruncate.AtEnd
	keybindLbl.ZIndex = 13
	keybindLbl.Parent = keybindStrip

	local hoverGlowTweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function _updateHoverboardGlow(): ()
		local active = _localPlayer:GetAttribute("HoverboardActive") == true
		if active then
			keybindLbl.Text =
				'[R] Overdrive • <font color="#00E4FF"><b>[V] Hoverboard AN</b></font> • [Q] Dash • [C] Slide • [G] Emote • [P] Clean-Clip'
			keybindLbl.TextColor3 = Color3.fromRGB(205, 224, 238)
			hoverDot.Visible = true
			TweenService:Create(hoverDot, hoverGlowTweenInfo, { BackgroundTransparency = 0 }):Play()
			TweenService:Create(hoverGlowBar, hoverGlowTweenInfo, { BackgroundTransparency = 0.1 })
				:Play()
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
			keybindLbl.Text =
				"[R] Overdrive • [V] Hoverboard • [Q] Dash • [C] Slide • [G] Emote • [P] Clean-Clip"
			keybindLbl.TextColor3 = UiTheme.COLORS.TEXT_DIM
			hoverDot.Visible = false
			hoverDot.BackgroundTransparency = 1
			TweenService:Create(hoverGlowBar, hoverGlowTweenInfo, { BackgroundTransparency = 1 })
				:Play()
			TweenService:Create(keybindStrip, hoverGlowTweenInfo, {
				BackgroundColor3 = UiTheme.COLORS.BG_GLASS,
				BackgroundTransparency = 0.08,
			}):Play()
			if keybindStroke then
				TweenService:Create(keybindStroke, hoverGlowTweenInfo, {
					Thickness = UiTheme.STROKES.HAIRLINE,
					Transparency = 0.25,
					Color = UiTheme.COLORS.ACCENT_CYAN,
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

	-- 6. Bottom Right: Action Cluster (CUT, MAGNET, BOOST) — below Minimap (Y > -132)
	local cutBtn = UiTheme.createTacticalButton(
		screenGui,
		"CutButton",
		"CUT [E]",
		UiTheme.COLORS.ACCENT_AMBER,
		UiTheme.COLORS.BG_VOID,
		UDim2.fromOffset(118, 56),
		UiTheme.COLORS.ACCENT_GOLD
	)
	cutBtn.Position = UDim2.new(1, -132, 1, -70)
	cutBtn.TextSize = 15
	cutBtn.MouseButton1Down:Connect(function()
		onCutHoldChanged(true)
	end)
	cutBtn.MouseButton1Up:Connect(function()
		onCutHoldChanged(false)
	end)
	cutBtn.MouseLeave:Connect(function()
		onCutHoldChanged(false)
	end)

	local magnetBtn = UiTheme.createTacticalButton(
		screenGui,
		"MagnetButton",
		"MAGNET [F]",
		UiTheme.COLORS.BG_ELEVATED,
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(110, 56),
		UiTheme.COLORS.ACCENT_CYAN
	)
	magnetBtn.Position = UDim2.new(1, -250, 1, -70)
	magnetBtn.TextSize = 13
	magnetBtn.Activated:Connect(onSnatchPressed)

	local boostBtn = UiTheme.createTacticalButton(
		screenGui,
		"BoostButton",
		"BOOST [SHIFT]",
		Color3.fromRGB(48, 30, 16),
		UiTheme.COLORS.ACCENT_GOLD,
		UDim2.fromOffset(118, 34),
		UiTheme.COLORS.ACCENT_AMBER
	)
	boostBtn.Position = UDim2.new(1, -132, 1, -112)
	boostBtn.TextSize = 11
	local boostCorner = boostBtn:FindFirstChildOfClass("UICorner")
	if boostCorner then
		boostCorner.CornerRadius = UiTheme.RADII.PILL
	end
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
	toastLbl.ZIndex = 45
	toastLbl.Visible = false
	toastLbl.Parent = screenGui
	UiTheme.stylePanel(toastLbl, nil, 8)

	-- 7b. Boss Attack Warning Countdown Pill (Bottom Center, zero overlap with Hotbar or Tutorial)
	local bossWarnPill = Instance.new("Frame")
	bossWarnPill.Name = "BossWarnPill"
	-- Lebensgefahr gehoert gross nach oben, unter die Titan-Leiste
	bossWarnPill.AnchorPoint = Vector2.new(0.5, 0)
	bossWarnPill.Position = UDim2.new(0.5, 0, 0, 48)
	-- Anteil der Breite: auf schmalen Schirmen bleibt das Geld-Feld frei
	bossWarnPill.Size = UDim2.new(0.34, 0, 0, 44)
	bossWarnPill.BackgroundColor3 = Color3.fromRGB(24, 16, 26)
	bossWarnPill.BackgroundTransparency = 0.08
	bossWarnPill.ZIndex = 16
	bossWarnPill.Visible = false
	bossWarnPill.Parent = screenGui
	do
		local limit = Instance.new("UISizeConstraint")
		limit.MaxSize = Vector2.new(460, 44)
		limit.Parent = bossWarnPill
	end
	UiTheme.stylePanel(bossWarnPill, UiTheme.COLORS.RED, 8)

	local bossWarnStroke = bossWarnPill:FindFirstChildOfClass("UIStroke")
	if bossWarnStroke then
		bossWarnStroke.Thickness = 2
		bossWarnStroke.Transparency = 0.05
	end

	local bossWarnLbl = Instance.new("TextLabel")
	bossWarnLbl.Name = "WarnLabel"
	bossWarnLbl.Size = UDim2.new(1, -16, 1, -6)
	bossWarnLbl.Position = UDim2.fromOffset(8, 1)
	bossWarnLbl.BackgroundTransparency = 1
	bossWarnLbl.Font = Enum.Font.GothamBold
	bossWarnLbl.TextScaled = false
	bossWarnLbl.TextSize = 22
	bossWarnLbl.TextColor3 = Color3.fromRGB(255, 245, 245)
	bossWarnLbl.Text = ""
	bossWarnLbl.TextTruncate = Enum.TextTruncate.AtEnd
	bossWarnLbl.ZIndex = 17
	bossWarnLbl.Parent = bossWarnPill

	local bossWarnTrack = Instance.new("Frame")
	bossWarnTrack.Name = "CountdownTrack"
	bossWarnTrack.Size = UDim2.new(1, -12, 0, 4)
	bossWarnTrack.Position = UDim2.new(0, 6, 1, -5)
	bossWarnTrack.BackgroundColor3 = Color3.fromRGB(38, 42, 54)
	bossWarnTrack.BorderSizePixel = 0
	bossWarnTrack.ZIndex = 17
	bossWarnTrack.Parent = bossWarnPill
	Instance.new("UICorner", bossWarnTrack).CornerRadius = UDim.new(1, 0)

	local bossWarnFill = Instance.new("Frame")
	bossWarnFill.Name = "CountdownFill"
	bossWarnFill.Size = UDim2.fromScale(1, 1)
	bossWarnFill.BackgroundColor3 = UiTheme.COLORS.RED
	bossWarnFill.BorderSizePixel = 0
	bossWarnFill.ZIndex = 18
	bossWarnFill.Parent = bossWarnTrack
	Instance.new("UICorner", bossWarnFill).CornerRadius = UDim.new(1, 0)

	local _isFinisherBannerVisible: (() -> boolean)? = nil
	local function _layoutAerialReadyPill(): ()
		local cam = Workspace.CurrentCamera
		local vpSize = if cam then cam.ViewportSize else Vector2.new(1280, 720)
		local scale = math.max(uiScale.Scale, 0.01)
		local guiHeight = if screenGui.AbsoluteSize.Y > 0
			then (screenGui.AbsoluteSize.Y / scale)
			else (vpSize.Y / scale)
		local guiWidth = if screenGui.AbsoluteSize.X > 0
			then (screenGui.AbsoluteSize.X / scale)
			else (vpSize.X / scale)

		local topSafeY = 108
		if titanStaggerBar.Visible then
			topSafeY = math.max(topSafeY, titanStaggerBar.Position.Y.Offset + 32)
		elseif breachLinkPill.Visible then
			topSafeY = math.max(topSafeY, breachLinkPill.Position.Y.Offset + 28)
		end
		local tutVisible, _, tutBottom = _getTutorialBannerBounds()
		if tutVisible then
			topSafeY = math.max(topSafeY, tutBottom + 8)
		end
		if titanShieldPill.Visible then
			topSafeY = math.max(topSafeY, titanShieldPill.Position.Y.Offset + 30)
		end
		if overloadPhasePill.Visible then
			topSafeY = math.max(topSafeY, overloadPhasePill.Position.Y.Offset + 18)
		end
		if overheatZonePill.Visible and overheatZonePill.AnchorPoint.X == 0.5 then
			topSafeY = math.max(topSafeY, overheatZonePill.Position.Y.Offset + 18)
		end
		if alarmBanner.Visible then
			topSafeY = math.max(topSafeY, alarmBanner.Position.Y.Offset + 32)
		end
		if worldEventPill.Visible then
			topSafeY = math.max(topSafeY, worldEventPill.Position.Y.Offset + 30)
		end
		if
			_magneticSurgeBanner
			and _magneticSurgeBanner.Visible
			and _magneticSurgeBanner.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _magneticSurgeBanner.Position.Y.Offset + 30)
		end
		if
			_endgameAttackBanner
			and _endgameAttackBanner.Visible
			and _endgameAttackBanner.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _endgameAttackBanner.Position.Y.Offset + 30)
		end
		if
			_bossRushBanner
			and _bossRushBanner.Visible
			and _bossRushBanner.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _bossRushBanner.Position.Y.Offset + 30)
		end
		if
			_finisherChainBadge
			and _finisherChainBadge.Visible
			and _finisherChainBadge.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _finisherChainBadge.Position.Y.Offset + 30)
		end
		local idealBottomOffset = if coopSynergyPill.Visible then -142 else -102
		local pillHeight = 28
		local pillTopY = guiHeight + idealBottomOffset - pillHeight

		local finisherNeedsRoom = _isFinisherBannerVisible ~= nil
			and _isFinisherBannerVisible()
			and (pillTopY - topSafeY) < 82
		local availableRightWidth = (guiWidth - 262) - (guiWidth * 0.5 + 222)
		if (pillTopY < topSafeY or finisherNeedsRoom) and availableRightWidth >= 220 then
			-- Ultra-flat/wide viewport with active top banners or finisher: dock cleanly right of the hotbar
			aerialPillScale.Scale = math.min(1, availableRightWidth / 348)
			aerialReadyPill.AnchorPoint = Vector2.new(0, 1)
			aerialReadyPill.Position = UDim2.new(0.5, 222, 1, -44)
			return
		end
		aerialPillScale.Scale = 1

		local safeBottomOffset = if pillTopY < topSafeY
			then math.min(-100, math.floor(topSafeY + pillHeight - guiHeight))
			else idealBottomOffset
		aerialReadyPill.AnchorPoint = Vector2.new(0.5, 1)
		-- schmaler Schirm: kleiner und nach links, sonst verschwindet sie unter dem Schneide-Knopf
		local narrow = guiWidth < 800
		if narrow then
			aerialPillScale.Scale = 0.75
		end
		aerialReadyPill.Position = UDim2.new(0.5, if narrow then -50 else 0, 1, safeBottomOffset)
	end
	local function _measureVisibleTrayWidth(): (boolean, number)
		local visibleCount = 0
		local totalWidth = 0
		for _, child in ipairs(combatStatusPillTray:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				visibleCount += 1
				totalWidth += child.Size.X.Offset
			end
		end
		if visibleCount > 1 then
			totalWidth += 8 * (visibleCount - 1)
		end
		return visibleCount > 0, totalWidth
	end

	local function _layoutCombatStatusPillTray(): ()
		local hasVisible, totalWidth = _measureVisibleTrayWidth()
		combatStatusPillTray.Visible = hasVisible
		if not hasVisible then
			combatTrayScale.Scale = 1
			return
		end
		local cam = Workspace.CurrentCamera
		local vpSize = if cam then cam.ViewportSize else Vector2.new(1280, 720)
		local scale = math.max(uiScale.Scale, 0.01)
		local guiHeight = if screenGui.AbsoluteSize.Y > 0
			then (screenGui.AbsoluteSize.Y / scale)
			else (vpSize.Y / scale)
		local guiWidth = if screenGui.AbsoluteSize.X > 0
			then (screenGui.AbsoluteSize.X / scale)
			else (vpSize.X / scale)

		local topSafeY = 108
		if titanStaggerBar.Visible then
			topSafeY = math.max(topSafeY, titanStaggerBar.Position.Y.Offset + 32)
		elseif breachLinkPill.Visible then
			topSafeY = math.max(topSafeY, breachLinkPill.Position.Y.Offset + 28)
		end
		local tutVisible, _, tutBottom = _getTutorialBannerBounds()
		if tutVisible then
			topSafeY = math.max(topSafeY, tutBottom + 8)
		end
		if titanShieldPill.Visible then
			topSafeY = math.max(topSafeY, titanShieldPill.Position.Y.Offset + 30)
		end
		if overloadPhasePill.Visible then
			topSafeY = math.max(topSafeY, overloadPhasePill.Position.Y.Offset + 18)
		end
		if overheatZonePill.Visible and overheatZonePill.AnchorPoint.X == 0.5 then
			topSafeY = math.max(topSafeY, overheatZonePill.Position.Y.Offset + 18)
		end
		if alarmBanner.Visible then
			topSafeY = math.max(topSafeY, alarmBanner.Position.Y.Offset + 32)
		end
		if worldEventPill.Visible then
			topSafeY = math.max(topSafeY, worldEventPill.Position.Y.Offset + 30)
		end
		if
			_magneticSurgeBanner
			and _magneticSurgeBanner.Visible
			and _magneticSurgeBanner.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _magneticSurgeBanner.Position.Y.Offset + 30)
		end
		if
			_endgameAttackBanner
			and _endgameAttackBanner.Visible
			and _endgameAttackBanner.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _endgameAttackBanner.Position.Y.Offset + 30)
		end
		if
			_bossRushBanner
			and _bossRushBanner.Visible
			and _bossRushBanner.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _bossRushBanner.Position.Y.Offset + 30)
		end
		if
			_finisherChainBadge
			and _finisherChainBadge.Visible
			and _finisherChainBadge.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _finisherChainBadge.Position.Y.Offset + 30)
		end

		local stackOffset = -100
		if coopSynergyPill.Visible then
			stackOffset = math.min(stackOffset, -142)
		end
		if aerialReadyPill.Visible and aerialReadyPill.AnchorPoint.X == 0.5 then
			stackOffset = math.min(stackOffset, aerialReadyPill.Position.Y.Offset - 36)
		end

		local trayHeight = 28
		local pillTopY = guiHeight + stackOffset - trayHeight
		if pillTopY < topSafeY and guiWidth >= 1160 then
			local leftDockY = if overheatZonePill.Visible
					and overheatZonePill.AnchorPoint.X == 1
				then -76
				else -44
			local trayTopInLeftDock = guiHeight + leftDockY - trayHeight
			local leftMargin = if trayTopInLeftDock < 412 then 208 else 12
			local availableLeftWidth = math.max(160, (guiWidth * 0.5) - 222 - leftMargin)
			combatTrayScale.Scale = if totalWidth > availableLeftWidth
				then math.max(0.45, availableLeftWidth / totalWidth)
				else 1
			combatStatusPillTray.AnchorPoint = Vector2.new(1, 1)
			combatStatusPillTray.Position = UDim2.new(0.5, -222, 1, leftDockY)
			return
		end

		local availableCenterWidth = math.max(200, guiWidth - 24)
		combatTrayScale.Scale = if totalWidth > availableCenterWidth
			then math.max(0.45, availableCenterWidth / totalWidth)
			else 1
		local safeBottomOffset = if pillTopY < topSafeY
			then math.min(-100, math.floor(topSafeY + trayHeight - guiHeight))
			else stackOffset
		combatStatusPillTray.AnchorPoint = Vector2.new(0.5, 1)
		combatStatusPillTray.Position = UDim2.new(0.5, 0, 1, safeBottomOffset)
	end

	local _layoutFinisherBanner: (() -> ())? = nil
	_onViewportResize = function(): ()
		local guiWidth, _ = _getGuiMetrics()
		local stripW = if guiWidth < 1040
			then math.clamp(math.floor(guiWidth - 520), 260, 520)
			else 520
		keybindStrip.Size = UDim2.fromOffset(stripW, 22)
		keybindStrip.Position = UDim2.new(0.5, -math.floor(stripW * 0.5), 1, -26)
		_layoutTopBanners()
		_layoutAerialReadyPill()
		_layoutCombatStatusPillTray()
		if _layoutFinisherBanner then
			_layoutFinisherBanner()
		end
	end

	local function _layoutBottomPills(): ()
		_layoutAerialReadyPill()
		_layoutCombatStatusPillTray()
		local toastOffsetY = if coopSynergyPill.Visible then -172 else -134
		-- Meldung immer ueber den Luft-Balken, nie darauf
		if aerialReadyPill.Visible and aerialReadyPill.AnchorPoint.X == 0.5 then
			toastOffsetY = math.min(toastOffsetY, aerialReadyPill.Position.Y.Offset - 68)
		end
		if combatStatusPillTray.Visible and combatStatusPillTray.AnchorPoint.X == 0.5 then
			toastOffsetY = math.min(toastOffsetY, combatStatusPillTray.Position.Y.Offset - 36)
		end
		toastLbl.Position = UDim2.new(0.5, -230, 1, toastOffsetY)
	end

	local function _hookTrayPill(child: Instance): ()
		if child:IsA("GuiObject") then
			child:GetPropertyChangedSignal("Visible"):Connect(_layoutBottomPills)
		end
	end
	for _, child in ipairs(combatStatusPillTray:GetChildren()) do
		_hookTrayPill(child)
	end
	combatStatusPillTray.ChildAdded:Connect(function(child: Instance)
		_hookTrayPill(child)
		_layoutBottomPills()
	end)
	combatStatusPillTray.ChildRemoved:Connect(function()
		_layoutBottomPills()
	end)

	local comboBannerPill = screenGui:FindFirstChild("ComboBannerPill")
	if comboBannerPill and comboBannerPill:IsA("GuiObject") then
		comboBannerPill:GetPropertyChangedSignal("Visible"):Connect(function()
			_layoutTopBanners()
		end)
	end
	if _onViewportResize then
		_onViewportResize()
	end

	local BOSS_WARN_CUES: { [string]: string } = {
		SeismicSlam = "⚡ BEBEN! SPRING!",
		SlagMortar = "◆ BOMBEN! WEG DA!",
		MagnetPulse = "◆ MAGNET!",
		LaserSweep = "⚡ LASER! SPRING!",
	}

	local bossWarnToken = 0
	local bossWarnTween: Tween? = nil
	Remotes.get("BossAttackTelegraph").OnClientEvent
		:Connect(function(payload: Remotes.BossAttackTelegraphPayload)
			if type(payload) ~= "table" then
				return
			end
			-- ausserhalb der Arena droht nichts, also keine Warnung
			local character = game:GetService("Players").LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root and Vector2.new(root.Position.X, root.Position.Z).Magnitude > 58 then
				return
			end
			bossWarnToken += 1
			local myToken = bossWarnToken

			if bossWarnTween then
				bossWarnTween:Cancel()
				bossWarnTween = nil
			end

			local accent = payload.accentColor or UiTheme.COLORS.RED
			local duration = math.max(0.25, payload.duration or 1.2)
			local cue = BOSS_WARN_CUES[payload.kind] or "⚡ ANGRIFF! WEG DA!"

			bossWarnLbl.Text = cue
			bossWarnPill.BackgroundColor3 = UiTheme.COLORS.BG_DARK:Lerp(accent, 0.16)
			bossWarnFill.BackgroundColor3 = accent
			bossWarnFill.Size = UDim2.fromScale(1, 1)
			if bossWarnStroke then
				bossWarnStroke.Color = accent
			end
			bossWarnPill.Visible = true
			_layoutBottomPills()

			local tw = TweenService:Create(
				bossWarnFill,
				TweenInfo.new(duration, Enum.EasingStyle.Linear),
				{ Size = UDim2.fromScale(0, 1) }
			)
			bossWarnTween = tw
			tw:Play()

			task.delay(duration, function()
				if bossWarnToken == myToken then
					bossWarnPill.Visible = false
					bossWarnTween = nil
					_layoutBottomPills()
				end
			end)
		end)

	local coopPulseTween: Tween? = nil
	Remotes.get("CoopSynergyState").OnClientEvent
		:Connect(function(payload: Remotes.CoopSynergyPayload)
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
						TweenInfo.new(
							0.85,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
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
			_layoutBottomPills()
		end)

	local toastToken = 0
	local toastStroke = toastLbl:FindFirstChildOfClass("UIStroke")
	local function _showToast(text: string, color: Color3?, strokeColor: Color3?): ()
		-- "+Teil" beim Einsammeln: klein, und nie ueber einem offenen Fenster
		-- nur kurze Zeilen: "+1 Talent-Punkt (...)" wurde sonst in das kleine Feld gequetscht
		local pickup = string.sub(text, 1, 1) == "+"
			and #text <= 24
			and not string.find(text, "$", 1, true)
		if pickup and UiTheme.isWindowOpen() then
			return
		end
		-- am Handy sagt "AB! $..." schon alles: die zweite Zeile lag quer darueber
		if pickup and UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			return
		end
		-- und nie quer ueber der Sieg-Tafel
		local banner = screenGui:FindFirstChild("RaidMvpBanner")
		if banner and banner:IsA("GuiObject") and banner.Visible then
			-- erst nach der Sieg-Tafel zeigen, sonst lag die Meldung quer darueber
			if not pickup then
				task.delay(1, function()
					_showToast(text, color, strokeColor)
				end)
			end
			return
		end
		toastToken += 1
		local t = toastToken
		toastLbl.Text = text
		toastLbl.TextColor3 = color or UiTheme.COLORS.TEXT_MAIN
		if toastStroke then
			toastStroke.Color = strokeColor or Color3.fromRGB(62, 72, 90)
			toastStroke.Thickness = if strokeColor then 2.2 else 1.6
		end
		-- bei offenem Fenster ganz nach oben, sonst verdeckt sie dessen Inhalt
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		-- auf schmalen Schirmen schmaler, damit sie neben dem Schneide-Knopf bleibt
		local narrow = touch or screenGui.AbsoluteSize.X < 900
		-- zwei Zeilen Platz: laengere Meldungen waren unten abgeschnitten
		toastLbl.Size = UDim2.fromOffset(if narrow then 290 else 460, 44)
		local half = if narrow then -186 else -230
		if pickup then
			toastLbl.Size = UDim2.fromOffset(200, 24)
			half = -100
		end
		toastLbl.Position = if UiTheme.isWindowOpen()
			then UDim2.new(0.5, half, 0, 4)
			else UDim2.new(0.5, half, 1, if touch then -108 else -124)
		-- oben liegt der Titan-Balken: die Meldung deckt ihn ganz ab, statt durchzuscheinen
		local overBar = UiTheme.isWindowOpen() and not pickup
		toastLbl.BackgroundTransparency = if overBar then 0 else 0.15
		if overBar then
			toastLbl.Size = UDim2.fromOffset(toastLbl.Size.X.Offset, 44)
		end
		local aerial = screenGui:FindFirstChild("AerialReadyPill")
		if touch and aerial and aerial:IsA("GuiObject") and aerial.Visible then
			toastLbl.Position =
				UDim2.new(0.5, half, 0, aerial.AbsolutePosition.Y / uiScale.Scale - 40)
		elseif
			aerial
			and aerial:IsA("GuiObject")
			and aerial.Visible
			and aerial.AnchorPoint.X == 0.5
			and not UiTheme.isWindowOpen()
		then
			toastLbl.Position =
				UDim2.new(0.5, half, 1, math.min(-156, aerial.Position.Y.Offset - 68))
		end
		-- im Kampf stehen dort die Bonus-Leisten: die Meldung rutscht darueber
		local tray = screenGui:FindFirstChild("CombatStatusPillTray")
		if
			not UiTheme.isWindowOpen()
			and tray
			and tray:IsA("GuiObject")
			and tray.Visible
			and tray.AbsoluteSize.X > 20
		then
			toastLbl.Position =
				UDim2.new(0.5, half, 0, tray.AbsolutePosition.Y / uiScale.Scale - 40)
		end
		toastLbl.Visible = true
		-- geht erst danach ein Fenster auf, rueckt die Meldung nach oben statt darauf zu liegen
		task.spawn(function()
			while toastToken == t and toastLbl.Visible do
				if UiTheme.isWindowOpen() and toastLbl.Position.Y.Scale == 1 then
					if pickup then
						toastLbl.Visible = false
					else
						toastLbl.Position = UDim2.new(0.5, toastLbl.Position.X.Offset, 0, 4)
						toastLbl.BackgroundTransparency = 0
						toastLbl.Size = UDim2.fromOffset(toastLbl.Size.X.Offset, 44)
					end
				end
				task.wait(0.1)
			end
		end)
		-- lange Meldungen bleiben laenger: halbe Sekunde je Wort, hoechstens 4
		local _, spaces = string.gsub(text, " ", "")
		task.delay(math.clamp((spaces + 1) * 0.5, 2.5, 4), function()
			if toastToken == t then
				toastLbl.Visible = false
			end
		end)
	end

	Remotes.get("Toast").OnClientEvent:Connect(function(payload: Remotes.ToastPayload)
		_showToast(payload.text, payload.color, nil)
	end)

	local function _pulseModalStationHighlight(
		shell: UiTheme.ModalHandle,
		targetTabMatch: string?
	): ()
		local rootStroke = shell.root:FindFirstChildOfClass("UIStroke")
		if rootStroke then
			local origColor = rootStroke.Color
			local origThickness = rootStroke.Thickness
			rootStroke.Color = UiTheme.COLORS.CYAN
			rootStroke.Thickness = 2.6
			TweenService:Create(
				rootStroke,
				TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Color = origColor, Thickness = origThickness }
			):Play()
		end
		if not targetTabMatch then
			return
		end
		for _, child in ipairs(shell.body:GetChildren()) do
			if child:IsA("Frame") then
				for _, btn in ipairs(child:GetChildren()) do
					if
						btn:IsA("TextButton")
						and (btn.Text == targetTabMatch or btn.Name == targetTabMatch)
					then
						local existingStroke = btn:FindFirstChildOfClass("UIStroke")
						if existingStroke then
							local origColor = existingStroke.Color
							local origThickness = existingStroke.Thickness
							existingStroke.Color = UiTheme.COLORS.CYAN
							existingStroke.Thickness = 2.6
							TweenService
								:Create(
									existingStroke,
									TweenInfo.new(
										0.9,
										Enum.EasingStyle.Quad,
										Enum.EasingDirection.Out
									),
									{ Color = origColor, Thickness = origThickness }
								)
								:Play()
						else
							local tempStroke = Instance.new("UIStroke")
							tempStroke.Color = UiTheme.COLORS.CYAN
							tempStroke.Thickness = 2.4
							tempStroke.Transparency = 0
							tempStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							tempStroke.Parent = btn
							TweenService
								:Create(
									tempStroke,
									TweenInfo.new(
										0.9,
										Enum.EasingStyle.Quad,
										Enum.EasingDirection.Out
									),
									{ Transparency = 1 }
								)
								:Play()
							task.delay(0.95, function()
								if tempStroke.Parent then
									tempStroke:Destroy()
								end
							end)
						end
						return
					end
				end
			end
		end
	end

	Remotes.get("OpenHubStation").OnClientEvent
		:Connect(function(payload: Remotes.OpenHubStationPayload)
			if type(payload) ~= "table" then
				return
			end
			local stationId = payload.stationId
			local npcName = if type(payload.npcName) == "string" and payload.npcName ~= ""
				then payload.npcName
				else "Bazaar-Station"

			if stationId == "Forge" then
				_openExclusive("Shop")
				_pulseModalStationHighlight(shop.shell, "Tools & Upgrades")
			elseif stationId == "Gadgets" then
				_openExclusive("Shop")
				_pulseModalStationHighlight(shop.shell, "Gadgets")
			elseif stationId == "Fusion" then
				_openExclusive("Pass")
				_pulseModalStationHighlight(seasonPassModal.shell, "RelicsTab")
			else
				return
			end

			_showToast(
				npcName .. ": Willkommen an der Station!",
				UiTheme.COLORS.CYAN,
				UiTheme.COLORS.CYAN
			)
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
		local ang = TitanConfig.dockAngle(currentDockIndex)
		local dockPos = Vector3.new(
			math.cos(ang) * TitanConfig.DOCK_RADIUS,
			TitanConfig.DOCK_HEIGHT,
			math.sin(ang) * TitanConfig.DOCK_RADIUS
		)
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
		-- nach dem Verkaufen darf "Tasche voll" nicht stehen bleiben
		if
			payload.currentWeight <= 0
			and (toastLbl.Text:find("^Tasche voll") or toastLbl.Text:find("^Bag full"))
		then
			toastLbl.Visible = false
		end
		currentDockIndex = payload.dockIndex
		_updateCashLabel(cashLabel, payload.cash, payload.passiveIncomePerSec)
		comboLabel.Text = string.format(
			"Combo: %.1f× | Dock #%d | Index +%d%%",
			payload.comboMultiplier or 1.0,
			payload.dockIndex,
			payload.indexBonusPercent or 0
		)
		weightLabel.Text =
			string.format("Traglast: %d / %d kg", payload.currentWeight, payload.maxWeight)

		local ratio = math.clamp(payload.currentWeight / math.max(1, payload.maxWeight), 0, 1)
		TweenService:Create(wFill, TweenInfo.new(0.2), { Size = UDim2.fromScale(ratio, 1) }):Play()
		wFill.BackgroundColor3 = if ratio > 0.85
			then UiTheme.COLORS.ACCENT_DANGER
			else UiTheme.COLORS.ACCENT_CYAN

		if payload.shieldOutageRemaining > 0 then
			shieldBtn.Text = string.format("AUSFALL (%ds)", payload.shieldOutageRemaining)
			shieldBtn.BackgroundColor3 = UiTheme.COLORS.ACCENT_DANGER
		elseif payload.overchargeActive then
			shieldBtn.Text = "OVERCHARGE 2×"
			shieldBtn.BackgroundColor3 = UiTheme.COLORS.ACCENT_AMBER
		else
			shieldBtn.Text = "Schild: AN"
			shieldBtn.BackgroundColor3 = Color3.fromRGB(24, 72, 102)
		end

		if payload.snatchCooldownRemaining > 0 then
			magnetBtn.Text = string.format("MAGNET\n(%ds)", payload.snatchCooldownRemaining)
			magnetBtn.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
			magnetBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
		else
			magnetBtn.Text = "MAGNET [F]"
			magnetBtn.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
			magnetBtn.TextColor3 = UiTheme.COLORS.ACCENT_CYAN
		end

		for _, gId in ipairs(GadgetConfig.GADGET_ORDER) do
			local btn = gadgetButtons[gId]
			local def = GadgetConfig.GADGETS[gId]
			if payload.ownedGadgets and payload.ownedGadgets[gId] then
				btn.Text = string.format("[%s] %s\nREADY", def.hotkey, def.displayName)
				btn.BackgroundColor3 = Color3.fromRGB(28, 92, 62)
			else
				btn.Text = string.format("[%s] %s\n$%d", def.hotkey, def.displayName, def.cost)
				btn.BackgroundColor3 = UiTheme.COLORS.BG_ELEVATED
			end
		end

		local questsTile = navTiles["Quests"]
		if questsTile and payload.quests then
			local claimableCount = 0
			for _, q in pairs(payload.quests) do
				if q.progress >= q.target and not q.claimed then
					claimableCount += 1
				end
			end
			questsTile.setBadge(claimableCount)
		end

		local skillsTile = navTiles["Skills"]
		if skillsTile then
			skillsTile.setBadge(payload.skillPoints or 0)
		end

		local dailyTile = navTiles["Daily"]
		if dailyTile then
			local canClaim = payload.dailyCanClaim == true
			dailyTile.setBadge(if canClaim then 1 else 0)
			if canClaim then
				if not dailyDotPulseTween and dailyDotScale then
					dailyDotScale.Scale = 1
					local tw = TweenService:Create(
						dailyDotScale,
						TweenInfo.new(
							0.55,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
						{ Scale = 1.25 }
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

		local passTile = navTiles["Pass"]
		if passTile then
			local passClaimCount = 0
			local curTier = payload.seasonTier or 0
			local claimedMap = payload.claimedPassTiers or {}
			for t = 1, curTier do
				if not claimedMap[tostring(t)] then
					passClaimCount += 1
				end
			end
			passTile.setBadge(passClaimCount)
		end

		local _, curXp, needXp = SeasonPassConfig.getTierFromXp(payload.seasonXp or 0)
		local xpRatio = math.clamp(curXp / math.max(1, needXp), 0, 1)
		TweenService:Create(xpFill, TweenInfo.new(0.25), { Size = UDim2.fromScale(xpRatio, 1) })
			:Play()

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
		_layoutTopBanners()

		-- O76: im neuen HUD geht kein Fenster von selbst auf (roter Punkt am Mehr-Knopf statt dessen)
		if
			not FeatureFlags.NEW_HUD
			and _latestDailyCanClaim
			and _latestOnboardingStep >= 4
			and not _dailyAutoScheduled
		then
			_dailyAutoScheduled = true
			task.delay(4.5, function()
				if
					_latestDailyCanClaim
					and _latestOnboardingStep >= 4
					and not _isAnyModalOpen()
				then
					_openExclusive("Daily")
				end
			end)
		end
	end)

	Remotes.get("TradeUpdate").OnClientEvent:Connect(function(payload: Remotes.TradeUpdatePayload)
		tradeModal.updateTrade(payload)
	end)

	Remotes.get("ContractSync").OnClientEvent:Connect(function(payload: Remotes.ContractSyncPayload)
		if type(payload) ~= "table" then
			return
		end
		_latestContracts = payload
		_renderContractsModal()
	end)

	Remotes.get("TrophyShowcaseSync").OnClientEvent
		:Connect(function(payload: Remotes.TrophyShowcasePayload)
			if type(payload) ~= "table" then
				return
			end
			table.clear(_unlockedTrophies)
			if type(payload.unlockedTrophies) == "table" then
				for _, trophyTitle in ipairs(payload.unlockedTrophies) do
					if type(trophyTitle) == "string" and trophyTitle ~= "" then
						_unlockedTrophies[trophyTitle] = true
					end
				end
			end
			_renderContractsModal()
		end)

	Remotes.get("InspectDockShowcase").OnClientEvent
		:Connect(function(payload: Remotes.InspectDockShowcasePayload)
			if type(payload) ~= "table" then
				return
			end
			_renderInspectShowcaseModal(payload)
			_openExclusive("InspectShowcase")
		end)

	local _aerialToken = 0
	local _aerialTween: Tween? = nil
	local _aerialScaleTween: Tween? = nil
	local _aerialPulseTween: Tween? = nil
	local _aerialWasActive = false
	local _aerialLastChain = 0
	local function _stopAerialPulse(): ()
		if _aerialPulseTween then
			_aerialPulseTween:Cancel()
			_aerialPulseTween = nil
		end
	end
	Remotes.get("AerialBoostState").OnClientEvent
		:Connect(function(payload: Remotes.AerialBoostPayload)
			if type(payload) ~= "table" then
				return
			end
			_aerialToken += 1
			local myToken = _aerialToken
			if _aerialTween then
				_aerialTween:Cancel()
				_aerialTween = nil
			end
			if not payload.active then
				_aerialWasActive = false
				_aerialLastChain = 0
				_stopAerialPulse()
				if _aerialScaleTween then
					_aerialScaleTween:Cancel()
					_aerialScaleTween = nil
				end
				aerialPillScale.Scale = 1
				aerialStroke.Thickness = 1.6
				aerialStroke.Transparency = 0.08
				aerialReadyPill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
				aerialReadyPill.Visible = false
				_layoutBottomPills()
				return
			end
			local chain = payload.chainCount or 1
			local mult = payload.multiplier or 1.6
			local tierText: string
			local tierColor: Color3
			_stopAerialPulse()
			if chain >= 3 then
				tierText = string.format("★ Luft-Serie ×3: %.1f× · Durchbruch bereit!", mult)
				tierColor = Color3.fromRGB(255, 195, 70)
				aerialStroke.Thickness = 2.6
				aerialStroke.Transparency = 0.02
				aerialReadyPill.BackgroundColor3 =
					UiTheme.COLORS.BG_DARK:Lerp(Color3.fromRGB(255, 85, 235), 0.14)
				local pulseTween = TweenService:Create(
					aerialStroke,
					TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Color = Color3.fromRGB(255, 85, 235), Thickness = 3.0 }
				)
				_aerialPulseTween = pulseTween
				pulseTween:Play()
			elseif chain == 2 then
				tierText = string.format("◆ Luft-Serie ×2: %.1f× Schaden", mult)
				tierColor = Color3.fromRGB(255, 210, 65)
				aerialStroke.Thickness = 1.6
				aerialStroke.Transparency = 0.08
				aerialReadyPill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
			else
				tierText = string.format("◆ Luft-Schnitt: %.1f× Schaden", mult)
				tierColor = Color3.fromRGB(85, 240, 255)
				aerialStroke.Thickness = 1.6
				aerialStroke.Transparency = 0.08
				aerialReadyPill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
			end
			aerialLabel.Text = tierText
			aerialStroke.Color = tierColor
			aerialBarFill.BackgroundColor3 = tierColor

			local shouldPop = (not _aerialWasActive) or (chain > _aerialLastChain)
			_aerialWasActive = true
			_aerialLastChain = chain
			if shouldPop then
				if _aerialScaleTween then
					_aerialScaleTween:Cancel()
					_aerialScaleTween = nil
				end
				aerialPillScale.Scale = 1.12
				local popTween = TweenService:Create(
					aerialPillScale,
					TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{ Scale = 1 }
				)
				_aerialScaleTween = popTween
				popTween:Play()
			end

			local rawRemaining = if payload.expiresAt then (payload.expiresAt - os.clock()) else 4.5
			local duration = if rawRemaining > 0.25 and rawRemaining <= 8.0
				then math.clamp(rawRemaining, 1.0, 6.5)
				else 4.5
			aerialBarFill.Size = UDim2.fromScale(1, 1)
			aerialReadyPill.Visible = true
			_layoutBottomPills()
			local tween = TweenService:Create(
				aerialBarFill,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(0, 1) }
			)
			_aerialTween = tween
			tween:Play()
			task.delay(duration, function()
				if _aerialToken ~= myToken then
					return
				end
				_aerialWasActive = false
				_aerialLastChain = 0
				_stopAerialPulse()
				aerialPillScale.Scale = 1
				aerialStroke.Thickness = 1.6
				aerialStroke.Transparency = 0.08
				aerialReadyPill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
				aerialReadyPill.Visible = false
				_layoutBottomPills()
			end)
		end)

	-- Dramatic Zero-Overlap Titan Collapse Finisher Banner
	local finisherBanner = Instance.new("Frame")
	finisherBanner.Name = "FinisherBanner"
	finisherBanner.AnchorPoint = Vector2.new(0.5, 0.5)
	finisherBanner.Position = UDim2.fromScale(0.5, 0.56)
	finisherBanner.Size = UDim2.fromOffset(520, 66)
	finisherBanner.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
	finisherBanner.BackgroundTransparency = 0.08
	finisherBanner.Visible = false
	finisherBanner.ZIndex = 25
	finisherBanner.Parent = screenGui
	Instance.new("UICorner", finisherBanner).CornerRadius = UDim.new(0, 12)

	local finisherScale = Instance.new("UIScale")
	finisherScale.Scale = 1
	finisherScale.Parent = finisherBanner

	local finisherStroke = Instance.new("UIStroke")
	finisherStroke.Color = Color3.fromRGB(255, 196, 66)
	finisherStroke.Thickness = 2.4
	finisherStroke.Transparency = 0.05
	finisherStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	finisherStroke.Parent = finisherBanner

	local FINISHER_GOLD_GRAD = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 152, 36)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 232, 125)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 152, 36)),
	})
	local FINISHER_STAGGER_GRAD = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 210, 64)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(72, 240, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 210, 64)),
	})

	local finisherStrokeGrad = Instance.new("UIGradient")
	finisherStrokeGrad.Color = FINISHER_GOLD_GRAD
	finisherStrokeGrad.Parent = finisherStroke

	local finisherTitle = Instance.new("TextLabel")
	finisherTitle.Name = "Title"
	finisherTitle.Size = UDim2.new(1, -24, 0, 30)
	finisherTitle.Position = UDim2.fromOffset(12, 8)
	finisherTitle.BackgroundTransparency = 1
	finisherTitle.Font = Enum.Font.GothamBlack
	finisherTitle.TextScaled = false
	finisherTitle.TextSize = 20
	finisherTitle.TextColor3 = Color3.fromRGB(255, 224, 118)
	finisherTitle.TextStrokeColor3 = Color3.fromRGB(28, 12, 4)
	finisherTitle.TextStrokeTransparency = 0.45
	finisherTitle.Text = ""
	finisherTitle.TextTruncate = Enum.TextTruncate.AtEnd
	finisherTitle.ZIndex = 26
	finisherTitle.Parent = finisherBanner

	local finisherTitleGrad = Instance.new("UIGradient")
	finisherTitleGrad.Color = FINISHER_STAGGER_GRAD
	finisherTitleGrad.Enabled = false
	finisherTitleGrad.Parent = finisherTitle

	local finisherSubtitle = Instance.new("TextLabel")
	finisherSubtitle.Name = "Subtitle"
	finisherSubtitle.Size = UDim2.new(1, -24, 0, 20)
	finisherSubtitle.Position = UDim2.fromOffset(12, 40)
	finisherSubtitle.BackgroundTransparency = 1
	finisherSubtitle.Font = Enum.Font.GothamBold
	finisherSubtitle.TextScaled = false
	finisherSubtitle.TextSize = 13
	finisherSubtitle.TextColor3 = Color3.fromRGB(242, 236, 220)
	finisherSubtitle.TextStrokeColor3 = Color3.fromRGB(16, 12, 8)
	finisherSubtitle.TextStrokeTransparency = 0.55
	finisherSubtitle.Text = ""
	finisherSubtitle.TextTruncate = Enum.TextTruncate.AtEnd
	finisherSubtitle.ZIndex = 26
	finisherSubtitle.Parent = finisherBanner

	_isFinisherBannerVisible = function(): boolean
		return finisherBanner.Visible
	end

	_layoutFinisherBanner = function(): ()
		local cam = Workspace.CurrentCamera
		local vpSize = if cam then cam.ViewportSize else Vector2.new(1280, 720)
		local scale = math.max(uiScale.Scale, 0.01)
		local guiHeight = if screenGui.AbsoluteSize.Y > 0
			then (screenGui.AbsoluteSize.Y / scale)
			else (vpSize.Y / scale)
		local guiWidth = if screenGui.AbsoluteSize.X > 0
			then (screenGui.AbsoluteSize.X / scale)
			else (vpSize.X / scale)

		local topSafeY = if cannonSubBarRow.Visible then 74 else 50
		if mutatorBadgePill.Visible then
			topSafeY = math.max(topSafeY, mutatorBadgePill.Position.Y.Offset + 22)
		end
		if titanStaggerBar.Visible then
			topSafeY = math.max(topSafeY, titanStaggerBar.Position.Y.Offset + 30)
		elseif breachLinkPill.Visible then
			topSafeY = math.max(topSafeY, breachLinkPill.Position.Y.Offset + 26)
		end
		local tutVisible, _, tutBottom = _getTutorialBannerBounds()
		if tutVisible then
			topSafeY = math.max(topSafeY, tutBottom + 6)
		end
		if titanShieldPill.Visible then
			topSafeY = math.max(topSafeY, titanShieldPill.Position.Y.Offset + 28)
		end
		if overloadPhasePill.Visible then
			topSafeY = math.max(topSafeY, overloadPhasePill.Position.Y.Offset + 16)
		end
		if overheatZonePill.Visible and overheatZonePill.AnchorPoint.X == 0.5 then
			topSafeY = math.max(topSafeY, overheatZonePill.Position.Y.Offset + 16)
		end
		if alarmBanner.Visible then
			topSafeY = math.max(topSafeY, alarmBanner.Position.Y.Offset + 30)
		end
		if worldEventPill.Visible then
			topSafeY = math.max(topSafeY, worldEventPill.Position.Y.Offset + 28)
		end
		if _magneticSurgeBanner and _magneticSurgeBanner.Visible then
			topSafeY = math.max(topSafeY, _magneticSurgeBanner.Position.Y.Offset + 28)
		end
		if _endgameAttackBanner and _endgameAttackBanner.Visible then
			topSafeY = math.max(topSafeY, _endgameAttackBanner.Position.Y.Offset + 28)
		end
		if _bossRushBanner and _bossRushBanner.Visible then
			topSafeY = math.max(topSafeY, _bossRushBanner.Position.Y.Offset + 28)
		end
		if
			_finisherChainBadge
			and _finisherChainBadge.Visible
			and _finisherChainBadge.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _finisherChainBadge.Position.Y.Offset + 28)
		end
		if
			_bossCounterBanner
			and _bossCounterBanner.Visible
			and _bossCounterBanner.Position.X.Offset < 100
		then
			topSafeY = math.max(topSafeY, _bossCounterBanner.Position.Y.Offset + 28)
		end
		topSafeY += 8

		local bottomSafeY = guiHeight - 92
		if aerialReadyPill.Visible and aerialReadyPill.AnchorPoint.X == 0.5 then
			bottomSafeY = math.min(bottomSafeY, guiHeight + aerialReadyPill.Position.Y.Offset - 28)
		end
		if coopSynergyPill.Visible then
			bottomSafeY = math.min(bottomSafeY, guiHeight + coopSynergyPill.Position.Y.Offset)
		end
		if combatStatusPillTray.Visible and combatStatusPillTray.AnchorPoint.X == 0.5 then
			bottomSafeY =
				math.min(bottomSafeY, guiHeight + combatStatusPillTray.Position.Y.Offset - 28)
		end
		bottomSafeY -= 8

		local bannerWidth = math.min(520, math.max(300, math.floor(guiWidth - 32)))
		local availableGap = bottomSafeY - topSafeY
		local bannerHeight = if availableGap >= 78
			then 66
			else math.clamp(math.floor(availableGap / 1.15), 32, 66)
		local halfVisualH = math.ceil(bannerHeight * 1.15 * 0.5)
		local minCenterY = topSafeY + halfVisualH
		local maxCenterY = bottomSafeY - halfVisualH
		local centerY = if minCenterY <= maxCenterY
			then math.clamp(
				if FeatureFlags.NEW_HUD then minCenterY else math.round(guiHeight * 0.56),
				minCenterY,
				maxCenterY
			)
			else math.round((topSafeY + bottomSafeY) * 0.5)

		finisherBanner.Size = UDim2.fromOffset(bannerWidth, bannerHeight)
		finisherBanner.Position = UDim2.new(0.5, 0, 0, centerY)
	end

	local finisherBannerToken = 0
	local finisherActiveTweens: { Tween } = {}
	local finisherInTweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local finisherPopTweenInfo =
		TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local finisherFadeInInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local finisherOutTweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

	local function _cancelFinisherTweens(): ()
		for _, tw in ipairs(finisherActiveTweens) do
			tw:Cancel()
		end
		table.clear(finisherActiveTweens)
	end

	Remotes.get("TitanCollapseFinisher").OnClientEvent
		:Connect(function(payload: Remotes.TitanCollapseFinisherPayload)
			if type(payload) ~= "table" then
				return
			end
			finisherBannerToken += 1
			local myToken = finisherBannerToken
			_cancelFinisherTweens()
			titanShieldPill.Visible = false

			local titanName = if type(payload.titanName) == "string"
					and payload.titanName ~= ""
				then payload.titanName
				else "TITAN"
			local harvesterName = if type(payload.harvesterName) == "string"
					and payload.harvesterName ~= ""
				then payload.harvesterName
				else "Spieler"
			local holdDuration = math.clamp(payload.duration or 2.4, 0.5, 8.0)
			local isStaggerExecution = payload.isStaggerExecution == true
			-- wer den Kern selbst holt, sieht nur "TITAN BESIEGT!": zwei Tafeln waren eine zu viel
			if not isStaggerExecution and harvesterName == Players.LocalPlayer.DisplayName then
				finisherBanner.Visible = false
				return
			end

			if isStaggerExecution then
				local bonusPercent = if type(payload.bonusPercent) == "number"
					then payload.bonusPercent
					else 35
				finisherTitle.Text =
					string.format("⚡ VOLLTREFFER! +%d%% EXTRA-BEUTE!", bonusPercent)
				finisherSubtitle.Text = "Kern gesichert durch "
					.. harvesterName
					.. " — Stagger-Bonus aktiv!"
				finisherTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
				finisherTitleGrad.Enabled = true
				finisherStroke.Color = Color3.fromRGB(255, 255, 255)
				finisherStroke.Thickness = 3.4
				finisherStrokeGrad.Color = FINISHER_STAGGER_GRAD
			else
				finisherTitle.Text = "★ TITAN-KOLLAPS: " .. titanName
				finisherSubtitle.Text = "Kern gesichert durch "
					.. harvesterName
					.. " — Kettenexplosion!"
				finisherTitle.TextColor3 = Color3.fromRGB(255, 224, 118)
				finisherTitleGrad.Enabled = false
				finisherStroke.Color = Color3.fromRGB(255, 196, 66)
				finisherStroke.Thickness = 2.4
				finisherStrokeGrad.Color = FINISHER_GOLD_GRAD
			end

			local accent = payload.accentColor
			if isStaggerExecution then
				finisherBanner.BackgroundColor3 = Color3.fromRGB(16, 24, 34)
			elseif typeof(accent) == "Color3" then
				finisherBanner.BackgroundColor3 = Color3.fromRGB(14, 16, 24):Lerp(accent, 0.12)
			else
				finisherBanner.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
			end

			finisherScale.Scale = if isStaggerExecution then 1.15 else 0.85
			finisherBanner.BackgroundTransparency = 1
			finisherStroke.Transparency = 1
			finisherTitle.TextTransparency = 1
			finisherTitle.TextStrokeTransparency = 1
			finisherSubtitle.TextTransparency = 1
			finisherSubtitle.TextStrokeTransparency = 1
			finisherBanner.Visible = true
			_layoutBottomPills()
			if _layoutFinisherBanner then
				_layoutFinisherBanner()
			end

			local inScale = TweenService:Create(
				finisherScale,
				if isStaggerExecution then finisherPopTweenInfo else finisherInTweenInfo,
				{ Scale = 1 }
			)
			local inBg = TweenService:Create(
				finisherBanner,
				finisherFadeInInfo,
				{ BackgroundTransparency = 0.08 }
			)
			local inStroke =
				TweenService:Create(finisherStroke, finisherFadeInInfo, { Transparency = 0.05 })
			local inTitle = TweenService:Create(finisherTitle, finisherFadeInInfo, {
				TextTransparency = 0,
				TextStrokeTransparency = 0.45,
			})
			local inSub = TweenService:Create(finisherSubtitle, finisherFadeInInfo, {
				TextTransparency = 0,
				TextStrokeTransparency = 0.55,
			})
			table.insert(finisherActiveTweens, inScale)
			table.insert(finisherActiveTweens, inBg)
			table.insert(finisherActiveTweens, inStroke)
			table.insert(finisherActiveTweens, inTitle)
			table.insert(finisherActiveTweens, inSub)
			inScale:Play()
			inBg:Play()
			inStroke:Play()
			inTitle:Play()
			inSub:Play()

			task.delay(0.22 + holdDuration, function()
				if finisherBannerToken ~= myToken then
					return
				end
				_cancelFinisherTweens()
				local outScale =
					TweenService:Create(finisherScale, finisherOutTweenInfo, { Scale = 0.94 })
				local outBg = TweenService:Create(
					finisherBanner,
					finisherOutTweenInfo,
					{ BackgroundTransparency = 1 }
				)
				local outStroke =
					TweenService:Create(finisherStroke, finisherOutTweenInfo, { Transparency = 1 })
				local outTitle = TweenService:Create(finisherTitle, finisherOutTweenInfo, {
					TextTransparency = 1,
					TextStrokeTransparency = 1,
				})
				local outSub = TweenService:Create(finisherSubtitle, finisherOutTweenInfo, {
					TextTransparency = 1,
					TextStrokeTransparency = 1,
				})
				table.insert(finisherActiveTweens, outScale)
				table.insert(finisherActiveTweens, outBg)
				table.insert(finisherActiveTweens, outStroke)
				table.insert(finisherActiveTweens, outTitle)
				table.insert(finisherActiveTweens, outSub)
				outScale:Play()
				outBg:Play()
				outStroke:Play()
				outTitle:Play()
				outSub:Play()

				task.delay(0.35, function()
					if finisherBannerToken == myToken then
						finisherBanner.Visible = false
						finisherScale.Scale = 1
						_cancelFinisherTweens()
						_layoutBottomPills()
					end
				end)
			end)
		end)

	Remotes.get("OpenContractBoard").OnClientEvent:Connect(function()
		_openExclusive("Contracts")
	end)

	Remotes.get("TitanMutatorSync").OnClientEvent
		:Connect(function(payload: Remotes.TitanMutatorPayload)
			if type(payload) ~= "table" or type(payload.id) ~= "string" or payload.id == "" then
				mutatorBadgePill.Visible = false
				_layoutTopBanners()
				return
			end
			local accent = payload.accentColor or UiTheme.COLORS.OCHRE
			local baseLabel = if type(payload.badgeText) == "string"
					and payload.badgeText ~= ""
				then payload.badgeText
				else payload.displayName
			local cashBonus = payload.cashBonusPct or 0
			local luckBonus = payload.luckBonusPct or 0
			if not string.find(baseLabel, "%", 1, true) and (cashBonus > 0 or luckBonus > 0) then
				local parts: { string } = {}
				if cashBonus > 0 then
					table.insert(parts, string.format("+%d%% Geld", cashBonus))
				end
				if luckBonus > 0 then
					table.insert(parts, string.format("+%d%% Luck", luckBonus))
				end
				baseLabel = string.format("%s (%s)", baseLabel, table.concat(parts, " • "))
			end
			mutatorBadgePill.Text = baseLabel
			mutatorBadgePill.TextColor3 = accent:Lerp(Color3.fromRGB(255, 255, 255), 0.35)
			mutatorBadgePill.BackgroundColor3 = UiTheme.COLORS.BG_DARK:Lerp(accent, 0.16)
			mutatorBadgeStroke.Color = accent
			mutatorBadgePill.Visible = true
			_layoutTopBanners()
		end)

	Remotes.get("CrewUpdate").OnClientEvent:Connect(function(payload: Remotes.CrewUpdatePayload)
		tradeModal.updateCrew(payload)
	end)

	Remotes.get("AuctionUpdate").OnClientEvent
		:Connect(function(payload: Remotes.AuctionUpdatePayload)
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

	Remotes.get("WorldEventState").OnClientEvent
		:Connect(function(payload: Remotes.WorldEventStatePayload)
			if payload.active then
				worldEventPill.Text = string.format(
					"%s · %ds\n%s",
					payload.displayName,
					payload.remainingSeconds,
					payload.subtitle
				)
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

	local cannonBarTweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local mortarPulseTween: Tween? = nil
	local function _updateCannonPill(
		refs: CannonPillRefs,
		prefix: string,
		hp: number,
		maxHp: number,
		alive: boolean
	): ()
		if alive then
			local ratio = math.clamp(hp / math.max(1, maxHp), 0, 1)
			local pct = math.clamp(math.round(ratio * 100), 0, 100)
			refs.label.Text = string.format("%s %d%%", prefix, pct)
			refs.label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
			refs.fill.BackgroundColor3 = Color3.fromRGB(240, 102, 42)
			refs.fill.BackgroundTransparency = 0.18
			refs.stroke.Color = Color3.fromRGB(245, 118, 48)
			refs.stroke.Transparency = 0.18
			TweenService:Create(refs.fill, cannonBarTweenInfo, { Size = UDim2.fromScale(ratio, 1) })
				:Play()
		else
			refs.label.Text = string.format("%s [ZERSTÖRT]", prefix)
			refs.label.TextColor3 = Color3.fromRGB(186, 134, 140)
			refs.fill.BackgroundColor3 = Color3.fromRGB(54, 60, 72)
			refs.fill.BackgroundTransparency = 0.35
			refs.stroke.Color = Color3.fromRGB(115, 76, 82)
			refs.stroke.Transparency = 0.35
			TweenService:Create(refs.fill, cannonBarTweenInfo, { Size = UDim2.fromScale(1, 1) })
				:Play()
		end
	end

	Remotes.get("CannonStateSync").OnClientEvent
		:Connect(function(payload: Remotes.CannonStatePayload)
			if type(payload) ~= "table" then
				return
			end
			_updateCannonPill(
				leftCannonPill,
				"L-KANONE",
				payload.leftHp or 0,
				payload.leftMaxHp or 1,
				payload.leftAlive == true
			)
			_updateCannonPill(
				rightCannonPill,
				"R-KANONE",
				payload.rightHp or 0,
				payload.rightMaxHp or 1,
				payload.rightAlive == true
			)

			local mortarDisabled = payload.mortarDisabled == true
			leftCannonPill.frame.Visible = not mortarDisabled
			rightCannonPill.frame.Visible = not mortarDisabled
			mortarDisabledPill.Visible = mortarDisabled

			if mortarDisabled then
				if not mortarPulseTween then
					mortarDisabledStroke.Transparency = 0.08
					local tw = TweenService:Create(
						mortarDisabledStroke,
						TweenInfo.new(
							0.9,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
						{ Transparency = 0.42 }
					)
					mortarPulseTween = tw
					tw:Play()
				end
			elseif mortarPulseTween then
				mortarPulseTween:Cancel()
				mortarPulseTween = nil
			end
		end)

	local overloadRevealTweenInfo =
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local overloadBarTweenInfo =
		TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local overloadVisible = false
	local overloadVisibilityToken = 0
	local overloadPulseTween: Tween? = nil
	local overloadRevealTweens: { Tween } = {}

	local function _cancelOverloadTweens(): ()
		if overloadPulseTween then
			overloadPulseTween:Cancel()
			overloadPulseTween = nil
		end
		for _, tw in ipairs(overloadRevealTweens) do
			tw:Cancel()
		end
		table.clear(overloadRevealTweens)
	end

	local function _setOverloadPillVisible(show: boolean): ()
		if show == overloadVisible then
			return
		end
		overloadVisible = show
		overloadVisibilityToken += 1
		local myToken = overloadVisibilityToken
		_cancelOverloadTweens()

		if show then
			overloadPhaseScale.Scale = 0.9
			overloadPhasePill.BackgroundTransparency = 1
			overloadPhaseLabel.TextTransparency = 1
			overloadPhaseLabel.TextStrokeTransparency = 1
			overloadPhaseStroke.Transparency = 1
			if overloadVentFill.Visible then
				overloadVentFill.BackgroundTransparency = 1
			end
			overloadPhasePill.Visible = true
			_layoutTopBanners()

			local tScale =
				TweenService:Create(overloadPhaseScale, overloadRevealTweenInfo, { Scale = 1 })
			local tBg = TweenService:Create(
				overloadPhasePill,
				overloadRevealTweenInfo,
				{ BackgroundTransparency = 0.1 }
			)
			local tLbl = TweenService:Create(overloadPhaseLabel, overloadRevealTweenInfo, {
				TextTransparency = 0,
				TextStrokeTransparency = 0.55,
			})
			local tStroke = TweenService:Create(
				overloadPhaseStroke,
				overloadRevealTweenInfo,
				{ Transparency = 0.05 }
			)
			table.insert(overloadRevealTweens, tScale)
			table.insert(overloadRevealTweens, tBg)
			table.insert(overloadRevealTweens, tLbl)
			table.insert(overloadRevealTweens, tStroke)
			tScale:Play()
			tBg:Play()
			tLbl:Play()
			tStroke:Play()
			if overloadVentFill.Visible then
				local tFill = TweenService:Create(
					overloadVentFill,
					overloadRevealTweenInfo,
					{ BackgroundTransparency = 0.14 }
				)
				table.insert(overloadRevealTweens, tFill)
				tFill:Play()
			end

			task.delay(0.18, function()
				if overloadVisibilityToken == myToken and overloadVisible then
					overloadPhaseStroke.Transparency = 0.05
					local pulse = TweenService:Create(
						overloadPhaseStroke,
						TweenInfo.new(
							0.75,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
						{ Transparency = 0.48 }
					)
					overloadPulseTween = pulse
					pulse:Play()
				end
			end)
		else
			local tScale =
				TweenService:Create(overloadPhaseScale, overloadRevealTweenInfo, { Scale = 0.9 })
			local tBg = TweenService:Create(
				overloadPhasePill,
				overloadRevealTweenInfo,
				{ BackgroundTransparency = 1 }
			)
			local tLbl = TweenService:Create(overloadPhaseLabel, overloadRevealTweenInfo, {
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			})
			local tStroke = TweenService:Create(
				overloadPhaseStroke,
				overloadRevealTweenInfo,
				{ Transparency = 1 }
			)
			table.insert(overloadRevealTweens, tScale)
			table.insert(overloadRevealTweens, tBg)
			table.insert(overloadRevealTweens, tLbl)
			table.insert(overloadRevealTweens, tStroke)
			tScale:Play()
			tBg:Play()
			tLbl:Play()
			tStroke:Play()
			if overloadVentFill.Visible then
				local tFill = TweenService:Create(
					overloadVentFill,
					overloadRevealTweenInfo,
					{ BackgroundTransparency = 1 }
				)
				table.insert(overloadRevealTweens, tFill)
				tFill:Play()
			end

			task.delay(0.18, function()
				if overloadVisibilityToken == myToken and not overloadVisible then
					overloadPhasePill.Visible = false
					overloadVentFill.Visible = false
					overloadPhaseScale.Scale = 1
					_layoutTopBanners()
				end
			end)
		end
	end

	local overheatPopTweenInfo =
		TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local overheatFadeTweenInfo =
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local overheatVisible = false
	local overheatVisibilityToken = 0
	local overheatPulseTween: Tween? = nil
	local overheatRevealTweens: { Tween } = {}

	local function _cancelOverheatTweens(): ()
		if overheatPulseTween then
			overheatPulseTween:Cancel()
			overheatPulseTween = nil
		end
		for _, tw in ipairs(overheatRevealTweens) do
			tw:Cancel()
		end
		table.clear(overheatRevealTweens)
	end

	local function _setOverheatZonePillVisible(show: boolean): ()
		if show == overheatVisible then
			return
		end
		overheatVisible = show
		overheatVisibilityToken += 1
		local myToken = overheatVisibilityToken
		_cancelOverheatTweens()

		if show then
			overheatZoneScale.Scale = 0.85
			overheatZonePill.BackgroundTransparency = 1
			overheatZoneLabel.TextTransparency = 1
			overheatZoneLabel.TextStrokeTransparency = 1
			overheatZoneStroke.Transparency = 1
			overheatZonePill.Visible = true
			_layoutTopBanners()
			_layoutBottomPills()
			if _layoutFinisherBanner then
				_layoutFinisherBanner()
			end

			local tScale =
				TweenService:Create(overheatZoneScale, overheatPopTweenInfo, { Scale = 1 })
			local tBg = TweenService:Create(
				overheatZonePill,
				overheatFadeTweenInfo,
				{ BackgroundTransparency = 0.1 }
			)
			local tLbl = TweenService:Create(overheatZoneLabel, overheatFadeTweenInfo, {
				TextTransparency = 0,
				TextStrokeTransparency = 0.5,
			})
			local tStroke = TweenService:Create(
				overheatZoneStroke,
				overheatFadeTweenInfo,
				{ Transparency = 0.05 }
			)
			table.insert(overheatRevealTweens, tScale)
			table.insert(overheatRevealTweens, tBg)
			table.insert(overheatRevealTweens, tLbl)
			table.insert(overheatRevealTweens, tStroke)
			tScale:Play()
			tBg:Play()
			tLbl:Play()
			tStroke:Play()

			task.delay(0.22, function()
				if overheatVisibilityToken == myToken and overheatVisible then
					overheatZoneStroke.Transparency = 0.05
					local pulse = TweenService:Create(
						overheatZoneStroke,
						TweenInfo.new(
							0.75,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							-1,
							true
						),
						{ Transparency = 0.45 }
					)
					overheatPulseTween = pulse
					pulse:Play()
				end
			end)
		else
			local tScale =
				TweenService:Create(overheatZoneScale, overheatFadeTweenInfo, { Scale = 0.88 })
			local tBg = TweenService:Create(
				overheatZonePill,
				overheatFadeTweenInfo,
				{ BackgroundTransparency = 1 }
			)
			local tLbl = TweenService:Create(overheatZoneLabel, overheatFadeTweenInfo, {
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			})
			local tStroke =
				TweenService:Create(overheatZoneStroke, overheatFadeTweenInfo, { Transparency = 1 })
			table.insert(overheatRevealTweens, tScale)
			table.insert(overheatRevealTweens, tBg)
			table.insert(overheatRevealTweens, tLbl)
			table.insert(overheatRevealTweens, tStroke)
			tScale:Play()
			tBg:Play()
			tLbl:Play()
			tStroke:Play()

			task.delay(0.18, function()
				if overheatVisibilityToken == myToken and not overheatVisible then
					overheatZonePill.Visible = false
					overheatZoneScale.Scale = 1
					_layoutTopBanners()
					_layoutBottomPills()
					if _layoutFinisherBanner then
						_layoutFinisherBanner()
					end
				end
			end)
		end
	end

	Remotes.get("OverloadPhaseState").OnClientEvent
		:Connect(function(payload: Remotes.OverloadPhasePayload)
			if type(payload) ~= "table" then
				return
			end

			local isActive = payload.active == true
			_setOverheatZonePillVisible(isActive)
			if not isActive then
				_setOverloadPillVisible(false)
				return
			end

			if payload.ventOpen == true then
				local remSec = math.max(0, math.ceil(payload.ventRemaining or 0))
				overloadPhaseLabel.Text = string.format(
					"⚡ OVERLOAD-PHASE · 3× HITZEVENT OFFEN (%ds) — JETZT SCHNEIDEN!",
					remSec
				)
				local ventRatio =
					math.clamp((payload.ventHp or 0) / math.max(1, payload.ventMaxHp or 1), 0, 1)
				overloadVentFill.BackgroundTransparency = 0.14
				if not overloadVentFill.Visible then
					overloadVentFill.Size = UDim2.fromScale(ventRatio, 1)
					overloadVentFill.Visible = true
				else
					TweenService:Create(
						overloadVentFill,
						overloadBarTweenInfo,
						{ Size = UDim2.fromScale(ventRatio, 1) }
					):Play()
				end
			elseif payload.geyserActive == true then
				overloadPhaseLabel.Text =
					"◆ OVERLOAD-PHASE · DAMPFGEYSIRE AKTIV — NUTZE DEN KATAPULT-BOOST!"
				overloadVentFill.Visible = false
			elseif payload.geyserTelegraph == true then
				overloadPhaseLabel.Text = "⚡ OVERLOAD-PHASE · GEYSIRE ZÜNDEN GLEICH!"
				overloadVentFill.Visible = false
			else
				overloadPhaseLabel.Text = "⚡ OVERLOAD-PHASE (<40%) — HITZEVENT & GEYSIRE AKTIV!"
				overloadVentFill.Visible = false
			end

			_setOverloadPillVisible(true)
		end)

	local staggerToken = 0
	local staggerPopTween: Tween? = nil
	local staggerFillTween: Tween? = nil
	local breachLinkEndsAt = 0
	local breachLinkDuration = 3.5

	local function _clearStaggerHud(): ()
		staggerToken += 1
		if staggerPopTween then
			staggerPopTween:Cancel()
			staggerPopTween = nil
		end
		if staggerFillTween then
			staggerFillTween:Cancel()
			staggerFillTween = nil
		end
		breachLinkEndsAt = 0
		local changed = titanStaggerBar.Visible
			or breachLinkPill.Visible
			or railgunOverchargePill.Visible
		titanStaggerBar.Visible = false
		titanStaggerScale.Scale = 1
		breachLinkPill.Visible = false
		railgunOverchargePill.Visible = false
		if changed then
			_layoutTopBanners()
			_layoutBottomPills()
		end
	end

	local function _getCountdownRemaining(untilTime: number): number
		if untilTime <= 0 then
			return 0
		end
		local now = if untilTime > 1_000_000_000 then Workspace:GetServerTimeNow() else os.clock()
		return untilTime - now
	end

	local shieldBreakEndsAt = 0
	local function _applyShieldBreakUntil(untilTime: number?): ()
		if type(untilTime) ~= "number" then
			shieldBreakEndsAt = 0
			shieldBreakLabel.Text = "⚡ SCHILD WEG +20%"
			shieldBreakPill.Visible = false
			return
		end
		local remaining = _getCountdownRemaining(untilTime)
		if remaining <= 0 then
			shieldBreakEndsAt = 0
			shieldBreakLabel.Text = "⚡ SCHILD WEG +20%"
			shieldBreakPill.Visible = false
			return
		end
		shieldBreakEndsAt = untilTime
		shieldBreakLabel.Text = string.format("⚡ SCHILD WEG +20%% (%.1fs)", remaining)
		shieldBreakPill.Visible = true
	end

	local function _syncShieldBreakFromWorkspace(): ()
		local attr = Workspace:GetAttribute("ShieldBreakUntil")
		if type(attr) == "number" then
			_applyShieldBreakUntil(attr)
		else
			_applyShieldBreakUntil(nil)
		end
	end

	_syncShieldBreakFromWorkspace()
	Workspace:GetAttributeChangedSignal("ShieldBreakUntil"):Connect(_syncShieldBreakFromWorkspace)

	local synergyOverdriveEndsAt = 0
	local function _applySynergyOverdriveUntil(untilTime: number?): ()
		if type(untilTime) ~= "number" then
			synergyOverdriveEndsAt = 0
			synergyOverdriveLabel.Text = "⚡ SYNERGY OVERDRIVE +25%"
			synergyOverdrivePill.Visible = false
			return
		end
		local remaining = _getCountdownRemaining(untilTime)
		if remaining <= 0 then
			synergyOverdriveEndsAt = 0
			synergyOverdriveLabel.Text = "⚡ SYNERGY OVERDRIVE +25%"
			synergyOverdrivePill.Visible = false
			return
		end
		synergyOverdriveEndsAt = untilTime
		synergyOverdriveLabel.Text = string.format("⚡ SYNERGY OVERDRIVE +25%% (%.1fs)", remaining)
		synergyOverdrivePill.Visible = true
	end

	local function _syncSynergyOverdriveFromWorkspace(): ()
		local attr = Workspace:GetAttribute("SynergyOverdriveUntil")
		if type(attr) == "number" then
			_applySynergyOverdriveUntil(attr)
		else
			_applySynergyOverdriveUntil(nil)
		end
	end

	_syncSynergyOverdriveFromWorkspace()
	Workspace:GetAttributeChangedSignal("SynergyOverdriveUntil")
		:Connect(_syncSynergyOverdriveFromWorkspace)

	local function _hookTitanShieldStateRemote(remote: Instance?): ()
		if remote and remote:IsA("RemoteEvent") then
			remote.OnClientEvent:Connect(
				function(payload: { shieldBreakActive: boolean?, shieldBreakUntil: number? })
					if type(payload) ~= "table" then
						return
					end
					if type(payload.shieldBreakUntil) == "number" then
						_applyShieldBreakUntil(payload.shieldBreakUntil)
					elseif type(payload.shieldBreakActive) == "boolean" then
						if payload.shieldBreakActive then
							_applyShieldBreakUntil(Workspace:GetServerTimeNow() + 6.0)
						else
							_applyShieldBreakUntil(nil)
						end
					end
				end
			)
		end
	end
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if remotesFolder then
		_hookTitanShieldStateRemote(remotesFolder:FindFirstChild("TitanShieldState"))
		remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "TitanShieldState" then
				_hookTitanShieldStateRemote(child)
			end
		end)
	end

	RunService.Heartbeat:Connect(function()
		if breachLinkPill.Visible then
			local remaining = breachLinkEndsAt - os.clock()
			if remaining <= 0 then
				breachLinkPill.Visible = false
				breachLinkEndsAt = 0
				_layoutTopBanners()
				_layoutBottomPills()
			else
				local ratio = math.clamp(remaining / math.max(0.1, breachLinkDuration), 0, 1)
				breachLinkLabel.Text = string.format("⚡ 1 VON 2 TREFFERN (%.1fs)", remaining)
				breachLinkFill.Size = UDim2.fromScale(ratio, 1)
			end
		end

		if shieldBreakPill.Visible then
			local remaining = _getCountdownRemaining(shieldBreakEndsAt)
			if remaining <= 0 then
				shieldBreakEndsAt = 0
				shieldBreakLabel.Text = "⚡ SCHILD WEG +20%"
				shieldBreakPill.Visible = false
			else
				shieldBreakLabel.Text = string.format("⚡ SCHILD WEG +20%% (%.1fs)", remaining)
			end
		end

		if synergyOverdrivePill.Visible then
			local remaining = _getCountdownRemaining(synergyOverdriveEndsAt)
			if remaining <= 0 then
				synergyOverdriveEndsAt = 0
				synergyOverdriveLabel.Text = "⚡ SYNERGY OVERDRIVE +25%"
				synergyOverdrivePill.Visible = false
			else
				synergyOverdriveLabel.Text =
					string.format("⚡ SYNERGY OVERDRIVE +25%% (%.1fs)", remaining)
			end
		end
	end)

	Remotes.get("TitanStaggerState").OnClientEvent
		:Connect(function(payload: Remotes.TitanStaggerPayload)
			if type(payload) ~= "table" then
				return
			end
			staggerToken += 1
			local myToken = staggerToken

			if staggerPopTween then
				staggerPopTween:Cancel()
				staggerPopTween = nil
			end
			if staggerFillTween then
				staggerFillTween:Cancel()
				staggerFillTween = nil
			end

			if payload.active == true then
				breachLinkPill.Visible = false
				breachLinkEndsAt = 0

				local duration = math.clamp(payload.duration or 3.0, 0.5, 15.0)
				local mult = if type(payload.multiplier) == "number"
						and payload.multiplier > 1
					then payload.multiplier
					else 1.5
				local coopSuffix = if payload.isCoop == true then " (TEAM)" else ""
				titanStaggerLabel.Text =
					string.format("⚡ TITAN WANKT! %.1f× SCHADEN%s", mult, coopSuffix)
				titanStaggerFill.Size = UDim2.fromScale(1, 1)
				titanStaggerScale.Scale = 1.12
				titanStaggerBar.Visible = true
				-- auf der Insel steht keine Kanone: kein Hinweis auf etwas, das es nicht gibt
				railgunOverchargePill.Visible = false
				_layoutTopBanners()
				_layoutBottomPills()

				local popTw = TweenService:Create(
					titanStaggerScale,
					TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{ Scale = 1 }
				)
				staggerPopTween = popTw
				popTw:Play()

				local fillTw = TweenService:Create(
					titanStaggerFill,
					TweenInfo.new(duration, Enum.EasingStyle.Linear),
					{ Size = UDim2.fromScale(0, 1) }
				)
				staggerFillTween = fillTw
				fillTw:Play()

				task.delay(duration, function()
					if staggerToken == myToken and titanStaggerBar.Visible then
						titanStaggerBar.Visible = false
						titanStaggerScale.Scale = 1
						railgunOverchargePill.Visible = false
						staggerFillTween = nil
						_layoutTopBanners()
						_layoutBottomPills()
					end
				end)
				return
			end

			titanStaggerBar.Visible = false
			titanStaggerScale.Scale = 1
			railgunOverchargePill.Visible = false
			if payload.linkCount == 1 then
				local linkDur = math.clamp(payload.duration or 3.5, 0.5, 15.0)
				breachLinkDuration = linkDur
				breachLinkEndsAt = os.clock() + linkDur
				breachLinkLabel.Text = string.format("⚡ 1 VON 2 TREFFERN (%.1fs)", linkDur)
				breachLinkFill.Size = UDim2.fromScale(1, 1)
				breachLinkPill.Visible = true
			else
				breachLinkEndsAt = 0
				breachLinkPill.Visible = false
			end
			_layoutTopBanners()
			_layoutBottomPills()
		end)

	Remotes.get("TitanStateSync").OnClientEvent:Connect(function(payload: Remotes.TitanStatePayload)
		cannonSubBarRow.Visible = payload.active
		_isTitanActiveForTierBadge = payload.active == true
		_updateEndgameTierBadge()
		if not payload.active then
			if mortarPulseTween then
				mortarPulseTween:Cancel()
				mortarPulseTween = nil
			end
			mutatorBadgePill.Visible = false
			_setOverloadPillVisible(false)
			_clearStaggerHud()
			_applyShieldBreakUntil(nil)
			_applySynergyOverdriveUntil(nil)
		end

		local shownName = payload.titanName
		-- laengste zuerst, sonst wird aus "MK-IV" ein "Stufe 1V"
		for _, pair in
			{
				{ "MK%-III", "Stufe 3" },
				{ "MK%-II", "Stufe 2" },
				{ "MK%-IV", "Stufe 4" },
				{ "MK%-V", "Stufe 5" },
				{ "MK%-I", "Stufe 1" },
			}
		do
			shownName = (string.gsub(shownName, pair[1], pair[2]))
		end
		if payload.active then
			TweenService:Create(
				titanBarFill,
				TweenInfo.new(0.25),
				-- bei offenem Kern sind alle Panzerteile ab: der Balken zeigt dann den Kern
				{
					Size = UDim2.fromScale(
						if payload.coreExposed
							then _coreHealth()
							else math.clamp(payload.integrityPercent / 100, 0, 1),
						1
					),
				}
			):Play()
			if payload.collapseCountdown > 0 then
				titanLabel.Text =
					string.format("Neuer Titan in %d s (%s)", payload.collapseCountdown, shownName)
				titanLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				titanBarFill.BackgroundColor3 = UiTheme.COLORS.RED
			elseif payload.coreExposed then
				titanLabel.Text = string.format("KERN OFFEN! %s", shownName)
				titanLabel.TextColor3 = UiTheme.COLORS.CYAN
				titanBarFill.BackgroundColor3 = UiTheme.COLORS.CYAN
			else
				-- ohne Klassen-Text: sonst wird der Name oben abgeschnitten
				-- die Uhr steht von Anfang an da, damit der Titan nicht ohne Grund umfaellt
				titanLabel.Text = string.format(
					"%s — %d%%  ·  %d:%02d",
					shownName,
					payload.integrityPercent,
					payload.timeLeft // 60,
					payload.timeLeft % 60
				)
				titanLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
				titanBarFill.BackgroundColor3 = UiTheme.COLORS.OCHRE
			end
		else
			titanBarFill.Size = UDim2.fromScale(0, 1)
			titanLabel.Text = string.format("Neuer Titan in %ds...", payload.nextSpawnIn)
			titanLabel.TextColor3 = UiTheme.COLORS.CYAN
		end

		if payload.acidRising then
			alarmBanner.Text = "SÄURE STEIGT! AB NACH OBEN!"
			alarmBanner.BackgroundColor3 = Color3.fromRGB(35, 130, 45)
			alarmBanner.Visible = true
		elseif payload.coreExposed and FeatureFlags.CORE_ALARM then
			alarmBanner.Text = "CORE ALARM AKTIV — WÄCHTER & KLAU-CHAOS!"
			alarmBanner.BackgroundColor3 = UiTheme.COLORS.RED
			alarmBanner.Visible = true
		else
			alarmBanner.Visible = false
		end
		_layoutTopBanners()
	end);
	(function()
		local _activeExternalBannerCount = 0
		local _tutorialDesiredVisible: boolean? = nil
		local _suppressTutorialHook = false

		local function _getTutorialBanner(): GuiObject?
			local tutGui = playerGui:FindFirstChild("ScrapTitanTutorialGui")
			local banner = if tutGui then tutGui:FindFirstChild("TutorialBanner") else nil
			if banner and banner:IsA("GuiObject") then
				return banner
			end
			return nil
		end

		local function _syncTutorialBannerForExternalOverlay(): ()
			local tutBanner = _getTutorialBanner()
			if not tutBanner then
				return
			end
			if _activeExternalBannerCount > 0 then
				if _tutorialDesiredVisible == nil then
					_tutorialDesiredVisible = tutBanner.Visible
				end
				if tutBanner.Visible then
					_suppressTutorialHook = true
					tutBanner.Visible = false
					_suppressTutorialHook = false
				end
			else
				if _tutorialDesiredVisible ~= nil then
					local restoreVisible = _tutorialDesiredVisible
					_tutorialDesiredVisible = nil
					if tutBanner.Visible ~= restoreVisible then
						_suppressTutorialHook = true
						tutBanner.Visible = restoreVisible
						_suppressTutorialHook = false
					end
				end
			end
			if _onViewportResize then
				_onViewportResize()
			end
		end

		local function _computeSafeBossIntroY(): number
			local topInset = if screenGui.AbsolutePosition.Y > 0
				then screenGui.AbsolutePosition.Y
				else 58
			local hudBottom = if cannonSubBarRow.Visible then 80 else 54
			if mutatorBadgePill.Visible then
				hudBottom += 24
			end
			if titanStaggerBar.Visible then
				hudBottom += 30
			elseif breachLinkPill.Visible then
				hudBottom += 26
			end
			if titanShieldPill.Visible then
				hudBottom += 28
			end
			if overloadPhasePill.Visible then
				hudBottom += 28
			end
			if alarmBanner.Visible then
				hudBottom += 30
			end
			if worldEventPill.Visible then
				hudBottom += 28
			end
			if _magneticSurgeBanner and _magneticSurgeBanner.Visible then
				if _magneticSurgeBanner.Position.X.Offset < 100 then
					hudBottom += 28
				else
					hudBottom = math.max(hudBottom, _magneticSurgeBanner.Position.Y.Offset + 28)
				end
			end
			if _endgameAttackBanner and _endgameAttackBanner.Visible then
				if _endgameAttackBanner.Position.X.Offset < 100 then
					hudBottom += 28
				else
					hudBottom = math.max(hudBottom, _endgameAttackBanner.Position.Y.Offset + 28)
				end
			end
			if _bossRushBanner and _bossRushBanner.Visible then
				if _bossRushBanner.Position.X.Offset < 100 then
					hudBottom += 28
				else
					hudBottom = math.max(hudBottom, _bossRushBanner.Position.Y.Offset + 28)
				end
			end
			if _finisherChainBadge and _finisherChainBadge.Visible then
				if _finisherChainBadge.Position.X.Offset < 100 then
					hudBottom += 28
				else
					hudBottom = math.max(hudBottom, _finisherChainBadge.Position.Y.Offset + 28)
				end
			end
			if _bossCounterBanner and _bossCounterBanner.Visible then
				if _bossCounterBanner.Position.X.Offset < 100 then
					hudBottom += 28
				else
					hudBottom = math.max(hudBottom, _bossCounterBanner.Position.Y.Offset + 28)
				end
			end
			local comboBanner = screenGui:FindFirstChild("ComboBannerPill")
			if
				comboBanner
				and comboBanner:IsA("GuiObject")
				and comboBanner.Visible
				and comboBanner.Position.X.Offset == -170
			then
				hudBottom = math.max(hudBottom, comboBanner.Position.Y.Offset + 48)
			end
			return math.max(178, topInset + hudBottom + 8)
		end

		local function _hookFeedbackBanner(banner: Instance): ()
			if not banner:IsA("Frame") then
				return
			end
			-- Global banners from FeedbackController.showGlobalBanner are 440x66 Frames
			if banner.Size.X.Offset < 360 or banner.Size.Y.Offset < 50 then
				return
			end
			_activeExternalBannerCount += 1
			_syncTutorialBannerForExternalOverlay()

			local safeY = _computeSafeBossIntroY()
			local isExiting = false
			task.defer(function()
				if banner.Parent and not isExiting then
					TweenService:Create(
						banner,
						TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
						{ Position = UDim2.new(0.5, 0, 0, safeY) }
					):Play()
				end
			end)

			banner:GetPropertyChangedSignal("Position"):Connect(function()
				if isExiting then
					return
				end
				local yOff = banner.Position.Y.Offset
				if yOff < -20 then
					-- Exit tween started by FeedbackController
					isExiting = true
				end
			end)

			banner.AncestryChanged:Connect(function(_, parent)
				if not parent then
					_activeExternalBannerCount = math.max(0, _activeExternalBannerCount - 1)
					_syncTutorialBannerForExternalOverlay()
				end
			end)
		end

		local function _hookFeedbackGui(gui: Instance): ()
			if gui.Name ~= "ScrapTitanFeedbackGui" then
				return
			end
			for _, child in ipairs(gui:GetChildren()) do
				_hookFeedbackBanner(child)
			end
			gui.ChildAdded:Connect(_hookFeedbackBanner)
		end

		local function _hookBossIntroContainer(container: Instance): ()
			if container.Name ~= "BossIntroContainer" then
				return
			end
			_activeExternalBannerCount += 1
			_syncTutorialBannerForExternalOverlay()

			local titleGroup = container:FindFirstChild("BossTitleGroup")
			if titleGroup and titleGroup:IsA("GuiObject") then
				local _, guiHeight = _getGuiMetrics()
				local topInset = if screenGui.AbsolutePosition.Y > 0
					then screenGui.AbsolutePosition.Y
					else 58
				local vpHeight = topInset + guiHeight
				local safeY = _computeSafeBossIntroY()
				local bottomLimitY = math.max(safeY + 64, vpHeight - 98)
				local availableH = bottomLimitY - safeY
				local groupScale = if availableH < 114
					then math.clamp(availableH / 118, 0.52, 1)
					else 1
				if groupScale < 1 then
					local existingScale = titleGroup:FindFirstChildOfClass("UIScale")
					local uiS = if existingScale then existingScale else Instance.new("UIScale")
					uiS.Scale = groupScale
					uiS.Parent = titleGroup
				end
				local halfH = math.ceil(57 * groupScale)
				local minCenterY = safeY + halfH
				local maxCenterY = math.max(minCenterY, bottomLimitY - halfH)
				local idealCenterY = math.round(0.36 * vpHeight)
				local targetCenterY = math.clamp(idealCenterY, minCenterY, maxCenterY)
				if targetCenterY ~= idealCenterY or groupScale < 1 then
					titleGroup.Position = UDim2.new(0.5, 0, 0, targetCenterY)
				end
			end

			container.AncestryChanged:Connect(function(_, parent)
				if not parent then
					_activeExternalBannerCount = math.max(0, _activeExternalBannerCount - 1)
					_syncTutorialBannerForExternalOverlay()
				end
			end)
		end

		local function _hookBossIntroGui(gui: Instance): ()
			if gui.Name ~= "ScrapTitanBossIntroGui" then
				return
			end
			for _, child in ipairs(gui:GetChildren()) do
				_hookBossIntroContainer(child)
			end
			gui.ChildAdded:Connect(_hookBossIntroContainer)
		end

		local function _hookTutorialBanner(banner: Instance): ()
			if not banner:IsA("GuiObject") then
				return
			end
			banner:GetPropertyChangedSignal("Visible"):Connect(function()
				if _suppressTutorialHook then
					return
				end
				if _activeExternalBannerCount > 0 then
					_tutorialDesiredVisible = banner.Visible
					if banner.Visible then
						_suppressTutorialHook = true
						banner.Visible = false
						_suppressTutorialHook = false
					end
					return
				end
				if _onViewportResize then
					_onViewportResize()
				end
			end)
			if _activeExternalBannerCount > 0 then
				_syncTutorialBannerForExternalOverlay()
			end
		end

		local function _hookTutorialGui(gui: Instance): ()
			if gui.Name ~= "ScrapTitanTutorialGui" then
				return
			end
			local existingBanner = gui:FindFirstChild("TutorialBanner")
			if existingBanner then
				_hookTutorialBanner(existingBanner)
			end
			gui.ChildAdded:Connect(function(child)
				if child.Name == "TutorialBanner" then
					_hookTutorialBanner(child)
				end
			end)
		end

		local existingTutGui = playerGui:FindFirstChild("ScrapTitanTutorialGui")
		if existingTutGui then
			_hookTutorialGui(existingTutGui)
		end
		local existingFeedbackGui = playerGui:FindFirstChild("ScrapTitanFeedbackGui")
		if existingFeedbackGui then
			_hookFeedbackGui(existingFeedbackGui)
		end
		local existingBossIntroGui = playerGui:FindFirstChild("ScrapTitanBossIntroGui")
		if existingBossIntroGui then
			_hookBossIntroGui(existingBossIntroGui)
		end
		playerGui.ChildAdded:Connect(function(child)
			_hookTutorialGui(child)
			_hookFeedbackGui(child)
			_hookBossIntroGui(child)
		end)
	end)()
	if FeatureFlags.NEW_HUD then
		require(script.Parent:WaitForChild("hud"):WaitForChild("StartHud")).init(
			screenGui,
			_openExclusive
		)
	end
end

return MainHud
