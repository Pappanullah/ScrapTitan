--!strict

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

type AudioEngineLike = {
	pulseHaptic: (number, number) -> (),
	playOverchargeBreach: ((Vector3?) -> ())?,
	playResonanceStagger: (() -> ())?,
	playSmelterPayout: ((Vector3?) -> ())?,
	playOverchargedRailgun: ((Vector3?) -> ())?,
	playStaggerExecution: (() -> ())?,
	playOverheatCut: ((Vector3?) -> ())?,
	playSpotlightSweep: ((string) -> ())?,
	playCoreLockOn: (() -> ())?,
	playTelemetryPing: (() -> ())?,
	playRailgunCharge: (() -> ())?,
	playCoreExtractionConfirm: ((Vector3?) -> ())?,
	playShieldBreak: ((Vector3?) -> ())?,
	playSynergyOverdrive: (() -> ())?,
	playEndgameBossSpawn: (() -> ())?,
	playPrestigeChime: (() -> ())?,
	playMagneticSurge: (("Charging" | "Surge") -> ())?,
}

type GeyserVisualMode = "Idle" | "Telegraph" | "Active"

type GeyserAssembly = {
	index: number,
	basePos: Vector3,
	root: Model,
	warningRing: Part,
	warningLight: PointLight,
	launchFlashRing: Part,
	columnCore: Part,
	columnSheath: Part,
	emitterBase: Part,
	telegraphEmitter: ParticleEmitter,
	eruptionEmitter: ParticleEmitter,
	sparkEmitter: ParticleEmitter,
	mode: GeyserVisualMode,
	activeTweens: { Tween },
}

local CombatVfxController = {}

local MAX_DEBRIS_SHARDS = 24
local MAX_BREACH_RINGS = 24
local MAX_STAGGER_RINGS = 24
local MAX_SMELTER_SPARKS = 24
local MAX_EXECUTION_RINGS = 24
local MAX_LOCKON_RINGS = 24
local MAX_RAILGUN_CHARGE_BEAMS = 4
local MAX_EXTRACTION_BEAMS = 8
local MAX_SHIELD_BREAK_RINGS = 8
local MAX_SYNERGY_RINGS = 12
local MAX_ENDGAME_AURA_RINGS = 8
local MAX_PRESTIGE_PULSES = 8
local MAX_MAGNETIC_ARCS = 8
local MAX_ENDGAME_ATTACK_RINGS = 12
local MAX_DAMAGE_NUMBERS = 24
local MAX_EXPANDING_RINGS = 24
local EXTRACTION_BEAM_DURATION = 1.05
local SHIELD_BREAK_RING_DURATION = 0.52
local SYNERGY_RING_DURATION = 0.62
local ENDGAME_AURA_RING_DURATION = 0.78
local PRESTIGE_PULSE_DURATION = 0.72
local MAGNETIC_ARC_CHARGING_DURATION = 0.72
local MAGNETIC_ARC_SURGE_DURATION = 0.88
local ENDGAME_COUNTER_RING_DURATION = 0.68
local ENDGAME_COUNTER_HITSTOP_DURATION = 0.035
local ENDGAME_COUNTER_HITSTOP_FOV = 67.0
local ENDGAME_COUNTER_KICK_FOV = 76.0
local MAGNETIC_ARC_HITSTOP_DURATION = 0.035
local MAGNETIC_ARC_HITSTOP_FOV = 67.5
local MAGNETIC_ARC_KICK_FOV = 75.5
local PRESTIGE_HITSTOP_DURATION = 0.035
local PRESTIGE_HITSTOP_FOV = 67.0
local PRESTIGE_KICK_FOV = 75.5
local ENDGAME_HITSTOP_DURATION = 0.045
local ENDGAME_HITSTOP_FOV = 66.0
local ENDGAME_KICK_FOV = 77.5
local SYNERGY_HITSTOP_DURATION = 0.035
local SYNERGY_HITSTOP_FOV = 67.0
local SYNERGY_KICK_FOV = 75.5
local SHIELD_BREAK_HITSTOP_DURATION = 0.04
local SHIELD_BREAK_HITSTOP_FOV = 66.5
local SHIELD_BREAK_KICK_FOV = 76.5
local STAGGER_HITSTOP_DURATION = 0.06
local STAGGER_HITSTOP_FOV = 64
local STAGGER_KICK_FOV = 77
local SHARD_LIFETIME = 1.1
local SHARDS_PER_DETACH = 5
local DAMAGE_NUMBER_DURATION = 0.75
local RAILGUN_VFX_DURATION = 0.55
local IMPACT_RING_DURATION = 0.22
local DEFAULT_FOV = 70
local IMPACT_PULSE_FOV = 73.5
local AERIAL_PULSE_FOV = 74.5
local AERIAL_CHAIN2_PULSE_FOV = 76.0
local AERIAL_CHAIN3_PULSE_FOV = 78.0
local BREACH_HITSTOP_DURATION = 0.045
local BREACH_HITSTOP_FOV = 65.5
local BREACH_KICK_FOV = 78.5
local OVERLOAD_BURST_FOV = 75.5
local FINISHER_ANTICIPATION_FOV = 61
local FINISHER_HITSTOP_FOV = 57.5
local FINISHER_HITSTOP_DURATION = 0.06
local FINISHER_AFTERMATH_FOV = 76
local EXECUTION_HITSTOP_FOV = 55.5
local EXECUTION_HITSTOP_DURATION = 0.07
local EXECUTION_AFTERMATH_FOV = 79
local FINISHER_FINAL_RING_RADIUS = 46

type FinisherDetonationSpec = {
	delaySec: number,
	offset: Vector3,
	blastDiameter: number,
	ringDiameter: number,
	shakeIntensity: number,
}

local FINISHER_DETONATIONS: { FinisherDetonationSpec } = {
	{
		delaySec = 0.50,
		offset = Vector3.new(0, 10.5, 1.0),
		blastDiameter = 17,
		ringDiameter = 28,
		shakeIntensity = 0.85,
	},
	{
		delaySec = 0.76,
		offset = Vector3.new(-8.5, 13.0, 0.5),
		blastDiameter = 15,
		ringDiameter = 24,
		shakeIntensity = 0.75,
	},
	{
		delaySec = 1.02,
		offset = Vector3.new(8.5, 13.0, -0.5),
		blastDiameter = 15,
		ringDiameter = 24,
		shakeIntensity = 0.75,
	},
	{
		delaySec = 1.28,
		offset = Vector3.new(-6.0, 4.5, 1.5),
		blastDiameter = 16,
		ringDiameter = 26,
		shakeIntensity = 0.8,
	},
	{
		delaySec = 1.55,
		offset = Vector3.new(6.0, 5.5, 1.0),
		blastDiameter = 18,
		ringDiameter = 30,
		shakeIntensity = 0.9,
	},
}

local GEYSER_COUNT = 4
local GEYSER_RADIUS = 46
local GEYSER_BASE_Y = 1.2
local GEYSER_COLUMN_HEIGHT = 36
local GEYSER_ANGLES: { number } = {
	math.pi * 0.25,
	math.pi * 0.75,
	math.pi * 1.25,
	math.pi * 1.75,
}

local _localPlayer = Players.LocalPlayer
local _rng = Random.new()
local _initialized = false
local _activeDebrisCount = 0
local _activeBreachRings = 0
local _activeStaggerRings = 0
local _activeSmelterSparks = 0
local _activeExecutionRings = 0
local _activeDamageNumbers = 0
local _activeExpandingRings = 0
local _remoteConns: { RBXScriptConnection } = {}
local _titanStateSyncConn: RBXScriptConnection? = nil
local _staggerRemoteConn: RBXScriptConnection? = nil
local _stateSyncConn: RBXScriptConnection? = nil
local _telemetryPromptConn: RBXScriptConnection? = nil
local _shieldBreakAttrConn: RBXScriptConnection? = nil
local _shieldBreakRemoteConn: RBXScriptConnection? = nil
local _shieldBreakRemotesChildConn: RBXScriptConnection? = nil
local _lastShieldBreakUntil = 0
local _lastShieldBreakActive = false
local _synergyAttrConn: RBXScriptConnection? = nil
local _lastSynergyOverdriveUntil = 0
local _endgameTierAttrConn: RBXScriptConnection? = nil
local _lastEndgameTier = 0
local _monumentBuffAttrConn: RBXScriptConnection? = nil
local _lastMonumentBuffUntil = 0
local _lastMonumentPromptPos: Vector3? = nil
local _magneticSurgeAttrConn: RBXScriptConnection? = nil
local _lastMagneticSurgeState = ""
local _endgameAttackCounterAttrConn: RBXScriptConnection? = nil
local _lastEndgameAttackCounterUntil = 0
local _vfxFolder: Folder? = nil
local _audioEngineResolved = false
local _audioEngine: AudioEngineLike? = nil
local _fovPulseToken = 0
local _activeFovTween: Tween? = nil
local _activeMortarConns: { RBXScriptConnection } = {}
local _geyserPositions: { [number]: Vector3 } = {}
local _geysers: { [number]: GeyserAssembly } = {}
local _geyserPulseConn: RBXScriptConnection? = nil
local _geyserPulseTime = 0
local _lastOverloadActive = false
local _overloadLockOnActive = false
local _staggerLockOnActive = false
local _lockOnPulseConn: RBXScriptConnection? = nil
local _lockOnPulseTime = 0
local _railgunChargeBeamConn: RBXScriptConnection? = nil
local _railgunChargePulseTime = 0
local _extractionBeamConn: RBXScriptConnection? = nil
local _lastSocketPromptPos: Vector3? = nil
local _lastSocketPromptTime = 0
local _socketCoreSnapshotInitialized = false
local _lastSocketCoreIds: { [number]: string } = {}
local _finisherToken = 0
local _finisherTweens: { Tween } = {}
local _finisherParts: { Instance } = {}
local _aerialTrailToken = 0
local _aerialTrail: Trail? = nil
local _aerialAtt0: Attachment? = nil
local _aerialAtt1: Attachment? = nil

local function _isLowVfx(): boolean
	return _localPlayer:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
end

local function _isAudioMuted(): boolean
	return _localPlayer:GetAttribute("MuteAudio") == true
end

local function _trackMortarConn(conn: RBXScriptConnection): ()
	table.insert(_activeMortarConns, conn)
end

local function _untrackMortarConn(conn: RBXScriptConnection): ()
	for i = #_activeMortarConns, 1, -1 do
		if _activeMortarConns[i] == conn then
			table.remove(_activeMortarConns, i)
			break
		end
	end
end

local function _getAudioEngine(): AudioEngineLike?
	if _audioEngineResolved then
		return _audioEngine
	end
	_audioEngineResolved = true

	local parent = script.Parent
	if not parent then
		return nil
	end
	local mod = parent:FindFirstChild("AudioEngineController")
	if mod and mod:IsA("ModuleScript") then
		local ok, loaded = pcall(require, mod)
		if ok and type(loaded) == "table" and type((loaded :: any).pulseHaptic) == "function" then
			_audioEngine = loaded :: AudioEngineLike
		end
	end
	return _audioEngine
end

-- "Ringe" sind volle Scheiben: die grossen bleiben blass, sonst faerben sie das halbe Bild
local function _paleBigDiscs(part: Instance): ()
	if not part:IsA("Part") or part.Shape ~= Enum.PartType.Cylinder then
		return
	end
	local function apply(): ()
		local flat = part.Size.X < 1 and part.Size.Y > 8
		part.LocalTransparencyModifier = if flat then 0.6 else 0
	end
	part:GetPropertyChangedSignal("Size"):Connect(apply)
	apply()
end

local function _ensureVfxFolder(): Folder
	if _vfxFolder and _vfxFolder.Parent then
		return _vfxFolder
	end
	local existing = Workspace:FindFirstChild("ClientCombatVfx")
	if existing and existing:IsA("Folder") then
		_vfxFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "ClientCombatVfx"
	folder.Parent = Workspace
	_vfxFolder = folder
	return folder
end

local function _spawnRingTelegraph(payload: Remotes.BossAttackTelegraphPayload): ()
	local folder = _ensureVfxFolder()
	local center = payload.targetPos or payload.origin
	local duration = math.max(0.15, payload.duration)
	local targetDiameter = math.max(2, payload.radius * 2)
	local startDiameter = targetDiameter * 0.25
	local ringCFrame = CFrame.new(center + Vector3.new(0, 0.15, 0))
		* CFrame.Angles(0, 0, math.rad(90))

	local ring = Instance.new("Part")
	ring.Name = "TelegraphRing_" .. payload.kind
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = payload.accentColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	-- grosse Flaechen blass halten, sonst ueberfluten sie das ganze Bild
	local base = if targetDiameter > 30 then 0.8 else 0.45
	ring.Transparency = base
	ring.Size = Vector3.new(0.22, startDiameter, startDiameter)
	ring.CFrame = ringCFrame
	ring.Parent = folder

	local growTween = TweenService:Create(
		ring,
		TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Size = Vector3.new(0.22, targetDiameter, targetDiameter),
			Transparency = base,
		}
	)
	growTween:Play()

	local elapsed = 0
	local pulseConn: RBXScriptConnection
	pulseConn = RunService.Heartbeat:Connect(function(dt: number)
		if not ring.Parent then
			pulseConn:Disconnect()
			return
		end
		elapsed += dt
		if elapsed >= duration then
			pulseConn:Disconnect()
			return
		end
		local pulse = 0.5 + 0.5 * math.sin(elapsed * 18)
		ring.Transparency = base + pulse * 0.12
	end)

	task.delay(duration, function()
		if pulseConn.Connected then
			pulseConn:Disconnect()
		end
		if not ring.Parent then
			return
		end
		ring.Color = Color3.new(1, 1, 1)
		ring.Transparency = base - 0.25
		local flashTween = TweenService:Create(
			ring,
			TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Size = Vector3.new(0.35, targetDiameter * 1.08, targetDiameter * 1.08),
				Transparency = 1,
			}
		)
		flashTween:Play()
		flashTween.Completed:Connect(function()
			if ring.Parent then
				ring:Destroy()
			end
		end)
	end)
end

local function _spawnLaserSweepTelegraph(payload: Remotes.BossAttackTelegraphPayload): ()
	local folder = _ensureVfxFolder()
	local origin = payload.origin
	local duration = math.max(0.2, payload.duration)
	local length = math.max(12, payload.radius)

	local beam = Instance.new("Part")
	beam.Name = "TelegraphLaserSweep"
	beam.Shape = Enum.PartType.Cylinder
	beam.Material = Enum.Material.Neon
	beam.Color = payload.accentColor
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.CastShadow = false
	beam.Transparency = 0.25
	beam.Size = Vector3.new(length, 1.1, 1.1)
	beam.CFrame = CFrame.new(origin) * CFrame.new(length * 0.5, 0, 0)
	beam.Parent = folder

	local elapsed = 0
	local sweepConn: RBXScriptConnection
	sweepConn = RunService.Heartbeat:Connect(function(dt: number)
		if not beam.Parent then
			sweepConn:Disconnect()
			return
		end
		elapsed += dt
		local alpha = math.clamp(elapsed / duration, 0, 1)
		local angle = alpha * math.pi * 2
		beam.CFrame = CFrame.new(origin)
			* CFrame.Angles(0, angle, 0)
			* CFrame.new(length * 0.5, 0, 0)

		if alpha >= 1 then
			sweepConn:Disconnect()
			beam:Destroy()
		end
	end)
end

local function _spawnMortarImpactBurst(targetPos: Vector3, radius: number, accentColor: Color3): ()
	local folder = _ensureVfxFolder()
	local floorPos = targetPos + Vector3.new(0, 0.25, 0)
	local fieryColor = Color3.fromRGB(255, 110, 35):Lerp(accentColor, 0.35)
	local craterDiameter = math.max(8, radius * 2.1)

	-- Crater flash ring expanding across impact zone
	local craterRing = Instance.new("Part")
	craterRing.Name = "MortarCraterFlashRing"
	craterRing.Shape = Enum.PartType.Cylinder
	craterRing.Material = Enum.Material.Neon
	craterRing.Color = Color3.fromRGB(255, 225, 130)
	craterRing.Anchored = true
	craterRing.CanCollide = false
	craterRing.CanQuery = false
	craterRing.CastShadow = false
	craterRing.Transparency = 0.08
	craterRing.Size = Vector3.new(0.45, 3.2, 3.2)
	craterRing.CFrame = CFrame.new(floorPos) * CFrame.Angles(0, 0, math.rad(90))
	craterRing.Parent = folder

	local craterLight = Instance.new("PointLight")
	craterLight.Name = "MortarCraterLight"
	craterLight.Color = fieryColor
	craterLight.Brightness = 11
	craterLight.Range = math.max(24, radius * 2.2)
	craterLight.Parent = craterRing

	local ringInfo = TweenInfo.new(0.46, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(craterLight, ringInfo, { Brightness = 0, Range = 6 }):Play()
	local craterTween = TweenService:Create(craterRing, ringInfo, {
		Size = Vector3.new(0.18, craterDiameter, craterDiameter),
		Color = fieryColor,
		Transparency = 1,
	})
	craterTween:Play()
	craterTween.Completed:Connect(function()
		if craterRing.Parent then
			craterRing:Destroy()
		end
	end)
	task.delay(0.65, function()
		if craterRing.Parent then
			craterRing:Destroy()
		end
	end)

	-- Molten splash flash core
	local splashCore = Instance.new("Part")
	splashCore.Name = "MortarSplashCore"
	splashCore.Shape = Enum.PartType.Ball
	splashCore.Material = Enum.Material.Neon
	splashCore.Color = Color3.fromRGB(255, 195, 75)
	splashCore.Anchored = true
	splashCore.CanCollide = false
	splashCore.CanQuery = false
	splashCore.CastShadow = false
	splashCore.Transparency = 0.05
	splashCore.Size = Vector3.new(3.0, 3.0, 3.0)
	splashCore.Position = floorPos + Vector3.new(0, 1.0, 0)
	splashCore.Parent = folder

	if not _isLowVfx() then
		local splashEmitter = Instance.new("ParticleEmitter")
		splashEmitter.Name = "MoltenSplashParticles"
		splashEmitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 140)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 115, 30)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 30, 15)),
		})
		splashEmitter.LightEmission = 1
		splashEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.1),
			NumberSequenceKeypoint.new(0.6, 0.7),
			NumberSequenceKeypoint.new(1, 0.1),
		})
		splashEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		splashEmitter.Lifetime = NumberRange.new(0.35, 0.75)
		splashEmitter.Rate = 0
		splashEmitter.Speed = NumberRange.new(18, 42)
		splashEmitter.SpreadAngle = Vector2.new(75, 75)
		splashEmitter.EmissionDirection = Enum.NormalId.Top
		splashEmitter.Acceleration = Vector3.new(0, -68, 0)
		splashEmitter.Parent = splashCore
		splashEmitter:Emit(28)

		-- Small arcing molten slag droplets
		for i = 1, 5 do
			local angle = (i / 5) * math.pi * 2 + _rng:NextNumber(-0.35, 0.35)
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local drop = Instance.new("Part")
			drop.Name = "MortarSlagDroplet"
			drop.Shape = Enum.PartType.Ball
			drop.Material = Enum.Material.Neon
			drop.Color = if i % 2 == 0 then Color3.fromRGB(255, 200, 75) else fieryColor
			drop.Size = Vector3.new(0.7, 0.7, 0.7)
			drop.Anchored = false
			drop.CanCollide = false
			drop.CanQuery = false
			drop.CastShadow = false
			drop.Position = floorPos + Vector3.new(0, 1.2, 0)
			drop.Parent = folder
			drop.AssemblyLinearVelocity = dir * _rng:NextNumber(14, 28)
				+ Vector3.new(0, _rng:NextNumber(18, 32), 0)
			task.delay(0.85, function()
				if drop.Parent then
					drop:Destroy()
				end
			end)
		end
	end

	local splashInfo = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local splashTween = TweenService:Create(splashCore, splashInfo, {
		Size = Vector3.new(craterDiameter * 0.52, craterDiameter * 0.42, craterDiameter * 0.52),
		Position = floorPos + Vector3.new(0, 2.8, 0),
		Color = fieryColor,
		Transparency = 1,
	})
	splashTween:Play()
	task.delay(0.95, function()
		if splashCore.Parent then
			splashCore:Destroy()
		end
	end)

	-- Proximity camera shake, SFX & haptics
	local character = _localPlayer.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if hrp and hrp:IsA("BasePart") then
		local dist = (hrp.Position - targetPos).Magnitude
		local feelRange = math.max(38, radius * 3.0)
		if dist <= feelRange then
			local falloff = 1 - (dist / feelRange) * 0.65
			FeedbackController.shake(0.6 * falloff, 0.28)
			if not _isAudioMuted() then
				FeedbackController.playSfx("TITAN_IMPACT")
			end
			local audioEngine = _getAudioEngine()
			if audioEngine then
				audioEngine.pulseHaptic(0.65 * falloff, 0.18)
			end
		end
	end
end

local function _spawnSlagMortarProjectile(payload: Remotes.BossAttackTelegraphPayload): ()
	local folder = _ensureVfxFolder()
	local origin = payload.origin
	local targetPos = payload.targetPos or payload.origin
	local duration = math.max(0.25, payload.duration)
	local accentColor = payload.accentColor or Color3.fromRGB(255, 85, 45)
	local lowVfx = _isLowVfx()

	-- Quadratic Bezier control point so exact arc apex at t=0.5 equals max(origin.Y, targetPos.Y) + 28
	local p0 = origin
	local p2 = targetPos + Vector3.new(0, 0.6, 0)
	local peakY = math.max(origin.Y, targetPos.Y) + 28
	local controlY = 2 * peakY - (p0.Y + p2.Y) * 0.5
	local p1 = Vector3.new((p0.X + p2.X) * 0.5, controlY, (p0.Z + p2.Z) * 0.5)

	local shell = Instance.new("Part")
	shell.Name = "SlagMortarProjectile"
	shell.Shape = Enum.PartType.Ball
	shell.Material = Enum.Material.Neon
	shell.Color = Color3.fromRGB(255, 165, 45):Lerp(accentColor, 0.35)
	shell.Size = Vector3.new(2.4, 2.4, 2.4)
	shell.Anchored = true
	shell.CanCollide = false
	shell.CanQuery = false
	shell.CastShadow = false
	shell.CFrame = CFrame.new(p0)
	shell.Parent = folder

	local shellLight = Instance.new("PointLight")
	shellLight.Name = "MortarShellLight"
	shellLight.Color = Color3.fromRGB(255, 130, 40)
	shellLight.Brightness = 6
	shellLight.Range = 22
	shellLight.Parent = shell

	local att0 = Instance.new("Attachment")
	att0.Position = Vector3.new(0, 0.9, 0)
	att0.Parent = shell

	local att1 = Instance.new("Attachment")
	att1.Position = Vector3.new(0, -0.9, 0)
	att1.Parent = shell

	local trail = Instance.new("Trail")
	trail.Name = "MortarEmberTrail"
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 235, 130)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 115, 30)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 35, 20)),
	})
	trail.LightEmission = 1
	trail.Lifetime = 0.36
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.12),
	})
	trail.Parent = shell

	local emberEmitter: ParticleEmitter? = nil
	if not lowVfx then
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "MortarEmberSparks"
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 230, 120)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 75, 25)),
		})
		emitter.LightEmission = 1
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 0.08),
		})
		emitter.Transparency = NumberSequence.new(0.1, 1)
		emitter.Lifetime = NumberRange.new(0.22, 0.45)
		emitter.Rate = 32
		emitter.Speed = NumberRange.new(2, 7)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Acceleration = Vector3.new(0, -18, 0)
		emitter.Parent = shell
		emberEmitter = emitter
	end

	local elapsed = 0
	local finished = false
	local moveConn: RBXScriptConnection

	local function finishProjectile(triggerImpact: boolean): ()
		if finished then
			return
		end
		finished = true
		if moveConn.Connected then
			moveConn:Disconnect()
		end
		_untrackMortarConn(moveConn)

		if triggerImpact then
			_spawnMortarImpactBurst(targetPos, payload.radius, accentColor)
		end

		if shell.Parent then
			shell.Transparency = 1
			shellLight.Enabled = false
			trail.Enabled = false
			if emberEmitter then
				emberEmitter.Enabled = false
			end
			task.delay(0.4, function()
				if shell.Parent then
					shell:Destroy()
				end
			end)
		end
	end

	moveConn = RunService.Heartbeat:Connect(function(dt: number)
		if not shell.Parent then
			finishProjectile(false)
			return
		end

		elapsed += dt
		local t = math.clamp(elapsed / duration, 0, 1)
		local inv = 1 - t
		local pos = (p0 * (inv * inv)) + (p1 * (2 * inv * t)) + (p2 * (t * t))
		local tangent = ((p1 - p0) * (2 * inv)) + ((p2 - p1) * (2 * t))

		if tangent.Magnitude > 0.05 then
			shell.CFrame = CFrame.lookAt(pos, pos + tangent)
		else
			shell.CFrame = CFrame.new(pos)
		end

		if t >= 1 then
			finishProjectile(true)
		end
	end)
	_trackMortarConn(moveConn)

	-- Deterministic fallback cleanup in case frame delta stalls
	task.delay(duration + 0.6, function()
		if not finished then
			finishProjectile(false)
		elseif shell.Parent then
			shell:Destroy()
		end
	end)
end

local _spawnVoidPullTelegraph: ((Remotes.BossAttackTelegraphPayload) -> ())? = nil
local _spawnSolarFlareSweepTelegraph: ((Remotes.BossAttackTelegraphPayload) -> ())? = nil

local function _handleBossAttackTelegraph(payload: Remotes.BossAttackTelegraphPayload): ()
	if type(payload) ~= "table" then
		return
	end
	local kind: string = tostring(payload.kind)
	if kind == "LaserSweep" then
		_spawnLaserSweepTelegraph(payload)
	elseif kind == "SlagMortar" then
		_spawnRingTelegraph(payload)
		_spawnSlagMortarProjectile(payload)
	elseif kind == "VoidPull" and _spawnVoidPullTelegraph then
		_spawnVoidPullTelegraph(payload)
	elseif kind == "SolarFlareSweep" and _spawnSolarFlareSweepTelegraph then
		_spawnSolarFlareSweepTelegraph(payload)
	else
		_spawnRingTelegraph(payload)
	end
end

local function _pulseFov(targetFov: number): ()
	if _localPlayer:GetAttribute("DisableCameraShake") == true then
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	_fovPulseToken += 1
	local token = _fovPulseToken

	if _activeFovTween then
		_activeFovTween:Cancel()
		_activeFovTween = nil
	end

	local pulseIn = TweenService:Create(
		camera,
		TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ FieldOfView = targetFov }
	)
	_activeFovTween = pulseIn
	pulseIn:Play()

	task.delay(0.07, function()
		if token ~= _fovPulseToken then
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
		local pulseOut = TweenService:Create(
			currentCam,
			TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ FieldOfView = DEFAULT_FOV }
		)
		_activeFovTween = pulseOut
		pulseOut:Play()
	end)
end

local function _spawnExpandingRing(
	name: string,
	position: Vector3,
	startColor: Color3,
	endColor: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
): ()
	if _isLowVfx() or _activeExpandingRings >= MAX_EXPANDING_RINGS then
		return
	end
	_activeExpandingRings += 1

	local folder = _ensureVfxFolder()
	local ring = Instance.new("Part")
	ring.Name = name
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = startColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.08
	ring.Size = Vector3.new(0.16, startDiameter, startDiameter)
	ring.CFrame = CFrame.new(position)
		* CFrame.Angles(_rng:NextNumber(-0.35, 0.35), _rng:NextNumber(0, math.pi * 2), math.rad(90))
	ring.Parent = folder

	local ringLight = Instance.new("PointLight")
	ringLight.Name = name .. "Light"
	ringLight.Color = startColor
	ringLight.Brightness = 4
	ringLight.Range = 10
	ringLight.Parent = ring

	local ringInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ringLight, ringInfo, {
		Brightness = 0,
		Range = 2,
	}):Play()

	local ringTween = TweenService:Create(ring, ringInfo, {
		Size = Vector3.new(0.08, endDiameter, endDiameter),
		Color = endColor,
		Transparency = 1,
	})
	local released = false
	local function releaseRing(): ()
		if released then
			return
		end
		released = true
		_activeExpandingRings = math.max(0, _activeExpandingRings - 1)
		if ring.Parent then
			ring:Destroy()
		end
	end
	ringTween:Play()
	ringTween.Completed:Connect(releaseRing)
	task.delay(duration + 0.1, releaseRing)
end

local function _triggerImpactJuiceKick(payload: Remotes.DamageNumberPayload): ()
	if require(game:GetService("ReplicatedStorage").Shared.config.FeatureFlags).NEW_CUT then
		return
	end
	-- Subtle FOV pulse (70 -> 73.5 -> 70), respecting DisableCameraShake
	_pulseFov(IMPACT_PULSE_FOV)

	-- Tiny expanding glowing neon impact ring at payload.position (0.22s tween)
	local ringColor = if payload.isCrit
		then Color3.fromRGB(255, 215, 70)
		else Color3.fromRGB(80, 245, 255)
	_spawnExpandingRing(
		"ImpactJuiceRing",
		payload.position,
		ringColor,
		ringColor,
		1.2,
		6.2,
		IMPACT_RING_DURATION
	)
end

local function _triggerAerialImpactKick(payload: Remotes.DamageNumberPayload, chain: number): ()
	-- Escalating aerial FOV kick (1 -> 74.5, 2 -> 76.0, 3+ -> 78.0), respecting DisableCameraShake
	local targetFov = if chain >= 3
		then AERIAL_CHAIN3_PULSE_FOV
		elseif chain == 2 then AERIAL_CHAIN2_PULSE_FOV
		else AERIAL_PULSE_FOV
	_pulseFov(targetFov)

	if chain >= 2 then
		local outerColor = if chain >= 3
			then Color3.fromRGB(255, 95, 240)
			else Color3.fromRGB(255, 215, 70)
		local outerDiameter = if chain >= 3 then 11.5 else 9.8
		-- Dual concentric AirShockwaveRing: inner cyan + outer gold (x2) or plasma-magenta (x3)
		_spawnExpandingRing(
			"AirShockwaveRing",
			payload.position,
			Color3.fromRGB(105, 248, 255),
			Color3.fromRGB(105, 248, 255),
			1.4,
			7.5,
			0.26
		)
		_spawnExpandingRing(
			"AirShockwaveRing",
			payload.position,
			outerColor,
			outerColor,
			2.2,
			outerDiameter,
			0.34
		)
	else
		-- Expanding cyan-gold air shockwave ring at payload.position
		_spawnExpandingRing(
			"AirShockwaveRing",
			payload.position,
			Color3.fromRGB(105, 248, 255),
			Color3.fromRGB(255, 215, 85),
			1.5,
			8.2,
			0.28
		)
	end

	local audioEngine = _getAudioEngine()
	if audioEngine then
		audioEngine.pulseHaptic(0.55, 0.12)
	end
end

local function _handleDamageNumber(payload: Remotes.DamageNumberPayload): ()
	if type(payload) ~= "table" or typeof(payload.position) ~= "Vector3" then
		return
	end
	local isBreach = payload.isBreach == true
	local isOverheatZone = payload.isOverheatZone == true

	local chain = if type(payload.aerialChain) == "number"
		then payload.aerialChain
		elseif payload.isAerial == true then 1
		else 0
	if chain > 0 then
		_triggerAerialImpactKick(payload, chain)
	elseif payload.isCrit or payload.isOverdrive then
		_triggerImpactJuiceKick(payload)
	end

	if isOverheatZone then
		local audioEngine = _getAudioEngine()
		if audioEngine and audioEngine.playOverheatCut then
			audioEngine.playOverheatCut(payload.position)
		end
	end

	if
		_localPlayer:GetAttribute("HideDamageNumbers") == true
		or _activeDamageNumbers >= MAX_DAMAGE_NUMBERS
	then
		return
	end
	_activeDamageNumbers += 1

	local folder = _ensureVfxFolder()
	local jitter = Vector3.new(
		_rng:NextNumber(-1.4, 1.4),
		_rng:NextNumber(0.2, 1.2),
		_rng:NextNumber(-1.4, 1.4)
	)
	local startPos = payload.position + jitter

	local anchor = Instance.new("Part")
	anchor.Name = "DamageNumberAnchor"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = startPos
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Parent = folder

	local billboard = Instance.new("BillboardGui")
	billboard.Size = if isBreach and isOverheatZone
		then UDim2.fromOffset(320, 72)
		elseif isBreach then UDim2.fromOffset(270, 68)
		elseif isOverheatZone then UDim2.fromOffset(245, 58)
		else UDim2.fromOffset(180, 46)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.Parent = anchor

	local prefix = ""
	local textColor = Color3.fromRGB(255, 255, 255)
	if payload.isOverdrive and payload.isCrit then
		prefix = "OVERDRIVE CRIT "
		textColor = Color3.fromRGB(255, 215, 70)
	elseif payload.isCrit then
		prefix = "CRIT "
		textColor = Color3.fromRGB(255, 215, 70)
	elseif payload.isOverdrive then
		prefix = "OVERDRIVE "
		textColor = Color3.fromRGB(80, 245, 255)
	end
	if chain >= 3 then
		prefix = "LUFT ×3 " .. prefix
		textColor = Color3.fromRGB(255, 95, 240)
	elseif chain == 2 then
		prefix = "LUFT ×2 " .. prefix
		textColor = Color3.fromRGB(255, 215, 70)
	elseif chain == 1 then
		prefix = "LUFT 1.6× " .. prefix
		textColor = Color3.fromRGB(105, 248, 255)
	end
	if isBreach and isOverheatZone then
		prefix = "⚡ BREACH +25% ⚡ OVERHEAT +25% " .. prefix
		textColor = Color3.new(1, 1, 1)
	elseif isBreach then
		prefix = "⚡ BREACH +25% " .. prefix
		textColor = Color3.new(1, 1, 1)
	elseif isOverheatZone then
		prefix = "⚡ OVERHEAT +25% " .. prefix
		textColor = Color3.new(1, 1, 1)
	end

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = prefix .. tostring(payload.amount)
	label.TextColor3 = textColor
	label.TextStrokeColor3 = if isBreach
		then Color3.fromRGB(38, 10, 36)
		elseif isOverheatZone then Color3.fromRGB(48, 16, 4)
		else Color3.fromRGB(12, 14, 18)
	label.TextStrokeTransparency = 0
	label.Parent = billboard

	-- O75: Zahl ploppt auf (nicht bei reduzierter Bewegung)
	if
		not isBreach
		and not isOverheatZone
		and _localPlayer:GetAttribute("ReducedMotion") ~= true
	then
		local fullSize = billboard.Size
		billboard.Size = UDim2.fromOffset(fullSize.X.Offset * 0.4, fullSize.Y.Offset * 0.4)
		TweenService:Create(
			billboard,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = fullSize }
		):Play()
	end

	if isBreach then
		local gradient = Instance.new("UIGradient")
		gradient.Color =
			ColorSequence.new(Color3.fromRGB(255, 215, 70), Color3.fromRGB(255, 75, 225))
		gradient.Rotation = 15
		gradient.Parent = label

		TweenService
			:Create(
				billboard,
				TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					Size = if isOverheatZone
						then UDim2.fromOffset(280, 62)
						else UDim2.fromOffset(235, 58),
				}
			)
			:Play()
	elseif isOverheatZone then
		local gradient = Instance.new("UIGradient")
		gradient.Color =
			ColorSequence.new(Color3.fromRGB(255, 220, 85), Color3.fromRGB(255, 105, 25))
		gradient.Rotation = 12
		gradient.Parent = label

		TweenService:Create(
			billboard,
			TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = UDim2.fromOffset(215, 52) }
		):Play()
	end

	local tweenInfo =
		TweenInfo.new(DAMAGE_NUMBER_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(anchor, tweenInfo, {
		Position = startPos + Vector3.new(0, 3.6, 0),
	}):Play()

	local textTween = TweenService:Create(label, tweenInfo, {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	local released = false
	local function releaseDamageNumber(): ()
		if released then
			return
		end
		released = true
		_activeDamageNumbers = math.max(0, _activeDamageNumbers - 1)
		if anchor.Parent then
			anchor:Destroy()
		end
	end
	textTween:Play()
	textTween.Completed:Connect(releaseDamageNumber)
	task.delay(DAMAGE_NUMBER_DURATION + 0.1, releaseDamageNumber)
end

local function _spawnMetalShard(origin: Vector3, beamColor: Color3): ()
	if _activeDebrisCount >= MAX_DEBRIS_SHARDS then
		return
	end

	_activeDebrisCount += 1
	local folder = _ensureVfxFolder()

	local shard = Instance.new("Part")
	shard.Name = "MetalDebrisShard"
	shard.Material = Enum.Material.Metal
	shard.Color = Color3.fromRGB(165, 175, 190):Lerp(beamColor, 0.35)
	shard.Size = Vector3.new(
		_rng:NextNumber(0.35, 0.65),
		_rng:NextNumber(0.18, 0.35),
		_rng:NextNumber(0.35, 0.7)
	)
	shard.Anchored = false
	shard.CanCollide = true
	shard.CollisionGroup = "Beute" -- Splitter duerfen keine Figur schieben
	shard.CanQuery = false
	shard.CFrame = CFrame.new(origin)
		* CFrame.Angles(
			_rng:NextNumber(0, math.pi * 2),
			_rng:NextNumber(0, math.pi * 2),
			_rng:NextNumber(0, math.pi * 2)
		)
	shard.Parent = folder

	local outward = Vector3.new(
		_rng:NextNumber(-1, 1),
		_rng:NextNumber(0.45, 1.25),
		_rng:NextNumber(-1, 1)
	).Unit
	shard.AssemblyLinearVelocity = outward * _rng:NextNumber(22, 42)
	shard.AssemblyAngularVelocity =
		Vector3.new(_rng:NextNumber(-14, 14), _rng:NextNumber(-14, 14), _rng:NextNumber(-14, 14))

	local att0 = Instance.new("Attachment")
	att0.Position = Vector3.new(0, 0.1, 0)
	att0.Parent = shard

	local att1 = Instance.new("Attachment")
	att1.Position = Vector3.new(0, -0.1, 0)
	att1.Parent = shard

	local trail = Instance.new("Trail")
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 220, 140), beamColor)
	trail.LightEmission = 1
	trail.Lifetime = 0.22
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.Parent = shard

	local cleaned = false
	local function cleanup(): ()
		if cleaned then
			return
		end
		cleaned = true
		_activeDebrisCount = math.max(0, _activeDebrisCount - 1)
		if shard.Parent then
			shard:Destroy()
		end
	end

	shard.Destroying:Connect(function()
		if not cleaned then
			cleaned = true
			_activeDebrisCount = math.max(0, _activeDebrisCount - 1)
		end
	end)

	task.delay(SHARD_LIFETIME, cleanup)
end

local function _spawnAerialCutBurst(origin: Vector3): ()
	local folder = _ensureVfxFolder()

	for i = 1, 3 do
		if _activeDebrisCount >= MAX_DEBRIS_SHARDS then
			break
		end
		local shardColor = if i % 2 == 1
			then Color3.fromRGB(105, 248, 255)
			else Color3.fromRGB(255, 215, 85)
		_spawnMetalShard(origin + Vector3.new(0, 0.4, 0), shardColor)
	end

	local sparkAnchor = Instance.new("Part")
	sparkAnchor.Name = "AerialCutSparkBurst"
	sparkAnchor.Size = Vector3.new(0.3, 0.3, 0.3)
	sparkAnchor.Position = origin
	sparkAnchor.Anchored = true
	sparkAnchor.CanCollide = false
	sparkAnchor.CanQuery = false
	sparkAnchor.CastShadow = false
	sparkAnchor.Transparency = 1
	sparkAnchor.Parent = folder

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "AerialCutSparks"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(105, 248, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 225, 110)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 185, 45)),
	})
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.32),
		NumberSequenceKeypoint.new(1, 0.04),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.28, 0.55)
	emitter.Rate = 0
	emitter.Speed = NumberRange.new(18, 36)
	emitter.SpreadAngle = Vector2.new(38, 38)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Acceleration = Vector3.new(0, -18, 0)
	emitter.Parent = sparkAnchor
	emitter:Emit(14)

	task.delay(0.7, function()
		if sparkAnchor.Parent then
			sparkAnchor:Destroy()
		end
	end)
end

local function _spawnAerialChainNovaBurst(origin: Vector3): ()
	local folder = _ensureVfxFolder()

	for i = 1, 4 do
		if _activeDebrisCount >= MAX_DEBRIS_SHARDS then
			break
		end
		local shardColor = if i % 2 == 1
			then Color3.fromRGB(255, 215, 70)
			else Color3.fromRGB(255, 95, 240)
		_spawnMetalShard(origin + Vector3.new(0, 0.5, 0), shardColor)
	end

	local novaAnchor = Instance.new("Part")
	novaAnchor.Name = "AerialChainNovaBurst"
	novaAnchor.Size = Vector3.new(0.3, 0.3, 0.3)
	novaAnchor.Position = origin
	novaAnchor.Anchored = true
	novaAnchor.CanCollide = false
	novaAnchor.CanQuery = false
	novaAnchor.CastShadow = false
	novaAnchor.Transparency = 1
	novaAnchor.Parent = folder

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "AerialChainNovaSparks"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 140)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 215, 70)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 95, 240)),
	})
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.42),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.02),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.32, 0.62)
	emitter.Rate = 0
	emitter.Speed = NumberRange.new(22, 44)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Acceleration = Vector3.new(0, -14, 0)
	emitter.Parent = novaAnchor
	emitter:Emit(24)

	task.delay(0.8, function()
		if novaAnchor.Parent then
			novaAnchor:Destroy()
		end
	end)
end

local function _spawnBreachRing(
	position: Vector3,
	startColor: Color3,
	endColor: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
): ()
	if _activeBreachRings >= MAX_BREACH_RINGS then
		return
	end
	_activeBreachRings += 1

	local folder = _ensureVfxFolder()
	local ring = Instance.new("Part")
	ring.Name = "OverchargeBreachRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = startColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.05
	ring.Size = Vector3.new(0.18, startDiameter, startDiameter)
	ring.CFrame = CFrame.new(position)
		* CFrame.Angles(_rng:NextNumber(-0.35, 0.35), _rng:NextNumber(0, math.pi * 2), math.rad(90))
	ring.Parent = folder

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "OverchargeBreachRingLight"
	ringLight.Color = startColor
	ringLight.Brightness = 5
	ringLight.Range = 12
	ringLight.Parent = ring

	local released = false
	local function releaseRing(): ()
		if released then
			return
		end
		released = true
		_activeBreachRings = math.max(0, _activeBreachRings - 1)
		if ring.Parent then
			ring:Destroy()
		end
	end

	local ringInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ringLight, ringInfo, {
		Brightness = 0,
		Range = 2,
	}):Play()

	local ringTween = TweenService:Create(ring, ringInfo, {
		Size = Vector3.new(0.08, endDiameter, endDiameter),
		Color = endColor,
		Transparency = 1,
	})
	ringTween:Play()
	ringTween.Completed:Connect(releaseRing)
	task.delay(duration + 0.1, releaseRing)
end

local function _triggerOverchargeBreachImpact(hitPos: Vector3): ()
	local audioEngine = _getAudioEngine()
	if audioEngine and audioEngine.playOverchargeBreach then
		audioEngine.playOverchargeBreach(hitPos)
	end

	if not _isLowVfx() then
		_spawnBreachRing(
			hitPos,
			Color3.fromRGB(255, 220, 75),
			Color3.fromRGB(255, 75, 215),
			1.6,
			9.0,
			0.24
		)
		_spawnBreachRing(
			hitPos,
			Color3.fromRGB(255, 75, 215),
			Color3.fromRGB(255, 215, 70),
			2.6,
			13.5,
			0.30
		)
		_spawnBreachRing(
			hitPos,
			Color3.fromRGB(255, 240, 150),
			Color3.fromRGB(220, 45, 255),
			3.8,
			18.5,
			0.36
		)
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			camera.FieldOfView = BREACH_HITSTOP_FOV
			task.delay(BREACH_HITSTOP_DURATION, function()
				if token ~= _fovPulseToken then
					return
				end
				_pulseFov(BREACH_KICK_FOV)
			end)
		end
	end
end

local function _handleCutVfx(payload: Remotes.CutVfxPayload): ()
	if require(game:GetService("ReplicatedStorage").Shared.config.FeatureFlags).NEW_CUT then
		return
	end
	if type(payload) ~= "table" or typeof(payload.hitPos) ~= "Vector3" then
		return
	end
	local hitBurstFn = (CombatVfxController :: any)._triggerSalvageHitBurst
	if type(hitBurstFn) == "function" then
		hitBurstFn(payload)
	end
	if payload.isBreach == true then
		_triggerOverchargeBreachImpact(payload.hitPos)
	end

	local beamColor = if typeof(payload.beamColor) == "Color3" then payload.beamColor else nil
	if payload.detached ~= true then
		if not _isLowVfx() and _activeDebrisCount < MAX_DEBRIS_SHARDS then
			local shardCount = if payload.isCrit then 2 else 1
			for _ = 1, shardCount do
				if _activeDebrisCount >= MAX_DEBRIS_SHARDS then
					break
				end
				_spawnMetalShard(payload.hitPos, beamColor)
			end
		end
		return
	end

	for _ = 1, SHARDS_PER_DETACH do
		if _activeDebrisCount >= MAX_DEBRIS_SHARDS then
			break
		end
		_spawnMetalShard(payload.hitPos, beamColor)
	end

	local chain = if type(payload.aerialChain) == "number" then payload.aerialChain else 0
	if (payload.isAerial == true or chain > 0) and not _isLowVfx() then
		_spawnAerialCutBurst(payload.hitPos)
		if chain >= 3 then
			_spawnAerialChainNovaBurst(payload.hitPos)
		end
	end
end

local _spawnStaggerShockwaveRing: (
	position: Vector3,
	startColor: Color3,
	endColor: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
) -> ()

local function _handleRailgunFireVfx(payload: Remotes.RailgunFirePayload): ()
	if
		type(payload) ~= "table"
		or typeof(payload.origin) ~= "Vector3"
		or typeof(payload.target) ~= "Vector3"
	then
		return
	end
	local folder = _ensureVfxFolder()
	local origin = payload.origin
	local target = payload.target
	local isOvercharged = payload.isOvercharged == true
	local beamColor = if typeof(payload.color) == "Color3"
		then payload.color
		else Color3.fromRGB(0, 235, 255)
	local goldColor = Color3.fromRGB(255, 205, 65)
	local fadeInfo =
		TweenInfo.new(RAILGUN_VFX_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	FeedbackController.shake(
		if isOvercharged then 0.9 else 0.65,
		if isOvercharged then 0.42 else 0.35
	)
	FeedbackController.playSfx("TITAN_IMPACT")
	local audioEngine = _getAudioEngine()
	if audioEngine then
		if isOvercharged and audioEngine.playOverchargedRailgun then
			audioEngine.playOverchargedRailgun(target)
		else
			audioEngine.pulseHaptic(0.95, 0.3)
		end
	end

	local delta = target - origin
	local dist = delta.Magnitude
	if dist >= 0.05 then
		local mid = (origin + target) * 0.5
		local beamCFrame = CFrame.lookAt(mid, target) * CFrame.Angles(0, math.rad(90), 0)
		local outerWidth = if isOvercharged then 2.8 else 1.6
		local coreWidth = if isOvercharged then 1.05 else 0.65

		-- Outer glowing neon cylinder beam (Cylinder length axis is local X)
		local beam = Instance.new("Part")
		beam.Name = "RailgunBeam"
		beam.Shape = Enum.PartType.Cylinder
		beam.Material = Enum.Material.Neon
		beam.Color = beamColor
		beam.Anchored = true
		beam.CanCollide = false
		beam.CanQuery = false
		beam.CastShadow = false
		beam.Transparency = 0.05
		beam.Size = Vector3.new(dist, outerWidth, outerWidth)
		beam.CFrame = beamCFrame
		beam.Parent = folder

		local beamTween = TweenService:Create(beam, fadeInfo, {
			Size = Vector3.new(dist, 0.15, 0.15),
			Transparency = 1,
		})
		beamTween:Play()
		beamTween.Completed:Connect(function()
			if beam.Parent then
				beam:Destroy()
			end
		end)

		if isOvercharged then
			-- Overcharged gold outer sheath for wider Gold-Cyan double beam
			local goldBeam = Instance.new("Part")
			goldBeam.Name = "RailgunOverchargeGoldBeam"
			goldBeam.Shape = Enum.PartType.Cylinder
			goldBeam.Material = Enum.Material.Neon
			goldBeam.Color = goldColor
			goldBeam.Anchored = true
			goldBeam.CanCollide = false
			goldBeam.CanQuery = false
			goldBeam.CastShadow = false
			goldBeam.Transparency = 0.28
			goldBeam.Size = Vector3.new(dist, 3.8, 3.8)
			goldBeam.CFrame = beamCFrame
			goldBeam.Parent = folder

			local goldBeamTween = TweenService:Create(goldBeam, fadeInfo, {
				Size = Vector3.new(dist, 0.25, 0.25),
				Transparency = 1,
			})
			goldBeamTween:Play()
			goldBeamTween.Completed:Connect(function()
				if goldBeam.Parent then
					goldBeam:Destroy()
				end
			end)
		end

		-- Bright white-hot inner plasma core
		local core = Instance.new("Part")
		core.Name = "RailgunBeamCore"
		core.Shape = Enum.PartType.Cylinder
		core.Material = Enum.Material.Neon
		core.Color = Color3.fromRGB(255, 255, 255)
		core.Anchored = true
		core.CanCollide = false
		core.CanQuery = false
		core.CastShadow = false
		core.Transparency = 0
		core.Size = Vector3.new(dist, coreWidth, coreWidth)
		core.CFrame = beamCFrame
		core.Parent = folder

		local coreTween = TweenService:Create(
			core,
			TweenInfo.new(
				RAILGUN_VFX_DURATION * 0.65,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out
			),
			{
				Size = Vector3.new(dist, 0.08, 0.08),
				Transparency = 1,
			}
		)
		coreTween:Play()
		coreTween.Completed:Connect(function()
			if core.Parent then
				core:Destroy()
			end
		end)
	end

	-- Muzzle flash + PointLight at origin
	local muzzle = Instance.new("Part")
	muzzle.Name = "RailgunMuzzleFlash"
	muzzle.Shape = Enum.PartType.Ball
	muzzle.Material = Enum.Material.Neon
	muzzle.Color = if isOvercharged
		then Color3.fromRGB(255, 240, 180)
		else Color3.fromRGB(220, 250, 255)
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CanQuery = false
	muzzle.CastShadow = false
	muzzle.Transparency = 0.05
	muzzle.Size = if isOvercharged then Vector3.new(4.8, 4.8, 4.8) else Vector3.new(3.2, 3.2, 3.2)
	muzzle.Position = origin
	muzzle.Parent = folder

	local muzzleLight = Instance.new("PointLight")
	muzzleLight.Name = "RailgunMuzzleLight"
	muzzleLight.Color = if isOvercharged then goldColor else beamColor
	muzzleLight.Brightness = if isOvercharged then 14 else 10
	muzzleLight.Range = if isOvercharged then 44 else 36
	muzzleLight.Parent = muzzle

	TweenService:Create(muzzleLight, fadeInfo, {
		Brightness = 0,
		Range = 6,
	}):Play()

	local muzzleTween = TweenService:Create(muzzle, fadeInfo, {
		Size = Vector3.new(0.4, 0.4, 0.4),
		Transparency = 1,
	})
	muzzleTween:Play()
	muzzleTween.Completed:Connect(function()
		if muzzle.Parent then
			muzzle:Destroy()
		end
	end)

	-- Expanding shockwave ring at target
	local ring = Instance.new("Part")
	ring.Name = "RailgunImpactRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = beamColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.1
	ring.Size = Vector3.new(0.45, 3.0, 3.0)
	ring.CFrame = CFrame.new(target) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = folder

	local impactLight = Instance.new("PointLight")
	impactLight.Name = "RailgunImpactLight"
	impactLight.Color = beamColor
	impactLight.Brightness = 8
	impactLight.Range = 30
	impactLight.Parent = ring

	TweenService:Create(impactLight, fadeInfo, {
		Brightness = 0,
		Range = 6,
	}):Play()

	local ringTween = TweenService:Create(ring, fadeInfo, {
		Size = Vector3.new(0.2, 24.0, 24.0),
		Transparency = 1,
	})
	ringTween:Play()
	ringTween.Completed:Connect(function()
		if ring.Parent then
			ring:Destroy()
		end
	end)

	if isOvercharged then
		_spawnStaggerShockwaveRing(target, goldColor, Color3.fromRGB(0, 235, 255), 4.0, 34.0, 0.55)
	end
end

local function _cancelGeyserTweens(assembly: GeyserAssembly): ()
	for i = #assembly.activeTweens, 1, -1 do
		assembly.activeTweens[i]:Cancel()
		assembly.activeTweens[i] = nil
	end
end

local function _ensureGeyserAssembly(index: number): GeyserAssembly
	local existing = _geysers[index]
	if existing and existing.root.Parent then
		return existing
	end

	local folder = _ensureVfxFolder()
	local basePos = _geyserPositions[index]
	if not basePos then
		local ang = GEYSER_ANGLES[index] or ((index - 1) * math.pi * 0.5 + math.pi * 0.25)
		basePos =
			Vector3.new(math.cos(ang) * GEYSER_RADIUS, GEYSER_BASE_Y, math.sin(ang) * GEYSER_RADIUS)
		_geyserPositions[index] = basePos
	end

	local root = Instance.new("Model")
	root.Name = "SteamGeyserVfx_" .. tostring(index)
	root.Parent = folder

	local warningRing = Instance.new("Part")
	warningRing.Name = "WarningRing"
	warningRing.Shape = Enum.PartType.Cylinder
	warningRing.Material = Enum.Material.Neon
	warningRing.Color = Color3.fromRGB(255, 165, 45)
	warningRing.Anchored = true
	warningRing.CanCollide = false
	warningRing.CanQuery = false
	warningRing.CastShadow = false
	warningRing.Transparency = 1
	warningRing.Size = Vector3.new(0.28, 12.5, 12.5)
	warningRing.CFrame = CFrame.new(basePos + Vector3.new(0, 0.2, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	warningRing.Parent = root

	local warningLight = Instance.new("PointLight")
	warningLight.Name = "GeyserLight"
	warningLight.Color = Color3.fromRGB(255, 165, 45)
	warningLight.Brightness = 0
	warningLight.Range = 22
	warningLight.Parent = warningRing

	local launchFlashRing = Instance.new("Part")
	launchFlashRing.Name = "LaunchFlashRing"
	launchFlashRing.Shape = Enum.PartType.Cylinder
	launchFlashRing.Material = Enum.Material.Neon
	launchFlashRing.Color = Color3.fromRGB(120, 245, 255)
	launchFlashRing.Anchored = true
	launchFlashRing.CanCollide = false
	launchFlashRing.CanQuery = false
	launchFlashRing.CastShadow = false
	launchFlashRing.Transparency = 1
	launchFlashRing.Size = Vector3.new(0.35, 10, 10)
	launchFlashRing.CFrame = CFrame.new(basePos + Vector3.new(0, 0.4, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	launchFlashRing.Parent = root

	local columnCore = Instance.new("Part")
	columnCore.Name = "SteamColumnCore"
	columnCore.Shape = Enum.PartType.Cylinder
	columnCore.Material = Enum.Material.Neon
	columnCore.Color = Color3.fromRGB(205, 248, 255)
	columnCore.Anchored = true
	columnCore.CanCollide = false
	columnCore.CanQuery = false
	columnCore.CastShadow = false
	columnCore.Transparency = 1
	columnCore.Size = Vector3.new(1, 3.2, 3.2)
	columnCore.CFrame = CFrame.new(basePos + Vector3.new(0, 0.5, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	columnCore.Parent = root

	local columnSheath = Instance.new("Part")
	columnSheath.Name = "SteamColumnSheath"
	columnSheath.Shape = Enum.PartType.Cylinder
	columnSheath.Material = Enum.Material.ForceField
	columnSheath.Color = Color3.fromRGB(115, 230, 255)
	columnSheath.Anchored = true
	columnSheath.CanCollide = false
	columnSheath.CanQuery = false
	columnSheath.CastShadow = false
	columnSheath.Transparency = 1
	columnSheath.Size = Vector3.new(1, 7.2, 7.2)
	columnSheath.CFrame = CFrame.new(basePos + Vector3.new(0, 0.5, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	columnSheath.Parent = root

	local emitterBase = Instance.new("Part")
	emitterBase.Name = "EmitterBase"
	emitterBase.Anchored = true
	emitterBase.CanCollide = false
	emitterBase.CanQuery = false
	emitterBase.CastShadow = false
	emitterBase.Transparency = 1
	emitterBase.Size = Vector3.new(5, 0.5, 5)
	emitterBase.Position = basePos + Vector3.new(0, 0.4, 0)
	emitterBase.Parent = root

	local telegraphEmitter = Instance.new("ParticleEmitter")
	telegraphEmitter.Name = "TelegraphHiss"
	telegraphEmitter.Color =
		ColorSequence.new(Color3.fromRGB(255, 200, 120), Color3.fromRGB(215, 225, 235))
	telegraphEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.2),
		NumberSequenceKeypoint.new(1, 3.4),
	})
	telegraphEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	telegraphEmitter.Lifetime = NumberRange.new(0.45, 0.85)
	telegraphEmitter.Speed = NumberRange.new(10, 18)
	telegraphEmitter.SpreadAngle = Vector2.new(24, 24)
	telegraphEmitter.Rate = 22
	telegraphEmitter.Enabled = false
	telegraphEmitter.Parent = emitterBase

	local eruptionEmitter = Instance.new("ParticleEmitter")
	eruptionEmitter.Name = "EruptionSteam"
	eruptionEmitter.Color =
		ColorSequence.new(Color3.fromRGB(235, 252, 255), Color3.fromRGB(130, 225, 255))
	eruptionEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2.2),
		NumberSequenceKeypoint.new(0.6, 5.0),
		NumberSequenceKeypoint.new(1, 6.8),
	})
	eruptionEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	eruptionEmitter.Lifetime = NumberRange.new(0.65, 1.1)
	eruptionEmitter.Speed = NumberRange.new(38, 54)
	eruptionEmitter.SpreadAngle = Vector2.new(12, 12)
	eruptionEmitter.Rate = 42
	eruptionEmitter.Enabled = false
	eruptionEmitter.Parent = emitterBase

	local sparkEmitter = Instance.new("ParticleEmitter")
	sparkEmitter.Name = "OverloadSparks"
	sparkEmitter.Color =
		ColorSequence.new(Color3.fromRGB(255, 210, 90), Color3.fromRGB(255, 110, 35))
	sparkEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparkEmitter.Lifetime = NumberRange.new(0.4, 0.8)
	sparkEmitter.Speed = NumberRange.new(26, 44)
	sparkEmitter.SpreadAngle = Vector2.new(22, 22)
	sparkEmitter.LightEmission = 1
	sparkEmitter.Rate = 18
	sparkEmitter.Enabled = false
	sparkEmitter.Parent = emitterBase

	local assembly: GeyserAssembly = {
		index = index,
		basePos = basePos,
		root = root,
		warningRing = warningRing,
		warningLight = warningLight,
		launchFlashRing = launchFlashRing,
		columnCore = columnCore,
		columnSheath = columnSheath,
		emitterBase = emitterBase,
		telegraphEmitter = telegraphEmitter,
		eruptionEmitter = eruptionEmitter,
		sparkEmitter = sparkEmitter,
		mode = "Idle",
		activeTweens = {},
	}
	_geysers[index] = assembly
	return assembly
end

local function _setGeyserMode(assembly: GeyserAssembly, mode: GeyserVisualMode): ()
	if assembly.mode == mode then
		return
	end
	assembly.mode = mode
	_cancelGeyserTweens(assembly)

	local lowVfx = _isLowVfx()
	local baseCF = CFrame.new(assembly.basePos + Vector3.new(0, 0.5, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	local fullCF = CFrame.new(assembly.basePos + Vector3.new(0, GEYSER_COLUMN_HEIGHT * 0.5, 0))
		* CFrame.Angles(0, 0, math.rad(90))

	if mode == "Telegraph" then
		assembly.warningRing.Color = Color3.fromRGB(255, 165, 45)
		assembly.warningRing.Transparency = 0.32
		assembly.warningLight.Color = Color3.fromRGB(255, 165, 45)
		assembly.warningLight.Brightness = 4
		assembly.columnCore.Transparency = 1
		assembly.columnSheath.Transparency = 1
		assembly.telegraphEmitter.Enabled = not lowVfx
		assembly.eruptionEmitter.Enabled = false
		assembly.sparkEmitter.Enabled = false
	elseif mode == "Active" then
		assembly.warningRing.Color = Color3.fromRGB(110, 240, 255)
		assembly.warningRing.Transparency = 0.15
		assembly.warningLight.Color = Color3.fromRGB(115, 242, 255)
		assembly.warningLight.Brightness = 8

		assembly.launchFlashRing.Size = Vector3.new(0.35, 8, 8)
		assembly.launchFlashRing.Transparency = 0.1
		local flashTween = TweenService:Create(
			assembly.launchFlashRing,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(0.2, 20, 20), Transparency = 1 }
		)
		table.insert(assembly.activeTweens, flashTween)
		flashTween:Play()

		assembly.columnCore.CFrame = baseCF
		assembly.columnCore.Size = Vector3.new(1, 3.4, 3.4)
		assembly.columnCore.Transparency = 0.35
		local coreTween = TweenService:Create(
			assembly.columnCore,
			TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Size = Vector3.new(GEYSER_COLUMN_HEIGHT, 3.6, 3.6),
				CFrame = fullCF,
				Transparency = 0.42,
			}
		)
		table.insert(assembly.activeTweens, coreTween)
		coreTween:Play()

		assembly.columnSheath.CFrame = baseCF
		assembly.columnSheath.Size = Vector3.new(1, 7.6, 7.6)
		assembly.columnSheath.Transparency = 0.48
		local sheathTween = TweenService:Create(
			assembly.columnSheath,
			TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Size = Vector3.new(GEYSER_COLUMN_HEIGHT, 8.2, 8.2),
				CFrame = fullCF,
				Transparency = 0.56,
			}
		)
		table.insert(assembly.activeTweens, sheathTween)
		sheathTween:Play()

		assembly.telegraphEmitter.Enabled = false
		assembly.eruptionEmitter.Enabled = not lowVfx
		assembly.sparkEmitter.Enabled = not lowVfx
	else
		assembly.telegraphEmitter.Enabled = false
		assembly.eruptionEmitter.Enabled = false
		assembly.sparkEmitter.Enabled = false
		assembly.warningLight.Brightness = 0

		local fadeInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local t1 = TweenService:Create(assembly.warningRing, fadeInfo, { Transparency = 1 })
		local t2 = TweenService:Create(assembly.columnCore, fadeInfo, { Transparency = 1 })
		local t3 = TweenService:Create(assembly.columnSheath, fadeInfo, { Transparency = 1 })
		table.insert(assembly.activeTweens, t1)
		table.insert(assembly.activeTweens, t2)
		table.insert(assembly.activeTweens, t3)
		t1:Play()
		t2:Play()
		t3:Play()
	end
end

local function _updateGeyserPulseLoop(): ()
	local anyRunning = false
	for _, g in pairs(_geysers) do
		if g.mode ~= "Idle" then
			anyRunning = true
			break
		end
	end

	if anyRunning and not _geyserPulseConn then
		_geyserPulseConn = RunService.Heartbeat:Connect(function(dt: number)
			_geyserPulseTime += dt
			for _, g in pairs(_geysers) do
				if g.mode == "Telegraph" then
					local pulse = 0.5 + 0.5 * math.sin(_geyserPulseTime * 16 + g.index)
					g.warningRing.Transparency = 0.18 + pulse * 0.42
				elseif g.mode == "Active" then
					local pulse = 0.5 + 0.5 * math.sin(_geyserPulseTime * 24 + g.index)
					g.columnCore.Transparency = 0.32 + pulse * 0.22
				end
			end
		end)
	elseif not anyRunning and _geyserPulseConn then
		_geyserPulseConn:Disconnect()
		_geyserPulseConn = nil
	end
end

type LockOnIndicator = {
	outerRing: Part,
	innerRing: Part,
	light: PointLight,
	target: BasePart?,
	baseSize: number,
	isCore: boolean,
	active: boolean,
}

local _lockOnPool: { LockOnIndicator } = {}

local function _ensureLockOnIndicator(index: number): LockOnIndicator
	local existing = _lockOnPool[index]
	if existing then
		return existing
	end

	local outerRing = Instance.new("Part")
	outerRing.Name = "CoreLockOnOuterRing_" .. tostring(index)
	outerRing.Shape = Enum.PartType.Cylinder
	outerRing.Material = Enum.Material.Neon
	outerRing.Color = Color3.fromRGB(48, 240, 255)
	outerRing.Anchored = true
	outerRing.CanCollide = false
	outerRing.CanQuery = false
	outerRing.CanTouch = false
	outerRing.CastShadow = false
	outerRing.Transparency = 1

	local innerRing = Instance.new("Part")
	innerRing.Name = "CoreLockOnInnerRing_" .. tostring(index)
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(255, 212, 70)
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CanTouch = false
	innerRing.CastShadow = false
	innerRing.Transparency = 1

	local light = Instance.new("PointLight")
	light.Name = "CoreLockOnLight"
	light.Color = Color3.fromRGB(64, 240, 255)
	light.Brightness = 0
	light.Range = 18
	light.Parent = outerRing

	local entry: LockOnIndicator = {
		outerRing = outerRing,
		innerRing = innerRing,
		light = light,
		target = nil,
		baseSize = 6,
		isCore = false,
		active = false,
	}
	_lockOnPool[index] = entry
	return entry
end

local function _deactivateLockOnIndicators(): ()
	if _lockOnPulseConn then
		_lockOnPulseConn:Disconnect()
		_lockOnPulseConn = nil
	end
	for _, entry in ipairs(_lockOnPool) do
		entry.active = false
		entry.target = nil
		entry.light.Brightness = 0
		if entry.outerRing.Parent then
			entry.outerRing.Parent = nil
		end
		if entry.innerRing.Parent then
			entry.innerRing.Parent = nil
		end
	end
end

local function _updateLockOnPulseLoop(): ()
	local anyActive = false
	for _, entry in ipairs(_lockOnPool) do
		if entry.active then
			anyActive = true
			break
		end
	end

	if not anyActive or _isLowVfx() then
		_deactivateLockOnIndicators()
		return
	end

	if _lockOnPulseConn then
		return
	end

	_lockOnPulseTime = 0
	_lockOnPulseConn = RunService.Heartbeat:Connect(function(dt: number)
		if _isLowVfx() or (not _overloadLockOnActive and not _staggerLockOnActive) then
			_deactivateLockOnIndicators()
			return
		end

		_lockOnPulseTime += dt
		local shakeAllowed = _localPlayer:GetAttribute("DisableCameraShake") ~= true
		local pulseWave = if shakeAllowed then 0.5 + 0.5 * math.sin(_lockOnPulseTime * 6.5) else 0.5
		local stillActive = false

		for i, entry in ipairs(_lockOnPool) do
			if entry.active then
				local target = entry.target
				if not target or not target.Parent then
					entry.active = false
					entry.target = nil
					entry.light.Brightness = 0
					if entry.outerRing.Parent then
						entry.outerRing.Parent = nil
					end
					if entry.innerRing.Parent then
						entry.innerRing.Parent = nil
					end
				else
					stillActive = true
					local scalePulse = if shakeAllowed then (0.92 + pulseWave * 0.22) else 1.0
					local outerDiameter = entry.baseSize * scalePulse
					local innerDiameter = entry.baseSize
						* (if shakeAllowed then (0.68 + (1 - pulseWave) * 0.14) else 0.72)
					local spinAngle = if shakeAllowed then (_lockOnPulseTime * 2.2 + i * 0.4) else 0
					local tiltAngle = if shakeAllowed
						then (math.sin(_lockOnPulseTime * 2.8 + i) * 0.16)
						else 0
					local ringCFrame = CFrame.new(target.Position)
						* CFrame.Angles(tiltAngle, spinAngle, math.rad(90))

					entry.outerRing.Size = Vector3.new(0.24, outerDiameter, outerDiameter)
					entry.outerRing.CFrame = ringCFrame
					entry.outerRing.Transparency = if shakeAllowed
						then (0.16 + pulseWave * 0.28)
						else 0.24

					entry.innerRing.Size = Vector3.new(0.32, innerDiameter, innerDiameter)
					entry.innerRing.CFrame = ringCFrame
					entry.innerRing.Transparency = if shakeAllowed
						then (0.20 + (1 - pulseWave) * 0.26)
						else 0.26

					entry.light.Brightness = if entry.isCore
						then (if shakeAllowed then (3.5 + pulseWave * 3.0) else 3.5)
						else (if shakeAllowed then (1.8 + pulseWave * 1.8) else 2.0)
				end
			end
		end

		if not stillActive then
			_deactivateLockOnIndicators()
		end
	end)
end

local function _refreshLockOnIndicators(): ()
	if _isLowVfx() then
		_deactivateLockOnIndicators()
		return
	end

	local titanModel = Workspace:FindFirstChild("ActiveTitan")
	if not titanModel or not titanModel:IsA("Model") then
		_deactivateLockOnIndicators()
		return
	end

	local targets: { { part: BasePart, isCore: boolean } } = {}
	local seen: { [BasePart]: boolean } = {}

	local corePart = titanModel:FindFirstChild("TitanCore")
	if corePart and corePart:IsA("BasePart") then
		seen[corePart] = true
		table.insert(targets, { part = corePart, isCore = true })
	end

	for _, desc in ipairs(titanModel:GetDescendants()) do
		if #targets >= MAX_LOCKON_RINGS then
			break
		end
		if desc:IsA("BasePart") and not seen[desc] then
			local isCore = desc:GetAttribute("IsTitanCore") == true
			local isWeak = desc:GetAttribute("IsCritWeakpoint") == true
				or desc:GetAttribute("IsWeakpoint") == true
			if isCore or isWeak then
				seen[desc] = true
				table.insert(targets, { part = desc, isCore = isCore })
			end
		end
	end

	if #targets == 0 then
		_deactivateLockOnIndicators()
		return
	end

	local folder = _ensureVfxFolder()
	for i = 1, MAX_LOCKON_RINGS do
		local targetInfo = targets[i]
		if targetInfo then
			local entry = _ensureLockOnIndicator(i)
			local sizeVec = targetInfo.part.Size
			local maxDim = math.max(sizeVec.X, sizeVec.Y, sizeVec.Z)
			entry.target = targetInfo.part
			entry.isCore = targetInfo.isCore
			entry.baseSize =
				math.clamp(maxDim * (if targetInfo.isCore then 1.55 else 1.35), 4.5, 18)
			entry.active = true
			entry.outerRing.Color = if targetInfo.isCore
				then Color3.fromRGB(48, 240, 255)
				else Color3.fromRGB(255, 212, 70)
			entry.innerRing.Color = if targetInfo.isCore
				then Color3.fromRGB(255, 212, 70)
				else Color3.fromRGB(48, 240, 255)
			entry.light.Color = if targetInfo.isCore
				then Color3.fromRGB(64, 240, 255)
				else Color3.fromRGB(255, 212, 70)
			entry.outerRing.Parent = folder
			entry.innerRing.Parent = folder
		else
			local existing = _lockOnPool[i]
			if existing then
				existing.active = false
				existing.target = nil
				existing.light.Brightness = 0
				if existing.outerRing.Parent then
					existing.outerRing.Parent = nil
				end
				if existing.innerRing.Parent then
					existing.innerRing.Parent = nil
				end
			end
		end
	end

	_updateLockOnPulseLoop()
end

type RailgunChargeBeam = {
	outerBeam: Part,
	innerBeam: Part,
	muzzleLight: PointLight,
	sourceModel: Model?,
	sourcePart: BasePart?,
	targetModel: Model?,
	targetPart: BasePart?,
	active: boolean,
}

local _railgunChargeBeamPool: { RailgunChargeBeam } = {}

local function _ensureRailgunChargeBeam(index: number): RailgunChargeBeam
	local existing = _railgunChargeBeamPool[index]
	if existing then
		return existing
	end

	local outerBeam = Instance.new("Part")
	outerBeam.Name = "RailgunChargeBeamOuter_" .. tostring(index)
	outerBeam.Shape = Enum.PartType.Cylinder
	outerBeam.Material = Enum.Material.Neon
	outerBeam.Color = Color3.fromRGB(48, 240, 255)
	outerBeam.Anchored = true
	outerBeam.CanCollide = false
	outerBeam.CanQuery = false
	outerBeam.CanTouch = false
	outerBeam.CastShadow = false
	outerBeam.Transparency = 1

	local innerBeam = Instance.new("Part")
	innerBeam.Name = "RailgunChargeBeamInner_" .. tostring(index)
	innerBeam.Shape = Enum.PartType.Cylinder
	innerBeam.Material = Enum.Material.Neon
	innerBeam.Color = Color3.fromRGB(255, 212, 70)
	innerBeam.Anchored = true
	innerBeam.CanCollide = false
	innerBeam.CanQuery = false
	innerBeam.CanTouch = false
	innerBeam.CastShadow = false
	innerBeam.Transparency = 1

	local muzzleLight = Instance.new("PointLight")
	muzzleLight.Name = "RailgunChargeBeamLight"
	muzzleLight.Color = Color3.fromRGB(255, 212, 70)
	muzzleLight.Brightness = 0
	muzzleLight.Range = 14
	muzzleLight.Parent = innerBeam

	local entry: RailgunChargeBeam = {
		outerBeam = outerBeam,
		innerBeam = innerBeam,
		muzzleLight = muzzleLight,
		sourceModel = nil,
		sourcePart = nil,
		targetModel = nil,
		targetPart = nil,
		active = false,
	}
	_railgunChargeBeamPool[index] = entry
	return entry
end

local function _deactivateRailgunChargeBeams(): ()
	if _railgunChargeBeamConn then
		_railgunChargeBeamConn:Disconnect()
		_railgunChargeBeamConn = nil
	end
	for _, entry in ipairs(_railgunChargeBeamPool) do
		entry.active = false
		entry.sourceModel = nil
		entry.sourcePart = nil
		entry.targetModel = nil
		entry.targetPart = nil
		entry.muzzleLight.Brightness = 0
		if entry.outerBeam.Parent then
			entry.outerBeam.Parent = nil
		end
		if entry.innerBeam.Parent then
			entry.innerBeam.Parent = nil
		end
	end
end

local function _resolveRailgunOriginPart(railgunModel: Model): BasePart?
	local breech = railgunModel:FindFirstChild("Breech")
	if breech and breech:IsA("BasePart") then
		return breech
	end
	local base = railgunModel:FindFirstChild("Base")
	if base and base:IsA("BasePart") then
		return base
	end
	return railgunModel.PrimaryPart
end

local function _activateRailgunChargeBeams(): ()
	if _isLowVfx() then
		_deactivateRailgunChargeBeams()
		return
	end

	local titanModel = Workspace:FindFirstChild("ActiveTitan")
	if not titanModel or not titanModel:IsA("Model") then
		_deactivateRailgunChargeBeams()
		return
	end

	local railgunsFolder = Workspace:FindFirstChild("PitRailguns")
	if not railgunsFolder then
		_deactivateRailgunChargeBeams()
		return
	end

	local targetCore = titanModel:FindFirstChild("TitanCore")
	local targetPart: BasePart? = if targetCore and targetCore:IsA("BasePart")
		then targetCore
		else titanModel.PrimaryPart

	local railgunNames: { string } = { "PitRailgun_West", "PitRailgun_East" }
	local folder = _ensureVfxFolder()
	local activeCount = 0

	for i = 1, math.min(#railgunNames, MAX_RAILGUN_CHARGE_BEAMS) do
		local modelInst = railgunsFolder:FindFirstChild(railgunNames[i])
		if modelInst and modelInst:IsA("Model") then
			activeCount += 1
			local entry = _ensureRailgunChargeBeam(activeCount)
			entry.sourceModel = modelInst
			entry.sourcePart = _resolveRailgunOriginPart(modelInst)
			entry.targetModel = titanModel
			entry.targetPart = targetPart
			entry.active = true
			entry.outerBeam.Parent = folder
			entry.innerBeam.Parent = folder
		end
	end

	for i = activeCount + 1, #_railgunChargeBeamPool do
		local unused = _railgunChargeBeamPool[i]
		if unused then
			unused.active = false
			unused.sourceModel = nil
			unused.sourcePart = nil
			unused.targetModel = nil
			unused.targetPart = nil
			unused.muzzleLight.Brightness = 0
			if unused.outerBeam.Parent then
				unused.outerBeam.Parent = nil
			end
			if unused.innerBeam.Parent then
				unused.innerBeam.Parent = nil
			end
		end
	end

	if activeCount == 0 then
		_deactivateRailgunChargeBeams()
		return
	end

	if _railgunChargeBeamConn then
		return
	end

	_railgunChargePulseTime = 0
	_railgunChargeBeamConn = RunService.Heartbeat:Connect(function(dt: number)
		if _isLowVfx() or not _staggerLockOnActive then
			_deactivateRailgunChargeBeams()
			return
		end

		_railgunChargePulseTime += dt
		local shakeAllowed = _localPlayer:GetAttribute("DisableCameraShake") ~= true
		local pulseWave = if shakeAllowed
			then 0.5 + 0.5 * math.sin(_railgunChargePulseTime * 7.5)
			else 0.5
		local stillActive = false

		for _, entry in ipairs(_railgunChargeBeamPool) do
			if entry.active then
				local sourceModel = entry.sourceModel
				local targetModel = entry.targetModel
				if
					not sourceModel
					or not sourceModel.Parent
					or not targetModel
					or not targetModel.Parent
				then
					entry.active = false
					entry.sourceModel = nil
					entry.sourcePart = nil
					entry.targetModel = nil
					entry.targetPart = nil
					entry.muzzleLight.Brightness = 0
					if entry.outerBeam.Parent then
						entry.outerBeam.Parent = nil
					end
					if entry.innerBeam.Parent then
						entry.innerBeam.Parent = nil
					end
				else
					local sourcePart = entry.sourcePart
					local cachedTargetPart = entry.targetPart
					local originPos = if sourcePart and sourcePart.Parent
						then sourcePart.Position + Vector3.new(0, 1.4, 0)
						else sourceModel:GetPivot().Position + Vector3.new(0, 1.4, 0)
					local targetPos = if cachedTargetPart and cachedTargetPart.Parent
						then cachedTargetPart.Position
						else targetModel:GetPivot().Position

					local delta = targetPos - originPos
					local dist = delta.Magnitude
					if dist >= 0.1 then
						stillActive = true
						local mid = (originPos + targetPos) * 0.5
						local beamCFrame = CFrame.lookAt(mid, targetPos)
							* CFrame.Angles(0, math.rad(90), 0)
						local outerWidth = if shakeAllowed then (0.30 + pulseWave * 0.14) else 0.32
						local innerWidth = if shakeAllowed then (0.12 + pulseWave * 0.06) else 0.13

						entry.outerBeam.Size = Vector3.new(dist, outerWidth, outerWidth)
						entry.outerBeam.CFrame = beamCFrame
						entry.outerBeam.Transparency = if shakeAllowed
							then (0.58 + (1 - pulseWave) * 0.18)
							else 0.64

						entry.innerBeam.Size = Vector3.new(dist, innerWidth, innerWidth)
						entry.innerBeam.CFrame = beamCFrame
						entry.innerBeam.Transparency = if shakeAllowed
							then (0.36 + (1 - pulseWave) * 0.16)
							else 0.44

						entry.muzzleLight.Brightness = if shakeAllowed
							then (1.4 + pulseWave * 1.2)
							else 1.5
					end
				end
			end
		end

		if not stillActive then
			_deactivateRailgunChargeBeams()
		end
	end)
end

local function _handleOverloadPhaseState(payload: Remotes.OverloadPhasePayload): ()
	if type(payload) ~= "table" then
		return
	end

	local overloadActive = payload.active == true
	if not _lastOverloadActive and overloadActive then
		local audioEngine = _getAudioEngine()
		if audioEngine then
			if audioEngine.playSpotlightSweep then
				audioEngine.playSpotlightSweep("Overload")
			end
			if audioEngine.playCoreLockOn then
				audioEngine.playCoreLockOn()
			end
		end
	end
	_lastOverloadActive = overloadActive
	_overloadLockOnActive = overloadActive

	if overloadActive then
		_refreshLockOnIndicators()
	elseif not _staggerLockOnActive then
		_deactivateLockOnIndicators()
	end

	local activeMap: { [number]: boolean } = {}
	if type(payload.geyserIndices) == "table" then
		for _, idx in ipairs(payload.geyserIndices) do
			if type(idx) == "number" then
				activeMap[idx] = true
			end
		end
	end

	local targetMode: GeyserVisualMode = "Idle"
	if payload.active and payload.geyserActive then
		targetMode = "Active"
	elseif payload.active and payload.geyserTelegraph then
		targetMode = "Telegraph"
	end

	for idx = 1, GEYSER_COUNT do
		local assembly = _ensureGeyserAssembly(idx)
		if targetMode ~= "Idle" and activeMap[idx] then
			_setGeyserMode(assembly, targetMode)
		else
			_setGeyserMode(assembly, "Idle")
		end
	end
	_updateGeyserPulseLoop()
end

_spawnStaggerShockwaveRing = function(
	position: Vector3,
	startColor: Color3,
	endColor: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
): ()
	if _isLowVfx() or _activeStaggerRings >= MAX_STAGGER_RINGS then
		return
	end
	_activeStaggerRings += 1

	local folder = _ensureVfxFolder()
	local ring = Instance.new("Part")
	ring.Name = "StaggerShockwaveRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = startColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.06
	ring.Size = Vector3.new(0.28, startDiameter, startDiameter)
	ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = folder

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "StaggerShockwaveLight"
	ringLight.Color = startColor
	ringLight.Brightness = 6
	ringLight.Range = 24
	ringLight.Parent = ring

	local released = false
	local function releaseRing(): ()
		if released then
			return
		end
		released = true
		_activeStaggerRings = math.max(0, _activeStaggerRings - 1)
		if ring.Parent then
			ring:Destroy()
		end
	end

	local ringInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ringLight, ringInfo, {
		Brightness = 0,
		Range = 4,
	}):Play()

	local ringTween = TweenService:Create(ring, ringInfo, {
		Size = Vector3.new(0.12, endDiameter, endDiameter),
		Color = endColor,
		Transparency = 1,
	})
	ringTween:Play()
	ringTween.Completed:Connect(releaseRing)
	task.delay(duration + 0.1, releaseRing)
end

local function _spawnSmelterPayoutSparks(position: Vector3): ()
	if _isLowVfx() then
		return
	end

	local folder = _ensureVfxFolder()
	local sparkCount = 10
	for _ = 1, sparkCount do
		if _activeSmelterSparks >= MAX_SMELTER_SPARKS then
			break
		end
		_activeSmelterSparks += 1

		local spark = Instance.new("Part")
		spark.Name = "SmelterPayoutSpark"
		spark.Shape = Enum.PartType.Ball
		spark.Material = Enum.Material.Neon
		spark.Color = if _rng:NextNumber() > 0.35
			then Color3.fromRGB(255, 175, 45)
			else Color3.fromRGB(255, 235, 130)
		spark.Anchored = true
		spark.CanCollide = false
		spark.CanQuery = false
		spark.CastShadow = false
		spark.Transparency = 0.05
		local sizeVal = _rng:NextNumber(0.24, 0.48)
		spark.Size = Vector3.new(sizeVal, sizeVal, sizeVal)
		local startPos = position
			+ Vector3.new(
				_rng:NextNumber(-1.4, 1.4),
				_rng:NextNumber(0.3, 1.2),
				_rng:NextNumber(-1.4, 1.4)
			)
		spark.Position = startPos
		spark.Parent = folder

		local lifetime = _rng:NextNumber(0.38, 0.65)
		local targetPos = startPos
			+ Vector3.new(
				_rng:NextNumber(-5.5, 5.5),
				_rng:NextNumber(3.5, 8.5),
				_rng:NextNumber(-5.5, 5.5)
			)

		local released = false
		local function releaseSpark(): ()
			if released then
				return
			end
			released = true
			_activeSmelterSparks = math.max(0, _activeSmelterSparks - 1)
			if spark.Parent then
				spark:Destroy()
			end
		end

		local tween = TweenService:Create(
			spark,
			TweenInfo.new(lifetime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Position = targetPos,
				Size = Vector3.new(0.06, 0.06, 0.06),
				Transparency = 1,
			}
		)
		tween:Play()
		tween.Completed:Connect(releaseSpark)
		task.delay(lifetime + 0.1, releaseSpark)
	end
end

local function _handleTitanStaggerState(payload: {
	active: boolean,
	duration: number?,
	linkCount: number?,
}): ()
	if type(payload) ~= "table" then
		return
	end

	local titanModel = Workspace:FindFirstChild("ActiveTitan")
	local titanPos = if titanModel and titanModel:IsA("Model")
		then titanModel:GetPivot().Position
		else Vector3.new(0, 6, 0)

	if payload.active == false and payload.linkCount == 1 then
		-- Anticipation: brief Cyan-Magenta link ring/flash at Titan
		if not _isLowVfx() then
			local linkPos = titanPos + Vector3.new(0, 5.5, 0)
			_spawnBreachRing(
				linkPos,
				Color3.fromRGB(64, 240, 255),
				Color3.fromRGB(255, 75, 225),
				2.4,
				14.5,
				0.28
			)
		end
		return
	end

	if payload.active == true then
		local wasStaggerActive = _staggerLockOnActive
		_staggerLockOnActive = true
		_refreshLockOnIndicators()
		_activateRailgunChargeBeams()

		local audioEngine = _getAudioEngine()
		if audioEngine then
			if audioEngine.playResonanceStagger then
				audioEngine.playResonanceStagger()
			end
			if audioEngine.playSpotlightSweep then
				audioEngine.playSpotlightSweep("Stagger")
			end
			if not wasStaggerActive and audioEngine.playCoreLockOn then
				audioEngine.playCoreLockOn()
			end
			if not wasStaggerActive and audioEngine.playRailgunCharge then
				audioEngine.playRailgunCharge()
			end
		end

		if not _isLowVfx() then
			local wavePos = titanPos + Vector3.new(0, 1.2, 0)
			_spawnStaggerShockwaveRing(
				wavePos,
				Color3.fromRGB(255, 212, 70),
				Color3.fromRGB(48, 240, 215),
				4.5,
				36,
				0.42
			)
			_spawnStaggerShockwaveRing(
				wavePos + Vector3.new(0, 1.8, 0),
				Color3.fromRGB(64, 245, 220),
				Color3.fromRGB(255, 215, 85),
				6.5,
				48,
				0.54
			)
		end

		if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
			FeedbackController.shake(0.85, 0.28)
			local camera = Workspace.CurrentCamera
			if camera then
				_fovPulseToken += 1
				local token = _fovPulseToken
				if _activeFovTween then
					_activeFovTween:Cancel()
					_activeFovTween = nil
				end
				camera.FieldOfView = STAGGER_HITSTOP_FOV
				task.delay(STAGGER_HITSTOP_DURATION, function()
					if token ~= _fovPulseToken then
						return
					end
					local currentCam = Workspace.CurrentCamera
					if not currentCam then
						return
					end
					local kickTween = TweenService:Create(
						currentCam,
						TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ FieldOfView = STAGGER_KICK_FOV }
					)
					_activeFovTween = kickTween
					kickTween:Play()
					kickTween.Completed:Connect(function()
						if token ~= _fovPulseToken then
							return
						end
						local restoreCam = Workspace.CurrentCamera
						if not restoreCam then
							return
						end
						local restoreTween = TweenService:Create(
							restoreCam,
							TweenInfo.new(0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ FieldOfView = DEFAULT_FOV }
						)
						_activeFovTween = restoreTween
						restoreTween:Play()
					end)
				end)
			end
		end
	else
		_staggerLockOnActive = false
		_deactivateRailgunChargeBeams()
		if not _overloadLockOnActive then
			_deactivateLockOnIndicators()
		end
	end
end

type ExtractionBeamEntry = {
	outerBeam: Part,
	innerBeam: Part,
	originRing: Part,
	beamLight: PointLight,
	active: boolean,
	startTime: number,
	duration: number,
	origin: Vector3,
	targetPos: Vector3,
}

local _extractionBeamPool: { ExtractionBeamEntry } = {}

local function _ensureExtractionBeam(index: number): ExtractionBeamEntry
	local existing = _extractionBeamPool[index]
	if existing then
		return existing
	end

	local outerBeam = Instance.new("Part")
	outerBeam.Name = "CoreExtractionOuterBeam_" .. tostring(index)
	outerBeam.Shape = Enum.PartType.Cylinder
	outerBeam.Material = Enum.Material.Neon
	outerBeam.Color = Color3.fromRGB(255, 208, 72)
	outerBeam.Anchored = true
	outerBeam.CanCollide = false
	outerBeam.CanQuery = false
	outerBeam.CastShadow = false
	outerBeam.Transparency = 0.25

	local innerBeam = Instance.new("Part")
	innerBeam.Name = "CoreExtractionInnerBeam_" .. tostring(index)
	innerBeam.Shape = Enum.PartType.Cylinder
	innerBeam.Material = Enum.Material.Neon
	innerBeam.Color = Color3.fromRGB(115, 245, 255)
	innerBeam.Anchored = true
	innerBeam.CanCollide = false
	innerBeam.CanQuery = false
	innerBeam.CastShadow = false
	innerBeam.Transparency = 0.08

	local originRing = Instance.new("Part")
	originRing.Name = "CoreExtractionOriginRing_" .. tostring(index)
	originRing.Shape = Enum.PartType.Cylinder
	originRing.Material = Enum.Material.Neon
	originRing.Color = Color3.fromRGB(115, 245, 255)
	originRing.Anchored = true
	originRing.CanCollide = false
	originRing.CanQuery = false
	originRing.CastShadow = false
	originRing.Transparency = 0.15

	local beamLight = Instance.new("PointLight")
	beamLight.Color = Color3.fromRGB(255, 215, 110)
	beamLight.Brightness = 0
	beamLight.Range = 22
	beamLight.Parent = innerBeam

	local entry: ExtractionBeamEntry = {
		outerBeam = outerBeam,
		innerBeam = innerBeam,
		originRing = originRing,
		beamLight = beamLight,
		active = false,
		startTime = 0,
		duration = EXTRACTION_BEAM_DURATION,
		origin = Vector3.zero,
		targetPos = Vector3.zero,
	}
	_extractionBeamPool[index] = entry
	return entry
end

local function _deactivateExtractionBeams(): ()
	if _extractionBeamConn then
		_extractionBeamConn:Disconnect()
		_extractionBeamConn = nil
	end
	for _, entry in ipairs(_extractionBeamPool) do
		entry.active = false
		entry.beamLight.Brightness = 0
		if entry.outerBeam.Parent then
			entry.outerBeam.Parent = nil
		end
		if entry.innerBeam.Parent then
			entry.innerBeam.Parent = nil
		end
		if entry.originRing.Parent then
			entry.originRing.Parent = nil
		end
	end
end

local function _startExtractionBeamLoop(): ()
	if _extractionBeamConn then
		return
	end
	_extractionBeamConn = RunService.Heartbeat:Connect(function()
		if _isLowVfx() then
			_deactivateExtractionBeams()
			return
		end

		local now = os.clock()
		local anyActive = false

		for _, entry in ipairs(_extractionBeamPool) do
			if entry.active then
				local alpha = (now - entry.startTime) / entry.duration
				if alpha >= 1 then
					entry.active = false
					entry.beamLight.Brightness = 0
					if entry.outerBeam.Parent then
						entry.outerBeam.Parent = nil
					end
					if entry.innerBeam.Parent then
						entry.innerBeam.Parent = nil
					end
					if entry.originRing.Parent then
						entry.originRing.Parent = nil
					end
				else
					anyActive = true
					local easedOut = 1 - (1 - alpha) * (1 - alpha)
					local delta = entry.targetPos - entry.origin
					local dist = math.max(0.5, delta.Magnitude)
					local mid = (entry.origin + entry.targetPos) * 0.5
					local beamCFrame = CFrame.lookAt(mid, entry.targetPos)
						* CFrame.Angles(0, math.rad(90), 0)

					local widthScale = math.sin(math.clamp(alpha, 0, 1) * math.pi)
					local outerWidth = 0.55 + widthScale * 1.45
					local innerWidth = 0.20 + widthScale * 0.65

					entry.outerBeam.Size = Vector3.new(dist, outerWidth, outerWidth)
					entry.outerBeam.CFrame = beamCFrame
					entry.outerBeam.Transparency = 0.25 + easedOut * 0.75

					entry.innerBeam.Size = Vector3.new(dist, innerWidth, innerWidth)
					entry.innerBeam.CFrame = beamCFrame
					entry.innerBeam.Transparency = 0.08 + easedOut * 0.92

					local ringDiameter = 2.6 + easedOut * 9.5
					entry.originRing.Size = Vector3.new(0.24, ringDiameter, ringDiameter)
					entry.originRing.CFrame = CFrame.new(entry.origin + Vector3.new(0, 0.2, 0))
						* CFrame.Angles(0, 0, math.rad(90))
					entry.originRing.Transparency = 0.15 + easedOut * 0.85

					entry.beamLight.Brightness = (1 - easedOut) * 6.5
				end
			end
		end

		if not anyActive then
			_deactivateExtractionBeams()
		end
	end)
end

local function _spawnCoreExtractionBeam(origin: Vector3, targetPos: Vector3?): ()
	if _isLowVfx() then
		return
	end

	local resolvedTarget = targetPos or (origin + Vector3.new(0, 28, 0))
	local slotIndex: number? = nil
	local oldestIndex = 1
	local oldestStart = math.huge

	for i = 1, MAX_EXTRACTION_BEAMS do
		local existing = _extractionBeamPool[i]
		if not existing or not existing.active then
			slotIndex = i
			break
		end
		if existing.startTime < oldestStart then
			oldestStart = existing.startTime
			oldestIndex = i
		end
	end

	local chosenIndex = slotIndex or oldestIndex
	local entry = _ensureExtractionBeam(chosenIndex)
	local folder = _ensureVfxFolder()

	entry.active = true
	entry.startTime = os.clock()
	entry.duration = EXTRACTION_BEAM_DURATION
	entry.origin = origin
	entry.targetPos = resolvedTarget
	entry.beamLight.Brightness = 6.5

	entry.outerBeam.Parent = folder
	entry.innerBeam.Parent = folder
	entry.originRing.Parent = folder

	_startExtractionBeamLoop()
end

function CombatVfxController.playCoreExtractionBeam(origin: Vector3, targetPos: Vector3?): ()
	_spawnCoreExtractionBeam(origin, targetPos)
end

local function _handleStateSync(payload: Remotes.StateSyncPayload): ()
	if type(payload) ~= "table" or type(payload.socketCores) ~= "table" then
		return
	end

	local nextIds: { [number]: string } = {}
	local newlyExtracted = false

	for idx, coreItem in pairs(payload.socketCores) do
		if
			type(idx) == "number"
			and type(coreItem) == "table"
			and type(coreItem.id) == "string"
		then
			nextIds[idx] = coreItem.id
			if _socketCoreSnapshotInitialized and _lastSocketCoreIds[idx] == nil then
				newlyExtracted = true
			end
		end
	end

	_lastSocketCoreIds = nextIds

	if not _socketCoreSnapshotInitialized then
		_socketCoreSnapshotInitialized = true
		return
	end

	if newlyExtracted then
		local beamPos: Vector3? = nil
		if _lastSocketPromptPos and (os.clock() - _lastSocketPromptTime) <= 3.0 then
			beamPos = _lastSocketPromptPos
		else
			local character = _localPlayer.Character
			local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if hrp and hrp:IsA("BasePart") then
				beamPos = hrp.Position
			end
		end

		if beamPos then
			_spawnCoreExtractionBeam(beamPos, beamPos + Vector3.new(0, 28, 0))
		end
		local audioEngine = _getAudioEngine()
		if audioEngine and audioEngine.playCoreExtractionConfirm then
			audioEngine.playCoreExtractionConfirm(beamPos)
		end
	end
end

local function _handleWorldEventPulse(payload: Remotes.WorldEventPulsePayload): ()
	if type(payload) ~= "table" or typeof(payload.position) ~= "Vector3" then
		return
	end
	if payload.kind == "CoreExtraction" then
		local audioEngine = _getAudioEngine()
		if audioEngine and audioEngine.playCoreExtractionConfirm then
			audioEngine.playCoreExtractionConfirm(payload.position)
		end
		_spawnCoreExtractionBeam(payload.position, payload.position + Vector3.new(0, 28, 0))
		return
	end
	if payload.kind == "SmelterPayout" then
		local audioEngine = _getAudioEngine()
		if audioEngine and audioEngine.playSmelterPayout then
			audioEngine.playSmelterPayout(payload.position)
		end
		_spawnSmelterPayoutSparks(payload.position)
		return
	end
	if payload.kind ~= "OverloadVentBurst" then
		return
	end

	local folder = _ensureVfxFolder()
	local burstPos = payload.position
	local burstColor = if typeof(payload.color) == "Color3"
		then payload.color
		else Color3.fromRGB(255, 130, 45)
	local burstRadius = if type(payload.radius) == "number" then payload.radius else 0

	local ring = Instance.new("Part")
	ring.Name = "OverloadVentBurstRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = burstColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.08
	ring.Size = Vector3.new(0.45, 4, 4)
	ring.CFrame = CFrame.new(burstPos) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = folder

	local ringLight = Instance.new("PointLight")
	ringLight.Color = burstColor
	ringLight.Brightness = 12
	ringLight.Range = 42
	ringLight.Parent = ring

	local fadeInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ringLight, fadeInfo, { Brightness = 0, Range = 6 }):Play()
	local ringTween = TweenService:Create(ring, fadeInfo, {
		Size = Vector3.new(0.2, math.max(24, burstRadius * 1.4), math.max(24, burstRadius * 1.4)),
		Transparency = 1,
	})
	ringTween:Play()
	ringTween.Completed:Connect(function()
		if ring.Parent then
			ring:Destroy()
		end
	end)

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(0.95, 0.35)
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			local burstIn = TweenService:Create(
				camera,
				TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ FieldOfView = OVERLOAD_BURST_FOV }
			)
			_activeFovTween = burstIn
			burstIn:Play()
			task.delay(0.1, function()
				if token ~= _fovPulseToken then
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
				local burstOut = TweenService:Create(
					currentCam,
					TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ FieldOfView = DEFAULT_FOV }
				)
				_activeFovTween = burstOut
				burstOut:Play()
			end)
		end
	end

	local audioEngine = _getAudioEngine()
	if audioEngine then
		audioEngine.pulseHaptic(0.85, 0.25)
	end
end

local function _trackFinisherTween(tween: Tween): Tween
	table.insert(_finisherTweens, tween)
	return tween
end

local function _trackFinisherPart(inst: Instance): ()
	table.insert(_finisherParts, inst)
end

local function _cleanupFinisherVfx(restoreFov: boolean): ()
	_finisherToken += 1
	for i = #_finisherTweens, 1, -1 do
		_finisherTweens[i]:Cancel()
		_finisherTweens[i] = nil
	end
	for i = #_finisherParts, 1, -1 do
		local inst = _finisherParts[i]
		if inst.Parent then
			inst:Destroy()
		end
		_finisherParts[i] = nil
	end
	if restoreFov then
		_fovPulseToken += 1
		if _activeFovTween then
			_activeFovTween:Cancel()
			_activeFovTween = nil
		end
		local camera = Workspace.CurrentCamera
		if camera and _localPlayer:GetAttribute("DisableCameraShake") ~= true then
			camera.FieldOfView = DEFAULT_FOV
		end
	end
end

local function _spawnScorchedDebrisShard(origin: Vector3, accentColor: Color3): ()
	if _isLowVfx() or _activeDebrisCount >= MAX_DEBRIS_SHARDS then
		return
	end

	_activeDebrisCount += 1
	local folder = _ensureVfxFolder()

	local shard = Instance.new("Part")
	shard.Name = "FinisherScorchedShard"
	shard.Material = Enum.Material.DiamondPlate
	shard.Color = Color3.fromRGB(48, 44, 42):Lerp(accentColor, 0.2)
	shard.Size = Vector3.new(
		_rng:NextNumber(0.55, 1.15),
		_rng:NextNumber(0.22, 0.45),
		_rng:NextNumber(0.5, 1.05)
	)
	shard.Anchored = false
	shard.CanCollide = false
	shard.CanQuery = false
	shard.CastShadow = false
	shard.CFrame = CFrame.new(origin)
		* CFrame.Angles(
			_rng:NextNumber(0, math.pi * 2),
			_rng:NextNumber(0, math.pi * 2),
			_rng:NextNumber(0, math.pi * 2)
		)
	shard.Parent = folder
	_trackFinisherPart(shard)

	local outward = Vector3.new(
		_rng:NextNumber(-1, 1),
		_rng:NextNumber(0.45, 1.35),
		_rng:NextNumber(-1, 1)
	).Unit
	shard.AssemblyLinearVelocity = outward * _rng:NextNumber(26, 52)
	shard.AssemblyAngularVelocity =
		Vector3.new(_rng:NextNumber(-18, 18), _rng:NextNumber(-18, 18), _rng:NextNumber(-18, 18))

	local att0 = Instance.new("Attachment")
	att0.Position = Vector3.new(0, 0.16, 0)
	att0.Parent = shard

	local att1 = Instance.new("Attachment")
	att1.Position = Vector3.new(0, -0.16, 0)
	att1.Parent = shard

	local trail = Instance.new("Trail")
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 215, 105), Color3.fromRGB(255, 85, 25))
	trail.LightEmission = 1
	trail.Lifetime = 0.25
	trail.Transparency = NumberSequence.new(0.15, 1)
	trail.Parent = shard

	local cleaned = false
	local function cleanup(): ()
		if cleaned then
			return
		end
		cleaned = true
		_activeDebrisCount = math.max(0, _activeDebrisCount - 1)
		if shard.Parent then
			shard:Destroy()
		end
	end

	shard.Destroying:Connect(function()
		if not cleaned then
			cleaned = true
			_activeDebrisCount = math.max(0, _activeDebrisCount - 1)
		end
	end)

	task.delay(SHARD_LIFETIME, cleanup)
end

local function _spawnFinisherChainDetonation(
	pos: Vector3,
	accentColor: Color3,
	spec: FinisherDetonationSpec
): ()
	local folder = _ensureVfxFolder()
	local fieryColor = Color3.fromRGB(255, 118, 36):Lerp(accentColor, 0.25)

	-- O76: nichts Deckendes vor dem Titanen, nur Funken und Staub an den Fuessen
	local lowVfx = _isLowVfx()
	local feet = Vector3.new(
		pos.X + spec.offset.X * 0.6 + _rng:NextNumber(-3, 3),
		pos.Y - spec.offset.Y - 0.2,
		pos.Z + _rng:NextNumber(-7, 7)
	)

	local puff = Instance.new("Part")
	puff.Name = "FinisherFootPuff"
	puff.Size = Vector3.new(3, 0.2, 3)
	puff.Position = feet
	puff.Anchored = true
	puff.CanCollide = false
	puff.CanQuery = false
	puff.CastShadow = false
	puff.Transparency = 1
	puff.Parent = folder
	_trackFinisherPart(puff)

	local dust = Instance.new("ParticleEmitter")
	dust.Name = "FinisherFootDust"
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(Color3.fromRGB(176, 160, 138))
	dust.Size = NumberSequence.new(2, 5.5)
	dust.Transparency = NumberSequence.new(0.45, 1)
	dust.Lifetime = NumberRange.new(0.5, 0.9)
	dust.Speed = NumberRange.new(6, 14)
	dust.SpreadAngle = Vector2.new(80, 80)
	dust.Rate = 0
	dust.Parent = puff
	dust:Emit(if lowVfx then 3 else math.floor(spec.blastDiameter * 0.5))

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "FinisherFootSparks"
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 232, 140), fieryColor)
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.5, 0.05)
	sparks.Lifetime = NumberRange.new(0.35, 0.7)
	sparks.Speed = NumberRange.new(16, 34)
	sparks.SpreadAngle = Vector2.new(65, 65)
	sparks.Acceleration = Vector3.new(0, -40, 0)
	sparks.Rate = 0
	sparks.Parent = puff
	sparks:Emit(if lowVfx then 5 else 16)

	task.delay(1.2, function()
		if puff.Parent then
			puff:Destroy()
		end
	end)

	-- Flacher Bodenring
	local ring = Instance.new("Part")
	ring.Name = "FinisherChainRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = fieryColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.55
	ring.Size = Vector3.new(0.12, 3.2, 3.2)
	ring.CFrame = CFrame.new(feet) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = folder
	_trackFinisherPart(ring)

	local ringInfo = TweenInfo.new(0.46, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local ringTween = _trackFinisherTween(TweenService:Create(ring, ringInfo, {
		Size = Vector3.new(0.08, spec.ringDiameter * 0.7, spec.ringDiameter * 0.7),
		Transparency = 1,
	}))
	ringTween:Play()
	ringTween.Completed:Connect(function()
		if ring.Parent then
			ring:Destroy()
		end
	end)

	-- Pooled tumbling scorched debris shards (respects MAX_DEBRIS_SHARDS & LowVfxMode)
	if not lowVfx then
		for _ = 1, 3 do
			if _activeDebrisCount >= MAX_DEBRIS_SHARDS then
				break
			end
			_spawnScorchedDebrisShard(feet + Vector3.new(0, 0.6, 0), accentColor)
		end
	end

	-- Camera shake pulse + SFX + haptic pulse
	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(spec.shakeIntensity, 0.24)
	end
	if not _isAudioMuted() then
		FeedbackController.playSfx("TITAN_IMPACT")
	end
	local audioEngine = _getAudioEngine()
	if audioEngine then
		audioEngine.pulseHaptic(0.75, 0.16)
	end
end

local function _spawnFinisherAftermathFinale(basePos: Vector3, accentColor: Color3): ()
	local folder = _ensureVfxFolder()
	local floorPos = basePos + Vector3.new(0, -0.2, 0)
	local goldAmber = Color3.fromRGB(255, 198, 65):Lerp(accentColor, 0.15)
	local targetDiameter = FINISHER_FINAL_RING_RADIUS * 2

	-- Massive golden-amber final shockwave ring (radius 46) across Pit floor
	local finalRing = Instance.new("Part")
	finalRing.Name = "FinisherFinalShockwaveRing"
	finalRing.Shape = Enum.PartType.Cylinder
	finalRing.Material = Enum.Material.Neon
	finalRing.Color = goldAmber
	finalRing.Anchored = true
	finalRing.CanCollide = false
	finalRing.CanQuery = false
	finalRing.CastShadow = false
	finalRing.Transparency = 0.55
	finalRing.Size = Vector3.new(0.14, 8, 8)
	finalRing.CFrame = CFrame.new(floorPos) * CFrame.Angles(0, 0, math.rad(90))
	finalRing.Parent = folder
	_trackFinisherPart(finalRing)

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "FinisherFinalLight"
	ringLight.Color = goldAmber
	ringLight.Brightness = 3
	ringLight.Range = 30
	ringLight.Parent = finalRing

	local ringInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	_trackFinisherTween(TweenService:Create(ringLight, ringInfo, {
		Brightness = 0,
		Range = 8,
	})):Play()
	local ringTween = _trackFinisherTween(TweenService:Create(finalRing, ringInfo, {
		Size = Vector3.new(0.08, targetDiameter, targetDiameter),
		Transparency = 1,
	}))
	ringTween:Play()
	ringTween.Completed:Connect(function()
		if finalRing.Parent then
			finalRing:Destroy()
		end
	end)

	-- Upward golden spark/ember fountain (skipped on LowVfxMode)
	if not _isLowVfx() then
		local fountainAnchor = Instance.new("Part")
		fountainAnchor.Name = "FinisherGoldenEmberFountain"
		fountainAnchor.Size = Vector3.new(10, 0.5, 10)
		fountainAnchor.Position = floorPos + Vector3.new(0, 1.0, 0)
		fountainAnchor.Anchored = true
		fountainAnchor.CanCollide = false
		fountainAnchor.CanQuery = false
		fountainAnchor.CastShadow = false
		fountainAnchor.Transparency = 1
		fountainAnchor.Parent = folder
		_trackFinisherPart(fountainAnchor)

		local emberEmitter = Instance.new("ParticleEmitter")
		emberEmitter.Name = "FinisherGoldenEmbers"
		emberEmitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 185)),
			ColorSequenceKeypoint.new(0.5, goldAmber),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 105, 30)),
		})
		emberEmitter.LightEmission = 1
		emberEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.85),
			NumberSequenceKeypoint.new(0.6, 0.5),
			NumberSequenceKeypoint.new(1, 0.08),
		})
		emberEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		emberEmitter.Lifetime = NumberRange.new(0.45, 0.85)
		emberEmitter.Rate = 0
		emberEmitter.Speed = NumberRange.new(28, 62)
		emberEmitter.SpreadAngle = Vector2.new(38, 38)
		emberEmitter.EmissionDirection = Enum.NormalId.Top
		emberEmitter.Acceleration = Vector3.new(0, -34, 0)
		emberEmitter.Parent = fountainAnchor
		emberEmitter:Emit(48)

		task.delay(0.95, function()
			if fountainAnchor.Parent then
				fountainAnchor:Destroy()
			end
		end)
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(1.15, 0.42)
	end
	if not _isAudioMuted() then
		FeedbackController.playSfx("TITAN_IMPACT")
	end
	local audioEngine = _getAudioEngine()
	if audioEngine then
		audioEngine.pulseHaptic(0.95, 0.25)
	end
end

local function _spawnExecutionShockwaveRing(
	position: Vector3,
	startColor: Color3,
	endColor: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
): ()
	if _isLowVfx() or _activeExecutionRings >= MAX_EXECUTION_RINGS then
		return
	end
	_activeExecutionRings += 1

	local folder = _ensureVfxFolder()
	local ring = Instance.new("Part")
	ring.Name = "ExecutionShockwaveRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = startColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.55
	ring.Size = Vector3.new(0.12, startDiameter, startDiameter)
	ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = folder
	_trackFinisherPart(ring)

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "ExecutionShockwaveLight"
	ringLight.Color = startColor
	ringLight.Brightness = 3
	ringLight.Range = 24
	ringLight.Parent = ring

	local released = false
	local function releaseRing(): ()
		if released then
			return
		end
		released = true
		_activeExecutionRings = math.max(0, _activeExecutionRings - 1)
		if ring.Parent then
			ring:Destroy()
		end
	end

	local ringInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	_trackFinisherTween(TweenService:Create(ringLight, ringInfo, {
		Brightness = 0,
		Range = 6,
	})):Play()

	local ringTween = _trackFinisherTween(TweenService:Create(ring, ringInfo, {
		Size = Vector3.new(0.08, endDiameter, endDiameter),
		Color = endColor,
		Transparency = 1,
	}))
	ringTween:Play()
	ringTween.Completed:Connect(releaseRing)
	task.delay(duration + 0.1, releaseRing)
end

local function _spawnExecutionBonusFountain(basePos: Vector3): ()
	if _isLowVfx() then
		return
	end

	local folder = _ensureVfxFolder()
	local fountainAnchor = Instance.new("Part")
	fountainAnchor.Name = "ExecutionBonusSparkFountain"
	fountainAnchor.Size = Vector3.new(12, 0.5, 12)
	fountainAnchor.Position = basePos + Vector3.new(0, 1.25, 0)
	fountainAnchor.Anchored = true
	fountainAnchor.CanCollide = false
	fountainAnchor.CanQuery = false
	fountainAnchor.CastShadow = false
	fountainAnchor.Transparency = 1
	fountainAnchor.Parent = folder
	_trackFinisherPart(fountainAnchor)

	local sparkEmitter = Instance.new("ParticleEmitter")
	sparkEmitter.Name = "ExecutionBonusScrapSparks"
	sparkEmitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 225, 95)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 235, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 185, 50)),
	})
	sparkEmitter.LightEmission = 1
	sparkEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.95),
		NumberSequenceKeypoint.new(0.55, 0.55),
		NumberSequenceKeypoint.new(1, 0.1),
	})
	sparkEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(1, 1),
	})
	sparkEmitter.Lifetime = NumberRange.new(0.55, 1.0)
	sparkEmitter.Rate = 0
	sparkEmitter.Speed = NumberRange.new(34, 72)
	sparkEmitter.SpreadAngle = Vector2.new(44, 44)
	sparkEmitter.EmissionDirection = Enum.NormalId.Top
	sparkEmitter.Acceleration = Vector3.new(0, -32, 0)
	sparkEmitter.Parent = fountainAnchor
	sparkEmitter:Emit(64)

	task.delay(1.1, function()
		if fountainAnchor.Parent then
			fountainAnchor:Destroy()
		end
	end)
end

local function _handleTitanCollapseFinisher(payload: Remotes.TitanCollapseFinisherPayload): ()
	if type(payload) ~= "table" or typeof(payload.position) ~= "Vector3" then
		return
	end

	_cleanupFinisherVfx(false)
	local token = _finisherToken
	local folder = _ensureVfxFolder()
	local basePos = payload.position
	local isStaggerExecution = payload.isStaggerExecution == true
	local accentColor = if typeof(payload.accentColor) == "Color3"
		then payload.accentColor
		else Color3.fromRGB(255, 185, 65)
	local shakeAllowed = _localPlayer:GetAttribute("DisableCameraShake") ~= true

	if isStaggerExecution then
		local audioEngine = _getAudioEngine()
		if audioEngine and audioEngine.playStaggerExecution then
			audioEngine.playStaggerExecution()
		end
	end

	-- O76: TitanStateSync(active=false) kommt direkt danach und darf den Finisher nicht abraeumen
	(CombatVfxController :: any)._finisherBusyUntil = os.clock() + 2.9

	-- Stage 1 — Anticipation (0.0-0.5s): zusammenziehender Bodenring + FOV sweep 70 -> 61
	local chargeRing = Instance.new("Part")
	chargeRing.Name = "FinisherChargeRing"
	chargeRing.Shape = Enum.PartType.Cylinder
	chargeRing.Material = Enum.Material.Neon
	chargeRing.Color = Color3.fromRGB(255, 240, 175):Lerp(accentColor, 0.25)
	chargeRing.Anchored = true
	chargeRing.CanCollide = false
	chargeRing.CanQuery = false
	chargeRing.CastShadow = false
	chargeRing.Transparency = 0.85
	chargeRing.Size = Vector3.new(0.1, 44, 44)
	chargeRing.CFrame = CFrame.new(basePos + Vector3.new(0, -0.3, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	chargeRing.Parent = folder
	_trackFinisherPart(chargeRing)

	local shrinkInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	_trackFinisherTween(TweenService:Create(chargeRing, shrinkInfo, {
		Size = Vector3.new(0.1, 10, 10),
		Transparency = 0.45,
	})):Play()

	if shakeAllowed then
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			local fovIn = _trackFinisherTween(
				TweenService:Create(
					camera,
					TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ FieldOfView = FINISHER_ANTICIPATION_FOV }
				)
			)
			_activeFovTween = fovIn
			fovIn:Play()
		end
	end

	-- 0.06s (or 0.07s on StaggerExecution) micro-hitstop FOV snap at t = 0.5s + charge ring removal
	task.delay(0.5, function()
		if _finisherToken ~= token then
			return
		end
		if chargeRing.Parent then
			chargeRing:Destroy()
		end
		if isStaggerExecution then
			local ringPos = basePos + Vector3.new(0, 0.35, 0)
			_spawnExecutionShockwaveRing(
				ringPos,
				Color3.fromRGB(0, 235, 255),
				Color3.fromRGB(255, 205, 65),
				6,
				68,
				0.55
			)
			_spawnExecutionShockwaveRing(
				ringPos,
				Color3.fromRGB(255, 205, 65),
				Color3.fromRGB(0, 235, 255),
				10,
				92,
				0.72
			)
		end
		if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
			local camera = Workspace.CurrentCamera
			if camera then
				_fovPulseToken += 1
				if _activeFovTween then
					_activeFovTween:Cancel()
					_activeFovTween = nil
				end
				local hitstopFov = if isStaggerExecution
					then EXECUTION_HITSTOP_FOV
					else FINISHER_HITSTOP_FOV
				local hitstopDuration = if isStaggerExecution
					then EXECUTION_HITSTOP_DURATION
					else FINISHER_HITSTOP_DURATION
				camera.FieldOfView = hitstopFov
				task.delay(hitstopDuration, function()
					if _finisherToken ~= token then
						return
					end
					local cam = Workspace.CurrentCamera
					if cam and _localPlayer:GetAttribute("DisableCameraShake") ~= true then
						cam.FieldOfView = FINISHER_ANTICIPATION_FOV
					end
				end)
			end
		end
	end)

	-- Stage 2 — Impact (0.5-1.8s): 5 staggered chain-detonations
	for _, spec in ipairs(FINISHER_DETONATIONS) do
		task.delay(spec.delaySec, function()
			if _finisherToken ~= token then
				return
			end
			_spawnFinisherChainDetonation(basePos + spec.offset, accentColor, spec)
		end)
	end

	-- Stage 3 — Aftermath (1.8-2.4s): Dramatic FOV kick 61 -> 76 (or 79 on StaggerExecution) -> 70 + final shockwave ring + ember fountain
	task.delay(1.8, function()
		if _finisherToken ~= token then
			return
		end
		_spawnFinisherAftermathFinale(basePos, accentColor)
		if isStaggerExecution then
			_spawnExecutionBonusFountain(basePos)
		end

		if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
			local camera = Workspace.CurrentCamera
			if camera then
				_fovPulseToken += 1
				if _activeFovTween then
					_activeFovTween:Cancel()
					_activeFovTween = nil
				end
				local aftermathFov = if isStaggerExecution
					then EXECUTION_AFTERMATH_FOV
					else FINISHER_AFTERMATH_FOV
				local kickOut = _trackFinisherTween(
					TweenService:Create(
						camera,
						TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ FieldOfView = aftermathFov }
					)
				)
				_activeFovTween = kickOut
				kickOut:Play()

				task.delay(0.16, function()
					if _finisherToken ~= token then
						return
					end
					local cam = Workspace.CurrentCamera
					if not cam or _localPlayer:GetAttribute("DisableCameraShake") == true then
						return
					end
					if _activeFovTween then
						_activeFovTween:Cancel()
						_activeFovTween = nil
					end
					local settleFov = _trackFinisherTween(
						TweenService:Create(
							cam,
							TweenInfo.new(0.44, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ FieldOfView = DEFAULT_FOV }
						)
					)
					_activeFovTween = settleFov
					settleFov:Play()
				end)
			end
		end
	end)

	-- Deterministic cleanup after full sequence + aftermath fade
	task.delay(2.85, function()
		if _finisherToken ~= token then
			return
		end
		_cleanupFinisherVfx(false)
	end)
end

local function _cleanupAerialTrail(): ()
	if _aerialTrail and _aerialTrail.Parent then
		_aerialTrail:Destroy()
	end
	_aerialTrail = nil
	if _aerialAtt0 and _aerialAtt0.Parent then
		_aerialAtt0:Destroy()
	end
	_aerialAtt0 = nil
	if _aerialAtt1 and _aerialAtt1.Parent then
		_aerialAtt1:Destroy()
	end
	_aerialAtt1 = nil
end

local function _handleAerialBoostState(payload: Remotes.AerialBoostPayload): ()
	if type(payload) ~= "table" then
		return
	end
	_aerialTrailToken += 1
	local token = _aerialTrailToken

	if payload.active ~= true or _isLowVfx() then
		_cleanupAerialTrail()
		return
	end

	local character = _localPlayer.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		_cleanupAerialTrail()
		return
	end

	local hasActiveTrail = _aerialTrail ~= nil
		and _aerialTrail.Parent == hrp
		and _aerialAtt0 ~= nil
		and _aerialAtt0.Parent == hrp
		and _aerialAtt1 ~= nil
		and _aerialAtt1.Parent == hrp

	if not hasActiveTrail then
		_cleanupAerialTrail()

		local att0 = Instance.new("Attachment")
		att0.Name = "AerialBoostTrailAtt0"
		att0.Position = Vector3.new(0, 1.1, 0)
		att0.Parent = hrp

		local att1 = Instance.new("Attachment")
		att1.Name = "AerialBoostTrailAtt1"
		att1.Position = Vector3.new(0, -1.1, 0)
		att1.Parent = hrp

		local trail = Instance.new("Trail")
		trail.Name = "AerialBoostTrail"
		trail.Attachment0 = att0
		trail.Attachment1 = att1
		trail.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(105, 248, 255)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 225, 110)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 65)),
		})
		trail.LightEmission = 1
		trail.Lifetime = 0.35
		trail.MinLength = 0.1
		trail.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.Parent = hrp

		_aerialAtt0 = att0
		_aerialAtt1 = att1
		_aerialTrail = trail
	end

	local now = if payload.expiresAt > 1e9 then Workspace:GetServerTimeNow() else os.clock()
	local remaining = math.clamp(payload.expiresAt - now, 0.1, 10)
	task.delay(remaining, function()
		if _aerialTrailToken == token then
			_cleanupAerialTrail()
		end
	end)
end

type ShieldBreakRingEntry = {
	outerRing: Part,
	innerRing: Part,
	ringLight: PointLight,
	active: boolean,
	startTime: number,
	duration: number,
	origin: Vector3,
	startDiameter: number,
	endDiameter: number,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
}

local _shieldBreakRingPool: { ShieldBreakRingEntry } = {}
local _shieldBreakRingCursor = 0
local _shieldBreakRingConn: RBXScriptConnection? = nil

local function _ensureShieldBreakRingEntry(index: number): ShieldBreakRingEntry
	local existing = _shieldBreakRingPool[index]
	if existing then
		return existing
	end

	local outerRing = Instance.new("Part")
	outerRing.Name = string.format("ShieldBreakOuterRing_%d", index)
	outerRing.Shape = Enum.PartType.Cylinder
	outerRing.Material = Enum.Material.Neon
	outerRing.Color = Color3.fromRGB(64, 238, 255)
	outerRing.Anchored = true
	outerRing.CanCollide = false
	outerRing.CanQuery = false
	outerRing.CanTouch = false
	outerRing.CastShadow = false
	outerRing.Transparency = 1

	local innerRing = Instance.new("Part")
	innerRing.Name = string.format("ShieldBreakInnerRing_%d", index)
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(255, 214, 82)
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CanTouch = false
	innerRing.CastShadow = false
	innerRing.Transparency = 1

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "ShieldBreakRingLight"
	ringLight.Color = Color3.fromRGB(64, 238, 255)
	ringLight.Brightness = 0
	ringLight.Range = 28
	ringLight.Parent = outerRing

	local entry: ShieldBreakRingEntry = {
		outerRing = outerRing,
		innerRing = innerRing,
		ringLight = ringLight,
		active = false,
		startTime = 0,
		duration = SHIELD_BREAK_RING_DURATION,
		origin = Vector3.zero,
		startDiameter = 5,
		endDiameter = 42,
		outerStartColor = Color3.fromRGB(64, 238, 255),
		outerEndColor = Color3.fromRGB(255, 214, 82),
		innerStartColor = Color3.fromRGB(255, 224, 108),
		innerEndColor = Color3.fromRGB(92, 244, 255),
	}
	_shieldBreakRingPool[index] = entry
	return entry
end

local function _deactivateShieldBreakRings(): ()
	if _shieldBreakRingConn then
		_shieldBreakRingConn:Disconnect()
		_shieldBreakRingConn = nil
	end
	for _, entry in ipairs(_shieldBreakRingPool) do
		entry.active = false
		entry.ringLight.Brightness = 0
		if entry.outerRing.Parent then
			entry.outerRing.Parent = nil
		end
		if entry.innerRing.Parent then
			entry.innerRing.Parent = nil
		end
	end
end

local function _startShieldBreakRingLoop(): ()
	if _shieldBreakRingConn then
		return
	end

	_shieldBreakRingConn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local anyActive = false

		for _, entry in ipairs(_shieldBreakRingPool) do
			if entry.active then
				local elapsed = now - entry.startTime
				local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
				if alpha >= 1 then
					entry.active = false
					entry.ringLight.Brightness = 0
					if entry.outerRing.Parent then
						entry.outerRing.Parent = nil
					end
					if entry.innerRing.Parent then
						entry.innerRing.Parent = nil
					end
				else
					anyActive = true
					local eased = 1 - (1 - alpha) * (1 - alpha)
					local outerDia = entry.startDiameter
						+ (entry.endDiameter - entry.startDiameter) * eased
					local innerDia = outerDia * 0.72
					local thickness = math.max(0.10, 0.36 * (1 - alpha * 0.65))
					local ringCFrame = CFrame.new(entry.origin) * CFrame.Angles(0, 0, math.rad(90))

					entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
					entry.outerRing.CFrame = ringCFrame
					entry.outerRing.Color = entry.outerStartColor:Lerp(entry.outerEndColor, eased)
					entry.outerRing.Transparency = 0.06 + 0.94 * (alpha * alpha)

					entry.innerRing.Size = Vector3.new(thickness * 0.85, innerDia, innerDia)
					entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.25, 0)
					entry.innerRing.Color = entry.innerStartColor:Lerp(entry.innerEndColor, eased)
					entry.innerRing.Transparency = 0.14 + 0.86 * alpha

					entry.ringLight.Brightness = 7 * (1 - alpha)
					entry.ringLight.Range = 14 + 22 * (1 - alpha)
					entry.ringLight.Color = entry.outerRing.Color
				end
			end
		end

		if not anyActive and _shieldBreakRingConn then
			_shieldBreakRingConn:Disconnect()
			_shieldBreakRingConn = nil
		end
	end)
end

local function _spawnShieldBreakShockwaveRing(
	position: Vector3,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
): ()
	if _isLowVfx() then
		return
	end

	_shieldBreakRingCursor = (_shieldBreakRingCursor % MAX_SHIELD_BREAK_RINGS) + 1
	local entry = _ensureShieldBreakRingEntry(_shieldBreakRingCursor)
	local folder = _ensureVfxFolder()

	entry.active = true
	entry.startTime = os.clock()
	entry.duration = math.max(0.12, duration)
	entry.origin = position
	entry.startDiameter = startDiameter
	entry.endDiameter = endDiameter
	entry.outerStartColor = outerStartColor
	entry.outerEndColor = outerEndColor
	entry.innerStartColor = innerStartColor
	entry.innerEndColor = innerEndColor

	local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	entry.outerRing.Size = Vector3.new(0.36, startDiameter, startDiameter)
	entry.outerRing.CFrame = initCFrame
	entry.outerRing.Color = outerStartColor
	entry.outerRing.Transparency = 0.06
	entry.outerRing.Parent = folder

	local innerInitDia = startDiameter * 0.72
	entry.innerRing.Size = Vector3.new(0.30, innerInitDia, innerInitDia)
	entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.25, 0)
	entry.innerRing.Color = innerStartColor
	entry.innerRing.Transparency = 0.14
	entry.innerRing.Parent = folder

	entry.ringLight.Color = outerStartColor
	entry.ringLight.Brightness = 7
	entry.ringLight.Range = 36

	_startShieldBreakRingLoop()
end

local function _resolveActiveTitanOrigin(): Vector3
	local titanModel = Workspace:FindFirstChild("ActiveTitan")
	if titanModel and titanModel:IsA("Model") then
		return titanModel:GetPivot().Position
	end
	return Vector3.new(0, 8, 0)
end

local function _triggerShieldBreakVfx(position: Vector3?): ()
	local origin = position or _resolveActiveTitanOrigin()

	local audioEngine = _getAudioEngine()
	if audioEngine and audioEngine.playShieldBreak then
		audioEngine.playShieldBreak(origin)
	end

	if not _isLowVfx() then
		local baseWavePos = origin + Vector3.new(0, 1.5, 0)
		_spawnShieldBreakShockwaveRing(
			baseWavePos,
			Color3.fromRGB(64, 238, 255),
			Color3.fromRGB(255, 214, 82),
			Color3.fromRGB(255, 224, 108),
			Color3.fromRGB(92, 244, 255),
			5.5,
			44,
			SHIELD_BREAK_RING_DURATION
		)
		_spawnShieldBreakShockwaveRing(
			baseWavePos + Vector3.new(0, 2.2, 0),
			Color3.fromRGB(255, 214, 82),
			Color3.fromRGB(64, 238, 255),
			Color3.fromRGB(220, 250, 255),
			Color3.fromRGB(255, 214, 82),
			7.5,
			56,
			SHIELD_BREAK_RING_DURATION + 0.12
		)
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(0.75, 0.24)
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			camera.FieldOfView = SHIELD_BREAK_HITSTOP_FOV
			task.delay(SHIELD_BREAK_HITSTOP_DURATION, function()
				if token ~= _fovPulseToken then
					return
				end
				local currentCam = Workspace.CurrentCamera
				if not currentCam then
					return
				end
				local kickTween = TweenService:Create(
					currentCam,
					TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = SHIELD_BREAK_KICK_FOV }
				)
				_activeFovTween = kickTween
				kickTween:Play()
				kickTween.Completed:Connect(function()
					if token ~= _fovPulseToken then
						return
					end
					local restoreCam = Workspace.CurrentCamera
					if not restoreCam then
						return
					end
					local restoreTween = TweenService:Create(
						restoreCam,
						TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ FieldOfView = DEFAULT_FOV }
					)
					_activeFovTween = restoreTween
					restoreTween:Play()
				end)
			end)
		end
	end
end

function CombatVfxController.playShieldBreak(position: Vector3?): ()
	_triggerShieldBreakVfx(position)
end

type SynergyRingEntry = {
	outerRing: Part,
	innerRing: Part,
	ringLight: PointLight,
	active: boolean,
	startTime: number,
	duration: number,
	origin: Vector3,
	startDiameter: number,
	endDiameter: number,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
}

local _synergyRingPool: { SynergyRingEntry } = {}
local _synergyRingCursor = 0
local _synergyRingConn: RBXScriptConnection? = nil

local function _ensureSynergyRingEntry(index: number): SynergyRingEntry
	local existing = _synergyRingPool[index]
	if existing then
		return existing
	end

	local outerRing = Instance.new("Part")
	outerRing.Name = string.format("SynergyOverdriveOuterRing_%d", index)
	outerRing.Shape = Enum.PartType.Cylinder
	outerRing.Material = Enum.Material.Neon
	outerRing.Color = Color3.fromRGB(255, 212, 72)
	outerRing.Anchored = true
	outerRing.CanCollide = false
	outerRing.CanQuery = false
	outerRing.CanTouch = false
	outerRing.CastShadow = false
	outerRing.Transparency = 1

	local innerRing = Instance.new("Part")
	innerRing.Name = string.format("SynergyOverdriveInnerRing_%d", index)
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(72, 236, 255)
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CanTouch = false
	innerRing.CastShadow = false
	innerRing.Transparency = 1

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "SynergyOverdriveRingLight"
	ringLight.Color = Color3.fromRGB(255, 212, 72)
	ringLight.Brightness = 0
	ringLight.Range = 28
	ringLight.Parent = outerRing

	local entry: SynergyRingEntry = {
		outerRing = outerRing,
		innerRing = innerRing,
		ringLight = ringLight,
		active = false,
		startTime = 0,
		duration = SYNERGY_RING_DURATION,
		origin = Vector3.zero,
		startDiameter = 4,
		endDiameter = 36,
		outerStartColor = Color3.fromRGB(255, 212, 72),
		outerEndColor = Color3.fromRGB(72, 236, 255),
		innerStartColor = Color3.fromRGB(72, 236, 255),
		innerEndColor = Color3.fromRGB(255, 224, 108),
	}
	_synergyRingPool[index] = entry
	return entry
end

local function _deactivateSynergyRings(): ()
	if _synergyRingConn then
		_synergyRingConn:Disconnect()
		_synergyRingConn = nil
	end
	for _, entry in ipairs(_synergyRingPool) do
		entry.active = false
		entry.ringLight.Brightness = 0
		if entry.outerRing.Parent then
			entry.outerRing.Parent = nil
		end
		if entry.innerRing.Parent then
			entry.innerRing.Parent = nil
		end
	end
end

local function _startSynergyRingLoop(): ()
	if _synergyRingConn then
		return
	end

	_synergyRingConn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local anyActive = false

		for _, entry in ipairs(_synergyRingPool) do
			if entry.active then
				local elapsed = now - entry.startTime
				local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
				if alpha >= 1 then
					entry.active = false
					entry.ringLight.Brightness = 0
					if entry.outerRing.Parent then
						entry.outerRing.Parent = nil
					end
					if entry.innerRing.Parent then
						entry.innerRing.Parent = nil
					end
				else
					anyActive = true
					local eased = 1 - (1 - alpha) * (1 - alpha)
					local outerDia = entry.startDiameter
						+ (entry.endDiameter - entry.startDiameter) * eased
					local innerDia = outerDia * 0.70
					local thickness = math.max(0.10, 0.34 * (1 - alpha * 0.6))
					local ringCFrame = CFrame.new(entry.origin + Vector3.new(0, alpha * 1.8, 0))
						* CFrame.Angles(0, 0, math.rad(90))

					entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
					entry.outerRing.CFrame = ringCFrame
					entry.outerRing.Color = entry.outerStartColor:Lerp(entry.outerEndColor, eased)
					entry.outerRing.Transparency = 0.08 + 0.92 * (alpha * alpha)

					entry.innerRing.Size = Vector3.new(thickness * 0.85, innerDia, innerDia)
					entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.2, 0)
					entry.innerRing.Color = entry.innerStartColor:Lerp(entry.innerEndColor, eased)
					entry.innerRing.Transparency = 0.16 + 0.84 * alpha

					entry.ringLight.Brightness = 6 * (1 - alpha)
					entry.ringLight.Range = 14 + 20 * (1 - alpha)
					entry.ringLight.Color = entry.outerRing.Color
				end
			end
		end

		if not anyActive and _synergyRingConn then
			_synergyRingConn:Disconnect()
			_synergyRingConn = nil
		end
	end)
end

local function _spawnSynergyOverdriveRing(
	position: Vector3,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
): ()
	if _isLowVfx() then
		return
	end

	_synergyRingCursor = (_synergyRingCursor % MAX_SYNERGY_RINGS) + 1
	local entry = _ensureSynergyRingEntry(_synergyRingCursor)
	local folder = _ensureVfxFolder()

	entry.active = true
	entry.startTime = os.clock()
	entry.duration = math.max(0.12, duration)
	entry.origin = position
	entry.startDiameter = startDiameter
	entry.endDiameter = endDiameter
	entry.outerStartColor = outerStartColor
	entry.outerEndColor = outerEndColor
	entry.innerStartColor = innerStartColor
	entry.innerEndColor = innerEndColor

	local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	entry.outerRing.Size = Vector3.new(0.34, startDiameter, startDiameter)
	entry.outerRing.CFrame = initCFrame
	entry.outerRing.Color = outerStartColor
	entry.outerRing.Transparency = 0.08
	entry.outerRing.Parent = folder

	local innerInitDia = startDiameter * 0.70
	entry.innerRing.Size = Vector3.new(0.28, innerInitDia, innerInitDia)
	entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.2, 0)
	entry.innerRing.Color = innerStartColor
	entry.innerRing.Transparency = 0.16
	entry.innerRing.Parent = folder

	entry.ringLight.Color = outerStartColor
	entry.ringLight.Brightness = 6
	entry.ringLight.Range = 34

	_startSynergyRingLoop()
end

local function _resolveSynergyOrigin(): Vector3
	local character = _localPlayer.Character
	if character then
		local root = character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			return root.Position
		end
	end
	return _resolveActiveTitanOrigin()
end

local function _triggerSynergyOverdriveVfx(): ()
	local audioEngine = _getAudioEngine()
	if audioEngine and audioEngine.playSynergyOverdrive then
		audioEngine.playSynergyOverdrive()
	end

	if not _isLowVfx() then
		local origin = _resolveSynergyOrigin()
		_spawnSynergyOverdriveRing(
			origin + Vector3.new(0, 0.8, 0),
			Color3.fromRGB(255, 212, 72),
			Color3.fromRGB(72, 236, 255),
			Color3.fromRGB(72, 236, 255),
			Color3.fromRGB(255, 224, 108),
			4.5,
			34,
			SYNERGY_RING_DURATION
		)
		_spawnSynergyOverdriveRing(
			origin + Vector3.new(0, 2.4, 0),
			Color3.fromRGB(72, 236, 255),
			Color3.fromRGB(255, 212, 72),
			Color3.fromRGB(255, 224, 108),
			Color3.fromRGB(110, 246, 255),
			6.0,
			42,
			SYNERGY_RING_DURATION + 0.14
		)
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(0.45, 0.18)
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			camera.FieldOfView = SYNERGY_HITSTOP_FOV
			task.delay(SYNERGY_HITSTOP_DURATION, function()
				if token ~= _fovPulseToken then
					return
				end
				local currentCam = Workspace.CurrentCamera
				if not currentCam then
					return
				end
				local kickTween = TweenService:Create(
					currentCam,
					TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = SYNERGY_KICK_FOV }
				)
				_activeFovTween = kickTween
				kickTween:Play()
				kickTween.Completed:Connect(function()
					if token ~= _fovPulseToken then
						return
					end
					local restoreCam = Workspace.CurrentCamera
					if not restoreCam then
						return
					end
					local restoreTween = TweenService:Create(
						restoreCam,
						TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ FieldOfView = DEFAULT_FOV }
					)
					_activeFovTween = restoreTween
					restoreTween:Play()
				end)
			end)
		end
	end
end

local function _handleSynergyOverdriveAttributeChanged(): ()
	local rawUntil = Workspace:GetAttribute("SynergyOverdriveUntil")
	if type(rawUntil) ~= "number" or rawUntil <= 0 then
		_lastSynergyOverdriveUntil = 0
		return
	end
	if rawUntil <= _lastSynergyOverdriveUntil then
		return
	end
	_lastSynergyOverdriveUntil = rawUntil
	_triggerSynergyOverdriveVfx()
end

type EndgameAuraRingEntry = {
	outerRing: Part,
	innerRing: Part,
	ringLight: PointLight,
	active: boolean,
	startTime: number,
	duration: number,
	origin: Vector3,
	startDiameter: number,
	endDiameter: number,
	riseHeight: number,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
}

local _endgameAuraPool: { EndgameAuraRingEntry } = {}
local _endgameAuraCursor = 0
local _endgameAuraConn: RBXScriptConnection? = nil

local function _ensureEndgameAuraRingEntry(index: number): EndgameAuraRingEntry
	local existing = _endgameAuraPool[index]
	if existing then
		return existing
	end

	local outerRing = Instance.new("Part")
	outerRing.Name = string.format("EndgameAuraOuterRing_%d", index)
	outerRing.Shape = Enum.PartType.Cylinder
	outerRing.Material = Enum.Material.Neon
	outerRing.Color = Color3.fromRGB(195, 75, 255)
	outerRing.Anchored = true
	outerRing.CanCollide = false
	outerRing.CanQuery = false
	outerRing.CanTouch = false
	outerRing.CastShadow = false
	outerRing.Transparency = 1

	local innerRing = Instance.new("Part")
	innerRing.Name = string.format("EndgameAuraInnerRing_%d", index)
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(255, 206, 78)
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CanTouch = false
	innerRing.CastShadow = false
	innerRing.Transparency = 1

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "EndgameAuraRingLight"
	ringLight.Color = Color3.fromRGB(195, 75, 255)
	ringLight.Brightness = 0
	ringLight.Range = 36
	ringLight.Parent = outerRing

	local entry: EndgameAuraRingEntry = {
		outerRing = outerRing,
		innerRing = innerRing,
		ringLight = ringLight,
		active = false,
		startTime = 0,
		duration = ENDGAME_AURA_RING_DURATION,
		origin = Vector3.zero,
		startDiameter = 8,
		endDiameter = 68,
		riseHeight = 4,
		outerStartColor = Color3.fromRGB(195, 75, 255),
		outerEndColor = Color3.fromRGB(120, 45, 210),
		innerStartColor = Color3.fromRGB(225, 130, 255),
		innerEndColor = Color3.fromRGB(195, 75, 255),
	}
	_endgameAuraPool[index] = entry
	return entry
end

local function _deactivateEndgameAuraRings(): ()
	if _endgameAuraConn then
		_endgameAuraConn:Disconnect()
		_endgameAuraConn = nil
	end
	for _, entry in ipairs(_endgameAuraPool) do
		entry.active = false
		entry.ringLight.Brightness = 0
		if entry.outerRing.Parent then
			entry.outerRing.Parent = nil
		end
		if entry.innerRing.Parent then
			entry.innerRing.Parent = nil
		end
	end
end

local function _startEndgameAuraLoop(): ()
	if _endgameAuraConn then
		return
	end

	_endgameAuraConn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local anyActive = false

		for _, entry in ipairs(_endgameAuraPool) do
			if entry.active then
				local elapsed = now - entry.startTime
				local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
				if alpha >= 1 then
					entry.active = false
					entry.ringLight.Brightness = 0
					if entry.outerRing.Parent then
						entry.outerRing.Parent = nil
					end
					if entry.innerRing.Parent then
						entry.innerRing.Parent = nil
					end
				else
					anyActive = true
					local eased = 1 - (1 - alpha) * (1 - alpha)
					local outerDia = entry.startDiameter
						+ (entry.endDiameter - entry.startDiameter) * eased
					local innerDia = outerDia * 0.68
					local thickness = math.max(0.14, 0.55 * (1 - alpha * 0.55))
					local ringCFrame = CFrame.new(
						entry.origin + Vector3.new(0, alpha * entry.riseHeight, 0)
					) * CFrame.Angles(0, 0, math.rad(90))

					entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
					entry.outerRing.CFrame = ringCFrame
					entry.outerRing.Color = entry.outerStartColor:Lerp(entry.outerEndColor, eased)
					entry.outerRing.Transparency = 0.06 + 0.94 * (alpha * alpha)

					entry.innerRing.Size = Vector3.new(thickness * 0.85, innerDia, innerDia)
					entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.25, 0)
					entry.innerRing.Color = entry.innerStartColor:Lerp(entry.innerEndColor, eased)
					entry.innerRing.Transparency = 0.14 + 0.86 * alpha

					entry.ringLight.Brightness = 8 * (1 - alpha)
					entry.ringLight.Range = 20 + 28 * (1 - alpha)
					entry.ringLight.Color = entry.outerRing.Color
				end
			end
		end

		if not anyActive and _endgameAuraConn then
			_endgameAuraConn:Disconnect()
			_endgameAuraConn = nil
		end
	end)
end

local function _spawnEndgameAuraRing(
	position: Vector3,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
	startDiameter: number,
	endDiameter: number,
	riseHeight: number,
	duration: number
): ()
	if _isLowVfx() then
		return
	end

	_endgameAuraCursor = (_endgameAuraCursor % MAX_ENDGAME_AURA_RINGS) + 1
	local entry = _ensureEndgameAuraRingEntry(_endgameAuraCursor)
	local folder = _ensureVfxFolder()

	entry.active = true
	entry.startTime = os.clock()
	entry.duration = math.max(0.15, duration)
	entry.origin = position
	entry.startDiameter = startDiameter
	entry.endDiameter = endDiameter
	entry.riseHeight = riseHeight
	entry.outerStartColor = outerStartColor
	entry.outerEndColor = outerEndColor
	entry.innerStartColor = innerStartColor
	entry.innerEndColor = innerEndColor

	local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	entry.outerRing.Size = Vector3.new(0.55, startDiameter, startDiameter)
	entry.outerRing.CFrame = initCFrame
	entry.outerRing.Color = outerStartColor
	entry.outerRing.Transparency = 0.06
	entry.outerRing.Parent = folder

	local innerInitDia = startDiameter * 0.68
	entry.innerRing.Size = Vector3.new(0.45, innerInitDia, innerInitDia)
	entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.25, 0)
	entry.innerRing.Color = innerStartColor
	entry.innerRing.Transparency = 0.14
	entry.innerRing.Parent = folder

	entry.ringLight.Color = outerStartColor
	entry.ringLight.Brightness = 8
	entry.ringLight.Range = 46

	_startEndgameAuraLoop()
end

local function _triggerEndgameSpawnAuraVfx(tier: number): ()
	local audioEngine = _getAudioEngine()
	if audioEngine and audioEngine.playEndgameBossSpawn then
		audioEngine.playEndgameBossSpawn()
	end

	if not _isLowVfx() then
		local origin = _resolveActiveTitanOrigin()
		local isSolar = tier >= 5
		local outerStart = if isSolar
			then Color3.fromRGB(255, 206, 78)
			else Color3.fromRGB(195, 75, 255)
		local outerEnd = if isSolar
			then Color3.fromRGB(255, 136, 36)
			else Color3.fromRGB(120, 45, 210)
		local innerStart = if isSolar
			then Color3.fromRGB(255, 240, 175)
			else Color3.fromRGB(225, 130, 255)
		local innerEnd = if isSolar
			then Color3.fromRGB(255, 206, 78)
			else Color3.fromRGB(170, 95, 255)

		-- Ground shockwave + rising aura crown
		_spawnEndgameAuraRing(
			origin + Vector3.new(0, 1.0, 0),
			outerStart,
			outerEnd,
			innerStart,
			innerEnd,
			10,
			74,
			2.5,
			ENDGAME_AURA_RING_DURATION
		)
		_spawnEndgameAuraRing(
			origin + Vector3.new(0, 6.0, 0),
			innerStart,
			outerStart,
			outerStart,
			outerEnd,
			8,
			58,
			10.0,
			ENDGAME_AURA_RING_DURATION + 0.18
		)
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(if tier >= 5 then 0.72 else 0.58, 0.28)
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			camera.FieldOfView = ENDGAME_HITSTOP_FOV
			task.delay(ENDGAME_HITSTOP_DURATION, function()
				if token ~= _fovPulseToken then
					return
				end
				local currentCam = Workspace.CurrentCamera
				if not currentCam then
					return
				end
				local kickTween = TweenService:Create(
					currentCam,
					TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = ENDGAME_KICK_FOV }
				)
				_activeFovTween = kickTween
				kickTween:Play()
				kickTween.Completed:Connect(function()
					if token ~= _fovPulseToken then
						return
					end
					local restoreCam = Workspace.CurrentCamera
					if not restoreCam then
						return
					end
					local restoreTween = TweenService:Create(
						restoreCam,
						TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ FieldOfView = DEFAULT_FOV }
					)
					_activeFovTween = restoreTween
					restoreTween:Play()
				end)
			end)
		end
	end
end

local function _handleEndgameTierAttributeChanged(): ()
	local rawTier = Workspace:GetAttribute("TitanEndgameTier")
	if type(rawTier) ~= "number" or rawTier < 4 then
		_lastEndgameTier = if type(rawTier) == "number" then rawTier else 0
		return
	end
	if rawTier == _lastEndgameTier then
		return
	end
	_lastEndgameTier = rawTier
	_triggerEndgameSpawnAuraVfx(rawTier)
end

type PrestigePulseEntry = {
	outerRing: Part,
	innerRing: Part,
	ringLight: PointLight,
	active: boolean,
	startTime: number,
	duration: number,
	origin: Vector3,
	startDiameter: number,
	endDiameter: number,
	riseHeight: number,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
}

local _prestigePulsePool: { PrestigePulseEntry } = {}
local _prestigePulseCursor = 0
local _prestigePulseConn: RBXScriptConnection? = nil

local function _ensurePrestigePulseEntry(index: number): PrestigePulseEntry
	local existing = _prestigePulsePool[index]
	if existing then
		return existing
	end

	local outerRing = Instance.new("Part")
	outerRing.Name = string.format("PrestigePulseOuterRing_%d", index)
	outerRing.Shape = Enum.PartType.Cylinder
	outerRing.Material = Enum.Material.Neon
	outerRing.Color = Color3.fromRGB(255, 215, 80)
	outerRing.Anchored = true
	outerRing.CanCollide = false
	outerRing.CanQuery = false
	outerRing.CanTouch = false
	outerRing.CastShadow = false
	outerRing.Transparency = 1

	local innerRing = Instance.new("Part")
	innerRing.Name = string.format("PrestigePulseInnerRing_%d", index)
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(255, 245, 185)
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CanTouch = false
	innerRing.CastShadow = false
	innerRing.Transparency = 1

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "PrestigePulseRingLight"
	ringLight.Color = Color3.fromRGB(255, 215, 80)
	ringLight.Brightness = 0
	ringLight.Range = 34
	ringLight.Parent = outerRing

	local entry: PrestigePulseEntry = {
		outerRing = outerRing,
		innerRing = innerRing,
		ringLight = ringLight,
		active = false,
		startTime = 0,
		duration = PRESTIGE_PULSE_DURATION,
		origin = Vector3.zero,
		startDiameter = 6,
		endDiameter = 48,
		riseHeight = 4,
		outerStartColor = Color3.fromRGB(255, 215, 80),
		outerEndColor = Color3.fromRGB(255, 165, 32),
		innerStartColor = Color3.fromRGB(255, 245, 185),
		innerEndColor = Color3.fromRGB(255, 215, 80),
	}
	_prestigePulsePool[index] = entry
	return entry
end

local function _deactivatePrestigePulses(): ()
	if _prestigePulseConn then
		_prestigePulseConn:Disconnect()
		_prestigePulseConn = nil
	end
	for _, entry in ipairs(_prestigePulsePool) do
		entry.active = false
		entry.ringLight.Brightness = 0
		if entry.outerRing.Parent then
			entry.outerRing.Parent = nil
		end
		if entry.innerRing.Parent then
			entry.innerRing.Parent = nil
		end
	end
end

local function _startPrestigePulseLoop(): ()
	if _prestigePulseConn then
		return
	end

	_prestigePulseConn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local anyActive = false

		for _, entry in ipairs(_prestigePulsePool) do
			if entry.active then
				local elapsed = now - entry.startTime
				local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
				if alpha >= 1 then
					entry.active = false
					entry.ringLight.Brightness = 0
					if entry.outerRing.Parent then
						entry.outerRing.Parent = nil
					end
					if entry.innerRing.Parent then
						entry.innerRing.Parent = nil
					end
				else
					anyActive = true
					local eased = 1 - (1 - alpha) * (1 - alpha)
					local outerDia = entry.startDiameter
						+ (entry.endDiameter - entry.startDiameter) * eased
					local innerDia = outerDia * 0.68
					local thickness = math.max(0.14, 0.50 * (1 - alpha * 0.55))
					local ringCFrame = CFrame.new(
						entry.origin + Vector3.new(0, alpha * entry.riseHeight, 0)
					) * CFrame.Angles(0, 0, math.rad(90))

					entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
					entry.outerRing.CFrame = ringCFrame
					entry.outerRing.Color = entry.outerStartColor:Lerp(entry.outerEndColor, eased)
					entry.outerRing.Transparency = 0.08 + 0.92 * (alpha * alpha)

					entry.innerRing.Size = Vector3.new(thickness * 0.85, innerDia, innerDia)
					entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.22, 0)
					entry.innerRing.Color = entry.innerStartColor:Lerp(entry.innerEndColor, eased)
					entry.innerRing.Transparency = 0.16 + 0.84 * alpha

					entry.ringLight.Brightness = 7 * (1 - alpha)
					entry.ringLight.Range = 18 + 24 * (1 - alpha)
					entry.ringLight.Color = entry.outerRing.Color
				end
			end
		end

		if not anyActive and _prestigePulseConn then
			_prestigePulseConn:Disconnect()
			_prestigePulseConn = nil
		end
	end)
end

local function _spawnPrestigePulseRing(
	position: Vector3,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
	startDiameter: number,
	endDiameter: number,
	riseHeight: number,
	duration: number
): ()
	if _isLowVfx() then
		return
	end

	_prestigePulseCursor = (_prestigePulseCursor % MAX_PRESTIGE_PULSES) + 1
	local entry = _ensurePrestigePulseEntry(_prestigePulseCursor)
	local folder = _ensureVfxFolder()

	entry.active = true
	entry.startTime = os.clock()
	entry.duration = math.max(0.15, duration)
	entry.origin = position
	entry.startDiameter = startDiameter
	entry.endDiameter = endDiameter
	entry.riseHeight = riseHeight
	entry.outerStartColor = outerStartColor
	entry.outerEndColor = outerEndColor
	entry.innerStartColor = innerStartColor
	entry.innerEndColor = innerEndColor

	local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	entry.outerRing.Size = Vector3.new(0.50, startDiameter, startDiameter)
	entry.outerRing.CFrame = initCFrame
	entry.outerRing.Color = outerStartColor
	entry.outerRing.Transparency = 0.08
	entry.outerRing.Parent = folder

	local innerInitDia = startDiameter * 0.68
	entry.innerRing.Size = Vector3.new(0.42, innerInitDia, innerInitDia)
	entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.22, 0)
	entry.innerRing.Color = innerStartColor
	entry.innerRing.Transparency = 0.16
	entry.innerRing.Parent = folder

	entry.ringLight.Color = outerStartColor
	entry.ringLight.Brightness = 7
	entry.ringLight.Range = 42

	_startPrestigePulseLoop()
end

local function _resolvePrestigeOrigin(): Vector3
	if _lastMonumentPromptPos then
		return _lastMonumentPromptPos
	end
	local monument = Workspace:FindFirstChild("Monument")
	if monument then
		if monument:IsA("BasePart") then
			return monument.Position
		elseif monument:IsA("Model") then
			return monument:GetPivot().Position
		end
	end
	return _resolveSynergyOrigin()
end

local function _triggerMonumentPrestigeVfx(): ()
	local audioEngine = _getAudioEngine()
	if audioEngine and audioEngine.playPrestigeChime then
		audioEngine.playPrestigeChime()
	end

	if not _isLowVfx() then
		local origin = _resolvePrestigeOrigin()
		local outerStart = Color3.fromRGB(255, 215, 80)
		local outerEnd = Color3.fromRGB(255, 165, 32)
		local innerStart = Color3.fromRGB(255, 245, 185)
		local innerEnd = Color3.fromRGB(255, 215, 80)

		_spawnPrestigePulseRing(
			origin + Vector3.new(0, 0.8, 0),
			outerStart,
			outerEnd,
			innerStart,
			innerEnd,
			6,
			48,
			2.0,
			PRESTIGE_PULSE_DURATION
		)
		_spawnPrestigePulseRing(
			origin + Vector3.new(0, 4.0, 0),
			innerStart,
			outerStart,
			outerStart,
			outerEnd,
			5,
			36,
			8.0,
			PRESTIGE_PULSE_DURATION + 0.14
		)
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(0.48, 0.22)
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			camera.FieldOfView = PRESTIGE_HITSTOP_FOV
			task.delay(PRESTIGE_HITSTOP_DURATION, function()
				if token ~= _fovPulseToken then
					return
				end
				local currentCam = Workspace.CurrentCamera
				if not currentCam then
					return
				end
				local kickTween = TweenService:Create(
					currentCam,
					TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = PRESTIGE_KICK_FOV }
				)
				_activeFovTween = kickTween
				kickTween:Play()
				kickTween.Completed:Connect(function()
					if token ~= _fovPulseToken then
						return
					end
					local restoreCam = Workspace.CurrentCamera
					if not restoreCam then
						return
					end
					local restoreTween = TweenService:Create(
						restoreCam,
						TweenInfo.new(0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ FieldOfView = DEFAULT_FOV }
					)
					_activeFovTween = restoreTween
					restoreTween:Play()
				end)
			end)
		end
	end
end

local function _handleMonumentBuffAttributeChanged(): ()
	local rawUntil = Workspace:GetAttribute("MonumentBuffUntil")
	if type(rawUntil) ~= "number" or rawUntil <= 0 then
		_lastMonumentBuffUntil = 0
		return
	end
	if rawUntil <= _lastMonumentBuffUntil then
		return
	end
	_lastMonumentBuffUntil = rawUntil
	_triggerMonumentPrestigeVfx()
end

type MagneticArcEntry = {
	outerArc: Part,
	innerArc: Part,
	arcLight: PointLight,
	active: boolean,
	startTime: number,
	duration: number,
	startPos: Vector3,
	endPos: Vector3,
	baseThickness: number,
	jitterAmplitude: number,
	phaseOffset: number,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
}

local _magneticArcPool: { MagneticArcEntry } = {}
local _magneticArcCursor = 0
local _magneticArcConn: RBXScriptConnection? = nil

local function _ensureMagneticArcEntry(index: number): MagneticArcEntry
	local existing = _magneticArcPool[index]
	if existing then
		return existing
	end

	local outerArc = Instance.new("Part")
	outerArc.Name = string.format("MagneticArcOuter_%d", index)
	outerArc.Shape = Enum.PartType.Cylinder
	outerArc.Material = Enum.Material.Neon
	outerArc.Color = Color3.fromRGB(130, 75, 255)
	outerArc.Anchored = true
	outerArc.CanCollide = false
	outerArc.CanQuery = false
	outerArc.CanTouch = false
	outerArc.CastShadow = false
	outerArc.Transparency = 1

	local innerArc = Instance.new("Part")
	innerArc.Name = string.format("MagneticArcInner_%d", index)
	innerArc.Shape = Enum.PartType.Cylinder
	innerArc.Material = Enum.Material.Neon
	innerArc.Color = Color3.fromRGB(170, 248, 255)
	innerArc.Anchored = true
	innerArc.CanCollide = false
	innerArc.CanQuery = false
	innerArc.CanTouch = false
	innerArc.CastShadow = false
	innerArc.Transparency = 1

	local arcLight = Instance.new("PointLight")
	arcLight.Name = "MagneticArcLight"
	arcLight.Color = Color3.fromRGB(80, 220, 255)
	arcLight.Brightness = 0
	arcLight.Range = 28
	arcLight.Parent = innerArc

	local entry: MagneticArcEntry = {
		outerArc = outerArc,
		innerArc = innerArc,
		arcLight = arcLight,
		active = false,
		startTime = 0,
		duration = MAGNETIC_ARC_SURGE_DURATION,
		startPos = Vector3.zero,
		endPos = Vector3.zero,
		baseThickness = 0.75,
		jitterAmplitude = 0.85,
		phaseOffset = index * 1.37,
		outerStartColor = Color3.fromRGB(130, 75, 255),
		outerEndColor = Color3.fromRGB(48, 225, 255),
		innerStartColor = Color3.fromRGB(185, 250, 255),
		innerEndColor = Color3.fromRGB(165, 115, 255),
	}
	_magneticArcPool[index] = entry
	return entry
end

local function _deactivateMagneticArcs(): ()
	if _magneticArcConn then
		_magneticArcConn:Disconnect()
		_magneticArcConn = nil
	end
	for _, entry in ipairs(_magneticArcPool) do
		entry.active = false
		entry.arcLight.Brightness = 0
		if entry.outerArc.Parent then
			entry.outerArc.Parent = nil
		end
		if entry.innerArc.Parent then
			entry.innerArc.Parent = nil
		end
	end
end

local function _startMagneticArcLoop(): ()
	if _magneticArcConn then
		return
	end

	_magneticArcConn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local anyActive = false

		for _, entry in ipairs(_magneticArcPool) do
			if entry.active then
				local elapsed = now - entry.startTime
				local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
				if alpha >= 1 then
					entry.active = false
					entry.arcLight.Brightness = 0
					if entry.outerArc.Parent then
						entry.outerArc.Parent = nil
					end
					if entry.innerArc.Parent then
						entry.innerArc.Parent = nil
					end
				else
					anyActive = true
					local eased = 1 - (1 - alpha) * (1 - alpha)
					local jitterWave = math.sin(now * 44 + entry.phaseOffset)
						* entry.jitterAmplitude
						* (1 - alpha)
					local jitterLift = math.cos(now * 38 + entry.phaseOffset * 1.7)
						* entry.jitterAmplitude
						* 0.65
						* (1 - alpha)
					local jitterVec = Vector3.new(jitterWave, jitterLift, -jitterWave * 0.75)

					local p0 = entry.startPos + jitterVec * 0.35
					local p1 = entry.endPos + jitterVec
					local delta = p1 - p0
					local length = math.max(0.5, delta.Magnitude)
					local mid = (p0 + p1) * 0.5
					local arcCFrame = CFrame.lookAt(mid, p1) * CFrame.Angles(0, math.rad(90), 0)

					local pulseScale = math.sin(alpha * math.pi)
					local outerDia = entry.baseThickness * (0.45 + 0.95 * pulseScale)
					local innerDia = outerDia * 0.42

					entry.outerArc.Size = Vector3.new(length, outerDia, outerDia)
					entry.outerArc.CFrame = arcCFrame
					entry.outerArc.Color = entry.outerStartColor:Lerp(entry.outerEndColor, eased)
					entry.outerArc.Transparency = 0.14 + 0.86 * (alpha * alpha)

					entry.innerArc.Size = Vector3.new(length, innerDia, innerDia)
					entry.innerArc.CFrame = arcCFrame
					entry.innerArc.Color = entry.innerStartColor:Lerp(entry.innerEndColor, eased)
					entry.innerArc.Transparency = 0.05 + 0.95 * alpha

					local flicker = 0.7 + 0.3 * math.abs(math.sin(now * 32 + entry.phaseOffset))
					entry.arcLight.Brightness = 6.5 * (1 - alpha) * flicker
					entry.arcLight.Range = 20 + 14 * (1 - alpha)
					entry.arcLight.Color = entry.outerArc.Color
				end
			end
		end

		if not anyActive then
			_deactivateMagneticArcs()
		end
	end)
end

local function _spawnMagneticArc(
	startPos: Vector3,
	endPos: Vector3,
	baseThickness: number,
	jitterAmplitude: number,
	duration: number
): ()
	if _isLowVfx() then
		return
	end

	_magneticArcCursor = (_magneticArcCursor % MAX_MAGNETIC_ARCS) + 1
	local entry = _ensureMagneticArcEntry(_magneticArcCursor)
	local folder = _ensureVfxFolder()

	entry.active = true
	entry.startTime = os.clock()
	entry.duration = math.max(0.15, duration)
	entry.startPos = startPos
	entry.endPos = endPos
	entry.baseThickness = baseThickness
	entry.jitterAmplitude = jitterAmplitude

	local delta = endPos - startPos
	local length = math.max(0.5, delta.Magnitude)
	local mid = (startPos + endPos) * 0.5
	local initCFrame = CFrame.lookAt(mid, endPos) * CFrame.Angles(0, math.rad(90), 0)

	entry.outerArc.Size = Vector3.new(length, baseThickness, baseThickness)
	entry.outerArc.CFrame = initCFrame
	entry.outerArc.Color = entry.outerStartColor
	entry.outerArc.Transparency = 0.14
	entry.outerArc.Parent = folder

	local innerDia = baseThickness * 0.42
	entry.innerArc.Size = Vector3.new(length, innerDia, innerDia)
	entry.innerArc.CFrame = initCFrame
	entry.innerArc.Color = entry.innerStartColor
	entry.innerArc.Transparency = 0.05
	entry.innerArc.Parent = folder

	entry.arcLight.Color = entry.outerStartColor
	entry.arcLight.Brightness = 6.5
	entry.arcLight.Range = 30

	_startMagneticArcLoop()
end

local function _resolveMagneticCoilOrigin(index: number, fallbackOrigin: Vector3): Vector3
	local coil = Workspace:FindFirstChild("PitMagneticArcCoil_" .. tostring(index))
	if coil then
		if coil:IsA("BasePart") then
			return coil.Position + Vector3.new(0, 5.5, 0)
		elseif coil:IsA("Model") then
			return coil:GetPivot().Position + Vector3.new(0, 5.5, 0)
		end
	end
	local angle = (index - 1) * (math.pi * 0.5) + math.pi * 0.25
	return fallbackOrigin + Vector3.new(math.cos(angle) * 38, 4.5, math.sin(angle) * 38)
end

local function _triggerMagneticSurgeVfx(stage: "Charging" | "Surge"): ()
	local audioEngine = _getAudioEngine()
	if audioEngine and audioEngine.playMagneticSurge then
		audioEngine.playMagneticSurge(stage)
	end

	if not _isLowVfx() then
		local titanOrigin = _resolveActiveTitanOrigin()
		if stage == "Charging" then
			local targetPos = titanOrigin + Vector3.new(0, 10.5, 0)
			for i = 1, 4 do
				local coilPos = _resolveMagneticCoilOrigin(i, titanOrigin)
				_spawnMagneticArc(coilPos, targetPos, 0.55, 0.65, MAGNETIC_ARC_CHARGING_DURATION)
			end
		else
			local apexPos = titanOrigin + Vector3.new(0, 13.5, 0)
			for i = 1, 4 do
				local coilPos = _resolveMagneticCoilOrigin(i, titanOrigin)
				_spawnMagneticArc(coilPos, apexPos, 1.05, 1.35, MAGNETIC_ARC_SURGE_DURATION)
			end
			for i = 1, 4 do
				local angle = (i - 1) * (math.pi * 0.5)
				local skyPos = titanOrigin
					+ Vector3.new(math.cos(angle) * 28, 32, math.sin(angle) * 28)
				_spawnMagneticArc(apexPos, skyPos, 0.90, 1.65, MAGNETIC_ARC_SURGE_DURATION)
			end
		end
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		if stage == "Charging" then
			FeedbackController.shake(0.32, 0.16)
			return
		end

		FeedbackController.shake(0.68, 0.28)
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			camera.FieldOfView = MAGNETIC_ARC_HITSTOP_FOV
			task.delay(MAGNETIC_ARC_HITSTOP_DURATION, function()
				if token ~= _fovPulseToken then
					return
				end
				local currentCam = Workspace.CurrentCamera
				if not currentCam then
					return
				end
				local kickTween = TweenService:Create(
					currentCam,
					TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = MAGNETIC_ARC_KICK_FOV }
				)
				_activeFovTween = kickTween
				kickTween:Play()
				kickTween.Completed:Connect(function()
					if token ~= _fovPulseToken then
						return
					end
					local restoreCam = Workspace.CurrentCamera
					if not restoreCam then
						return
					end
					local restoreTween = TweenService:Create(
						restoreCam,
						TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ FieldOfView = DEFAULT_FOV }
					)
					_activeFovTween = restoreTween
					restoreTween:Play()
				end)
			end)
		end
	end
end

local function _handleMagneticSurgeAttributeChanged(): ()
	local rawState = Workspace:GetAttribute("MagneticSurgeState")
	local stateStr = if type(rawState) == "string" then rawState else ""
	if stateStr ~= "Charging" and stateStr ~= "Surge" then
		_lastMagneticSurgeState = stateStr
		return
	end
	if stateStr == _lastMagneticSurgeState then
		return
	end
	_lastMagneticSurgeState = stateStr
	_triggerMagneticSurgeVfx(stateStr)
end

type EndgameAttackRingEntry = {
	outerRing: Part,
	innerRing: Part,
	ringLight: PointLight,
	active: boolean,
	startTime: number,
	duration: number,
	origin: Vector3,
	startDiameter: number,
	endDiameter: number,
	riseHeight: number,
	pulseSpeed: number,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
}

local _endgameAttackRingPool: { EndgameAttackRingEntry } = {}
local _endgameAttackRingCursor = 0
local _endgameAttackRingConn: RBXScriptConnection? = nil

local function _ensureEndgameAttackRingEntry(index: number): EndgameAttackRingEntry
	local existing = _endgameAttackRingPool[index]
	if existing then
		return existing
	end

	local outerRing = Instance.new("Part")
	outerRing.Name = string.format("EndgameAttackOuterRing_%d", index)
	outerRing.Shape = Enum.PartType.Cylinder
	outerRing.Material = Enum.Material.Neon
	outerRing.Color = Color3.fromRGB(220, 60, 255)
	outerRing.Anchored = true
	outerRing.CanCollide = false
	outerRing.CanQuery = false
	outerRing.CanTouch = false
	outerRing.CastShadow = false
	outerRing.Transparency = 1

	local innerRing = Instance.new("Part")
	innerRing.Name = string.format("EndgameAttackInnerRing_%d", index)
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(255, 170, 255)
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CanTouch = false
	innerRing.CastShadow = false
	innerRing.Transparency = 1

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "EndgameAttackRingLight"
	ringLight.Color = Color3.fromRGB(220, 60, 255)
	ringLight.Brightness = 0
	ringLight.Range = 36
	ringLight.Parent = outerRing

	local entry: EndgameAttackRingEntry = {
		outerRing = outerRing,
		innerRing = innerRing,
		ringLight = ringLight,
		active = false,
		startTime = 0,
		duration = ENDGAME_COUNTER_RING_DURATION,
		origin = Vector3.zero,
		startDiameter = 48,
		endDiameter = 6,
		riseHeight = 0,
		pulseSpeed = 16,
		outerStartColor = Color3.fromRGB(220, 60, 255),
		outerEndColor = Color3.fromRGB(115, 35, 255),
		innerStartColor = Color3.fromRGB(255, 170, 255),
		innerEndColor = Color3.fromRGB(185, 95, 255),
	}
	_endgameAttackRingPool[index] = entry
	return entry
end

local function _deactivateEndgameAttackRings(): ()
	if _endgameAttackRingConn then
		_endgameAttackRingConn:Disconnect()
		_endgameAttackRingConn = nil
	end
	for _, entry in ipairs(_endgameAttackRingPool) do
		entry.active = false
		entry.ringLight.Brightness = 0
		if entry.outerRing.Parent then
			entry.outerRing.Parent = nil
		end
		if entry.innerRing.Parent then
			entry.innerRing.Parent = nil
		end
	end
end

local function _startEndgameAttackRingLoop(): ()
	if _endgameAttackRingConn then
		return
	end

	_endgameAttackRingConn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local anyActive = false

		for _, entry in ipairs(_endgameAttackRingPool) do
			if entry.active then
				local elapsed = now - entry.startTime
				local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
				if alpha >= 1 then
					entry.active = false
					entry.ringLight.Brightness = 0
					if entry.outerRing.Parent then
						entry.outerRing.Parent = nil
					end
					if entry.innerRing.Parent then
						entry.innerRing.Parent = nil
					end
				else
					anyActive = true
					local isCollapsing = entry.startDiameter > entry.endDiameter
					local eased = if isCollapsing
						then alpha * alpha
						else 1 - (1 - alpha) * (1 - alpha)
					local outerDia = math.max(
						1.5,
						entry.startDiameter + (entry.endDiameter - entry.startDiameter) * eased
					)
					local innerDia = math.max(0.8, outerDia * 0.72)
					local thickness = math.max(0.16, 0.56 * (1 - alpha * 0.45))
					local ringCFrame = CFrame.new(
						entry.origin + Vector3.new(0, alpha * entry.riseHeight, 0)
					) * CFrame.Angles(0, 0, math.rad(90))
					local pulse = 0.5 + 0.5 * math.sin(elapsed * entry.pulseSpeed)

					entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
					entry.outerRing.CFrame = ringCFrame
					entry.outerRing.Color = entry.outerStartColor:Lerp(entry.outerEndColor, eased)
					entry.outerRing.Transparency = math.clamp(
						0.10 + 0.78 * (alpha * alpha) + pulse * 0.12 * (1 - alpha),
						0.05,
						1
					)

					entry.innerRing.Size = Vector3.new(thickness * 0.82, innerDia, innerDia)
					entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.24, 0)
					entry.innerRing.Color = entry.innerStartColor:Lerp(entry.innerEndColor, eased)
					entry.innerRing.Transparency = math.clamp(0.18 + 0.82 * alpha, 0.08, 1)

					entry.ringLight.Brightness = 7.5 * (1 - alpha * 0.85)
					entry.ringLight.Range = 20 + 26 * (1 - alpha)
					entry.ringLight.Color = entry.outerRing.Color
				end
			end
		end

		if not anyActive then
			_deactivateEndgameAttackRings()
		end
	end)
end

local function _spawnEndgameAttackRing(
	position: Vector3,
	outerStartColor: Color3,
	outerEndColor: Color3,
	innerStartColor: Color3,
	innerEndColor: Color3,
	startDiameter: number,
	endDiameter: number,
	riseHeight: number,
	duration: number,
	pulseSpeed: number
): ()
	if _isLowVfx() then
		return
	end

	_endgameAttackRingCursor = (_endgameAttackRingCursor % MAX_ENDGAME_ATTACK_RINGS) + 1
	local entry = _ensureEndgameAttackRingEntry(_endgameAttackRingCursor)
	local folder = _ensureVfxFolder()

	entry.active = true
	entry.startTime = os.clock()
	entry.duration = math.max(0.15, duration)
	entry.origin = position
	entry.startDiameter = startDiameter
	entry.endDiameter = endDiameter
	entry.riseHeight = riseHeight
	entry.pulseSpeed = pulseSpeed
	entry.outerStartColor = outerStartColor
	entry.outerEndColor = outerEndColor
	entry.innerStartColor = innerStartColor
	entry.innerEndColor = innerEndColor

	local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	entry.outerRing.Size = Vector3.new(0.56, startDiameter, startDiameter)
	entry.outerRing.CFrame = initCFrame
	entry.outerRing.Color = outerStartColor
	entry.outerRing.Transparency = 0.12
	entry.outerRing.Parent = folder

	local innerInitDia = math.max(0.8, startDiameter * 0.72)
	entry.innerRing.Size = Vector3.new(0.46, innerInitDia, innerInitDia)
	entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.24, 0)
	entry.innerRing.Color = innerStartColor
	entry.innerRing.Transparency = 0.20
	entry.innerRing.Parent = folder

	entry.ringLight.Color = outerStartColor
	entry.ringLight.Brightness = 7.5
	entry.ringLight.Range = 46

	_startEndgameAttackRingLoop()
end

_spawnVoidPullTelegraph = function(payload: Remotes.BossAttackTelegraphPayload): ()
	if _isLowVfx() then
		_spawnRingTelegraph(payload)
		return
	end

	local center = (payload.targetPos or payload.origin) + Vector3.new(0, 0.35, 0)
	local duration = math.max(0.35, payload.duration)
	local outerDiameter = math.max(18, payload.radius * 2)
	local accent = payload.accentColor or Color3.fromRGB(220, 60, 255)
	local voidMagenta = Color3.fromRGB(235, 55, 255):Lerp(accent, 0.35)
	local voidViolet = Color3.fromRGB(110, 35, 255)
	local voidCore = Color3.fromRGB(255, 190, 255)

	-- Primary inward-collapsing void vortex rings
	_spawnEndgameAttackRing(
		center,
		voidMagenta,
		voidViolet,
		voidCore,
		voidMagenta,
		outerDiameter,
		4.5,
		0.4,
		duration,
		20
	)
	_spawnEndgameAttackRing(
		center + Vector3.new(0, 2.8, 0),
		voidViolet,
		voidMagenta,
		voidMagenta,
		voidCore,
		outerDiameter * 0.82,
		3.2,
		-1.8,
		duration * 0.82,
		24
	)

	task.delay(duration * 0.34, function()
		if not _initialized or _isLowVfx() then
			return
		end
		_spawnEndgameAttackRing(
			center + Vector3.new(0, 1.2, 0),
			voidCore,
			voidViolet,
			voidMagenta,
			voidViolet,
			outerDiameter * 0.92,
			3.0,
			-0.6,
			math.max(0.25, duration * 0.62),
			26
		)
	end)

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(0.30, 0.22)
	end
end

_spawnSolarFlareSweepTelegraph = function(payload: Remotes.BossAttackTelegraphPayload): ()
	if _isLowVfx() then
		_spawnRingTelegraph(payload)
		return
	end

	local origin = (payload.origin or payload.targetPos or _resolveActiveTitanOrigin())
		+ Vector3.new(0, 0.45, 0)
	local duration = math.max(0.35, payload.duration)
	local targetDiameter = math.max(24, payload.radius * 2)
	local accent = payload.accentColor or Color3.fromRGB(255, 185, 45)
	local solarGold = Color3.fromRGB(255, 225, 95):Lerp(accent, 0.25)
	local solarAmber = Color3.fromRGB(255, 120, 20)
	local solarCore = Color3.fromRGB(255, 248, 195)

	-- Expanding golden-amber solar thermal wave rings
	_spawnEndgameAttackRing(
		origin,
		solarGold,
		solarAmber,
		solarCore,
		solarGold,
		6.0,
		targetDiameter,
		1.4,
		duration,
		16
	)
	_spawnEndgameAttackRing(
		origin + Vector3.new(0, 2.2, 0),
		solarCore,
		solarGold,
		solarGold,
		solarAmber,
		4.5,
		targetDiameter * 0.88,
		3.2,
		duration * 0.88,
		18
	)

	task.delay(duration * 0.28, function()
		if not _initialized or _isLowVfx() then
			return
		end
		_spawnEndgameAttackRing(
			origin + Vector3.new(0, 0.8, 0),
			solarAmber,
			Color3.fromRGB(255, 75, 15),
			solarGold,
			solarAmber,
			8.0,
			targetDiameter * 1.06,
			1.0,
			math.max(0.25, duration * 0.68),
			14
		)
	end)

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(0.38, 0.24)
	end
end

local function _triggerEndgameCounterShockwaveVfx(): ()
	if not _isLowVfx() then
		local origin = _resolveActiveTitanOrigin()
		local cyanBright = Color3.fromRGB(70, 245, 255)
		local cyanDeep = Color3.fromRGB(30, 175, 255)
		local goldBright = Color3.fromRGB(255, 225, 95)
		local goldWarm = Color3.fromRGB(255, 175, 40)

		_spawnEndgameAttackRing(
			origin + Vector3.new(0, 1.0, 0),
			cyanBright,
			goldBright,
			goldBright,
			cyanDeep,
			7.0,
			64.0,
			2.6,
			ENDGAME_COUNTER_RING_DURATION,
			22
		)
		_spawnEndgameAttackRing(
			origin + Vector3.new(0, 5.0, 0),
			goldBright,
			cyanBright,
			Color3.fromRGB(235, 252, 255),
			goldWarm,
			5.0,
			48.0,
			7.5,
			ENDGAME_COUNTER_RING_DURATION + 0.14,
			26
		)
	end

	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		FeedbackController.shake(0.58, 0.24)
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken
			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end
			camera.FieldOfView = ENDGAME_COUNTER_HITSTOP_FOV
			task.delay(ENDGAME_COUNTER_HITSTOP_DURATION, function()
				if token ~= _fovPulseToken then
					return
				end
				local currentCam = Workspace.CurrentCamera
				if not currentCam then
					return
				end
				local kickTween = TweenService:Create(
					currentCam,
					TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = ENDGAME_COUNTER_KICK_FOV }
				)
				_activeFovTween = kickTween
				kickTween:Play()
				kickTween.Completed:Connect(function()
					if token ~= _fovPulseToken then
						return
					end
					local restoreCam = Workspace.CurrentCamera
					if not restoreCam then
						return
					end
					local restoreTween = TweenService:Create(
						restoreCam,
						TweenInfo.new(0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ FieldOfView = DEFAULT_FOV }
					)
					_activeFovTween = restoreTween
					restoreTween:Play()
				end)
			end)
		end
	end
end

local function _handleEndgameAttackCounterAttributeChanged(): ()
	local rawUntil = Workspace:GetAttribute("EndgameAttackCounterUntil")
	if type(rawUntil) ~= "number" or rawUntil <= os.clock() then
		if type(rawUntil) ~= "number" or rawUntil <= 0 then
			_lastEndgameAttackCounterUntil = 0
		end
		return
	end
	if rawUntil <= _lastEndgameAttackCounterUntil then
		return
	end
	_lastEndgameAttackCounterUntil = rawUntil
	_triggerEndgameCounterShockwaveVfx()
end
(function(): ()
	local MAX_BOSS_RUSH_RINGS = 8
	local BOSS_RUSH_RING_DURATION = 0.76
	local BOSS_RUSH_VICTORY_RING_DURATION = 0.92
	local BOSS_RUSH_HITSTOP_DURATION = 0.038
	local BOSS_RUSH_HITSTOP_FOV = 66.5
	local BOSS_RUSH_KICK_FOV = 76.5

	type BossRushPulseEntry = {
		outerRing: Part,
		innerRing: Part,
		ringLight: PointLight,
		active: boolean,
		startTime: number,
		duration: number,
		origin: Vector3,
		startDiameter: number,
		endDiameter: number,
		riseHeight: number,
		pulseSpeed: number,
		outerStartColor: Color3,
		outerEndColor: Color3,
		innerStartColor: Color3,
		innerEndColor: Color3,
	}

	local bossRushStateAttrConn: RBXScriptConnection? = nil
	local bossRushStageAttrConn: RBXScriptConnection? = nil
	local lastBossRushState = ""
	local lastBossRushStage = 0
	local bossRushPulsePool: { BossRushPulseEntry } = {}
	local bossRushPulseCursor = 0
	local bossRushPulseConn: RBXScriptConnection? = nil

	local function ensureBossRushPulseEntry(index: number): BossRushPulseEntry
		local existing = bossRushPulsePool[index]
		if existing then
			return existing
		end

		local outerRing = Instance.new("Part")
		outerRing.Name = string.format("BossRushPulseOuterRing_%d", index)
		outerRing.Shape = Enum.PartType.Cylinder
		outerRing.Material = Enum.Material.Neon
		outerRing.Color = Color3.fromRGB(255, 215, 75)
		outerRing.Anchored = true
		outerRing.CanCollide = false
		outerRing.CanQuery = false
		outerRing.CanTouch = false
		outerRing.CastShadow = false
		outerRing.Transparency = 1

		local innerRing = Instance.new("Part")
		innerRing.Name = string.format("BossRushPulseInnerRing_%d", index)
		innerRing.Shape = Enum.PartType.Cylinder
		innerRing.Material = Enum.Material.Neon
		innerRing.Color = Color3.fromRGB(255, 245, 185)
		innerRing.Anchored = true
		innerRing.CanCollide = false
		innerRing.CanQuery = false
		innerRing.CanTouch = false
		innerRing.CastShadow = false
		innerRing.Transparency = 1

		local ringLight = Instance.new("PointLight")
		ringLight.Name = "BossRushPulseLight"
		ringLight.Color = Color3.fromRGB(255, 215, 75)
		ringLight.Brightness = 0
		ringLight.Range = 40
		ringLight.Parent = outerRing

		local entry: BossRushPulseEntry = {
			outerRing = outerRing,
			innerRing = innerRing,
			ringLight = ringLight,
			active = false,
			startTime = 0,
			duration = BOSS_RUSH_RING_DURATION,
			origin = Vector3.zero,
			startDiameter = 8,
			endDiameter = 68,
			riseHeight = 2.0,
			pulseSpeed = 18,
			outerStartColor = Color3.fromRGB(255, 215, 75),
			outerEndColor = Color3.fromRGB(255, 155, 25),
			innerStartColor = Color3.fromRGB(255, 245, 185),
			innerEndColor = Color3.fromRGB(255, 200, 60),
		}
		bossRushPulsePool[index] = entry
		return entry
	end

	local function deactivateBossRushPulses(): ()
		if bossRushPulseConn then
			bossRushPulseConn:Disconnect()
			bossRushPulseConn = nil
		end
		for _, entry in ipairs(bossRushPulsePool) do
			entry.active = false
			entry.ringLight.Brightness = 0
			if entry.outerRing.Parent then
				entry.outerRing.Parent = nil
			end
			if entry.innerRing.Parent then
				entry.innerRing.Parent = nil
			end
		end
	end

	local function startBossRushPulseLoop(): ()
		if bossRushPulseConn then
			return
		end

		bossRushPulseConn = RunService.Heartbeat:Connect(function()
			local now = os.clock()
			local anyActive = false

			for _, entry in ipairs(bossRushPulsePool) do
				if entry.active then
					local elapsed = now - entry.startTime
					local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
					if alpha >= 1 then
						entry.active = false
						entry.ringLight.Brightness = 0
						if entry.outerRing.Parent then
							entry.outerRing.Parent = nil
						end
						if entry.innerRing.Parent then
							entry.innerRing.Parent = nil
						end
					else
						anyActive = true
						local eased = 1 - (1 - alpha) * (1 - alpha)
						local outerDia = math.max(
							1.5,
							entry.startDiameter + (entry.endDiameter - entry.startDiameter) * eased
						)
						local innerDia = math.max(0.8, outerDia * 0.72)
						local thickness = math.max(0.16, 0.58 * (1 - alpha * 0.48))
						local ringCFrame = CFrame.new(
							entry.origin + Vector3.new(0, alpha * entry.riseHeight, 0)
						) * CFrame.Angles(0, 0, math.rad(90))
						local pulse = 0.5 + 0.5 * math.sin(elapsed * entry.pulseSpeed)

						entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
						entry.outerRing.CFrame = ringCFrame
						entry.outerRing.Color =
							entry.outerStartColor:Lerp(entry.outerEndColor, eased)
						entry.outerRing.Transparency = math.clamp(
							0.08 + 0.80 * (alpha * alpha) + pulse * 0.12 * (1 - alpha),
							0.04,
							1
						)

						entry.innerRing.Size = Vector3.new(thickness * 0.82, innerDia, innerDia)
						entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.24, 0)
						entry.innerRing.Color =
							entry.innerStartColor:Lerp(entry.innerEndColor, eased)
						entry.innerRing.Transparency = math.clamp(0.16 + 0.84 * alpha, 0.08, 1)

						entry.ringLight.Brightness = 8.0 * (1 - alpha * 0.85)
						entry.ringLight.Range = 22 + 28 * (1 - alpha)
						entry.ringLight.Color = entry.outerRing.Color
					end
				end
			end

			if not anyActive then
				deactivateBossRushPulses()
			end
		end)
	end

	local function spawnBossRushPulseRing(
		position: Vector3,
		outerStartColor: Color3,
		outerEndColor: Color3,
		innerStartColor: Color3,
		innerEndColor: Color3,
		startDiameter: number,
		endDiameter: number,
		riseHeight: number,
		duration: number,
		pulseSpeed: number
	): ()
		if _isLowVfx() then
			return
		end

		bossRushPulseCursor = (bossRushPulseCursor % MAX_BOSS_RUSH_RINGS) + 1
		local entry = ensureBossRushPulseEntry(bossRushPulseCursor)
		local folder = _ensureVfxFolder()

		entry.active = true
		entry.startTime = os.clock()
		entry.duration = math.max(0.15, duration)
		entry.origin = position
		entry.startDiameter = startDiameter
		entry.endDiameter = endDiameter
		entry.riseHeight = riseHeight
		entry.pulseSpeed = pulseSpeed
		entry.outerStartColor = outerStartColor
		entry.outerEndColor = outerEndColor
		entry.innerStartColor = innerStartColor
		entry.innerEndColor = innerEndColor

		local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
		entry.outerRing.Size = Vector3.new(0.58, startDiameter, startDiameter)
		entry.outerRing.CFrame = initCFrame
		entry.outerRing.Color = outerStartColor
		entry.outerRing.Transparency = 0.10
		entry.outerRing.Parent = folder

		local innerInitDia = math.max(0.8, startDiameter * 0.72)
		entry.innerRing.Size = Vector3.new(0.48, innerInitDia, innerInitDia)
		entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.24, 0)
		entry.innerRing.Color = innerStartColor
		entry.innerRing.Transparency = 0.18
		entry.innerRing.Parent = folder

		entry.ringLight.Color = outerStartColor
		entry.ringLight.Brightness = 8.0
		entry.ringLight.Range = 50

		startBossRushPulseLoop()
	end

	local function pulseBossRushCamera(
		shakeIntensity: number,
		shakeDuration: number,
		kickFov: number
	): ()
		if _localPlayer:GetAttribute("DisableCameraShake") == true then
			return
		end
		FeedbackController.shake(shakeIntensity, shakeDuration)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		_fovPulseToken += 1
		local token = _fovPulseToken
		if _activeFovTween then
			_activeFovTween:Cancel()
			_activeFovTween = nil
		end
		camera.FieldOfView = BOSS_RUSH_HITSTOP_FOV
		task.delay(BOSS_RUSH_HITSTOP_DURATION, function()
			if token ~= _fovPulseToken then
				return
			end
			local currentCam = Workspace.CurrentCamera
			if not currentCam then
				return
			end
			local kickTween = TweenService:Create(
				currentCam,
				TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ FieldOfView = kickFov }
			)
			_activeFovTween = kickTween
			kickTween:Play()
			kickTween.Completed:Connect(function()
				if token ~= _fovPulseToken then
					return
				end
				local restoreCam = Workspace.CurrentCamera
				if not restoreCam then
					return
				end
				local restoreTween = TweenService:Create(
					restoreCam,
					TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ FieldOfView = DEFAULT_FOV }
				)
				_activeFovTween = restoreTween
				restoreTween:Play()
			end)
		end)
	end

	local function triggerBossRushStageVfx(stage: number): ()
		local clampedStage = math.clamp(math.floor(stage), 1, 3)

		if not _isLowVfx() then
			local origin = _resolveActiveTitanOrigin()
			if clampedStage == 1 then
				-- Stage 1: Gold arena shockwave rings
				local goldBright = Color3.fromRGB(255, 220, 80)
				local goldAmber = Color3.fromRGB(255, 155, 25)
				local goldCore = Color3.fromRGB(255, 248, 195)
				spawnBossRushPulseRing(
					origin + Vector3.new(0, 1.0, 0),
					goldBright,
					goldAmber,
					goldCore,
					goldBright,
					8.0,
					64.0,
					2.4,
					BOSS_RUSH_RING_DURATION,
					18
				)
				spawnBossRushPulseRing(
					origin + Vector3.new(0, 4.5, 0),
					goldCore,
					goldBright,
					goldBright,
					goldAmber,
					5.5,
					48.0,
					6.0,
					BOSS_RUSH_RING_DURATION + 0.12,
					22
				)
			elseif clampedStage == 2 then
				-- Stage 2: Escalating Magenta arena shockwave rings
				local magentaBright = Color3.fromRGB(255, 65, 225)
				local magentaDeep = Color3.fromRGB(165, 30, 255)
				local magentaCore = Color3.fromRGB(255, 200, 255)
				spawnBossRushPulseRing(
					origin + Vector3.new(0, 1.0, 0),
					magentaBright,
					magentaDeep,
					magentaCore,
					magentaBright,
					9.0,
					74.0,
					2.8,
					BOSS_RUSH_RING_DURATION + 0.06,
					22
				)
				spawnBossRushPulseRing(
					origin + Vector3.new(0, 5.2, 0),
					magentaCore,
					magentaBright,
					magentaBright,
					magentaDeep,
					6.0,
					56.0,
					7.5,
					BOSS_RUSH_RING_DURATION + 0.18,
					26
				)
				task.delay(0.14, function()
					if not _initialized or _isLowVfx() then
						return
					end
					spawnBossRushPulseRing(
						origin + Vector3.new(0, 2.2, 0),
						magentaDeep,
						magentaBright,
						magentaCore,
						magentaDeep,
						7.0,
						68.0,
						4.5,
						BOSS_RUSH_RING_DURATION,
						24
					)
				end)
			else
				-- Stage 3: Apex Gold-Cyan dual-spectrum arena shockwave rings
				local goldBright = Color3.fromRGB(255, 225, 85)
				local cyanBright = Color3.fromRGB(60, 245, 255)
				local cyanCore = Color3.fromRGB(220, 255, 255)
				local goldWarm = Color3.fromRGB(255, 170, 30)
				spawnBossRushPulseRing(
					origin + Vector3.new(0, 1.0, 0),
					goldBright,
					cyanBright,
					cyanCore,
					goldBright,
					10.0,
					84.0,
					3.2,
					BOSS_RUSH_RING_DURATION + 0.12,
					24
				)
				spawnBossRushPulseRing(
					origin + Vector3.new(0, 5.5, 0),
					cyanBright,
					goldBright,
					goldBright,
					cyanBright,
					7.0,
					64.0,
					9.0,
					BOSS_RUSH_RING_DURATION + 0.22,
					28
				)
				task.delay(0.14, function()
					if not _initialized or _isLowVfx() then
						return
					end
					spawnBossRushPulseRing(
						origin + Vector3.new(0, 2.5, 0),
						cyanCore,
						goldWarm,
						goldBright,
						cyanBright,
						8.0,
						78.0,
						5.5,
						BOSS_RUSH_RING_DURATION + 0.10,
						26
					)
				end)
			end
		end

		local shakeIntensity = if clampedStage >= 3
			then 0.68
			elseif clampedStage == 2 then 0.56
			else 0.44
		local kickFov = if clampedStage >= 3
			then BOSS_RUSH_KICK_FOV + 1.0
			elseif clampedStage == 2 then BOSS_RUSH_KICK_FOV
			else BOSS_RUSH_KICK_FOV - 1.0
		pulseBossRushCamera(shakeIntensity, 0.24, kickFov)
	end

	local function triggerBossRushVictoryVfx(): ()
		if not _isLowVfx() then
			local origin = _resolveActiveTitanOrigin()
			local cyanBright = Color3.fromRGB(65, 245, 255)
			local cyanCore = Color3.fromRGB(225, 255, 255)
			local goldBright = Color3.fromRGB(255, 225, 85)
			local goldWarm = Color3.fromRGB(255, 175, 35)

			-- Celebratory dual Cyan-Gold prestige victory rings
			spawnBossRushPulseRing(
				origin + Vector3.new(0, 1.2, 0),
				cyanBright,
				goldBright,
				goldBright,
				cyanBright,
				8.0,
				88.0,
				4.0,
				BOSS_RUSH_VICTORY_RING_DURATION,
				20
			)
			spawnBossRushPulseRing(
				origin + Vector3.new(0, 5.0, 0),
				goldBright,
				cyanBright,
				cyanCore,
				goldWarm,
				6.0,
				70.0,
				11.0,
				BOSS_RUSH_VICTORY_RING_DURATION + 0.14,
				24
			)
			task.delay(0.18, function()
				if not _initialized or _isLowVfx() then
					return
				end
				spawnBossRushPulseRing(
					origin + Vector3.new(0, 2.6, 0),
					cyanCore,
					goldBright,
					goldBright,
					cyanBright,
					10.0,
					96.0,
					7.0,
					BOSS_RUSH_VICTORY_RING_DURATION + 0.08,
					22
				)
			end)
		end

		pulseBossRushCamera(0.46, 0.26, BOSS_RUSH_KICK_FOV)
	end

	local function handleBossRushAttributeChanged(): ()
		local rawState = Workspace:GetAttribute("BossRushState")
		local state = if type(rawState) == "string" then rawState else ""
		local rawStage = Workspace:GetAttribute("BossRushStage")
		local stage = if type(rawStage) == "number"
			then math.clamp(math.floor(rawStage), 1, 3)
			else 1

		if state == "Active" then
			if lastBossRushState ~= "Active" then
				lastBossRushState = "Active"
				lastBossRushStage = stage
				triggerBossRushStageVfx(stage)
			elseif stage > lastBossRushStage then
				lastBossRushStage = stage
				triggerBossRushStageVfx(stage)
			end
		elseif state == "Victory" then
			if lastBossRushState ~= "Victory" then
				lastBossRushState = "Victory"
				triggerBossRushVictoryVfx()
			end
		else
			lastBossRushState = state
			lastBossRushStage = if type(rawStage) == "number" then math.floor(rawStage) else 0
		end
	end

	(CombatVfxController :: any)._bossRushInit = function(): ()
		if not bossRushStateAttrConn then
			bossRushStateAttrConn = Workspace:GetAttributeChangedSignal("BossRushState")
				:Connect(handleBossRushAttributeChanged)
		end
		if not bossRushStageAttrConn then
			bossRushStageAttrConn = Workspace:GetAttributeChangedSignal("BossRushStage")
				:Connect(handleBossRushAttributeChanged)
		end
	end

	(CombatVfxController :: any)._bossRushReset = function(): ()
		if Workspace:GetAttribute("BossRushState") ~= "Active" then
			lastBossRushState = ""
			lastBossRushStage = 0
		end
		deactivateBossRushPulses()
	end

	(CombatVfxController :: any)._bossRushDestroy = function(): ()
		if bossRushStateAttrConn then
			bossRushStateAttrConn:Disconnect()
			bossRushStateAttrConn = nil
		end
		if bossRushStageAttrConn then
			bossRushStageAttrConn:Disconnect()
			bossRushStageAttrConn = nil
		end
		lastBossRushState = ""
		lastBossRushStage = 0
		deactivateBossRushPulses()
		for i, entry in ipairs(bossRushPulsePool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			bossRushPulsePool[i] = nil :: any
		end
		bossRushPulseCursor = 0
	end
end)();
(function(): ()
	local MAX_FINISHER_CHAIN_RINGS = 8
	local FINISHER_CHAIN_RING_DURATION = 0.62

	type FinisherChainRingEntry = {
		outerRing: Part,
		innerRing: Part,
		ringLight: PointLight,
		active: boolean,
		startTime: number,
		duration: number,
		origin: Vector3,
		startDiameter: number,
		endDiameter: number,
		riseHeight: number,
		pulseSpeed: number,
		outerStartColor: Color3,
		outerEndColor: Color3,
		innerStartColor: Color3,
		innerEndColor: Color3,
	}

	local finisherChainAttrConn: RBXScriptConnection? = nil
	local lastFinisherChainCount = 0
	local finisherChainPool: { FinisherChainRingEntry } = {}
	local finisherChainCursor = 0
	local finisherChainConn: RBXScriptConnection? = nil

	local function ensureFinisherChainEntry(index: number): FinisherChainRingEntry
		local existing = finisherChainPool[index]
		if existing then
			return existing
		end

		local outerRing = Instance.new("Part")
		outerRing.Name = string.format("FinisherChainRingOuter_%d", index)
		outerRing.Shape = Enum.PartType.Cylinder
		outerRing.Material = Enum.Material.Neon
		outerRing.Color = Color3.fromRGB(255, 195, 70)
		outerRing.Anchored = true
		outerRing.CanCollide = false
		outerRing.CanQuery = false
		outerRing.CanTouch = false
		outerRing.CastShadow = false
		outerRing.Transparency = 1

		local innerRing = Instance.new("Part")
		innerRing.Name = string.format("FinisherChainRingInner_%d", index)
		innerRing.Shape = Enum.PartType.Cylinder
		innerRing.Material = Enum.Material.Neon
		innerRing.Color = Color3.fromRGB(255, 235, 165)
		innerRing.Anchored = true
		innerRing.CanCollide = false
		innerRing.CanQuery = false
		innerRing.CanTouch = false
		innerRing.CastShadow = false
		innerRing.Transparency = 1

		local ringLight = Instance.new("PointLight")
		ringLight.Name = "FinisherChainRingLight"
		ringLight.Color = Color3.fromRGB(255, 195, 70)
		ringLight.Brightness = 0
		ringLight.Range = 36
		ringLight.Parent = outerRing

		local entry: FinisherChainRingEntry = {
			outerRing = outerRing,
			innerRing = innerRing,
			ringLight = ringLight,
			active = false,
			startTime = 0,
			duration = FINISHER_CHAIN_RING_DURATION,
			origin = Vector3.zero,
			startDiameter = 8,
			endDiameter = 54,
			riseHeight = 2.0,
			pulseSpeed = 18,
			outerStartColor = Color3.fromRGB(255, 195, 70),
			outerEndColor = Color3.fromRGB(245, 125, 20),
			innerStartColor = Color3.fromRGB(255, 235, 165),
			innerEndColor = Color3.fromRGB(255, 175, 45),
		}
		finisherChainPool[index] = entry
		return entry
	end

	local function deactivateFinisherChainRings(): ()
		if finisherChainConn then
			finisherChainConn:Disconnect()
			finisherChainConn = nil
		end
		for _, entry in ipairs(finisherChainPool) do
			entry.active = false
			entry.ringLight.Brightness = 0
			if entry.outerRing.Parent then
				entry.outerRing.Parent = nil
			end
			if entry.innerRing.Parent then
				entry.innerRing.Parent = nil
			end
		end
	end

	local function startFinisherChainLoop(): ()
		if finisherChainConn then
			return
		end

		finisherChainConn = RunService.Heartbeat:Connect(function()
			local now = os.clock()
			local anyActive = false

			for _, entry in ipairs(finisherChainPool) do
				if entry.active then
					local elapsed = now - entry.startTime
					local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
					if alpha >= 1 then
						entry.active = false
						entry.ringLight.Brightness = 0
						if entry.outerRing.Parent then
							entry.outerRing.Parent = nil
						end
						if entry.innerRing.Parent then
							entry.innerRing.Parent = nil
						end
					else
						anyActive = true
						local eased = 1 - (1 - alpha) * (1 - alpha)
						local outerDia = math.max(
							1.5,
							entry.startDiameter + (entry.endDiameter - entry.startDiameter) * eased
						)
						local innerDia = math.max(0.8, outerDia * 0.72)
						local thickness = math.max(0.16, 0.54 * (1 - alpha * 0.45))
						local ringCFrame = CFrame.new(
							entry.origin + Vector3.new(0, alpha * entry.riseHeight, 0)
						) * CFrame.Angles(0, 0, math.rad(90))
						local pulse = 0.5 + 0.5 * math.sin(elapsed * entry.pulseSpeed)

						entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
						entry.outerRing.CFrame = ringCFrame
						entry.outerRing.Color =
							entry.outerStartColor:Lerp(entry.outerEndColor, eased)
						entry.outerRing.Transparency = math.clamp(
							0.08 + 0.82 * (alpha * alpha) + pulse * 0.10 * (1 - alpha),
							0.04,
							1
						)

						entry.innerRing.Size = Vector3.new(thickness * 0.80, innerDia, innerDia)
						entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.22, 0)
						entry.innerRing.Color =
							entry.innerStartColor:Lerp(entry.innerEndColor, eased)
						entry.innerRing.Transparency = math.clamp(0.16 + 0.84 * alpha, 0.08, 1)

						entry.ringLight.Brightness = 6.5 * (1 - alpha * 0.85)
						entry.ringLight.Range = 20 + 22 * (1 - alpha)
						entry.ringLight.Color = entry.outerRing.Color
					end
				end
			end

			if not anyActive then
				deactivateFinisherChainRings()
			end
		end)
	end

	local function spawnFinisherChainRing(
		position: Vector3,
		outerStartColor: Color3,
		outerEndColor: Color3,
		innerStartColor: Color3,
		innerEndColor: Color3,
		startDiameter: number,
		endDiameter: number,
		riseHeight: number,
		duration: number,
		pulseSpeed: number
	): ()
		if _isLowVfx() then
			return
		end

		finisherChainCursor = (finisherChainCursor % MAX_FINISHER_CHAIN_RINGS) + 1
		local entry = ensureFinisherChainEntry(finisherChainCursor)
		local folder = _ensureVfxFolder()

		entry.active = true
		entry.startTime = os.clock()
		entry.duration = math.max(0.15, duration)
		entry.origin = position
		entry.startDiameter = startDiameter
		entry.endDiameter = endDiameter
		entry.riseHeight = riseHeight
		entry.pulseSpeed = pulseSpeed
		entry.outerStartColor = outerStartColor
		entry.outerEndColor = outerEndColor
		entry.innerStartColor = innerStartColor
		entry.innerEndColor = innerEndColor

		local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
		entry.outerRing.Size = Vector3.new(0.54, startDiameter, startDiameter)
		entry.outerRing.CFrame = initCFrame
		entry.outerRing.Color = outerStartColor
		entry.outerRing.Transparency = 0.10
		entry.outerRing.Parent = folder

		local innerInitDia = math.max(0.8, startDiameter * 0.72)
		entry.innerRing.Size = Vector3.new(0.44, innerInitDia, innerInitDia)
		entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.22, 0)
		entry.innerRing.Color = innerStartColor
		entry.innerRing.Transparency = 0.18
		entry.innerRing.Parent = folder

		entry.ringLight.Color = outerStartColor
		entry.ringLight.Brightness = 6.5
		entry.ringLight.Range = 42

		startFinisherChainLoop()
	end

	local function triggerFinisherChainVfx(count: number): ()
		if require(game:GetService("ReplicatedStorage").Shared.config.FeatureFlags).NEW_CUT then
			return
		end
		local clampedCount = math.clamp(math.floor(count), 1, 5)

		if not _isLowVfx() then
			local origin = _resolveActiveTitanOrigin()
			if clampedCount <= 3 then
				local amberOuterStart = Color3.fromRGB(255, 195, 70)
				local amberOuterEnd = Color3.fromRGB(245, 125, 20)
				local amberInnerStart = Color3.fromRGB(255, 235, 165)
				local amberInnerEnd = Color3.fromRGB(255, 175, 45)
				spawnFinisherChainRing(
					origin + Vector3.new(0, 0.8, 0),
					amberOuterStart,
					amberOuterEnd,
					amberInnerStart,
					amberInnerEnd,
					7.0,
					42.0 + clampedCount * 6.0,
					2.2,
					FINISHER_CHAIN_RING_DURATION,
					16 + clampedCount * 2
				)
				if clampedCount == 3 then
					spawnFinisherChainRing(
						origin + Vector3.new(0, 4.2, 0),
						amberInnerStart,
						amberOuterStart,
						amberInnerStart,
						amberInnerEnd,
						5.5,
						52.0,
						5.5,
						FINISHER_CHAIN_RING_DURATION + 0.08,
						20
					)
				end
			elseif clampedCount == 4 then
				local magOuterStart = Color3.fromRGB(255, 85, 220)
				local magOuterEnd = Color3.fromRGB(175, 40, 225)
				local magInnerStart = Color3.fromRGB(255, 185, 245)
				local magInnerEnd = Color3.fromRGB(235, 70, 200)
				spawnFinisherChainRing(
					origin + Vector3.new(0, 1.0, 0),
					magOuterStart,
					magOuterEnd,
					magInnerStart,
					magInnerEnd,
					8.0,
					64.0,
					2.8,
					FINISHER_CHAIN_RING_DURATION + 0.06,
					22
				)
				spawnFinisherChainRing(
					origin + Vector3.new(0, 4.8, 0),
					magInnerStart,
					magOuterEnd,
					magInnerStart,
					magInnerEnd,
					6.0,
					54.0,
					7.0,
					FINISHER_CHAIN_RING_DURATION + 0.14,
					24
				)
			else
				local goldOuterStart = Color3.fromRGB(255, 225, 85)
				local goldOuterEnd = Color3.fromRGB(255, 165, 25)
				local goldInnerStart = Color3.fromRGB(255, 250, 205)
				local goldInnerEnd = Color3.fromRGB(255, 210, 70)
				spawnFinisherChainRing(
					origin + Vector3.new(0, 1.2, 0),
					goldOuterStart,
					goldOuterEnd,
					goldInnerStart,
					goldInnerEnd,
					10.0,
					78.0,
					3.2,
					FINISHER_CHAIN_RING_DURATION + 0.10,
					24
				)
				spawnFinisherChainRing(
					origin + Vector3.new(0, 4.8, 0),
					goldInnerStart,
					goldOuterStart,
					goldInnerStart,
					goldInnerEnd,
					8.0,
					66.0,
					7.5,
					FINISHER_CHAIN_RING_DURATION + 0.16,
					26
				)
				spawnFinisherChainRing(
					origin + Vector3.new(0, 8.4, 0),
					goldOuterStart,
					goldInnerEnd,
					goldInnerStart,
					goldOuterStart,
					6.0,
					56.0,
					11.0,
					FINISHER_CHAIN_RING_DURATION + 0.22,
					28
				)
			end
		end

		if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
			FeedbackController.shake(0.14 + clampedCount * 0.05, 0.12 + clampedCount * 0.02)
		end
	end

	local function handleFinisherChainAttributeChanged(): ()
		local rawCount = Workspace:GetAttribute("FinisherChainCount")
		local count = if type(rawCount) == "number"
			then math.clamp(math.floor(rawCount), 0, 5)
			else 0
		if count >= 1 and count > lastFinisherChainCount then
			lastFinisherChainCount = count
			triggerFinisherChainVfx(count)
		else
			lastFinisherChainCount = count
		end
	end

	(CombatVfxController :: any)._finisherChainInit = function(): ()
		local rawCount = Workspace:GetAttribute("FinisherChainCount")
		lastFinisherChainCount = if type(rawCount) == "number"
			then math.clamp(math.floor(rawCount), 0, 5)
			else 0
		if not finisherChainAttrConn then
			finisherChainAttrConn = Workspace:GetAttributeChangedSignal("FinisherChainCount")
				:Connect(handleFinisherChainAttributeChanged)
		end
	end

	(CombatVfxController :: any)._finisherChainReset = function(): ()
		local rawCount = Workspace:GetAttribute("FinisherChainCount")
		if type(rawCount) ~= "number" or rawCount <= 0 then
			lastFinisherChainCount = 0
		end
		deactivateFinisherChainRings()
	end

	(CombatVfxController :: any)._finisherChainDestroy = function(): ()
		if finisherChainAttrConn then
			finisherChainAttrConn:Disconnect()
			finisherChainAttrConn = nil
		end
		lastFinisherChainCount = 0
		deactivateFinisherChainRings()
		for i, entry in ipairs(finisherChainPool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			finisherChainPool[i] = nil :: any
		end
		finisherChainCursor = 0
	end
end)();
(function(): ()
	local MAX_WEATHER_SYNERGY_RINGS = 8
	local WEATHER_SYNERGY_RING_DURATION = 0.78

	type WeatherSynergyRingEntry = {
		outerRing: Part,
		innerRing: Part,
		ringLight: PointLight,
		active: boolean,
		startTime: number,
		duration: number,
		origin: Vector3,
		startDiameter: number,
		endDiameter: number,
		riseHeight: number,
		pulseSpeed: number,
		outerStartColor: Color3,
		outerEndColor: Color3,
		innerStartColor: Color3,
		innerEndColor: Color3,
	}

	type WeatherSynergyPalette = {
		outerStart: Color3,
		outerEnd: Color3,
		innerStart: Color3,
		innerEnd: Color3,
		shakeAmp: number,
		shakeDur: number,
	}

	local WEATHER_PALETTES: { [string]: WeatherSynergyPalette } = {
		IonStorm = {
			outerStart = Color3.fromRGB(65, 225, 255),
			outerEnd = Color3.fromRGB(20, 145, 235),
			innerStart = Color3.fromRGB(185, 248, 255),
			innerEnd = Color3.fromRGB(80, 200, 255),
			shakeAmp = 0.14,
			shakeDur = 0.14,
		},
		AcidRain = {
			outerStart = Color3.fromRGB(255, 185, 55),
			outerEnd = Color3.fromRGB(235, 115, 15),
			innerStart = Color3.fromRGB(255, 232, 145),
			innerEnd = Color3.fromRGB(245, 160, 40),
			shakeAmp = 0.12,
			shakeDur = 0.12,
		},
		SolarEclipse = {
			outerStart = Color3.fromRGB(255, 75, 215),
			outerEnd = Color3.fromRGB(165, 30, 215),
			innerStart = Color3.fromRGB(255, 175, 245),
			innerEnd = Color3.fromRGB(225, 65, 195),
			shakeAmp = 0.16,
			shakeDur = 0.16,
		},
	}

	local weatherSynergyAttrConn: RBXScriptConnection? = nil
	local lastWeatherSynergyMode = ""
	local weatherSynergyPool: { WeatherSynergyRingEntry } = {}
	local weatherSynergyCursor = 0
	local weatherSynergyConn: RBXScriptConnection? = nil

	local function ensureWeatherSynergyEntry(index: number): WeatherSynergyRingEntry
		local existing = weatherSynergyPool[index]
		if existing then
			return existing
		end

		local outerRing = Instance.new("Part")
		outerRing.Name = string.format("WeatherSynergyRingOuter_%d", index)
		outerRing.Shape = Enum.PartType.Cylinder
		outerRing.Material = Enum.Material.Neon
		outerRing.Color = Color3.fromRGB(65, 225, 255)
		outerRing.Anchored = true
		outerRing.CanCollide = false
		outerRing.CanQuery = false
		outerRing.CanTouch = false
		outerRing.CastShadow = false
		outerRing.Transparency = 1

		local innerRing = Instance.new("Part")
		innerRing.Name = string.format("WeatherSynergyRingInner_%d", index)
		innerRing.Shape = Enum.PartType.Cylinder
		innerRing.Material = Enum.Material.Neon
		innerRing.Color = Color3.fromRGB(185, 248, 255)
		innerRing.Anchored = true
		innerRing.CanCollide = false
		innerRing.CanQuery = false
		innerRing.CanTouch = false
		innerRing.CastShadow = false
		innerRing.Transparency = 1

		local ringLight = Instance.new("PointLight")
		ringLight.Name = "WeatherSynergyRingLight"
		ringLight.Color = Color3.fromRGB(65, 225, 255)
		ringLight.Brightness = 0
		ringLight.Range = 40
		ringLight.Parent = outerRing

		local entry: WeatherSynergyRingEntry = {
			outerRing = outerRing,
			innerRing = innerRing,
			ringLight = ringLight,
			active = false,
			startTime = 0,
			duration = WEATHER_SYNERGY_RING_DURATION,
			origin = Vector3.zero,
			startDiameter = 10,
			endDiameter = 72,
			riseHeight = 3.5,
			pulseSpeed = 16,
			outerStartColor = Color3.fromRGB(65, 225, 255),
			outerEndColor = Color3.fromRGB(20, 145, 235),
			innerStartColor = Color3.fromRGB(185, 248, 255),
			innerEndColor = Color3.fromRGB(80, 200, 255),
		}
		weatherSynergyPool[index] = entry
		return entry
	end

	local function deactivateWeatherSynergyRings(): ()
		if weatherSynergyConn then
			weatherSynergyConn:Disconnect()
			weatherSynergyConn = nil
		end
		for _, entry in ipairs(weatherSynergyPool) do
			entry.active = false
			entry.ringLight.Brightness = 0
			if entry.outerRing.Parent then
				entry.outerRing.Parent = nil
			end
			if entry.innerRing.Parent then
				entry.innerRing.Parent = nil
			end
		end
	end

	local function startWeatherSynergyLoop(): ()
		if weatherSynergyConn then
			return
		end

		weatherSynergyConn = RunService.Heartbeat:Connect(function()
			local now = os.clock()
			local anyActive = false

			for _, entry in ipairs(weatherSynergyPool) do
				if entry.active then
					local elapsed = now - entry.startTime
					local alpha = math.clamp(elapsed / math.max(0.05, entry.duration), 0, 1)
					if alpha >= 1 then
						entry.active = false
						entry.ringLight.Brightness = 0
						if entry.outerRing.Parent then
							entry.outerRing.Parent = nil
						end
						if entry.innerRing.Parent then
							entry.innerRing.Parent = nil
						end
					else
						anyActive = true
						local eased = 1 - (1 - alpha) * (1 - alpha)
						local outerDia = math.max(
							1.5,
							entry.startDiameter + (entry.endDiameter - entry.startDiameter) * eased
						)
						local innerDia = math.max(0.8, outerDia * 0.74)
						local thickness = math.max(0.18, 0.58 * (1 - alpha * 0.45))
						local ringCFrame = CFrame.new(
							entry.origin + Vector3.new(0, alpha * entry.riseHeight, 0)
						) * CFrame.Angles(0, 0, math.rad(90))
						local pulse = 0.5 + 0.5 * math.sin(elapsed * entry.pulseSpeed)

						entry.outerRing.Size = Vector3.new(thickness, outerDia, outerDia)
						entry.outerRing.CFrame = ringCFrame
						entry.outerRing.Color =
							entry.outerStartColor:Lerp(entry.outerEndColor, eased)
						entry.outerRing.Transparency = math.clamp(
							0.10 + 0.80 * (alpha * alpha) + pulse * 0.10 * (1 - alpha),
							0.05,
							1
						)

						entry.innerRing.Size = Vector3.new(thickness * 0.78, innerDia, innerDia)
						entry.innerRing.CFrame = ringCFrame * CFrame.new(0, 0.24, 0)
						entry.innerRing.Color =
							entry.innerStartColor:Lerp(entry.innerEndColor, eased)
						entry.innerRing.Transparency = math.clamp(0.18 + 0.82 * alpha, 0.08, 1)

						entry.ringLight.Brightness = 6.0 * (1 - alpha * 0.85)
						entry.ringLight.Range = 22 + 24 * (1 - alpha)
						entry.ringLight.Color = entry.outerRing.Color
					end
				end
			end

			if not anyActive then
				deactivateWeatherSynergyRings()
			end
		end)
	end

	local function spawnWeatherSynergyRing(
		position: Vector3,
		palette: WeatherSynergyPalette,
		startDiameter: number,
		endDiameter: number,
		riseHeight: number,
		duration: number,
		pulseSpeed: number
	): ()
		if _isLowVfx() then
			return
		end

		weatherSynergyCursor = (weatherSynergyCursor % MAX_WEATHER_SYNERGY_RINGS) + 1
		local entry = ensureWeatherSynergyEntry(weatherSynergyCursor)
		local folder = _ensureVfxFolder()

		entry.active = true
		entry.startTime = os.clock()
		entry.duration = math.max(0.15, duration)
		entry.origin = position
		entry.startDiameter = startDiameter
		entry.endDiameter = endDiameter
		entry.riseHeight = riseHeight
		entry.pulseSpeed = pulseSpeed
		entry.outerStartColor = palette.outerStart
		entry.outerEndColor = palette.outerEnd
		entry.innerStartColor = palette.innerStart
		entry.innerEndColor = palette.innerEnd

		local initCFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
		entry.outerRing.Size = Vector3.new(0.58, startDiameter, startDiameter)
		entry.outerRing.CFrame = initCFrame
		entry.outerRing.Color = palette.outerStart
		entry.outerRing.Transparency = 0.10
		entry.outerRing.Parent = folder

		local innerInitDia = math.max(0.8, startDiameter * 0.74)
		entry.innerRing.Size = Vector3.new(0.45, innerInitDia, innerInitDia)
		entry.innerRing.CFrame = initCFrame * CFrame.new(0, 0.24, 0)
		entry.innerRing.Color = palette.innerStart
		entry.innerRing.Transparency = 0.18
		entry.innerRing.Parent = folder

		entry.ringLight.Color = palette.outerStart
		entry.ringLight.Brightness = 6.0
		entry.ringLight.Range = 46

		startWeatherSynergyLoop()
	end

	local function triggerWeatherSynergyVfx(mode: string): ()
		local palette = WEATHER_PALETTES[mode]
		if not palette then
			return
		end

		if not _isLowVfx() then
			local origin = _resolveActiveTitanOrigin()
			spawnWeatherSynergyRing(
				origin + Vector3.new(0, 1.0, 0),
				palette,
				10.0,
				72.0,
				3.5,
				WEATHER_SYNERGY_RING_DURATION,
				16
			)
			spawnWeatherSynergyRing(
				origin + Vector3.new(0, 5.0, 0),
				palette,
				8.0,
				58.0,
				9.0,
				WEATHER_SYNERGY_RING_DURATION + 0.12,
				20
			)
		end

		if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
			FeedbackController.shake(palette.shakeAmp, palette.shakeDur)
		end
	end

	local function handleWeatherSynergyAttributeChanged(): ()
		local rawMode = Workspace:GetAttribute("WeatherSynergyMode")
		local mode = if type(rawMode) == "string" then rawMode else ""
		if mode ~= "" and mode ~= lastWeatherSynergyMode then
			lastWeatherSynergyMode = mode
			triggerWeatherSynergyVfx(mode)
		else
			lastWeatherSynergyMode = mode
		end
	end

	(CombatVfxController :: any)._weatherSynergyInit = function(): ()
		local rawMode = Workspace:GetAttribute("WeatherSynergyMode")
		lastWeatherSynergyMode = if type(rawMode) == "string" then rawMode else ""
		if not weatherSynergyAttrConn then
			weatherSynergyAttrConn = Workspace:GetAttributeChangedSignal("WeatherSynergyMode")
				:Connect(handleWeatherSynergyAttributeChanged)
		end
	end

	(CombatVfxController :: any)._weatherSynergyReset = function(): ()
		local rawMode = Workspace:GetAttribute("WeatherSynergyMode")
		if type(rawMode) ~= "string" or rawMode == "" then
			lastWeatherSynergyMode = ""
		end
		deactivateWeatherSynergyRings()
	end

	(CombatVfxController :: any)._weatherSynergyDestroy = function(): ()
		if weatherSynergyAttrConn then
			weatherSynergyAttrConn:Disconnect()
			weatherSynergyAttrConn = nil
		end
		lastWeatherSynergyMode = ""
		deactivateWeatherSynergyRings()
		for i, entry in ipairs(weatherSynergyPool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			weatherSynergyPool[i] = nil :: any
		end
		weatherSynergyCursor = 0
	end
end)()

local function _handleShieldBreakAttributeChanged(): ()
	local rawUntil = Workspace:GetAttribute("ShieldBreakUntil")
	if type(rawUntil) ~= "number" or rawUntil <= 0 then
		_lastShieldBreakUntil = 0
		_lastShieldBreakActive = false
		return
	end
	if rawUntil <= _lastShieldBreakUntil then
		return
	end
	_lastShieldBreakUntil = rawUntil
	_lastShieldBreakActive = true
	_triggerShieldBreakVfx(nil)
end

local function _handleTitanShieldState(payload: any): ()
	if type(payload) ~= "table" then
		return
	end
	local isActive = payload.shieldBreakActive == true
	local untilVal = if type(payload.shieldBreakUntil) == "number"
		then payload.shieldBreakUntil
		else 0
	if isActive then
		if untilVal > 0 and untilVal <= _lastShieldBreakUntil then
			return
		end
		if untilVal == 0 and _lastShieldBreakActive then
			return
		end
		if untilVal > _lastShieldBreakUntil then
			_lastShieldBreakUntil = untilVal
		end
		_lastShieldBreakActive = true
		local pos = if typeof(payload.position) == "Vector3" then payload.position else nil
		_triggerShieldBreakVfx(pos)
	else
		_lastShieldBreakActive = false
	end
end

local function _connectTitanShieldStateRemote(): ()
	if _shieldBreakRemoteConn then
		return
	end
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotesFolder then
		return
	end
	local remote = remotesFolder:FindFirstChild("TitanShieldState")
	if remote and remote:IsA("RemoteEvent") then
		_shieldBreakRemoteConn = remote.OnClientEvent:Connect(_handleTitanShieldState)
		return
	end
	if not _shieldBreakRemotesChildConn then
		_shieldBreakRemotesChildConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "TitanShieldState" and child:IsA("RemoteEvent") then
				if _shieldBreakRemotesChildConn then
					_shieldBreakRemotesChildConn:Disconnect()
					_shieldBreakRemotesChildConn = nil
				end
				if not _shieldBreakRemoteConn then
					_shieldBreakRemoteConn = child.OnClientEvent:Connect(_handleTitanShieldState)
				end
			end
		end)
	end
end

local function _resetTitanCombatVfx(): ()
	_lastOverloadActive = false
	_overloadLockOnActive = false
	_staggerLockOnActive = false
	_lastShieldBreakUntil = 0
	_lastShieldBreakActive = false
	_lastSynergyOverdriveUntil = 0
	_lastEndgameTier = 0
	_lastMonumentBuffUntil = 0
	_lastMagneticSurgeState = ""
	_lastEndgameAttackCounterUntil = 0

	_deactivateLockOnIndicators()
	_deactivateRailgunChargeBeams()
	_deactivateShieldBreakRings()
	_deactivateSynergyRings()
	_deactivateEndgameAuraRings()
	_deactivatePrestigePulses()
	_deactivateMagneticArcs()
	_deactivateEndgameAttackRings()
	local bossRushReset = (CombatVfxController :: any)._bossRushReset
	if type(bossRushReset) == "function" then
		bossRushReset()
	end
	if type((CombatVfxController :: any)._finisherChainReset) == "function" then
		(CombatVfxController :: any)._finisherChainReset()
	end
	if type((CombatVfxController :: any)._weatherSynergyReset) == "function" then
		(CombatVfxController :: any)._weatherSynergyReset()
	end
	_deactivateExtractionBeams()

	_aerialTrailToken += 1
	_cleanupAerialTrail()
	local busyUntil = (CombatVfxController :: any)._finisherBusyUntil
	if type(busyUntil) ~= "number" or os.clock() >= busyUntil then
		_cleanupFinisherVfx(true)
	end

	if _geyserPulseConn then
		_geyserPulseConn:Disconnect()
		_geyserPulseConn = nil
	end
	for _, g in pairs(_geysers) do
		_setGeyserMode(g, "Idle")
	end

	for i = #_activeMortarConns, 1, -1 do
		local conn = _activeMortarConns[i]
		if conn.Connected then
			conn:Disconnect()
		end
		_activeMortarConns[i] = nil
	end
end

local function _handleTitanStateSync(payload: Remotes.TitanStatePayload): ()
	if type(payload) ~= "table" then
		return
	end
	if not payload.active then
		_resetTitanCombatVfx()
	end
end

function CombatVfxController.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	local discFolder = _ensureVfxFolder()
	discFolder.DescendantAdded:Connect(_paleBigDiscs)
	for _, part in discFolder:GetDescendants() do
		_paleBigDiscs(part)
	end

	table.insert(
		_remoteConns,
		Remotes.get("BossAttackTelegraph").OnClientEvent:Connect(_handleBossAttackTelegraph)
	)
	table.insert(
		_remoteConns,
		Remotes.get("DamageNumber").OnClientEvent:Connect(_handleDamageNumber)
	)
	table.insert(_remoteConns, Remotes.get("CutVfx").OnClientEvent:Connect(_handleCutVfx))
	table.insert(
		_remoteConns,
		Remotes.get("RailgunFireVfx").OnClientEvent:Connect(_handleRailgunFireVfx)
	)
	table.insert(
		_remoteConns,
		Remotes.get("OverloadPhaseState").OnClientEvent:Connect(_handleOverloadPhaseState)
	)
	table.insert(
		_remoteConns,
		Remotes.get("WorldEventPulse").OnClientEvent:Connect(_handleWorldEventPulse)
	)
	table.insert(
		_remoteConns,
		Remotes.get("TitanCollapseFinisher").OnClientEvent:Connect(_handleTitanCollapseFinisher)
	)
	table.insert(
		_remoteConns,
		Remotes.get("AerialBoostState").OnClientEvent:Connect(_handleAerialBoostState)
	)
	_titanStateSyncConn = Remotes.get("TitanStateSync").OnClientEvent:Connect(_handleTitanStateSync)
	_staggerRemoteConn = Remotes.get("TitanStaggerState").OnClientEvent
		:Connect(_handleTitanStaggerState)
	_stateSyncConn = Remotes.get("StateSync").OnClientEvent:Connect(_handleStateSync)
	_shieldBreakAttrConn = Workspace:GetAttributeChangedSignal("ShieldBreakUntil")
		:Connect(_handleShieldBreakAttributeChanged)
	_synergyAttrConn = Workspace:GetAttributeChangedSignal("SynergyOverdriveUntil")
		:Connect(_handleSynergyOverdriveAttributeChanged)
	_endgameTierAttrConn = Workspace:GetAttributeChangedSignal("TitanEndgameTier")
		:Connect(_handleEndgameTierAttributeChanged)
	_monumentBuffAttrConn = Workspace:GetAttributeChangedSignal("MonumentBuffUntil")
		:Connect(_handleMonumentBuffAttributeChanged)
	_magneticSurgeAttrConn = Workspace:GetAttributeChangedSignal("MagneticSurgeState")
		:Connect(_handleMagneticSurgeAttributeChanged)
	_endgameAttackCounterAttrConn = Workspace:GetAttributeChangedSignal("EndgameAttackCounterUntil")
		:Connect(_handleEndgameAttackCounterAttributeChanged)
	local bossRushInit = (CombatVfxController :: any)._bossRushInit
	if type(bossRushInit) == "function" then
		bossRushInit()
	end
	if type((CombatVfxController :: any)._finisherChainInit) == "function" then
		(CombatVfxController :: any)._finisherChainInit()
	end
	if type((CombatVfxController :: any)._weatherSynergyInit) == "function" then
		(CombatVfxController :: any)._weatherSynergyInit()
	end
	_connectTitanShieldStateRemote()
	_telemetryPromptConn = ProximityPromptService.PromptTriggered:Connect(
		function(prompt: ProximityPrompt, triggeringPlayer: Player)
			if triggeringPlayer ~= _localPlayer then
				return
			end
			if
				prompt.Name == "TelemetryConsolePrompt"
				or prompt.Name == "ContractTerminalPrompt"
			then
				local audioEngine = _getAudioEngine()
				if audioEngine and audioEngine.playTelemetryPing then
					audioEngine.playTelemetryPing()
				end
			elseif prompt.Name == "MonumentPrestigePrompt" then
				local parentInst = prompt.Parent
				if parentInst and parentInst:IsA("BasePart") then
					_lastMonumentPromptPos = parentInst.Position
				elseif parentInst and parentInst:IsA("Model") then
					_lastMonumentPromptPos = parentInst:GetPivot().Position
				end
				local audioEngine = _getAudioEngine()
				if audioEngine and audioEngine.playTelemetryPing then
					audioEngine.playTelemetryPing()
				end
			elseif prompt.Name == "SocketPrompt" then
				local parentInst = prompt.Parent
				if parentInst and parentInst:IsA("BasePart") then
					_lastSocketPromptPos = parentInst.Position
					_lastSocketPromptTime = os.clock()
				elseif parentInst and parentInst:IsA("Model") then
					_lastSocketPromptPos = parentInst:GetPivot().Position
					_lastSocketPromptTime = os.clock()
				end
			end
		end
	)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		_initialized = false
		_audioEngineResolved = false
		_audioEngine = nil
		for i = #_remoteConns, 1, -1 do
			local conn = _remoteConns[i]
			if conn.Connected then
				conn:Disconnect()
			end
			_remoteConns[i] = nil
		end
		if _titanStateSyncConn then
			_titanStateSyncConn:Disconnect()
			_titanStateSyncConn = nil
		end
		if _staggerRemoteConn then
			_staggerRemoteConn:Disconnect()
			_staggerRemoteConn = nil
		end
		if _stateSyncConn then
			_stateSyncConn:Disconnect()
			_stateSyncConn = nil
		end
		if _telemetryPromptConn then
			_telemetryPromptConn:Disconnect()
			_telemetryPromptConn = nil
		end
		if _shieldBreakAttrConn then
			_shieldBreakAttrConn:Disconnect()
			_shieldBreakAttrConn = nil
		end
		if _synergyAttrConn then
			_synergyAttrConn:Disconnect()
			_synergyAttrConn = nil
		end
		if _endgameTierAttrConn then
			_endgameTierAttrConn:Disconnect()
			_endgameTierAttrConn = nil
		end
		if _monumentBuffAttrConn then
			_monumentBuffAttrConn:Disconnect()
			_monumentBuffAttrConn = nil
		end
		if _magneticSurgeAttrConn then
			_magneticSurgeAttrConn:Disconnect()
			_magneticSurgeAttrConn = nil
		end
		if _endgameAttackCounterAttrConn then
			_endgameAttackCounterAttrConn:Disconnect()
			_endgameAttackCounterAttrConn = nil
		end
		if _shieldBreakRemoteConn then
			_shieldBreakRemoteConn:Disconnect()
			_shieldBreakRemoteConn = nil
		end
		if _shieldBreakRemotesChildConn then
			_shieldBreakRemotesChildConn:Disconnect()
			_shieldBreakRemotesChildConn = nil
		end
		_lastShieldBreakUntil = 0
		_lastShieldBreakActive = false
		_deactivateShieldBreakRings()
		for i, entry in ipairs(_shieldBreakRingPool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			_shieldBreakRingPool[i] = nil :: any
		end
		_shieldBreakRingCursor = 0
		_lastSynergyOverdriveUntil = 0
		_deactivateSynergyRings()
		for i, entry in ipairs(_synergyRingPool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			_synergyRingPool[i] = nil :: any
		end
		_synergyRingCursor = 0
		_lastEndgameTier = 0
		_deactivateEndgameAuraRings()
		for i, entry in ipairs(_endgameAuraPool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			_endgameAuraPool[i] = nil :: any
		end
		_endgameAuraCursor = 0
		_lastMonumentBuffUntil = 0
		_lastMonumentPromptPos = nil
		_deactivatePrestigePulses()
		for i, entry in ipairs(_prestigePulsePool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			_prestigePulsePool[i] = nil :: any
		end
		_prestigePulseCursor = 0
		_lastMagneticSurgeState = ""
		_deactivateMagneticArcs()
		for i, entry in ipairs(_magneticArcPool) do
			if entry.outerArc.Parent then
				entry.outerArc:Destroy()
			end
			if entry.innerArc.Parent then
				entry.innerArc:Destroy()
			end
			_magneticArcPool[i] = nil :: any
		end
		_magneticArcCursor = 0
		_lastEndgameAttackCounterUntil = 0
		_deactivateEndgameAttackRings()
		for i, entry in ipairs(_endgameAttackRingPool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			_endgameAttackRingPool[i] = nil :: any
		end
		_endgameAttackRingCursor = 0
		local bossRushDestroy = (CombatVfxController :: any)._bossRushDestroy
		if type(bossRushDestroy) == "function" then
			bossRushDestroy()
		end
		if type((CombatVfxController :: any)._finisherChainDestroy) == "function" then
			(CombatVfxController :: any)._finisherChainDestroy()
		end
		if type((CombatVfxController :: any)._weatherSynergyDestroy) == "function" then
			(CombatVfxController :: any)._weatherSynergyDestroy()
		end
		if type((CombatVfxController :: any)._lootOrbDestroy) == "function" then
			(CombatVfxController :: any)._lootOrbDestroy()
		end
		_socketCoreSnapshotInitialized = false
		table.clear(_lastSocketCoreIds)
		_lastSocketPromptPos = nil
		_lastSocketPromptTime = 0
		_deactivateExtractionBeams()
		for i, entry in ipairs(_extractionBeamPool) do
			if entry.outerBeam.Parent then
				entry.outerBeam:Destroy()
			end
			if entry.innerBeam.Parent then
				entry.innerBeam:Destroy()
			end
			if entry.originRing.Parent then
				entry.originRing:Destroy()
			end
			_extractionBeamPool[i] = nil :: any
		end
		_overloadLockOnActive = false
		_staggerLockOnActive = false
		_deactivateRailgunChargeBeams()
		for i, entry in ipairs(_railgunChargeBeamPool) do
			if entry.outerBeam.Parent then
				entry.outerBeam:Destroy()
			end
			if entry.innerBeam.Parent then
				entry.innerBeam:Destroy()
			end
			_railgunChargeBeamPool[i] = nil :: any
		end
		_deactivateLockOnIndicators()
		for i, entry in ipairs(_lockOnPool) do
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.innerRing.Parent then
				entry.innerRing:Destroy()
			end
			_lockOnPool[i] = nil :: any
		end
		_aerialTrailToken += 1
		_cleanupAerialTrail()
		_cleanupFinisherVfx(true)
		if _geyserPulseConn then
			_geyserPulseConn:Disconnect()
			_geyserPulseConn = nil
		end
		for idx, g in pairs(_geysers) do
			_cancelGeyserTweens(g)
			if g.root.Parent then
				g.root:Destroy()
			end
			_geysers[idx] = nil
		end
		for i = #_activeMortarConns, 1, -1 do
			local conn = _activeMortarConns[i]
			if conn.Connected then
				conn:Disconnect()
			end
			_activeMortarConns[i] = nil
		end
		if _vfxFolder and _vfxFolder.Parent then
			_vfxFolder:Destroy()
		end
		_vfxFolder = nil
		_activeDebrisCount = 0
		_activeBreachRings = 0
		_activeStaggerRings = 0
		_activeSmelterSparks = 0
		_activeExecutionRings = 0
		_activeDamageNumbers = 0
		_activeExpandingRings = 0
	end)
end
(function(): ()
	local MAX_HIT_SPARK_BURSTS = 16
	local activeHitSparkBursts = 0
	local hitCombo = 0
	local lastHitTime = 0
	(CombatVfxController :: any)._triggerSalvageHitBurst = function(
		payload: Remotes.CutVfxPayload
	): ()
		if payload.cutterPlayer == _localPlayer then
			local now = os.clock()
			if now - lastHitTime > 2.5 then
				hitCombo = 1
			else
				hitCombo += 1
			end
			lastHitTime = now
			FeedbackController.impactPunch(
				if payload.isCrit or payload.isBreach then 1.05 else 0.55
			)
			FeedbackController.playComboHitSfx(hitCombo)
		end

		if _isLowVfx() or activeHitSparkBursts >= MAX_HIT_SPARK_BURSTS then
			return
		end

		activeHitSparkBursts += 1
		local folder = _ensureVfxFolder()
		local dir = Vector3.new(0, 1, 0)
		local cutterChar = if payload.cutterPlayer then payload.cutterPlayer.Character else nil
		local cutterHrp = if cutterChar then cutterChar:FindFirstChild("HumanoidRootPart") else nil
		if cutterHrp and cutterHrp:IsA("BasePart") then
			local delta = cutterHrp.Position - payload.hitPos
			if delta.Magnitude > 0.1 then
				dir = delta.Unit
			end
		end

		local anchor = Instance.new("Part")
		anchor.Name = "HitSparkBurstAnchor"
		anchor.Size = Vector3.new(0.25, 0.25, 0.25)
		anchor.CFrame = CFrame.lookAt(payload.hitPos, payload.hitPos + dir)
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CastShadow = false
		anchor.Transparency = 1
		anchor.Parent = folder

		local sparkColor = if payload.isCrit
			then Color3.fromRGB(255, 225, 95)
			elseif typeof(payload.beamColor) == "Color3" then payload.beamColor
			else Color3.fromRGB(255, 175, 65)

		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "DirectionalHitSparks"
		emitter.Color = ColorSequence.new(Color3.fromRGB(255, 250, 220), sparkColor)
		emitter.LightEmission = 1
		emitter.EmissionDirection = Enum.NormalId.Front
		emitter.SpreadAngle = Vector2.new(55, 55)
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.24),
			NumberSequenceKeypoint.new(1, 0.03),
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Lifetime = NumberRange.new(0.16, 0.34)
		emitter.Speed = NumberRange.new(16, 32)
		emitter.Acceleration = Vector3.new(0, -30, 0)
		emitter.Rate = 0
		emitter.Parent = anchor
		emitter:Emit(if payload.isCrit then 14 else 8)

		task.delay(0.42, function()
			if anchor.Parent then
				anchor:Destroy()
			end
			activeHitSparkBursts = math.max(0, activeHitSparkBursts - 1)
		end)
	end
end)();
(function(): ()
	local MAX_LOOT_ORBS = 20
	local POP_DURATION = 0.22
	local ARC_DURATION = 0.44
	local PARK_CF = CFrame.new(0, -500, 0)
	local RARITY_COLORS: { [string]: Color3 } = {
		Mythic = Color3.fromRGB(220, 90, 255),
		Epic = Color3.fromRGB(0, 240, 255),
		Rare = Color3.fromRGB(80, 175, 255),
		Uncommon = Color3.fromRGB(85, 235, 130),
		Common = Color3.fromRGB(255, 210, 75),
	}

	type LootOrbEntry = {
		part: Part,
		light: PointLight,
		active: boolean,
		idx: number,
		elapsed: number,
		stagger: number,
		origin: Vector3,
		popApex: Vector3,
		ctrlOffset: Vector3,
	}

	local orbPool: { LootOrbEntry } = {}
	local orbCursor = 0
	local orbHeartbeat: RBXScriptConnection? = nil
	local orbRng = Random.new()

	local function _getOrCreateOrb(): LootOrbEntry
		if #orbPool < MAX_LOOT_ORBS then
			local part = Instance.new("Part")
			part.Name = "LootMagnetOrb"
			part.Shape = Enum.PartType.Ball
			part.Size = Vector3.new(0.72, 0.72, 0.72)
			part.Material = Enum.Material.Neon
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CastShadow = false
			part.Transparency = 1
			part.CFrame = PARK_CF
			part.Parent = _ensureVfxFolder()

			local light = Instance.new("PointLight")
			light.Range = 6
			light.Brightness = 1.6
			light.Enabled = false
			light.Parent = part

			local entry: LootOrbEntry = {
				part = part,
				light = light,
				active = false,
				idx = #orbPool + 1,
				elapsed = 0,
				stagger = 0,
				origin = Vector3.zero,
				popApex = Vector3.zero,
				ctrlOffset = Vector3.zero,
			}
			table.insert(orbPool, entry)
			return entry
		end

		orbCursor = (orbCursor % MAX_LOOT_ORBS) + 1
		return orbPool[orbCursor]
	end

	local function _stopOrbLoopIfIdle(): ()
		for _, entry in ipairs(orbPool) do
			if entry.active then
				return
			end
		end
		if orbHeartbeat then
			orbHeartbeat:Disconnect()
			orbHeartbeat = nil
		end
	end

	local function _stepOrbs(dt: number): ()
		local character = _localPlayer.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local targetPos = if hrp and hrp:IsA("BasePart") then hrp.Position else nil

		for _, entry in ipairs(orbPool) do
			if entry.active then
				entry.elapsed += dt
				local tLocal = entry.elapsed - entry.stagger
				if tLocal < 0 then
					continue
				end

				if tLocal < POP_DURATION then
					local u = math.clamp(tLocal / POP_DURATION, 0, 1)
					local eased = 1 - (1 - u) * (1 - u)
					local pos = entry.origin:Lerp(entry.popApex, eased)
					entry.part.CFrame = CFrame.new(pos)
					local s = 0.45 + 0.35 * eased
					entry.part.Size = Vector3.new(s, s, s)
				else
					local arcU = math.clamp((tLocal - POP_DURATION) / ARC_DURATION, 0, 1)
					if arcU >= 1 or not targetPos then
						entry.active = false
						entry.part.Transparency = 1
						entry.part.CFrame = PARK_CF
						entry.light.Enabled = false
						if targetPos then
							FeedbackController.playOrbPickupChime(entry.idx)
						end
					else
						local eased = arcU * arcU
						local p0 = entry.popApex
						local p2 = targetPos
						local p1 = (p0 + p2) * 0.5 + entry.ctrlOffset
						local inv = 1 - eased
						local pos = (inv * inv) * p0 + (2 * inv * eased) * p1 + (eased * eased) * p2
						entry.part.CFrame = CFrame.new(pos)
						local s = 0.8 * (1 - 0.35 * eased)
						entry.part.Size = Vector3.new(s, s, s)
					end
				end
			end
		end

		_stopOrbLoopIfIdle()
	end

	local function _spawnLootOrbBurst(payload: unknown): ()
		local data = if type(payload) == "table" then payload :: { [string]: any } else {}
		local lowVfx = _isLowVfx()

		local character = _localPlayer.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local fallbackOrigin = if hrp and hrp:IsA("BasePart")
			then hrp.Position + Vector3.new(0, 2, 0)
			else Vector3.new(0, 10, 0)

		local origin = if typeof(data.position) == "Vector3"
			then data.position
			elseif typeof(data.origin) == "Vector3" then data.origin
			else fallbackOrigin

		local rawCount = if type(data.count) == "number" then math.floor(data.count) else 8
		local count = math.clamp(rawCount, 1, if lowVfx then 6 else MAX_LOOT_ORBS)

		local orbColor = Color3.fromRGB(255, 210, 75)
		if typeof(data.color) == "Color3" then
			orbColor = data.color
		elseif typeof(data.rarityColor) == "Color3" then
			orbColor = data.rarityColor
		elseif type(data.rarity) == "string" and RARITY_COLORS[data.rarity] then
			orbColor = RARITY_COLORS[data.rarity]
		end

		for i = 1, count do
			local entry = _getOrCreateOrb()
			entry.active = true
			entry.idx = i
			entry.elapsed = 0
			entry.stagger = (i - 1) * 0.025
			entry.origin = origin
			entry.popApex = origin
				+ Vector3.new(
					orbRng:NextNumber(-4.5, 4.5),
					orbRng:NextNumber(3.5, 6.5),
					orbRng:NextNumber(-4.5, 4.5)
				)
			entry.ctrlOffset = Vector3.new(
				orbRng:NextNumber(-5.0, 5.0),
				orbRng:NextNumber(3.0, 7.0),
				orbRng:NextNumber(-5.0, 5.0)
			)
			entry.part.Color = orbColor
			entry.part.Transparency = 0.08
			entry.part.CFrame = CFrame.new(origin)
			entry.part.Parent = _ensureVfxFolder()
			entry.light.Color = orbColor
			entry.light.Enabled = not lowVfx
		end

		if not orbHeartbeat then
			orbHeartbeat = RunService.Heartbeat:Connect(_stepOrbs)
		end
	end

	local function _connectLootOrbBurst(remote: Instance): ()
		if remote:IsA("RemoteEvent") then
			remote.OnClientEvent:Connect(_spawnLootOrbBurst)
		end
	end

	local getEventFn = (Remotes :: any).getEvent
	if type(getEventFn) == "function" then
		local ok, remote = pcall(getEventFn, "LootOrbBurst")
		if ok and typeof(remote) == "Instance" then
			_connectLootOrbBurst(remote)
		end
	else
		task.spawn(function()
			local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
			if not remotesFolder then
				return
			end
			local existing = remotesFolder:FindFirstChild("LootOrbBurst")
			if existing then
				_connectLootOrbBurst(existing)
			else
				remotesFolder.ChildAdded:Connect(function(child: Instance)
					if child.Name == "LootOrbBurst" then
						_connectLootOrbBurst(child)
					end
				end)
			end
		end)
	end
	(CombatVfxController :: any)._lootOrbDestroy = function(): ()
		if orbHeartbeat then
			orbHeartbeat:Disconnect()
			orbHeartbeat = nil
		end
		for i, entry in ipairs(orbPool) do
			entry.active = false
			if entry.part.Parent then
				entry.part:Destroy()
			end
			orbPool[i] = nil :: any
		end
		orbCursor = 0
	end
end)();
(function(): ()
	local MAX_BOSS_TELEGRAPHS = 8
	local IMPACT_DURATION = 0.45
	local PARK_CF = CFrame.new(0, -500, 0)
	local FLAT_ROT = CFrame.Angles(0, 0, math.rad(90))

	type BossTelegraphEntry = {
		outerRing: Part,
		fillDisc: Part,
		beam: Part,
		shockRing: Part,
		sparks: ParticleEmitter,
		active: boolean,
		impacted: boolean,
		isOrbital: boolean,
		origin: Vector3,
		radius: number,
		windupSec: number,
		elapsed: number,
		color: Color3,
	}

	local pool: { BossTelegraphEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _makeCylinder(name: string, parent: Instance): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Shape = Enum.PartType.Cylinder
		p.Material = Enum.Material.Neon
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CastShadow = false
		p.Transparency = 1
		p.Size = Vector3.new(0.3, 2, 2)
		p.CFrame = PARK_CF
		p.Parent = parent
		return p
	end

	local function _getOrCreateEntry(): BossTelegraphEntry
		if #pool < MAX_BOSS_TELEGRAPHS then
			local folder = _ensureVfxFolder()
			local outerRing = _makeCylinder("BossTelegraphOuterRing", folder)
			local fillDisc = _makeCylinder("BossTelegraphFillDisc", folder)
			local beam = _makeCylinder("BossTelegraphOrbitalBeam", folder)
			local shockRing = _makeCylinder("BossTelegraphShockRing", folder)

			local sparks = Instance.new("ParticleEmitter")
			sparks.Name = "BossTelegraphImpactSparks"
			sparks.Color =
				ColorSequence.new(Color3.fromRGB(255, 235, 160), Color3.fromRGB(255, 95, 45))
			sparks.LightEmission = 1
			sparks.SpreadAngle = Vector2.new(85, 85)
			sparks.Size = NumberSequence.new(0.45, 0.05)
			sparks.Transparency = NumberSequence.new(0.1, 1)
			sparks.Lifetime = NumberRange.new(0.28, 0.55)
			sparks.Speed = NumberRange.new(22, 46)
			sparks.Acceleration = Vector3.new(0, -35, 0)
			sparks.Rate = 0
			sparks.Parent = shockRing

			local entry: BossTelegraphEntry = {
				outerRing = outerRing,
				fillDisc = fillDisc,
				beam = beam,
				shockRing = shockRing,
				sparks = sparks,
				active = false,
				impacted = false,
				isOrbital = false,
				origin = Vector3.zero,
				radius = 12,
				windupSec = 1.8,
				elapsed = 0,
				color = Color3.fromRGB(255, 80, 50),
			}
			table.insert(pool, entry)
			return entry
		end

		cursor = (cursor % MAX_BOSS_TELEGRAPHS) + 1
		return pool[cursor]
	end

	local function _parkEntry(entry: BossTelegraphEntry): ()
		entry.active = false
		entry.outerRing.Transparency = 1
		entry.outerRing.CFrame = PARK_CF
		entry.fillDisc.Transparency = 1
		entry.fillDisc.CFrame = PARK_CF
		entry.beam.Transparency = 1
		entry.beam.CFrame = PARK_CF
		entry.shockRing.Transparency = 1
		entry.shockRing.CFrame = PARK_CF
	end

	local function _stepTelegraphs(dt: number): ()
		local anyActive = false
		for _, entry in ipairs(pool) do
			if not entry.active then
				continue
			end
			anyActive = true
			entry.elapsed += dt
			local baseCF = CFrame.new(entry.origin + Vector3.new(0, 0.25, 0)) * FLAT_ROT

			if entry.elapsed < entry.windupSec then
				local u = math.clamp(entry.elapsed / math.max(0.1, entry.windupSec), 0, 1)
				local pulse = 0.22 + 0.26 * math.abs(math.sin(entry.elapsed * 9))
				local diam = entry.radius * 2
				entry.outerRing.Size = Vector3.new(0.25, diam, diam)
				entry.outerRing.CFrame = baseCF
				entry.outerRing.Transparency = pulse

				local fillDiam = math.max(0.5, diam * u)
				entry.fillDisc.Size = Vector3.new(0.16, fillDiam, fillDiam)
				entry.fillDisc.CFrame = CFrame.new(entry.origin + Vector3.new(0, 0.3, 0)) * FLAT_ROT
				entry.fillDisc.Transparency = 0.72 - 0.35 * u

				if entry.isOrbital then
					local beamWidth = if u > 0.75 then 3.2 else 1.4
					entry.beam.Size = Vector3.new(160, beamWidth, beamWidth)
					entry.beam.CFrame = CFrame.new(entry.origin + Vector3.new(0, 80, 0)) * FLAT_ROT
					entry.beam.Transparency = if u > 0.75 then 0.25 else 0.65
				end
			else
				if not entry.impacted then
					entry.impacted = true
					entry.outerRing.Transparency = 1
					entry.fillDisc.Transparency = 1
					if not _isLowVfx() then
						entry.sparks:Emit(if entry.isOrbital then 14 else 20)
					end
					FeedbackController.shake(if entry.isOrbital then 0.45 else 0.75, 0.35)
				end

				local impactElapsed = entry.elapsed - entry.windupSec
				if impactElapsed >= IMPACT_DURATION then
					_parkEntry(entry)
				else
					local iu = math.clamp(impactElapsed / IMPACT_DURATION, 0, 1)
					local eased = 1 - (1 - iu) * (1 - iu)
					local shockDiam = entry.radius * (0.5 + 2.1 * eased)
					entry.shockRing.Size = Vector3.new(0.35, shockDiam, shockDiam)
					entry.shockRing.CFrame = baseCF
					entry.shockRing.Transparency = 0.15 + 0.85 * iu
					if entry.isOrbital then
						local beamWidth = math.max(0.2, 5.5 * (1 - iu))
						entry.beam.Size = Vector3.new(160, beamWidth, beamWidth)
						entry.beam.CFrame = CFrame.new(entry.origin + Vector3.new(0, 80, 0))
							* FLAT_ROT
						entry.beam.Transparency = 0.1 + 0.9 * iu
					end
				end
			end
		end

		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _spawnTelegraphZone(
		pos: Vector3,
		radius: number,
		windupSec: number,
		isOrbital: boolean,
		color: Color3
	): ()
		local entry = _getOrCreateEntry()
		entry.active = true
		entry.impacted = false
		entry.isOrbital = isOrbital
		entry.origin = pos
		entry.radius = math.max(3, radius)
		entry.windupSec = math.max(0.2, windupSec)
		entry.elapsed = 0
		entry.color = color

		entry.outerRing.Color = color
		entry.fillDisc.Color = color:Lerp(Color3.new(1, 1, 1), 0.25)
		entry.beam.Color = Color3.fromRGB(115, 235, 255)
		entry.shockRing.Color = color
		entry.sparks.Color = ColorSequence.new(Color3.fromRGB(255, 245, 200), color)

		local folder = _ensureVfxFolder()
		entry.outerRing.Parent = folder
		entry.fillDisc.Parent = folder
		entry.beam.Parent = folder
		entry.shockRing.Parent = folder

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepTelegraphs)
		end
	end

	local function _handleBossTelegraphFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		local kind = if type(data.kind) == "string" then data.kind else "MoltenSlagSlam"
		local isOrbital = kind == "OrbitalArcBarrage"
		local windupSec = if type(data.windupSec) == "number"
			then data.windupSec
			elseif type(data.duration) == "number" then data.duration
			else 1.8
		local radius = if type(data.radius) == "number" then data.radius else 16
		local color = if typeof(data.accentColor) == "Color3"
			then data.accentColor
			elseif kind == "OrbitalArcBarrage" then Color3.fromRGB(90, 225, 255)
			elseif kind == "AbyssalCorePulse" then Color3.fromRGB(190, 85, 255)
			else Color3.fromRGB(255, 105, 45)

		if type(data.positions) == "table" and #data.positions > 0 then
			for _, pos in ipairs(data.positions) do
				if typeof(pos) == "Vector3" then
					_spawnTelegraphZone(pos, radius, windupSec, isOrbital, color)
				end
			end
		else
			local pos = if typeof(data.origin) == "Vector3"
				then data.origin
				elseif typeof(data.position) == "Vector3" then data.position
				elseif typeof(data.targetPos) == "Vector3" then data.targetPos
				else nil
			if pos then
				_spawnTelegraphZone(pos, radius, windupSec, isOrbital, color)
			end
		end
	end

	local function _connectRemote(remote: Instance): ()
		if remote:IsA("RemoteEvent") then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = remote.OnClientEvent:Connect(_handleBossTelegraphFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("BossTelegraphFx")
		if existing then
			_connectRemote(existing)
		else
			childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
				if child.Name == "BossTelegraphFx" then
					_connectRemote(child)
				end
			end)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(pool) do
			_parkEntry(entry)
			if entry.outerRing.Parent then
				entry.outerRing:Destroy()
			end
			if entry.fillDisc.Parent then
				entry.fillDisc:Destroy()
			end
			if entry.beam.Parent then
				entry.beam:Destroy()
			end
			if entry.shockRing.Parent then
				entry.shockRing:Destroy()
			end
			pool[i] = nil :: any
		end
	end)
end)();
(function(): ()
	local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
	local PARK_CF = CFrame.new(0, -500, 0)
	local FLAT_ROT = CFrame.Angles(0, 0, math.rad(90))
	local PILLAR_HEIGHT = 220

	local outerPillar: Part? = nil
	local innerPillar: Part? = nil
	local baseRing: Part? = nil
	local heartbeatConn: RBXScriptConnection? = nil
	local cachedDockIndex = 0
	local pulseElapsed = 0

	local function _findDockPos(dockIndex: number): Vector3?
		if dockIndex <= 0 then
			return nil
		end
		local dockName = "Dock_" .. tostring(dockIndex)
		local arena = Workspace:FindFirstChild("ScrapTitanArena")
		local dockObj = if arena
			then arena:FindFirstChild(dockName)
			else Workspace:FindFirstChild(dockName)
		if dockObj then
			if dockObj:IsA("Model") then
				return dockObj:GetPivot().Position
			elseif dockObj:IsA("BasePart") then
				return dockObj.Position
			end
		end
		local ang = TitanConfig.dockAngle(dockIndex)
		return Vector3.new(
			math.cos(ang) * TitanConfig.DOCK_RADIUS,
			TitanConfig.DOCK_HEIGHT,
			math.sin(ang) * TitanConfig.DOCK_RADIUS
		)
	end

	local function _ensureBeaconParts(): (Part, Part, Part)
		if outerPillar and innerPillar and baseRing and outerPillar.Parent then
			return outerPillar, innerPillar, baseRing
		end
		local folder = _ensureVfxFolder()

		local outer = Instance.new("Part")
		outer.Name = "DockExtractionBeaconOuter"
		outer.Shape = Enum.PartType.Cylinder
		outer.Material = Enum.Material.Neon
		outer.Color = Color3.fromRGB(0, 235, 255)
		outer.Size = Vector3.new(PILLAR_HEIGHT, 3, 3)
		outer.Anchored = true
		outer.CanCollide = false
		outer.CanQuery = false
		outer.CastShadow = false
		outer.Transparency = 1
		outer.CFrame = PARK_CF
		outer.Parent = folder

		local inner = Instance.new("Part")
		inner.Name = "DockExtractionBeaconInner"
		inner.Shape = Enum.PartType.Cylinder
		inner.Material = Enum.Material.Neon
		inner.Color = Color3.fromRGB(255, 215, 75)
		inner.Size = Vector3.new(PILLAR_HEIGHT, 1.2, 1.2)
		inner.Anchored = true
		inner.CanCollide = false
		inner.CanQuery = false
		inner.CastShadow = false
		inner.Transparency = 1
		inner.CFrame = PARK_CF
		inner.Parent = folder

		local ring = Instance.new("Part")
		ring.Name = "DockExtractionBeaconRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Color = Color3.fromRGB(255, 215, 75)
		ring.Size = Vector3.new(0.4, 16, 16)
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CastShadow = false
		ring.Transparency = 1
		ring.CFrame = PARK_CF
		ring.Parent = folder

		outerPillar = outer
		innerPillar = inner
		baseRing = ring
		return outer, inner, ring
	end

	local function _hideBeacon(): ()
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if outerPillar then
			outerPillar.Transparency = 1
			outerPillar.CFrame = PARK_CF
		end
		if innerPillar then
			innerPillar.Transparency = 1
			innerPillar.CFrame = PARK_CF
		end
		if baseRing then
			baseRing.Transparency = 1
			baseRing.CFrame = PARK_CF
		end
	end

	local function _refreshBeacon(): ()
		local carrying = _localPlayer:GetAttribute("CarryingCore") == true
		local dockAttr = _localPlayer:GetAttribute("DockIndex")
		local dockIdx = if type(dockAttr) == "number" and dockAttr > 0
			then dockAttr
			else cachedDockIndex
		local dockPos = if carrying then _findDockPos(dockIdx) else nil
		if not carrying or not dockPos then
			_hideBeacon()
			return
		end

		local outer, inner, ring = _ensureBeaconParts()
		local pillarCF = CFrame.new(dockPos + Vector3.new(0, PILLAR_HEIGHT * 0.5, 0)) * FLAT_ROT
		outer.CFrame = pillarCF
		inner.CFrame = pillarCF
		ring.CFrame = CFrame.new(dockPos + Vector3.new(0, 0.35, 0)) * FLAT_ROT

		if not heartbeatConn then
			pulseElapsed = 0
			heartbeatConn = RunService.Heartbeat:Connect(function(dt: number)
				pulseElapsed += dt
				local lowVfx = _isLowVfx()
				local wave = 0.5 + 0.5 * math.sin(pulseElapsed * 4.5)
				-- der Strahl zeigt den Weg; am Dock selbst verdeckte er Sockel und Schilder
				local character = _localPlayer.Character
				local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
				local near = false
				if root and root:IsA("BasePart") then
					local flat = (root.Position - inner.Position) * Vector3.new(1, 0, 1)
					near = flat.Magnitude < 45
				end
				outer.Transparency = if near then 1 elseif lowVfx then 0.7 else 0.55 + 0.2 * wave
				inner.Transparency = if near
					then 1
					elseif lowVfx then 0.4
					else 0.2 + 0.2 * (1 - wave)
				local ringScale = 14 + 5 * wave
				ring.Size = Vector3.new(0.4, ringScale, ringScale)
				ring.Transparency = if near then 1 else 0.25 + 0.35 * wave
			end)
		end
	end

	local carryingConn =
		_localPlayer:GetAttributeChangedSignal("CarryingCore"):Connect(_refreshBeacon)
	local dockAttrConn = _localPlayer:GetAttributeChangedSignal("DockIndex"):Connect(_refreshBeacon)
	local stateConn = Remotes.get("StateSync").OnClientEvent
		:Connect(function(payload: Remotes.PlayerStatePayload)
			if type(payload.dockIndex) == "number" and payload.dockIndex ~= cachedDockIndex then
				cachedDockIndex = payload.dockIndex
				if _localPlayer:GetAttribute("CarryingCore") == true then
					_refreshBeacon()
				end
			end
		end)

	_refreshBeacon()

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		carryingConn:Disconnect()
		dockAttrConn:Disconnect()
		stateConn:Disconnect()
		_hideBeacon()
		if outerPillar and outerPillar.Parent then
			outerPillar:Destroy()
		end
		if innerPillar and innerPillar.Parent then
			innerPillar:Destroy()
		end
		if baseRing and baseRing.Parent then
			baseRing:Destroy()
		end
		outerPillar = nil
		innerPillar = nil
		baseRing = nil
	end)
end)();
(function(): ()
	local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
	local MAX_CELEBRATION_RINGS = 12
	local RING_DURATION = 0.68
	local PARK_CF = CFrame.new(0, -500, 0)
	local FLAT_ROT = CFrame.Angles(0, 0, math.rad(90))
	local CELEBRATION_COLORS: { Color3 } = {
		Color3.fromRGB(255, 215, 75),
		Color3.fromRGB(0, 240, 255),
		Color3.fromRGB(220, 95, 255),
		Color3.fromRGB(115, 255, 165),
	}

	type CelebrationEntry = {
		ring: Part,
		sparks: ParticleEmitter,
		active: boolean,
		elapsed: number,
		stagger: number,
		emitted: boolean,
		origin: Vector3,
		maxRadius: number,
		color: Color3,
	}

	local pool: { CelebrationEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local hypeConn: RBXScriptConnection? = nil
	local extractConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _getOrCreateEntry(): CelebrationEntry
		if #pool < MAX_CELEBRATION_RINGS then
			local ring = Instance.new("Part")
			ring.Name = "CelebrationBurstRing"
			ring.Shape = Enum.PartType.Cylinder
			ring.Material = Enum.Material.Neon
			ring.Anchored = true
			ring.CanCollide = false
			ring.CanQuery = false
			ring.CastShadow = false
			ring.Transparency = 1
			ring.Size = Vector3.new(0.4, 2, 2)
			ring.CFrame = PARK_CF
			ring.Parent = _ensureVfxFolder()

			local sparks = Instance.new("ParticleEmitter")
			sparks.Name = "CelebrationFireworkSparks"
			sparks.LightEmission = 1
			sparks.SpreadAngle = Vector2.new(180, 180)
			sparks.Size = NumberSequence.new(0.42, 0.05)
			sparks.Transparency = NumberSequence.new(0.05, 1)
			sparks.Lifetime = NumberRange.new(0.4, 0.75)
			sparks.Speed = NumberRange.new(18, 42)
			sparks.Acceleration = Vector3.new(0, -28, 0)
			sparks.Rate = 0
			sparks.Parent = ring

			local entry: CelebrationEntry = {
				ring = ring,
				sparks = sparks,
				active = false,
				elapsed = 0,
				stagger = 0,
				emitted = false,
				origin = Vector3.zero,
				maxRadius = 18,
				color = CELEBRATION_COLORS[1],
			}
			table.insert(pool, entry)
			return entry
		end

		cursor = (cursor % MAX_CELEBRATION_RINGS) + 1
		return pool[cursor]
	end

	local function _stepCelebrations(dt: number): ()
		local anyActive = false
		for _, entry in ipairs(pool) do
			if not entry.active then
				continue
			end
			anyActive = true
			entry.elapsed += dt
			local tLocal = entry.elapsed - entry.stagger
			if tLocal < 0 then
				continue
			end
			if not entry.emitted then
				entry.emitted = true
				if not _isLowVfx() then
					entry.sparks:Emit(16)
				end
			end
			if tLocal >= RING_DURATION then
				entry.active = false
				entry.ring.Transparency = 1
				entry.ring.CFrame = PARK_CF
			else
				local u = math.clamp(tLocal / RING_DURATION, 0, 1)
				local eased = 1 - (1 - u) * (1 - u)
				local diam = 2 + entry.maxRadius * 2 * eased
				entry.ring.Size = Vector3.new(0.35, diam, diam)
				entry.ring.CFrame = CFrame.new(entry.origin + Vector3.new(0, 6 * eased, 0))
					* FLAT_ROT
				entry.ring.Transparency = 0.15 + 0.85 * u
			end
		end

		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _resolveCelebrationOrigin(data: { [string]: any }): Vector3
		if typeof(data.position) == "Vector3" then
			return data.position
		end
		if type(data.dockIndex) == "number" and data.dockIndex > 0 then
			local ang = TitanConfig.dockAngle(data.dockIndex)
			return Vector3.new(
				math.cos(ang) * TitanConfig.DOCK_RADIUS,
				TitanConfig.DOCK_HEIGHT + 4,
				math.sin(ang) * TitanConfig.DOCK_RADIUS
			)
		end
		local character = _localPlayer.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			return hrp.Position + Vector3.new(0, 5, 0)
		end
		return Vector3.new(0, 14, 0)
	end

	local function _spawnCelebrationBurst(payload: unknown): ()
		local data = if type(payload) == "table" then payload :: { [string]: any } else {}
		local origin = _resolveCelebrationOrigin(data)
		local lowVfx = _isLowVfx()
		local ringCount = if lowVfx then 1 else 3
		local folder = _ensureVfxFolder()

		for i = 1, ringCount do
			local entry = _getOrCreateEntry()
			local col = if typeof(data.accentColor) == "Color3" and i == 1
				then data.accentColor
				else CELEBRATION_COLORS[((i - 1) % #CELEBRATION_COLORS) + 1]
			entry.active = true
			entry.elapsed = 0
			entry.stagger = (i - 1) * 0.11
			entry.emitted = false
			entry.origin = origin + Vector3.new(0, (i - 1) * 3.5, 0)
			entry.maxRadius = 14 + (i - 1) * 5
			entry.color = col
			entry.ring.Color = col
			entry.ring.Parent = folder
			entry.sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), col)
		end

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepCelebrations)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not remote:IsA("RemoteEvent") then
			return
		end
		if remote.Name == "HangarHypeFx" then
			if hypeConn then
				hypeConn:Disconnect()
			end
			hypeConn = remote.OnClientEvent:Connect(_spawnCelebrationBurst)
		elseif remote.Name == "CoreExtractionCelebration" then
			if extractConn then
				extractConn:Disconnect()
			end
			extractConn = remote.OnClientEvent:Connect(_spawnCelebrationBurst)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		for _, name in ipairs({ "HangarHypeFx", "CoreExtractionCelebration" }) do
			local existing = remotesFolder:FindFirstChild(name)
			if existing then
				_connectRemote(existing)
			end
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "HangarHypeFx" or child.Name == "CoreExtractionCelebration" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if hypeConn then
			hypeConn:Disconnect()
			hypeConn = nil
		end
		if extractConn then
			extractConn:Disconnect()
			extractConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(pool) do
			entry.active = false
			if entry.ring.Parent then
				entry.ring:Destroy()
			end
			pool[i] = nil :: any
		end
	end)
end)();
(function(): ()
	local MAX_TELEPORT_RINGS = 8
	local MAX_MVP_RINGS = 6
	local TELEPORT_DURATION = 0.62
	local MVP_DURATION = 0.78
	local PARK_CF = CFrame.new(0, -500, 0)
	local FLAT_ROT = CFrame.Angles(0, 0, math.rad(90))
	local CYAN_COLOR = Color3.fromRGB(0, 235, 255)
	local GOLD_COLOR = Color3.fromRGB(255, 215, 75)

	type RingBurstEntry = {
		ring: Part,
		sparks: ParticleEmitter,
		active: boolean,
		elapsed: number,
		duration: number,
		stagger: number,
		emitted: boolean,
		origin: Vector3,
		maxRadius: number,
		riseHeight: number,
		color: Color3,
	}

	local teleportPool: { RingBurstEntry } = {}
	local mvpPool: { RingBurstEntry } = {}
	local teleportCursor = 0
	local mvpCursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local fastTravelConn: RBXScriptConnection? = nil
	local mvpConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _createRingEntry(name: string, sparkName: string): RingBurstEntry
		local ring = Instance.new("Part")
		ring.Name = name
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CastShadow = false
		ring.Transparency = 1
		ring.Size = Vector3.new(0.45, 4, 4)
		ring.CFrame = PARK_CF
		ring.Parent = _ensureVfxFolder()

		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = sparkName
		sparks.LightEmission = 1
		sparks.SpreadAngle = Vector2.new(180, 180)
		sparks.Size = NumberSequence.new(0.38, 0.04)
		sparks.Transparency = NumberSequence.new(0.05, 1)
		sparks.Lifetime = NumberRange.new(0.35, 0.68)
		sparks.Speed = NumberRange.new(14, 34)
		sparks.Acceleration = Vector3.new(0, 18, 0)
		sparks.Rate = 0
		sparks.Parent = ring

		return {
			ring = ring,
			sparks = sparks,
			active = false,
			elapsed = 0,
			duration = TELEPORT_DURATION,
			stagger = 0,
			emitted = false,
			origin = Vector3.zero,
			maxRadius = 10,
			riseHeight = 9,
			color = CYAN_COLOR,
		}
	end

	local function _getTeleportEntry(): RingBurstEntry
		if #teleportPool < MAX_TELEPORT_RINGS then
			local entry = _createRingEntry("FastTravelTeleportRing", "FastTravelSparkBurst")
			table.insert(teleportPool, entry)
			return entry
		end
		teleportCursor = (teleportCursor % MAX_TELEPORT_RINGS) + 1
		return teleportPool[teleportCursor]
	end

	local function _getMvpEntry(): RingBurstEntry
		if #mvpPool < MAX_MVP_RINGS then
			local entry = _createRingEntry("RaidMvpBurstRing", "RaidMvpGoldenSparks")
			table.insert(mvpPool, entry)
			return entry
		end
		mvpCursor = (mvpCursor % MAX_MVP_RINGS) + 1
		return mvpPool[mvpCursor]
	end

	local function _stepPool(poolList: { RingBurstEntry }, dt: number): boolean
		local anyActive = false
		for _, entry in ipairs(poolList) do
			if not entry.active then
				continue
			end
			anyActive = true
			entry.elapsed += dt
			local tLocal = entry.elapsed - entry.stagger
			if tLocal < 0 then
				continue
			end
			if not entry.emitted then
				entry.emitted = true
				if not _isLowVfx() then
					entry.sparks:Emit(16)
				end
			end
			if tLocal >= entry.duration then
				entry.active = false
				entry.ring.Transparency = 1
				entry.ring.CFrame = PARK_CF
			else
				local u = math.clamp(tLocal / entry.duration, 0, 1)
				local eased = 1 - (1 - u) * (1 - u)
				local diam = 3 + entry.maxRadius * 2 * eased
				entry.ring.Size = Vector3.new(0.4, diam, diam)
				entry.ring.CFrame = CFrame.new(
					entry.origin + Vector3.new(0, entry.riseHeight * eased, 0)
				) * FLAT_ROT
				entry.ring.Transparency = 0.12 + 0.88 * u
			end
		end
		return anyActive
	end

	local function _stepAll(dt: number): ()
		local a = _stepPool(teleportPool, dt)
		local b = _stepPool(mvpPool, dt)
		if not a and not b and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _resolvePlayerOrigin(): Vector3
		local character = _localPlayer.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			return hrp.Position
		end
		return Vector3.new(0, 12, 0)
	end

	local function _spawnTeleportRingAt(pos: Vector3, color: Color3, stagger: number): ()
		local folder = _ensureVfxFolder()
		local entry = _getTeleportEntry()
		entry.active = true
		entry.elapsed = 0
		entry.duration = TELEPORT_DURATION
		entry.stagger = stagger
		entry.emitted = false
		entry.origin = pos - Vector3.new(0, 1.5, 0)
		entry.maxRadius = 7.5
		entry.riseHeight = 10
		entry.color = color
		entry.ring.Color = color
		entry.ring.Parent = folder
		entry.sparks.Color = ColorSequence.new(CYAN_COLOR, GOLD_COLOR)
	end

	local function _handleFastTravelFx(payload: unknown): ()
		local data = if type(payload) == "table" then payload :: { [string]: any } else {}
		local lowVfx = _isLowVfx()
		local fromPos = if typeof(data.fromPos) == "Vector3"
			then data.fromPos
			elseif typeof(data.origin) == "Vector3" then data.origin
			else nil
		local toPos = if typeof(data.toPos) == "Vector3"
			then data.toPos
			elseif typeof(data.position) == "Vector3" then data.position
			elseif typeof(data.targetPos) == "Vector3" then data.targetPos
			else nil

		if fromPos then
			_spawnTeleportRingAt(fromPos, CYAN_COLOR, 0)
			if not lowVfx then
				_spawnTeleportRingAt(fromPos, GOLD_COLOR, 0.08)
			end
		end
		local destPos = toPos or _resolvePlayerOrigin()
		_spawnTeleportRingAt(destPos, GOLD_COLOR, 0)
		if not lowVfx then
			_spawnTeleportRingAt(destPos, CYAN_COLOR, 0.09)
		end

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepAll)
		end
	end

	local function _handleRaidMvpBanner(_payload: unknown): ()
		local lowVfx = _isLowVfx()
		local origin = _resolvePlayerOrigin() + Vector3.new(0, 1.5, 0)
		local folder = _ensureVfxFolder()
		local ringCount = if lowVfx then 1 else 2

		for i = 1, ringCount do
			local entry = _getMvpEntry()
			local col = if i == 1 then GOLD_COLOR else Color3.fromRGB(255, 240, 155)
			entry.active = true
			entry.elapsed = 0
			entry.duration = MVP_DURATION
			entry.stagger = (i - 1) * 0.12
			entry.emitted = false
			entry.origin = origin + Vector3.new(0, (i - 1) * 2.5, 0)
			entry.maxRadius = 11 + (i - 1) * 4
			entry.riseHeight = 7.5
			entry.color = col
			entry.ring.Color = col
			entry.ring.Parent = folder
			entry.sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), GOLD_COLOR)
		end

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepAll)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not remote:IsA("RemoteEvent") then
			return
		end
		if remote.Name == "FastTravelFx" then
			if fastTravelConn then
				fastTravelConn:Disconnect()
			end
			fastTravelConn = remote.OnClientEvent:Connect(_handleFastTravelFx)
		elseif remote.Name == "RaidMvpBanner" then
			if mvpConn then
				mvpConn:Disconnect()
			end
			mvpConn = remote.OnClientEvent:Connect(_handleRaidMvpBanner)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		for _, name in ipairs({ "FastTravelFx", "RaidMvpBanner" }) do
			local existing = remotesFolder:FindFirstChild(name)
			if existing then
				_connectRemote(existing)
			end
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "FastTravelFx" or child.Name == "RaidMvpBanner" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if fastTravelConn then
			fastTravelConn:Disconnect()
			fastTravelConn = nil
		end
		if mvpConn then
			mvpConn:Disconnect()
			mvpConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(teleportPool) do
			entry.active = false
			if entry.ring.Parent then
				entry.ring:Destroy()
			end
			teleportPool[i] = nil :: any
		end
		for i, entry in ipairs(mvpPool) do
			entry.active = false
			if entry.ring.Parent then
				entry.ring:Destroy()
			end
			mvpPool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 61/62: CutterBeamFx (MAX_CUTTER_BEAMS = 12)
(function(): ()
	local MAX_CUTTER_BEAMS = 12
	local BEAM_DURATION = 0.2

	type CutterBeamEntry = {
		active: boolean,
		elapsed: number,
		duration: number,
		baseBrightness: number,
		hitPart: Part,
		att1: Attachment,
		outerBeam: Beam,
		coreBeam: Beam,
		light: PointLight,
		sparks: ParticleEmitter,
	}

	local beamPool: { CutterBeamEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil
	local charAddedConn: RBXScriptConnection? = nil
	local fovTweenIn: Tween? = nil
	local fovTweenOut: Tween? = nil

	local function _makeEntry(idx: number): CutterBeamEntry
		local hitPart = Instance.new("Part")
		hitPart.Name = "CutterBeamHit_" .. tostring(idx)
		hitPart.Size = Vector3.new(0.3, 0.3, 0.3)
		hitPart.Anchored = true
		hitPart.CanCollide = false
		hitPart.CanQuery = false
		hitPart.Transparency = 1

		local att1 = Instance.new("Attachment")
		att1.Name = "BeamHitAtt"
		att1.Parent = hitPart

		local outerBeam = Instance.new("Beam")
		outerBeam.Name = "CutterOuterBeam"
		outerBeam.Attachment1 = att1
		outerBeam.LightEmission = 1
		outerBeam.FaceCamera = true
		outerBeam.Transparency = NumberSequence.new(0.15)
		outerBeam.Enabled = false
		outerBeam.Parent = hitPart

		local coreBeam = Instance.new("Beam")
		coreBeam.Name = "CutterCoreBeam"
		coreBeam.Attachment1 = att1
		coreBeam.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		coreBeam.LightEmission = 1
		coreBeam.FaceCamera = true
		coreBeam.Enabled = false
		coreBeam.Parent = hitPart

		local light = Instance.new("PointLight")
		light.Range = 14
		light.Brightness = 0
		light.Enabled = false
		light.Parent = hitPart

		local sparks = Instance.new("ParticleEmitter")
		sparks.LightEmission = 1
		sparks.Size = NumberSequence.new(0.24, 0.03)
		sparks.Lifetime = NumberRange.new(0.14, 0.28)
		sparks.Speed = NumberRange.new(10, 24)
		sparks.SpreadAngle = Vector2.new(80, 80)
		sparks.Acceleration = Vector3.new(0, -30, 0)
		sparks.Rate = 0
		sparks.Parent = hitPart

		return {
			active = false,
			elapsed = 0,
			duration = BEAM_DURATION,
			baseBrightness = 2.0,
			hitPart = hitPart,
			att1 = att1,
			outerBeam = outerBeam,
			coreBeam = coreBeam,
			light = light,
			sparks = sparks,
		}
	end

	local function _getBeamEntry(): CutterBeamEntry
		for _, entry in ipairs(beamPool) do
			if not entry.active then
				return entry
			end
		end
		if #beamPool < MAX_CUTTER_BEAMS then
			local entry = _makeEntry(#beamPool + 1)
			table.insert(beamPool, entry)
			return entry
		end
		cursor = (cursor % #beamPool) + 1
		return beamPool[cursor]
	end

	local function _resolveNozzleAttachment(player: Player): Attachment?
		local char = player.Character
		if not char then
			return nil
		end
		local exoRig = char:FindFirstChild("ExoCutterRig")
		if exoRig then
			local att = exoRig:FindFirstChild("CutterNozzleAttachment", true)
			if att and att:IsA("Attachment") then
				return att
			end
		end
		local equipped = char:FindFirstChild("EquippedCutter")
		if equipped then
			local att = equipped:FindFirstChild("NozzleAttachment", true)
			if att and att:IsA("Attachment") then
				return att
			end
		end
		local fallbackPart = char:FindFirstChild("RightHand")
			or char:FindFirstChild("Right Arm")
			or char:FindFirstChild("HumanoidRootPart")
		if fallbackPart and fallbackPart:IsA("BasePart") then
			local existing = fallbackPart:FindFirstChild("FallbackBeamNozzleAtt")
			if existing and existing:IsA("Attachment") then
				return existing
			end
			local att = Instance.new("Attachment")
			att.Name = "FallbackBeamNozzleAtt"
			att.Parent = fallbackPart
			return att
		end
		return nil
	end

	local function _triggerFovKick(): ()
		if _localPlayer:GetAttribute("DisableCameraShake") == true or _isLowVfx() then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		if fovTweenIn then
			fovTweenIn:Cancel()
			fovTweenIn = nil
		end
		if fovTweenOut then
			fovTweenOut:Cancel()
			fovTweenOut = nil
		end
		local targetFov = DEFAULT_FOV + 2.2
		local tIn = TweenService:Create(
			camera,
			TweenInfo.new(0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FieldOfView = targetFov }
		)
		local tOut = TweenService:Create(
			camera,
			TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FieldOfView = DEFAULT_FOV }
		)
		fovTweenIn = tIn
		fovTweenOut = tOut
		tIn.Completed:Connect(function()
			if fovTweenOut == tOut then
				tOut:Play()
			end
		end)
		tIn:Play()
	end

	local function _stepBeams(dt: number): ()
		local anyActive = false
		for _, entry in ipairs(beamPool) do
			if entry.active then
				entry.elapsed += dt
				local u = math.clamp(entry.elapsed / entry.duration, 0, 1)
				if u >= 1 then
					entry.active = false
					entry.outerBeam.Enabled = false
					entry.coreBeam.Enabled = false
					entry.outerBeam.Attachment0 = nil
					entry.coreBeam.Attachment0 = nil
					entry.light.Enabled = false
					entry.hitPart.Parent = nil
				else
					anyActive = true
					entry.light.Brightness = entry.baseBrightness * (1 - u)
				end
			end
		end
		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _handleCutterBeamFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		local drone = if typeof(data.drone) == "Instance" and data.drone:IsA("BasePart")
			then data.drone
			else nil
		-- Den eigenen Schneidstrahl zeichnet NEW_CUT selbst, den Drohnenstrahl nicht
		if
			not drone
			and require(game:GetService("ReplicatedStorage").Shared.config.FeatureFlags).NEW_CUT
		then
			return
		end
		local cutterPlayer = data.cutterPlayer
		local targetPos = data.targetPos
		if typeof(cutterPlayer) ~= "Instance" or not cutterPlayer:IsA("Player") then
			return
		end
		if typeof(targetPos) ~= "Vector3" then
			return
		end

		local beamColor = if data.golden == true
			then Color3.fromRGB(255, 205, 70)
			elseif typeof(data.beamColor) == "Color3" then data.beamColor
			else Color3.fromRGB(255, 168, 46)
		local tier = if type(data.tier) == "number" then math.clamp(data.tier, 1, 4) else 1
		local isCrit = data.isCrit == true
		local lowVfx = _isLowVfx()

		local folder = _ensureVfxFolder()
		local entry = _getBeamEntry()
		local att0: Attachment?
		if drone then
			local nozzle = drone:FindFirstChild("BeamNozzle") :: Attachment?
			if not nozzle then
				nozzle = Instance.new("Attachment")
				nozzle.Name = "BeamNozzle"
				nozzle.Parent = drone
			end
			att0 = nozzle
		else
			att0 = _resolveNozzleAttachment(cutterPlayer)
		end

		entry.active = true
		entry.elapsed = 0
		entry.duration = BEAM_DURATION
		entry.baseBrightness = if isCrit then 3.2 else 2.0
		entry.hitPart.Position = targetPos
		entry.hitPart.Parent = folder

		local widthBoost = 0.04 * (tier - 1) + (if isCrit then 0.08 else 0)
		entry.outerBeam.Color = ColorSequence.new(beamColor)
		entry.outerBeam.Width0 = 0.2 + widthBoost
		entry.outerBeam.Width1 = 0.36 + widthBoost
		entry.coreBeam.Width0 = 0.07 + widthBoost * 0.3
		entry.coreBeam.Width1 = 0.12 + widthBoost * 0.3

		if att0 then
			entry.outerBeam.Attachment0 = att0
			entry.coreBeam.Attachment0 = att0
			entry.outerBeam.Enabled = true
			entry.coreBeam.Enabled = true
		else
			entry.outerBeam.Enabled = false
			entry.coreBeam.Enabled = false
		end

		entry.light.Color = beamColor
		entry.light.Brightness = entry.baseBrightness
		entry.light.Enabled = true

		entry.sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), beamColor)
		entry.sparks:Emit(if lowVfx then 6 elseif isCrit then 18 else 11)

		if cutterPlayer == _localPlayer and not drone then
			_triggerFovKick()
		end

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepBeams)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) then
			return
		end
		if remote.Name == "CutterBeamFx" then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = (remote :: RemoteEvent).OnClientEvent:Connect(_handleCutterBeamFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("CutterBeamFx")
		if existing then
			_connectRemote(existing)
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "CutterBeamFx" then
				_connectRemote(child)
			end
		end)
	end)

	charAddedConn = _localPlayer.CharacterAdded:Connect(function()
		if fovTweenIn then
			fovTweenIn:Cancel()
			fovTweenIn = nil
		end
		if fovTweenOut then
			fovTweenOut:Cancel()
			fovTweenOut = nil
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		if charAddedConn then
			charAddedConn:Disconnect()
			charAddedConn = nil
		end
		for i, entry in ipairs(beamPool) do
			entry.active = false
			if entry.hitPart.Parent then
				entry.hitPart:Destroy()
			end
			beamPool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 61/62: DroneFusionFx (MAX_DRONE_FUSION_RINGS = 8)
(function(): ()
	local MAX_DRONE_FUSION_RINGS = 8
	local FUSION_RING_DURATION = 0.68
	local FLAT_ROT = CFrame.Angles(0, 0, math.rad(90))

	type FusionRingEntry = {
		active: boolean,
		elapsed: number,
		duration: number,
		stagger: number,
		emitted: boolean,
		origin: Vector3,
		maxRadius: number,
		ring: Part,
		light: PointLight,
		sparks: ParticleEmitter,
	}

	local fusionPool: { FusionRingEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _makeEntry(idx: number): FusionRingEntry
		local ring = Instance.new("Part")
		ring.Name = "DroneFusionRing_" .. tostring(idx)
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.Size = Vector3.new(0.35, 2, 2)

		local light = Instance.new("PointLight")
		light.Range = 18
		light.Brightness = 2.6
		light.Parent = ring

		local sparks = Instance.new("ParticleEmitter")
		sparks.LightEmission = 1
		sparks.Size = NumberSequence.new(0.35, 0.05)
		sparks.Lifetime = NumberRange.new(0.3, 0.55)
		sparks.Speed = NumberRange.new(12, 26)
		sparks.SpreadAngle = Vector2.new(180, 180)
		sparks.Rate = 0
		sparks.Parent = ring

		return {
			active = false,
			elapsed = 0,
			duration = FUSION_RING_DURATION,
			stagger = 0,
			emitted = false,
			origin = Vector3.zero,
			maxRadius = 10,
			ring = ring,
			light = light,
			sparks = sparks,
		}
	end

	local function _getEntry(): FusionRingEntry
		for _, entry in ipairs(fusionPool) do
			if not entry.active then
				return entry
			end
		end
		if #fusionPool < MAX_DRONE_FUSION_RINGS then
			local entry = _makeEntry(#fusionPool + 1)
			table.insert(fusionPool, entry)
			return entry
		end
		cursor = (cursor % #fusionPool) + 1
		return fusionPool[cursor]
	end

	local function _stepFusion(dt: number): ()
		local anyActive = false
		for _, entry in ipairs(fusionPool) do
			if entry.active then
				entry.elapsed += dt
				if entry.elapsed < entry.stagger then
					anyActive = true
					entry.ring.Transparency = 1
				else
					local u = math.clamp((entry.elapsed - entry.stagger) / entry.duration, 0, 1)
					if u >= 1 then
						entry.active = false
						entry.ring.Parent = nil
					else
						anyActive = true
						if not entry.emitted then
							entry.emitted = true
							entry.sparks:Emit(if _isLowVfx() then 10 else 24)
						end
						local eased = 1 - (1 - u) ^ 2
						local diam = 2 + (entry.maxRadius * 2 - 2) * eased
						entry.ring.Size = Vector3.new(0.35, diam, diam)
						entry.ring.CFrame = CFrame.new(
							entry.origin + Vector3.new(0, 4.5 * eased, 0)
						) * FLAT_ROT
						entry.ring.Transparency = 0.1 + 0.9 * u
						entry.light.Brightness = 2.6 * (1 - u)
					end
				end
			end
		end
		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _handleDroneFusionFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		local pos = if typeof(data.position) == "Vector3"
			then data.position
			else Vector3.new(0, 8, 0)
		local accentColor = if typeof(data.accentColor) == "Color3"
			then data.accentColor
			else Color3.fromRGB(0, 235, 255)
		local lowVfx = _isLowVfx()
		local ringCount = if lowVfx then 1 else 2
		local folder = _ensureVfxFolder()

		for i = 1, ringCount do
			local entry = _getEntry()
			entry.active = true
			entry.elapsed = 0
			entry.duration = FUSION_RING_DURATION
			entry.stagger = (i - 1) * 0.1
			entry.emitted = false
			entry.origin = pos + Vector3.new(0, (i - 1) * 1.4, 0)
			entry.maxRadius = 8 + (i - 1) * 3.5
			entry.ring.Color = accentColor
			entry.light.Color = accentColor
			entry.sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), accentColor)
			entry.ring.Parent = folder
		end

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepFusion)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) then
			return
		end
		if remote.Name == "DroneFusionFx" then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = (remote :: RemoteEvent).OnClientEvent:Connect(_handleDroneFusionFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("DroneFusionFx")
		if existing then
			_connectRemote(existing)
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "DroneFusionFx" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(fusionPool) do
			entry.active = false
			if entry.ring.Parent then
				entry.ring:Destroy()
			end
			fusionPool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 61/62: ServerOverdriveFx (MAX_OVERDRIVE_BEAMS = 4)
(function(): ()
	local MAX_OVERDRIVE_BEAMS = 4
	local SKYBEAM_HEIGHT = 240
	local GOLD_COL = Color3.fromRGB(255, 215, 72)
	local CYAN_COL = Color3.fromRGB(0, 235, 255)
	local UPRIGHT_ROT = CFrame.Angles(0, 0, math.rad(90))

	type OverdriveBeamEntry = {
		active: boolean,
		elapsed: number,
		remaining: number,
		beaconPos: Vector3,
		column: Part,
		core: Part,
		light: PointLight,
	}

	local overdrivePool: { OverdriveBeamEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _makeEntry(idx: number): OverdriveBeamEntry
		local column = Instance.new("Part")
		column.Name = "ServerOverdriveSkybeam_" .. tostring(idx)
		column.Shape = Enum.PartType.Cylinder
		column.Material = Enum.Material.Neon
		column.Color = GOLD_COL
		column.Transparency = 0.45
		column.Anchored = true
		column.CanCollide = false
		column.CanQuery = false
		column.Size = Vector3.new(SKYBEAM_HEIGHT, 7, 7)

		local core = Instance.new("Part")
		core.Name = "Core"
		core.Shape = Enum.PartType.Cylinder
		core.Material = Enum.Material.Neon
		core.Color = CYAN_COL
		core.Transparency = 0.2
		core.Anchored = true
		core.CanCollide = false
		core.CanQuery = false
		core.Size = Vector3.new(SKYBEAM_HEIGHT, 2.8, 2.8)
		core.Parent = column

		local light = Instance.new("PointLight")
		light.Color = GOLD_COL
		light.Range = 42
		light.Brightness = 3.0
		light.Parent = column

		return {
			active = false,
			elapsed = 0,
			remaining = 0,
			beaconPos = Vector3.zero,
			column = column,
			core = core,
			light = light,
		}
	end

	local function _getEntry(): OverdriveBeamEntry
		for _, entry in ipairs(overdrivePool) do
			if not entry.active then
				return entry
			end
		end
		if #overdrivePool < MAX_OVERDRIVE_BEAMS then
			local entry = _makeEntry(#overdrivePool + 1)
			table.insert(overdrivePool, entry)
			return entry
		end
		cursor = (cursor % #overdrivePool) + 1
		return overdrivePool[cursor]
	end

	local function _stepOverdrive(dt: number): ()
		local anyActive = false
		local lowVfx = _isLowVfx()
		for _, entry in ipairs(overdrivePool) do
			if entry.active then
				entry.elapsed += dt
				entry.remaining -= dt
				if entry.remaining <= 0 then
					entry.active = false
					entry.column.Parent = nil
				else
					anyActive = true
					local pulse = if lowVfx then 0 else math.sin(entry.elapsed * 4.5) * 0.8
					local outerDiam = 7 + pulse
					local innerDiam = 2.8 + pulse * 0.4
					local cf = CFrame.new(entry.beaconPos + Vector3.new(0, SKYBEAM_HEIGHT * 0.5, 0))
						* UPRIGHT_ROT
					entry.column.Size = Vector3.new(SKYBEAM_HEIGHT, outerDiam, outerDiam)
					entry.column.CFrame = cf
					entry.core.Size = Vector3.new(SKYBEAM_HEIGHT, innerDiam, innerDiam)
					entry.core.CFrame = cf
				end
			end
		end
		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _handleServerOverdriveFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		if data.active ~= true then
			for _, entry in ipairs(overdrivePool) do
				entry.active = false
				entry.column.Parent = nil
			end
			if heartbeatConn then
				heartbeatConn:Disconnect()
				heartbeatConn = nil
			end
			return
		end

		local beaconPos = if typeof(data.beaconPos) == "Vector3"
			then data.beaconPos
			else Vector3.new(0, 6, 0)
		local remaining = if type(data.remainingSeconds) == "number"
			then math.max(1, data.remainingSeconds)
			else 180

		local entry = overdrivePool[1]
		if not entry or not entry.active then
			entry = _getEntry()
		end
		entry.active = true
		entry.elapsed = 0
		entry.remaining = remaining
		entry.beaconPos = beaconPos
		entry.column.Parent = _ensureVfxFolder()

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepOverdrive)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) then
			return
		end
		if remote.Name == "ServerOverdriveFx" then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = (remote :: RemoteEvent).OnClientEvent:Connect(_handleServerOverdriveFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("ServerOverdriveFx")
		if existing then
			_connectRemote(existing)
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "ServerOverdriveFx" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(overdrivePool) do
			entry.active = false
			if entry.column.Parent then
				entry.column:Destroy()
			end
			overdrivePool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 63/64 IIFE 1: ArmorShearFx (MAX_ARMOR_PLATES = 18)
(function(): ()
	local MAX_ARMOR_PLATES = 18
	local PLATE_LIFETIME = 1.25
	local GRAVITY = -65

	type ArmorPlateEntry = {
		active: boolean,
		elapsed: number,
		position: Vector3,
		velocity: Vector3,
		rotSpeed: Vector3,
		rotation: Vector3,
		visual: Model,
		primary: BasePart,
		sparks: ParticleEmitter?,
	}

	local platePool: { ArmorPlateEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _buildFallbackPlate(accentColor: Color3): (Model, BasePart, ParticleEmitter)
		local model = Instance.new("Model")
		model.Name = "ArmorPlateDebrisFallback"

		local body = Instance.new("Part")
		body.Name = "PlateBody"
		body.Size = Vector3.new(2.1, 0.32, 1.55)
		body.Material = Enum.Material.Metal
		body.Color = Color3.fromRGB(46, 52, 62)
		body.Anchored = true
		body.CanCollide = false
		body.CanQuery = false
		body.Parent = model

		local cutEdge = Instance.new("Part")
		cutEdge.Name = "NeonCutEdge"
		cutEdge.Size = Vector3.new(2.14, 0.14, 0.22)
		cutEdge.Material = Enum.Material.Neon
		cutEdge.Color = accentColor
		cutEdge.Anchored = true
		cutEdge.CanCollide = false
		cutEdge.CanQuery = false
		cutEdge.CFrame = CFrame.new(0, 0, 0.72)
		cutEdge.Parent = model

		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "ShearSparks"
		sparks.Color = ColorSequence.new(accentColor, Color3.fromRGB(255, 225, 130))
		sparks.Size = NumberSequence.new(0.28, 0.05)
		sparks.Lifetime = NumberRange.new(0.18, 0.38)
		sparks.Speed = NumberRange.new(4, 12)
		sparks.Rate = 0
		sparks.Parent = body

		model.PrimaryPart = body
		return model, body, sparks
	end

	local function _createPlateEntry(idx: number): ArmorPlateEntry
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local template = if assets then assets:FindFirstChild("TitanArmorPlateDebris") else nil
		local model: Model
		local primary: BasePart? = nil
		local sparks: ParticleEmitter? = nil

		if template and template:IsA("Model") then
			local cloned = template:Clone()
			cloned.Name = "ArmorPlateDebris_" .. tostring(idx)
			for _, desc in ipairs(cloned:GetDescendants()) do
				if desc:IsA("BasePart") then
					desc.Anchored = true
					desc.CanCollide = false
					desc.CanQuery = false
					if not primary then
						primary = desc
					end
				end
			end
			if primary then
				if not cloned.PrimaryPart then
					cloned.PrimaryPart = primary
				end
				local emitter = Instance.new("ParticleEmitter")
				emitter.Name = "ShearSparks"
				emitter.Color =
					ColorSequence.new(Color3.fromRGB(255, 175, 65), Color3.fromRGB(255, 235, 150))
				emitter.Size = NumberSequence.new(0.28, 0.05)
				emitter.Lifetime = NumberRange.new(0.18, 0.35)
				emitter.Speed = NumberRange.new(4, 12)
				emitter.Rate = 0
				emitter.Parent = primary
				sparks = emitter
				model = cloned
			else
				cloned:Destroy()
				model, primary, sparks = _buildFallbackPlate(Color3.fromRGB(255, 145, 45))
			end
		elseif template and template:IsA("BasePart") then
			local wrapper = Instance.new("Model")
			wrapper.Name = "ArmorPlateDebris_" .. tostring(idx)
			local clonedPart = template:Clone()
			clonedPart.Anchored = true
			clonedPart.CanCollide = false
			clonedPart.CanQuery = false
			clonedPart.Parent = wrapper
			wrapper.PrimaryPart = clonedPart

			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = "ShearSparks"
			emitter.Color =
				ColorSequence.new(Color3.fromRGB(255, 175, 65), Color3.fromRGB(255, 235, 150))
			emitter.Size = NumberSequence.new(0.28, 0.05)
			emitter.Lifetime = NumberRange.new(0.18, 0.35)
			emitter.Speed = NumberRange.new(4, 12)
			emitter.Rate = 0
			emitter.Parent = clonedPart

			model = wrapper
			primary = clonedPart
			sparks = emitter
		else
			model, primary, sparks = _buildFallbackPlate(Color3.fromRGB(255, 145, 45))
		end

		return {
			active = false,
			elapsed = 0,
			position = Vector3.zero,
			velocity = Vector3.zero,
			rotSpeed = Vector3.zero,
			rotation = Vector3.zero,
			visual = model,
			primary = primary :: BasePart,
			sparks = sparks,
		}
	end

	local function _getPlateEntry(): ArmorPlateEntry
		for _, entry in ipairs(platePool) do
			if not entry.active then
				return entry
			end
		end
		if #platePool < MAX_ARMOR_PLATES then
			local entry = _createPlateEntry(#platePool + 1)
			table.insert(platePool, entry)
			return entry
		end
		cursor = (cursor % #platePool) + 1
		return platePool[cursor]
	end

	local function _stepPlates(dt: number): ()
		local anyActive = false
		for _, entry in ipairs(platePool) do
			if entry.active then
				entry.elapsed += dt
				if entry.elapsed >= PLATE_LIFETIME then
					entry.active = false
					if entry.sparks then
						entry.sparks.Rate = 0
					end
					entry.visual.Parent = nil
				else
					anyActive = true
					entry.velocity += Vector3.new(0, GRAVITY * dt, 0)
					entry.position += entry.velocity * dt
					entry.rotation += entry.rotSpeed * dt
					local cf = CFrame.new(entry.position)
						* CFrame.Angles(entry.rotation.X, entry.rotation.Y, entry.rotation.Z)
					entry.visual:PivotTo(cf)
				end
			end
		end
		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _handleArmorShearFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		local pos = if typeof(data.position) == "Vector3"
			then data.position
			else Vector3.new(0, 8, 0)
		local normal = if typeof(data.normal) == "Vector3" and data.normal.Magnitude > 0.01
			then data.normal.Unit
			else Vector3.new(0, 1, 0)
		local accent = if typeof(data.accentColor) == "Color3"
			then data.accentColor
			else Color3.fromRGB(255, 145, 45)
		local isWeakpoint = data.isWeakpoint == true
		local rawCount = if type(data.plateCount) == "number"
			then math.round(data.plateCount)
			else 4
		local lowVfx = _isLowVfx()
		local count = if lowVfx then 2 else math.clamp(rawCount, 3, 5)

		FeedbackController.playArmorShearSfx(isWeakpoint)
		if _localPlayer:GetAttribute("DisableCameraShake") ~= true and not lowVfx then
			FeedbackController.shake(if isWeakpoint then 0.55 else 0.32, 0.18)
		end

		local folder = _ensureVfxFolder()
		for _ = 1, count do
			local entry = _getPlateEntry()
			entry.active = true
			entry.elapsed = 0
			entry.position = pos
				+ Vector3.new(
					_rng:NextNumber(-1.2, 1.2),
					_rng:NextNumber(-0.5, 0.8),
					_rng:NextNumber(-1.2, 1.2)
				)
			local spread = Vector3.new(
				_rng:NextNumber(-14, 14),
				_rng:NextNumber(14, 28),
				_rng:NextNumber(-14, 14)
			)
			entry.velocity = normal * _rng:NextNumber(22, 38) + spread
			entry.rotSpeed =
				Vector3.new(_rng:NextNumber(-9, 9), _rng:NextNumber(-9, 9), _rng:NextNumber(-9, 9))
			entry.rotation = Vector3.new(
				_rng:NextNumber(0, math.pi),
				_rng:NextNumber(0, math.pi),
				_rng:NextNumber(0, math.pi)
			)
			if entry.sparks then
				entry.sparks.Color = ColorSequence.new(accent, Color3.fromRGB(255, 235, 150))
				entry.sparks.Rate = if lowVfx then 0 else 22
				if not lowVfx then
					entry.sparks:Emit(6)
				end
			end
			entry.visual:PivotTo(
				CFrame.new(entry.position)
					* CFrame.Angles(entry.rotation.X, entry.rotation.Y, entry.rotation.Z)
			)
			entry.visual.Parent = folder
		end

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepPlates)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) then
			return
		end
		if remote.Name == "ArmorShearFx" then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = (remote :: RemoteEvent).OnClientEvent:Connect(_handleArmorShearFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("ArmorShearFx")
		if existing then
			_connectRemote(existing)
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "ArmorShearFx" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(platePool) do
			entry.active = false
			if entry.visual.Parent then
				entry.visual:Destroy()
			end
			platePool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 63/64 IIFE 2: TitanCollapseFx (MAX_COLLAPSE_SHOCKWAVES = 4)
(function(): ()
	local MAX_COLLAPSE_SHOCKWAVES = 4
	local COLLAPSE_DURATION = 2.5
	local UPRIGHT_ROT = CFrame.Angles(0, 0, math.rad(90))
	local GOLD_COL = Color3.fromRGB(255, 215, 72)
	local CYAN_COL = Color3.fromRGB(0, 235, 255)

	type CollapseEntry = {
		active: boolean,
		elapsed: number,
		position: Vector3,
		tier: number,
		accent: Color3,
		root: Folder,
		ringOuter: Part,
		ringInner: Part,
		sparkAnchor: Part,
		beams: { Part },
		sparks: ParticleEmitter,
	}

	local collapsePool: { CollapseEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _makeCollapseEntry(idx: number): CollapseEntry
		local root = Instance.new("Folder")
		root.Name = "TitanCollapseFx_" .. tostring(idx)

		local ringOuter = Instance.new("Part")
		ringOuter.Name = "RingOuter"
		ringOuter.Shape = Enum.PartType.Cylinder
		ringOuter.Material = Enum.Material.Neon
		ringOuter.Color = GOLD_COL
		ringOuter.Anchored = true
		ringOuter.CanCollide = false
		ringOuter.CanQuery = false
		ringOuter.CastShadow = false
		ringOuter.Parent = root

		local ringInner = Instance.new("Part")
		ringInner.Name = "RingInner"
		ringInner.Shape = Enum.PartType.Cylinder
		ringInner.Material = Enum.Material.Neon
		ringInner.Color = CYAN_COL
		ringInner.Anchored = true
		ringInner.CanCollide = false
		ringInner.CanQuery = false
		ringInner.CastShadow = false
		ringInner.Parent = root

		local sparkAnchor = Instance.new("Part")
		sparkAnchor.Name = "SparkAnchor"
		sparkAnchor.Size = Vector3.new(14, 0.2, 14)
		sparkAnchor.Transparency = 1
		sparkAnchor.Anchored = true
		sparkAnchor.CanCollide = false
		sparkAnchor.CanQuery = false
		sparkAnchor.CastShadow = false
		sparkAnchor.Parent = root

		-- duenne Lichtstrahlen HINTER dem Titanen
		local beams: { Part } = {}
		for i = 1, 3 do
			local beam = Instance.new("Part")
			beam.Name = "RearBeam_" .. tostring(i)
			beam.Shape = Enum.PartType.Cylinder
			beam.Material = Enum.Material.Neon
			beam.Color = GOLD_COL
			beam.Anchored = true
			beam.CanCollide = false
			beam.CanQuery = false
			beam.CastShadow = false
			beam.Parent = root
			beams[i] = beam
		end

		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "CollapseSparks"
		sparks.Color = ColorSequence.new(GOLD_COL, CYAN_COL)
		sparks.Size = NumberSequence.new(0.85, 0.1)
		sparks.Lifetime = NumberRange.new(0.8, 1.6)
		sparks.Speed = NumberRange.new(26, 62)
		sparks.SpreadAngle = Vector2.new(75, 75)
		sparks.Acceleration = Vector3.new(0, -50, 0)
		sparks.LightEmission = 1
		sparks.Rate = 0
		sparks.Parent = sparkAnchor

		return {
			active = false,
			elapsed = 0,
			position = Vector3.zero,
			tier = 1,
			accent = GOLD_COL,
			root = root,
			ringOuter = ringOuter,
			ringInner = ringInner,
			sparkAnchor = sparkAnchor,
			beams = beams,
			sparks = sparks,
		}
	end

	local function _getCollapseEntry(): CollapseEntry
		for _, entry in ipairs(collapsePool) do
			if not entry.active then
				return entry
			end
		end
		if #collapsePool < MAX_COLLAPSE_SHOCKWAVES then
			local entry = _makeCollapseEntry(#collapsePool + 1)
			table.insert(collapsePool, entry)
			return entry
		end
		cursor = (cursor % #collapsePool) + 1
		return collapsePool[cursor]
	end

	local function _stepCollapse(dt: number): ()
		local anyActive = false
		local lowVfx = _isLowVfx()
		for _, entry in ipairs(collapsePool) do
			if entry.active then
				entry.elapsed += dt
				if entry.elapsed >= COLLAPSE_DURATION then
					entry.active = false
					entry.root.Parent = nil
				else
					anyActive = true
					local alpha = math.clamp(entry.elapsed / COLLAPSE_DURATION, 0, 1)
					local ease = 1 - math.pow(1 - alpha, 3)
					local maxDiam = 84 + entry.tier * 12

					local outerDiam = 6 + ease * maxDiam
					entry.ringOuter.Size = Vector3.new(0.14, outerDiam, outerDiam)
					entry.ringOuter.CFrame = CFrame.new(entry.position + Vector3.new(0, -0.35, 0))
						* UPRIGHT_ROT
					entry.ringOuter.Transparency = 0.55 + alpha * 0.45

					local innerAlpha = math.clamp((alpha - 0.12) / 0.88, 0, 1)
					local innerEase = 1 - math.pow(1 - innerAlpha, 2)
					local innerDiam = 4 + innerEase * (maxDiam * 0.72)
					entry.ringInner.Size = Vector3.new(0.1, innerDiam, innerDiam)
					entry.ringInner.CFrame = CFrame.new(entry.position + Vector3.new(0, -0.15, 0))
						* UPRIGHT_ROT
					entry.ringInner.Transparency = if innerAlpha <= 0
						then 1
						else 0.6 + innerAlpha * 0.4

					for _, beam in ipairs(entry.beams) do
						local width = (1 - alpha * 0.65) * 1.1
						beam.Size = Vector3.new(beam.Size.X, width, width)
						beam.Transparency = if lowVfx then 1 else 0.45 + alpha * 0.55
					end
				end
			end
		end
		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _handleTitanCollapseFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		local pos = if typeof(data.position) == "Vector3"
			then data.position
			else Vector3.new(0, 4, 0)
		local tier = if type(data.tier) == "number" then math.max(1, data.tier) else 1
		local accent = if typeof(data.accentColor) == "Color3" then data.accentColor else GOLD_COL
		local lowVfx = _isLowVfx()

		local entry = _getCollapseEntry()
		entry.active = true
		entry.elapsed = 0
		entry.position = pos
		entry.tier = tier
		entry.accent = accent
		entry.ringOuter.Color = accent
		entry.sparkAnchor.Position = pos

		-- "hinten" aus Sicht der Kamera, damit nichts vor dem Titanen steht
		local camera = Workspace.CurrentCamera
		local look = if camera then camera.CFrame.LookVector else Vector3.new(0, 0, -1)
		local flat = Vector3.new(look.X, 0, look.Z)
		local back = if flat.Magnitude > 0.05 then flat.Unit else Vector3.new(0, 0, -1)
		local side = Vector3.new(-back.Z, 0, back.X)
		for i, beam in ipairs(entry.beams) do
			local height = if i == 2 then 80 else 55
			beam.Size = Vector3.new(height, 1.1, 1.1)
			beam.Transparency = 1
			beam.CFrame = CFrame.new(
				pos + back * 18 + side * ((i - 2) * 12) + Vector3.new(0, height * 0.5, 0)
			) * UPRIGHT_ROT
		end
		entry.root.Parent = _ensureVfxFolder()

		if not lowVfx then
			entry.sparks:Emit(20)
		else
			entry.sparks:Emit(5)
		end

		if _localPlayer:GetAttribute("DisableCameraShake") ~= true and not lowVfx then
			FeedbackController.shake(0.85, 0.45)
		end

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepCollapse)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) then
			return
		end
		if remote.Name == "TitanCollapseFx" then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = (remote :: RemoteEvent).OnClientEvent:Connect(_handleTitanCollapseFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("TitanCollapseFx")
		if existing then
			_connectRemote(existing)
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "TitanCollapseFx" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(collapsePool) do
			entry.active = false
			if entry.root.Parent then
				entry.root:Destroy()
			end
			collapsePool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 63/64 IIFE 3: ExtractionJackpotFx (MAX_EXTRACTION_JACKPOTS = 6)
(function(): ()
	local MAX_EXTRACTION_JACKPOTS = 6
	local JACKPOT_DURATION = 1.65
	local BEAM_HEIGHT = 78
	local UPRIGHT_ROT = CFrame.Angles(0, 0, math.rad(90))
	local GOLD_COL = Color3.fromRGB(255, 215, 72)
	local CYAN_COL = Color3.fromRGB(0, 235, 255)

	type JackpotEntry = {
		active: boolean,
		elapsed: number,
		position: Vector3,
		root: Folder,
		beam: Part,
		halo1: Part,
		halo2: Part,
	}

	local jackpotPool: { JackpotEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _makeJackpotEntry(idx: number): JackpotEntry
		local root = Instance.new("Folder")
		root.Name = "ExtractionJackpotFx_" .. tostring(idx)

		local beam = Instance.new("Part")
		beam.Name = "UpliftBeam"
		beam.Shape = Enum.PartType.Cylinder
		beam.Material = Enum.Material.Neon
		beam.Color = GOLD_COL
		beam.Anchored = true
		beam.CanCollide = false
		beam.CanQuery = false
		beam.Parent = root

		local halo1 = Instance.new("Part")
		halo1.Name = "HaloRingGold"
		halo1.Shape = Enum.PartType.Cylinder
		halo1.Material = Enum.Material.Neon
		halo1.Color = GOLD_COL
		halo1.Anchored = true
		halo1.CanCollide = false
		halo1.CanQuery = false
		halo1.Parent = root

		local halo2 = Instance.new("Part")
		halo2.Name = "HaloRingCyan"
		halo2.Shape = Enum.PartType.Cylinder
		halo2.Material = Enum.Material.Neon
		halo2.Color = CYAN_COL
		halo2.Anchored = true
		halo2.CanCollide = false
		halo2.CanQuery = false
		halo2.Parent = root

		return {
			active = false,
			elapsed = 0,
			position = Vector3.zero,
			root = root,
			beam = beam,
			halo1 = halo1,
			halo2 = halo2,
		}
	end

	local function _getJackpotEntry(): JackpotEntry
		for _, entry in ipairs(jackpotPool) do
			if not entry.active then
				return entry
			end
		end
		if #jackpotPool < MAX_EXTRACTION_JACKPOTS then
			local entry = _makeJackpotEntry(#jackpotPool + 1)
			table.insert(jackpotPool, entry)
			return entry
		end
		cursor = (cursor % #jackpotPool) + 1
		return jackpotPool[cursor]
	end

	local function _stepJackpots(dt: number): ()
		local anyActive = false
		local lowVfx = _isLowVfx()
		for _, entry in ipairs(jackpotPool) do
			if entry.active then
				entry.elapsed += dt
				if entry.elapsed >= JACKPOT_DURATION then
					entry.active = false
					entry.root.Parent = nil
				else
					anyActive = true
					local alpha = math.clamp(entry.elapsed / JACKPOT_DURATION, 0, 1)
					local ease = 1 - math.pow(1 - alpha, 2)

					local beamDiam = 5.5 * (1 - alpha * 0.55)
					entry.beam.Size = Vector3.new(BEAM_HEIGHT, beamDiam, beamDiam)
					entry.beam.CFrame = CFrame.new(
						entry.position + Vector3.new(0, BEAM_HEIGHT * 0.5, 0)
					) * UPRIGHT_ROT
					entry.beam.Transparency = 0.2 + alpha * 0.8

					local h1Diam = 7 + ease * 18
					entry.halo1.Size = Vector3.new(0.55, h1Diam, h1Diam)
					entry.halo1.CFrame = CFrame.new(
						entry.position + Vector3.new(0, 1.5 + ease * 26, 0)
					) * UPRIGHT_ROT
					entry.halo1.Transparency = 0.15 + alpha * 0.85

					if lowVfx then
						entry.halo2.Transparency = 1
					else
						local h2Alpha = math.clamp((alpha - 0.15) / 0.85, 0, 1)
						local h2Diam = 5 + h2Alpha * 22
						entry.halo2.Size = Vector3.new(0.45, h2Diam, h2Diam)
						entry.halo2.CFrame = CFrame.new(
							entry.position + Vector3.new(0, 2.0 + h2Alpha * 34, 0)
						) * UPRIGHT_ROT
						entry.halo2.Transparency = if h2Alpha <= 0 then 1 else 0.15 + h2Alpha * 0.85
					end
				end
			end
		end
		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _handleExtractionJackpotFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		local pos = if typeof(data.position) == "Vector3"
			then data.position
			else Vector3.new(0, 4, 0)

		FeedbackController.playExtractionJackpotSfx()

		local entry = _getJackpotEntry()
		entry.active = true
		entry.elapsed = 0
		entry.position = pos
		entry.root.Parent = _ensureVfxFolder()

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepJackpots)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) then
			return
		end
		if remote.Name == "ExtractionJackpotFx" then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = (remote :: RemoteEvent).OnClientEvent:Connect(_handleExtractionJackpotFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("ExtractionJackpotFx")
		if existing then
			_connectRemote(existing)
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "ExtractionJackpotFx" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(jackpotPool) do
			entry.active = false
			if entry.root.Parent then
				entry.root:Destroy()
			end
			jackpotPool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 63/64 IIFE 4: SquadLinkFx (MAX_SQUAD_LINKS = 6)
(function(): ()
	local MAX_SQUAD_LINKS = 6
	local DEFAULT_LINK_DURATION = 2.2
	local GOLD_COL = Color3.fromRGB(255, 215, 72)

	type SquadLinkEntry = {
		active: boolean,
		elapsed: number,
		duration: number,
		playerA: Player?,
		playerB: Player?,
		attA: Attachment,
		attB: Attachment,
		beam: Beam,
	}

	local linkPool: { SquadLinkEntry } = {}
	local cursor = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local remoteConn: RBXScriptConnection? = nil
	local childAddedConn: RBXScriptConnection? = nil

	local function _resolveAnchorPart(player: Player?): BasePart?
		if not player or not player.Parent then
			return nil
		end
		local char = player.Character
		if not char then
			return nil
		end
		local hand = char:FindFirstChild("RightHand")
		if hand and hand:IsA("BasePart") then
			return hand
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			return root
		end
		return nil
	end

	local function _makeLinkEntry(idx: number): SquadLinkEntry
		local attA = Instance.new("Attachment")
		attA.Name = "SquadLinkAttA_" .. tostring(idx)

		local attB = Instance.new("Attachment")
		attB.Name = "SquadLinkAttB_" .. tostring(idx)

		local beam = Instance.new("Beam")
		beam.Name = "SquadLinkBeam_" .. tostring(idx)
		beam.Attachment0 = attA
		beam.Attachment1 = attB
		beam.LightEmission = 1
		beam.FaceCamera = true
		beam.Width0 = 0.55
		beam.Width1 = 0.55
		beam.Segments = 12
		beam.CurveSize0 = 1.5
		beam.CurveSize1 = -1.5
		beam.Enabled = false
		beam.Parent = attA

		return {
			active = false,
			elapsed = 0,
			duration = DEFAULT_LINK_DURATION,
			playerA = nil,
			playerB = nil,
			attA = attA,
			attB = attB,
			beam = beam,
		}
	end

	local function _deactivateLink(entry: SquadLinkEntry): ()
		entry.active = false
		entry.playerA = nil
		entry.playerB = nil
		entry.beam.Enabled = false
		entry.attA.Parent = nil
		entry.attB.Parent = nil
	end

	local function _getLinkEntry(): SquadLinkEntry
		for _, entry in ipairs(linkPool) do
			if not entry.active then
				return entry
			end
		end
		if #linkPool < MAX_SQUAD_LINKS then
			local entry = _makeLinkEntry(#linkPool + 1)
			table.insert(linkPool, entry)
			return entry
		end
		cursor = (cursor % #linkPool) + 1
		return linkPool[cursor]
	end

	local function _stepLinks(dt: number): ()
		local anyActive = false
		local lowVfx = _isLowVfx()
		for _, entry in ipairs(linkPool) do
			if entry.active then
				entry.elapsed += dt
				local partA = _resolveAnchorPart(entry.playerA)
				local partB = _resolveAnchorPart(entry.playerB)
				if entry.elapsed >= entry.duration or not partA or not partB then
					_deactivateLink(entry)
				else
					anyActive = true
					if entry.attA.Parent ~= partA then
						entry.attA.Parent = partA
					end
					if entry.attB.Parent ~= partB then
						entry.attB.Parent = partB
					end
					local alpha = math.clamp(entry.elapsed / entry.duration, 0, 1)
					local pulse = if lowVfx then 0 else math.sin(entry.elapsed * 14) * 0.22
					local width = math.max(0.15, (0.65 + pulse) * (1 - alpha * 0.4))
					entry.beam.Width0 = width
					entry.beam.Width1 = width
					entry.beam.Transparency = NumberSequence.new(0.1 + alpha * 0.85)
				end
			end
		end
		if not anyActive and heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	local function _handleSquadLinkFx(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: { [string]: any }
		local pA = if typeof(data.playerA) == "Instance" and data.playerA:IsA("Player")
			then data.playerA
			else nil
		local pB = if typeof(data.playerB) == "Instance" and data.playerB:IsA("Player")
			then data.playerB
			else nil
		if not pA or not pB then
			return
		end
		local partA = _resolveAnchorPart(pA)
		local partB = _resolveAnchorPart(pB)
		if not partA or not partB then
			return
		end

		local accent = if typeof(data.accentColor) == "Color3"
			then data.accentColor
			else Color3.fromRGB(0, 235, 255)
		local duration = if type(data.duration) == "number"
			then math.clamp(data.duration, 0.5, 5.0)
			else DEFAULT_LINK_DURATION

		local entry = _getLinkEntry()
		entry.active = true
		entry.elapsed = 0
		entry.duration = duration
		entry.playerA = pA
		entry.playerB = pB
		entry.attA.Parent = partA
		entry.attB.Parent = partB
		entry.beam.Color = ColorSequence.new(accent, GOLD_COL)
		entry.beam.Transparency = NumberSequence.new(0.1)
		entry.beam.Enabled = true

		if not heartbeatConn then
			heartbeatConn = RunService.Heartbeat:Connect(_stepLinks)
		end
	end

	local function _connectRemote(remote: Instance): ()
		if not (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) then
			return
		end
		if remote.Name == "SquadLinkFx" then
			if remoteConn then
				remoteConn:Disconnect()
			end
			remoteConn = (remote :: RemoteEvent).OnClientEvent:Connect(_handleSquadLinkFx)
		end
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local existing = remotesFolder:FindFirstChild("SquadLinkFx")
		if existing then
			_connectRemote(existing)
		end
		childAddedConn = remotesFolder.ChildAdded:Connect(function(child: Instance)
			if child.Name == "SquadLinkFx" then
				_connectRemote(child)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		for _, entry in ipairs(linkPool) do
			if entry.active and (entry.playerA == player or entry.playerB == player) then
				_deactivateLink(entry)
			end
		end
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if remoteConn then
			remoteConn:Disconnect()
			remoteConn = nil
		end
		if childAddedConn then
			childAddedConn:Disconnect()
			childAddedConn = nil
		end
		for i, entry in ipairs(linkPool) do
			_deactivateLink(entry)
			entry.beam:Destroy()
			entry.attA:Destroy()
			entry.attB:Destroy()
			linkPool[i] = nil :: any
		end
	end)
end)(); -- Overhaul 63/64 IIFE 5: SpeedlineVfx (MAX_SPEEDLINE_BARS = 12)
(function(): ()
	local MAX_SPEEDLINE_BARS = 12
	local SPEED_THRESHOLD = 34

	type SpeedBarEntry = {
		frame: Frame,
		baseX: number,
		baseY: number,
		isHorizontal: boolean,
		baseOpacity: number,
		phase: number,
	}

	local bars: { SpeedBarEntry } = {}
	local gui: ScreenGui? = nil
	local rootPart: BasePart? = nil
	local alpha = 0
	local elapsed = 0
	local heartbeatConn: RBXScriptConnection? = nil
	local charAddedConn: RBXScriptConnection? = nil

	local function _ensureSpeedlineGui(): ScreenGui
		if gui and gui.Parent then
			return gui
		end
		local playerGui = _localPlayer:WaitForChild("PlayerGui")
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "SpeedlineVfxGui"
		screenGui.IgnoreGuiInset = true
		screenGui.DisplayOrder = 2
		screenGui.ResetOnSpawn = false
		screenGui.Enabled = false
		screenGui.Parent = playerGui

		local whiteCol = Color3.fromRGB(245, 250, 255)
		local cyanCol = Color3.fromRGB(0, 235, 255)

		for i = 1, MAX_SPEEDLINE_BARS do
			local bar = Instance.new("Frame")
			bar.Name = "SpeedBar_" .. tostring(i)
			bar.BorderSizePixel = 0
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.BackgroundColor3 = if i % 2 == 0 then cyanCol else whiteCol
			bar.BackgroundTransparency = 1
			bar.ZIndex = 1

			local isHorizontal = i <= 6
			local baseX: number
			local baseY: number
			if isHorizontal then
				local side = if i % 2 == 0 then 0.94 else 0.06
				local slot = math.ceil(i / 2)
				baseX = side
				baseY = 0.16 + (slot - 1) * 0.34
				bar.Size = UDim2.fromScale(0.11, 0.005)
			else
				local idx = i - 6
				local sideY = if idx % 2 == 0 then 0.94 else 0.06
				local slot = math.ceil(idx / 2)
				baseX = 0.18 + (slot - 1) * 0.32
				baseY = sideY
				bar.Size = UDim2.fromScale(0.004, 0.12)
			end
			bar.Position = UDim2.fromScale(baseX, baseY)
			bar.Parent = screenGui

			table.insert(bars, {
				frame = bar,
				baseX = baseX,
				baseY = baseY,
				isHorizontal = isHorizontal,
				baseOpacity = if i % 2 == 0 then 0.42 else 0.35,
				phase = i * 0.85,
			})
		end

		gui = screenGui
		return screenGui
	end

	local function _bindCharacter(char: Model?): ()
		rootPart = nil
		if not char then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			rootPart = hrp
		else
			task.spawn(function()
				local awaited = char:WaitForChild("HumanoidRootPart", 5)
				if awaited and awaited:IsA("BasePart") and _localPlayer.Character == char then
					rootPart = awaited
				end
			end)
		end
	end

	local function _stepSpeedlines(dt: number): ()
		local active = false
		if not _isLowVfx() then
			if _localPlayer:GetAttribute("IsBoosting") == true then
				active = true
			elseif rootPart and rootPart.Parent then
				local vel = rootPart.AssemblyLinearVelocity
				local horizSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
				if horizSpeed > SPEED_THRESHOLD then
					active = true
				end
			end
		end

		local target = if active then 1 else 0
		alpha = alpha + (target - alpha) * math.min(1, dt * 8)

		local screenGui = _ensureSpeedlineGui()
		if alpha <= 0.01 then
			alpha = 0
			screenGui.Enabled = false
			return
		end

		elapsed += dt
		screenGui.Enabled = true
		for _, entry in ipairs(bars) do
			local flicker = 0.78 + 0.22 * math.sin(elapsed * 22 + entry.phase)
			local jitter = math.sin(elapsed * 26 + entry.phase) * 0.012
			entry.frame.BackgroundTransparency = 1 - (alpha * entry.baseOpacity * flicker)
			if entry.isHorizontal then
				entry.frame.Position = UDim2.fromScale(entry.baseX + jitter, entry.baseY)
			else
				entry.frame.Position = UDim2.fromScale(entry.baseX, entry.baseY + jitter)
			end
		end
	end

	_ensureSpeedlineGui()
	_bindCharacter(_localPlayer.Character)
	charAddedConn = _localPlayer.CharacterAdded:Connect(_bindCharacter)
	heartbeatConn = RunService.Heartbeat:Connect(_stepSpeedlines)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
		if charAddedConn then
			charAddedConn:Disconnect()
			charAddedConn = nil
		end
		rootPart = nil
		table.clear(bars)
		if gui then
			gui:Destroy()
			gui = nil
		end
	end)
end)(); -- Overhaul 72 IIFE: CatapultLaunchFx (FOV-Kick + Whoosh; Speedlines laufen ueber SpeedlineVfx)
(function(): ()
	local CATAPULT_FOV_KICK = 12
	local baseFov = 70
	local fovToken = 0

	local MAX_CATAPULT_TRAIL = 12
	local armRest: { [BasePart]: CFrame } = {}

	-- O74: Arm des naechstgelegenen Katapults schwingt waehrend des Telegraphs
	local function _swingCatapultArm(origin: Vector3, telegraph: number): ()
		local bestArm: BasePart? = nil
		local bestDist = 60
		for _, modelName in ipairs({ "HubCatapult", "PitReturnCatapult" }) do
			local model = Workspace:FindFirstChild(modelName)
			local arm = model and model:FindFirstChild("CatapultArm")
			if arm and arm:IsA("BasePart") then
				local dist = (arm.Position - origin).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestArm = arm
				end
			end
		end
		if not bestArm or _isLowVfx() then
			return
		end
		local arm: BasePart = bestArm
		local rest = armRest[arm]
		if not rest then
			rest = arm.CFrame
			armRest[arm] = rest
		end
		TweenService:Create(
			arm,
			TweenInfo.new(math.max(telegraph, 0.1), Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ CFrame = rest * CFrame.Angles(math.rad(55), 0, 0) }
		):Play()
		task.delay(math.max(telegraph, 0.1) + 0.05, function()
			if arm.Parent then
				TweenService:Create(
					arm,
					TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ CFrame = rest }
				):Play()
			end
		end)
	end

	-- O74: Ghost-Trail entlang des Bogens (max. 12 Neon-Punkte, LowVfx -> aus)
	local function _spawnCatapultTrail(origin: Vector3, target: Vector3, flight: number): ()
		if _isLowVfx() or flight <= 0 then
			return
		end
		local gravity = Workspace.Gravity
		local vx = (target.X - origin.X) / flight
		local vz = (target.Z - origin.Z) / flight
		local vy = ((target.Y - origin.Y) + 0.5 * gravity * flight * flight) / flight
		for i = 1, MAX_CATAPULT_TRAIL do
			task.delay((i - 1) * 0.04, function()
				local t = flight * i / MAX_CATAPULT_TRAIL
				local ghost = Instance.new("Part")
				ghost.Name = "CatapultGhost"
				ghost.Shape = Enum.PartType.Ball
				ghost.Size = Vector3.new(1.6, 1.6, 1.6)
				ghost.Material = Enum.Material.Neon
				ghost.Color = Color3.fromRGB(255, 165, 48)
				ghost.Anchored = true
				ghost.CanCollide = false
				ghost.CanQuery = false
				ghost.CanTouch = false
				ghost.Massless = true
				ghost.CastShadow = false
				ghost.Transparency = 0.3
				ghost.Position = Vector3.new(
					origin.X + vx * t,
					origin.Y + vy * t - 0.5 * gravity * t * t,
					origin.Z + vz * t
				)
				ghost.Parent = Workspace
				local fade = TweenService:Create(
					ghost,
					TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Transparency = 1, Size = Vector3.new(0.4, 0.4, 0.4) }
				)
				fade.Completed:Once(function()
					ghost:Destroy()
				end)
				fade:Play()
			end)
		end
	end

	local flightConn: RBXScriptConnection? = nil
	local CatapultArc = require(Shared:WaitForChild("config"):WaitForChild("Overhaul74Config"))

	local function _guideFlight(origin: Vector3, target: Vector3, flight: number): ()
		local character = _localPlayer.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if
			flight <= 0
			or not humanoid
			or not root
			or not root:IsA("BasePart")
			or humanoid.Health <= 0
		then
			return
		end
		if flightConn then
			flightConn:Disconnect()
		end
		local hrp: BasePart = root
		local gravity = Workspace.Gravity
		local rotation = hrp.CFrame.Rotation
		local elapsed = 0
		humanoid.PlatformStand = true
		local function finish(): ()
			if flightConn then
				flightConn:Disconnect()
				flightConn = nil
			end
			if humanoid.Parent then
				humanoid.PlatformStand = false
			end
		end
		flightConn = RunService.Heartbeat:Connect(function(dt: number)
			if not hrp.Parent or humanoid.Health <= 0 then
				finish()
				return
			end
			elapsed = math.min(elapsed + dt, flight)
			local point = CatapultArc.arcPoint(origin, target, flight, gravity, elapsed)
			local ahead = CatapultArc.arcPoint(
				origin,
				target,
				flight,
				gravity,
				math.min(elapsed + 0.05, flight)
			)
			hrp.CFrame = CFrame.new(point) * rotation
			hrp.AssemblyLinearVelocity = if elapsed < flight
				then (ahead - point) / 0.05
				else Vector3.zero
			if elapsed >= flight then
				finish()
			end
		end)
	end

	local function _handleCatapultLaunch(payload: unknown): ()
		if type(payload) ~= "table" then
			return
		end
		local data = payload :: any
		local telegraph = if type(data.telegraphSec) == "number" then data.telegraphSec else 0
		if typeof(data.origin) == "Vector3" then
			_swingCatapultArm(data.origin, telegraph)
		end
		if telegraph > 0 then
			task.wait(telegraph)
		end
		if
			typeof(data.origin) == "Vector3"
			and typeof(data.target) == "Vector3"
			and type(data.flightTime) == "number"
		then
			_spawnCatapultTrail(data.origin, data.target, data.flightTime)
		end
		-- O74: Flug deterministisch entlang des (serverseitig per Raycast geprueften) Bogens fuehren.
		-- Reine Physik streifte je nach Koerperlage Kanten (live: 0 bis 40 Studs Abweichung).
		if
			typeof(data.origin) == "Vector3"
			and typeof(data.target) == "Vector3"
			and type(data.flightTime) == "number"
		then
			_guideFlight(data.origin, data.target, data.flightTime)
		end
		FeedbackController.playCatapultLaunch()
		if
			_localPlayer:GetAttribute("DisableCameraShake") == true
			or _localPlayer:GetAttribute("ReducedMotion") == true
			or _isLowVfx()
		then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		fovToken += 1
		local token = fovToken
		baseFov = if camera.FieldOfView < 90 then camera.FieldOfView else baseFov
		TweenService:Create(
			camera,
			TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FieldOfView = baseFov + CATAPULT_FOV_KICK }
		):Play()
		task.delay(0.9, function()
			if token ~= fovToken then
				return
			end
			local cam = Workspace.CurrentCamera
			if cam then
				TweenService:Create(
					cam,
					TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ FieldOfView = baseFov }
				):Play()
			end
		end)
	end

	task.spawn(function()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if not remotesFolder then
			return
		end
		local remote = remotesFolder:WaitForChild("CatapultLaunchFx", 15)
		if remote and remote:IsA("RemoteEvent") then
			remote.OnClientEvent:Connect(_handleCatapultLaunch)
		end
		-- O73: Landing-Feedback (Impact-Punch + Sound; Punch respektiert DisableCameraShake selbst)
		local landRemote = remotesFolder:WaitForChild("CatapultLandFx", 15)
		if landRemote and landRemote:IsA("RemoteEvent") then
			landRemote.OnClientEvent:Connect(function()
				FeedbackController.impactPunch(1.2)
				FeedbackController.playSfx("TITAN_IMPACT")
			end)
		end
	end)
end)();

(function(): ()
	local MAX_LOOT_RAIN = 24
	local LOW_VFX_LOOT = 8
	local RAIN_DELAY = 2.4
	local RAIN_LIFETIME = 5.2
	local FADE_SECONDS = 0.6
	local MAGNET_AGE = 2.2
	local GRAVITY = 70
	local PEDESTAL_RADIUS = 28
	local PEDESTAL_TOP = 1.3
	local FLOOR_TOP = 0.75
	local FLAT = CFrame.Angles(0, 0, math.rad(90))
	local TitanConfigRain = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

	type LootBit = {
		part: Part,
		size: Vector3,
		isCoin: boolean,
		active: boolean,
		age: number,
		position: Vector3,
		velocity: Vector3,
		spin: Vector3,
		angle: Vector3,
	}

	local pool: { LootBit } = {}
	local folder: Folder? = nil
	local stepConn: RBXScriptConnection? = nil
	local rainToken = 0

	local function getFolder(): Folder
		local current = folder
		if current and current.Parent then
			return current
		end
		local created = Instance.new("Folder")
		created.Name = "TitanLootRain"
		created.Parent = _ensureVfxFolder()
		folder = created
		return created
	end

	local function getBit(index: number): LootBit
		local bit = pool[index]
		if bit then
			return bit
		end
		-- zwei von drei sind Muenzen, der Rest bunte Schrottstuecke
		local isCoin = index % 3 ~= 0
		local part = Instance.new("Part")
		part.Name = "LootRainBit_" .. tostring(index)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		local size: Vector3
		if isCoin then
			part.Shape = Enum.PartType.Cylinder
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(255, 200, 40)
			size = Vector3.new(0.5, 2.6, 2.6)
		else
			part.Material = Enum.Material.SmoothPlastic
			local colors = {
				Color3.fromRGB(0, 215, 255),
				Color3.fromRGB(255, 80, 190),
				Color3.fromRGB(110, 235, 80),
				Color3.fromRGB(255, 135, 40),
			}
			part.Color = colors[(index // 3 - 1) % #colors + 1]
			size = Vector3.new(1.7, 1, 1.4)
		end
		part.Size = size
		local created: LootBit = {
			part = part,
			size = size,
			isCoin = isCoin,
			active = false,
			age = 0,
			position = Vector3.zero,
			velocity = Vector3.zero,
			spin = Vector3.zero,
			angle = Vector3.zero,
		}
		pool[index] = created
		return created
	end

	local function stop(): ()
		if stepConn then
			stepConn:Disconnect()
			stepConn = nil
		end
		for _, bit in ipairs(pool) do
			bit.active = false
			bit.part.Parent = nil
		end
	end

	local function step(dt: number): ()
		local anyActive = false
		local delta = math.min(dt, 1 / 20)
		for _, bit in ipairs(pool) do
			if not bit.active then
				continue
			end
			bit.age += delta
			-- negatives Alter = wartet noch auf seinen Einsatz
			if bit.age < 0 then
				anyActive = true
				continue
			end
			if bit.age >= RAIN_LIFETIME then
				bit.active = false
				bit.part.Parent = nil
				continue
			end
			anyActive = true
			if not bit.part.Parent then
				bit.part.Parent = getFolder()
			end

			-- nach kurzem Liegen fliegt die Beute zur eigenen Figur
			local character = _localPlayer.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if bit.age >= MAGNET_AGE and root and root:IsA("BasePart") then
				local offset = root.Position - bit.position
				local travel = (40 + (bit.age - MAGNET_AGE) * 160) * delta
				if offset.Magnitude <= math.max(travel, 2) then
					bit.active = false
					bit.part.Parent = nil
					continue
				end
				bit.position += offset.Unit * travel
				bit.angle += bit.spin * delta
				bit.part.CFrame = CFrame.new(bit.position)
					* CFrame.Angles(bit.angle.X, bit.angle.Y, bit.angle.Z)
				continue
			end

			local velocity = bit.velocity - Vector3.new(0, GRAVITY * delta, 0)
			local position = bit.position + velocity * delta
			local center = TitanConfigRain.PIT_CENTER
			local radius = Vector2.new(position.X - center.X, position.Z - center.Z).Magnitude
			local floorY = if radius < PEDESTAL_RADIUS then PEDESTAL_TOP else FLOOR_TOP
			local restY = floorY + (if bit.isCoin then 0.2 else 0.4)
			local resting = false
			if position.Y <= restY and velocity.Y < 0 then
				position = Vector3.new(position.X, restY, position.Z)
				if velocity.Y > -8 then
					velocity = Vector3.zero
					resting = true
				else
					velocity = Vector3.new(velocity.X * 0.7, -velocity.Y * 0.5, velocity.Z * 0.7)
				end
			end
			bit.velocity = velocity
			bit.position = position

			local rotation: CFrame
			if resting then
				rotation = CFrame.Angles(0, bit.angle.Y, 0)
				if bit.isCoin then
					rotation *= FLAT
				end
			else
				bit.angle += bit.spin * delta
				rotation = CFrame.Angles(bit.angle.X, bit.angle.Y, bit.angle.Z)
			end
			bit.part.CFrame = CFrame.new(position) * rotation

			local fade = math.clamp((RAIN_LIFETIME - bit.age) / FADE_SECONDS, 0, 1)
			bit.part.Size = bit.size * math.max(0.05, fade)
		end
		if not anyActive then
			stop()
		end
	end

	local function startRain(): ()
		stop()
		local count = if _isLowVfx() then LOW_VFX_LOOT else MAX_LOOT_RAIN
		local center = TitanConfigRain.PIT_CENTER
		for index = 1, count do
			local bit = getBit(index)
			local angle = (index / count) * math.pi * 2 + _rng:NextNumber(-0.2, 0.2)
			local radius = _rng:NextNumber(6, 24)
			local outward = Vector3.new(math.cos(angle), 0, math.sin(angle))
			bit.active = true
			bit.age = -_rng:NextNumber(0, 1.2)
			bit.position = center + outward * radius + Vector3.new(0, _rng:NextNumber(20, 34), 0)
			bit.velocity = outward * _rng:NextNumber(1, 7)
				+ Vector3.new(0, _rng:NextNumber(-4, 8), 0)
			bit.angle = Vector3.new(0, _rng:NextNumber(0, math.pi * 2), 0)
			bit.spin =
				Vector3.new(_rng:NextNumber(-9, 9), _rng:NextNumber(-9, 9), _rng:NextNumber(-9, 9))
		end
		FeedbackController.playSfx("CASH_SELL")
		stepConn = RunService.Heartbeat:Connect(step)
	end

	task.spawn(function()
		Remotes.get("TitanCollapseFinisher").OnClientEvent:Connect(function()
			rainToken += 1
			local token = rainToken
			task.delay(RAIN_DELAY, function()
				if token == rainToken then
					startRain()
				end
			end)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player == _localPlayer then
			rainToken += 1
			stop()
		end
	end)
end)()

return CombatVfxController
