--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))
local GoalArrows = require(script.Parent:WaitForChild("GoalArrows"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))
local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)

local TutorialController = {}

local _localPlayer = Players.LocalPlayer
local _latestState: Remotes.PlayerStatePayload? = nil
local _bannerFrame: Frame? = nil
local _stepLabel: TextLabel? = nil
local _beam: Beam? = nil
local _att0: Attachment? = nil
local _att1: Attachment? = nil
local _targetPart: Part? = nil
local _targetMarkerLabel: TextLabel? = nil
local _targetMarkerGui: BillboardGui? = nil
local _time = 0
local _lastStepText = ""

local function _ensureBeamTarget(): (Part, Attachment)
	if _targetPart and _targetPart.Parent and _att1 and _att1.Parent then
		return _targetPart, _att1
	end
	local p = Instance.new("Part")
	p.Name = "TutorialBeamTarget"
	p.Size = Vector3.new(1, 1, 1)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Parent = Workspace

	local a1 = Instance.new("Attachment")
	a1.Parent = p

	local bb = Instance.new("BillboardGui")
	bb.Name = "TutorialTargetMarker"
	bb.Size = UDim2.fromOffset(124, 28)
	bb.StudsOffset = Vector3.new(0, 3.5, 0)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 450
	bb.Adornee = p
	bb.Parent = p

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
	lbl.BackgroundTransparency = 0.15
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 12
	lbl.TextScaled = false
	lbl.TextColor3 = Color3.fromRGB(0, 235, 255)
	lbl.Text = "◆ ZIEL"
	lbl.Parent = bb
	Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)

	local bbStroke = Instance.new("UIStroke")
	bbStroke.Color = Color3.fromRGB(0, 235, 255)
	bbStroke.Thickness = 1.5
	bbStroke.Parent = lbl

	_targetPart = p
	_att1 = a1
	_targetMarkerGui = bb
	_targetMarkerLabel = lbl
	return p, a1
end

local function _setBeamEnabled(
	enabled: boolean,
	targetPos: Vector3?,
	color: Color3?,
	markerText: string?
): ()
	local char = _localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not enabled or not targetPos or not hrp or not hrp:IsA("BasePart") then
		if _beam then
			_beam.Enabled = false
		end
		if _targetMarkerGui then
			_targetMarkerGui.Enabled = false
		end
		GoalArrows.hide()
		return
	end

	local targetPart, a1 = _ensureBeamTarget()
	targetPart.Position = targetPos
	if _targetMarkerGui then
		_targetMarkerGui.Enabled = true
	end
	if _targetMarkerLabel then
		_targetMarkerLabel.Text = markerText or "◆ ZIEL"
		if color then
			_targetMarkerLabel.TextColor3 = color
			local st = _targetMarkerLabel:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = color
			end
		end
	end

	if not _att0 or _att0.Parent ~= hrp then
		if _att0 then
			_att0:Destroy()
		end
		local a0 = Instance.new("Attachment")
		a0.Name = "TutorialBeamOrigin"
		a0.Position = Vector3.new(0, -1.6, 0)
		a0.Parent = hrp
		_att0 = a0
	end

	if not _beam or not _beam.Parent then
		local b = Instance.new("Beam")
		b.Name = "TutorialGuideBeam"
		b.FaceCamera = true
		b.LightEmission = 1
		b.LightInfluence = 0
		b.Brightness = 2.2
		b.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		b.TextureLength = 3.5
		b.TextureSpeed = 3.2
		b.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.85, 0.1),
			NumberSequenceKeypoint.new(1, 0.25),
		})
		b.Width0 = 0.3
		b.Width1 = 0.4
		b.Parent = Workspace
		_beam = b
	end

	GoalArrows.show(hrp.Position, targetPos, color or Color3.fromRGB(0, 235, 255), _time)

	local b = _beam :: Beam
	b.Attachment0 = _att0
	b.Attachment1 = a1
	b.Enabled = true
	if color then
		b.Color = ColorSequence.new(color)
	end
	local pulse = 1.0 + math.sin(_time * 6) * 0.28
	b.Width0 = 0.3 * pulse
	b.Width1 = 0.4 * pulse
