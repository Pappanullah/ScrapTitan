--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))
local AudioEngineController = require(script.Parent:WaitForChild("AudioEngineController"))

type CachedPart = {
	part: BasePart,
	relCFrame: CFrame,
	isKneeLower: boolean,
}

type EyeEntry = {
	part: BasePart,
	restColor: Color3,
}

type ActiveAnim = {
	kind: string,
	startTime: number,
	duration: number,
	intensity: number,
	side: string?,
}

type TitanStaggerPayload = {
	active: boolean,
	duration: number?,
	linkCount: number?,
}

-- Fangarm der Krake: beide Glieder drehen um die Fassung am Koerper
type ArmRig = {
	pivot: CFrame,
	liftAxis: Vector3,
	phase: number,
	parts: { CachedPart },
}

type RigCache = {
	model: Model,
	center: Vector3,
	torsoPivot: CFrame,
	headPivotRelTorso: CFrame,
	leftCannonPivotRelTorso: CFrame,
	rightCannonPivotRelTorso: CFrame,
	leftHipPivot: CFrame,
	rightHipPivot: CFrame,
	headParts: { CachedPart },
	torsoParts: { CachedPart },
	leftCannonParts: { CachedPart },
	rightCannonParts: { CachedPart },
	leftLegParts: { CachedPart },
	rightLegParts: { CachedPart },
	armRigs: { [string]: ArmRig },
	eyeEntries: { EyeEntry },
	conduitEntries: { EyeEntry },
	leftMuzzlePart: BasePart?,
	rightMuzzlePart: BasePart?,
	headAnchorPart: BasePart?,
	torsoAnchorPart: BasePart?,
	partBuckets: { [BasePart]: { CachedPart } },
	eyeLookup: { [BasePart]: EyeEntry },
	conduitLookup: { [BasePart]: EyeEntry },
}

local TitanRigAnimator = {}

local DROP_SETTLE_DELAY = 1.15
local ARM_SWAY_ANGLE = math.rad(5)
local ARM_LIFT_ANGLE = math.rad(13)
local ARM_SLAM_PERIOD = 8
local ARM_SOCKET_RATIO = 0.55 -- Fassung zwischen Mitte und Armwurzel
local KRAKE_SINK = 1.5 -- derselbe Wert steht im TitanSpawnerService
local MAX_POOLED_DEBRIS = 24
local CUT_SHARD_LIFETIME = 1.2
local CANNON_DEBRIS_LIFETIME = 1.25
local HITSTOP_STEP_NAME = "TitanRigMicroHitstop"
local HITSTOP_DURATION = 0.05
local DEFAULT_FOV = 70
local FINISHER_DEFAULT_DURATION = 2.4
local FINISHER_DETONATION_TIMES: { number } = { 0.50, 0.76, 1.02, 1.28, 1.55 }

local HEAD_EXACT_NAMES: { [string]: boolean } = {
	Head = true,
	TitanEye = true,
	AbyssalSpire = true,
}

local TORSO_EXACT_NAMES: { [string]: boolean } = {
	BackSpine = true,
	TopBridge = true,
	ArmorTrim_ChestCrest = true,
	ArmorTrim_ShoulderPlate = true,
	SpineEnergyConduit = true,
	WingStrut = true,
}

local LEG_EXACT_NAMES: { [string]: boolean } = {
	LeftLegCore = true,
	RightLegCore = true,
	LegEnergyConduit = true,
	HydraulicKneeHousing = true,
	HydraulicKneePiston = true,
}

local _localPlayer = Players.LocalPlayer
local _rng = Random.new()
local _initialized = false
local _vfxFolder: Folder? = nil
local _activeTitan: Model? = nil
local _rig: RigCache? = nil
local _cacheToken = 0
local _activeDebrisCount = 0

local _descendantRemovingConn: RBXScriptConnection? = nil
local _renderConn: RBXScriptConnection? = nil
local _childAddedConn: RBXScriptConnection? = nil
local _childRemovedConn: RBXScriptConnection? = nil
local _animRemoteConn: RBXScriptConnection? = nil
local _finisherRemoteConn: RBXScriptConnection? = nil
local _cutRemoteConn: RBXScriptConnection? = nil
local _staggerRemoteConn: RBXScriptConnection? = nil
local _bossTelegraphConn: RBXScriptConnection? = nil
local _counterWindowAttrConn: RBXScriptConnection? = nil
local _enrageAttrConn: RBXScriptConnection? = nil
local _playerRemovingConn: RBXScriptConnection? = nil

local _activeAnim: ActiveAnim? = nil
local _flinchStart = 0
local _flinchDuration = 0
local _flinchIntensity = 0
local _flinchYawSign = 1
local _staggerActive = false
local _staggerStart = 0
local _staggerDuration = 0
local _staggerBlend = 0
local _staggerGlowActive = false
local _bossCounterWindowUntil = 0
local _counterKneelBlend = 0
local _counterGlowActive = false
local _enrageActive = false
local _enrageGlowActive = false
local _bossWindupSec = 1.6
local _bossPhaseFired = false
local _isCollapsed = false
local _isFinisherCollapsed = false
local _collapseBlend = 0
local _smoothHeadYaw = 0
local _smoothHeadPitch = 0
local _smoothCannonPitch = 0
local _eyesBlazing = false
local _eyeGlowLight: PointLight? = nil
local _overloadBlazing = false
local _overloadGlowLight: PointLight? = nil
local _chargeFlares: { L: BasePart?, R: BasePart? } = { L = nil, R = nil }
local _magnetPulseSpawned = false
local _hitstopActive = false
local _hitstopToken = 0

local function _isLowVfx(): boolean
	return _localPlayer:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
end

local function _isCameraShakeDisabled(): boolean
	return _localPlayer:GetAttribute("DisableCameraShake") == true
end

local function _ensureVfxFolder(): Folder
	if _vfxFolder and _vfxFolder.Parent then
		return _vfxFolder
	end
	local existing = Workspace:FindFirstChild("ClientTitanRigVfx")
	if existing and existing:IsA("Folder") then
		_vfxFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "ClientTitanRigVfx"
	folder.Parent = Workspace
	_vfxFolder = folder
	return folder
end

local function _clearChargeFlares(): ()
	if _chargeFlares.L then
		if _chargeFlares.L.Parent then
			_chargeFlares.L:Destroy()
		end
		_chargeFlares.L = nil
	end
	if _chargeFlares.R then
		if _chargeFlares.R.Parent then
			_chargeFlares.R:Destroy()
		end
		_chargeFlares.R = nil
	end
end

local function _restoreEyeVisuals(): ()
	if _eyeGlowLight then
		if _eyeGlowLight.Parent then
			_eyeGlowLight:Destroy()
		end
		_eyeGlowLight = nil
	end
	if _eyesBlazing and _rig then
		for _, eyeEntry in ipairs(_rig.eyeEntries) do
			if eyeEntry.part.Parent then
				eyeEntry.part.Color = eyeEntry.restColor
			end
		end
	end
	_eyesBlazing = false
end

local function _restoreOverloadVisuals(): ()
	if _overloadGlowLight then
		if _overloadGlowLight.Parent then
			_overloadGlowLight:Destroy()
		end
		_overloadGlowLight = nil
	end
	if _overloadBlazing and _rig then
		for _, eyeEntry in ipairs(_rig.eyeEntries) do
			if eyeEntry.part.Parent then
				eyeEntry.part.Color = eyeEntry.restColor
			end
		end
		for _, conduitEntry in ipairs(_rig.conduitEntries) do
			if conduitEntry.part.Parent then
				conduitEntry.part.Color = conduitEntry.restColor
			end
		end
	end
	_overloadBlazing = false
end

local function _updateOverloadGlow(glowColor: Color3, brightness: number): ()
	local rig = _rig
	if not rig then
		return
	end
	_overloadBlazing = true
	for _, eyeEntry in ipairs(rig.eyeEntries) do
		if eyeEntry.part.Parent then
			eyeEntry.part.Color = glowColor
		end
	end
	for _, conduitEntry in ipairs(rig.conduitEntries) do
		if conduitEntry.part.Parent then
			conduitEntry.part.Color = glowColor
		end
	end

	local anchor = rig.torsoAnchorPart or rig.headAnchorPart
	if brightness > 0.05 and anchor and anchor.Parent then
		if not _overloadGlowLight or _overloadGlowLight.Parent ~= anchor then
			if _overloadGlowLight and _overloadGlowLight.Parent then
				_overloadGlowLight:Destroy()
			end
			local glow = Instance.new("PointLight")
			glow.Name = "FinisherOverloadGlow"
			glow.Range = 36
			glow.Parent = anchor
			_overloadGlowLight = glow
		end
		local light = _overloadGlowLight :: PointLight
		light.Color = glowColor
		light.Brightness = brightness
	elseif _overloadGlowLight then
		if _overloadGlowLight.Parent then
			_overloadGlowLight:Destroy()
		end
		_overloadGlowLight = nil
	end
end

local function _setEyeBlaze(enabled: boolean): ()
	if not _rig then
		return
	end
	if enabled then
		if not _eyesBlazing then
			_eyesBlazing = true
			for _, eyeEntry in ipairs(_rig.eyeEntries) do
				if eyeEntry.part.Parent then
					eyeEntry.part.Color = Color3.fromRGB(255, 22, 42)
				end
			end
			local headPart = _rig.headAnchorPart
			if headPart and headPart.Parent then
				local glow = Instance.new("PointLight")
				glow.Name = "LaserSweepEyeGlow"
				glow.Color = Color3.fromRGB(255, 35, 55)
				glow.Brightness = 8
				glow.Range = 28
				glow.Parent = headPart
				_eyeGlowLight = glow
			end
		end
	else
		_restoreEyeVisuals()
	end
end

local function _spawnPooledDebris(
	origin: Vector3,
	size: Vector3,
	color: Color3,
	material: Enum.Material,
	velocity: Vector3,
	lifetime: number,
	trailColor: Color3?
): ()
	if _isLowVfx() or _activeDebrisCount >= MAX_POOLED_DEBRIS then
		return
	end

	_activeDebrisCount += 1
	local folder = _ensureVfxFolder()

	local piece = Instance.new("Part")
	piece.Name = "TitanRigDebris"
	piece.Size = size
	piece.Material = material
	piece.Color = color
	piece.Anchored = false
	piece.CanCollide = false
	piece.CanQuery = false
	piece.CastShadow = false
	piece.CFrame = CFrame.new(origin)
		* CFrame.Angles(
			_rng:NextNumber(0, math.pi * 2),
			_rng:NextNumber(0, math.pi * 2),
			_rng:NextNumber(0, math.pi * 2)
		)
	piece.Parent = folder

	piece.AssemblyLinearVelocity = velocity
	piece.AssemblyAngularVelocity =
		Vector3.new(_rng:NextNumber(-16, 16), _rng:NextNumber(-16, 16), _rng:NextNumber(-16, 16))

	if trailColor then
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, size.Y * 0.45, 0)
		a0.Parent = piece

		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -size.Y * 0.45, 0)
		a1.Parent = piece

		local trail = Instance.new("Trail")
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 225, 130), trailColor)
		trail.LightEmission = 1
		trail.Lifetime = 0.24
		trail.Transparency = NumberSequence.new(0.15, 1)
		trail.Parent = piece
	end

	local cleaned = false
	local function cleanup(): ()
		if cleaned then
			return
		end
		cleaned = true
		_activeDebrisCount = math.max(0, _activeDebrisCount - 1)
		if piece.Parent then
			piece:Destroy()
		end
	end

	piece.Destroying:Connect(function()
		if not cleaned then
			cleaned = true
			_activeDebrisCount = math.max(0, _activeDebrisCount - 1)
		end
	end)

	task.delay(lifetime, cleanup)
