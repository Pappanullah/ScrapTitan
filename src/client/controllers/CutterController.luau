--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local CutFeelV2 = require(script.Parent:WaitForChild("CutFeelV2"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local CutterController = {}

local _localPlayer = Players.LocalPlayer
local _keyCutting = false
local _mobileCutting = false
local _hadTarget = false
-- ein ganz kurzes Antippen zaehlt bis zu diesem Zeitpunkt als ein Schnitt
local _tapUntil = 0
local _currentTarget: BasePart? = nil
local _lastCutSent = 0
local _hitComboCount = 0
local _lastHitComboTime = 0
local _highlight: Highlight? = nil

local HEAT_RISE_PER_SEC = 24
local HEAT_COOL_PER_SEC = 28
local SWEETSPOT_MIN = 75
local SWEETSPOT_MAX = 92
local OVERDRIVE_HEAT_DROP = 40
local JAM_DURATION = 1.8

local _heat = 0
local _jamUntil = 0
local _flashUntil = 0
local _flashText = ""
local _flashColor = Color3.fromRGB(60, 235, 255)
local _cutPulseUntil = 0

local TIER_OUTLINE_COLORS: { [number]: Color3 } = {
	[1] = Color3.fromRGB(255, 195, 70),
	[2] = Color3.fromRGB(255, 155, 50),
	[3] = Color3.fromRGB(80, 240, 255),
	[4] = Color3.fromRGB(235, 95, 255),
}

local _heatButton: TextButton? = nil
local _heatFill: Frame? = nil
local _heatLabel: TextLabel? = nil
local _heatStroke: UIStroke? = nil

local function _isValidTarget(part: Instance?): boolean
	if not part or not part:IsA("BasePart") then
		return false
	end
	if
		part:GetAttribute("IsBreakGroup") == true
		or part:GetAttribute("IsHarbourBoss") == true
		or part:GetAttribute("IsSprinter") == true
		or part:GetAttribute("IsZoneEnemy") == true
		or part:GetAttribute("IsZoneBoss") == true
		or part:GetAttribute("IsShieldPylon") == true
	then
		return true
	end
	if part:GetAttribute("IsTitanCore") == true and part:GetAttribute("CoreLocked") ~= true then
		return true
	end
	return false
end

-- Die Zielliste wird abseits der Bild-Schleife gesammelt (kein GetDescendants in RenderStepped).
local CANDIDATE_REFRESH = 0.25
local _candidates: { BasePart } = {}
local TARGET_CONTAINERS = {
	"ActiveTitan",
	"TitanShieldPylons",
	"HarbourBoss",
	"ScrapSprinter",
	"ZoneEnemies",
	"ZoneBosses",
}

local function _refreshCandidates(): ()
	local list: { BasePart } = {}
	for _, name in TARGET_CONTAINERS do
		local container = Workspace:FindFirstChild(name)
		if container then
			for _, desc in container:GetDescendants() do
				if _isValidTarget(desc) then
					table.insert(list, desc :: BasePart)
				end
			end
		end
	end
	_candidates = list
end

-- Abstand bis zur Oberflaeche, nicht bis zur Mitte: grosse Teile ueber dem Kopf zaehlen mit
local function _reachDistance(part: BasePart, from: Vector3): number
	local point = part.CFrame:PointToObjectSpace(from)
	local half = part.Size * 0.5
	local closest = Vector3.new(
		math.clamp(point.X, -half.X, half.X),
		math.clamp(point.Y, -half.Y, half.Y),
		math.clamp(point.Z, -half.Z, half.Z)
	)
	return (point - closest).Magnitude
end

local function _inReach(part: BasePart, from: Vector3): boolean
	return _reachDistance(part, from) <= TitanConfig.MAX_CUT_REACH
end

-- Teile hinter dem Ruecken waehlen wir nur, wenn sonst nichts da ist: sonst schiesst der Strahl quer durchs Bild
local function _inView(part: BasePart): boolean
	local camera = Workspace.CurrentCamera
	if not camera then
		return true
	end
	local _, onScreen = camera:WorldToViewportPoint(part.Position)
	return onScreen
end

local function _findBestTarget(): BasePart?
	local character = _localPlayer.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return nil
	end

	-- wer gerade auf einen Schwachpunkt drueckt, bleibt auf diesem Teil
	local locked = if FeatureFlags.CUT_V2 then CutFeelV2.getLockedTarget() else nil
	if locked and _isValidTarget(locked) and _inReach(locked, hrp.Position) then
		return locked
	end

	local filterInstances: { Instance } = {}
	for _, name in TARGET_CONTAINERS do
		local container = Workspace:FindFirstChild(name)
		if container then
			table.insert(filterInstances, container)
		end
	end
	if #filterInstances == 0 then
		return nil
	end

	local camera = Workspace.CurrentCamera
	if camera then
		local viewport = camera.ViewportSize
		local unitRay = camera:ViewportPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = filterInstances

		local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 120, params)
		if result and _isValidTarget(result.Instance) then
			local hitPart = result.Instance :: BasePart
			if _inReach(hitPart, hrp.Position) then
				return hitPart
			end
		end
	end

	-- Zielhilfe: beim bisherigen Teil bleiben, damit die Schwachpunkte nicht springen
	local current = _currentTarget
	if
		FeatureFlags.CUT_V2
		and current
		and current:IsDescendantOf(Workspace)
		and _isValidTarget(current)
		and _inReach(current, hrp.Position)
		and _inView(current)
	then
		return current
	end

	-- Fallback: nächstgelegenes gültiges Teil in Reichweite
	local bestPart: BasePart? = nil
	local bestDist = math.huge

	for _, candidate in _candidates do
		if candidate:IsDescendantOf(Workspace) and _isValidTarget(candidate) then
			local dist = _reachDistance(candidate, hrp.Position)
			local score = if _inView(candidate) then dist else dist + 1000
			if dist <= TitanConfig.MAX_CUT_REACH and score <= bestDist then
				bestDist = score
				bestPart = candidate
			end
		end
	end

	return bestPart
end

local function _updateHighlight(target: BasePart?): ()
	if not _highlight then
		local h = Instance.new("Highlight")
		h.Name = "CutterTargetHighlight"
		h.FillColor = Color3.fromRGB(255, 195, 70)
		h.FillTransparency = 0.65
		h.OutlineColor = Color3.fromRGB(255, 235, 130)
		h.OutlineTransparency = 0.45 -- voll deckend zog er Linien ueber das Bild
		h.Parent = _localPlayer:WaitForChild("PlayerGui")
		_highlight = h
	end

	local h = _highlight :: Highlight
	if target then
		local now = os.clock()
		local pulsing = now < _cutPulseUntil
		local tierAttr = _localPlayer:GetAttribute("ExoCutterTier")
		local tier = if typeof(tierAttr) == "number"
			then math.clamp(math.floor(tierAttr), 1, 4)
			else 1
		local inSweetspot = _heat >= SWEETSPOT_MIN and _heat <= SWEETSPOT_MAX
		local outlineCol = if inSweetspot
			then Color3.fromRGB(80, 235, 255)
			else (TIER_OUTLINE_COLORS[tier] or TIER_OUTLINE_COLORS[1])
		h.OutlineColor = outlineCol
		h.FillColor = outlineCol
		h.FillTransparency = if FeatureFlags.NEW_CUT then 1 elseif pulsing then 0.55 else 0.88
		h.Adornee = target
		h.Enabled = true
	else
		h.Adornee = nil
		h.Enabled = false
	end
end

local _cutButton: TextButton? = nil
-- weiter weg vom Titan gibt es nichts zu schneiden: dann nimmt der Knopf keinen Platz weg
local CUT_BUTTON_RANGE = 60
local _cutNear: boolean? = nil
-- Kamera im Becken: mindestens so weit weg (Studs); danach wieder der Wert des Spiels
local PIT_ZOOM_RANGE = 40
local PIT_MIN_ZOOM = 28
local _pitZoomOn = false
local _normalMinZoom = _localPlayer.CameraMinZoomDistance

local function _updateCutVisibility(button: TextButton, hasTarget: boolean): ()
	local character = _localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local near = hasTarget or _keyCutting or _mobileCutting
	if not near and root and root:IsA("BasePart") then
		local offset = root.Position - TitanConfig.PIT_CENTER
		near = Vector2.new(offset.X, offset.Z).Magnitude < CUT_BUTTON_RANGE
	end
	-- im Titan-Becken steht die Kamera weiter weg, sonst sieht man nur Beine und Ausschnitte
	local inPit = false
	if root and root:IsA("BasePart") then
		local offset = root.Position - TitanConfig.PIT_CENTER
		inPit = Vector2.new(offset.X, offset.Z).Magnitude < PIT_ZOOM_RANGE
	end
	if inPit ~= _pitZoomOn then
		_pitZoomOn = inPit
		_localPlayer.CameraMinZoomDistance = if inPit then PIT_MIN_ZOOM else _normalMinZoom
	end
	-- nur beim Wechsel setzen: wer den Knopf sonst versteckt, behaelt das letzte Wort
	if near ~= _cutNear then
		_cutNear = near
		button.Visible = near
	end
end
local _cutState: string? = nil

-- Knopfbild toenen (das Bild ersetzt die Hintergrundfarbe): bereit weiss, wartend gedimmt, zu weit rot
local function _tintCut(button: TextButton, state: string): ()
	local skin = button:FindFirstChild("Skin")
	if skin and skin:IsA("ImageLabel") then
		skin.ImageColor3 = if state == "far"
			then Color3.fromRGB(255, 120, 110)
			elseif state == "idle" then Color3.fromRGB(190, 190, 200)
			else Color3.new(1, 1, 1)
	end
end
local _denyUntil = 0

local function _findCutButton(): TextButton?
	if _cutButton and _cutButton.Parent then
		return _cutButton
	end
	local hud = _localPlayer:FindFirstChild("PlayerGui")
	hud = hud and hud:FindFirstChild("ScrapTitanMainHud")
	local found = hud and hud:FindFirstChild("CutButton")
	_cutButton = if found and found:IsA("TextButton") then found else nil
	return _cutButton
end

-- wer schon am Titan steht, muss nicht naeher, sondern auf die naechste Seite
local function _farText(): string
	local character = _localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local offset = root.Position - TitanConfig.PIT_CENTER
		if Vector2.new(offset.X, offset.Z).Magnitude < 36 then
			return "GEH HERUM!"
		end
	end
	return "NÄHER RAN!"
end

-- Farbe des Schneide-Knopfs je Zustand: Spielzeug-Stil rot (bereit), matt (nichts da), orange (zu weit)
local function _cutColor(state: string): Color3
	local ToyUi = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("ToyUi"))
	if ToyUi.on() then
		if state == "far" then
			return ToyUi.TONES.orange.mid
		end
		local red = ToyUi.TONES.red.mid
		return if state == "idle" then red:Lerp(ToyUi.TONES.gray.mid, 0.5) else red
	end
	if state == "far" then
		return UiTheme.COLORS.ACCENT_DANGER
	end
	local amber = UiTheme.COLORS.ACCENT_AMBER
	return if state == "idle" then amber:Lerp(UiTheme.COLORS.BG_PANEL, 0.55) else amber
