--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local AsphaltAudioAssets = require(Shared:WaitForChild("config"):WaitForChild("AsphaltAudioAssets"))
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Sounds = require(Shared:WaitForChild("config"):WaitForChild("Sounds"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = {}

local _localPlayer = Players.LocalPlayer
local _rng = Random.new()
local _shakeAmplitude = 0
local _shakeEndTime = 0
local _shakeDuration = 0.01
local _lastKnownCash: number? = nil
local _lastCarried = 0
local _soldAt = 0
local _lastKnownWeight: number? = nil
local _fxGui: ScreenGui? = nil
local _volumeMultiplier = 1.0
local _fovPunchToken = 0
local _activeFovPunchTween: Tween? = nil
local DEFAULT_FOV = 70

-- Overhaul 72: wiederholte Hit-/Pickup-/UI-SFX bekommen 0.92..1.08 Pitch-Faktor (Anti-Fatigue)
local PITCH_RANDOMIZED_KEYS: { [string]: boolean } = {
	CUT_TICK = true,
	PART_DETACH = true,
	SCRAP_PICKUP = true,
	CASH_SELL = true,
	ANOMALY_HIT = true,
	CRIT_HIT = true,
	CRAWLER_DESTROY = true,
	TITAN_IMPACT = true,
	JUMP_PAD_BOUNCE = true,
	UI_CLICK = true,
}

function FeedbackController.setVolumeMultiplier(mult: number): ()
	_volumeMultiplier = math.clamp(mult, 0, 1.5)
end

function FeedbackController.getVolumeMultiplier(): number
	return _volumeMultiplier
end

local function _ensureFxGui(): ScreenGui
	if _fxGui and _fxGui.Parent then
		return _fxGui
	end
	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "ScrapTitanFeedbackGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Parent = playerGui
	_fxGui = gui
	return gui
end

local function _playRawSfx(
	soundId: string,
	volume: number,
	playbackSpeed: number,
	maxSeconds: number?
): ()
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume * _volumeMultiplier
	sound.PlaybackSpeed = math.max(0.25, playbackSpeed)
	sound.Parent = SoundService
	pcall(function()
		sound:Play()
	end)
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
	task.delay(maxSeconds or 4, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

function FeedbackController.playSfx(key: Sounds.SoundKey): ()
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	local spec = Sounds.SLOTS[key]
	if not spec then
		return
	end
	local pitch = if PITCH_RANDOMIZED_KEYS[key]
		then Overhaul72Config.randomPitch(spec.pitch)
		else spec.pitch + _rng:NextNumber(-spec.jitter, spec.jitter)
	_playRawSfx(spec.id, spec.volume, math.max(0.25, pitch), spec.maxSeconds)
end

-- Overhaul 72: Katapult-Launch-Whoosh (0.92..1.08 Pitch, MuteAudio-guarded)
function FeedbackController.playCatapultLaunch(): ()
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	local spec = Sounds.SLOTS.JUMP_PAD_BOUNCE
	_playRawSfx(spec.id, spec.volume * 1.4, Overhaul72Config.randomPitch(0.8))
end

function FeedbackController.impactPunch(intensity: number?): ()
	if _localPlayer:GetAttribute("DisableCameraShake") == true then
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	local amp = math.clamp(intensity or 1.0, 0.2, 2.5)
	_fovPunchToken += 1
	local token = _fovPunchToken

	if _activeFovPunchTween then
		_activeFovPunchTween:Cancel()
		_activeFovPunchTween = nil
	end

	local kickFov = math.clamp(DEFAULT_FOV + 4.2 * amp, DEFAULT_FOV + 0.8, 82)
	local kickIn = TweenService:Create(
		camera,
		TweenInfo.new(0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ FieldOfView = kickFov }
	)
	_activeFovPunchTween = kickIn
	kickIn:Play()

	task.delay(0.05, function()
		if token ~= _fovPunchToken then
			return
		end
		local currentCam = Workspace.CurrentCamera
		if not currentCam then
			return
		end
		if _activeFovPunchTween then
			_activeFovPunchTween:Cancel()
			_activeFovPunchTween = nil
		end
		local springBack = TweenService:Create(
			currentCam,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ FieldOfView = DEFAULT_FOV }
		)
		_activeFovPunchTween = springBack
		springBack:Play()
	end)
end

function FeedbackController.playComboHitSfx(comboCount: number): ()
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	local t = math.clamp(math.max(0, comboCount) / 24, 0, 1)
	local pitch = 1.0 + t * 0.48
	local cutSpec: Sounds.SoundSpec? = Sounds.SLOTS["CUT_TICK" :: Sounds.SoundKey]
	local soundId = if cutSpec then cutSpec.id else "rbxasset://sounds/collide.wav"
	_playRawSfx(soundId, 0.36, pitch, if cutSpec then cutSpec.maxSeconds else nil)
end

local _lastOrbChime = 0

function FeedbackController.playOrbPickupChime(idx: number): ()
	-- Nutzerentscheid 22.12.2026: das dauernde Muenz-Klingeln beim Einsammeln ist abgeschaltet (nervt)
	if true then
		return
	end
	-- hoechstens ein Klang je Zehntelsekunde, sonst wird aus einem Schwarm ein Krach
	if _localPlayer:GetAttribute("MuteAudio") == true or os.clock() - _lastOrbChime < 0.1 then
		return
	end
	_lastOrbChime = os.clock()
	local t = math.clamp(math.max(0, idx - 1) / 19, 0, 1)
	local pitch = 1.0 + t * 0.55
	local soundId = AsphaltAudioAssets.resolveSoundId(
		"OrbPickupChime" :: any,
		"rbxasset://sounds/electronicpingshort.wav"
	)
	_playRawSfx(soundId, 0.34, pitch)
end

function FeedbackController.triggerHangarUpgradeFeedback(): ()
	if _localPlayer:GetAttribute("MuteAudio") ~= true then
		local soundId = AsphaltAudioAssets.resolveSoundId(
			"HangarTierUp" :: any,
			"rbxasset://sounds/electronicpingshort.wav"
		)
		_playRawSfx(soundId, 0.55, 1.0)
		task.delay(0.09, function()
			_playRawSfx(soundId, 0.6, 1.25)
		end)
		task.delay(0.18, function()
			_playRawSfx(soundId, 0.7, 1.5)
		end)
	end
	FeedbackController.impactPunch(4)
end

function FeedbackController.playBossTelegraphSiren(kind: string?): ()
	if kind == "AbyssalCorePulse" or kind == "OrbitalArcBarrage" then
		FeedbackController.impactPunch(0.55)
	end
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	local soundId = AsphaltAudioAssets.resolveSoundId(
		"BossTelegraph" :: any,
		"rbxasset://sounds/electronicpingshort.wav"
	)
	local pitch = if kind == "AbyssalCorePulse"
		then 0.85
		elseif kind == "OrbitalArcBarrage" then 1.05
		else 0.95
	_playRawSfx(soundId, 0.52, pitch)
end

function FeedbackController.playCounterWindowPunch(): ()
	FeedbackController.impactPunch(1.45)
	FeedbackController.shake(0.55, 0.35)
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	local soundId =
		AsphaltAudioAssets.resolveSoundId("CounterStrike" :: any, "rbxasset://sounds/collide.wav")
	_playRawSfx(soundId, 0.62, 1.15)
end

function FeedbackController.playHypeFanfare(): ()
	FeedbackController.impactPunch(0.9)
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	local soundId = AsphaltAudioAssets.resolveSoundId(
		"HangarTierUp" :: any,
		"rbxasset://sounds/electronicpingshort.wav"
	)
	_playRawSfx(soundId, 0.52, 1.0)
	task.delay(0.09, function()
		_playRawSfx(soundId, 0.58, 1.25)
	end)
	task.delay(0.18, function()
		_playRawSfx(soundId, 0.64, 1.5)
	end)
end

function FeedbackController.playArmorShearSfx(isWeakpoint: boolean): ()
	-- neues Schneiden: das Abfallen hat schon genau einen Ton (PART_DETACH)
	if FeatureFlags.NEW_CUT or _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	_playRawSfx("rbxasset://sounds/swoosh.wav", 0.5, if isWeakpoint then 1.65 else 1.35)
	_playRawSfx(
		"rbxasset://sounds/collide.wav",
		if isWeakpoint then 0.65 else 0.52,
		if isWeakpoint then 1.35 else 1.05
	)
	if isWeakpoint then
		task.delay(0.04, function()
			_playRawSfx("rbxasset://sounds/electronicpingshort.wav", 0.48, 1.55)
		end)
	end
end

function FeedbackController.playExtractionJackpotSfx(): ()
	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end
	_playRawSfx("rbxasset://sounds/electronicpingshort.wav", 0.5, 1.05)
	task.delay(0.08, function()
		_playRawSfx("rbxasset://sounds/electronicpingshort.wav", 0.56, 1.32)
	end)
	task.delay(0.16, function()
		_playRawSfx("rbxasset://sounds/electronicpingshort.wav", 0.62, 1.6)
	end)
	task.delay(0.25, function()
		_playRawSfx("rbxasset://sounds/electronicpingshort.wav", 0.68, 1.95)
	end)
end

function FeedbackController.triggerHazardDeathFeedback(kind: string): ()
	FeedbackController.shake(1.35, 0.75)
	FeedbackController.impactPunch(1.8)

	if _localPlayer:GetAttribute("MuteAudio") == true then
		return
	end

	local upperKind = string.upper(kind)
	if upperKind == "VOLTAGE" or upperKind == "ZAP" then
		_playRawSfx("rbxasset://sounds/electronicpingshort.wav", 0.65, 1.85)
		_playRawSfx("rbxasset://sounds/impact_explosion_03.mp3", 0.55, 1.25)
	else
		_playRawSfx("rbxasset://sounds/impact_explosion_03.mp3", 0.65, 0.75)
		_playRawSfx("rbxasset://sounds/swoosh.wav", 0.45, 1.65)
	end
end

function FeedbackController.shake(intensity: number, duration: number): ()
	if _localPlayer:GetAttribute("DisableCameraShake") == true then
		return
	end
	_shakeAmplitude = math.max(_shakeAmplitude, intensity)
	_shakeDuration = math.max(0.05, duration)
	_shakeEndTime = os.clock() + _shakeDuration
end

function FeedbackController.flashPart(part: BasePart): ()
	if not part.Parent then
		return
	end
	local existing = part:FindFirstChild("CutHitFlash")
	if existing then
		existing:Destroy()
	end

	local flash = Instance.new("Highlight")
	flash.Name = "CutHitFlash"
	flash.FillColor = Color3.fromRGB(255, 245, 190)
	flash.FillTransparency = 0.25
	flash.OutlineColor = Color3.fromRGB(255, 200, 75)
	flash.OutlineTransparency = 1
	flash.Parent = part

	task.delay(0.11, function()
		if flash.Parent then
			flash:Destroy()
		end
	end)
end

local MAX_FLYING_COINS = 18
local _flyingCoins = 0

local function _findHud(name: string): GuiObject?
	local playerGui = _localPlayer:FindFirstChildOfClass("PlayerGui")
	local hud = if playerGui then playerGui:FindFirstChild("ScrapTitanMainHud") else nil
	local found = if hud then hud:FindFirstChild(name, true) else nil
	return if found and found:IsA("GuiObject") then found else nil
end

local function _bump(target: GuiObject, peak: number): ()
	local scale = target:FindFirstChild("Bump") :: UIScale?
	if not scale then
		local created = Instance.new("UIScale")
		created.Name = "Bump"
		created.Parent = target
		scale = created
	end
	local active = scale :: UIScale
	active.Scale = peak
	TweenService:Create(active, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

-- O76: Muenzen fliegen von der Figur zur Geld-Anzeige
-- Einsammeln wird gebuendelt: hoechstens ein Ton und ein Muenzschwarm je Zeitfenster,
-- die Tonhoehe steigt mit der Menge (Kombo), statt dass jede Muenze klingt.
local BUNDLE = {
	pickupAt = -10,
	pickupCombo = 0,
	cashAt = -10,
	flyAt = -10,
	popupAt = -10,
}
local PICKUP_GAP = 1.0
local CASH_GAP = 1.5
local FLY_GAP = 1.5
local POPUP_GAP = 1.2

local function _flyCoins(gui: ScreenGui, _delta: number): ()
	local card = _findHud("StartMoneyCard")
	if not card then
		return
	end
	-- auf das Taschen-Bild rechts, sonst liegen die Muenzen ueber dem Betrag
	local target = card.AbsolutePosition
		+ Vector2.new(card.AbsoluteSize.X - 26, card.AbsoluteSize.Y * 0.3)
		- gui.AbsolutePosition
	-- Spielzeug-Stil: die Muenzen fliegen in die grosse Muenze am Zaehler; "Ruhige Bilder" laesst sie weg
	local ToyUi = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("ToyUi"))
	local toy = ToyUi.on()
	if toy then
		if not ToyUi.motion() then
			return
		end
		local goal = card:FindFirstChild("ToyCoin")
		if goal and goal:IsA("GuiObject") then
			target = goal.AbsolutePosition + goal.AbsoluteSize * 0.5 - gui.AbsolutePosition
		end
	end
	-- unter der Figur starten, damit die Muenzen sie nicht verdecken
	local start = gui.AbsoluteSize * Vector2.new(0.5, 0.76)
	local count = if toy then 6 else 3
	if _localPlayer:GetAttribute("UiWindowOpen") == true then
		return
	end
	for i = 1, count do
		if _flyingCoins >= MAX_FLYING_COINS then
			break
		end
		_flyingCoins += 1
		local coin = Instance.new("Frame")
		coin.Name = "FlyingCoin"
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Size = UDim2.fromOffset(18, 18)
		coin.Position = UDim2.fromOffset(
			start.X + _rng:NextInteger(-70, 70),
			start.Y + _rng:NextInteger(-24, 24)
		)
		coin.BackgroundColor3 = Color3.fromRGB(255, 204, 51)
		coin.ZIndex = 40
		Instance.new("UICorner", coin).CornerRadius = UDim.new(1, 0)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 3
		stroke.Color = Color3.fromRGB(20, 24, 36)
		stroke.Parent = coin
		local landed = UDim2.fromOffset(16, 16)
		if toy then
			stroke:Destroy()
			coin.BackgroundTransparency = 1
			coin.Size = UDim2.fromOffset(32, 32)
			ToyUi.icon(coin, "muenze", 32)
			landed = coin.Size
		end
		coin.Parent = gui

		local tween = TweenService:Create(
			coin,
			TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, i * 0.05),
			{ Position = UDim2.fromOffset(target.X, target.Y), Size = landed }
		)
		tween.Completed:Once(function()
			_flyingCoins -= 1
			coin:Destroy()
			_bump(card :: GuiObject, 1.08)
		end)
		tween:Play()
	end
end

-- O76: grosser Stempel, wenn die Tasche geleert und bezahlt wurde. Wird kurz hintereinander
-- zweimal abgerechnet, zaehlt derselbe Stempel hoch: sonst deckt der kleine Rest die Summe zu.
local _stamp: TextLabel? = nil
local _stampTotal = 0
local _stampToken = 0

local function _closeStamp(stamp: TextLabel, scale: UIScale, token: number): ()
	task.delay(1.1, function()
		if token ~= _stampToken then
			return
		end
		_stamp = nil
		local out = TweenService:Create(scale, TweenInfo.new(0.18), { Scale = 0 })
		out.Completed:Once(function()
			stamp:Destroy()
		end)
		out:Play()
	end)
end

local function _showSold(delta: number): ()
	-- nicht ueber ein offenes Fenster stempeln (die Muenzen fliegen trotzdem)
	-- erst hier laden: UiTheme laedt selbst dieses Modul
	local theme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme")) :: any
	if theme.isWindowOpen() then
		return
	end
	_soldAt = os.clock()
	local gui = _ensureFxGui()
	local camera = Workspace.CurrentCamera
	-- am Handy kleiner, damit Geld-Karte und Titan-Leiste lesbar bleiben
	local rest = if camera and camera.ViewportSize.Y < 500 then 0.75 else 1
	_stampToken += 1
	local shown = _stamp
	if shown and shown.Parent then
		_stampTotal += math.floor(delta)
		shown.Text = string.format("VERKAUFT!\n+$%d", _stampTotal)
		local pop = shown:FindFirstChildOfClass("UIScale")
		if pop then
			pop.Scale = rest * 1.25
			TweenService:Create(pop, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = rest })
				:Play()
			_closeStamp(shown, pop, _stampToken)
		end
		return
	end
	_stampTotal = math.floor(delta)
	local stamp = Instance.new("TextLabel")
	stamp.Name = "SoldStamp"
	stamp.AnchorPoint = Vector2.new(0.5, 0.5)
	stamp.Position = UDim2.fromScale(0.5, 0.3)
	stamp.Size = UDim2.fromOffset(270, 86)
	stamp.Rotation = -6
	stamp.BackgroundColor3 = Color3.fromRGB(46, 196, 92)
	stamp.Font = Enum.Font.FredokaOne
	stamp.Text = string.format("VERKAUFT!\n+$%d", _stampTotal)
	stamp.TextSize = 30
	stamp.TextColor3 = Color3.fromRGB(255, 255, 255)
	stamp.ZIndex = 45
	Instance.new("UICorner", stamp).CornerRadius = UDim.new(0, 18)
	local border = Instance.new("UIStroke")
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Thickness = 5
	border.Color = Color3.fromRGB(20, 24, 36)
	border.Parent = stamp
	local outline = Instance.new("UIStroke")
	outline.Thickness = 2
	outline.Color = Color3.fromRGB(20, 24, 36)
	outline.Parent = stamp
	local scale = Instance.new("UIScale")
	scale.Scale = rest * 1.8
	scale.Parent = stamp
	stamp.Parent = gui
	_stamp = stamp
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Scale = rest }):Play()
	_closeStamp(stamp, scale, _stampToken)