end

local function _spawnStompShockwave(center: Vector3, intensity: number): ()
	local folder = _ensureVfxFolder()
	local floorPos = Vector3.new(center.X, TitanConfig.PIT_CENTER.Y + 0.22, center.Z)
	local accent = Color3.fromRGB(255, 145, 50)
	local maxDiameter = 68 * math.clamp(intensity, 0.7, 1.3)

	-- Primary expanding shockwave ring
	local ring = Instance.new("Part")
	ring.Name = "StompShockwaveRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = accent
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.12
	ring.Size = Vector3.new(0.45, 10, 10)
	ring.CFrame = CFrame.new(floorPos) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = folder

	local shockLight = Instance.new("PointLight")
	shockLight.Color = accent
	shockLight.Brightness = 8
	shockLight.Range = 36
	shockLight.Parent = ring

	local ringInfo = TweenInfo.new(0.62, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(shockLight, ringInfo, { Brightness = 0, Range = 6 }):Play()
	local ringTween = TweenService:Create(ring, ringInfo, {
		Size = Vector3.new(0.18, maxDiameter, maxDiameter),
		Transparency = 1,
	})
	ringTween:Play()
	ringTween.Completed:Connect(function()
		if ring.Parent then
			ring:Destroy()
		end
	end)

	-- Secondary inner white-hot pressure ring
	local innerRing = Instance.new("Part")
	innerRing.Name = "StompInnerRing"
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(255, 235, 175)
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CastShadow = false
	innerRing.Transparency = 0.08
	innerRing.Size = Vector3.new(0.55, 6, 6)
	innerRing.CFrame = CFrame.new(floorPos + Vector3.new(0, 0.08, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	innerRing.Parent = folder

	local innerTween = TweenService:Create(
		innerRing,
		TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Size = Vector3.new(0.14, maxDiameter * 0.65, maxDiameter * 0.65),
			Transparency = 1,
		}
	)
	innerTween:Play()
	innerTween.Completed:Connect(function()
		if innerRing.Parent then
			innerRing:Destroy()
		end
	end)

	-- Cracked floor fissure lines radiating outward
	local crackCount = if _isLowVfx() then 4 else 8
	for i = 1, crackCount do
		local angle = (i / crackCount) * math.pi * 2 + _rng:NextNumber(-0.18, 0.18)
		local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local crackLen = _rng:NextNumber(12, 22)

		local crack = Instance.new("Part")
		crack.Name = "StompFloorCrack"
		crack.Material = Enum.Material.Neon
		crack.Color = Color3.fromRGB(255, 115, 35)
		crack.Anchored = true
		crack.CanCollide = false
		crack.CanQuery = false
		crack.CastShadow = false
		crack.Transparency = 0.15
		crack.Size = Vector3.new(0.55, 0.14, 2.5)
		local startPos = floorPos + dir * 4.5
		crack.CFrame = CFrame.lookAt(startPos, startPos + dir)
		crack.Parent = folder

		local endPos = floorPos + dir * (4.5 + crackLen * 0.5)
		local crackTween = TweenService:Create(
			crack,
			TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Size = Vector3.new(0.28, 0.1, crackLen),
				CFrame = CFrame.lookAt(endPos, endPos + dir),
				Transparency = 1,
			}
		)
		crackTween:Play()
		crackTween.Completed:Connect(function()
			if crack.Parent then
				crack:Destroy()
			end
		end)
	end

	-- Radial rock & spark debris burst
	if not _isLowVfx() then
		local debrisCount = 10
		for i = 1, debrisCount do
			local angle = (i / debrisCount) * math.pi * 2 + _rng:NextNumber(-0.25, 0.25)
			local outward = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local isSpark = (i % 3 == 0)
			local spawnPos = floorPos + outward * _rng:NextNumber(4, 9) + Vector3.new(0, 0.6, 0)
			local vel = outward * _rng:NextNumber(22, 42)
				+ Vector3.new(0, _rng:NextNumber(18, 34), 0)
			if isSpark then
				_spawnPooledDebris(
					spawnPos,
					Vector3.new(0.4, 0.25, 0.65),
					Color3.fromRGB(255, 175, 55),
					Enum.Material.Neon,
					vel,
					0.9,
					Color3.fromRGB(255, 95, 30)
				)
			else
				_spawnPooledDebris(
					spawnPos,
					Vector3.new(
						_rng:NextNumber(0.7, 1.3),
						_rng:NextNumber(0.45, 0.9),
						_rng:NextNumber(0.7, 1.3)
					),
					Color3.fromRGB(72, 70, 68),
					Enum.Material.Slate,
					vel,
					1.1,
					nil
				)
			end
		end
	end
end

local function _spawnMortarChargeFlares(): ()
	_clearChargeFlares()
	if not _rig then
		return
	end
	local folder = _ensureVfxFolder()

	local function createFlare(muzzle: BasePart): BasePart
		local flare = Instance.new("Part")
		flare.Name = "MortarChargeFlare"
		flare.Shape = Enum.PartType.Ball
		flare.Material = Enum.Material.Neon
		flare.Color = Color3.fromRGB(255, 105, 30)
		flare.Anchored = true
		flare.CanCollide = false
		flare.CanQuery = false
		flare.CastShadow = false
		flare.Transparency = 0.25
		flare.Size = Vector3.new(1.0, 1.0, 1.0)
		flare.CFrame = muzzle.CFrame * CFrame.new(0, 0, 1.6)
		flare.Parent = folder

		local light = Instance.new("PointLight")
		light.Name = "ChargeLight"
		light.Color = Color3.fromRGB(255, 110, 35)
		light.Brightness = 4
		light.Range = 20
		light.Parent = flare

		return flare
	end

	if _rig.leftMuzzlePart and _rig.leftMuzzlePart.Parent then
		_chargeFlares.L = createFlare(_rig.leftMuzzlePart)
	end
	if _rig.rightMuzzlePart and _rig.rightMuzzlePart.Parent then
		_chargeFlares.R = createFlare(_rig.rightMuzzlePart)
	end
end

local function _spawnMortarMuzzleFlashes(): ()
	_clearChargeFlares()
	if not _rig then
		return
	end
	local folder = _ensureVfxFolder()
	local muzzles: { BasePart } = {}
	if _rig.leftMuzzlePart and _rig.leftMuzzlePart.Parent then
		table.insert(muzzles, _rig.leftMuzzlePart)
	end
	if _rig.rightMuzzlePart and _rig.rightMuzzlePart.Parent then
		table.insert(muzzles, _rig.rightMuzzlePart)
	end

	for _, muzzle in ipairs(muzzles) do
		local flashPos = (muzzle.CFrame * CFrame.new(0, 0, 1.8)).Position

		local flash = Instance.new("Part")
		flash.Name = "MortarMuzzleFlash"
		flash.Shape = Enum.PartType.Ball
		flash.Material = Enum.Material.Neon
		flash.Color = Color3.fromRGB(255, 220, 110)
		flash.Anchored = true
		flash.CanCollide = false
		flash.CanQuery = false
		flash.CastShadow = false
		flash.Transparency = 0.05
		flash.Size = Vector3.new(2.2, 2.2, 2.2)
		flash.Position = flashPos
		flash.Parent = folder

		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 130, 45)
		light.Brightness = 10
		light.Range = 30
		light.Parent = flash

		local twInfo = TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(light, twInfo, { Brightness = 0, Range = 6 }):Play()
		local tw = TweenService:Create(flash, twInfo, {
			Size = Vector3.new(7.2, 7.2, 7.2),
			Transparency = 1,
		})
		tw:Play()
		tw.Completed:Connect(function()
			if flash.Parent then
				flash:Destroy()
			end
		end)
	end
end

local function _spawnMagnetPulseRing(center: Vector3): ()
	local folder = _ensureVfxFolder()
	local pulsePos = Vector3.new(center.X, center.Y + 9.5, center.Z)
	local cyan = Color3.fromRGB(80, 225, 255)

	local ring = Instance.new("Part")
	ring.Name = "MagnetPulseRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = cyan
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.65
	ring.Size = Vector3.new(0.65, 8, 8)
	ring.CFrame = CFrame.new(pulsePos) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = folder

	local light = Instance.new("PointLight")
	light.Color = cyan
	light.Brightness = 3
	light.Range = 34
	light.Parent = ring

	local twInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(light, twInfo, { Brightness = 0, Range = 6 }):Play()
	local tw = TweenService:Create(ring, twInfo, {
		Size = Vector3.new(0.25, 76, 76),
		Transparency = 1,
	})
	tw:Play()
	tw.Completed:Connect(function()
		if ring.Parent then
			ring:Destroy()
		end
	end)
end

local function _triggerMicroHitstop(): ()
	if _isCameraShakeDisabled() then
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	_hitstopToken += 1
	local token = _hitstopToken
	local frozenCFrame = camera.CFrame

	if _hitstopActive then
		pcall(function()
			RunService:UnbindFromRenderStep(HITSTOP_STEP_NAME)
		end)
		_hitstopActive = false
	end

	_hitstopActive = true
	camera.FieldOfView = 63.5
	RunService:BindToRenderStep(HITSTOP_STEP_NAME, Enum.RenderPriority.Camera.Value + 2, function()
		local cam = Workspace.CurrentCamera
		if cam then
			cam.CFrame = frozenCFrame
		end
	end)

	task.delay(HITSTOP_DURATION, function()
		if _hitstopToken ~= token then
			return
		end
		if _hitstopActive then
			_hitstopActive = false
			pcall(function()
				RunService:UnbindFromRenderStep(HITSTOP_STEP_NAME)
			end)
		end
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local punchOut = TweenService:Create(
			cam,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ FieldOfView = DEFAULT_FOV }
		)
		punchOut:Play()
	end)
end

