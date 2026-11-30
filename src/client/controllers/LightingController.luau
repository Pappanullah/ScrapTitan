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
local _isBlackoutFogActive = false
local _currentWeather: "IndustrialSunset" | "NeonSmogNight" | "IonStorm" = "IndustrialSunset"
local _lowGfx = false
local _ashPart: BasePart? = nil
local _ashEmitter: ParticleEmitter? = nil
local _dustPart: BasePart? = nil
local _dustEmitter: ParticleEmitter? = nil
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

local function _ensureSunRays(): SunRaysEffect
	local existing = Lighting:FindFirstChildOfClass("SunRaysEffect")
	if existing then
		return existing
	end
	local rays = Instance.new("SunRaysEffect")
	rays.Name = "ScrapTitanSunRays"
	rays.Intensity = 0.12
	rays.Spread = 0.65
	rays.Parent = Lighting
	return rays
end

local function _ensurePitAmbientDust(): ParticleEmitter
	if _dustEmitter and _dustPart and _dustPart.Parent then
		return _dustEmitter
	end

	local part = Instance.new("Part")
	part.Name = "PitAmbientDustRig"
	part.Size = Vector3.new(110, 18, 110)
	part.Position = Vector3.new(0, 18, 0)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Transparency = 1
	part.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "PitAmbientDust"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 224, 175)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 215, 235)),
	})
	emitter.LightEmission = 0.35
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.58),
		NumberSequenceKeypoint.new(0.8, 0.65),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(5, 9)
	emitter.Rate = 18
	emitter.Speed = NumberRange.new(0.4, 1.5)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0.25, 0.18, -0.2)
	emitter.Enabled = not _lowGfx
	emitter.Parent = part

	_dustPart = part
	_dustEmitter = emitter
	return emitter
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

type WeatherId = "IndustrialSunset" | "NeonSmogNight" | "IonStorm"

type WeatherPreset = {
	clockTime: number,
	outdoorAmbient: Color3,
	atmoColor: Color3,
	atmoDensity: number,
}

local WEATHER_PRESETS: { [WeatherId]: WeatherPreset } = {
	IndustrialSunset = {
		clockTime = 16.8,
		outdoorAmbient = Color3.fromRGB(165, 132, 118),
		atmoColor = Color3.fromRGB(238, 195, 162),
		atmoDensity = 0.18,
	},
	NeonSmogNight = {
		clockTime = 21.8,
		outdoorAmbient = Color3.fromRGB(98, 134, 168),
		atmoColor = Color3.fromRGB(85, 155, 195),
		atmoDensity = 0.24,
	},
	IonStorm = {
		clockTime = 19.2,
		outdoorAmbient = Color3.fromRGB(115, 118, 165),
		atmoColor = Color3.fromRGB(130, 120, 210),
		atmoDensity = 0.28,
	},
}