end

function FeedbackController.spawnCashPopup(delta: number): ()
	if delta <= 0 then
		return
	end
	local gui = _ensureFxGui()
	if
		FeatureFlags.NEW_HUD
		and _localPlayer:GetAttribute("LowVfxMode") ~= true
		and os.clock() - BUNDLE.flyAt >= FLY_GAP
	then
		BUNDLE.flyAt = os.clock()
		_flyCoins(gui, delta)
	end
	-- schwebende Zahlen nur noch gebuendelt, nicht bei jedem kleinen Zuwachs
	if os.clock() - BUNDLE.popupAt < POPUP_GAP then
		return
	end
	BUNDLE.popupAt = os.clock()

	-- offenes Fenster: keine schwebende Zahl darueber
	if _localPlayer:GetAttribute("UiWindowOpen") == true then
		return
	end

	-- beim Verkauf steht der Betrag schon gross im Stempel
	if os.clock() - _soldAt < 0.5 then
		return
	end

	local popup = Instance.new("TextLabel")
	popup.Size = UDim2.fromOffset(180, 36)
	popup.Position = UDim2.new(0.5, _rng:NextInteger(-55, 55), 0.72, 0)
	popup.AnchorPoint = Vector2.new(0.5, 0.5)
	popup.BackgroundTransparency = 1
	popup.Text = string.format("+$%d", math.floor(delta))
	popup.TextColor3 = Color3.fromRGB(100, 255, 145)
	popup.TextStrokeColor3 = Color3.fromRGB(15, 25, 18)
	popup.TextStrokeTransparency = 0.2
	popup.TextScaled = true
	popup.Font = Enum.Font.GothamBold
	popup.Parent = gui

	local tween = TweenService:Create(
		popup,
		TweenInfo.new(0.95, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Position = popup.Position - UDim2.fromOffset(0, 70),
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		}
	)
	tween:Play()
	tween.Completed:Connect(function()
		popup:Destroy()
	end)