local function _spawnCannonDestroyedDebris(side: string?): ()
	if not _rig then
		return
	end
	local xOffset = if side == "L" then -9.5 elseif side == "R" then 9.5 else 0
	local origin = _rig.center + Vector3.new(xOffset, 12.5, 0)
	local folder = _ensureVfxFolder()

	-- Fiery + electric explosion flash
	local flash = Instance.new("Part")
	flash.Name = "CannonDestroyedBurst"
	flash.Shape = Enum.PartType.Ball
	flash.Material = Enum.Material.Neon
	flash.Color = Color3.fromRGB(255, 130, 40)
	flash.Anchored = true
	flash.CanCollide = false
	flash.CanQuery = false
	flash.CastShadow = false
	flash.Transparency = 0.08
	flash.Size = Vector3.new(3.5, 3.5, 3.5)
	flash.Position = origin
	flash.Parent = folder

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 145, 50)
	light.Brightness = 3
	light.Range = 18
	light.Parent = flash

	local twInfo = TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(light, twInfo, { Brightness = 0, Range = 6 }):Play()
	local tw = TweenService:Create(flash, twInfo, {
		Size = Vector3.new(18, 18, 18),
		Transparency = 1,
	})
	tw:Play()
	tw.Completed:Connect(function()
		if flash.Parent then
			flash:Destroy()
		end
	end)

	if _isLowVfx() then
		return
	end

	-- Cascading fiery/electric armor plate debris shower
	local shardCount = 12
	for i = 1, shardCount do
		local isElectric = (i % 3 == 0)
		local isFire = (i % 2 == 0)
		local dir = Vector3.new(
			_rng:NextNumber(-1, 1) + (if side == "L" then -0.45 elseif side == "R" then 0.45 else 0),
			_rng:NextNumber(0.35, 1.35),
			_rng:NextNumber(-1, 1)
		).Unit
		local vel = dir * _rng:NextNumber(24, 48)
		local color = if isElectric
			then Color3.fromRGB(80, 230, 255)
			elseif isFire then Color3.fromRGB(255, 115, 35)
			else Color3.fromRGB(95, 102, 114)
		local mat = if isElectric then Enum.Material.Neon else Enum.Material.DiamondPlate
		local trailColor = if isElectric
			then Color3.fromRGB(80, 230, 255)
			else Color3.fromRGB(255, 95, 25)

		_spawnPooledDebris(
			origin
				+ Vector3.new(
					_rng:NextNumber(-2, 2),
					_rng:NextNumber(-1.5, 1.5),
					_rng:NextNumber(-2, 2)
				),
			Vector3.new(
				_rng:NextNumber(0.75, 1.45),
				_rng:NextNumber(0.18, 0.34),
				_rng:NextNumber(0.65, 1.25)
			),
			color,
			mat,
			vel,
			CANNON_DEBRIS_LIFETIME,
			trailColor
		)
	end
end

local function _spawnCollapseDebris(center: Vector3): ()
	if _isLowVfx() then
		return
	end
	for i = 1, 10 do
		local angle = (i / 10) * math.pi * 2 + _rng:NextNumber(-0.2, 0.2)
		local outward = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local origin = center
			+ outward * _rng:NextNumber(4, 10)
			+ Vector3.new(0, _rng:NextNumber(3, 12), 0)
		local vel = outward * _rng:NextNumber(16, 30) + Vector3.new(0, _rng:NextNumber(12, 26), 0)
		_spawnPooledDebris(
			origin,
			Vector3.new(
				_rng:NextNumber(0.8, 1.5),
				_rng:NextNumber(0.22, 0.45),
				_rng:NextNumber(0.7, 1.3)
			),
			Color3.fromRGB(110, 105, 98),
			Enum.Material.DiamondPlate,
			vel,
			1.2,
			Color3.fromRGB(255, 165, 65)
		)
	end
end

local function _clearRigCache(): ()
	_cacheToken += 1
	if _descendantRemovingConn then
		_descendantRemovingConn:Disconnect()
		_descendantRemovingConn = nil
	end
	_clearChargeFlares()
	_restoreEyeVisuals()
	_restoreOverloadVisuals()
	_rig = nil
	_activeTitan = nil
	_activeAnim = nil
	_staggerActive = false
	_staggerStart = 0
	_staggerDuration = 0
	_staggerBlend = 0
	_staggerGlowActive = false
	_isCollapsed = false
	_isFinisherCollapsed = false
	_collapseBlend = 0
	_smoothHeadYaw = 0
	_smoothHeadPitch = 0
	_smoothCannonPitch = 0
	_magnetPulseSpawned = false
end

local function _removeFromBucket(bucket: { CachedPart }, target: BasePart): ()
	for i = #bucket, 1, -1 do
		if bucket[i].part == target then
			table.remove(bucket, i)
		end
	end
end

local function _onTitanDescendantRemoving(descendant: Instance): ()
	local rig = _rig
	if not rig then
		return
	end

	if descendant:IsA("BasePart") then
		local bucket = rig.partBuckets[descendant]
		if bucket then
			_removeFromBucket(bucket, descendant)
			rig.partBuckets[descendant] = nil
		end

		if rig.eyeLookup[descendant] then
			rig.eyeLookup[descendant] = nil
			for i = #rig.eyeEntries, 1, -1 do
				if rig.eyeEntries[i].part == descendant then
					table.remove(rig.eyeEntries, i)
				end
			end
		end

		if rig.conduitLookup[descendant] then
			rig.conduitLookup[descendant] = nil
			for i = #rig.conduitEntries, 1, -1 do
				if rig.conduitEntries[i].part == descendant then
					table.remove(rig.conduitEntries, i)
				end
			end
		end

		if rig.leftMuzzlePart == descendant then
			rig.leftMuzzlePart = nil
		end
		if rig.rightMuzzlePart == descendant then
			rig.rightMuzzlePart = nil
		end
		if rig.headAnchorPart == descendant then
			rig.headAnchorPart = nil
		end
		if rig.torsoAnchorPart == descendant then
			rig.torsoAnchorPart = nil
		end
	end
end