end

local function _updateCutButton(hasTarget: boolean, now: number): ()
	local button = _findCutButton()
	if not button or now < _denyUntil then
		return
	end
	_updateCutVisibility(button, hasTarget)
	-- wer zu weit weg drueckt, liest das, solange er drueckt
	local state = if hasTarget
		then "ready"
		elseif _keyCutting or _mobileCutting then "far"
		else "idle"
	if _cutState == state then
		return
	end
	_cutState = state
	_tintCut(button, state)
	if state == "far" then
		button.Text = _farText()
		button.BackgroundColor3 = _cutColor(state)
		return
	end
	button.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Touch
		then "SCHNEIDEN"
		else "SCHNEIDEN [E]"
	button.BackgroundColor3 = _cutColor(state)
end

-- Druecken ohne Teil in Reichweite darf nie stumm bleiben
local function _denyNoTarget(): ()
	local now = os.clock()
	local button = _findCutButton()
	if _currentTarget or not button or now < _denyUntil then
		return
	end
	_denyUntil = now + 1.2
	_cutState = nil
	button.Text = _farText()
	button.BackgroundColor3 = _cutColor("far")
	_tintCut(button, "far")
	FeedbackController.playSfx("UI_CLICK")
	local home = button.Position
	for step = 1, 4 do
		task.delay((step - 1) * 0.05, function()
			button.Position = if step == 4
				then home
				else home + UDim2.fromOffset(if step % 2 == 1 then 8 else -8, 0)
		end)
	end
