--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local BossCinematicController = {}

local LETTERBOX_HEIGHT = 46
local INTRO_HOLD_SECONDS = 2.2
local INTRO_IN_SECONDS = 0.32
local INTRO_OUT_SECONDS = 0.36
local DEFAULT_FOV = 70
local INTRO_ZOOM_FOV = 63
local TITAN_FALL_SECONDS = 0.95
local SHADOW_WARNING_SECONDS = 3
local SHADOW_TIMEOUT_SECONDS = 8
local SHADOW_Y = 1.45
local MAX_DUST_PUFFS = 20
local LOW_VFX_DUST_PUFFS = 8

local _localPlayer = Players.LocalPlayer
local _initialized = false
local _introGui: ScreenGui? = nil
local _activeIntroContainer: Frame? = nil
local _introToken = 0
local _activeFovTween: Tween? = nil

local _synergyFolder: Folder? = nil
local _activeBeams: { Beam } = {}
local _activeAttachments: { Attachment } = {}
local _synergyHeartbeat: RBXScriptConnection? = nil
local _synergyMembers: { [Player]: boolean } = {}

local _arrivalShadow: Part? = nil
local _arrivalShadowTween: Tween? = nil
local _arrivalToken = 0
local _dustPuffs: { Part } = {}

local function _ensureIntroGui(): ScreenGui
	if _introGui and _introGui.Parent then
		return _introGui
	end
	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("ScrapTitanBossIntroGui")
	if existing and existing:IsA("ScreenGui") then
		_introGui = existing
		return existing
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "ScrapTitanBossIntroGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 18
	gui.Parent = playerGui
	_introGui = gui
	return gui
end

local function _ensureSynergyFolder(): Folder
	if _synergyFolder and _synergyFolder.Parent then
		return _synergyFolder
	end
	local existing = Workspace:FindFirstChild("ClientSynergyBeams")
	if existing and existing:IsA("Folder") then
		_synergyFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "ClientSynergyBeams"
	folder.Parent = Workspace
	_synergyFolder = folder
	return folder
end

local function _clearSynergyBeams(): ()
	if _synergyHeartbeat then
		_synergyHeartbeat:Disconnect()
		_synergyHeartbeat = nil
	end

	for _, beam in ipairs(_activeBeams) do
		if beam.Parent then
			beam:Destroy()
		end
	end
	table.clear(_activeBeams)

	for _, attachment in ipairs(_activeAttachments) do
		if attachment.Parent then
			attachment:Destroy()
		end
	end
	table.clear(_activeAttachments)

	table.clear(_synergyMembers)

	if _synergyFolder and _synergyFolder.Parent then
		for _, child in ipairs(_synergyFolder:GetChildren()) do
			child:Destroy()
		end
	end
end

local function _playFovSweep(token: number): ()
	if _localPlayer:GetAttribute("DisableCameraShake") == true then
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	if _activeFovTween then
		_activeFovTween:Cancel()
		_activeFovTween = nil
	end

	camera.FieldOfView = DEFAULT_FOV
	local zoomIn = TweenService:Create(
		camera,
		TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ FieldOfView = INTRO_ZOOM_FOV }
	)
	_activeFovTween = zoomIn
	zoomIn:Play()

	task.delay(INTRO_HOLD_SECONDS - 0.55, function()
		if token ~= _introToken then
			return
		end
		local currentCam = Workspace.CurrentCamera
		if not currentCam then
			return
		end
		if _activeFovTween then
			_activeFovTween:Cancel()
			_activeFovTween = nil
		end
		local zoomOut = TweenService:Create(
			currentCam,
			TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ FieldOfView = DEFAULT_FOV }
		)
		_activeFovTween = zoomOut
		zoomOut:Play()
	end)
end

