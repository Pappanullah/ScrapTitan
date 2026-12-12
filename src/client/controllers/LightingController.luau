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
local _currentZone: "SalvageCitadel" | "RustCanyon" | "MoltenFoundry" | "ReactorCore" | "AbyssalGraveyard" =
	"SalvageCitadel"
local _zonePollRunning = false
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
		if existing.Name == "ScrapTitanSky" then
			return existing
		end
		-- Alter Himmel aus der Place-Datei (Sterne bei Tag): zur Laufzeit ersetzen.
		existing:Destroy()
	end
	-- Ein neues Sky-Objekt bringt Robloxs blauen Standard-Himmel mit.
	local sky = Instance.new("Sky")
	sky.Name = "ScrapTitanSky"
	sky.CelestialBodiesShown = true
	sky.SunAngularSize = 11
	sky.MoonAngularSize = 11
	sky.StarCount = 0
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

type ZoneId =
	"SalvageCitadel"
	| "DeepPit"
	| "RustCanyon"
	| "MoltenFoundry"
	| "ReactorCore"
	| "AbyssalGraveyard"

type ZoneMoodPreset = {
	ambient: Color3,
	outdoorAmbient: Color3,
	brightness: number,
	environmentDiffuseScale: number,
	environmentSpecularScale: number,
	atmoColor: Color3,
	atmoDecay: Color3,
	atmoDensity: number,
	atmoOffset: number,
	atmoGlare: number,
	atmoHaze: number,
	ccTint: Color3,
	ccContrast: number,
	ccSaturation: number,
	bloomIntensity: number,
	bloomSize: number,
	bloomThreshold: number,
	sunRaysIntensity: number,
	sunRaysSpread: number,
}

local MIN_BLACKOUT_BRIGHTNESS = 1.25
local MIN_BLACKOUT_AMBIENT = Color3.fromRGB(82, 94, 116)
local MIN_BLACKOUT_OUTDOOR_AMBIENT = Color3.fromRGB(98, 112, 136)
local MIN_BLACKOUT_FOG_END = 240