end

function CutterController.setMobileCutting(active: boolean): ()
	if active then
		_denyNoTarget()
	end
	_mobileCutting = active
	if active then
		_tapUntil = os.clock() + 0.25
	end
end

function CutterController.getCurrentTarget(): BasePart?
	return _currentTarget
end

local function _isJammed(now: number): boolean
	return now < _jamUntil or (FeatureFlags.CUT_V2 and CutFeelV2.isJammed())
end

function CutterController.isCutting(): boolean
	return not _isJammed(os.clock()) and (_keyCutting or _mobileCutting) and _currentTarget ~= nil
end

local function _tryTriggerOverdrive(): ()
	if FeatureFlags.CUT_V2 then
		return
	end
	local now = os.clock()
	if now < _jamUntil then
		return
	end
	if _heat >= SWEETSPOT_MIN and _heat <= SWEETSPOT_MAX then
		Remotes.get("CutterOverdrive"):FireServer()
		FeedbackController.impactPunch(1.15)
		_heat = math.max(0, _heat - OVERDRIVE_HEAT_DROP)
		_flashUntil = now + 1.1
		_flashText = "OVERDRIVE 3×!"
		_flashColor = Color3.fromRGB(60, 235, 255)
	end
end

local function _ensureHeatGui(): ()
	if _heatButton then
		return
	end
	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "ScrapTitanHeatGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = playerGui

	local barBtn = Instance.new("TextButton")
	barBtn.Name = "HeatBarButton"
	barBtn.AnchorPoint = Vector2.new(0.5, 0)
	barBtn.Position = UDim2.new(0.5, 0, 0.5, 36)
	barBtn.Size = UDim2.fromOffset(186, 20)
	barBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	barBtn.BackgroundTransparency = 0.2
	barBtn.BorderSizePixel = 0
	barBtn.AutoButtonColor = false
	barBtn.Text = ""
	barBtn.Visible = false
	barBtn.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = barBtn

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
	stroke.Color = Color3.fromRGB(70, 82, 102)
	stroke.Parent = barBtn

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Color3.fromRGB(255, 165, 55)
	fill.BorderSizePixel = 0
	fill.ZIndex = 1
	fill.Parent = barBtn

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 6)
	fillCorner.Parent = fill

	local sweetspot = Instance.new("Frame")
	sweetspot.Name = "Sweetspot"
	sweetspot.Position = UDim2.fromScale(SWEETSPOT_MIN / 100, 0)
	sweetspot.Size = UDim2.fromScale((SWEETSPOT_MAX - SWEETSPOT_MIN) / 100, 1)
	sweetspot.BackgroundColor3 = Color3.fromRGB(255, 215, 70)
	sweetspot.BackgroundTransparency = 0.55
	sweetspot.BorderSizePixel = 0
	sweetspot.ZIndex = 2
	sweetspot.Parent = barBtn

	local label = Instance.new("TextLabel")
	label.Name = "StatusLabel"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 11
	label.TextColor3 = Color3.fromRGB(245, 248, 255)
	label.TextStrokeTransparency = 0.45
	label.Text = "HITZE 0%"
	label.ZIndex = 3
	label.Parent = barBtn

	barBtn.Activated:Connect(function()
		_tryTriggerOverdrive()
	end)

	_heatButton = barBtn
	_heatFill = fill
	_heatLabel = label
	_heatStroke = stroke
