--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local CutterVfxController = {}
local _localPlayer = Players.LocalPlayer

local function _findNozzleAttachment(player: Player): Attachment?
	local char = player.Character
	if not char then
		return nil
	end
	local cutter = char:FindFirstChild("EquippedCutter")
	if cutter then
		local att = cutter:FindFirstChild("NozzleAttachment", true)
		if att and att:IsA("Attachment") then
			return att
		end
	end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if hand and hand:IsA("BasePart") then
		local existing = hand:FindFirstChild("FallbackNozzleAtt")
		if existing and existing:IsA("Attachment") then
			return existing
		end
		local att = Instance.new("Attachment")
		att.Name = "FallbackNozzleAtt"
		att.Parent = hand
		return att
	end
	return nil
end

local function _spawnCutBeamAndSparks(payload: Remotes.CutVfxPayload): ()
	if FeatureFlags.NEW_CUT then
		return -- CutFeelController uebernimmt
	end
	local att0 = _findNozzleAttachment(payload.cutterPlayer)

	local hitAnchor = Instance.new("Part")
	hitAnchor.Name = "CutHitAnchor"
	hitAnchor.Size = Vector3.new(0.4, 0.4, 0.4)
	hitAnchor.Position = payload.hitPos
	hitAnchor.Anchored = true
	hitAnchor.CanCollide = false
	hitAnchor.CanQuery = false
	hitAnchor.Transparency = 1
	hitAnchor.Parent = Workspace

	local att1 = Instance.new("Attachment")
	att1.Parent = hitAnchor

	-- Dynamisches PointLight am Schnittpunkt
	local light = Instance.new("PointLight")
	light.Color = payload.beamColor
	light.Range = 16
	light.Brightness = 3.2
	light.Parent = hitAnchor

	-- Glühende Schweißfunken
	local sparks = Instance.new("ParticleEmitter")
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 255, 220), payload.beamColor)
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.28, 0.04)
	sparks.Lifetime = NumberRange.new(0.18, 0.38)
	sparks.Speed = NumberRange.new(12, 26)
	sparks.SpreadAngle = Vector2.new(85, 85)
	sparks.Acceleration = Vector3.new(0, -32, 0)
	sparks.Rate = 0
	sparks.Parent = hitAnchor
	sparks:Emit(if payload.isCrit then 28 else 18)

	if payload.isCrit and payload.cutterPlayer == _localPlayer then
		FeedbackController.playSfx("CRIT_HIT")
	end

	if att0 then
		local outerBeam = Instance.new("Beam")
		outerBeam.Attachment0 = att0
		outerBeam.Attachment1 = att1
		outerBeam.Color = ColorSequence.new(payload.beamColor)
		outerBeam.Width0 = 0.24
		outerBeam.Width1 = 0.42
		outerBeam.LightEmission = 1
		outerBeam.FaceCamera = true
		outerBeam.Transparency = NumberSequence.new(0.15)
		outerBeam.Parent = hitAnchor

		local coreBeam = Instance.new("Beam")
		coreBeam.Attachment0 = att0
		coreBeam.Attachment1 = att1
		coreBeam.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		coreBeam.Width0 = 0.08
		coreBeam.Width1 = 0.14
		coreBeam.LightEmission = 1
		coreBeam.FaceCamera = true
		coreBeam.Parent = hitAnchor
	end

	-- Glüh-Fortschritt auf dem geschnittenen Teil
	if payload.targetPart and payload.targetPart.Parent then
		local glow = payload.targetPart:FindFirstChild("CutHeatGlow")
		if not glow or not glow:IsA("Highlight") then
			local h = Instance.new("Highlight")
			h.Name = "CutHeatGlow"
			h.OutlineColor = Color3.fromRGB(255, 235, 160)
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Parent = payload.targetPart
			glow = h
		end
		local heatHighlight = glow :: Highlight
		local heat = 1 - math.clamp(payload.hpRatio, 0, 1)
		heatHighlight.FillColor = Color3.fromRGB(255, 110, 35)
			:Lerp(Color3.fromRGB(255, 245, 210), heat)
		heatHighlight.FillTransparency = math.clamp(0.8 - heat * 0.55, 0.2, 0.85)
		heatHighlight.OutlineTransparency = 1 -- nur Glut-Farbe, den Rand zeigt das Zielfeld
	end

	-- Abtrenn-Burst (Metall-Bruch, Rauchwolke, Hitstop-FOV-Kick)
	if payload.detached then
		local debris = Instance.new("ParticleEmitter")
		debris.Color =
			ColorSequence.new(Color3.fromRGB(255, 195, 95), Color3.fromRGB(110, 115, 125))
		debris.LightEmission = 0.8
		debris.Size = NumberSequence.new(0.55, 0.1)
		debris.Lifetime = NumberRange.new(0.4, 0.75)
		debris.Speed = NumberRange.new(16, 36)
		debris.SpreadAngle = Vector2.new(180, 180)
		debris.Acceleration = Vector3.new(0, -45, 0)
		debris.Rate = 0
		debris.Parent = hitAnchor
		debris:Emit(32)

		local smoke = Instance.new("ParticleEmitter")
		smoke.Color = ColorSequence.new(Color3.fromRGB(145, 150, 158))
		smoke.Size = NumberSequence.new(1.5, 4.2)
		smoke.Transparency = NumberSequence.new(0.35, 1)
		smoke.Lifetime = NumberRange.new(0.6, 1.1)
		smoke.Speed = NumberRange.new(4, 10)
		smoke.Rate = 0
		smoke.Parent = hitAnchor
		smoke:Emit(20)

		if payload.cutterPlayer == _localPlayer then
			FeedbackController.playSfx("PART_DETACH")
			FeedbackController.shake(0.5, 0.28)
			local camera = Workspace.CurrentCamera
			if camera then
				TweenService:Create(
					camera,
					TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = 74 }
				):Play()
				task.delay(0.08, function()
					if camera then
						TweenService:Create(
							camera,
							TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ FieldOfView = 70 }
						):Play()
					end
				end)
			end
		end
	end

	task.delay(0.28, function()
		if hitAnchor.Parent then
			hitAnchor:Destroy()
		end
	end)