end

local function _findCrabPos(): Vector3?
	local folder = Workspace:FindFirstChild("HarbourBoss")
	local crab = folder and folder:FindFirstChild("SchrottKrabbe")
	local root = crab and crab:FindFirstChild("Root")
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function _findHarbourSellPos(): Vector3?
	local area = Workspace:FindFirstChild("Schrotthafen")
	local pad = area and area:FindFirstChild("HafenVerkauf", true)
	return if pad and pad:IsA("BasePart") then pad.Position else nil
end

local function _findNearestDropPos(fromPos: Vector3): Vector3?
	local dropsFolder = Workspace:FindFirstChild("WorldDrops")
	if not dropsFolder then
		return nil
	end
	local bestPos: Vector3? = nil
	-- nur, was in der Naehe liegt: die Brocken der fernen Giesserei sind kein Ziel
	local bestDist = 150
	for _, child in ipairs(dropsFolder:GetChildren()) do
		if child:IsA("BasePart") then
			local d = (child.Position - fromPos).Magnitude
			if d < bestDist then
				bestDist = d
				bestPos = child.Position
			end
		end
	end
	return bestPos
end

-- in der Giesserei zeigen die Ziele auf Brocken und Schmelzofen statt auf den fernen Titan
local function _foundryGoal(
	playerPos: Vector3,
	state: Remotes.PlayerStatePayload?
): (string?, Vector3, Color3, string)
	local area = Workspace:FindFirstChild("Giesserei")
	local pad = area and area:FindFirstChild("SmeltPad")
	local none = Vector3.zero
	if not pad or not pad:IsA("BasePart") or (pad.Position - playerPos).Magnitude > 100 then
		return nil, none, Color3.new(), ""
	end
	local ore, total = 0, 0
	if state then
		for _, item in state.carriedItems do
			if item.name == "Glutbrocken" or item.name == "Glutkern" then
				ore += 1
			end
		end
		total = state.currentWeight / math.max(state.maxWeight, 1)
	end
	local drop = _findNearestDropPos(playerPos)
	if (ore > 0 and total >= 0.8) or (ore > 0 and not drop) then
		local dist = math.round((pad.Position - playerPos).Magnitude)
		return string.format("◆ AB ZUM SCHMELZEN! (%dm)", dist),
			pad.Position,
			Color3.fromRGB(255, 160, 50),
			string.format("◆ SCHMELZEN (%dm)", dist)
	elseif drop and total < 0.8 then
		local dist = math.round((drop - playerPos).Magnitude)
		return string.format("◆ SAMMLE GLUTBROCKEN! (%dm)", dist),
			drop,
			Color3.fromRGB(255, 195, 55),
			string.format("◆ GLUT (%dm)", dist)
	end
	return nil, none, Color3.new(), ""
end

-- waehrend der Schild an ist, zaehlt nur eins: die Kristalle
local function _findNearestPylonPos(fromPos: Vector3): Vector3?
	local folder = Workspace:FindFirstChild("TitanShieldPylons")
	if not folder or fromPos.Z < -340 then
		return nil
	end
	local best: Vector3? = nil
	local bestDist = math.huge
	for _, model in folder:GetChildren() do
		local crystal = model:FindFirstChild("PylonCrystal")
		if crystal and crystal:IsA("BasePart") then
			local d = (crystal.Position - fromPos).Magnitude
			if d < bestDist then
				best, bestDist = crystal.Position, d
			end
		end
	end
	return best
end

-- schneidbare Teile, abseits der Bild-Schleife gesammelt
local _cutParts: { BasePart } = {}

