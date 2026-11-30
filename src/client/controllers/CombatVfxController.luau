--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

type AudioEngineLike = {
	pulseHaptic: (number, number) -> (),
}

local CombatVfxController = {}

local MAX_DEBRIS_SHARDS = 30
local SHARD_LIFETIME = 1.1
local SHARDS_PER_DETACH = 5
local DAMAGE_NUMBER_DURATION = 0.75
local RAILGUN_VFX_DURATION = 0.55
local IMPACT_RING_DURATION = 0.22
local DEFAULT_FOV = 70
local IMPACT_PULSE_FOV = 73.5

local _localPlayer = Players.LocalPlayer
local _rng = Random.new()
local _initialized = false
local _activeDebrisCount = 0
local _vfxFolder: Folder? = nil
local _audioEngineResolved = false
local _audioEngine: AudioEngineLike? = nil
local _fovPulseToken = 0
local _activeFovTween: Tween? = nil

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
	local ringCFrame = CFrame.new(center + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90))

	local ring = Instance.new("Part")
	ring.Name = "TelegraphRing_" .. payload.kind
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = payload.accentColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.45
	ring.Size = Vector3.new(0.22, startDiameter, startDiameter)
	ring.CFrame = ringCFrame
	ring.Parent = folder

	local growTween = TweenService:Create(
		ring,
		TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Size = Vector3.new(0.22, targetDiameter, targetDiameter),
			Transparency = 0.2,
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
		ring.Transparency = 0.2 + pulse * 0.35
	end)

	task.delay(duration, function()
		if pulseConn.Connected then
			pulseConn:Disconnect()
		end
		if not ring.Parent then
			return
		end
		ring.Color = Color3.new(1, 1, 1)
		ring.Transparency = 0.05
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
		beam.CFrame = CFrame.new(origin) * CFrame.Angles(0, angle, 0) * CFrame.new(length * 0.5, 0, 0)

		if alpha >= 1 then
			sweepConn:Disconnect()
			beam:Destroy()
		end
	end)
end

local function _handleBossAttackTelegraph(payload: Remotes.BossAttackTelegraphPayload): ()
	if payload.kind == "LaserSweep" then
		_spawnLaserSweepTelegraph(payload)
	else
		_spawnRingTelegraph(payload)
	end
end

local function _triggerImpactJuiceKick(payload: Remotes.DamageNumberPayload): ()
	-- Subtle FOV pulse (70 -> 73.5 -> 70), respecting DisableCameraShake
	if _localPlayer:GetAttribute("DisableCameraShake") ~= true then
		local camera = Workspace.CurrentCamera
		if camera then
			_fovPulseToken += 1
			local token = _fovPulseToken

			if _activeFovTween then
				_activeFovTween:Cancel()
				_activeFovTween = nil
			end

			local pulseIn = TweenService:Create(
				camera,
				TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ FieldOfView = IMPACT_PULSE_FOV }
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
	end

	-- Tiny expanding glowing neon impact ring at payload.position (0.22s tween)
	local folder = _ensureVfxFolder()
	local ringColor = if payload.isCrit
		then Color3.fromRGB(255, 215, 70)
		else Color3.fromRGB(80, 245, 255)

	local ring = Instance.new("Part")
	ring.Name = "ImpactJuiceRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = ringColor
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Transparency = 0.08
	ring.Size = Vector3.new(0.16, 1.2, 1.2)
	ring.CFrame = CFrame.new(payload.position)
		* CFrame.Angles(
			_rng:NextNumber(-0.35, 0.35),
			_rng:NextNumber(0, math.pi * 2),
			math.rad(90)
		)
	ring.Parent = folder

	local ringLight = Instance.new("PointLight")
	ringLight.Name = "ImpactJuiceLight"
	ringLight.Color = ringColor
	ringLight.Brightness = 4
	ringLight.Range = 10
	ringLight.Parent = ring

	local ringInfo = TweenInfo.new(IMPACT_RING_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ringLight, ringInfo, {
		Brightness = 0,
		Range = 2,
	}):Play()

	local ringTween = TweenService:Create(ring, ringInfo, {
		Size = Vector3.new(0.08, 6.2, 6.2),
		Transparency = 1,
	})
	ringTween:Play()
	ringTween.Completed:Connect(function()
		if ring.Parent then
			ring:Destroy()
		end
	end)
