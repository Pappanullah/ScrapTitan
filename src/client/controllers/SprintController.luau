--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sounds = require(Shared:WaitForChild("config"):WaitForChild("Sounds"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local SprintController = {}

local _localPlayer = Players.LocalPlayer
local _stamina = 100
local _lastBoostAt = 0
local BOOST_COOLDOWN = 2.2
local BOOST_COST = 35

local function _spawnJetpackBurst(hrp: BasePart): ()
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 175, 60), Color3.fromRGB(255, 70, 35))
	emitter.Size = NumberSequence.new(0.7, 0.1)
	emitter.Lifetime = NumberRange.new(0.2, 0.35)
	emitter.Speed = NumberRange.new(6, 12)
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.Rate = 80
	emitter.Parent = hrp

	task.delay(0.28, function()
		emitter.Enabled = false
		task.delay(0.4, function()
			if emitter.Parent then
				emitter:Destroy()
			end
		end)
	end)
end

function SprintController.triggerBoost(): ()
	local now = os.clock()
	if now - _lastBoostAt < BOOST_COOLDOWN or _stamina < BOOST_COST then
		return
	end

	local character = _localPlayer.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return
	end

	_lastBoostAt = now
	_stamina = math.max(0, _stamina - BOOST_COST)

	-- Kleiner Jetpack-Hop + FOV-Kick (respektiert Server-WalkSpeed)
	humanoid.Jump = true
	hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 42, hrp.AssemblyLinearVelocity.Z)
		+ hrp.CFrame.LookVector * 22

	_spawnJetpackBurst(hrp)
	FeedbackController.playSfx("JETPACK_BOOST")

	local camera = Workspace.CurrentCamera
	if camera then
		TweenService:Create(
			camera,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FieldOfView = 78 }
		):Play()
		task.delay(0.25, function()
			if camera then
				TweenService:Create(
					camera,
					TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ FieldOfView = 70 }
				):Play()
			end
		end)
	end
end

function SprintController.getStamina(): number
	return _stamina
end

function SprintController.init(): ()
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.LeftShift then
			SprintController.triggerBoost()
		end
	end)

	RunService.Heartbeat:Connect(function(dt: number)
		_stamina = math.min(100, _stamina + dt * 16)
	end)
end

return SprintController