local function _isDescendantOfNamedPart(
	part: BasePart,
	rootModel: Model,
	ancestorName: string
): boolean
	local cur: Instance? = part
	while cur and cur ~= rootModel do
		if cur.Name == ancestorName then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function _cacheTitanRig(model: Model): ()
	if not model.Parent or model ~= _activeTitan then
		return
	end

	local descendants = model:GetDescendants()

	local headAnchor: BasePart? = nil
	local backSpineAnchor: BasePart? = nil
	local pelvisAnchor: BasePart? = nil
	local leftLegAnchor: BasePart? = nil
	local rightLegAnchor: BasePart? = nil
	local leftCannonAnchor: BasePart? = nil
	local rightCannonAnchor: BasePart? = nil
	local leftMuzzlePart: BasePart? = nil
	local rightMuzzlePart: BasePart? = nil

	for _, desc in ipairs(descendants) do
		if desc:IsA("BasePart") then
			local name = desc.Name
			if name == "Head" then
				headAnchor = desc
			elseif name == "BackSpine" then
				backSpineAnchor = desc
			elseif name == "Pelvis" then
				pelvisAnchor = desc
			elseif name == "LeftLegCore" then
				leftLegAnchor = desc
			elseif name == "RightLegCore" then
				rightLegAnchor = desc
			elseif name == "ShoulderPod_L" then
				leftCannonAnchor = desc
			elseif name == "ShoulderPod_R" then
				rightCannonAnchor = desc
			elseif name == "CannonMuzzleTip" then
				if _isDescendantOfNamedPart(desc, model, "ShoulderPod_L") then
					leftMuzzlePart = desc
				elseif _isDescendantOfNamedPart(desc, model, "ShoulderPod_R") then
					rightMuzzlePart = desc
				end
			end
		end
	end

	if not leftMuzzlePart then
		leftMuzzlePart = leftCannonAnchor
	end
	if not rightMuzzlePart then
		rightMuzzlePart = rightCannonAnchor
	end

	local center = if pelvisAnchor
		then Vector3.new(pelvisAnchor.Position.X, TitanConfig.PIT_CENTER.Y, pelvisAnchor.Position.Z)
		else TitanConfig.PIT_CENTER

	local torsoPivot = if pelvisAnchor
		then CFrame.new(
			pelvisAnchor.Position.X,
			pelvisAnchor.Position.Y + 1.4,
			pelvisAnchor.Position.Z
		)
		else CFrame.new(center + Vector3.new(0, 7.6, 0))

	local headPos = if headAnchor then headAnchor.Position else center + Vector3.new(0, 17, 0.5)
	local headPivot = CFrame.new(headPos.X, headPos.Y - 1.5, headPos.Z)

	local leftCannonPos = if leftCannonAnchor
		then leftCannonAnchor.Position
		else center + Vector3.new(-9.5, 12.5, 0)
	local rightCannonPos = if rightCannonAnchor
		then rightCannonAnchor.Position
		else center + Vector3.new(9.5, 12.5, 0)
	local leftCannonPivot = CFrame.new(leftCannonPos)
	local rightCannonPivot = CFrame.new(rightCannonPos)

	local leftLegPos = if leftLegAnchor
		then leftLegAnchor.Position
		else center + Vector3.new(-6, 3.5, 0)
	local rightLegPos = if rightLegAnchor
		then rightLegAnchor.Position
		else center + Vector3.new(6, 3.5, 0)
	local leftHipPivot = CFrame.new(leftLegPos.X, center.Y + 6.0, leftLegPos.Z)
	local rightHipPivot = CFrame.new(rightLegPos.X, center.Y + 6.0, rightLegPos.Z)

	local headParts: { CachedPart } = {}
	local torsoParts: { CachedPart } = {}
	local leftCannonParts: { CachedPart } = {}
	local rightCannonParts: { CachedPart } = {}
	local leftLegParts: { CachedPart } = {}
	local rightLegParts: { CachedPart } = {}
	local eyeEntries: { EyeEntry } = {}
	local conduitEntries: { EyeEntry } = {}
	local partBuckets: { [BasePart]: { CachedPart } } = {}
	local eyeLookup: { [BasePart]: EyeEntry } = {}
	local conduitLookup: { [BasePart]: EyeEntry } = {}

	local armRigs: { [string]: ArmRig } = {}
	for _, cfg in ipairs(TitanConfig.TITAN_CLASSES.MK1_RostKrake.breakGroups) do
		local index = string.match(cfg.id, "^KrakeArm(%d)A$")
		if index then
			armRigs["KrakeArm" .. index] = {
				pivot = CFrame.new(
					center
						+ Vector3.new(cfg.offset.X, 0, cfg.offset.Z)
							* ARM_SOCKET_RATIO
							* model:GetScale()
				),
				liftAxis = Vector3.new(cfg.offset.X, 0, cfg.offset.Z).Unit:Cross(Vector3.yAxis),
				phase = (tonumber(index) :: number) * 1.7,
				parts = {},
			}
		end
	end

	local function addPart(
		bucket: { CachedPart },
		pivot: CFrame,
		part: BasePart,
		isKneeLower: boolean
	): ()
		local entry: CachedPart = {
			part = part,
			relCFrame = pivot:Inverse() * part.CFrame,
			isKneeLower = isKneeLower,
		}
		table.insert(bucket, entry)
		partBuckets[part] = bucket
	end

	for _, desc in ipairs(descendants) do
		if not desc:IsA("BasePart") or not desc.Anchored then
			continue
		end

		local name = desc.Name

		-- 1. Shoulder Cannons (and their BreakGroupVisual / CannonMuzzleTip children)
		if name == "ShoulderPod_L" or _isDescendantOfNamedPart(desc, model, "ShoulderPod_L") then
			addPart(leftCannonParts, leftCannonPivot, desc, false)
			continue
		elseif
			name == "ShoulderPod_R" or _isDescendantOfNamedPart(desc, model, "ShoulderPod_R")
		then
			addPart(rightCannonParts, rightCannonPivot, desc, false)
			continue
		end

		-- Meshes des neuen Titans sagen selbst, wozu sie gehoeren
		local rigGroup = desc:GetAttribute("RigGroup")
		if rigGroup == "Head" then
			addPart(headParts, headPivot, desc, false)
			continue
		elseif rigGroup == "Torso" then
			addPart(torsoParts, torsoPivot, desc, false)
			continue
		elseif rigGroup == "LeftLeg" then
			addPart(leftLegParts, leftHipPivot, desc, false)
			continue
		elseif rigGroup == "RightLeg" then
			addPart(rightLegParts, rightHipPivot, desc, false)
			continue
		elseif rigGroup == "Static" then
			continue
		elseif type(rigGroup) == "string" and armRigs[rigGroup] then
			local armRig = armRigs[rigGroup]
			addPart(armRig.parts, armRig.pivot, desc, false)
			continue
		end

		-- Skip other break groups and core so only structured rig parts + cannons animate
		if
			desc:GetAttribute("IsBreakGroup") == true
			or desc:GetAttribute("IsTitanCore") == true
		then
			continue
		end
		if name == "Pelvis" or name == "ArmorTrim_PelvisFront" then
			continue
		end

		-- 2. Head parts
		if HEAD_EXACT_NAMES[name] then
			addPart(headParts, headPivot, desc, false)
			if name == "TitanEye" then
				local eyeEntry: EyeEntry = {
					part = desc,
					restColor = desc.Color,
				}
				table.insert(eyeEntries, eyeEntry)
				eyeLookup[desc] = eyeEntry
			end
			continue
		end

		-- 3. Torso parts
		if TORSO_EXACT_NAMES[name] or string.sub(name, 1, 19) == "ArmorTrim_SpineRib_" then
			addPart(torsoParts, torsoPivot, desc, false)
			if name == "SpineEnergyConduit" then
				local conduitEntry: EyeEntry = {
					part = desc,
					restColor = desc.Color,
				}
				table.insert(conduitEntries, conduitEntry)
				conduitLookup[desc] = conduitEntry
			end
			continue
		end

		-- 4. Leg parts
		if LEG_EXACT_NAMES[name] then
			local isLeft = name == "LeftLegCore"
				or (name ~= "RightLegCore" and desc.Position.X < center.X)
			local isKneeLower = (name == "HydraulicKneePiston")
			if isLeft then
				addPart(leftLegParts, leftHipPivot, desc, isKneeLower)
			else
				addPart(rightLegParts, rightHipPivot, desc, isKneeLower)
			end
			if name == "LegEnergyConduit" then
				local conduitEntry: EyeEntry = {
					part = desc,
					restColor = desc.Color,
				}
				table.insert(conduitEntries, conduitEntry)
				conduitLookup[desc] = conduitEntry
			end
			continue
		end

		-- 5. Cloned FBX visuals near Head, BackSpine, LeftLegCore, RightLegCore
		if headAnchor and (desc.Position - headAnchor.Position).Magnitude <= 5.5 then
			addPart(headParts, headPivot, desc, false)
		elseif backSpineAnchor and (desc.Position - backSpineAnchor.Position).Magnitude <= 6.5 then
			addPart(torsoParts, torsoPivot, desc, false)
		elseif leftLegAnchor and (desc.Position - leftLegAnchor.Position).Magnitude <= 5.0 then
			addPart(leftLegParts, leftHipPivot, desc, false)
		elseif rightLegAnchor and (desc.Position - rightLegAnchor.Position).Magnitude <= 5.0 then
			addPart(rightLegParts, rightHipPivot, desc, false)
		end
	end

	_rig = {
		model = model,
		center = center,
		torsoPivot = torsoPivot,
		headPivotRelTorso = torsoPivot:Inverse() * headPivot,
		leftCannonPivotRelTorso = torsoPivot:Inverse() * leftCannonPivot,
		rightCannonPivotRelTorso = torsoPivot:Inverse() * rightCannonPivot,
		leftHipPivot = leftHipPivot,
		rightHipPivot = rightHipPivot,
		headParts = headParts,
		torsoParts = torsoParts,
		leftCannonParts = leftCannonParts,
		rightCannonParts = rightCannonParts,
		leftLegParts = leftLegParts,
		rightLegParts = rightLegParts,
		armRigs = armRigs,
		eyeEntries = eyeEntries,
		conduitEntries = conduitEntries,
		leftMuzzlePart = leftMuzzlePart,
		rightMuzzlePart = rightMuzzlePart,
		headAnchorPart = headAnchor,
		torsoAnchorPart = backSpineAnchor,
		partBuckets = partBuckets,
		eyeLookup = eyeLookup,
		conduitLookup = conduitLookup,
	}

	if _descendantRemovingConn then
		_descendantRemovingConn:Disconnect()
		_descendantRemovingConn = nil
	end
	_descendantRemovingConn = model.DescendantRemoving:Connect(_onTitanDescendantRemoving)
end

local function _bindTitanModel(model: Model, isInitialCheck: boolean): ()
	_clearRigCache()
	_activeTitan = model
	_cacheToken += 1
	local token = _cacheToken

	local delaySec = DROP_SETTLE_DELAY
	if isInitialCheck then
		local ok, pivot = pcall(function(): CFrame
			return model:GetPivot()
		end)
		if ok and pivot.Position.Y < 45 then
			delaySec = 0.1
		end
	end

	task.delay(delaySec, function()
		-- erst vermessen, wenn der Titan steht: mitten im Abwurf blieben Teile in der Luft haengen
		local last = model:GetPivot().Position
		local stable = 0
		for _ = 1, 100 do
			if stable >= 4 then
				break
			end
			task.wait(0.1)
			local now = model:GetPivot().Position
			stable = if (now - last).Magnitude < 0.05 and model.PrimaryPart then stable + 1 else 0
			last = now
		end
		if _cacheToken ~= token or _activeTitan ~= model or not model.Parent then
			return
		end
		_cacheTitanRig(model)
	end)
end

-- Alle Teile eines Bildes werden in einem Aufruf bewegt: einzeln gesetzt war das
-- am Handy fast ein Drittel der Skriptzeit.
local _moveParts: { BasePart } = {}
local _moveFrames: { CFrame } = {}
local _poseFrame = 0

local function _queue(part: BasePart, cf: CFrame): ()
	table.insert(_moveParts, part)
	table.insert(_moveFrames, cf)
end

local function _flushPose(): ()
	if #_moveParts > 0 then
		Workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(_moveParts)
		table.clear(_moveFrames)
	end
end

-- Nur fuer das ruhige Atmen: seltener, wenn es kaum jemand sieht
local function _skipIdlePose(center: Vector3): boolean
	_poseFrame += 1
	local camera = Workspace.CurrentCamera
	if not camera then
		return false
	end
	local offset = center - camera.CFrame.Position
	local distance = offset.Magnitude
	if distance > 120 and offset:Dot(camera.CFrame.LookVector) < 0 then
		return true
	end
	local every = if distance > 180 then 4 else 1
	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		every *= 2
	end
	return _poseFrame % every ~= 0
end

local function _applyBucketTransform(bucket: { CachedPart }, worldPivot: CFrame): ()
	for i = #bucket, 1, -1 do
		local entry = bucket[i]
		local part = entry.part
		if not part.Parent or not part.Anchored then
			table.remove(bucket, i)
		else
			_queue(part, worldPivot * entry.relCFrame)
		end
	end
end

local function _applyLegBucketTransform(
	bucket: { CachedPart },
	hipWorldPivot: CFrame,
	kneeExtraDelta: CFrame?
): ()
	for i = #bucket, 1, -1 do
		local entry = bucket[i]
		local part = entry.part
		if not part.Parent or not part.Anchored then
			table.remove(bucket, i)
		elseif entry.isKneeLower and kneeExtraDelta then
			_queue(part, hipWorldPivot * entry.relCFrame * kneeExtraDelta)
		else
			_queue(part, hipWorldPivot * entry.relCFrame)
		end
	end
end

-- O76 Endspurt B: beim Sieg kippt der ganze Titan sichtbar zur Seite um
local FALL_SECONDS = 1.5
local FALL_ANGLE = math.rad(84)

type Fall = { model: Model, start: number, pivot: CFrame, parts: { [BasePart]: CFrame } }
local _fall: Fall? = nil

local function _startFall(model: Model): ()
	local camera = Workspace.CurrentCamera
	local look = if camera then camera.CFrame.LookVector else Vector3.zAxis
	local flat = Vector3.new(look.X, 0, look.Z)
	local axis = if flat.Magnitude > 0.1 then flat.Unit else Vector3.zAxis
	local boxCf, size = model:GetBoundingBox()
	local ground = Vector3.new(boxCf.Position.X, boxCf.Position.Y - size.Y / 2, boxCf.Position.Z)
	local parts: { [BasePart]: CFrame } = {}
	for _, child in model:GetDescendants() do
		if child:IsA("BasePart") and child.Anchored then
			parts[child] = child.CFrame
		end
	end
	-- Kipp-Achse zeigt zur Kamera: so sieht man den Sturz von der Seite
	_fall = {
		model = model,
		start = os.clock(),
		pivot = CFrame.lookAt(ground, ground + axis),
		parts = parts,
	}
end

local function _stepFall(fall: Fall): ()
	local alpha = math.clamp((os.clock() - fall.start) / FALL_SECONDS, 0, 1)
	-- beschleunigt wie ein echter Sturz, am Ende ein kleiner Rueckprall
	local angle = FALL_ANGLE * alpha * alpha
	local bounce = math.clamp((os.clock() - fall.start - FALL_SECONDS) / 0.35, 0, 1)
	angle -= math.sin(bounce * math.pi) * math.rad(5)
	local turn = fall.pivot * CFrame.Angles(0, 0, angle) * fall.pivot:Inverse()
	for part, base in fall.parts do
		if part.Parent then
			part.CFrame = turn * base
		end
	end
end

