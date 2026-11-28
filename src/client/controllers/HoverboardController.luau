--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local FOV_ACTIVE = 76
local FOV_DEFAULT = 70
local FOV_TWEEN_INFO = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local HoverboardController = {}
local _initialized = false
local _fovTween: Tween? = nil

local function _onInputBegan(input: InputObject, gameProcessed: boolean): ()
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.V then
		Remotes.get("ToggleHoverboard"):FireServer()
	end
end

local function _onHoverboardState(active: boolean): ()
	local camera = Workspace.CurrentCamera
	if camera then
		if _fovTween then
			_fovTween:Cancel()
		end
		local tween = TweenService:Create(camera, FOV_TWEEN_INFO, {
			FieldOfView = if active then FOV_ACTIVE else FOV_DEFAULT,
		})
		_fovTween = tween
		tween:Play()
	end

	if active then
		FeedbackController.playSfx("JETPACK_BOOST")
	end
end

function HoverboardController.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	UserInputService.InputBegan:Connect(_onInputBegan)
	Remotes.get("HoverboardState").OnClientEvent:Connect(_onHoverboardState)
end

return HoverboardController
