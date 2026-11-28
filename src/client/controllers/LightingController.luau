--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local LightingController = {}

local _isAlarmActive = false
local _ashPart: BasePart? = nil
local _ashEmitter: ParticleEmitter? = nil
local _flickerLight: PointLight? = nil
local _flickerConn: RBXScriptConnection? = nil
local _flickerTime = 0

local function _ensureAtmosphere(): Atmosphere
	local existing = Lighting:FindFirstChildOfClass("Atmosphere")
	if existing then
		return existing
	end
	local atmo = Instance.new("Atmosphere")
	atmo.Name = "ScrapTitanAtmosphere"
	atmo.Parent = Lighting
	return atmo
end

local function _ensureBloom(): BloomEffect
	local existing = Lighting:FindFirstChildOfClass("BloomEffect")
	if existing then
		return existing
	end
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "ScrapTitanBloom"
	bloom.Parent = Lighting
	return bloom
end

local function _ensureColorCorrection(): ColorCorrectionEffect
	local existing = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if existing then
		return existing
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ScrapTitanColorCorrection"
	cc.Parent = Lighting
	return cc
end

local function _ensureHorrorParticles(): (ParticleEmitter, PointLight)
	if _ashEmitter and _flickerLight and _ashPart and _ashPart.Parent then
		return _ashEmitter, _flickerLight
	end

	local part = Instance.new("Part")
	part.Name = "HorrorLightEmitterRig"
	part.Size = Vector3.new(90, 2, 90)
	part.Position = Vector3.new(0, 28, 0)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Transparency = 1
	part.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "HorrorAshEmbers"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 75, 45)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 190, 70)),
	})
	emitter.LightEmission = 0.85
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(3, 6)
	emitter.Rate = 45
	emitter.Speed = NumberRange.new(2, 6)
	emitter.Acceleration = Vector3.new(1.5, -2.5, -1)
	emitter.Enabled = false
	emitter.Parent = part

	local light = Instance.new("PointLight")
	light.Name = "AlarmFlickerLight"
	light.Color = Color3.fromRGB(255, 45, 45)
	light.Range = 60
	light.Brightness = 0
	light.Enabled = false
	light.Parent = part

	_ashPart = part
	_ashEmitter = emitter
	_flickerLight = light
	return emitter, light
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

local function _setFlickerLoop(enabled: boolean): ()
	if _flickerConn then
		_flickerConn:Disconnect()
		_flickerConn = nil
	end

	local emitter, light = _ensureHorrorParticles()
	emitter.Enabled = enabled
	light.Enabled = enabled

	if not enabled then
		light.Brightness = 0
		return
	end

	_flickerTime = 0
	_flickerConn = RunService.Heartbeat:Connect(function(dt: number)
		_flickerTime += dt
		-- Organisches Industrie-Alarm-Flackern
		local wave = math.sin(_flickerTime * 11) * 0.5 + math.sin(_flickerTime * 23) * 0.3
		light.Brightness = math.clamp(1.6 + wave * 1.4, 0.3, 3.2)
	end)
end

function LightingController.setAlarmMode(alarmActive: boolean): ()
	_isAlarmActive = alarmActive

	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local tweenInfo = TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	_setFlickerLoop(alarmActive)

	if alarmActive then
		TweenService:Create(Lighting, tweenInfo, {
			ClockTime = 21.5,
			Brightness = 0.9,
			Ambient = Color3.fromRGB(78, 20, 24),
			OutdoorAmbient = Color3.fromRGB(105, 28, 32),
		}):Play()
		TweenService:Create(atmo, tweenInfo, {
			Density = 0.62,
			Offset = 0.15,
			Color = Color3.fromRGB(170, 28, 28),
			Decay = Color3.fromRGB(85, 16, 18),
			Glare = 0.45,
			Haze = 2.2,
		}):Play()
		TweenService:Create(bloom, tweenInfo, {
			Intensity = 0.65,
			Size = 28,
			Threshold = 1.05,
		}):Play()
		TweenService:Create(cc, tweenInfo, {
			Contrast = 0.14,
			Saturation = 0.2,
			TintColor = Color3.fromRGB(255, 210, 210),
		}):Play()
	else
		TweenService:Create(Lighting, tweenInfo, {
			ClockTime = 13.5,
			Brightness = 2.4,
			Ambient = Color3.fromRGB(122, 126, 134),
			OutdoorAmbient = Color3.fromRGB(148, 152, 160),
		}):Play()
		TweenService:Create(atmo, tweenInfo, {
			Density = 0.16,
			Offset = 0.25,
			Color = Color3.fromRGB(215, 225, 238),
			Decay = Color3.fromRGB(145, 158, 175),
			Glare = 0.12,
			Haze = 0.45,
		}):Play()
		TweenService:Create(bloom, tweenInfo, {
			Intensity = 0.3,
			Size = 20,
			Threshold = 1.25,
		}):Play()
		TweenService:Create(cc, tweenInfo, {
			Contrast = 0.08,
			Saturation = 0.1,
			TintColor = Color3.fromRGB(255, 248, 238),
		}):Play()
	end
end

function LightingController.init(): ()
	Lighting.GlobalShadows = true
	LightingController.setAlarmMode(false)

	Remotes.get("CoreAlarmState").OnClientEvent:Connect(function(payload: Remotes.CoreAlarmPayload)
		if payload.active and not _isAlarmActive then
			LightingController.setAlarmMode(true)
			_playOneShotSound("rbxasset://sounds/bass.wav", 0.7, 0.55)
		elseif not payload.active and _isAlarmActive then
			LightingController.setAlarmMode(false)
		end
	end)

	Remotes.get("SabotageFeedback").OnClientEvent:Connect(function(payload: Remotes.SabotageFeedbackPayload)
		if payload.isDockAlarm then
			_playOneShotSound("rbxasset://sounds/electronicpingshort.wav", 0.8, 0.8)
		end
	end)

	Remotes.get("WorldEventState").OnClientEvent:Connect(function(payload: Remotes.WorldEventStatePayload)
		local atmo = _ensureAtmosphere()
		local tw = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		if payload.active and payload.eventId == "BlackoutFog" then
			TweenService:Create(Lighting, tw, {
				ClockTime = 0,
				Brightness = 0.12,
				Ambient = Color3.fromRGB(14, 16, 22),
				OutdoorAmbient = Color3.fromRGB(18, 20, 28),
			}):Play()
			TweenService:Create(atmo, tw, {
				Density = 0.68,
				Color = Color3.fromRGB(22, 26, 36),
				Decay = Color3.fromRGB(12, 14, 20),
			}):Play()
		elseif payload.active and payload.eventId == "GoldenAcid" then
			TweenService:Create(atmo, tw, {
				Density = 0.36,
				Color = Color3.fromRGB(235, 195, 85),
			}):Play()
		elseif not payload.active then
			LightingController.setAlarmMode(_isAlarmActive)
		end
	end)
end

return LightingController