local function _onRenderStepped(dt: number): ()
	local rig = _rig
	if not rig then
		_fall = nil
		return
	end
	if not rig.model.Parent then
		_fall = nil
		_clearRigCache()
		return
	end
	if _fall then
		if _fall.model == rig.model then
			_stepFall(_fall)
			return
		end
		_fall = nil
	end

	local now = os.clock()
	local isFinisherActive = (_activeAnim ~= nil and _activeAnim.kind == "CollapseFinisher")
		or _isFinisherCollapsed
	local breathScale = if isFinisherActive then 0 else 1
	local breathWave = math.sin(now * 1.9) * breathScale
	local breathPitchWave = math.sin(now * 1.9 - 0.5) * breathScale

	-- Base idle breathing transforms (Titan faces +Z: rx < 0 pitches back/up, rx > 0 pitches forward/down)
	local torsoOffset = Vector3.new(0, breathWave * 0.28, 0)
	local torsoPitch = breathPitchWave * math.rad(1.2)
	local torsoYaw = 0
	local torsoRoll = 0

	-- Smooth head tracking & cannon threat-height tracking toward local player
	local targetHeadYaw = 0
	local targetHeadPitch = 0
	local targetCannonPitch = 0
	local character = _localPlayer.Character
	if character then
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			local headOrigin = rig.center + Vector3.new(0, 17, 0.5)
			local delta = hrp.Position - headOrigin
			local flatDist = math.sqrt(delta.X * delta.X + delta.Z * delta.Z)
			if flatDist > 1 then
				local rawYaw = math.atan2(delta.X, delta.Z)
				targetHeadYaw = math.clamp(rawYaw, -math.rad(32), math.rad(32))
				local elevAngle = math.atan2(delta.Y, flatDist)
				targetHeadPitch = math.clamp(-elevAngle * 0.5, -math.rad(10), math.rad(14))
				targetCannonPitch = math.clamp(-elevAngle * 0.45, -math.rad(10), math.rad(10))
			end
		end
	end

	local damp = 1 - math.exp(-math.min(dt, 0.1) * 7.5)
	_smoothHeadYaw += (targetHeadYaw - _smoothHeadYaw) * damp
	_smoothHeadPitch += (targetHeadPitch - _smoothHeadPitch) * damp
	_smoothCannonPitch += (targetCannonPitch - _smoothCannonPitch) * damp

	local headYaw = _smoothHeadYaw
	local headPitch = _smoothHeadPitch
	local headRoll = 0

	local leftCannonPitch = _smoothCannonPitch + math.sin(now * 1.65) * math.rad(4)
	local rightCannonPitch = _smoothCannonPitch + math.sin(now * 1.65 + 1.2) * math.rad(4)
	local leftCannonYaw = 0
	local rightCannonYaw = 0
	local leftCannonRecoil = 0
	local rightCannonRecoil = 0

	local leftLegOffset = Vector3.new(0, breathWave * -0.09, 0)
	local rightLegOffset = Vector3.new(0, breathWave * -0.09, 0)
	local leftLegPitch = 0
	local rightLegPitch = 0
	local leftLegRoll = 0
	local rightLegRoll = 0
	local leftKneeBend: CFrame? = nil
	local rightKneeBend: CFrame? = nil

	-- Additive hit flinch layer (never blocks major attack animations)
	if _flinchDuration > 0 then
		local flinchElapsed = now - _flinchStart
		if flinchElapsed < _flinchDuration then
			local fAlpha = math.clamp(flinchElapsed / _flinchDuration, 0, 1)
			local flinchEnv = math.sin(fAlpha * math.pi) * (1 - fAlpha * 0.4) * _flinchIntensity
			torsoOffset += Vector3.new(0, -0.18 * flinchEnv, -0.55 * flinchEnv)
			torsoPitch += -math.rad(4.5) * flinchEnv
			torsoYaw += math.rad(4.2) * flinchEnv * _flinchYawSign
		else
			_flinchDuration = 0
		end
	end

	-- Persistent collapsed slump after 4-leg collapse (superseded by full CollapseFinisher)
	if _isCollapsed and not isFinisherActive then
		_collapseBlend = math.min(1, _collapseBlend + math.min(dt, 0.1) * 2.2)
		torsoOffset += Vector3.new(0, -3.0 * _collapseBlend, 0.4 * _collapseBlend)
		torsoPitch += math.rad(10) * _collapseBlend
		torsoRoll += math.rad(4.5) * _collapseBlend
	end

	-- Resonance Stagger: knee-bend, forward torso slump, drooping shoulders, Gold-Cyan OverloadGlow
	if _staggerActive and (now - _staggerStart) >= _staggerDuration then
		_staggerActive = false
	end
	if _staggerActive and not isFinisherActive then
		_staggerBlend = math.min(1, _staggerBlend + math.min(dt, 0.1) * 8.5)
	else
		_staggerBlend = math.max(0, _staggerBlend - math.min(dt, 0.1) * 4.5)
	end
	if _staggerBlend > 0.001 and not isFinisherActive then
		local staggerElapsed = math.max(0, now - _staggerStart)
		local recoilDecay = math.exp(-staggerElapsed * 3.4)
		local stumbleSway = math.sin(staggerElapsed * 11.5) * recoilDecay
		local pose = _staggerBlend

		torsoOffset += Vector3.new(
			stumbleSway * 0.65 * pose,
			-2.15 * pose,
			-0.9 * recoilDecay * pose + 0.65 * pose
		)
		torsoPitch += math.rad(22) * pose + math.rad(5) * recoilDecay * pose
		torsoRoll += math.rad(6.5) * stumbleSway * pose
		headPitch += math.rad(18) * pose
		leftCannonPitch += math.rad(24) * pose
		rightCannonPitch += math.rad(24) * pose
		leftCannonYaw -= math.rad(10) * pose
		rightCannonYaw += math.rad(10) * pose

		leftLegOffset += Vector3.new(-0.35 * pose, -0.95 * pose, 0.35 * pose)
		rightLegOffset += Vector3.new(0.35 * pose, -0.95 * pose, 0.35 * pose)
		leftLegPitch += math.rad(14) * pose
		rightLegPitch += math.rad(14) * pose

		local kneeCFrame = CFrame.new(0, 0.55 * pose, -0.75 * pose)
			* CFrame.Angles(math.rad(24) * pose, 0, 0)
		leftKneeBend = if leftKneeBend then leftKneeBend * kneeCFrame else kneeCFrame
		rightKneeBend = if rightKneeBend then rightKneeBend * kneeCFrame else kneeCFrame

		local pulse = 0.5 + 0.5 * math.sin(now * 9.5)
		local goldColor = Color3.fromRGB(255, 208, 68)
		local cyanColor = Color3.fromRGB(64, 240, 255)
		local glowColor = goldColor:Lerp(cyanColor, pulse)
		_updateOverloadGlow(glowColor, (4.5 + 4.5 * pulse) * pose)
		_staggerGlowActive = true
	elseif _staggerGlowActive and not isFinisherActive then
		_staggerGlowActive = false
		_restoreOverloadVisuals()
	end

	-- BossCounterWindowUntil: Stagger kneel pose + bright pulsing weakpoint glow
	local counterWindowOpen = _bossCounterWindowUntil > now
	if counterWindowOpen and not isFinisherActive then
		_counterKneelBlend = math.min(1, _counterKneelBlend + math.min(dt, 0.1) * 7.5)
	else
		_counterKneelBlend = math.max(0, _counterKneelBlend - math.min(dt, 0.1) * 4.5)
	end
	if _counterKneelBlend > 0.001 and not isFinisherActive then
		local kPose = _counterKneelBlend
		local sway = math.sin(now * 5.2) * 0.25 * kPose
		torsoOffset += Vector3.new(sway, -3.35 * kPose, 1.25 * kPose)
		torsoPitch += math.rad(28) * kPose
		headPitch += math.rad(22) * kPose
		leftCannonPitch += math.rad(28) * kPose
		rightCannonPitch += math.rad(28) * kPose
		leftCannonYaw -= math.rad(12) * kPose
		rightCannonYaw += math.rad(12) * kPose

		leftLegOffset += Vector3.new(-0.45 * kPose, -1.45 * kPose, 0.55 * kPose)
		rightLegOffset += Vector3.new(0.45 * kPose, -1.45 * kPose, 0.55 * kPose)
		leftLegPitch += math.rad(18) * kPose
		rightLegPitch += math.rad(18) * kPose

		local kKnee = CFrame.new(0, 0.72 * kPose, -0.95 * kPose)
			* CFrame.Angles(math.rad(30) * kPose, 0, 0)
		leftKneeBend = if leftKneeBend then leftKneeBend * kKnee else kKnee
		rightKneeBend = if rightKneeBend then rightKneeBend * kKnee else kKnee

		if not _staggerGlowActive then
			local cPulse = 0.5 + 0.5 * math.sin(now * 11)
			local weakColor = Color3.fromRGB(255, 232, 115)
				:Lerp(Color3.fromRGB(105, 245, 255), cPulse)
			_updateOverloadGlow(weakColor, (7.0 + 5.0 * cPulse) * kPose)
			_counterGlowActive = true
		end
	elseif _counterGlowActive and not isFinisherActive then
		_counterGlowActive = false
		_restoreOverloadVisuals()
	end

	-- TitanEnrageActive (< 40% integrity): torso tremor + crimson-magenta conduit/eye pulse
	if _enrageActive and not isFinisherActive and not _isCollapsed then
		torsoOffset += Vector3.new(math.sin(now * 42) * 0.14, math.cos(now * 51) * 0.08, 0)
		torsoRoll += math.sin(now * 36) * math.rad(1.4)
		local animKind = if _activeAnim then _activeAnim.kind else ""
		if
			not _staggerGlowActive
			and not _counterGlowActive
			and animKind ~= "AbyssalCorePulse"
			and animKind ~= "LaserSweep"
		then
			local ePulse = 0.5 + 0.5 * math.sin(now * 8.5)
			local enrageColor = Color3.fromRGB(255, 25, 55)
				:Lerp(Color3.fromRGB(235, 35, 195), ePulse)
			_updateOverloadGlow(enrageColor, 5.5 + 4.5 * ePulse)
			_enrageGlowActive = true
		end
	elseif _enrageGlowActive and not isFinisherActive then
		_enrageGlowActive = false
		if not _staggerGlowActive and not _counterGlowActive then
			_restoreOverloadVisuals()
		end
	end

	-- Persistent final slumped hull pose after CollapseFinisher completes until ActiveTitan is removed
	if _isFinisherCollapsed and not (_activeAnim and _activeAnim.kind == "CollapseFinisher") then
		torsoOffset += Vector3.new(0, -7.35, 2.6)
		torsoPitch += math.rad(40)
		torsoRoll += math.rad(11.5)
		headYaw = 0
		headPitch = math.rad(33)
		headRoll += math.rad(12)
		leftCannonPitch = math.rad(38)
		rightCannonPitch = math.rad(38)
		leftCannonYaw = -math.rad(20)
		rightCannonYaw = math.rad(20)
		leftLegOffset += Vector3.new(-2.1, -2.8, 1.1)
		rightLegOffset += Vector3.new(2.1, -2.8, 1.1)
		leftLegPitch += math.rad(28)
		rightLegPitch += math.rad(28)
		leftLegRoll += -math.rad(22)
		rightLegRoll += math.rad(22)
		leftKneeBend = CFrame.new(0, 0.75, -1.1) * CFrame.Angles(math.rad(32), 0, 0)
		rightKneeBend = CFrame.new(0, 0.75, -1.1) * CFrame.Angles(math.rad(32), 0, 0)
	end

	-- Active event-driven combat pose
	local anim = _activeAnim
	if anim then
		local elapsed = now - anim.startTime
		local alpha = math.clamp(elapsed / math.max(0.05, anim.duration), 0, 1)
		local intensity = math.clamp(anim.intensity, 0.25, 1.5)
		local kind = anim.kind

		if kind == "StompWindup" then
			local ease = alpha * alpha * (3 - 2 * alpha)
			local tremble = if alpha > 0.65 then math.sin(now * 46) * (alpha - 0.65) * 0.25 else 0
			torsoOffset += Vector3.new(tremble, 2.2 * ease * intensity, -0.5 * ease)
			torsoPitch += -math.rad(10) * ease * intensity
			rightLegOffset += Vector3.new(0, 3.2 * ease * intensity, 0.9 * ease)
			rightLegPitch += -math.rad(22) * ease * intensity
			rightKneeBend = CFrame.new(0, 0.55 * ease, -0.75 * ease)
				* CFrame.Angles(math.rad(20) * ease, 0, 0)
			leftLegOffset += Vector3.new(0, -0.25 * ease, 0)
		elseif kind == "StompImpact" then
			local spring = math.exp(-alpha * 5.2) * math.cos(alpha * math.pi * 2.4)
			local squash = math.exp(-alpha * 4.5)
			torsoOffset += Vector3.new(0, -1.4 * squash * intensity + 0.35 * spring, 0.6 * squash)
			torsoPitch += math.rad(8.5) * squash * intensity
			rightLegOffset += Vector3.new(0, -0.45 * squash, 0)
			leftLegOffset += Vector3.new(0, -0.2 * squash, 0)
		elseif kind == "MortarCharge" then
			local ease = math.sin(math.min(1, alpha * 1.4) * math.pi * 0.5)
			local shakeMag = (alpha * alpha) * 0.16 * intensity
			local shakeAngle = math.sin(now * 58) * math.rad(2.2) * alpha * alpha
			leftCannonPitch = -math.rad(24) * ease + shakeAngle
			rightCannonPitch = -math.rad(24) * ease - shakeAngle
			torsoOffset += Vector3.new(math.sin(now * 52) * shakeMag, -0.35 * ease, -0.3 * ease)
			torsoPitch += -math.rad(3.5) * ease

			-- Update pulsing charge flares at alive cannon muzzles
			local pulseSize = (1.1 + alpha * 2.2) + math.sin(now * 34) * 0.3
			local leftMuzzle = rig.leftMuzzlePart
			if _chargeFlares.L then
				if leftMuzzle and leftMuzzle.Parent and _chargeFlares.L.Parent then
					_chargeFlares.L.Size = Vector3.new(pulseSize, pulseSize, pulseSize)
					_chargeFlares.L.CFrame = leftMuzzle.CFrame * CFrame.new(0, 0, 1.65)
				else
					if _chargeFlares.L.Parent then
						_chargeFlares.L:Destroy()
					end
					_chargeFlares.L = nil
				end
			end
			local rightMuzzle = rig.rightMuzzlePart
			if _chargeFlares.R then
				if rightMuzzle and rightMuzzle.Parent and _chargeFlares.R.Parent then
					_chargeFlares.R.Size = Vector3.new(pulseSize, pulseSize, pulseSize)
					_chargeFlares.R.CFrame = rightMuzzle.CFrame * CFrame.new(0, 0, 1.65)
				else
					if _chargeFlares.R.Parent then
						_chargeFlares.R:Destroy()
					end
					_chargeFlares.R = nil
				end
			end
		elseif kind == "MortarFire" then
			local kickEnv = math.exp(-alpha * 7.5)
			local holdPitch = (1 - alpha) * -math.rad(24)
			leftCannonPitch = holdPitch - math.rad(5) * kickEnv
			rightCannonPitch = holdPitch - math.rad(5) * kickEnv
			leftCannonRecoil = -1.6 * kickEnv * intensity
			rightCannonRecoil = -1.6 * kickEnv * intensity
			torsoOffset += Vector3.new(0, -0.25 * kickEnv, -0.65 * kickEnv * intensity)
			torsoPitch += -math.rad(4) * kickEnv * intensity
		elseif kind == "LaserSweep" then
			local fullAngle = alpha * math.pi * 2
			torsoYaw += fullAngle * 0.55
			headYaw = fullAngle * 0.45
			headPitch = math.rad(12)
			torsoPitch += math.rad(4) * math.sin(alpha * math.pi)
			_setEyeBlaze(true)
		elseif kind == "MagnetPulse" then
			if alpha < 0.6 then
				local chargeT = alpha / 0.6
				local compress = chargeT * chargeT
				torsoOffset += Vector3.new(0, -1.15 * compress * intensity, 0)
				torsoPitch += math.rad(6) * compress
				leftCannonYaw += math.rad(12) * compress
				rightCannonYaw -= math.rad(12) * compress
			else
				if not _magnetPulseSpawned then
					_magnetPulseSpawned = true
					_spawnMagnetPulseRing(rig.center)
					if not _isCameraShakeDisabled() then
						FeedbackController.shake(0.55 * intensity, 0.3)
					end
					AudioEngineController.pulseHaptic(0.65, 0.2)
				end
				local snapT = (alpha - 0.6) / 0.4
				local pop = math.exp(-snapT * 4.8) * math.cos(snapT * math.pi * 2)
				torsoOffset += Vector3.new(0, 1.25 * pop * intensity, 0)
				torsoPitch += -math.rad(7) * pop
				leftCannonYaw -= math.rad(14) * pop
				rightCannonYaw += math.rad(14) * pop
			end
		elseif kind == "CannonDestroyed" then
			local awaySign = if anim.side == "L" then 1 elseif anim.side == "R" then -1 else 1
			local decay = math.exp(-alpha * 3.2)
			local wobble = math.cos(alpha * math.pi * 3.5)
			local twist = decay * (0.65 + 0.35 * wobble) * intensity
			torsoYaw += -math.rad(24) * awaySign * twist
			torsoRoll += -math.rad(14) * awaySign * twist
			torsoPitch += -math.rad(7) * decay * intensity
			torsoOffset += Vector3.new(1.4 * awaySign * twist, -0.75 * decay, -0.9 * decay)
			headYaw += math.rad(14) * awaySign * twist
			headRoll += math.rad(10) * awaySign * twist
		elseif kind == "Collapse" then
			local stagger = math.sin(alpha * math.pi)
			local shake = (1 - alpha) * 0.45 * intensity
			torsoOffset += Vector3.new(
				math.sin(now * 48) * shake,
				-1.6 * stagger * intensity,
				math.cos(now * 42) * shake * 0.6
			)
			torsoPitch += math.rad(8) * stagger
			torsoRoll += math.sin(now * 28) * math.rad(5) * (1 - alpha)
			leftLegOffset += Vector3.new(0, -0.5 * alpha, 0)
			rightLegOffset += Vector3.new(0, -0.5 * alpha, 0)
		elseif kind == "CollapseFinisher" then
			local t = alpha * FINISHER_DEFAULT_DURATION
			local whiteAmber = Color3.fromRGB(255, 242, 185)
			local emberOrange = Color3.fromRGB(255, 115, 35)
			local charredDark = Color3.fromRGB(28, 26, 30)

			if t < 0.5 then
				-- Stage 1 (0.0-0.5s): Violent high-frequency core overload tremble + torso rears back
				local s1 = math.clamp(t / 0.5, 0, 1)
				local ease1 = s1 * s1 * (3 - 2 * s1)
				local jitterAmp = (0.28 + 0.17 * s1) * intensity
				local jx = math.sin(now * 95) * jitterAmp
				local jy = math.cos(now * 112) * jitterAmp * 0.65
				local jz = math.sin(now * 83 + 1.3) * jitterAmp

				torsoOffset += Vector3.new(jx, 0.65 * ease1 + jy, -0.75 * ease1 + jz)
				torsoPitch += -math.rad(11) * ease1
				torsoRoll += math.sin(now * 74) * math.rad(2.8) * s1
				headPitch = -math.rad(12) * ease1
				headRoll += math.sin(now * 78) * math.rad(4) * s1
				leftCannonPitch = -math.rad(14) * ease1 + math.sin(now * 70) * math.rad(3)
				rightCannonPitch = -math.rad(14) * ease1 - math.sin(now * 70) * math.rad(3)

				local pulseBright = 9 + 5 * s1 + math.sin(now * 65) * 2.5
				_updateOverloadGlow(whiteAmber, pulseBright)
			elseif t < 1.8 then
				-- Stage 2 (0.5-1.8s): Progressive multi-joint collapse + detonation jolt recoils
				local s2 = math.clamp((t - 0.5) / 1.3, 0, 1)
				local prog = s2 * s2 * (3 - 2 * s2)

				local joltX = 0
				local joltY = 0
				local joltPitch = 0
				local joltRoll = 0
				for detIdx, detTime in ipairs(FINISHER_DETONATION_TIMES) do
					local sinceDet = t - detTime
					if sinceDet >= 0 and sinceDet < 0.22 then
						local localT = sinceDet / 0.22
						local kick = math.exp(-localT * 8.5)
							* math.cos(localT * math.pi * 2.2)
							* intensity
						local sign = if detIdx % 2 == 0 then -1 else 1
						joltX += sign * 0.75 * kick
						joltY += 0.45 * kick
						joltPitch += -math.rad(6.5) * kick
						joltRoll += sign * math.rad(7.5) * kick
					end
				end

				torsoOffset += Vector3.new(joltX, -6.5 * prog + joltY, 2.2 * prog)
				torsoPitch += math.rad(36) * prog + joltPitch
				torsoRoll += math.rad(9) * prog + joltRoll

				headYaw *= (1 - prog)
				headPitch = math.rad(28) * prog + joltPitch * 0.6
				headRoll += math.rad(12) * prog + joltRoll * 0.5

				leftCannonPitch = math.rad(34) * prog + joltPitch
				rightCannonPitch = math.rad(34) * prog - joltPitch
				leftCannonYaw = -math.rad(18) * prog
				rightCannonYaw = math.rad(18) * prog

				leftLegOffset += Vector3.new(-2.1 * prog, -2.8 * prog, 1.1 * prog)
				rightLegOffset += Vector3.new(2.1 * prog, -2.8 * prog, 1.1 * prog)
				leftLegPitch += math.rad(28) * prog
				rightLegPitch += math.rad(28) * prog
				leftLegRoll += -math.rad(22) * prog
				rightLegRoll += math.rad(22) * prog
				leftKneeBend = CFrame.new(0, 0.75 * prog, -1.1 * prog)
					* CFrame.Angles(math.rad(32) * prog, 0, 0)
				rightKneeBend = CFrame.new(0, 0.75 * prog, -1.1 * prog)
					* CFrame.Angles(math.rad(32) * prog, 0, 0)

				local glowCol = whiteAmber:Lerp(emberOrange, s2)
				local flicker = (1 - s2 * 0.65) * 10 + math.sin(now * 55) * 2
				_updateOverloadGlow(glowCol, math.max(1.5, flicker))
			else
				-- Stage 3 (1.8-2.4s): Final heavy settle slump into pit floor
				local s3 = math.clamp((t - 1.8) / 0.6, 0, 1)
				local settleBounce = math.exp(-s3 * 6.5) * math.sin(s3 * math.pi * 2.5) * 0.35

				torsoOffset += Vector3.new(0, -6.5 - 0.85 * s3 + settleBounce, 2.2 + 0.4 * s3)
				torsoPitch += math.rad(36) + math.rad(4) * s3
				torsoRoll += math.rad(9) + math.rad(2.5) * s3

				headYaw = 0
				headPitch = math.rad(28) + math.rad(5) * s3
				headRoll += math.rad(12)

				leftCannonPitch = math.rad(34) + math.rad(4) * s3
				rightCannonPitch = math.rad(34) + math.rad(4) * s3
				leftCannonYaw = -math.rad(18) - math.rad(2) * s3
				rightCannonYaw = math.rad(18) + math.rad(2) * s3

				leftLegOffset += Vector3.new(-2.1, -2.8, 1.1)
				rightLegOffset += Vector3.new(2.1, -2.8, 1.1)
				leftLegPitch += math.rad(28)
				rightLegPitch += math.rad(28)
				leftLegRoll += -math.rad(22)
				rightLegRoll += math.rad(22)
				leftKneeBend = CFrame.new(0, 0.75, -1.1) * CFrame.Angles(math.rad(32), 0, 0)
				rightKneeBend = CFrame.new(0, 0.75, -1.1) * CFrame.Angles(math.rad(32), 0, 0)

				local fadeCol = emberOrange:Lerp(charredDark, s3)
				_updateOverloadGlow(fadeCol, (1 - s3) * 3.5)
			end
		elseif kind == "MoltenSlagSlam" then
			local windup = math.max(0.3, _bossWindupSec)
			if elapsed < windup then
				local w = math.clamp(elapsed / windup, 0, 1)
				local ease = w * w * (3 - 2 * w)
				local tremble = if w > 0.65 then math.sin(now * 48) * (w - 0.65) * 0.35 else 0
				torsoOffset += Vector3.new(tremble, 2.8 * ease * intensity, -1.1 * ease)
				torsoPitch += -math.rad(16) * ease * intensity
				headPitch += -math.rad(10) * ease
				leftCannonPitch -= math.rad(42) * ease * intensity
				rightCannonPitch -= math.rad(42) * ease * intensity
				leftCannonYaw += math.rad(10) * ease
				rightCannonYaw -= math.rad(10) * ease
			else
				if not _bossPhaseFired then
					_bossPhaseFired = true
					if not _isLowVfx() then
						_spawnStompShockwave(rig.center, 1.15 * intensity)
					end
					if not _isCameraShakeDisabled() then
						FeedbackController.shake(1.15 * intensity, 0.48)
					end
					AudioEngineController.pulseHaptic(0.95, 0.28)
				end
				local slamElapsed = elapsed - windup
				local slamDur = math.max(0.2, anim.duration - windup)
				local s = math.clamp(slamElapsed / slamDur, 0, 1)
				local down = math.min(1, s / 0.22)
				local recover = math.max(0, (s - 0.22) / 0.78)
				local slamEnv = (1 - recover) * down
				torsoOffset += Vector3.new(
					0,
					2.8 * (1 - down) - 2.2 * slamEnv,
					-1.1 * (1 - down) + 1.4 * slamEnv
				)
				torsoPitch += -math.rad(16) * (1 - down) + math.rad(22) * slamEnv
				leftCannonPitch += -math.rad(42) * (1 - down) + math.rad(34) * slamEnv
				rightCannonPitch += -math.rad(42) * (1 - down) + math.rad(34) * slamEnv
			end
		elseif kind == "OrbitalArcBarrage" then
			local windup = math.max(0.3, _bossWindupSec)
			if elapsed < windup then
				local w = math.clamp(elapsed / windup, 0, 1)
				local ease = math.sin(math.min(1, w * 1.25) * math.pi * 0.5)
				local jitter = math.sin(now * 44) * math.rad(2.2) * w
				leftCannonPitch = -math.rad(48) * ease + jitter
				rightCannonPitch = -math.rad(48) * ease - jitter
				torsoOffset += Vector3.new(0, -0.45 * ease, -0.5 * ease)
				torsoPitch += -math.rad(6) * ease
			else
				if not _bossPhaseFired then
					_bossPhaseFired = true
					_spawnMortarMuzzleFlashes()
					if not _isCameraShakeDisabled() then
						FeedbackController.shake(0.5 * intensity, 0.25)
					end
					AudioEngineController.pulseHaptic(0.55, 0.18)
				end
				local fireElapsed = elapsed - windup
				local fireDur = math.max(0.2, anim.duration - windup)
				local s = math.clamp(fireElapsed / fireDur, 0, 1)
				local kick = math.exp(-s * 6.5)
				leftCannonPitch = -math.rad(48) * (1 - s) - math.rad(8) * kick
				rightCannonPitch = -math.rad(48) * (1 - s) - math.rad(8) * kick
				leftCannonRecoil = -1.9 * kick * intensity
				rightCannonRecoil = -1.9 * kick * intensity
				torsoPitch += -math.rad(5) * kick
			end
		elseif kind == "AbyssalCorePulse" then
			if alpha < 0.72 then
				local swell = math.sin((alpha / 0.72) * math.pi * 0.5)
				torsoOffset += Vector3.new(0, 0.9 * swell, -0.8 * swell)
				torsoPitch += -math.rad(8) * swell
				leftCannonYaw -= math.rad(18) * swell
				rightCannonYaw += math.rad(18) * swell
				leftCannonPitch -= math.rad(10) * swell
				rightCannonPitch -= math.rad(10) * swell
				_updateOverloadGlow(Color3.fromRGB(175, 70, 255), 5.0 + 8.0 * swell)
			else
				if not _bossPhaseFired then
					_bossPhaseFired = true
					if not _isCameraShakeDisabled() then
						FeedbackController.shake(0.65 * intensity, 0.3)
					end
					AudioEngineController.pulseHaptic(0.7, 0.22)
				end
				local snapT = (alpha - 0.72) / 0.28
				local snap = math.exp(-snapT * 5.0)
				torsoOffset += Vector3.new(0, -0.6 * snap, 1.1 * snap)
				torsoPitch += math.rad(10) * snap
				_updateOverloadGlow(Color3.fromRGB(215, 110, 255), 12.0 * snap)
			end
		end

		if alpha >= 1 then
			if kind == "MortarCharge" then
				_clearChargeFlares()
			elseif kind == "LaserSweep" then
				_setEyeBlaze(false)
			elseif kind == "AbyssalCorePulse" then
				_restoreOverloadVisuals()
			elseif kind == "CollapseFinisher" then
				_isFinisherCollapsed = true
				_updateOverloadGlow(Color3.fromRGB(28, 26, 30), 0)
			end
			_activeAnim = nil
		end
	end

	local busy = _activeAnim ~= nil
		or _flinchDuration > 0
		or _staggerBlend > 0.001
		or _counterKneelBlend > 0.001
		or _enrageActive
		or _isCollapsed
		or _isFinisherCollapsed
	if not busy and _skipIdlePose(rig.center) then
		return
	end

	-- Apply hierarchical pivot transforms (O(N) cached parts, zero GetDescendants)
	local torsoDelta = CFrame.new(torsoOffset) * CFrame.Angles(torsoPitch, torsoYaw, torsoRoll)
	local torsoWorldPivot = rig.torsoPivot * torsoDelta
	_applyBucketTransform(rig.torsoParts, torsoWorldPivot)

	local headDelta = CFrame.Angles(headPitch, headYaw, headRoll)
	local headWorldPivot = torsoWorldPivot * rig.headPivotRelTorso * headDelta
	_applyBucketTransform(rig.headParts, headWorldPivot)

	local leftCannonDelta = CFrame.Angles(leftCannonPitch, leftCannonYaw, 0)
		* CFrame.new(0, 0, leftCannonRecoil)
	local leftCannonWorldPivot = torsoWorldPivot * rig.leftCannonPivotRelTorso * leftCannonDelta
	_applyBucketTransform(rig.leftCannonParts, leftCannonWorldPivot)

	local rightCannonDelta = CFrame.Angles(rightCannonPitch, rightCannonYaw, 0)
		* CFrame.new(0, 0, rightCannonRecoil)
	local rightCannonWorldPivot = torsoWorldPivot * rig.rightCannonPivotRelTorso * rightCannonDelta
	_applyBucketTransform(rig.rightCannonParts, rightCannonWorldPivot)

	local leftLegWorldPivot = rig.leftHipPivot
		* CFrame.new(leftLegOffset)
		* CFrame.Angles(leftLegPitch, 0, leftLegRoll)
	_applyLegBucketTransform(rig.leftLegParts, leftLegWorldPivot, leftKneeBend)

	local rightLegWorldPivot = rig.rightHipPivot
		* CFrame.new(rightLegOffset)
		* CFrame.Angles(rightLegPitch, 0, rightLegRoll)
	_applyLegBucketTransform(rig.rightLegParts, rightLegWorldPivot, rightKneeBend)

	-- Krake: nur seitlich schwingen, so bleiben die Spitzen auf dem Boden
	local swayScale = if isFinisherActive or _isLowVfx() then 0 else 1
	if swayScale > 0 or _isCollapsed then
		local sink = Vector3.new(0, -KRAKE_SINK * _collapseBlend, 0)
		for _, armRig in rig.armRigs do
			local angle = math.sin(now * 1.3 + armRig.phase) * ARM_SWAY_ANGLE * swayScale
			-- reihum hebt sich ein Arm langsam und klatscht wieder auf den Boden
			local beat = (now + armRig.phase) % ARM_SLAM_PERIOD
			local lift = 0
			if beat < 1.3 then
				lift = math.sin(beat / 1.3 * math.pi / 2)
			elseif beat < 1.6 then
				lift = 1 - ((beat - 1.3) / 0.3) ^ 2
			end
			local raise = CFrame.fromAxisAngle(armRig.liftAxis, ARM_LIFT_ANGLE * lift * swayScale)
			local turn = raise * CFrame.Angles(0, angle, 0)
			_applyBucketTransform(armRig.parts, armRig.pivot * turn + sink)
		end
	end
	_flushPose()