end

local function _updateHeatUi(now: number): ()
	local barBtn = _heatButton
	local fill = _heatFill
	local label = _heatLabel
	local stroke = _heatStroke
	if not barBtn or not fill or not label or not stroke then
		return
	end

	local isFlashing = now < _flashUntil
	local isJammed = now < _jamUntil
	barBtn.Visible = not FeatureFlags.NEW_HUD
		and not FeatureFlags.CUT_V2
		and (_heat > 0.5 or _currentTarget ~= nil or isFlashing or isJammed)

	fill.Size = UDim2.fromScale(math.clamp(_heat / 100, 0, 1), 1)

	if isFlashing then
		fill.BackgroundColor3 = _flashColor
		stroke.Color = _flashColor
		label.Text = _flashText
	elseif _heat >= SWEETSPOT_MIN and _heat <= SWEETSPOT_MAX then
		fill.BackgroundColor3 = Color3.fromRGB(80, 235, 255)
		stroke.Color = Color3.fromRGB(255, 215, 70)
		label.Text = string.format("[R] OVERDRIVE %.0f%%", _heat)
	elseif _heat > SWEETSPOT_MAX then
		fill.BackgroundColor3 = Color3.fromRGB(255, 85, 55)
		stroke.Color = Color3.fromRGB(255, 85, 55)
		label.Text = string.format("HITZE %.0f%%", _heat)
	else
		fill.BackgroundColor3 = Color3.fromRGB(255, 165, 55)
		stroke.Color = Color3.fromRGB(70, 82, 102)
		label.Text = string.format("HITZE %.0f%%", _heat)
	end