end

local function _spawnMagnetBeam(payload: Remotes.MagnetBeamPayload): ()
	local aChar = payload.attacker.Character
	local vChar = payload.victim.Character
	local aHrp = if aChar then aChar:FindFirstChild("HumanoidRootPart") else nil
	local vHrp = if vChar then vChar:FindFirstChild("HumanoidRootPart") else nil
	if not aHrp or not aHrp:IsA("BasePart") or not vHrp or not vHrp:IsA("BasePart") then
		return
	end

	local att0 = Instance.new("Attachment")
	att0.Parent = aHrp
	local att1 = Instance.new("Attachment")
	att1.Parent = vHrp

	local beam = Instance.new("Beam")
	beam.Attachment0 = att0
	beam.Attachment1 = att1
	beam.Color = ColorSequence.new(Color3.fromRGB(0, 240, 255), Color3.fromRGB(255, 55, 75))
	beam.Width0 = 0.45
	beam.Width1 = 0.65
	beam.CurveSize0 = 3.5
	beam.CurveSize1 = -3.5
	beam.LightEmission = 1
	beam.FaceCamera = true
	beam.Parent = aHrp

	if payload.attacker == _localPlayer or payload.victim == _localPlayer then
		FeedbackController.playSfx("MAGNET_SNATCH")
		FeedbackController.shake(0.4, 0.25)
	end

	task.delay(0.55, function()
		if beam.Parent then
			beam:Destroy()
		end
		if att0.Parent then
			att0:Destroy()
		end
		if att1.Parent then
			att1:Destroy()
		end
	end)
end

function CutterVfxController.init(): ()
	Remotes.get("CutVfx").OnClientEvent:Connect(function(payload: Remotes.CutVfxPayload)
		_spawnCutBeamAndSparks(payload)
	end)

	Remotes.get("MagnetBeamVfx").OnClientEvent:Connect(function(payload: Remotes.MagnetBeamPayload)
		_spawnMagnetBeam(payload)
	end)
end

return CutterVfxController