end

local function _handleTitanAnimEvent(payload: Remotes.TitanAnimEventPayload): ()
	if type(payload) ~= "table" or type(payload.animKind) ~= "string" then
		return
	end

	local kind = payload.animKind
	local duration = if type(payload.duration) == "number"
		then math.max(0.1, payload.duration)
		else 0.5
	local intensity = if type(payload.intensity) == "number"
		then math.clamp(payload.intensity, 0.2, 1.5)
		else 1.0

	if kind == "HitFlinch" then
		_flinchStart = os.clock()
		_flinchDuration = duration
		_flinchIntensity = intensity
		_flinchYawSign = if _rng:NextNumber() < 0.5 then 1 else -1
		return
	end

	-- Deduplicate simultaneous TitanCollapseFinisher + TitanAnimEvent("CollapseFinisher") triggers
	if kind == "CollapseFinisher" then
		if
			_activeAnim
			and _activeAnim.kind == "CollapseFinisher"
			and (os.clock() - _activeAnim.startTime) < 0.25
		then
			return
		end
	end

	-- Transition cleanup from previous pose
	_clearChargeFlares()
	if kind ~= "LaserSweep" then
		_setEyeBlaze(false)
	end
	if kind ~= "CollapseFinisher" then
		_restoreOverloadVisuals()
	end
	_magnetPulseSpawned = false

	_activeAnim = {
		kind = kind,
		startTime = os.clock(),
		duration = duration,
		intensity = intensity,
		side = payload.side,
	}

	local center = if _rig then _rig.center else TitanConfig.PIT_CENTER

	if kind == "StompImpact" then
		_spawnStompShockwave(center, intensity)
		if not _isCameraShakeDisabled() then
			FeedbackController.shake(0.95 * intensity, 0.45)
		end
		AudioEngineController.pulseHaptic(0.9, 0.28)
	elseif kind == "MortarCharge" then
		_spawnMortarChargeFlares()
	elseif kind == "MortarFire" then
		_spawnMortarMuzzleFlashes()
		if not _isCameraShakeDisabled() then
			FeedbackController.shake(0.35 * intensity, 0.2)
		end
		AudioEngineController.pulseHaptic(0.45, 0.14)
	elseif kind == "LaserSweep" then
		_setEyeBlaze(true)
	elseif kind == "CannonDestroyed" then
		_triggerMicroHitstop()
		_spawnCannonDestroyedDebris(payload.side)
		if not _isCameraShakeDisabled() then
			FeedbackController.shake(1.05 * intensity, 0.5)
		end
		AudioEngineController.pulseHaptic(0.95, 0.32)
	elseif kind == "Collapse" then
		_isCollapsed = true
		_spawnCollapseDebris(center)
		if not _isCameraShakeDisabled() then
			FeedbackController.shake(1.1 * intensity, 0.65)
		end
		AudioEngineController.pulseHaptic(0.9, 0.35)
	elseif kind == "CollapseFinisher" then
		_isFinisherCollapsed = false
		_updateOverloadGlow(Color3.fromRGB(255, 242, 185), 4)
		local current = _rig
		if current and (not _fall or _fall.model ~= current.model) then
			_startFall(current.model)
		end
	end
