--!strict

local HapticService = game:GetService("HapticService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AudioEngineController = {}

local MIX_GROUP_NAME = "ScrapTitanAudioMix"
local AMBIENT_HUM_SOUND_ID = "rbxasset://sounds/bass.wav"
local AMBIENT_HUM_VOLUME = 0.06
local AMBIENT_HUM_PITCH = 0.35

local BASE_EQ_LOW_GAIN = 0
local BASE_EQ_HIGH_GAIN = 0
local BASE_REVERB_DRY_LEVEL = 0
local BASE_REVERB_WET_LEVEL = -80

local ALARM_EQ_LOW_GAIN = 4
local ALARM_EQ_HIGH_GAIN = -3
local ALARM_REVERB_DRY_LEVEL = -2
local ALARM_REVERB_WET_LEVEL = -10

local _initialized = false
local _hapticToken = 0
local _soundGroup: SoundGroup? = nil
local _equalizer: EqualizerSoundEffect? = nil
local _reverb: ReverbSoundEffect? = nil
local _ambientHum: Sound? = nil

local function _applyAlarmMix(active: boolean): ()
	if _equalizer then
		_equalizer.LowGain = if active then ALARM_EQ_LOW_GAIN else BASE_EQ_LOW_GAIN
		_equalizer.HighGain = if active then ALARM_EQ_HIGH_GAIN else BASE_EQ_HIGH_GAIN
	end

	if _reverb then
		_reverb.DryLevel = if active then ALARM_REVERB_DRY_LEVEL else BASE_REVERB_DRY_LEVEL
		_reverb.WetLevel = if active then ALARM_REVERB_WET_LEVEL else BASE_REVERB_WET_LEVEL
	end
end

local function _setupAudioMix(): ()
	local existingGroup = SoundService:FindFirstChild(MIX_GROUP_NAME)
	local group: SoundGroup
	if existingGroup and existingGroup:IsA("SoundGroup") then
		group = existingGroup
	else
		group = Instance.new("SoundGroup")
		group.Name = MIX_GROUP_NAME
		group.Volume = 1
		group.Parent = SoundService
	end
	_soundGroup = group

	local eq = group:FindFirstChildOfClass("EqualizerSoundEffect")
	if not eq then
		eq = Instance.new("EqualizerSoundEffect")
		eq.Name = "MixEqualizer"
		eq.MidGain = 0
		eq.Parent = group
	end
	_equalizer = eq

	local reverb = group:FindFirstChildOfClass("ReverbSoundEffect")
	if not reverb then
		reverb = Instance.new("ReverbSoundEffect")
		reverb.Name = "MixReverb"
		reverb.DecayTime = 1.4
		reverb.Density = 0.8
		reverb.Diffusion = 0.8
		reverb.Parent = group
	end
	_reverb = reverb

	_applyAlarmMix(false)

	local existingAmbient = group:FindFirstChild("IndustrialAmbientHum")
	local ambient: Sound
	if existingAmbient and existingAmbient:IsA("Sound") then
		ambient = existingAmbient
	else
		ambient = Instance.new("Sound")
		ambient.Name = "IndustrialAmbientHum"
		ambient.SoundId = AMBIENT_HUM_SOUND_ID
		ambient.Volume = AMBIENT_HUM_VOLUME
		ambient.PlaybackSpeed = AMBIENT_HUM_PITCH
		ambient.Looped = true
		ambient.SoundGroup = group
		ambient.Parent = group
	end
	_ambientHum = ambient

	if not ambient.IsPlaying then
		pcall(function()
			ambient:Play()
		end)
	end
end

function AudioEngineController.pulseHaptic(intensity: number, duration: number): ()
	local clampedIntensity = math.clamp(intensity, 0, 1)
	local clampedDuration = math.max(0.01, duration)
	if clampedIntensity <= 0 then
		return
	end

	local okSupported, isSupported = pcall(function(): boolean
		return HapticService:IsVibrationSupported(Enum.UserInputType.Gamepad1)
	end)
	if not okSupported or not isSupported then
		return
	end

	_hapticToken += 1
	local token = _hapticToken

	pcall(function()
		HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, clampedIntensity)
	end)

	task.delay(clampedDuration, function()
		if _hapticToken ~= token then
			return
		end
		pcall(function()
			HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
		end)
	end)
end

function AudioEngineController.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_setupAudioMix()

	Remotes.get("CoreAlarmState").OnClientEvent:Connect(function(payload: Remotes.CoreAlarmPayload)
		_applyAlarmMix(payload.active == true)
	end)

	Remotes.get("DamageNumber").OnClientEvent:Connect(function(payload: Remotes.DamageNumberPayload)
		if payload.isOverdrive then
			AudioEngineController.pulseHaptic(0.55, 0.1)
		elseif payload.isCrit then
			AudioEngineController.pulseHaptic(0.35, 0.08)
		end
	end)

	Remotes.get("CutVfx").OnClientEvent:Connect(function(payload: Remotes.CutVfxPayload)
		if payload.detached then
			AudioEngineController.pulseHaptic(0.5, 0.14)
		end
	end)

	Remotes.get("TitanImpact").OnClientEvent:Connect(function(_payload: Remotes.TitanImpactPayload)
		AudioEngineController.pulseHaptic(0.9, 0.35)
	end)
end

return AudioEngineController