end

function FeedbackController.showGlobalBanner(
	title: string,
	subtitle: string,
	accentColor: Color3,
	holdSeconds: number?
): ()
	local gui = _ensureFxGui()

	-- am Handy kleiner und direkt unter der Titan-Leiste, damit Figur und Knoepfe frei bleiben
	local camera = Workspace.CurrentCamera
	local small = camera ~= nil and camera.ViewportSize.Y < 500
	local banner = Instance.new("Frame")
	banner.Size = if small then UDim2.fromOffset(330, 48) else UDim2.fromOffset(440, 66)
	banner.Position = UDim2.new(0.5, 0, 0, -80)
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	banner.BackgroundTransparency = 0.1
	banner.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = banner

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentColor
	stroke.Thickness = 2.5
	stroke.Parent = banner

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0.52, 0)
	titleLbl.Position = UDim2.fromOffset(10, 4)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = accentColor
	titleLbl.TextScaled = true
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.Parent = banner

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -20, 0.4, 0)
	subLbl.Position = UDim2.new(0, 10, 0.54, 0)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subtitle
	subLbl.TextColor3 = Color3.fromRGB(235, 240, 245)
	subLbl.TextScaled = true
	subLbl.Font = Enum.Font.Gotham
	subLbl.Parent = banner

	TweenService:Create(
		banner,
		TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = UDim2.new(0.5, 0, 0, if small then 48 else 96) }
	):Play()

	task.delay(holdSeconds or 3.5, function()
		if not banner.Parent then
			return
		end
		local out = TweenService:Create(
			banner,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(0.5, 0, 0, -80) }
		)
		out:Play()
		out.Completed:Connect(function()
			banner:Destroy()
		end)
	end)
