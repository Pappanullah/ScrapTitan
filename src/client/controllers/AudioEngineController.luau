--!strict

local HapticService = game:GetService("HapticService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AsphaltAudioAssets = require(Shared:WaitForChild("config"):WaitForChild("AsphaltAudioAssets"))
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

-- Overhaul 72: Anti-Fatigue Pitch-Faktor 0.92..1.08 fuer wiederholte Einzel-SFX (Cut/Ping/Lock-On)
local function _rp(basePitch: number): number
	return Overhaul72Config.randomPitch(basePitch)
end

local AudioEngineController = {}

local MIX_GROUP_NAME = "ScrapTitanAudioMix"
local SPATIAL_FOLDER_NAME = "ClientSpatialAudio"

local SOUND_BASS = "rbxasset://sounds/bass.wav"
local SOUND_FOOTSTEPS = "rbxasset://sounds/action_footsteps_plastic.mp3"
local SOUND_PING = "rbxasset://sounds/electronicpingshort.wav"
local SOUND_ROCKET = "rbxasset://sounds/Launching rocket.wav"
local SOUND_COLLIDE = "rbxasset://sounds/collide.wav"

local PIT_RADIUS_STUDS = 92
-- ab hier beginnt der Schrotthafen (gleiche Grenze wie das Gebiets-Schild im HUD)
local HARBOR_Z = -340
local CROSSFADE_INTERVAL_SEC = 0.4
local CROSSFADE_TWEEN_INFO = TweenInfo.new(0.36, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

local DOCK_STEM_PITCH = 1
local PIT_STEM_PITCH = 1
local OVERLOAD_STEM_PITCH = 0.45

local BASE_EQ_LOW_GAIN = 0
local BASE_EQ_HIGH_GAIN = 0
local BASE_REVERB_DRY_LEVEL = 0
local BASE_REVERB_WET_LEVEL = -80

local ALARM_EQ_LOW_GAIN = 4
local ALARM_EQ_HIGH_GAIN = -3
local ALARM_REVERB_DRY_LEVEL = -2
local ALARM_REVERB_WET_LEVEL = -10

local GEYSER_RADIUS = 46
local GEYSER_HEIGHT = 1.5
local GEYSER_MIN_DIST = 12
local GEYSER_MAX_DIST = 85

local GEYSER_POSITIONS: { Vector3 } = {
	Vector3.new(
		math.cos(math.pi * 0.25) * GEYSER_RADIUS,
		GEYSER_HEIGHT,
		math.sin(math.pi * 0.25) * GEYSER_RADIUS
	),
	Vector3.new(
		math.cos(math.pi * 0.75) * GEYSER_RADIUS,
		GEYSER_HEIGHT,
		math.sin(math.pi * 0.75) * GEYSER_RADIUS
	),
	Vector3.new(
		math.cos(math.pi * 1.25) * GEYSER_RADIUS,
		GEYSER_HEIGHT,
		math.sin(math.pi * 1.25) * GEYSER_RADIUS
	),
	Vector3.new(
		math.cos(math.pi * 1.75) * GEYSER_RADIUS,
		GEYSER_HEIGHT,
		math.sin(math.pi * 1.75) * GEYSER_RADIUS
	),
}

local ZONE_DOCK = "DOCK / HUB"
local ZONE_PIT = "PIT COMBAT"
local ZONE_HARBOR = "SCHROTTHAFEN"
local ZONE_OVERLOAD = "OVERLOAD ALARM"

local _localPlayer: Player = Players.LocalPlayer
local _initialized = false
local _running = false
local _hapticToken = 0

local _soundGroup: SoundGroup? = nil
local _equalizer: EqualizerSoundEffect? = nil
local _reverb: ReverbSoundEffect? = nil
local _spatialFolder: Folder? = nil

local _dockStem: Sound? = nil
local _pitStem: Sound? = nil
local _overloadStem: Sound? = nil
local _harborStem: Sound? = nil

local _stemTargets: { [Sound]: number } = {}
local _stemTweens: { [Sound]: Tween } = {}
local _connections: { RBXScriptConnection } = {}
local _finisherToken = 0
local _finisherThreads: { thread } = {}
local _finisherSounds: { Sound } = {}

local _coreAlarmActive = false
local _overloadActive = false
local _lastGeyserTelegraph = false
local _lastGeyserActive = false
local _lastEndgameAttackCounterUntil = 0
local _lastBossRushState = ""
local _lastBossRushStage = 0
local _lastFinisherChainCount = 0
local _lastWeatherSynergyMode = ""
local _duckMult = 1.0 -- O73: Ambient-Ducking (Boss-Telegraph)
local _duckToken = 0
local _musicMult = 1.0 -- O76: Regler "Musik" in den Optionen
local _currentZoneLabel = ZONE_DOCK

local function _isAudioMuted(): boolean
	return _localPlayer:GetAttribute("MuteAudio") == true
end

local function _syncMuteVolume(): ()
	local group = _soundGroup
	if not group then
		return
	end
	group.Volume = if _isAudioMuted() then 0 else 1
end

local function _getPlayerHorizontalPosition(): Vector3?
	local character = _localPlayer.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

local function _isPlayerInPit(): boolean
	local pos = _getPlayerHorizontalPosition()
	if not pos then
		return false
	end
	local horizontalDist = math.sqrt(pos.X * pos.X + pos.Z * pos.Z)
	return horizontalDist <= PIT_RADIUS_STUDS
end

local function _computeZoneLabel(): string
	if _overloadActive or _coreAlarmActive then
		return ZONE_OVERLOAD
	end
	if _isPlayerInPit() then
		return ZONE_PIT
	end
	local pos = _getPlayerHorizontalPosition()
	if pos and pos.Z < HARBOR_Z then
		return ZONE_HARBOR
	end
	return ZONE_DOCK
end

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

local function _tweenStemVolume(stem: Sound?, targetVolume: number): ()
	if not stem then
		return
	end
	local previousTarget = _stemTargets[stem]
	if previousTarget ~= nil and math.abs(previousTarget - targetVolume) < 0.001 then
		return
	end
	_stemTargets[stem] = targetVolume

	local activeTween = _stemTweens[stem]
	if activeTween then
		activeTween:Cancel()
	end

	local tween = TweenService:Create(stem, CROSSFADE_TWEEN_INFO, {
		Volume = targetVolume * _duckMult * _musicMult,
	})
	_stemTweens[stem] = tween
	tween:Play()
end

local function _updateAdaptiveMix(): ()
	_syncMuteVolume()

	local zoneLabel = _computeZoneLabel()
	_currentZoneLabel = zoneLabel

	_tweenStemVolume(_harborStem, if zoneLabel == ZONE_HARBOR then 0.25 else 0)

	if zoneLabel == ZONE_HARBOR then
		_tweenStemVolume(_dockStem, 0)
		_tweenStemVolume(_pitStem, 0)
		_tweenStemVolume(_overloadStem, 0)
	elseif zoneLabel == ZONE_OVERLOAD then
		_tweenStemVolume(_dockStem, 0)
		_tweenStemVolume(_pitStem, 0.3)
		_tweenStemVolume(_overloadStem, 0.05)
	elseif zoneLabel == ZONE_PIT then
		_tweenStemVolume(_dockStem, 0)
		_tweenStemVolume(_pitStem, 0.3)
		_tweenStemVolume(_overloadStem, 0)
	else
		_tweenStemVolume(_dockStem, 0.25)
		_tweenStemVolume(_pitStem, 0)
		_tweenStemVolume(_overloadStem, 0)
	end
end

local function _getOrCreateStem(
	group: SoundGroup,
	name: string,
	soundId: string,
	pitch: number
): Sound
	local existing = group:FindFirstChild(name)
	local sound: Sound
	if existing and existing:IsA("Sound") then
		sound = existing
	else
		sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = soundId
		sound.Volume = 0
		sound.PlaybackSpeed = pitch
		sound.Looped = true
		sound.SoundGroup = group
		sound.Parent = group
	end
	sound.SoundId = soundId
	sound.PlaybackSpeed = pitch
	sound.Looped = true
	sound.SoundGroup = group
	return sound
end

local function _ensureStemPlaying(stem: Sound): ()
	if not stem.IsPlaying then
		pcall(function()
			stem:Play()
		end)
	end
end

local function _ensureSpatialFolder(): Folder
	if _spatialFolder and _spatialFolder.Parent then
		return _spatialFolder
	end

	local existing = workspace:FindFirstChild(SPATIAL_FOLDER_NAME)
	local folder: Folder
	if existing and existing:IsA("Folder") then
		folder = existing
	else
		folder = Instance.new("Folder")
		folder.Name = SPATIAL_FOLDER_NAME
		folder.Parent = workspace
	end
	_spatialFolder = folder
	return folder
end

local function _playSpatial3DSound(
	position: Vector3,
	soundId: string,
	volume: number,
	playbackSpeed: number,
	minDist: number,
	maxDist: number,
	lifetime: number,
	options: {
		endPitch: number?,
		endVolume: number?,
		tweenDuration: number?,
		distortionLevel: number?,
		reverbWetLevel: number?,
		pitchOctave: number?,
	}?
): ()
	if _isAudioMuted() or not _running then
		return
	end

	local folder = _ensureSpatialFolder()
	local anchor = Instance.new("Part")
	anchor.Name = "SpatialAudioAnchor"
	anchor.Size = Vector3.new(0.5, 0.5, 0.5)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Position = position
	anchor.Parent = folder

	local sound = Instance.new("Sound")
	sound.Name = "SpatialSFX"
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = minDist
	sound.RollOffMaxDistance = maxDist
	sound.SoundGroup = _soundGroup
	sound.Parent = anchor

	if options then
		if options.distortionLevel and options.distortionLevel > 0 then
			local distortion = Instance.new("DistortionSoundEffect")
			distortion.Level = options.distortionLevel
			distortion.Parent = sound
		end

		if options.reverbWetLevel then
			local reverb = Instance.new("ReverbSoundEffect")
			reverb.DecayTime = 1.6
			reverb.DryLevel = -1
			reverb.WetLevel = options.reverbWetLevel
			reverb.Parent = sound
		end

		if options.pitchOctave then
			local pitchShift = Instance.new("PitchShiftSoundEffect")
			pitchShift.Octave = options.pitchOctave
			pitchShift.Parent = sound
		end
	end

	pcall(function()
		sound:Play()
	end)

	if options and options.tweenDuration and options.tweenDuration > 0 then
		local props: { [string]: number } = {}
		if options.endPitch then
			props.PlaybackSpeed = options.endPitch
		end
		if options.endVolume then
			props.Volume = options.endVolume
		end
		if props.PlaybackSpeed ~= nil or props.Volume ~= nil then
			local tween = TweenService:Create(
				sound,
				TweenInfo.new(options.tweenDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				props
			)
			tween:Play()
		end
	end

	task.delay(lifetime, function()
		if anchor.Parent then
			anchor:Destroy()
		end
	end)
end

local function _playOneShot2DSound(
	soundId: string,
	volume: number,
	playbackSpeed: number,
	lifetime: number,
	distortionLevel: number?
): ()
	local group = _soundGroup
	if not group or _isAudioMuted() or not _running then
		return
	end

	local sound = Instance.new("Sound")
	sound.Name = "ImpactOneShot"
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed
	sound.SoundGroup = group
	sound.Parent = group

	if distortionLevel and distortionLevel > 0 then
		local distortion = Instance.new("DistortionSoundEffect")
		distortion.Level = distortionLevel
		distortion.Parent = sound
	end

	pcall(function()
		sound:Play()
	end)

	task.delay(lifetime, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

local function _pulseProximityHaptic(
	origin: Vector3,
	maxRange: number,
	maxIntensity: number,
	duration: number
): ()
	local pos = _getPlayerHorizontalPosition()
	if not pos then
		return
	end
	local dist = (pos - origin).Magnitude
	if dist > maxRange then
		return
	end
	local falloff = math.clamp(1 - (dist / maxRange), 0.12, 1)
	AudioEngineController.pulseHaptic(maxIntensity * falloff, duration)
end

local function _playGeyserTelegraphAudio(): ()
	for _, geyserPos in ipairs(GEYSER_POSITIONS) do
		_playSpatial3DSound(
			geyserPos,
			SOUND_PING,
			0.22,
			1.35,
			GEYSER_MIN_DIST,
			GEYSER_MAX_DIST,
			1.8,
			{
				endPitch = 1.95,
				endVolume = 0.36,
				tweenDuration = 1.3,
				reverbWetLevel = -10,
			}
		)
	end
end

local function _playGeyserEruptionAudio(): ()
	local playerPos = _getPlayerHorizontalPosition()
	local closestDist = math.huge

	for _, geyserPos in ipairs(GEYSER_POSITIONS) do
		_playSpatial3DSound(
			geyserPos,
			SOUND_ROCKET,
			0.48,
			0.68,
			GEYSER_MIN_DIST,
			GEYSER_MAX_DIST,
			2.4,
			{
				distortionLevel = 0.2,
				reverbWetLevel = -8,
			}
		)

		if playerPos then
			local dist = (playerPos - geyserPos).Magnitude
			if dist < closestDist then
				closestDist = dist
			end
		end
	end

	if closestDist <= GEYSER_MAX_DIST then
		local intensity = math.clamp(1 - (closestDist / GEYSER_MAX_DIST), 0.15, 0.52)
		AudioEngineController.pulseHaptic(intensity, 0.24)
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

	local eq: EqualizerSoundEffect? = group:FindFirstChildOfClass("EqualizerSoundEffect")
	if not eq then
		local newEq = Instance.new("EqualizerSoundEffect")
		newEq.Name = "MixEqualizer"
		newEq.MidGain = 0
		newEq.Parent = group
		eq = newEq
	end
	_equalizer = eq

	local reverb: ReverbSoundEffect? = group:FindFirstChildOfClass("ReverbSoundEffect")
	if not reverb then
		local newReverb = Instance.new("ReverbSoundEffect")
		newReverb.Name = "MixReverb"
		newReverb.DecayTime = 1.4
		newReverb.Density = 0.8
		newReverb.Diffusion = 0.8
		newReverb.Parent = group
		reverb = newReverb
	end
	_reverb = reverb

	_applyAlarmMix(false)

	-- Clean up legacy single ambient hum if present from older runtime state
	local legacyAmbient = group:FindFirstChild("IndustrialAmbientHum")
	if legacyAmbient and legacyAmbient:IsA("Sound") then
		legacyAmbient:Stop()
		legacyAmbient:Destroy()
	end

	local dockStem = _getOrCreateStem(
		group,
		"DockPulseStem",
		AsphaltAudioAssets.resolveSoundId("MusicCalm", SOUND_BASS),
		DOCK_STEM_PITCH
	)
	_dockStem = dockStem

	local pitStem = _getOrCreateStem(
		group,
		"PitCombatStem",
		AsphaltAudioAssets.resolveSoundId("MusicFight", SOUND_FOOTSTEPS),
		PIT_STEM_PITCH
	)
	_pitStem = pitStem

	local overloadStem =
		_getOrCreateStem(group, "OverloadAlarmStem", SOUND_ROCKET, OVERLOAD_STEM_PITCH)
	if not overloadStem:FindFirstChildOfClass("DistortionSoundEffect") then
		local overloadDist = Instance.new("DistortionSoundEffect")
		overloadDist.Name = "OverloadDistortion"
		overloadDist.Level = 0.24
		overloadDist.Parent = overloadStem
	end
	if not overloadStem:FindFirstChildOfClass("ReverbSoundEffect") then
		local overloadReverb = Instance.new("ReverbSoundEffect")
		overloadReverb.Name = "OverloadReverb"
		overloadReverb.DecayTime = 1.8
		overloadReverb.DryLevel = -2
		overloadReverb.WetLevel = -8
		overloadReverb.Parent = overloadStem
	end
	_overloadStem = overloadStem

	local harborStem = _getOrCreateStem(
		group,
		"HarborStem",
		AsphaltAudioAssets.resolveSoundId("MusicHarbor", SOUND_BASS),
		1
	)
	_harborStem = harborStem

	_ensureStemPlaying(harborStem)
	_ensureStemPlaying(dockStem)
	_ensureStemPlaying(pitStem)
	_ensureStemPlaying(overloadStem)

	_ensureSpatialFolder()
	_syncMuteVolume()
end

local function _clearFinisherAudio(): ()
	_finisherToken += 1
	for _, threadHandle in ipairs(_finisherThreads) do
		pcall(task.cancel, threadHandle)
	end
	table.clear(_finisherThreads)

	for _, sound in ipairs(_finisherSounds) do
		if sound.Parent then
			pcall(function()
				sound:Stop()
			end)
			sound:Destroy()
		end
	end
	table.clear(_finisherSounds)
end

local function _playTrackedFinisher2DSound(
	soundId: string,
	volume: number,
	playbackSpeed: number,
	lifetime: number,
	distortionLevel: number?,
	endPitch: number?,
	tweenDuration: number?
): ()
	local group = _soundGroup
	if not group or _isAudioMuted() or not _running then
		return
	end

	local sound = Instance.new("Sound")
	sound.Name = "FinisherOneShot"
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed
	sound.SoundGroup = group
	sound.Parent = group
	table.insert(_finisherSounds, sound)

	if distortionLevel and distortionLevel > 0 then
		local distortion = Instance.new("DistortionSoundEffect")
		distortion.Level = distortionLevel
		distortion.Parent = sound
	end

	pcall(function()
		sound:Play()
	end)

	if endPitch and tweenDuration and tweenDuration > 0 then
		TweenService:Create(
			sound,
			TweenInfo.new(tweenDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ PlaybackSpeed = endPitch }
		):Play()
	end

	local cleanupThread = task.delay(lifetime, function()
		local idx = table.find(_finisherSounds, sound)
		if idx then
			table.remove(_finisherSounds, idx)
		end
		if sound.Parent then
			sound:Destroy()
		end
	end)
	table.insert(_finisherThreads, cleanupThread)
end

local function _playTitanCollapseFinisherAudio(payload: Remotes.TitanCollapseFinisherPayload): ()
	if _isAudioMuted() or not _running then
		return
	end

	_clearFinisherAudio()
	local token = _finisherToken
	local origin = if typeof(payload.position) == "Vector3" then payload.position else Vector3.zero

	-- Stage 1 — 0.0s (Anticipation): deep sub-bass drop + rising overload whine
	_playTrackedFinisher2DSound(SOUND_BASS, 0.38, 0.25, 2.5, 0.14, nil, nil)
	_playTrackedFinisher2DSound(SOUND_PING, 0.32, 1.6, 0.9, nil, 2.15, 0.48)
	AudioEngineController.pulseHaptic(0.26, 0.18)

	-- Stage 2 — 0.5s–1.6s (Impact Chain): 5 staggered spatial 3D detonations + escalating haptic
	local chainDelays: { number } = { 0.50, 0.775, 1.05, 1.325, 1.60 }
	for idx, delaySec in ipairs(chainDelays) do
		local detThread = task.delay(delaySec, function()
			if not _running or _finisherToken ~= token or _isAudioMuted() then
				return
			end
			local angle = (idx - 1) * (math.pi * 2 / #chainDelays)
			local radius = 8 + (idx % 2) * 5
			local height = 3 + idx * 2.2
			local detPos = origin
				+ Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)

			local collidePitch = 0.55 - (idx - 1) * 0.032
			local collideVolume = 0.44 + (idx - 1) * 0.03
			_playSpatial3DSound(detPos, SOUND_COLLIDE, collideVolume, collidePitch, 18, 240, 2.2, {
				distortionLevel = 0.2,
				reverbWetLevel = -6,
			})
			_playSpatial3DSound(detPos, SOUND_ROCKET, 0.34, 0.74 + (idx - 1) * 0.06, 18, 210, 1.6, {
				reverbWetLevel = -8,
			})
			AudioEngineController.pulseHaptic(0.38 + (idx - 1) * 0.13, 0.16 + (idx - 1) * 0.02)
		end)
		table.insert(_finisherThreads, detThread)
	end

	-- Stage 3 — 1.8s (Aftermath): massive final shockwave boom + triumphant metallic chime
	local aftermathThread = task.delay(1.8, function()
		if not _running or _finisherToken ~= token or _isAudioMuted() then
			return
		end
		_playTrackedFinisher2DSound(SOUND_COLLIDE, 0.55, 0.28, 2.6, 0.28, nil, nil)
		_playSpatial3DSound(origin, SOUND_COLLIDE, 0.55, 0.28, 24, 280, 2.6, {
			distortionLevel = 0.22,
			reverbWetLevel = -4,
			pitchOctave = 0.75,
		})
		_playTrackedFinisher2DSound(SOUND_PING, 0.42, 1.25, 1.8, nil, nil, nil)
		AudioEngineController.pulseHaptic(1.0, 0.36)
	end)
	table.insert(_finisherThreads, aftermathThread)
end

local function _cleanup(): ()
	_running = false
	_initialized = false
	_lastEndgameAttackCounterUntil = 0
	_lastBossRushState = ""
	_lastBossRushStage = 0
	_lastWeatherSynergyMode = ""

	_clearFinisherAudio()

	for _, conn in ipairs(_connections) do
		conn:Disconnect()
	end
	table.clear(_connections)

	for stem, tween in pairs(_stemTweens) do
		tween:Cancel()
		_stemTweens[stem] = nil
	end
	table.clear(_stemTargets)

	if _spatialFolder and _spatialFolder.Parent then
		_spatialFolder:Destroy()
	end
	_spatialFolder = nil
end

-- O73: Ambient-Stems kurz absenken (z. B. Boss-Telegraph), Hierarchie Boss > Hit > Pickup > UI > Ambient.
function AudioEngineController.duckAmbient(seconds: number): ()
	if not _running then
		return
	end
	_duckToken += 1
	local token = _duckToken
	_duckMult = Overhaul73Config.AUDIO_DUCK_MULT
	table.clear(_stemTargets)
	_updateAdaptiveMix()
	task.delay(math.clamp(seconds, 0.5, 6), function()
		if token ~= _duckToken then
			return
		end
		_duckMult = 1.0
		table.clear(_stemTargets)
		_updateAdaptiveMix()
	end)
end

function AudioEngineController.getCurrentZoneLabel(): string
	return _currentZoneLabel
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
		HapticService:SetMotor(
			Enum.UserInputType.Gamepad1,
			Enum.VibrationMotor.Large,
			clampedIntensity
		)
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

function AudioEngineController.playOverchargeBreach(position: Vector3?): ()
	AudioEngineController.pulseHaptic(0.9, 0.22)

	if _isAudioMuted() or not _running then
		return
	end

	if position then
		-- High-frequency charge-chime + deep plasma breach impact (built-in rbxasset://sounds/ only)
		_playSpatial3DSound(position, SOUND_PING, 0.42, 2.35, 14, 160, 0.9, {
			endPitch = 2.85,
			tweenDuration = 0.16,
			reverbWetLevel = -8,
		})
		_playSpatial3DSound(position, SOUND_COLLIDE, 0.62, 0.46, 16, 180, 1.8, {
			distortionLevel = 0.35,
			reverbWetLevel = -5,
			pitchOctave = 0.72,
		})
		_playSpatial3DSound(position, SOUND_BASS, 0.48, 0.52, 16, 180, 1.6, {
			distortionLevel = 0.2,
			reverbWetLevel = -6,
		})
	else
		_playOneShot2DSound(SOUND_PING, 0.38, 2.35, 0.9)
		_playOneShot2DSound(SOUND_COLLIDE, 0.56, 0.46, 1.8, 0.35)
		_playOneShot2DSound(SOUND_BASS, 0.44, 0.52, 1.6, 0.2)
	end
end

local function _playTweened2DSound(
	name: string,
	soundId: string,
	volume: number,
	startPitch: number,
	endPitch: number,
	tweenDuration: number,
	lifetime: number,
	options: {
		distortionLevel: number?,
		pitchOctave: number?,
		reverbWetLevel: number?,
	}?
): ()
	local group = _soundGroup
	if not group or _isAudioMuted() or not _running then
		return
	end

	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = startPitch
	sound.SoundGroup = group
	sound.Parent = group

	if options then
		if options.distortionLevel and options.distortionLevel > 0 then
			local distortion = Instance.new("DistortionSoundEffect")
			distortion.Level = options.distortionLevel
			distortion.Parent = sound
		end
		if options.pitchOctave then
			local pitchShift = Instance.new("PitchShiftSoundEffect")
			pitchShift.Octave = options.pitchOctave
			pitchShift.Parent = sound
		end
		if options.reverbWetLevel then
			local reverb = Instance.new("ReverbSoundEffect")
			reverb.DecayTime = 1.8
			reverb.DryLevel = -1
			reverb.WetLevel = options.reverbWetLevel
			reverb.Parent = sound
		end
	end

	local cleaned = false
	local pitchTween: Tween? = nil
	local function cleanupSound(): ()
		if cleaned then
			return
		end
		cleaned = true
		if pitchTween then
			pitchTween:Cancel()
			pitchTween = nil
		end
		if sound.Parent then
			sound:Destroy()
		end
	end

	sound.Ended:Connect(cleanupSound)
	pcall(function()
		sound:Play()
	end)

	if tweenDuration > 0 then
		pitchTween = TweenService:Create(
			sound,
			TweenInfo.new(tweenDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ PlaybackSpeed = endPitch }
		)
		if pitchTween then
			pitchTween:Play()
		end
	end

	task.delay(lifetime, cleanupSound)
end

function AudioEngineController.playResonanceStagger(): ()
	AudioEngineController.pulseHaptic(0.95, 0.30)

	if _isAudioMuted() or not _running then
		return
	end

	-- Deep sub-bass stagger drop (built-in rbxasset://sounds/ only)
	_playTweened2DSound("ResonanceStaggerSubDrop", SOUND_BASS, 0.68, 0.62, 0.30, 0.70, 1.8, {
		distortionLevel = 0.22,
		pitchOctave = 0.62,
		reverbWetLevel = -6,
	})
	-- Heavy metallic chassis groan
	_playTweened2DSound("ResonanceStaggerGroan", SOUND_COLLIDE, 0.56, 0.40, 0.22, 1.10, 2.2, {
		distortionLevel = 0.30,
		pitchOctave = 0.66,
		reverbWetLevel = -4,
	})
	-- Hydraulic vent release
	_playOneShot2DSound(SOUND_ROCKET, 0.24, 0.44, 1.4, 0.14)
end

function AudioEngineController.playSmelterPayout(position: Vector3?): ()
	if _isAudioMuted() or not _running then
		return
	end

	local soundId = AsphaltAudioAssets.resolveSoundId("RailgunBlast", SOUND_COLLIDE)
	if soundId ~= SOUND_COLLIDE then
		_playTweened2DSound("OverchargedRailgunBlast", soundId, 0.68, 1.0, 0.96, 1.1, 1.6, {
			reverbWetLevel = -5,
		})
		if position then
			_playSpatial3DSound(position, soundId, 0.72, 1.0, 18, 240, 1.6, {
				endPitch = 0.94,
				endVolume = 0.08,
				tweenDuration = 1.1,
				reverbWetLevel = -5,
			})
		end
		return
	end

	if position then
		-- Metallic melt sizzle + bright payout chime (built-in rbxasset://sounds/ only)
		_playSpatial3DSound(position, SOUND_ROCKET, 0.34, 1.65, 10, 120, 1.1, {
			endPitch = 1.15,
			endVolume = 0.05,
			tweenDuration = 0.55,
			reverbWetLevel = -8,
		})
		_playSpatial3DSound(position, SOUND_PING, 0.38, 1.95, 10, 120, 0.85, {
			endPitch = 2.45,
			tweenDuration = 0.18,
			reverbWetLevel = -6,
		})
		task.delay(0.09, function()
			if _isAudioMuted() or not _running then
				return
			end
			_playSpatial3DSound(position, SOUND_PING, 0.26, 2.55, 10, 120, 0.75, {
				reverbWetLevel = -6,
			})
		end)
	else
		_playTweened2DSound("SmelterMeltHiss", SOUND_ROCKET, 0.30, 1.65, 1.15, 0.50, 1.1, {
			reverbWetLevel = -8,
		})
		_playTweened2DSound("SmelterPayoutChime", SOUND_PING, 0.34, 1.95, 2.45, 0.18, 0.85, {
			reverbWetLevel = -6,
		})
	end
end

function AudioEngineController.playOverchargedRailgun(position: Vector3?): ()
	AudioEngineController.pulseHaptic(0.95, 0.28)

	if _isAudioMuted() or not _running then
		return
	end

	local soundId = AsphaltAudioAssets.resolveSoundId("RailgunBlast", SOUND_COLLIDE)
	if soundId ~= SOUND_COLLIDE then
		_playTweened2DSound("OverchargedRailgunBlast", soundId, 0.68, 1.0, 0.96, 1.1, 1.6, {
			reverbWetLevel = -5,
		})
		if position then
			_playSpatial3DSound(position, soundId, 0.72, 1.0, 18, 240, 1.6, {
				endPitch = 0.94,
				endVolume = 0.08,
				tweenDuration = 1.1,
				reverbWetLevel = -5,
			})
		end
		return
	end

	if position then
		-- Overcharged gold-cyan railgun discharge (built-in rbxasset://sounds/ only)
		_playSpatial3DSound(position, SOUND_PING, 0.46, 2.55, 16, 220, 1.0, {
			endPitch = 1.45,
			tweenDuration = 0.22,
			reverbWetLevel = -6,
		})
		_playSpatial3DSound(position, SOUND_ROCKET, 0.52, 1.35, 18, 240, 1.5, {
			endPitch = 0.72,
			endVolume = 0.08,
			tweenDuration = 0.45,
			distortionLevel = 0.28,
			reverbWetLevel = -5,
		})
		_playSpatial3DSound(position, SOUND_COLLIDE, 0.65, 0.48, 18, 240, 1.8, {
			distortionLevel = 0.35,
			pitchOctave = 0.68,
			reverbWetLevel = -4,
		})
	else
		_playTweened2DSound(
			"OverchargedRailgunDischarge",
			SOUND_PING,
			0.42,
			2.55,
			1.45,
			0.22,
			1.0,
			{
				reverbWetLevel = -6,
			}
		)
		_playTweened2DSound("OverchargedRailgunBeam", SOUND_ROCKET, 0.48, 1.35, 0.72, 0.45, 1.5, {
			distortionLevel = 0.28,
			reverbWetLevel = -5,
		})
		_playOneShot2DSound(SOUND_COLLIDE, 0.58, 0.48, 1.8, 0.35)
	end
end

function AudioEngineController.playStaggerExecution(): ()
	AudioEngineController.pulseHaptic(1.0, 0.38)

	if _isAudioMuted() or not _running then
		return
	end

	-- Stagger execution impact: deep sub-bass drop + heavy crack + bright execution chime (built-in rbxasset://sounds/ only)
	_playTweened2DSound("StaggerExecutionSubDrop", SOUND_BASS, 0.72, 0.75, 0.26, 0.85, 2.0, {
		distortionLevel = 0.28,
		pitchOctave = 0.58,
		reverbWetLevel = -4,
	})
	_playTweened2DSound("StaggerExecutionCrack", SOUND_COLLIDE, 0.68, 0.55, 0.24, 0.95, 2.2, {
		distortionLevel = 0.38,
		pitchOctave = 0.64,
		reverbWetLevel = -3,
	})
	_playTweened2DSound("StaggerExecutionChime", SOUND_PING, 0.44, 1.85, 2.75, 0.24, 1.1, {
		reverbWetLevel = -5,
	})
	_playOneShot2DSound(SOUND_ROCKET, 0.36, 0.58, 1.5, 0.22)
end

function AudioEngineController.playOverheatCut(position: Vector3?): ()
	if _isAudioMuted() or not _running then
		return
	end

	-- Subtle reactor-heat / plasma-crackle accent (built-in rbxasset://sounds/ only)
	if position then
		_playSpatial3DSound(position, SOUND_ROCKET, 0.18, _rp(2.15), 10, 120, 0.55, {
			endPitch = 1.45,
			endVolume = 0.03,
			tweenDuration = 0.32,
			distortionLevel = 0.22,
			reverbWetLevel = -12,
		})
		_playSpatial3DSound(position, SOUND_PING, 0.14, _rp(2.40), 10, 110, 0.45, {
			endPitch = 2.95,
			endVolume = 0.02,
			tweenDuration = 0.18,
			reverbWetLevel = -10,
		})
	else
		_playTweened2DSound(
			"OverheatCutThermalHiss",
			SOUND_ROCKET,
			0.16,
			_rp(2.15),
			1.45,
			0.32,
			0.55,
			{
				distortionLevel = 0.22,
				reverbWetLevel = -12,
			}
		)
		_playTweened2DSound(
			"OverheatCutPlasmaCrackle",
			SOUND_PING,
			0.12,
			_rp(2.40),
			2.95,
			0.18,
			0.45,
			{
				reverbWetLevel = -10,
			}
		)
	end
end

function AudioEngineController.playSpotlightSweep(mode: string): ()
	if _isAudioMuted() or not _running then
		return
	end

	local isOverload = mode == "Overload"

	-- Mechanical relay clack + deep spotlight servo/sub-sweep (built-in rbxasset://sounds/ only)
	_playOneShot2DSound(
		SOUND_FOOTSTEPS,
		if isOverload then 0.34 else 0.28,
		if isOverload then 1.85 else 1.55,
		0.35,
		0.12
	)
	_playOneShot2DSound(
		SOUND_COLLIDE,
		if isOverload then 0.26 else 0.22,
		if isOverload then 2.45 else 2.15,
		0.35,
		0.18
	)

	_playTweened2DSound(
		"SpotlightServoSweep",
		SOUND_ROCKET,
		if isOverload then 0.30 else 0.24,
		if isOverload then 0.55 else 0.48,
		if isOverload then 0.92 else 0.78,
		0.42,
		0.95,
		{
			distortionLevel = 0.14,
			pitchOctave = 0.75,
			reverbWetLevel = -10,
		}
	)
	_playTweened2DSound(
		"SpotlightSubSweep",
		SOUND_BASS,
		if isOverload then 0.38 else 0.32,
		if isOverload then 0.68 else 0.58,
		if isOverload then 0.38 else 0.32,
		0.48,
		1.05,
		{
			pitchOctave = 0.65,
			reverbWetLevel = -8,
		}
	)
end

function AudioEngineController.playCoreLockOn(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.38, 0.10)

	-- Crisp dual-stage target lock-on chirp + mechanical relay click (built-in rbxasset://sounds/ only)
	_playOneShot2DSound(SOUND_FOOTSTEPS, 0.20, _rp(2.10), 0.25, 0.08)
	_playTweened2DSound("CoreLockOnChirp", SOUND_PING, 0.32, 1.55, 2.35, 0.16, 0.55, {
		reverbWetLevel = -8,
	})
	task.delay(0.11, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.28, _rp(2.65), 0.45)
	end)
end

function AudioEngineController.playRailgunCharge(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.32, 0.12)

	-- Rising capacitor charge hum + harmonic targeting sweep (built-in rbxasset://sounds/ only)
	_playOneShot2DSound(SOUND_FOOTSTEPS, 0.18, 1.65, 0.30, 0.08)
	_playTweened2DSound("RailgunChargeHum", SOUND_ROCKET, 0.16, 0.42, 1.35, 0.72, 1.15, {
		distortionLevel = 0.12,
		reverbWetLevel = -10,
	})
	_playTweened2DSound("RailgunChargeSweep", SOUND_PING, 0.14, 0.85, 2.35, 0.65, 1.05, {
		reverbWetLevel = -8,
	})
end

function AudioEngineController.playTelemetryPing(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.22, 0.06)

	-- Clean electronic terminal-confirm beep (built-in rbxasset://sounds/ only)
	_playOneShot2DSound(SOUND_PING, 0.32, _rp(1.85), 0.40)
	task.delay(0.07, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.24, _rp(2.40), 0.40)
	end)
end

function AudioEngineController.playCoreExtractionConfirm(position: Vector3?): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.45, 0.14)

	-- Metallic pressure-chamber lock + pneumatic release + harmonic confirm (built-in rbxasset://sounds/ only)
	_playOneShot2DSound(SOUND_COLLIDE, 0.34, 0.78, 0.85, 0.10)
	_playTweened2DSound("CoreExtractionChamberHiss", SOUND_ROCKET, 0.20, 1.55, 0.85, 0.36, 0.65, {
		reverbWetLevel = -8,
	})
	if position then
		_playSpatial3DSound(position, SOUND_COLLIDE, 0.42, 0.72, 12, 85, 1.0, {
			reverbWetLevel = -6,
		})
	end

	task.delay(0.10, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.30, 1.65, 0.45)
	end)
	task.delay(0.18, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.26, 2.20, 0.45)
	end)
end

function AudioEngineController.playShieldBreak(position: Vector3?): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.85, 0.24)

	local soundId = AsphaltAudioAssets.resolveSoundId("ShieldShatter", SOUND_COLLIDE)
	if soundId ~= SOUND_COLLIDE then
		_playTweened2DSound("ShieldBreakShatter", soundId, 0.66, 1.0, 0.95, 0.95, 1.35, {
			reverbWetLevel = -5,
		})
		if position then
			_playSpatial3DSound(position, soundId, 0.62, 1.0, 16, 200, 1.35, {
				endPitch = 0.92,
				endVolume = 0.06,
				tweenDuration = 0.95,
				reverbWetLevel = -5,
			})
		end
		return
	end

	-- Crystalline shield shatter + sub-bass discharge + high harmonic chime (built-in rbxasset://sounds/ only)
	_playTweened2DSound("ShieldBreakSubDrop", SOUND_BASS, 0.64, 0.85, 0.30, 0.65, 1.5, {
		distortionLevel = 0.24,
		pitchOctave = 0.62,
		reverbWetLevel = -6,
	})
	_playTweened2DSound("ShieldBreakShatter", SOUND_COLLIDE, 0.60, 1.35, 0.55, 0.55, 1.4, {
		distortionLevel = 0.32,
		reverbWetLevel = -4,
	})
	_playTweened2DSound("ShieldBreakHarmonic", SOUND_PING, 0.42, 2.25, 1.45, 0.35, 0.9, {
		reverbWetLevel = -5,
	})
	_playOneShot2DSound(SOUND_ROCKET, 0.28, 1.65, 0.85, 0.18)

	if position then
		_playSpatial3DSound(position, SOUND_COLLIDE, 0.56, 1.25, 16, 200, 1.4, {
			endPitch = 0.52,
			endVolume = 0.04,
			tweenDuration = 0.55,
			distortionLevel = 0.28,
			reverbWetLevel = -5,
		})
	end
end

function AudioEngineController.playSynergyOverdrive(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.75, 0.20)

	-- Gold-cyan synergy overdrive surge + rising harmonic chime (built-in rbxasset://sounds/ only)
	_playTweened2DSound("SynergyOverdriveSurge", SOUND_BASS, 0.48, 0.72, 1.35, 0.55, 1.3, {
		pitchOctave = 1.15,
		reverbWetLevel = -6,
	})
	_playTweened2DSound("SynergyOverdriveShimmer", SOUND_PING, 0.38, 1.45, 2.35, 0.45, 1.0, {
		reverbWetLevel = -4,
	})
	_playOneShot2DSound(SOUND_ROCKET, 0.24, 1.55, 0.9, 0.14)

	task.delay(0.12, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.28, 2.50, 0.55)
	end)
end

function AudioEngineController.playEndgameBossSpawn(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.95, 0.32)

	-- Deep endgame boss horn stinger + sub-bass rumble (built-in rbxasset://sounds/ only)
	_playTweened2DSound("EndgameBossHornPrimary", SOUND_BASS, 0.74, 0.42, 0.30, 1.15, 2.1, {
		distortionLevel = 0.34,
		pitchOctave = 0.50,
		reverbWetLevel = -3,
	})
	_playTweened2DSound("EndgameBossHornRocket", SOUND_ROCKET, 0.46, 0.38, 0.24, 1.05, 1.9, {
		distortionLevel = 0.28,
		pitchOctave = 0.55,
		reverbWetLevel = -4,
	})
	_playOneShot2DSound(SOUND_COLLIDE, 0.42, 0.36, 1.8, 0.26)

	task.delay(0.18, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playTweened2DSound("EndgameBossHornSwell", SOUND_BASS, 0.58, 0.52, 0.34, 1.0, 1.8, {
			distortionLevel = 0.28,
			pitchOctave = 0.54,
			reverbWetLevel = -4,
		})
		_playOneShot2DSound(SOUND_PING, 0.22, 0.78, 0.9)
	end)
end

function AudioEngineController.playPrestigeChime(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.55, 0.16)

	-- Golden monument prestige chime + warm harmonic swell (built-in rbxasset://sounds/ only)
	_playTweened2DSound("PrestigeChimeSwell", SOUND_BASS, 0.36, 0.85, 1.45, 0.50, 1.1, {
		pitchOctave = 1.25,
		reverbWetLevel = -5,
	})
	_playTweened2DSound("PrestigeChimePrimary", SOUND_PING, 0.42, 1.50, 2.25, 0.42, 0.95, {
		reverbWetLevel = -4,
	})

	task.delay(0.10, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.34, 2.00, 0.55)
	end)
	task.delay(0.20, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.28, 2.50, 0.60)
	end)
end

function AudioEngineController.playMagneticSurge(stage: "Charging" | "Surge"): ()
	if _isAudioMuted() or not _running then
		return
	end

	if stage == "Charging" then
		AudioEngineController.pulseHaptic(0.45, 0.14)

		-- Rising electromagnetic coil hum + telegraph chime (built-in rbxasset://sounds/ only)
		_playTweened2DSound("MagneticSurgeChargeHum", SOUND_BASS, 0.34, 0.65, 1.35, 0.55, 1.1, {
			pitchOctave = 1.12,
			reverbWetLevel = -6,
		})
		_playTweened2DSound("MagneticSurgeChargePing", SOUND_PING, 0.28, 1.25, 1.95, 0.38, 0.9, {
			reverbWetLevel = -4,
		})

		task.delay(0.16, function()
			if _isAudioMuted() or not _running then
				return
			end
			_playOneShot2DSound(SOUND_PING, 0.22, 1.85, 0.45)
		end)
		return
	end

	-- "Surge": full magnetic arc discharge snap + sub-bass burst + high shimmer
	AudioEngineController.pulseHaptic(0.85, 0.24)

	_playTweened2DSound("MagneticSurgeBurstBass", SOUND_BASS, 0.54, 1.15, 0.52, 0.50, 1.4, {
		distortionLevel = 0.24,
		pitchOctave = 0.85,
		reverbWetLevel = -4,
	})
	_playTweened2DSound("MagneticSurgeBurstRocket", SOUND_ROCKET, 0.32, 1.45, 0.95, 0.32, 0.95, {
		reverbWetLevel = -5,
	})
	_playOneShot2DSound(SOUND_COLLIDE, 0.36, 1.55, 1.2, 0.18)

	task.delay(0.10, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.34, 2.35, 0.50)
	end)
	task.delay(0.22, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.24, 2.85, 0.45)
	end)
end

function AudioEngineController.playVoidPullTelegraph(position: Vector3?): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.45, 0.16)

	local soundId = AsphaltAudioAssets.resolveSoundId("VoidPull", SOUND_BASS)
	if soundId ~= SOUND_BASS then
		_playTweened2DSound("VoidPullDeepHum", soundId, 0.62, 1.0, 0.92, 1.4, 2.3, {
			reverbWetLevel = -6,
		})
		if position then
			_playSpatial3DSound(position, soundId, 0.58, 0.96, 16, 210, 2.3, {
				endPitch = 0.88,
				endVolume = 0.12,
				tweenDuration = 1.4,
				reverbWetLevel = -6,
			})
		end
		return
	end

	-- Fallback: Deep void hum via bass.wav at lower pitch (built-in rbxasset://sounds/ only)
	_playTweened2DSound("VoidPullDeepHum", SOUND_BASS, 0.56, 0.46, 0.24, 0.85, 1.75, {
		distortionLevel = 0.22,
		pitchOctave = 0.52,
		reverbWetLevel = -4,
	})
	if position then
		_playSpatial3DSound(position, SOUND_BASS, 0.52, 0.36, 16, 210, 1.65, {
			endPitch = 0.22,
			endVolume = 0.08,
			tweenDuration = 0.85,
			distortionLevel = 0.18,
			pitchOctave = 0.55,
			reverbWetLevel = -4,
		})
	end
end

function AudioEngineController.playSolarFlareSweepTelegraph(position: Vector3?): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.55, 0.18)

	local soundId = AsphaltAudioAssets.resolveSoundId("SolarFlare", SOUND_ROCKET)
	if soundId ~= SOUND_ROCKET then
		_playTweened2DSound("SolarFlareIgnitionSweep", soundId, 0.56, 1.0, 1.05, 1.2, 1.9, {
			reverbWetLevel = -6,
		})
		if position then
			_playSpatial3DSound(position, soundId, 0.54, 1.0, 18, 220, 1.9, {
				endPitch = 1.06,
				endVolume = 0.10,
				tweenDuration = 1.2,
				reverbWetLevel = -6,
			})
		end
		return
	end

	-- Fallback: Solar ignition sweep via Launching rocket.wav (built-in rbxasset://sounds/ only)
	_playTweened2DSound("SolarFlareIgnitionSweep", SOUND_ROCKET, 0.44, 0.56, 1.32, 0.78, 1.55, {
		distortionLevel = 0.18,
		reverbWetLevel = -5,
	})
	if position then
		_playSpatial3DSound(position, SOUND_ROCKET, 0.48, 0.68, 18, 220, 1.50, {
			endPitch = 1.24,
			endVolume = 0.06,
			tweenDuration = 0.75,
			distortionLevel = 0.16,
			reverbWetLevel = -5,
		})
	end
end

function AudioEngineController.playEndgameCounterDisrupt(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.78, 0.20)

	local soundId = AsphaltAudioAssets.resolveSoundId("CounterStrike", SOUND_PING)
	if soundId ~= SOUND_PING then
		_playTweened2DSound("EndgameCounterDisruptChime", soundId, 0.60, 1.0, 1.02, 0.8, 1.45, {
			reverbWetLevel = -5,
		})
		return
	end

	-- Fallback: Counter-Strike disrupt chime: electronicpingshort.wav + collide.wav (built-in rbxasset://sounds/ only)
	_playTweened2DSound("EndgameCounterDisruptChime", SOUND_PING, 0.42, 1.65, 2.55, 0.26, 0.85, {
		reverbWetLevel = -4,
	})
	_playTweened2DSound("EndgameCounterDisruptSnap", SOUND_COLLIDE, 0.46, 1.45, 0.72, 0.36, 1.15, {
		distortionLevel = 0.18,
		reverbWetLevel = -5,
	})

	task.delay(0.11, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.34, 2.75, 0.50)
	end)
end

function AudioEngineController.playBossRushStart(stage: number): ()
	if _isAudioMuted() or not _running then
		return
	end

	local clampedStage = math.clamp(math.floor(stage), 1, 3)
	AudioEngineController.pulseHaptic(0.62 + (clampedStage - 1) * 0.14, 0.24)

	local soundId = AsphaltAudioAssets.resolveSoundId("BossRushHorn", SOUND_BASS)
	if soundId ~= SOUND_BASS then
		local hornPitch = 0.96 + (clampedStage - 1) * 0.06
		_playTweened2DSound(
			"BossRushStartHorn",
			soundId,
			0.68,
			hornPitch,
			hornPitch * 0.94,
			1.6,
			2.7,
			{
				reverbWetLevel = -4,
			}
		)
		return
	end

	-- Fallback: Boss Rush launch: bass.wav + Launching rocket.wav with escalating pitch by stage (built-in rbxasset://sounds/ only)
	local bassStartPitch = 0.54 + (clampedStage - 1) * 0.12
	local bassEndPitch = 0.34 + (clampedStage - 1) * 0.08
	local rocketStartPitch = 0.72 + (clampedStage - 1) * 0.20
	local rocketEndPitch = 1.28 + (clampedStage - 1) * 0.24

	_playTweened2DSound(
		"BossRushStartBass",
		SOUND_BASS,
		0.62,
		bassStartPitch,
		bassEndPitch,
		0.85,
		1.75,
		{
			distortionLevel = 0.24,
			pitchOctave = 0.65 + (clampedStage - 1) * 0.08,
			reverbWetLevel = -4,
		}
	)
	_playTweened2DSound(
		"BossRushStartRocket",
		SOUND_ROCKET,
		0.44,
		rocketStartPitch,
		rocketEndPitch,
		0.75,
		1.50,
		{
			distortionLevel = 0.16,
			reverbWetLevel = -5,
		}
	)
end

function AudioEngineController.playBossRushStageEscalation(stage: number): ()
	if _isAudioMuted() or not _running then
		return
	end

	local clampedStage = math.clamp(math.floor(stage), 1, 3)
	AudioEngineController.pulseHaptic(0.68 + (clampedStage - 1) * 0.12, 0.22)

	-- Boss Rush stage escalation: Launching rocket.wav + electronicpingshort.wav (built-in rbxasset://sounds/ only)
	local rocketStartPitch = 0.86 + (clampedStage - 1) * 0.22
	local rocketEndPitch = 1.48 + (clampedStage - 1) * 0.24
	local pingStartPitch = 1.35 + (clampedStage - 1) * 0.25
	local pingEndPitch = 2.10 + (clampedStage - 1) * 0.28

	_playTweened2DSound(
		"BossRushEscalationRocket",
		SOUND_ROCKET,
		0.46,
		rocketStartPitch,
		rocketEndPitch,
		0.62,
		1.35,
		{
			distortionLevel = 0.18,
			reverbWetLevel = -5,
		}
	)
	_playTweened2DSound(
		"BossRushEscalationPing",
		SOUND_PING,
		0.38,
		pingStartPitch,
		pingEndPitch,
		0.32,
		0.90,
		{
			reverbWetLevel = -4,
		}
	)

	task.delay(0.14, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.32, pingEndPitch + 0.25, 0.55)
	end)
end

function AudioEngineController.playBossRushVictory(): ()
	if _isAudioMuted() or not _running then
		return
	end

	AudioEngineController.pulseHaptic(0.88, 0.28)

	-- Boss Rush victory: electronicpingshort.wav + collide.wav triumphant chord (built-in rbxasset://sounds/ only)
	_playTweened2DSound("BossRushVictoryCollide", SOUND_COLLIDE, 0.48, 0.62, 0.42, 0.85, 1.85, {
		distortionLevel = 0.14,
		pitchOctave = 0.82,
		reverbWetLevel = -3,
	})
	_playTweened2DSound("BossRushVictoryChordRoot", SOUND_PING, 0.40, 1.50, 1.50, 0.0, 1.00, {
		reverbWetLevel = -3,
	})

	task.delay(0.10, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.36, 1.88, 0.75)
	end)
	task.delay(0.20, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.36, 2.25, 0.85)
		_playOneShot2DSound(SOUND_COLLIDE, 0.28, 1.25, 1.10, 0.08)
	end)
	task.delay(0.32, function()
		if _isAudioMuted() or not _running then
			return
		end
		_playOneShot2DSound(SOUND_PING, 0.32, 3.00, 0.95)
	end)
end

function AudioEngineController.playFinisherChainStep(chainCount: number): ()
	if _isAudioMuted() or not _running then
		return
	end

	local clamped = math.clamp(math.floor(chainCount), 1, 5)
	if clamped >= 5 then
		AudioEngineController.pulseHaptic(0.92, 0.26)
		local apexId = AsphaltAudioAssets.resolveSoundId("ChainApex", SOUND_PING)
		if apexId ~= SOUND_PING then
			_playTweened2DSound("FinisherChainApex", apexId, 0.68, 1.0, 1.02, 1.3, 1.85, {
				reverbWetLevel = -4,
			})
			return
		end
		_playTweened2DSound("FinisherChainApexBass", SOUND_BASS, 0.52, 0.72, 0.45, 0.65, 1.3, {
			reverbWetLevel = -4,
		})
		_playOneShot2DSound(SOUND_PING, 0.38, 2.40, 0.90)
		return
	end

	AudioEngineController.pulseHaptic(0.45 + (clamped - 1) * 0.10, 0.14)
	-- ein Teil, ein Ton: die Zwischenstufen der Kette klingen nicht mehr extra, nur die fuenfte
	if clamped < 5 then
		return
	end
	local pitch = 0.92 + (clamped - 1) * 0.08
	local hitId = AsphaltAudioAssets.resolveSoundId("ChainHit", SOUND_PING)
	if hitId ~= SOUND_PING then
		_playTweened2DSound("FinisherChainHit", hitId, 0.56, pitch, pitch * 1.04, 0.55, 0.9, {
			reverbWetLevel = -5,
		})
		return
	end
	_playOneShot2DSound(SOUND_PING, 0.30, 1.35 + (clamped - 1) * 0.22, 0.65)
end

function AudioEngineController.playWeatherSynergyCue(mode: string): ()
	if _isAudioMuted() or not _running then
		return
	end

	if mode == "IonStorm" then
		AudioEngineController.pulseHaptic(0.55, 0.18)
		local soundId = AsphaltAudioAssets.resolveSoundId("IonThunder", SOUND_COLLIDE)
		if soundId ~= SOUND_COLLIDE then
			_playTweened2DSound("WeatherIonThunder", soundId, 0.54, 1.0, 0.94, 1.4, 2.5, {
				reverbWetLevel = -5,
			})
			return
		end
		_playOneShot2DSound(SOUND_COLLIDE, 0.42, 0.48, 1.8, 0.22)
	elseif mode == "AcidRain" then
		AudioEngineController.pulseHaptic(0.32, 0.14)
		local soundId = AsphaltAudioAssets.resolveSoundId("AcidHiss", SOUND_ROCKET)
		if soundId ~= SOUND_ROCKET then
			_playTweened2DSound("WeatherAcidHiss", soundId, 0.48, 1.0, 1.04, 1.2, 2.0, {
				reverbWetLevel = -6,
			})
			return
		end
		_playOneShot2DSound(SOUND_ROCKET, 0.30, 1.35, 1.4, 0.14)
	elseif mode == "SolarEclipse" then
		AudioEngineController.pulseHaptic(0.45, 0.18)
		local soundId = AsphaltAudioAssets.resolveSoundId("SolarFlare", SOUND_ROCKET)
		if soundId ~= SOUND_ROCKET then
			_playTweened2DSound("WeatherSolarEclipse", soundId, 0.52, 0.88, 0.96, 1.5, 2.2, {
				reverbWetLevel = -4,
			})
			return
		end
		_playOneShot2DSound(SOUND_BASS, 0.36, 0.52, 1.6, 0.16)
	end
end

function AudioEngineController.setMusicVolume(mult: number): ()
	_musicMult = math.clamp(mult, 0, 1)
	if _initialized then
		_updateAdaptiveMix()
	end
end

function AudioEngineController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_running = true

	_setupAudioMix()
	_updateAdaptiveMix()

	table.insert(
		_connections,
		_localPlayer:GetAttributeChangedSignal("MuteAudio"):Connect(function()
			_syncMuteVolume()
		end)
	)

	-- O76: Sieg-Klang beim Zusammenbruch, Musik tritt solange zurueck
	table.insert(
		_connections,
		Remotes.get("TitanCollapseFinisher").OnClientEvent:Connect(function()
			AudioEngineController.duckAmbient(9)
			if not _isAudioMuted() then
				_playOneShot2DSound(
					AsphaltAudioAssets.resolveSoundId("VictorySting", SOUND_PING),
					0.6,
					1,
					10.5
				)
			end
		end)
	)

	table.insert(
		_connections,
		Remotes.get("BossTelegraphFx").OnClientEvent:Connect(function(payload: unknown)
			local windup = 1.8
			if type(payload) == "table" then
				local w = (payload :: any).windupSec
				if type(w) == "number" then
					windup = w
				end
			end
			AudioEngineController.duckAmbient(windup + 0.6)
		end)
	)

	table.insert(
		_connections,
		Remotes.get("CoreAlarmState").OnClientEvent
			:Connect(function(payload: Remotes.CoreAlarmPayload)
				_coreAlarmActive = payload.active == true
				_applyAlarmMix(_coreAlarmActive or _overloadActive)
				_updateAdaptiveMix()
			end)
	)

	table.insert(
		_connections,
		Remotes.get("OverloadPhaseState").OnClientEvent
			:Connect(function(payload: Remotes.OverloadPhasePayload)
				_overloadActive = payload.active == true
				_applyAlarmMix(_coreAlarmActive or _overloadActive)
				_updateAdaptiveMix()

				local telegraphNow = payload.geyserTelegraph == true
				if telegraphNow and not _lastGeyserTelegraph then
					_playGeyserTelegraphAudio()
				end
				_lastGeyserTelegraph = telegraphNow

				local activeNow = payload.geyserActive == true
				if activeNow and not _lastGeyserActive then
					_playGeyserEruptionAudio()
				end
				_lastGeyserActive = activeNow
			end)
	)

	table.insert(
		_connections,
		Remotes.get("TitanAnimEvent").OnClientEvent
			:Connect(function(payload: Remotes.TitanAnimEventPayload)
				if payload.animKind == "CannonDestroyed" then
					local volume = math.clamp(0.36 + (payload.intensity or 1) * 0.08, 0.3, 0.55)
					_playOneShot2DSound(SOUND_COLLIDE, volume, 0.45, 2.2, 0.22)
					AudioEngineController.pulseHaptic(0.85, 0.28)
				elseif payload.animKind == "StompImpact" then
					local volume = math.clamp(0.3 + (payload.intensity or 1) * 0.08, 0.25, 0.5)
					_playOneShot2DSound(SOUND_COLLIDE, volume, 0.45, 2.0, 0.16)
					AudioEngineController.pulseHaptic(0.72, 0.24)
				end
			end)
	)

	table.insert(
		_connections,
		Remotes.get("WorldEventPulse").OnClientEvent
			:Connect(function(payload: Remotes.WorldEventPulsePayload)
				if payload.kind == "OverloadVentBurst" or payload.kind == "CannonExplosion" then
					local maxRange = math.max(95, (payload.radius or 30) * 2.5)
					_playSpatial3DSound(
						payload.position,
						SOUND_COLLIDE,
						0.56,
						0.42,
						16,
						maxRange,
						2.5,
						{
							distortionLevel = 0.25,
							reverbWetLevel = -6,
							pitchOctave = 0.72,
						}
					)
					_pulseProximityHaptic(payload.position, maxRange, 0.78, 0.26)
				end
			end)
	)

	table.insert(
		_connections,
		Remotes.get("DamageNumber").OnClientEvent
			:Connect(function(payload: Remotes.DamageNumberPayload)
				local chain = payload.aerialChain or (if payload.isAerial == true then 1 else 0)
				if chain > 0 then
					if not _isAudioMuted() then
						local pitch = if chain >= 3 then 2.20 elseif chain == 2 then 1.95 else 1.75
						_playOneShot2DSound(SOUND_PING, 0.22, pitch, 0.65)
					end
					local hapticIntensity = if chain >= 3
						then 0.80
						elseif chain == 2 then 0.60
						else 0.45
					AudioEngineController.pulseHaptic(hapticIntensity, 0.09)
				end
				if payload.isOverdrive then
					AudioEngineController.pulseHaptic(0.55, 0.1)
				elseif payload.isCrit then
					AudioEngineController.pulseHaptic(0.35, 0.08)
				end
			end)
	)

	table.insert(
		_connections,
		Remotes.get("AerialBoostState").OnClientEvent
			:Connect(function(payload: Remotes.AerialBoostPayload)
				if payload.active == true and not _isAudioMuted() then
					_playOneShot2DSound(SOUND_ROCKET, 0.24, 1.45, 1.1)
				end
			end)
	)

	table.insert(
		_connections,
		Remotes.get("CutVfx").OnClientEvent:Connect(function(payload: Remotes.CutVfxPayload)
			if payload.detached and payload.isBreach ~= true then
				AudioEngineController.pulseHaptic(0.5, 0.14)
			end
		end)
	)

	table.insert(
		_connections,
		Remotes.get("TitanImpact").OnClientEvent
			:Connect(function(_payload: Remotes.TitanImpactPayload)
				AudioEngineController.pulseHaptic(0.9, 0.35)
			end)
	)

	table.insert(
		_connections,
		Remotes.get("TitanCollapseFinisher").OnClientEvent
			:Connect(function(payload: Remotes.TitanCollapseFinisherPayload)
				if type(payload) ~= "table" then
					return
				end
				_playTitanCollapseFinisherAudio(payload)
			end)
	)

	table.insert(
		_connections,
		Remotes.get("BossAttackTelegraph").OnClientEvent
			:Connect(function(payload: Remotes.BossAttackTelegraphPayload)
				if type(payload) ~= "table" then
					return
				end
				local kind: string = tostring(payload.kind)
				local pos = payload.targetPos or payload.origin
				if kind == "VoidPull" then
					AudioEngineController.playVoidPullTelegraph(pos)
				elseif kind == "SolarFlareSweep" then
					AudioEngineController.playSolarFlareSweepTelegraph(pos)
				end
			end)
	)

	table.insert(
		_connections,
		Workspace:GetAttributeChangedSignal("EndgameAttackCounterUntil"):Connect(function()
			local rawUntil = Workspace:GetAttribute("EndgameAttackCounterUntil")
			if type(rawUntil) ~= "number" or rawUntil <= os.clock() then
				if type(rawUntil) ~= "number" or rawUntil <= 0 then
					_lastEndgameAttackCounterUntil = 0
				end
				return
			end
			if rawUntil <= _lastEndgameAttackCounterUntil then
				return
			end
			_lastEndgameAttackCounterUntil = rawUntil
			AudioEngineController.playEndgameCounterDisrupt()
		end)
	)

	local function onBossRushAttributeChanged(): ()
		local rawState = Workspace:GetAttribute("BossRushState")
		local state = if type(rawState) == "string" then rawState else ""
		local rawStage = Workspace:GetAttribute("BossRushStage")
		local stage = if type(rawStage) == "number"
			then math.clamp(math.floor(rawStage), 1, 3)
			else 1

		if state == "Active" then
			if _lastBossRushState ~= "Active" then
				_lastBossRushState = "Active"
				_lastBossRushStage = stage
				AudioEngineController.playBossRushStart(stage)
			elseif stage > _lastBossRushStage then
				_lastBossRushStage = stage
				AudioEngineController.playBossRushStageEscalation(stage)
			end
		elseif state == "Victory" then
			if _lastBossRushState ~= "Victory" then
				_lastBossRushState = "Victory"
				AudioEngineController.playBossRushVictory()
			end
		else
			_lastBossRushState = state
			_lastBossRushStage = if type(rawStage) == "number" then math.floor(rawStage) else 0
		end
	end

	table.insert(
		_connections,
		Workspace:GetAttributeChangedSignal("BossRushState"):Connect(onBossRushAttributeChanged)
	)
	table.insert(
		_connections,
		Workspace:GetAttributeChangedSignal("BossRushStage"):Connect(onBossRushAttributeChanged)
	)

	table.insert(
		_connections,
		Workspace:GetAttributeChangedSignal("FinisherChainCount"):Connect(function()
			local rawCount = Workspace:GetAttribute("FinisherChainCount")
			local count = if type(rawCount) == "number"
				then math.clamp(math.floor(rawCount), 0, 5)
				else 0
			if count <= 0 then
				_lastFinisherChainCount = 0
				return
			end
			if count > _lastFinisherChainCount then
				_lastFinisherChainCount = count
				AudioEngineController.playFinisherChainStep(count)
			else
				_lastFinisherChainCount = count
			end
		end)
	)

	local function onWeatherSynergyModeChanged(): ()
		if not _running then
			return
		end
		local rawMode = Workspace:GetAttribute("WeatherSynergyMode")
		local mode = if type(rawMode) == "string" then rawMode else "None"
		if mode == _lastWeatherSynergyMode then
			return
		end
		_lastWeatherSynergyMode = mode
		if mode ~= "" and mode ~= "None" then
			AudioEngineController.playWeatherSynergyCue(mode)
		end
	end

	table.insert(
		_connections,
		Workspace:GetAttributeChangedSignal("WeatherSynergyMode")
			:Connect(onWeatherSynergyModeChanged)
	)

	table.insert(
		_connections,
		Players.PlayerRemoving:Connect(function(player: Player)
			if player == _localPlayer then
				_cleanup()
			end
		end)
	)

	task.spawn(function()
		while _running do
			task.wait(CROSSFADE_INTERVAL_SEC)
			if not _running then
				break
			end
			_updateAdaptiveMix()
		end
	end)
end

return AudioEngineController