local ZONE_PRESETS: { [ZoneId]: ZoneMoodPreset } = {
	SalvageCitadel = {
		ambient = Color3.fromRGB(150, 165, 200),
		outdoorAmbient = Color3.fromRGB(196, 204, 224),
		brightness = 2.6,
		environmentDiffuseScale = 0.95,
		environmentSpecularScale = 1.0,
		atmoColor = Color3.fromRGB(176, 218, 255),
		atmoDecay = Color3.fromRGB(96, 160, 230),
		atmoDensity = 0.16,
		atmoOffset = 0.1,
		atmoGlare = 0.1,
		atmoHaze = 0.8,
		ccTint = Color3.fromRGB(255, 250, 242),
		ccContrast = 0.06,
		ccSaturation = 0.24,
		bloomIntensity = 0.16,
		bloomSize = 14,
		bloomThreshold = 2.1,
		sunRaysIntensity = 0.04,
		sunRaysSpread = 0.72,
	},
	DeepPit = {
		ambient = Color3.fromRGB(140, 170, 188),
		outdoorAmbient = Color3.fromRGB(186, 212, 220),
		brightness = 2.6,
		environmentDiffuseScale = 0.95,
		environmentSpecularScale = 1.0,
		atmoColor = Color3.fromRGB(168, 226, 240),
		atmoDecay = Color3.fromRGB(80, 170, 200),
		atmoDensity = 0.16,
		atmoOffset = 0.1,
		atmoGlare = 0.1,
		atmoHaze = 0.8,
		ccTint = Color3.fromRGB(246, 252, 255),
		ccContrast = 0.06,
		ccSaturation = 0.24,
		bloomIntensity = 0.16,
		bloomSize = 14,
		bloomThreshold = 2.1,
		sunRaysIntensity = 0.04,
		sunRaysSpread = 0.68,
	},
	RustCanyon = {
		ambient = Color3.fromRGB(188, 150, 120),
		outdoorAmbient = Color3.fromRGB(228, 188, 146),
		brightness = 2.6,
		environmentDiffuseScale = 0.95,
		environmentSpecularScale = 1.0,
		atmoColor = Color3.fromRGB(255, 206, 150),
		atmoDecay = Color3.fromRGB(236, 140, 70),
		atmoDensity = 0.16,
		atmoOffset = 0.1,
		atmoGlare = 0.1,
		atmoHaze = 0.8,
		ccTint = Color3.fromRGB(255, 240, 220),
		ccContrast = 0.06,
		ccSaturation = 0.24,
		bloomIntensity = 0.16,
		bloomSize = 14,
		bloomThreshold = 2.1,
		sunRaysIntensity = 0.04,
		sunRaysSpread = 0.75,
	},
	MoltenFoundry = {
		ambient = Color3.fromRGB(186, 126, 140),
		outdoorAmbient = Color3.fromRGB(222, 158, 164),
		brightness = 2.6,
		environmentDiffuseScale = 0.95,
		environmentSpecularScale = 1.0,
		atmoColor = Color3.fromRGB(255, 160, 150),
		atmoDecay = Color3.fromRGB(220, 70, 90),
		atmoDensity = 0.2,
		atmoOffset = 0.1,
		atmoGlare = 0.1,
		atmoHaze = 0.8,
		ccTint = Color3.fromRGB(255, 232, 230),
		ccContrast = 0.06,
		ccSaturation = 0.24,
		bloomIntensity = 0.16,
		bloomSize = 14,
		bloomThreshold = 2.1,
		sunRaysIntensity = 0.04,
		sunRaysSpread = 0.60,
	},
	ReactorCore = {
		ambient = Color3.fromRGB(146, 128, 200),
		outdoorAmbient = Color3.fromRGB(182, 166, 232),
		brightness = 2.6,
		environmentDiffuseScale = 0.95,
		environmentSpecularScale = 1.0,
		atmoColor = Color3.fromRGB(196, 170, 255),
		atmoDecay = Color3.fromRGB(110, 80, 220),
		atmoDensity = 0.16,
		atmoOffset = 0.1,
		atmoGlare = 0.1,
		atmoHaze = 0.8,
		ccTint = Color3.fromRGB(240, 234, 255),
		ccContrast = 0.06,
		ccSaturation = 0.24,
		bloomIntensity = 0.16,
		bloomSize = 14,
		bloomThreshold = 2.1,
		sunRaysIntensity = 0.04,
		sunRaysSpread = 0.60,
	},
	AbyssalGraveyard = {
		ambient = Color3.fromRGB(142, 174, 128),
		outdoorAmbient = Color3.fromRGB(184, 214, 160),
		brightness = 2.6,
		environmentDiffuseScale = 0.95,
		environmentSpecularScale = 1.0,
		atmoColor = Color3.fromRGB(200, 244, 160),
		atmoDecay = Color3.fromRGB(110, 180, 80),
		atmoDensity = 0.16,
		atmoOffset = 0.1,
		atmoGlare = 0.1,
		atmoHaze = 0.8,
		ccTint = Color3.fromRGB(244, 255, 236),
		ccContrast = 0.06,
		ccSaturation = 0.24,
		bloomIntensity = 0.16,
		bloomSize = 14,
		bloomThreshold = 2.1,
		sunRaysIntensity = 0.04,
		sunRaysSpread = 0.56,
	},
}

local function _detectZoneId(pos: Vector3): ZoneId
	if pos.Z < -130 then
		return "SalvageCitadel"
	elseif pos.X < -155 and pos.Z <= 130 then
		return "RustCanyon"
	elseif pos.X > 155 and pos.Z <= 130 then
		return "MoltenFoundry"
	elseif pos.X < 0 and pos.Z > 145 then
		return "ReactorCore"
	elseif pos.X >= 0 and pos.Z > 145 then
		return "AbyssalGraveyard"
	end
	return "DeepPit"
end

local WEATHER_PRESETS: { [WeatherId]: WeatherPreset } = {
	IndustrialSunset = {
		clockTime = 13.8,
		brightness = 2.6,
		ambient = Color3.fromRGB(150, 165, 200),
		outdoorAmbient = Color3.fromRGB(196, 204, 224),
		exposureCompensation = 0.1,
		atmoColor = Color3.fromRGB(176, 218, 255),
		atmoDecay = Color3.fromRGB(96, 160, 230),
		atmoDensity = 0.16,
		atmoOffset = 0.1,
	},
	NeonSmogNight = {
		clockTime = 17.1,
		brightness = 2.4,
		ambient = Color3.fromRGB(156, 140, 200),
		outdoorAmbient = Color3.fromRGB(196, 176, 232),
		exposureCompensation = 0.1,
		atmoColor = Color3.fromRGB(230, 180, 255),
		atmoDecay = Color3.fromRGB(150, 100, 220),
		atmoDensity = 0.18,
		atmoOffset = 0.1,
	},
	IonStorm = {
		clockTime = 16.4,
		brightness = 2.35,
		ambient = Color3.fromRGB(128, 156, 206),
		outdoorAmbient = Color3.fromRGB(170, 196, 236),
		exposureCompensation = 0.08,
		atmoColor = Color3.fromRGB(150, 196, 255),
		atmoDecay = Color3.fromRGB(80, 110, 220),
		atmoDensity = 0.2,
		atmoOffset = 0.1,
	},
}

