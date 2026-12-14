--!strict

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local LightingController = {}

local _isBlackoutFogActive = false
local _currentWeather: "IndustrialSunset" | "NeonSmogNight" | "IonStorm" = "IndustrialSunset"
local _currentZone: "SalvageCitadel" | "RustCanyon" | "MoltenFoundry" | "ReactorCore" | "AbyssalGraveyard" =
	"SalvageCitadel"
local _zonePollRunning = false
local _lowGfx = false
local _dustPart: BasePart? = nil
local _dustEmitter: ParticleEmitter? = nil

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

local function _prepareSummerSky(): ()
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("DepthOfFieldEffect") then
			child:Destroy()
		end
	end
	local terrain = Workspace.Terrain
	if not terrain:FindFirstChildOfClass("Clouds") then
		local clouds = Instance.new("Clouds")
		clouds.Cover = 0.55
		clouds.Density = 0.5
		clouds.Color = Color3.fromRGB(245, 250, 255)
		clouds.Parent = terrain
	end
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

-- O76: ein neutraler Sommertag fuer alle Zonen. Zonen unterscheiden sich durch ihre
-- Objektfarben, nicht durch Farbfilter.
local DAY: ZoneMoodPreset = {
	-- etwas dunklere Schattenseiten und vollere Farben: Spielzeug statt Pastell
	ambient = Color3.fromRGB(92, 96, 122),
	outdoorAmbient = Color3.fromRGB(108, 116, 146),
	brightness = 2.3,
	environmentDiffuseScale = 0.4,
	environmentSpecularScale = 0.2,
	atmoColor = Color3.fromRGB(189, 232, 255), -- #BDE8FF
	atmoDecay = Color3.fromRGB(120, 176, 240),
	atmoDensity = 0.14,
	atmoOffset = 0.1,
	atmoGlare = 0,
	atmoHaze = 0.4,
	ccTint = Color3.fromRGB(255, 255, 255),
	ccContrast = 0.16,
	ccSaturation = 0.24,
	bloomIntensity = 0.3,
	bloomSize = 16,
	bloomThreshold = 1.7,
	sunRaysIntensity = 0.02,
	sunRaysSpread = 0.6,
}

local ZONE_PRESETS: { [ZoneId]: ZoneMoodPreset } = {
	SalvageCitadel = DAY,
	DeepPit = DAY,
	RustCanyon = DAY,
	MoltenFoundry = DAY,
	ReactorCore = DAY,
	AbyssalGraveyard = DAY,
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

local NOON: WeatherPreset = {
	clockTime = 14,
	brightness = DAY.brightness,
	ambient = DAY.ambient,
	outdoorAmbient = DAY.outdoorAmbient,
	exposureCompensation = -0.18,
	atmoColor = DAY.atmoColor,
	atmoDecay = DAY.atmoDecay,
	atmoDensity = DAY.atmoDensity,
	atmoOffset = DAY.atmoOffset,
}

local WEATHER_PRESETS: { [WeatherId]: WeatherPreset } = {
	IndustrialSunset = NOON,
	NeonSmogNight = NOON,
	IonStorm = NOON,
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
		Brightness = zonePreset.brightness or weatherFallback.brightness,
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

local function _applyWeather(weatherId: WeatherId): ()
	if _isBlackoutFogActive then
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
end

function LightingController.setLowGfx(enabled: boolean): ()
	_lowGfx = enabled
	_refreshLowVfxEffects()
end

function LightingController.getCurrentZone(): ZoneId
	return _currentZone
end

function LightingController.init(): ()
	_ensureSky()
	_prepareSummerSky()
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

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		localPlayer:GetAttributeChangedSignal("LowVfxMode"):Connect(function()
			_refreshLowVfxEffects()
		end)
	end

	Remotes.get("SabotageFeedback").OnClientEvent
		:Connect(function(payload: Remotes.SabotageFeedbackPayload)
			if payload.isDockAlarm then
				_playOneShotSound("rbxasset://sounds/electronicpingshort.wav", 0.8, 0.8)
			end
		end)

	Remotes.get("WeatherState").OnClientEvent:Connect(function(payload: Remotes.WeatherStatePayload)
		_currentWeather = payload.weatherId
		if not _isBlackoutFogActive then
			_applyWeather(_currentWeather)
		end
	end)

	Remotes.get("WorldEventState").OnClientEvent
		:Connect(function(payload: Remotes.WorldEventStatePayload)
			local eventAtmo = _ensureAtmosphere()
			local tw = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			if payload.active and payload.eventId == "BlackoutFog" then
				_isBlackoutFogActive = true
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
				_applyWeatherPreset(_currentWeather, 2.0)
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
						if not _isBlackoutFogActive then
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
		end
	end)
end

return LightingController