end

local function _handleTitanCollapseFinisher(payload: Remotes.TitanCollapseFinisherPayload): ()
	local duration = if type(payload) == "table" and type(payload.duration) == "number"
		then math.max(0.5, payload.duration)
		else FINISHER_DEFAULT_DURATION
	_handleTitanAnimEvent({
		animKind = "CollapseFinisher",
		duration = duration,
		intensity = 1.0,
		side = nil,
	})
end

local function _handleCutVfx(payload: Remotes.CutVfxPayload): ()
	if FeatureFlags.NEW_CUT or payload.detached ~= true or _isLowVfx() then
		return
	end

	local shardCount = _rng:NextInteger(3, 5)
	local baseColor = Color3.fromRGB(112, 120, 132):Lerp(payload.beamColor, 0.28)

	for _ = 1, shardCount do
		if _activeDebrisCount >= MAX_POOLED_DEBRIS then
			break
		end
		local outward = Vector3.new(
			_rng:NextNumber(-1, 1),
			_rng:NextNumber(0.4, 1.25),
			_rng:NextNumber(-1, 1)
		).Unit
		_spawnPooledDebris(
			payload.hitPos
				+ Vector3.new(
					_rng:NextNumber(-0.8, 0.8),
					_rng:NextNumber(-0.5, 0.8),
					_rng:NextNumber(-0.8, 0.8)
				),
			Vector3.new(
				_rng:NextNumber(0.65, 1.15),
				_rng:NextNumber(0.14, 0.24),
				_rng:NextNumber(0.55, 1.0)
			),
			baseColor,
			Enum.Material.DiamondPlate,
			outward * _rng:NextNumber(20, 38),
			CUT_SHARD_LIFETIME,
			payload.beamColor
		)
	end