end

function FeedbackController.init(): ()
	_ensureFxGui()

	RunService:BindToRenderStep(
		"ScrapTitanCameraShake",
		Enum.RenderPriority.Camera.Value + 1,
		function()
			local camera = Workspace.CurrentCamera
			if not camera then
				return
			end
			local now = os.clock()
			if now < _shakeEndTime and _shakeAmplitude > 0.01 then
				local remainingRatio = (_shakeEndTime - now) / _shakeDuration
				local mag = _shakeAmplitude * math.clamp(remainingRatio, 0, 1)
				local offset = Vector3.new(
					_rng:NextNumber(-mag, mag),
					_rng:NextNumber(-mag, mag),
					_rng:NextNumber(-mag * 0.5, mag * 0.5)
				)
				camera.CFrame = camera.CFrame * CFrame.new(offset)
			else
				_shakeAmplitude = 0
			end
		end
	)

	Remotes.get("CutFeedback").OnClientEvent:Connect(function(targetPart: unknown)
		if FeatureFlags.NEW_CUT then
			return
		end
		FeedbackController.playSfx("CUT_TICK")
		FeedbackController.shake(0.16, 0.12)
		if typeof(targetPart) == "Instance" and targetPart:IsA("BasePart") then
			FeedbackController.flashPart(targetPart)
		end
	end)

	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		local carried = #payload.carriedItems
		if
			FeatureFlags.NEW_CUT
			and _lastCarried > 0
			and carried == 0
			and _lastKnownCash ~= nil
			and payload.cash > _lastKnownCash
		then
			_showSold(payload.cash - _lastKnownCash)
		end
		_lastCarried = carried
		if _lastKnownCash ~= nil then
			local delta = payload.cash - _lastKnownCash
			if delta >= 15 then
				FeedbackController.spawnCashPopup(delta)
				if os.clock() - BUNDLE.cashAt >= CASH_GAP then
					BUNDLE.cashAt = os.clock()
					FeedbackController.playSfx("CASH_SELL")
				end
			end
		end
		_lastKnownCash = payload.cash
		-- O76: jedes eingesammelte Teil klingt und laesst den Rucksack-Balken huepfen
		if _lastKnownWeight ~= nil and payload.currentWeight > _lastKnownWeight then
			local now = os.clock()
			if now - BUNDLE.pickupAt > 3 then
				BUNDLE.pickupCombo = 0
			end
			if now - BUNDLE.pickupAt >= PICKUP_GAP then
				BUNDLE.pickupAt = now
				BUNDLE.pickupCombo = math.min(BUNDLE.pickupCombo + 1, 6)
				-- ein weicher Ton, leicht steigend mit der Menge
				local spec = Sounds.SLOTS.SCRAP_PICKUP
				_playRawSfx(
					spec.id,
					spec.volume * 0.7,
					spec.pitch + 0.06 * BUNDLE.pickupCombo,
					spec.maxSeconds
				)
			end
			local bag = _findHud("Bag")
			if bag then
				_bump(bag, 1.18)
			end
		end
		_lastKnownWeight = payload.currentWeight
	end)

	Remotes.get("ServerEventBanner").OnClientEvent
		:Connect(function(payload: Remotes.ServerEventBannerPayload)
			if payload.active then
				FeedbackController.playSfx("MYTHIC_DROP")
				FeedbackController.showGlobalBanner(
					"SERVER-WEITES 2× EVENT!",
					string.format(
						"Gezündet von %s — 2× Luck & 2× Overcharge!",
						payload.triggeredBy
					),
					Color3.fromRGB(255, 215, 65)
				)
			end
		end)

	Remotes.get("TitanImpact").OnClientEvent:Connect(function(payload: Remotes.TitanImpactPayload)
		FeedbackController.playSfx("TITAN_IMPACT")
		FeedbackController.shake(1.15, 1.0)
		-- wartet, bis die Beute-Uebersicht weg ist
		-- erst hier laden: PopupQueue laedt UiTheme und UiTheme laedt dieses Modul
		local popups = require(script.Parent:WaitForChild("PopupQueue")) :: any
		popups.push(2, function()
			FeedbackController.showGlobalBanner(
				string.format(
					"NEUER TITAN: %s",
					(string.upper(payload.titanName):gsub("^MK%-[IVX]+ ", ""))
				),
				"Schneide ihn in Stücke!",
				payload.accentColor,
				1.6
			)
		end)

		-- Schockwellen-Ring & Staubwolke am Einschlagpunkt
		local ring = Instance.new("Part")
		ring.Name = "TitanImpactRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(0.6, 10, 10)
		ring.CFrame = CFrame.new(payload.position + Vector3.new(0, 0.8, 0))
			* CFrame.Angles(0, 0, math.rad(90))
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.Material = Enum.Material.Neon
		ring.Color = payload.accentColor
		ring.Transparency = 0.65
		ring.Parent = Workspace

		local dust = Instance.new("ParticleEmitter")
		dust.Color = ColorSequence.new(Color3.fromRGB(160, 155, 145))
		dust.Size = NumberSequence.new(4, 10)
		dust.Lifetime = NumberRange.new(0.8, 1.4)
		dust.Rate = 0
		dust.Speed = NumberRange.new(18, 38)
		dust.Parent = ring
		dust:Emit(45)

		local t = TweenService:Create(
			ring,
			TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(0.4, 70, 70), Transparency = 1 }
		)
		t:Play()
		t.Completed:Connect(function()
			ring:Destroy()
		end)
	end)

	Remotes.get("WorldEventPulse").OnClientEvent
		:Connect(function(payload: Remotes.WorldEventPulsePayload)
			local ring = Instance.new("Part")
			ring.Name = "WorldEventPulseRing"
			ring.Shape = Enum.PartType.Cylinder
			ring.Anchored = true
			ring.CanCollide = false
			ring.CanQuery = false
			ring.Material = Enum.Material.Neon
			ring.Color = payload.color
			ring.Parent = Workspace

			if payload.kind == "MeteorWarn" then
				ring.Size = Vector3.new(0.4, payload.radius * 2, payload.radius * 2)
				ring.CFrame = CFrame.new(payload.position) * CFrame.Angles(0, 0, math.rad(90))
				ring.Transparency = 0.45
				task.delay(2.2, function()
					if ring.Parent then
						ring:Destroy()
					end
				end)
			elseif payload.kind == "MeteorImpact" or payload.kind == "TitanCollapse" then
				FeedbackController.playSfx("TITAN_IMPACT")
				FeedbackController.shake(0.8, 0.55)
				ring.Size = Vector3.new(0.5, 6, 6)
				ring.CFrame = CFrame.new(payload.position) * CFrame.Angles(0, 0, math.rad(90))
				ring.Transparency = 0.2
				local tw = TweenService:Create(ring, TweenInfo.new(0.65), {
					Size = Vector3.new(0.4, payload.radius * 2.5, payload.radius * 2.5),
					Transparency = 1,
				})
				tw:Play()
				tw.Completed:Connect(function()
					ring:Destroy()
				end)
			elseif payload.kind == "ReactorShockwave" then
				FeedbackController.playSfx("REACTOR_PULSE")
				FeedbackController.shake(0.45, 0.35)
				ring.Size = Vector3.new(0.6, 8, 8)
				ring.CFrame = CFrame.new(payload.position) * CFrame.Angles(0, 0, math.rad(90))
				ring.Transparency = 0.2
				local tw = TweenService:Create(ring, TweenInfo.new(0.9), {
					Size = Vector3.new(0.4, payload.radius * 2, payload.radius * 2),
					Transparency = 1,
				})
				tw:Play()
				tw.Completed:Connect(function()
					ring:Destroy()
				end)
			else
				ring:Destroy()
			end
		end)

	local function _connectHazardDeathFx(remote: Instance): ()
		if remote:IsA("RemoteEvent") then
			remote.OnClientEvent:Connect(function(kind: unknown)
				local kindStr = if type(kind) == "string" then kind else "LAVA"
				FeedbackController.triggerHazardDeathFeedback(kindStr)
			end)
		end
	end

	local function _connectHangarUpgradeFx(remote: Instance): ()
		if remote:IsA("RemoteEvent") then
			remote.OnClientEvent:Connect(function()
				FeedbackController.triggerHangarUpgradeFeedback()
			end)
		end
	end

	local function _connectBossTelegraphFx(remote: Instance): ()
		if remote:IsA("RemoteEvent") then
			remote.OnClientEvent:Connect(function(payload: unknown)
				local kind: string? = if type(payload) == "table"
						and type((payload :: any).kind) == "string"
					then (payload :: any).kind
					else nil
				FeedbackController.playBossTelegraphSiren(kind)
			end)
		end
	end

	local function _connectHypeFanfareFx(remote: Instance): ()
		if remote:IsA("RemoteEvent") then
			remote.OnClientEvent:Connect(function()
				FeedbackController.playHypeFanfare()
			end)
		end
	end

	local lastCounterUntil = 0
	Workspace:GetAttributeChangedSignal("BossCounterWindowUntil"):Connect(function()
		local val = Workspace:GetAttribute("BossCounterWindowUntil")
		if type(val) == "number" and val > os.clock() and val > lastCounterUntil + 0.2 then
			lastCounterUntil = val
			FeedbackController.playCounterWindowPunch()
		end
	end)

	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if remotesFolder then
		local remoteHandlers: { [string]: (Instance) -> () } = {
			HazardDeathFx = _connectHazardDeathFx,
			HangarUpgradeFx = _connectHangarUpgradeFx,
			BossTelegraphFx = _connectBossTelegraphFx,
			HangarHypeFx = _connectHypeFanfareFx,
			CoreExtractionCelebration = _connectHypeFanfareFx,
		}
		for remoteName, handler in pairs(remoteHandlers) do
			local existing = remotesFolder:FindFirstChild(remoteName)
			if existing then
				handler(existing)
			end
		end
		remotesFolder.ChildAdded:Connect(function(child: Instance)
			local handler = remoteHandlers[child.Name]
			if handler then
				handler(child)
			end
		end)
	end
end

return FeedbackController