local function _applyZoneMood(zoneId: ZoneId, duration: number?): ()
	local zonePreset = ZONE_PRESETS[zoneId] or ZONE_PRESETS.SalvageCitadel
	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local lowVfx = _isLowVfx()
	local tweenInfo =
		TweenInfo.new(duration or 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	bloom.Enabled = not lowVfx
	sunRays.Enabled = not lowVfx

	local weatherFallback = WEATHER_PRESETS[_currentWeather] or WEATHER_PRESETS.IndustrialSunset
	TweenService:Create(Lighting, tweenInfo, {
		Brightness = math.clamp(zonePreset.brightness or weatherFallback.brightness, 2.2, 2.8),
		Ambient = zonePreset.ambient or weatherFallback.ambient,
		OutdoorAmbient = zonePreset.outdoorAmbient or weatherFallback.outdoorAmbient,
		EnvironmentDiffuseScale = zonePreset.environmentDiffuseScale,
		EnvironmentSpecularScale = zonePreset.environmentSpecularScale,
	}):Play()

	TweenService:Create(atmo, tweenInfo, {
		Density = zonePreset.atmoDensity,
		Offset = zonePreset.atmoOffset,
		Color = zonePreset.atmoColor,
		Decay = zonePreset.atmoDecay,
		Glare = zonePreset.atmoGlare,
		Haze = zonePreset.atmoHaze,
	}):Play()
	TweenService:Create(bloom, tweenInfo, {
		Intensity = zonePreset.bloomIntensity,
		Size = zonePreset.bloomSize,
		Threshold = zonePreset.bloomThreshold,
	}):Play()
	TweenService:Create(cc, tweenInfo, {
		Contrast = zonePreset.ccContrast,
		Saturation = zonePreset.ccSaturation,
		TintColor = zonePreset.ccTint,
	}):Play()
	TweenService:Create(sunRays, tweenInfo, {
		Intensity = zonePreset.sunRaysIntensity,
		Spread = zonePreset.sunRaysSpread,
	}):Play()
end

local function _applyWeatherPreset(weatherId: WeatherId, duration: number?): ()
	local preset = WEATHER_PRESETS[weatherId] or WEATHER_PRESETS.IndustrialSunset
	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local dust = _ensurePitAmbientDust()
	local lowVfx = _isLowVfx()
	local tweenInfo =
		TweenInfo.new(duration or 2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	bloom.Enabled = not lowVfx
	sunRays.Enabled = not lowVfx
	dust.Enabled = not lowVfx
	_setFlickerLoop("Off")

	TweenService:Create(Lighting, tweenInfo, {
		ClockTime = preset.clockTime,
		Brightness = preset.brightness,
		EnvironmentDiffuseScale = 0.95,
		EnvironmentSpecularScale = 1.0,
		Ambient = preset.ambient,
		OutdoorAmbient = preset.outdoorAmbient,
		ExposureCompensation = preset.exposureCompensation,
	}):Play()

	if _currentZone ~= "SalvageCitadel" then
		_applyZoneMood(_currentZone, duration)
		return
	end

	local hubZone = ZONE_PRESETS.SalvageCitadel
	TweenService:Create(atmo, tweenInfo, {
		Density = preset.atmoDensity,
		Offset = preset.atmoOffset,
		Color = preset.atmoColor,
		Decay = preset.atmoDecay,
		Glare = hubZone.atmoGlare,
		Haze = hubZone.atmoHaze,
	}):Play()
	TweenService:Create(bloom, tweenInfo, {
		Intensity = hubZone.bloomIntensity,
		Size = hubZone.bloomSize,
		Threshold = hubZone.bloomThreshold,
	}):Play()
	TweenService:Create(cc, tweenInfo, {
		Contrast = hubZone.ccContrast,
		Saturation = hubZone.ccSaturation,
		TintColor = hubZone.ccTint,
	}):Play()
	TweenService:Create(sunRays, tweenInfo, {
		Intensity = hubZone.sunRaysIntensity,
		Spread = hubZone.sunRaysSpread,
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
			Brightness = 1.85,
			Ambient = Color3.fromRGB(112, 52, 58),
			OutdoorAmbient = Color3.fromRGB(142, 64, 68),
			EnvironmentDiffuseScale = 0.9,
			EnvironmentSpecularScale = 0.95,
			ExposureCompensation = 0.22,
			FogEnd = math.max(Lighting.FogEnd, MIN_BLACKOUT_FOG_END),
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

function LightingController.getCurrentZone(): ZoneId
	return _currentZone
end

function LightingController.init(): ()
	_ensureSky()
	local atmo = _ensureAtmosphere()
	local bloom = _ensureBloom()
	local cc = _ensureColorCorrection()
	local sunRays = _ensureSunRays()
	local dust = _ensurePitAmbientDust()

	local lowVfx = _isLowVfx()
	local hubZone = ZONE_PRESETS.SalvageCitadel

	Lighting.GlobalShadows = not lowVfx
	Lighting.Brightness = hubZone.brightness
	Lighting.ClockTime = WEATHER_PRESETS.IndustrialSunset.clockTime
	Lighting.Ambient = hubZone.ambient
	Lighting.OutdoorAmbient = hubZone.outdoorAmbient
	Lighting.ExposureCompensation = WEATHER_PRESETS.IndustrialSunset.exposureCompensation
	Lighting.EnvironmentDiffuseScale = hubZone.environmentDiffuseScale
	Lighting.EnvironmentSpecularScale = hubZone.environmentSpecularScale

	atmo.Density = hubZone.atmoDensity
	atmo.Offset = hubZone.atmoOffset
	atmo.Color = hubZone.atmoColor
	atmo.Decay = hubZone.atmoDecay
	atmo.Glare = hubZone.atmoGlare
	atmo.Haze = hubZone.atmoHaze

	bloom.Enabled = not lowVfx
	bloom.Intensity = hubZone.bloomIntensity
	bloom.Size = hubZone.bloomSize
	bloom.Threshold = hubZone.bloomThreshold

	cc.Contrast = hubZone.ccContrast
	cc.Saturation = hubZone.ccSaturation
	cc.TintColor = hubZone.ccTint

	sunRays.Enabled = not lowVfx
	sunRays.Intensity = hubZone.sunRaysIntensity
	sunRays.Spread = hubZone.sunRaysSpread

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

	Remotes.get("OverloadPhaseState").OnClientEvent
		:Connect(function(payload: Remotes.OverloadPhasePayload)
			LightingController.setOverloadMode(payload.active == true)
		end)

	Remotes.get("SabotageFeedback").OnClientEvent
		:Connect(function(payload: Remotes.SabotageFeedbackPayload)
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

	Remotes.get("WorldEventState").OnClientEvent
		:Connect(function(payload: Remotes.WorldEventStatePayload)
			local eventAtmo = _ensureAtmosphere()
			local tw = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			if payload.active and payload.eventId == "BlackoutFog" then
				_isBlackoutFogActive = true
				if not _isAlarmActive then
					_setFlickerLoop("Off")
				end
				TweenService:Create(Lighting, tw, {
					ClockTime = 22.5,
					Brightness = MIN_BLACKOUT_BRIGHTNESS,
					Ambient = MIN_BLACKOUT_AMBIENT,
					OutdoorAmbient = MIN_BLACKOUT_OUTDOOR_AMBIENT,
					EnvironmentDiffuseScale = 0.85,
					EnvironmentSpecularScale = 0.9,
					ExposureCompensation = 0.2,
					FogEnd = math.max(Lighting.FogEnd, MIN_BLACKOUT_FOG_END),
				}):Play()
				TweenService:Create(eventAtmo, tw, {
					Density = 0.32,
					Offset = 0.16,
					Color = Color3.fromRGB(78, 92, 118),
					Decay = Color3.fromRGB(48, 56, 76),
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

	if not _zonePollRunning then
		_zonePollRunning = true
		task.spawn(function()
			while _zonePollRunning do
				local player = Players.LocalPlayer
				local character = if player then player.Character else nil
				local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
				if hrp and hrp:IsA("BasePart") then
					local detected = _detectZoneId(hrp.Position)
					if detected ~= _currentZone then
						_currentZone = detected
						if
							not _isAlarmActive
							and not _isBlackoutFogActive
							and not _isOverloadActive
						then
							_applyZoneMood(detected, 1.25)
						end
					end
				end
				task.wait(0.35)
			end
		end)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		if player == Players.LocalPlayer then
			_zonePollRunning = false
			if _flickerConn then
				_flickerConn:Disconnect()
				_flickerConn = nil
			end
		end
	end)
end

return LightingController