local function _handleBossIntro(payload: Remotes.BossIntroPayload): ()
	_introToken += 1
	local token = _introToken

	if _activeIntroContainer and _activeIntroContainer.Parent then
		_activeIntroContainer:Destroy()
		_activeIntroContainer = nil
	end

	local gui = _ensureIntroGui()
	local accentColor = payload.accentColor or Color3.fromRGB(255, 185, 65)

	FeedbackController.shake(0.55, 0.45)
	FeedbackController.playSfx("TITAN_IMPACT")
	_playFovSweep(token)

	-- O76: nur eine Ankunfts-Karte (FeedbackController), sonst sieht man den Titanen nicht
	if FeatureFlags.NEW_HUD then
		return
	end

	local container = Instance.new("Frame")
	container.Name = "BossIntroContainer"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = gui
	_activeIntroContainer = container

	-- Top cinematic letterbox bar (46px)
	local topBar = Instance.new("Frame")
	topBar.Name = "TopLetterbox"
	topBar.Size = UDim2.new(1, 0, 0, LETTERBOX_HEIGHT)
	topBar.Position = UDim2.fromOffset(0, -LETTERBOX_HEIGHT)
	topBar.BackgroundColor3 = Color3.fromRGB(8, 10, 14)
	topBar.BackgroundTransparency = 0.04
	topBar.BorderSizePixel = 0
	topBar.Parent = container

	local topAccent = Instance.new("Frame")
	topAccent.Name = "AccentLine"
	topAccent.Size = UDim2.new(1, 0, 0, 2)
	topAccent.Position = UDim2.new(0, 0, 1, -2)
	topAccent.BackgroundColor3 = accentColor
	topAccent.BackgroundTransparency = 0.15
	topAccent.BorderSizePixel = 0
	topAccent.Parent = topBar

	-- Bottom cinematic letterbox bar (46px)
	local bottomBar = Instance.new("Frame")
	bottomBar.Name = "BottomLetterbox"
	bottomBar.Size = UDim2.new(1, 0, 0, LETTERBOX_HEIGHT)
	bottomBar.Position = UDim2.fromScale(0, 1)
	bottomBar.BackgroundColor3 = Color3.fromRGB(8, 10, 14)
	bottomBar.BackgroundTransparency = 0.04
	bottomBar.BorderSizePixel = 0
	bottomBar.Parent = container

	local bottomAccent = Instance.new("Frame")
	bottomAccent.Name = "AccentLine"
	bottomAccent.Size = UDim2.new(1, 0, 0, 2)
	bottomAccent.Position = UDim2.fromOffset(0, 0)
	bottomAccent.BackgroundColor3 = accentColor
	bottomAccent.BackgroundTransparency = 0.15
	bottomAccent.BorderSizePixel = 0
	bottomAccent.Parent = bottomBar

	-- Center boss title & rarity subtitle banner
	local titleGroup = Instance.new("Frame")
	titleGroup.Name = "BossTitleGroup"
	titleGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	titleGroup.Position = UDim2.fromScale(0.5, 0.36)
	titleGroup.Size = UDim2.fromOffset(720, 114)
	titleGroup.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
	titleGroup.BackgroundTransparency = 1
	titleGroup.BorderSizePixel = 0
	titleGroup.Parent = container

	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 10)
	titleCorner.Parent = titleGroup

	local titleStroke = Instance.new("UIStroke")
	titleStroke.Color = accentColor
	titleStroke.Thickness = 2
	titleStroke.Transparency = 1
	titleStroke.Parent = titleGroup

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "BossTitle"
	titleLabel.Size = UDim2.new(1, -28, 0, 62)
	titleLabel.Position = UDim2.fromOffset(14, 10)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.Text = string.upper(payload.titanName)
	titleLabel.TextColor3 = Color3.fromRGB(248, 250, 255)
	titleLabel.TextStrokeColor3 = Color3.fromRGB(8, 10, 14)
	titleLabel.TextStrokeTransparency = 1
	titleLabel.TextTransparency = 1
	titleLabel.TextScaled = true
	titleLabel.Parent = titleGroup

	local subtitleLabel = Instance.new("TextLabel")
	subtitleLabel.Name = "BossSubtitle"
	subtitleLabel.Size = UDim2.new(1, -28, 0, 32)
	subtitleLabel.Position = UDim2.fromOffset(14, 72)
	subtitleLabel.BackgroundTransparency = 1
	subtitleLabel.Font = Enum.Font.GothamBold
	subtitleLabel.Text = string.upper(payload.rarityLabel)
	subtitleLabel.TextColor3 = accentColor
	subtitleLabel.TextStrokeColor3 = Color3.fromRGB(8, 10, 14)
	subtitleLabel.TextStrokeTransparency = 1
	subtitleLabel.TextTransparency = 1
	subtitleLabel.TextScaled = true
	subtitleLabel.Parent = titleGroup

	-- Tween in
	local inInfo = TweenInfo.new(INTRO_IN_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(topBar, inInfo, {
		Position = UDim2.fromOffset(0, 0),
	}):Play()
	TweenService:Create(bottomBar, inInfo, {
		Position = UDim2.new(0, 0, 1, -LETTERBOX_HEIGHT),
	}):Play()
	TweenService:Create(titleGroup, inInfo, {
		Position = UDim2.fromScale(0.5, 0.39),
		BackgroundTransparency = 0.28,
	}):Play()
	TweenService:Create(titleStroke, inInfo, {
		Transparency = 0.15,
	}):Play()
	TweenService:Create(titleLabel, inInfo, {
		TextTransparency = 0,
		TextStrokeTransparency = 0.15,
	}):Play()
	TweenService:Create(subtitleLabel, inInfo, {
		TextTransparency = 0,
		TextStrokeTransparency = 0.2,
	}):Play()

	-- Auto fade out after 2.2s
	task.delay(INTRO_HOLD_SECONDS, function()
		if token ~= _introToken or not container.Parent then
			return
		end
		local outInfo =
			TweenInfo.new(INTRO_OUT_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(topBar, outInfo, {
			Position = UDim2.fromOffset(0, -LETTERBOX_HEIGHT),
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(bottomBar, outInfo, {
			Position = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(topAccent, outInfo, {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(bottomAccent, outInfo, {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(titleGroup, outInfo, {
			Position = UDim2.fromScale(0.5, 0.36),
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(titleStroke, outInfo, {
			Transparency = 1,
		}):Play()
		TweenService:Create(titleLabel, outInfo, {
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		}):Play()
		local finalTween = TweenService:Create(subtitleLabel, outInfo, {
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		})
		finalTween:Play()
		finalTween.Completed:Connect(function()
			if container.Parent then
				container:Destroy()
			end
			if _activeIntroContainer == container then
				_activeIntroContainer = nil
			end
		end)
	end)
end

local function _handleCoopSynergyState(payload: Remotes.CoopSynergyPayload): ()
	_clearSynergyBeams()

	if payload.active ~= true then
		return
	end
	if type(payload.members) ~= "table" or #payload.members < 2 then
		return
	end

	local validHrps: { BasePart } = {}
	for _, member in ipairs(payload.members) do
		if typeof(member) == "Instance" and member:IsA("Player") and member.Parent then
			local character = member.Character
			local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if hrp and hrp:IsA("BasePart") then
				_synergyMembers[member] = true
				table.insert(validHrps, hrp)
			end
		end
	end

	if #validHrps < 2 then
		table.clear(_synergyMembers)
		return
	end

	local folder = _ensureSynergyFolder()
	local beamColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 70)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(85, 245, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 215, 70)),
	})
	local beamTransparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(0.5, 0.08),
		NumberSequenceKeypoint.new(1, 0.3),
	})

	for i = 1, #validHrps - 1 do
		local hrpA = validHrps[i]
		local hrpB = validHrps[i + 1]

		local att0 = Instance.new("Attachment")
		att0.Name = "SynergyTetherAttachment"
		att0.Position = Vector3.new(0, 0.4, 0)
		att0.Parent = hrpA
		table.insert(_activeAttachments, att0)

		local att1 = Instance.new("Attachment")
		att1.Name = "SynergyTetherAttachment"
		att1.Position = Vector3.new(0, 0.4, 0)
		att1.Parent = hrpB
		table.insert(_activeAttachments, att1)

		local beam = Instance.new("Beam")
		beam.Name = "SynergyTether_" .. tostring(i)
		beam.Attachment0 = att0
		beam.Attachment1 = att1
		beam.Color = beamColor
		beam.Transparency = beamTransparency
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 3
		beam.Width0 = 0.45
		beam.Width1 = 0.45
		beam.FaceCamera = true
		beam.CurveSize0 = 1.2
		beam.CurveSize1 = -1.2
		beam.Parent = folder
		table.insert(_activeBeams, beam)
	end

	local elapsed = 0
	_synergyHeartbeat = RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		local pulseWidth = 0.42 + 0.12 * math.sin(elapsed * 6.5)
		local anyInvalid = false
		for _, beam in ipairs(_activeBeams) do
			if
				not beam.Parent
				or not beam.Attachment0
				or not beam.Attachment1
				or not beam.Attachment0.Parent
				or not beam.Attachment1.Parent
			then
				anyInvalid = true
				break
			end
			beam.Width0 = pulseWidth
			beam.Width1 = pulseWidth
		end
		if anyInvalid then
			_clearSynergyBeams()
		end
	end)
end

local function _clearArrivalShadow(): ()
	_arrivalToken += 1
	if _arrivalShadowTween then
		_arrivalShadowTween:Cancel()
		_arrivalShadowTween = nil
	end
	if _arrivalShadow then
		_arrivalShadow:Destroy()
		_arrivalShadow = nil
	end
end

local function _makeFloorPart(name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	return part
end

-- Wachsender Schatten in der Grube: "da kommt was von oben"
local function _startArrivalShadow(growSeconds: number): ()
	if _arrivalShadow then
		return
	end
	_clearArrivalShadow()
	local token = _arrivalToken
	local center = TitanConfig.PIT_CENTER

	local shadow = _makeFloorPart("TitanArrivalShadow")
	shadow.Shape = Enum.PartType.Cylinder
	shadow.Material = Enum.Material.SmoothPlastic
	shadow.Color = Color3.new(0, 0, 0)
	shadow.Transparency = 0.85
	shadow.Size = Vector3.new(0.12, 6, 6)
	shadow.CFrame = CFrame.new(center.X, SHADOW_Y, center.Z) * CFrame.Angles(0, 0, math.rad(90))
	shadow.Parent = Workspace
	_arrivalShadow = shadow

	local tween = TweenService:Create(
		shadow,
		TweenInfo.new(growSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Size = Vector3.new(0.12, 44, 44), Transparency = 0.3 }
	)
	_arrivalShadowTween = tween
	tween:Play()

	-- Sicherheitsnetz, falls nie ein Einschlag gemeldet wird
	task.delay(SHADOW_TIMEOUT_SECONDS, function()
		if token == _arrivalToken then
			_clearArrivalShadow()
		end
	end)
end

local function _getDustPuff(index: number): Part
	local existing = _dustPuffs[index]
	if existing then
		return existing
	end
	local puff = _makeFloorPart("TitanArrivalDust_" .. tostring(index))
	puff.Size = Vector3.new(4, 0.2, 4)
	puff.Transparency = 1

	local dust = Instance.new("ParticleEmitter")
	dust.Name = "Dust"
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(Color3.fromRGB(186, 170, 148))
	dust.Size = NumberSequence.new(3, 9)
	dust.Transparency = NumberSequence.new(0.4, 1)
	dust.Lifetime = NumberRange.new(0.7, 1.3)
	dust.Speed = NumberRange.new(5, 11)
	dust.SpreadAngle = Vector2.new(30, 30)
	dust.Drag = 2
	dust.Rate = 0
	dust.Parent = puff

	_dustPuffs[index] = puff
	return puff
end

-- Staubring aus kleinen Wolken um den Einschlag (Kamerawackeln macht der FeedbackController)
local function _playImpactDust(position: Vector3): ()
	local lowVfx = _localPlayer:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
	local count = if lowVfx then LOW_VFX_DUST_PUFFS else MAX_DUST_PUFFS
	for index = 1, count do
		local angle = (index / count) * math.pi * 2
		local outward = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local puff = _getDustPuff(index)
		-- Oberseite zeigt schraeg nach aussen, so rollt der Staub vom Titanen weg
		local base = Vector3.new(position.X, SHADOW_Y, position.Z) + outward * 16
		puff.CFrame = CFrame.lookAt(base, base + outward) * CFrame.Angles(math.rad(-65), 0, 0)
		puff.Parent = Workspace
		local dust = puff:FindFirstChild("Dust")
		if dust and dust:IsA("ParticleEmitter") then
			dust:Emit(if lowVfx then 2 else 5)
		end
	end
end

local function _handleTitanImpact(payload: Remotes.TitanImpactPayload): ()
	_clearArrivalShadow()
	if type(payload) == "table" and typeof(payload.position) == "Vector3" then
		_playImpactDust(payload.position)
	end
end

local function _handleArrivalStateSync(payload: Remotes.TitanStatePayload): ()
	if type(payload) ~= "table" or payload.active then
		return
	end
	local nextSpawnIn = payload.nextSpawnIn
	if type(nextSpawnIn) ~= "number" then
		return
	end
	if nextSpawnIn > 0 and nextSpawnIn <= SHADOW_WARNING_SECONDS then
		_startArrivalShadow(nextSpawnIn + TITAN_FALL_SECONDS)
	end
end

function BossCinematicController.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_ensureIntroGui()
	_ensureSynergyFolder()

	Remotes.get("BossIntroEvent").OnClientEvent:Connect(_handleBossIntro)
	Remotes.get("CoopSynergyState").OnClientEvent:Connect(_handleCoopSynergyState)
	Remotes.get("TitanStateSync").OnClientEvent:Connect(_handleArrivalStateSync)
	Remotes.get("TitanImpact").OnClientEvent:Connect(_handleTitanImpact)

	-- Spawns ohne Countdown (Zeitablauf, Boss Rush): Schatten waehrend des Falls
	Workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == "ActiveTitan" then
			_startArrivalShadow(TITAN_FALL_SECONDS)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player == _localPlayer or _synergyMembers[player] then
			_clearSynergyBeams()
		end
		if player == _localPlayer then
			_clearArrivalShadow()
		end
	end)
end

return BossCinematicController
