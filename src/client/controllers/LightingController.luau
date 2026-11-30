--!strict

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local LightingController = {}

local _isAlarmActive = false
local _isOverloadActive = false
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

local function _isLowVfx(): boolean
	if _lowGfx then
		return true
	end
	local localPlayer = Players.LocalPlayer
	if localPlayer and localPlayer:GetAttribute("LowVfxMode") == true then
		return true
	end
	return false
end

local function _ensureSky(): Sky
	local existing = Lighting:FindFirstChildOfClass("Sky")
	if existing then
		existing.Name = "ScrapTitanSky"
		existing.CelestialBodiesShown = true
		existing.SunAngularSize = 21
		existing.MoonAngularSize = 11
		existing.StarCount = 1800
		return existing
	end
	local sky = Instance.new("Sky")
	sky.Name = "ScrapTitanSky"
	sky.CelestialBodiesShown = true
	sky.SunAngularSize = 21
	sky.MoonAngularSize = 11
	sky.StarCount = 1800
	sky.Parent = Lighting
	return sky
end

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
	emitter.Enabled = not _isLowVfx()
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

type FlickerMode = "Off" | "Horror" | "Overload"

local function _setFlickerLoop(mode: FlickerMode): ()
	if _flickerConn then
		_flickerConn:Disconnect()
		_flickerConn = nil
	end

	local emitter, light = _ensureHorrorParticles()
	local lowVfx = _isLowVfx()

	if mode == "Off" then
		emitter.Enabled = false
		light.Enabled = false
		light.Brightness = 0
		return
	end

	if mode == "Overload" then
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 150, 38)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 224, 115)),
		})
		emitter.Rate = if lowVfx then 0 else 36
		light.Color = Color3.fromRGB(255, 145, 35)
	else
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 75, 45)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 190, 70)),
		})
		emitter.Rate = if lowVfx then 0 else 45
		light.Color = Color3.fromRGB(255, 45, 45)
	end

	emitter.Enabled = not lowVfx
	light.Enabled = not lowVfx

	if lowVfx then
		light.Brightness = 0
		return
	end

	_flickerTime = 0
	_flickerConn = RunService.Heartbeat:Connect(function(dt: number)
		_flickerTime += dt
		if mode == "Overload" then
			-- Pulsierendes industrielles Overload-Bernstein-Warnlicht
			local wave = math.sin(_flickerTime * 5.2) * 0.65 + math.sin(_flickerTime * 11.5) * 0.25
			light.Brightness = math.clamp(1.75 + wave * 1.15, 0.55, 3.0)
		else
			-- Organisches Industrie-Alarm-Flackern
			local wave = math.sin(_flickerTime * 11) * 0.5 + math.sin(_flickerTime * 23) * 0.3
			light.Brightness = math.clamp(1.6 + wave * 1.4, 0.3, 3.2)
		end
	end)
end

type WeatherId = "IndustrialSunset" | "NeonSmogNight" | "IonStorm"

type WeatherPreset = {
	clockTime: number,
	brightness: number,
	ambient: Color3,
	outdoorAmbient: Color3,
	exposureCompensation: number,
	atmoColor: Color3,
	atmoDecay: Color3,
	atmoDensity: number,
	atmoOffset: number,
}

local WEATHER_PRESETS: { [WeatherId]: WeatherPreset } = {
	IndustrialSunset = {
		clockTime = 15.8,
		brightness = 2.6,
		ambient = Color3.fromRGB(110, 118, 134),
		outdoorAmbient = Color3.fromRGB(165, 152, 138),
		exposureCompensation = 0.25,
		atmoColor = Color3.fromRGB(220, 200, 178),
		atmoDecay = Color3.fromRGB(175, 158, 140),
		atmoDensity = 0.16,
		atmoOffset = 0.25,
	},
	NeonSmogNight = {
		clockTime = 21.8,
		brightness = 1.6,
		ambient = Color3.fromRGB(75, 96, 125),
		outdoorAmbient = Color3.fromRGB(108, 140, 175),
		exposureCompensation = 0.2,
		atmoColor = Color3.fromRGB(95, 160, 200),
		atmoDecay = Color3.fromRGB(58, 86, 118),
		atmoDensity = 0.22,
		atmoOffset = 0.22,
	},
	IonStorm = {
		clockTime = 18.8,
		brightness = 1.8,
		ambient = Color3.fromRGB(92, 96, 136),
		outdoorAmbient = Color3.fromRGB(122, 125, 172),
		exposureCompensation = 0.2,
		atmoColor = Color3.fromRGB(138, 132, 212),
		atmoDecay = Color3.fromRGB(86, 82, 140),
		atmoDensity = 0.24,
		atmoOffset = 0.2,
	},
}