end

local function _handleTitanStaggerState(payload: TitanStaggerPayload): ()
	if type(payload) ~= "table" then
		return
	end
	if payload.active == true then
		local duration = if type(payload.duration) == "number"
			then math.clamp(payload.duration, 0.5, 15.0)
			else 3.0
		_staggerActive = true
		_staggerStart = os.clock()
		_staggerDuration = duration
	else
		_staggerActive = false
	end
end

local function _handleBossTelegraphFx(payload: Remotes.BossTelegraphFxPayload): ()
	if type(payload) ~= "table" or type(payload.kind) ~= "string" then
		return
	end
	if _activeAnim and _activeAnim.kind == "CollapseFinisher" then
		return
	end
	local kind = payload.kind
	if kind ~= "MoltenSlagSlam" and kind ~= "OrbitalArcBarrage" and kind ~= "AbyssalCorePulse" then
		return
	end
	local windup = if type(payload.windupSec) == "number"
		then math.clamp(payload.windupSec, 0.4, 5.0)
		else 1.6
	local followThrough = if kind == "MoltenSlagSlam"
		then 0.55
		elseif kind == "OrbitalArcBarrage" then 0.65
		else 0.45
	_bossWindupSec = windup
	_bossPhaseFired = false
	_clearChargeFlares()
	_setEyeBlaze(false)
	local animKind: string = kind
	_activeAnim = {
		kind = animKind,
		startTime = os.clock(),
		duration = windup + followThrough,
		intensity = 1.0,
		side = nil,
	}
end

local function _syncBossCounterWindowAttr(): ()
	local raw = Workspace:GetAttribute("BossCounterWindowUntil")
	_bossCounterWindowUntil = if type(raw) == "number" then raw else 0
end

local function _syncTitanEnrageAttr(): ()
	_enrageActive = Workspace:GetAttribute("TitanEnrageActive") == true
end

local function _cleanupAll(): ()
	_clearRigCache()
	if _hitstopActive then
		_hitstopActive = false
		pcall(function()
			RunService:UnbindFromRenderStep(HITSTOP_STEP_NAME)
		end)
	end
	if _renderConn then
		_renderConn:Disconnect()
		_renderConn = nil
	end
	if _childAddedConn then
		_childAddedConn:Disconnect()
		_childAddedConn = nil
	end
	if _childRemovedConn then
		_childRemovedConn:Disconnect()
		_childRemovedConn = nil
	end
	if _animRemoteConn then
		_animRemoteConn:Disconnect()
		_animRemoteConn = nil
	end
	if _finisherRemoteConn then
		_finisherRemoteConn:Disconnect()
		_finisherRemoteConn = nil
	end
	if _cutRemoteConn then
		_cutRemoteConn:Disconnect()
		_cutRemoteConn = nil
	end
	if _staggerRemoteConn then
		_staggerRemoteConn:Disconnect()
		_staggerRemoteConn = nil
	end
	if _bossTelegraphConn then
		_bossTelegraphConn:Disconnect()
		_bossTelegraphConn = nil
	end
	if _counterWindowAttrConn then
		_counterWindowAttrConn:Disconnect()
		_counterWindowAttrConn = nil
	end
	if _enrageAttrConn then
		_enrageAttrConn:Disconnect()
		_enrageAttrConn = nil
	end
	if _playerRemovingConn then
		_playerRemovingConn:Disconnect()
		_playerRemovingConn = nil
	end
	if _vfxFolder and _vfxFolder.Parent then
		_vfxFolder:Destroy()
	end
	_vfxFolder = nil
	_activeDebrisCount = 0
end

function TitanRigAnimator.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_ensureVfxFolder()

	-- erst nach dem Laden, sonst fehlen beim Beitreten noch Teile und der Titan bleibt steif
	task.spawn(function()
		if not game:IsLoaded() then
			game.Loaded:Wait()
		end
		local existing = Workspace:FindFirstChild("ActiveTitan")
		if existing and existing:IsA("Model") and existing ~= _activeTitan then
			_bindTitanModel(existing, true)
		end
	end)

	_childAddedConn = Workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == "ActiveTitan" and child:IsA("Model") then
			_bindTitanModel(child, false)
		end
	end)

	_childRemovedConn = Workspace.ChildRemoved:Connect(function(child: Instance)
		if child == _activeTitan then
			_clearRigCache()
		end
	end)

	_renderConn = RunService.RenderStepped:Connect(_onRenderStepped)
	_animRemoteConn = Remotes.get("TitanAnimEvent").OnClientEvent:Connect(_handleTitanAnimEvent)
	_finisherRemoteConn = Remotes.get("TitanCollapseFinisher").OnClientEvent
		:Connect(_handleTitanCollapseFinisher)
	_cutRemoteConn = Remotes.get("CutVfx").OnClientEvent:Connect(_handleCutVfx)
	_staggerRemoteConn = Remotes.get("TitanStaggerState").OnClientEvent
		:Connect(_handleTitanStaggerState)
	_bossTelegraphConn = Remotes.get("BossTelegraphFx").OnClientEvent
		:Connect(_handleBossTelegraphFx)

	_syncBossCounterWindowAttr()
	_syncTitanEnrageAttr()
	_counterWindowAttrConn = Workspace:GetAttributeChangedSignal("BossCounterWindowUntil")
		:Connect(_syncBossCounterWindowAttr)
	_enrageAttrConn = Workspace:GetAttributeChangedSignal("TitanEnrageActive")
		:Connect(_syncTitanEnrageAttr)

	_playerRemovingConn = Players.PlayerRemoving:Connect(function(player: Player)
		if player == _localPlayer then
			_cleanupAll()
		end
	end)
end

return TitanRigAnimator