local function _applyWeather(weatherId: WeatherId): ()
	if _isAlarmActive or _isBlackoutFogActive then
		return
	end
	local preset = WEATHER_PRESETS[weatherId]
	if not preset then
		return
	end

	local atmo = _ensureAtmosphere()
	local tweenInfo = TweenInfo.new(3.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	TweenService:Create(Lighting, tweenInfo, {
		ClockTime = preset.clockTime,
		OutdoorAmbient = preset.outdoorAmbient,
	}):Play()
	TweenService:Create(atmo, tweenInfo, {
		Color = preset.atmoColor,
		Density = preset.atmoDensity,
	}):Play()
end

function LightingController.setLowGfx(enabled: boolean): ()
	_lowGfx = enabled
	Lighting.GlobalShadows = not enabled

	local bloom = _ensureBloom()
	bloom.Enabled = not enabled

	local sunRays = _ensureSunRays()
	sunRays.Enabled = not enabled

	local dust = _ensurePitAmbientDust()
	dust.Enabled = not enabled
end

function LightingController.setAlarmMode(alarmActive: boolean): ()
	_isAlarmActive = alarmActive

	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local dust = _ensurePitAmbientDust()
	local tweenInfo = TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	bloom.Enabled = not _lowGfx
	sunRays.Enabled = not _lowGfx
	dust.Enabled = not _lowGfx
	_setFlickerLoop(alarmActive)

	if alarmActive then
		TweenService:Create(Lighting, tweenInfo, {
			ClockTime = 21.5,
			Brightness = 1.35,
			Ambient = Color3.fromRGB(78, 20, 24),
			OutdoorAmbient = Color3.fromRGB(105, 28, 32),
		}):Play()
		TweenService:Create(atmo, tweenInfo, {
			Density = 0.34,
			Offset = 0.15,
			Color = Color3.fromRGB(170, 28, 28),
			Decay = Color3.fromRGB(85, 16, 18),
			Glare = 0.45,
			Haze = 1.2,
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
		TweenService:Create(sunRays, tweenInfo, {
			Intensity = 0.04,
		}):Play()
	else
		TweenService:Create(Lighting, tweenInfo, {
			ClockTime = 16.8,
			Brightness = 2.1,
			EnvironmentDiffuseScale = 0.65,
			EnvironmentSpecularScale = 0.85,
			Ambient = Color3.fromRGB(118, 122, 132),
			OutdoorAmbient = Color3.fromRGB(150, 146, 142),
		}):Play()
		TweenService:Create(atmo, tweenInfo, {
			Density = 0.18,
			Offset = 0.22,
			Color = Color3.fromRGB(228, 218, 205),
			Decay = Color3.fromRGB(165, 152, 138),
			Glare = 0.18,
			Haze = 0.65,
		}):Play()
		TweenService:Create(bloom, tweenInfo, {
			Intensity = 0.28,
			Size = 18,
			Threshold = 1.2,
		}):Play()
		TweenService:Create(cc, tweenInfo, {
			Contrast = 0.1,
			Saturation = 0.08,
			TintColor = Color3.fromRGB(255, 246, 234),
		}):Play()
		TweenService:Create(sunRays, tweenInfo, {
			Intensity = 0.12,
			Spread = 0.65,
		}):Play()
		_applyWeather(_currentWeather)
	end
end

function LightingController.init(): ()
	Lighting.GlobalShadows = not _lowGfx
	Lighting.ClockTime = 16.8
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.85
	_ensureSunRays()
	_ensurePitAmbientDust()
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

	Remotes.get("WeatherState").OnClientEvent:Connect(function(payload: Remotes.WeatherStatePayload)
		_currentWeather = payload.weatherId
		if not _isAlarmActive and not _isBlackoutFogActive then
			_applyWeather(_currentWeather)
		end
	end)

	Remotes.get("WorldEventState").OnClientEvent:Connect(function(payload: Remotes.WorldEventStatePayload)
		local atmo = _ensureAtmosphere()
		local tw = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		if payload.active and payload.eventId == "BlackoutFog" then
			_isBlackoutFogActive = true
			TweenService:Create(Lighting, tw, {
				ClockTime = 0,
				Brightness = 0.12,
				Ambient = Color3.fromRGB(14, 16, 22),
				OutdoorAmbient = Color3.fromRGB(18, 20, 28),
			}):Play()
			TweenService:Create(atmo, tw, {
				Density = 0.52,
				Color = Color3.fromRGB(22, 26, 36),
				Decay = Color3.fromRGB(12, 14, 20),
			}):Play()
		elseif payload.active and payload.eventId == "GoldenAcid" then
			TweenService:Create(atmo, tw, {
				Density = 0.36,
				Color = Color3.fromRGB(235, 195, 85),
			}):Play()
		elseif not payload.active then
			_isBlackoutFogActive = false
			LightingController.setAlarmMode(_isAlarmActive)
		end
	end)
end

return LightingController