local function _applyWeatherPreset(weatherId: WeatherId, duration: number?): ()
	local preset = WEATHER_PRESETS[weatherId] or WEATHER_PRESETS.IndustrialSunset
	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local dust = _ensurePitAmbientDust()
	local lowVfx = _isLowVfx()
	local tweenInfo = TweenInfo.new(duration or 2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	bloom.Enabled = not lowVfx
	sunRays.Enabled = not lowVfx
	dust.Enabled = not lowVfx
	_setFlickerLoop("Off")

	TweenService:Create(Lighting, tweenInfo, {
		ClockTime = preset.clockTime,
		Brightness = preset.brightness,
		EnvironmentDiffuseScale = 0.75,
		EnvironmentSpecularScale = 0.85,
		Ambient = preset.ambient,
		OutdoorAmbient = preset.outdoorAmbient,
		ExposureCompensation = preset.exposureCompensation,
	}):Play()
	TweenService:Create(atmo, tweenInfo, {
		Density = preset.atmoDensity,
		Offset = preset.atmoOffset,
		Color = preset.atmoColor,
		Decay = preset.atmoDecay,
		Glare = 0.18,
		Haze = 0.55,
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
end

local function _applyOverloadAmberMood(): ()
	_ensureSky()
	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local dust = _ensurePitAmbientDust()
	local lowVfx = _isLowVfx()
	local tweenInfo = TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	bloom.Enabled = not lowVfx
	sunRays.Enabled = not lowVfx
	dust.Enabled = not lowVfx
	_setFlickerLoop("Overload")

	TweenService:Create(Lighting, tweenInfo, {
		ClockTime = 17.6,
		Brightness = 2.05,
		Ambient = Color3.fromRGB(124, 74, 34),
		OutdoorAmbient = Color3.fromRGB(172, 98, 40),
		ExposureCompensation = 0.22,
	}):Play()
	TweenService:Create(atmo, tweenInfo, {
		Density = 0.24,
		Offset = 0.2,
		Color = Color3.fromRGB(235, 138, 48),
		Decay = Color3.fromRGB(145, 68, 24),
		Glare = 0.34,
		Haze = 0.85,
	}):Play()
	TweenService:Create(bloom, tweenInfo, {
		Intensity = 0.44,
		Size = 24,
		Threshold = 1.12,
	}):Play()
	TweenService:Create(cc, tweenInfo, {
		Contrast = 0.13,
		Saturation = 0.16,
		TintColor = Color3.fromRGB(255, 224, 186),
	}):Play()
	TweenService:Create(sunRays, tweenInfo, {
		Intensity = 0.08,
	}):Play()
end

local function _applyWeather(weatherId: WeatherId): ()
	if _isAlarmActive or _isBlackoutFogActive or _isOverloadActive then
		return
	end
	if not WEATHER_PRESETS[weatherId] then
		return
	end
	_applyWeatherPreset(weatherId, 3.0)
end

local function _refreshLowVfxEffects(): ()
	local lowVfx = _isLowVfx()
	Lighting.GlobalShadows = not lowVfx

	local bloom = _ensureBloom()
	bloom.Enabled = not lowVfx

	local sunRays = _ensureSunRays()
	sunRays.Enabled = not lowVfx

	local dust = _ensurePitAmbientDust()
	dust.Enabled = not lowVfx

	if _isAlarmActive then
		_setFlickerLoop("Horror")
	elseif _isOverloadActive and not _isBlackoutFogActive then
		_setFlickerLoop("Overload")
	else
		_setFlickerLoop("Off")
	end
end

function LightingController.setLowGfx(enabled: boolean): ()
	_lowGfx = enabled
	_refreshLowVfxEffects()
end

function LightingController.setOverloadMode(overloadActive: boolean): ()
	if _isOverloadActive == overloadActive then
		return
	end
	_isOverloadActive = overloadActive

	-- Horror-Alarm und Blackout-Nebel behalten Priorität
	if _isAlarmActive or _isBlackoutFogActive then
		return
	end

	if overloadActive then
		_applyOverloadAmberMood()
	else
		_applyWeatherPreset(_currentWeather, 2.2)
	end
end

function LightingController.setAlarmMode(alarmActive: boolean): ()
	_isAlarmActive = alarmActive

	_ensureSky()
	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local dust = _ensurePitAmbientDust()
	local lowVfx = _isLowVfx()
	local tweenInfo = TweenInfo.new(2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	bloom.Enabled = not lowVfx
	sunRays.Enabled = not lowVfx
	dust.Enabled = not lowVfx

	if alarmActive then
		_setFlickerLoop("Horror")
		TweenService:Create(Lighting, tweenInfo, {
			ClockTime = 21.0,
			Brightness = 1.6,
			Ambient = Color3.fromRGB(96, 36, 42),
			OutdoorAmbient = Color3.fromRGB(128, 46, 50),
			ExposureCompensation = 0.2,
		}):Play()
		TweenService:Create(atmo, tweenInfo, {
			Density = 0.28,
			Offset = 0.18,
			Color = Color3.fromRGB(185, 48, 48),
			Decay = Color3.fromRGB(105, 28, 30),
			Glare = 0.4,
			Haze = 1.0,
		}):Play()
		TweenService:Create(bloom, tweenInfo, {
			Intensity = 0.55,
			Size = 26,
			Threshold = 1.1,
		}):Play()
		TweenService:Create(cc, tweenInfo, {
			Contrast = 0.12,
			Saturation = 0.18,
			TintColor = Color3.fromRGB(255, 218, 218),
		}):Play()
		TweenService:Create(sunRays, tweenInfo, {
			Intensity = 0.05,
		}):Play()
	elseif _isOverloadActive and not _isBlackoutFogActive then
		_applyOverloadAmberMood()
	else
		_applyWeatherPreset(_currentWeather, 2.0)
	end
end

function LightingController.init(): ()
	_ensureSky()
	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local dust = _ensurePitAmbientDust()

	local lowVfx = _isLowVfx()

	Lighting.GlobalShadows = not lowVfx
	Lighting.Brightness = 2.6
	Lighting.ClockTime = 15.8
	Lighting.Ambient = Color3.fromRGB(110, 118, 134)
	Lighting.OutdoorAmbient = Color3.fromRGB(165, 152, 138)
	Lighting.ExposureCompensation = 0.25
	Lighting.EnvironmentDiffuseScale = 0.75
	Lighting.EnvironmentSpecularScale = 0.85

	atmo.Density = 0.16
	atmo.Offset = 0.25
	atmo.Color = Color3.fromRGB(220, 200, 178)
	atmo.Decay = Color3.fromRGB(175, 158, 140)
	atmo.Glare = 0.18
	atmo.Haze = 0.55

	bloom.Enabled = not lowVfx
	bloom.Intensity = 0.28
	bloom.Size = 18
	bloom.Threshold = 1.2

	cc.Contrast = 0.1
	cc.Saturation = 0.08
	cc.TintColor = Color3.fromRGB(255, 246, 234)

	sunRays.Enabled = not lowVfx
	sunRays.Intensity = 0.12
	sunRays.Spread = 0.65

	dust.Enabled = not lowVfx
	_isAlarmActive = false
	_isOverloadActive = false
	_setFlickerLoop("Off")

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		localPlayer:GetAttributeChangedSignal("LowVfxMode"):Connect(function()
			_refreshLowVfxEffects()
		end)
	end

	Remotes.get("CoreAlarmState").OnClientEvent:Connect(function(payload: Remotes.CoreAlarmPayload)
		if payload.active and not _isAlarmActive then
			LightingController.setAlarmMode(true)
			_playOneShotSound("rbxasset://sounds/bass.wav", 0.7, 0.55)
		elseif not payload.active and _isAlarmActive then
			LightingController.setAlarmMode(false)
		end
	end)

	Remotes.get("OverloadPhaseState").OnClientEvent:Connect(function(payload: Remotes.OverloadPhasePayload)
		LightingController.setOverloadMode(payload.active == true)
	end)

	Remotes.get("SabotageFeedback").OnClientEvent:Connect(function(payload: Remotes.SabotageFeedbackPayload)
		if payload.isDockAlarm then
			_playOneShotSound("rbxasset://sounds/electronicpingshort.wav", 0.8, 0.8)
		end
	end)

	Remotes.get("WeatherState").OnClientEvent:Connect(function(payload: Remotes.WeatherStatePayload)
		_currentWeather = payload.weatherId
		if not _isAlarmActive and not _isBlackoutFogActive and not _isOverloadActive then
			_applyWeather(_currentWeather)
		end
	end)

	Remotes.get("WorldEventState").OnClientEvent:Connect(function(payload: Remotes.WorldEventStatePayload)
		local eventAtmo = _ensureAtmosphere()
		local tw = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		if payload.active and payload.eventId == "BlackoutFog" then
			_isBlackoutFogActive = true
			if not _isAlarmActive then
				_setFlickerLoop("Off")
			end
			TweenService:Create(Lighting, tw, {
				ClockTime = 22.5,
				Brightness = 0.55,
				Ambient = Color3.fromRGB(48, 56, 72),
				OutdoorAmbient = Color3.fromRGB(64, 74, 94),
				ExposureCompensation = 0.15,
			}):Play()
			TweenService:Create(eventAtmo, tw, {
				Density = 0.45,
				Offset = 0.12,
				Color = Color3.fromRGB(58, 68, 88),
				Decay = Color3.fromRGB(36, 42, 58),
			}):Play()
		elseif payload.active and payload.eventId == "GoldenAcid" then
			TweenService:Create(eventAtmo, tw, {
				Density = 0.34,
				Color = Color3.fromRGB(235, 195, 85),
			}):Play()
		elseif not payload.active then
			_isBlackoutFogActive = false
			LightingController.setAlarmMode(_isAlarmActive)
		end
	end)
end

return LightingController