end

function CutterController.init(): ()
	local cutRemote = Remotes.get("CutBreakGroup")
	_ensureHeatGui()
	CutFeelV2.init(function(active: boolean)
		CutterController.setMobileCutting(active)
	end)
	task.spawn(function()
		while true do
			SafeLoop.step("CutterController", function()
				_refreshCandidates()
				task.wait(CANDIDATE_REFRESH)
			end)
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR2 then
			_keyCutting = true
			_denyNoTarget()
		elseif input.KeyCode == Enum.KeyCode.R then
			_tryTriggerOverdrive()
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR2 then
			_keyCutting = false
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local clampedDt = math.min(dt, 0.1)
		local now = os.clock()
		local target = _findBestTarget()
		_currentTarget = target
		_updateHighlight(target)
		_updateCutButton(target ~= nil, now)
		-- gehalten und die Teile in Reichweite sind weg: nicht einfach nichts tun
		if _hadTarget and not target and (_keyCutting or _mobileCutting) then
			_denyNoTarget()
		end
		_hadTarget = target ~= nil
		if FeatureFlags.CUT_V2 then
			CutFeelV2.setTarget(target)
		end

		-- O76: Knopf halten schneidet durch, ohne Ueberhitzen
		if
			CutterController.isCutting()
			and not FeatureFlags.NEW_HUD
			and not FeatureFlags.CUT_V2
		then
			_heat = math.min(100, _heat + HEAT_RISE_PER_SEC * clampedDt)
			if _heat >= 100 then
				_heat = 100
				_jamUntil = now + JAM_DURATION
				_flashUntil = now + JAM_DURATION
				_flashText = "ZU HEISS!"
				_flashColor = Color3.fromRGB(255, 65, 65)
			end
		else
			_heat = math.max(0, _heat - HEAT_COOL_PER_SEC * clampedDt)
		end

		_updateHeatUi(now)

		if not _isJammed(now) and (_keyCutting or _mobileCutting or now < _tapUntil) and target then
			if now - _lastCutSent >= TitanConfig.CUT_COOLDOWN then
				_lastCutSent = now
				_tapUntil = 0
				if now - _lastHitComboTime > 2.5 then
					_hitComboCount = 1
				else
					_hitComboCount += 1
				end
				_lastHitComboTime = now
				_cutPulseUntil = now + 0.11
				local inSweetspot = _heat >= SWEETSPOT_MIN and _heat <= SWEETSPOT_MAX
				if not FeatureFlags.NEW_CUT then
					FeedbackController.impactPunch(if inSweetspot then 0.58 else 0.45)
					FeedbackController.playComboHitSfx(_hitComboCount)
				end
				cutRemote:FireServer(
					target,
					if FeatureFlags.CUT_V2 then CutFeelV2.getAimSpot() else nil
				)
			end
		end
	end)
end

return CutterController