local function _refreshCutParts(): ()
	local list: { BasePart } = {}
	local titan = Workspace:FindFirstChild("ActiveTitan")
	if titan then
		for _, part in titan:GetDescendants() do
			if part:IsA("BasePart") and part:GetAttribute("IsBreakGroup") == true then
				table.insert(list, part)
			end
		end
	end
	_cutParts = list
end

local function _findActiveTitanPos(from: Vector3): Vector3
	-- Der Pfeil zeigt auf das naechste Teil, nicht auf die Mitte: dort ist nichts erreichbar
	local best: Vector3? = nil
	local bestDist = math.huge
	for _, part in _cutParts do
		local hp = part:GetAttribute("Hp")
		if part.Parent and type(hp) == "number" and hp > 0 then
			local flat = Vector3.new(part.Position.X, from.Y, part.Position.Z)
			local dist = (flat - from).Magnitude
			if dist < bestDist then
				best, bestDist = flat, dist
			end
		end
	end
	if best then
		return best
	end
	-- Nur das echte Titan-Modell: "TitanCoreExtractionPod" am Dock heisst aehnlich
	local titan = Workspace:FindFirstChild("ActiveTitan")
	if titan and titan:IsA("Model") then
		return titan:GetPivot().Position
	end
	return TitanConfig.PIT_CENTER + Vector3.new(0, 6, 0)
end

local function _findSellZonePos(dockIndex: number): Vector3?
	-- O76: gemeinsamer Trichter auf der Insel
	local island = Workspace:FindFirstChild("ScrapIsland")
	local funnel = island and island:FindFirstChild("SellPad")
	if funnel and funnel:IsA("BasePart") then
		return funnel.Position
	end
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if not arena or dockIndex <= 0 then
		return nil
	end
	local dockModel = arena:FindFirstChild("Dock_" .. tostring(dockIndex))
	if not dockModel then
		return nil
	end
	local sellZone = dockModel:FindFirstChild("SellZone")
	if sellZone and sellZone:IsA("BasePart") then
		return sellZone.Position + Vector3.new(0, 1.5, 0)
	end
	return nil
end

local function _spawnConfettiBurst(): ()
	local char = _localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "TutorialConfetti"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 220, 60)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(80, 245, 140)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 225, 255)),
	})
	emitter.Size = NumberSequence.new(0.45, 0.15)
	emitter.Lifetime = NumberRange.new(1.2, 2.2)
	emitter.Speed = NumberRange.new(14, 26)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, -24, 0)
	emitter.Rate = 0
	emitter.Parent = hrp
	emitter:Emit(75)

	task.delay(3, function()
		if emitter.Parent then
			emitter:Destroy()
		end
	end)
end

