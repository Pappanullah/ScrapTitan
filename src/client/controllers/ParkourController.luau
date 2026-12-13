--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

-- Require Sounds to ensure SoundKey types stay aligned with shared config
local Shared = ReplicatedStorage:WaitForChild("Shared")
local _Sounds = require(Shared:WaitForChild("config"):WaitForChild("Sounds"))

local ParkourController = {}

local SLIDE_DURATION = 0.65
local SLIDE_COOLDOWN = 2.0
local SLIDE_SPEED = 46
local SLIDE_CAMERA_OFFSET = Vector3.new(0, -1.5, 0)

local DASH_DURATION = 0.35
local DASH_COOLDOWN = 3.5
local DASH_SPEED = 55
local DASH_UPWARD_LIFT = 14
local DEFAULT_FOV = 70
local DASH_FOV = 80

local _localPlayer = Players.LocalPlayer
local _initialized = false
local _isSliding = false
local _isDashing = false
local _lastSlideAt = -SLIDE_COOLDOWN
local _lastDashAt = -DASH_COOLDOWN

local function _getAliveCharacter(): (BasePart?, Humanoid?)
	local character = _localPlayer.Character
	if not character then
		return nil, nil
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end
	return hrp, humanoid
end

local function _spawnSlideSparks(hrp: BasePart): ()
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "SlideFloorSparks"
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 95, 20))
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new(0.25, 0.04)
	emitter.Lifetime = NumberRange.new(0.15, 0.3)
	emitter.Speed = NumberRange.new(8, 16)
	emitter.SpreadAngle = Vector2.new(35, 35)
	emitter.EmissionDirection = Enum.NormalId.Back
	emitter.Acceleration = Vector3.new(0, -28, 0)
	emitter.Rate = 75
	emitter.Parent = hrp

	task.delay(SLIDE_DURATION, function()
		if emitter.Parent then
			emitter.Enabled = false
		end
		task.delay(0.35, function()
			if emitter.Parent then
				emitter:Destroy()
			end
		end)
	end)
end

local function _spawnDashTrail(hrp: BasePart): ()
	local attTop = Instance.new("Attachment")
	attTop.Name = "DashTrailTop"
	attTop.Position = Vector3.new(0, 1.2, 0)
	attTop.Parent = hrp

	local attBottom = Instance.new("Attachment")
	attBottom.Name = "DashTrailBottom"
	attBottom.Position = Vector3.new(0, -1.2, 0)
	attBottom.Parent = hrp

	local trail = Instance.new("Trail")
	trail.Name = "AirDashTrail"
	trail.Attachment0 = attTop
	trail.Attachment1 = attBottom
	trail.Color = ColorSequence.new(Color3.fromRGB(80, 245, 255), Color3.fromRGB(0, 175, 255))
	trail.LightEmission = 1
	trail.Lifetime = 0.25
	trail.MinLength = 0.1
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Transparency = NumberSequence.new(0.15, 1)
	trail.Parent = hrp

	task.delay(DASH_DURATION, function()
		if trail.Parent then
			trail.Enabled = false
		end
		task.delay(0.3, function()
			if trail.Parent then
				trail:Destroy()
			end
			if attTop.Parent then
				attTop:Destroy()
			end
			if attBottom.Parent then
				attBottom:Destroy()
			end
		end)
	end)
end

local function _pulseDashFov(): ()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	TweenService:Create(
		camera,
		TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ FieldOfView = DASH_FOV }
	):Play()

	task.delay(0.14, function()
		local currentCam = Workspace.CurrentCamera
		if currentCam then
			TweenService:Create(
				currentCam,
				TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ FieldOfView = DEFAULT_FOV }
			):Play()
		end
	end)
end

local function _triggerPowerSlide(): ()
	local now = os.clock()
	if _isSliding or (now - _lastSlideAt) < SLIDE_COOLDOWN then
		return
	end

	local hrp, humanoid = _getAliveCharacter()
	if not hrp or not humanoid then
		return
	end
	if humanoid.MoveDirection.Magnitude <= 0.1 then
		return
	end

	_lastSlideAt = now
	_isSliding = true

	local look = hrp.CFrame.LookVector
	hrp.AssemblyLinearVelocity =
		Vector3.new(look.X * SLIDE_SPEED, hrp.AssemblyLinearVelocity.Y, look.Z * SLIDE_SPEED)

	TweenService:Create(
		humanoid,
		TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CameraOffset = SLIDE_CAMERA_OFFSET }
	):Play()

	_spawnSlideSparks(hrp)
	FeedbackController.playSfx("ZIPLINE_WHOOSH")

	task.delay(SLIDE_DURATION, function()
		_isSliding = false
		if humanoid.Parent then
			TweenService:Create(
				humanoid,
				TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ CameraOffset = Vector3.zero }
			):Play()
		end
	end)
end

local function _triggerAirDash(): ()
	local now = os.clock()
	if _isDashing or (now - _lastDashAt) < DASH_COOLDOWN then
		return
	end

	local hrp, humanoid = _getAliveCharacter()
	if not hrp or not humanoid then
		return
	end

	_lastDashAt = now
	_isDashing = true

	local moveDir = humanoid.MoveDirection
	local dashDir = if moveDir.Magnitude > 0.1 then moveDir.Unit else hrp.CFrame.LookVector
	hrp.AssemblyLinearVelocity = dashDir * DASH_SPEED + Vector3.new(0, DASH_UPWARD_LIFT, 0)

	_spawnDashTrail(hrp)
	_pulseDashFov()
	FeedbackController.playSfx("JETPACK_BOOST")

	task.delay(DASH_DURATION, function()
		_isDashing = false
	end)
end

function ParkourController.isSliding(): boolean
	return _isSliding
end

function ParkourController.isDashing(): boolean
	return _isDashing
end

function ParkourController.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end

		if input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.LeftControl then
			_triggerPowerSlide()
		elseif input.KeyCode == Enum.KeyCode.Q then
			_triggerAirDash()
		end
	end)

	_localPlayer.CharacterAdded:Connect(function()
		_isSliding = false
		_isDashing = false
	end)
end

return ParkourController
