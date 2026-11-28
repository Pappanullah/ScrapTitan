--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AlarmAtmosphereController = {}

local _isAlarmActive = false

local function _ensureAtmosphere(): Atmosphere
	local existing = Lighting:FindFirstChildOfClass("Atmosphere")
	if existing then
		return existing
	end
	local atmo = Instance.new("Atmosphere")
	atmo.Name = "ScrapTitanAtmosphere"
	atmo.Density = 0.18
	atmo.Offset = 0.25
	atmo.Color = Color3.fromRGB(210, 225, 240)
	atmo.Decay = Color3.fromRGB(140, 155, 175)
	atmo.Glare = 0.1
	atmo.Haze = 0.5
	atmo.Parent = Lighting
	return atmo
end

local function _playOneShotSound(soundId: string, volume: number, playbackSpeed: number): ()
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed
	sound.Parent = SoundService
	pcall(function()
		sound:Play()
	end)
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
	task.delay(6, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

local function _applyMood(alarmActive: boolean): ()
	local atmo = _ensureAtmosphere()
	local tweenInfo = TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	if alarmActive then
		TweenService:Create(Lighting, tweenInfo, {
			Ambient = Color3.fromRGB(85, 22, 22),
			OutdoorAmbient = Color3.fromRGB(110, 30, 30),
			Brightness = 1.2,
		}):Play()
		TweenService:Create(atmo, tweenInfo, {
			Density = 0.55,
			Color = Color3.fromRGB(175, 35, 35),
			Decay = Color3.fromRGB(95, 18, 18),
			Glare = 0.4,
			Haze = 2.0,
		}):Play()
	else
		TweenService:Create(Lighting, tweenInfo, {
			Ambient = Color3.fromRGB(115, 120, 130),
			OutdoorAmbient = Color3.fromRGB(140, 145, 155),
			Brightness = 2.2,
		}):Play()
		TweenService:Create(atmo, tweenInfo, {
			Density = 0.18,
			Color = Color3.fromRGB(210, 225, 240),
			Decay = Color3.fromRGB(140, 155, 175),
			Glare = 0.1,
			Haze = 0.5,
		}):Play()
	end
end

function AlarmAtmosphereController.init(): ()
	_applyMood(false)

	Remotes.get("CoreAlarmState").OnClientEvent:Connect(function(payload: Remotes.CoreAlarmPayload)
		if payload.active and not _isAlarmActive then
			_isAlarmActive = true
			_applyMood(true)
			_playOneShotSound("rbxassetid://9114222045", 0.7, 0.72)
		elseif not payload.active and _isAlarmActive then
			_isAlarmActive = false
			_applyMood(false)
		end
	end)

	Remotes.get("SabotageFeedback").OnClientEvent:Connect(function(payload: Remotes.SabotageFeedbackPayload)
		if payload.isDockAlarm then
			_playOneShotSound("rbxassetid://9114222045", 0.85, 1.45)
		end
	end)
end

return AlarmAtmosphereController