function TutorialController.init(): ()
	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("ScrapTitanTutorialGui")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "ScrapTitanTutorialGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.Parent = playerGui

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = gui
	local function _updateScale(): ()
		local cam = Workspace.CurrentCamera
		local w = if cam then cam.ViewportSize.X else 1280
		uiScale.Scale = 1.0
		local _ = w
	end
	_updateScale()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(_updateScale)
	end

	local banner = Instance.new("Frame")
	banner.Name = "TutorialBanner"
	banner.Size = UDim2.fromOffset(440, 48)
	banner.Position = UDim2.new(0.5, -220, 0, 96)
	if FeatureFlags.NEW_HUD then
		-- unten zwischen Stick und Knoepfen, damit der Titan frei bleibt
		banner.Size = UDim2.fromOffset(320, 48)
		-- am PC liegen SHOP und MEHR unten links: Zeile darueber, damit nichts verdeckt wird
		local touch = game:GetService("UserInputService").PreferredInput
			== Enum.PreferredInput.Touch
		banner.Position = if touch
			then UDim2.new(0.5, -160, 1, -66)
			else UDim2.new(0.5, -186, 1, -112)
	end
	banner.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	banner.BackgroundTransparency = 0.06
	banner.Visible = true
	banner.Parent = gui
	UiTheme.stylePanel(banner, UiTheme.COLORS.CYAN, 10)
	_bannerFrame = banner

	local bannerScale = Instance.new("UIScale")
	bannerScale.Scale = 0.9
	bannerScale.Parent = banner
	TweenService
		:Create(bannerScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		})
		:Play()

	local bannerStroke = banner:FindFirstChildOfClass("UIStroke")
	if bannerStroke then
		TweenService:Create(
			bannerStroke,
			TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Transparency = 0.02 }
		):Play()
	end

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -64, 1, -4)
	label.Position = UDim2.fromOffset(12, 2)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = false
	label.TextSize = 15
	label.TextWrapped = false
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	label.Text = ""
	label.Parent = banner
	_stepLabel = label

	local skipBtn = Instance.new("TextButton")
	skipBtn.Name = "SkipButton"
	skipBtn.Size = UDim2.fromOffset(48, 48)
	skipBtn.Position = UDim2.new(1, -48, 0.5, -24)
	skipBtn.BackgroundColor3 = Color3.fromRGB(43, 53, 72)
	skipBtn.AutoButtonColor = false
	skipBtn.Font = Enum.Font.GothamBlack
	skipBtn.TextScaled = false
	skipBtn.TextSize = 18
	skipBtn.TextTruncate = Enum.TextTruncate.AtEnd
	skipBtn.TextColor3 = Color3.fromRGB(238, 243, 255)
	skipBtn.Text = "X"
	skipBtn.Parent = banner
	Instance.new("UICorner", skipBtn).CornerRadius = UDim.new(0, 6)

	local skipStroke = Instance.new("UIStroke")
	skipStroke.Color = Color3.fromRGB(98, 152, 184)
	skipStroke.Thickness = 1
	skipStroke.Transparency = 0.15
	skipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	skipStroke.Parent = skipBtn

	local skipHoverTween = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	skipBtn.MouseEnter:Connect(function()
		TweenService
			:Create(skipBtn, skipHoverTween, { BackgroundColor3 = Color3.fromRGB(56, 70, 94) })
			:Play()
		TweenService:Create(skipStroke, skipHoverTween, {
			Color = Color3.fromRGB(130, 215, 245),
			Transparency = 0,
		}):Play()
	end)
	skipBtn.MouseLeave:Connect(function()
		TweenService
			:Create(skipBtn, skipHoverTween, { BackgroundColor3 = Color3.fromRGB(43, 53, 72) })
			:Play()
		TweenService:Create(skipStroke, skipHoverTween, {
			Color = Color3.fromRGB(98, 152, 184),
			Transparency = 0.15,
		}):Play()
	end)
	UiTheme.addButtonJuice(skipBtn)

	skipBtn.Activated:Connect(function()
		Remotes.get("SkipTutorial"):FireServer()
		banner.Visible = false
		_setBeamEnabled(false, nil, nil, nil)
	end)

	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		_latestState = payload
	end)

	Remotes.get("TutorialComplete").OnClientEvent:Connect(function()
		_spawnConfettiBurst()
		FeedbackController.playSfx("CASH_SELL")
		if _bannerFrame then
			_bannerFrame.Visible = false
		end
		_setBeamEnabled(false, nil, nil, nil)
	end)

	task.spawn(function()
		while true do
			_refreshCutParts()
			task.wait(0.5)
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		_time += dt
		if not _bannerFrame or not _stepLabel then
			return
		end

		local state = _latestState
		local step = if state then (state.onboardingStep or 0) else 0
		-- wegdruecken erst nach dem ersten Verkauf, sonst ist die einzige Anleitung weg
		local skip = _bannerFrame:FindFirstChild("SkipButton")
		if skip and skip:IsA("TextButton") then
			skip.Visible = step >= 3
		end
		local char = _localPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local playerPos = if hrp and hrp:IsA("BasePart") then hrp.Position else Vector3.zero
		local foundryText, foundryPos, foundryColor, foundryLabel = _foundryGoal(playerPos, state)
		if foundryText then
			_bannerFrame.Visible = true
			_setBeamEnabled(true, foundryPos, foundryColor, foundryLabel)
			if _stepLabel.Text ~= foundryText then
				_stepLabel.Text = foundryText
			end
			return
		end
		local pylonPos = _findNearestPylonPos(playerPos)

		if step >= 4 and not pylonPos then
			_bannerFrame.Visible = false
			_setBeamEnabled(false, nil, nil, nil)
			return
		end

		_bannerFrame.Visible = true
		if pylonPos then
			local dist = math.round((pylonPos - playerPos).Magnitude)
			local goal = string.format("◆ SCHNEIDE DIE KRISTALLE! (%dm)", dist)
			_setBeamEnabled(
				true,
				pylonPos,
				Color3.fromRGB(190, 110, 255),
				string.format("◆ KRISTALL (%dm)", dist)
			)
			if _stepLabel.Text ~= goal then
				_stepLabel.Text = goal
			end
			return
		end

		local nextText = ""
		local carryingCore = _localPlayer:GetAttribute("CarryingCore") == true
		-- im Hafen zeigen die Ziele auf Krabbe und Hafen-Verkauf statt 500 Studs weit weg
		local harbour = playerPos.Z < -340
		if step < 2 then
			local titanPos = _findActiveTitanPos(playerPos)
			local crabPos = if harbour then _findCrabPos() else nil
			if crabPos then
				titanPos = crabPos
			end
			local dist = math.round((titanPos - playerPos).Magnitude)
			local key = if game:GetService("UserInputService").PreferredInput
					== Enum.PreferredInput.Touch
				then ""
				else " [E]"
			nextText = string.format(
				if crabPos
					then "◆ SCHNEIDE DIE KRABBE!%s (%dm)"
					else "◆ SCHNEIDE DEN TITAN!%s (%dm)",
				key,
				dist
			)
			_setBeamEnabled(
				true,
				titanPos,
				Color3.fromRGB(0, 235, 255),
				string.format("◆ TITAN (%dm)", dist)
			)
		elseif step == 2 then
			-- erst bei fast voller Tasche zum Verkauf schicken
			if (not carryingCore) and state and state.currentWeight < state.maxWeight * 0.8 then
				local dropPos = _findNearestDropPos(playerPos) or _findActiveTitanPos(playerPos)
				local dist = math.round((dropPos - playerPos).Magnitude)
				nextText = string.format(
					"◆ SAMMLE SCHROTT %d/%d (%dm)",
					math.floor(state.currentWeight),
					math.floor(state.maxWeight),
					dist
				)
				_setBeamEnabled(
					true,
					dropPos,
					Color3.fromRGB(255, 195, 55),
					string.format("◆ LOOT (%dm)", dist)
				)
			else
				local sellPos = if state then _findSellZonePos(state.dockIndex) else nil
				if harbour then
					sellPos = _findHarbourSellPos() or sellPos
				end
				if sellPos then
					local dist = math.round((sellPos - playerPos).Magnitude)
					nextText = string.format("◆ AB ZUM VERKAUF! (%dm)", dist)
					_setBeamEnabled(
						true,
						sellPos,
						Color3.fromRGB(70, 255, 120),
						string.format("◆ VERKAUF (%dm)", dist)
					)
				else
					nextText = "◆ AB ZUM VERKAUF!"
					_setBeamEnabled(false, nil, nil, nil)
				end
			end
		elseif step == 3 then
			nextText = "◆ MACH DICH STÄRKER IM SHOP"
			_setBeamEnabled(false, nil, nil, nil)
		end

		if nextText ~= _lastStepText then
			_lastStepText = nextText
			_stepLabel.Text = nextText
		end
	end)
end

return TutorialController