end

local function _handleDamageNumber(payload: Remotes.DamageNumberPayload): ()
	if payload.isCrit or payload.isOverdrive then
		_triggerImpactJuiceKick(payload)
	end

	if _localPlayer:GetAttribute("HideDamageNumbers") == true then
		return
	end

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
	billboard.Size = UDim2.fromOffset(180, 46)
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

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = prefix .. tostring(payload.amount)
	label.TextColor3 = textColor
	label.TextStrokeColor3 = Color3.fromRGB(12, 14, 18)
	label.TextStrokeTransparency = 0.15
	label.Parent = billboard

	local tweenInfo = TweenInfo.new(DAMAGE_NUMBER_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(anchor, tweenInfo, {
		Position = startPos + Vector3.new(0, 3.6, 0),
	}):Play()

	local textTween = TweenService:Create(label, tweenInfo, {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	textTween:Play()
	textTween.Completed:Connect(function()
		if anchor.Parent then
			anchor:Destroy()
		end
	end)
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
	shard.CanQuery = false
	shard.CFrame = CFrame.new(origin) * CFrame.Angles(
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
	shard.AssemblyAngularVelocity = Vector3.new(
		_rng:NextNumber(-14, 14),
		_rng:NextNumber(-14, 14),
		_rng:NextNumber(-14, 14)
	)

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

local function _handleCutVfx(payload: Remotes.CutVfxPayload): ()
	if payload.detached ~= true then
		return
	end

	for _ = 1, SHARDS_PER_DETACH do
		if _activeDebrisCount >= MAX_DEBRIS_SHARDS then
			break
		end
		_spawnMetalShard(payload.hitPos, payload.beamColor)
	end
end

local function _handleRailgunFireVfx(payload: Remotes.RailgunFirePayload): ()
	local folder = _ensureVfxFolder()
	local origin = payload.origin
	local target = payload.target
	local beamColor = payload.color or Color3.fromRGB(0, 235, 255)
	local fadeInfo = TweenInfo.new(RAILGUN_VFX_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	FeedbackController.shake(0.65, 0.35)
	FeedbackController.playSfx("TITAN_IMPACT")
	local audioEngine = _getAudioEngine()
	if audioEngine then
		audioEngine.pulseHaptic(0.95, 0.3)
	end

	local delta = target - origin
	local dist = delta.Magnitude
	if dist >= 0.05 then
		local mid = (origin + target) * 0.5
		local beamCFrame = CFrame.lookAt(mid, target) * CFrame.Angles(0, math.rad(90), 0)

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
		beam.Size = Vector3.new(dist, 1.6, 1.6)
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
		core.Size = Vector3.new(dist, 0.65, 0.65)
		core.CFrame = beamCFrame
		core.Parent = folder

		local coreTween = TweenService:Create(
			core,
			TweenInfo.new(RAILGUN_VFX_DURATION * 0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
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
	muzzle.Color = Color3.fromRGB(220, 250, 255)
	muzzle.Anchored = true
	muzzle.CanCollide = false
	muzzle.CanQuery = false
	muzzle.CastShadow = false
	muzzle.Transparency = 0.05
	muzzle.Size = Vector3.new(3.2, 3.2, 3.2)
	muzzle.Position = origin
	muzzle.Parent = folder

	local muzzleLight = Instance.new("PointLight")
	muzzleLight.Name = "RailgunMuzzleLight"
	muzzleLight.Color = beamColor
	muzzleLight.Brightness = 10
	muzzleLight.Range = 36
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
end

function CombatVfxController.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_ensureVfxFolder()

	Remotes.get("BossAttackTelegraph").OnClientEvent:Connect(_handleBossAttackTelegraph)
	Remotes.get("DamageNumber").OnClientEvent:Connect(_handleDamageNumber)
	Remotes.get("CutVfx").OnClientEvent:Connect(_handleCutVfx)
	Remotes.get("RailgunFireVfx").OnClientEvent:Connect(_handleRailgunFireVfx)
end

return CombatVfxController
