--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BossPhaseConfig = require(Shared:WaitForChild("config"):WaitForChild("BossPhaseConfig"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local TitanBossAttackService = {}

type EndgameAttackKind = "VoidPull" | "SolarFlareSweep"
type TelegraphedBossAttackKind = Remotes.BossTelegraphFxKind
type AttackKind =
	"SeismicSlam"
	| "SlagMortar"
	| "MagnetPulse"
	| "LaserSweep"
	| EndgameAttackKind
	| TelegraphedBossAttackKind

type PitPlayer = {
	player: Player,
	hrp: BasePart,
	humanoid: Humanoid,
}

local ATTACK_KINDS: { AttackKind } = {
	"SeismicSlam",
	"SlagMortar",
	"MagnetPulse",
	"LaserSweep",
	"MoltenSlagSlam",
	"OrbitalArcBarrage",
}

local TELEGRAPH_DURATION = 1.8
local JUMP_GRACE_BEFORE = 0.4
local JUMP_GRACE_AFTER = 0.3
local ENDGAME_TELEGRAPH_DURATION = 2.6
local ENDGAME_COUNTER_BUFF_DURATION = 8.0
-- nur die Sandarena (Radius 44): Verkauf und Stationen bleiben sicher
local PIT_CHECK_RADIUS = 55
local _initialized = false
local _activeEndgameAttack: EndgameAttackKind? = nil
local _activeEndgameToken = 0
local _endgameDisrupted = false
local _endgameCounterToken = 0
local _bossCounterWindowToken = 0

local _currentPhaseIndex = 1

-- O76: die ersten Titanen schlagen sanfter und seltener zu
local function _beginnerEase(): number
	if not FeatureFlags.NEW_ISLAND then
		return 1
	end
	local tierAttr = Workspace:GetAttribute("TitanEndgameTier")
	local tier = if type(tierAttr) == "number" then tierAttr else 1
	return if tier <= 1 then 0.5 elseif tier == 2 then 0.75 else 1
end

local function _readTitanHpRatio(): number
	local ratioAttr = Workspace:GetAttribute("TitanHpRatio")
	if type(ratioAttr) == "number" then
		return math.clamp(ratioAttr, 0, 1)
	end
	local titan = Workspace:FindFirstChild("ActiveTitan")
	if titan then
		local integrity = titan:GetAttribute("IntegrityPercent")
		if type(integrity) == "number" then
			return math.clamp(integrity / 100, 0, 1)
		end
	end
	return 1.0
end

local function _announcePhase(spec: BossPhaseConfig.BossPhaseSpec): ()
	Remotes.get("ActionFeed"):FireAllClients({
		text = "⚡ " .. spec.label .. "!",
		color = spec.accentColor,
	})
end

-- Aktualisiert Workspace-Attribute und feuert bei Phasenwechsel (aufwaerts) ein ActionFeed-Event.
local function _refreshPhase(hpRatio: number): BossPhaseConfig.BossPhaseSpec
	local spec = BossPhaseConfig.resolvePhase(hpRatio)
	if spec.index > _currentPhaseIndex and _currentPhaseIndex >= 1 and spec.index >= 2 then
		_announcePhase(spec)
	end
	_currentPhaseIndex = spec.index
	Workspace:SetAttribute("BossPhaseIndex", spec.index)
	Workspace:SetAttribute("BossPhaseLabel", spec.label)
	return spec
end

function TitanBossAttackService.getCurrentPhaseIndex(): number
	return _currentPhaseIndex
end

function TitanBossAttackService.simulatePhaseTransitionForTest(): boolean
	local prevIndex = Workspace:GetAttribute("BossPhaseIndex")
	local prevLabel = Workspace:GetAttribute("BossPhaseLabel")
	local prevLocal = _currentPhaseIndex

	_currentPhaseIndex = 1
	local s1 = _refreshPhase(0.9)
	local s2 = _refreshPhase(0.5)
	local mid = _currentPhaseIndex
	local s3 = _refreshPhase(0.1)
	local last = Workspace:GetAttribute("BossPhaseIndex")

	_currentPhaseIndex = prevLocal
	Workspace:SetAttribute("BossPhaseIndex", prevIndex)
	Workspace:SetAttribute("BossPhaseLabel", prevLabel)

	assert(s1.index == 1 and s2.index == 2 and s3.index == 3, "Phase resolve 1->2->3 failed")
	assert(mid == 2 and last == 3, "Phase attributes not updated during transition")
	return true
end

local function _openBossCounterWindow(durationSec: number): ()
	local untilTime = os.clock() + durationSec
	Workspace:SetAttribute("BossCounterWindowUntil", untilTime)
	_bossCounterWindowToken += 1
	local token = _bossCounterWindowToken
	task.delay(durationSec, function()
		if _bossCounterWindowToken == token then
			Workspace:SetAttribute("BossCounterWindowUntil", 0)
		end
	end)
end

local function _buildBarrageZones(
	origin: Vector3,
	pitPlayers: { PitPlayer },
	zoneCount: number
): { Vector3 }
	local zones: { Vector3 } = {}
	for i = 1, zoneCount do
		local basePos: Vector3
		if #pitPlayers > 0 then
			local targetPlayer = pitPlayers[((i - 1) % #pitPlayers) + 1]
			basePos = targetPlayer.hrp.Position
		else
			local angle = (i - 1) * ((math.pi * 2) / math.max(1, zoneCount))
			basePos = origin + Vector3.new(math.cos(angle) * 18, 0, math.sin(angle) * 18)
		end
		table.insert(
			zones,
			Vector3.new(
				basePos.X + math.random(-5, 5),
				TitanConfig.PIT_CENTER.Y,
				basePos.Z + math.random(-5, 5)
			)
		)
	end
	return zones
end

local function _fireAnimEvent(
	animKind: string,
	duration: number,
	intensity: number,
	side: string?
): ()
	local payload: Remotes.TitanAnimEventPayload = {
		animKind = animKind,
		duration = duration,
		intensity = intensity,
		side = side,
	}
	Remotes.get("TitanAnimEvent"):FireAllClients(payload)
end

local function _getAlivePlayersNear(center: Vector3, maxDist: number): { PitPlayer }
	local out: { PitPlayer } = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if not character then
			continue
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if hrp and hrp:IsA("BasePart") and humanoid and humanoid.Health > 0 then
			if (hrp.Position - center).Magnitude <= maxDist then
				table.insert(out, {
					player = player,
					hrp = hrp,
					humanoid = humanoid,
				})
			end
		end
	end
	return out
end

local function _flatDirection(fromPos: Vector3, toPos: Vector3): Vector3
	local delta = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
	if delta.Magnitude > 0.05 then
		return delta.Unit
	end
	return Vector3.new(1, 0, 0)
end

-- so hoch muss man beim Einschlag sein, um dem Angriff zu entgehen
local DODGE_HEIGHT: { [string]: number } = { SeismicSlam = 6.5, LaserSweep = 7 }
local DODGE_REWARD = 15

-- Wer rechtzeitig springt, bekommt sofort eine kleine Belohnung
local function _rewardDodge(
	kind: string,
	targets: { PitPlayer },
	origin: Vector3,
	peaks: { [BasePart]: number }
): ()
	local height = DODGE_HEIGHT[kind]
	if kind == "MoltenSlagSlam" then
		height = origin.Y + 6
	end
	if not height then
		return
	end
	for _, entry in targets do
		-- nur die Hoehe zaehlt: den Bodenkontakt meldet der Client dem Server nicht zuverlaessig
		if (peaks[entry.hrp] or entry.hrp.Position.Y) > height then
			PlayerDataService.addCash(entry.player, DODGE_REWARD)
			PlayerDataService.sync(entry.player)
			Remotes.get("ActionFeed"):FireClient(entry.player, {
				text = string.format("★ Ausgewichen! +$%d", DODGE_REWARD),
				color = Color3.fromRGB(110, 255, 145),
			})
		end
	end
end

local function _executeAttack(kind: AttackKind, pitPlayers: { PitPlayer }, aliveCannons: number): ()
	local origin = TitanConfig.PIT_CENTER + Vector3.new(0, 1.5, 0)
	local targetPos = TitanConfig.PIT_CENTER
	local radius = 42
	local mortarDamage = 26
	local telegraphDuration = TELEGRAPH_DURATION
	local accentColor = Color3.fromRGB(255, 130, 50)
	local warningText = "⚡ TITAN: Seismischer Schlag! Springen!"
	local isEndgameAttack = kind == "VoidPull" or kind == "SolarFlareSweep"
	local endgameToken = 0

	if kind == "SlagMortar" then
		local cannonPositions = TitanSpawnerService.getCannonPositions()
		if #cannonPositions > 0 then
			origin = cannonPositions[math.random(1, #cannonPositions)]
		else
			origin = TitanConfig.PIT_CENTER + Vector3.new(0, 14, 0)
		end

		local chosen = pitPlayers[math.random(1, #pitPlayers)]
		targetPos = Vector3.new(
			chosen.hrp.Position.X + math.random(-3, 3),
			TitanConfig.PIT_CENTER.Y,
			chosen.hrp.Position.Z + math.random(-3, 3)
		)
		accentColor = Color3.fromRGB(255, 85, 45)
		if aliveCannons == 1 then
			radius = 9
			mortarDamage = 13
			warningText = "⚡ TITAN: Geschwächter Mörser (1 Kanone)!"
		else
			radius = 14
			mortarDamage = 26
			warningText = "⚡ TITAN: Schlacke-Mörser im Anflug!"
		end
	elseif kind == "MagnetPulse" then
		radius = 48
		accentColor = Color3.fromRGB(95, 200, 255)
		warningText = "◆ TITAN: Magnet-Impuls!"
	elseif kind == "LaserSweep" then
		radius = 52
		accentColor = Color3.fromRGB(255, 55, 85)
		warningText = "⚡ TITAN: Laser-Feger! Springen oder Deckung!"
	elseif kind == "VoidPull" then
		radius = 58
		telegraphDuration = ENDGAME_TELEGRAPH_DURATION
		accentColor = Color3.fromRGB(195, 75, 255)
		warningText = "⚡ MK4 VOID-SOG! Springen, Catwalk oder COUNTER-NODE!"
		_activeEndgameToken += 1
		endgameToken = _activeEndgameToken
		_activeEndgameAttack = "VoidPull"
		_endgameDisrupted = false
		Workspace:SetAttribute("EndgameAttackKind", "VoidPull")
		Workspace:SetAttribute("EndgameAttackUntil", os.clock() + telegraphDuration)
		WorldBuilderService.setEndgameCounterNodeState("VoidPull")
	elseif kind == "SolarFlareSweep" then
		radius = 62
		telegraphDuration = ENDGAME_TELEGRAPH_DURATION
		accentColor = Color3.fromRGB(255, 206, 78)
		warningText = "★ MK5 SOLAR-FLARE! Hoch in die Luft oder COUNTER-NODE!"
		_activeEndgameToken += 1
		endgameToken = _activeEndgameToken
		_activeEndgameAttack = "SolarFlareSweep"
		_endgameDisrupted = false
		Workspace:SetAttribute("EndgameAttackKind", "SolarFlareSweep")
		Workspace:SetAttribute("EndgameAttackUntil", os.clock() + telegraphDuration)
		WorldBuilderService.setEndgameCounterNodeState("SolarFlareSweep")
	elseif kind == "MoltenSlagSlam" then
		radius = 24
		telegraphDuration = 1.8
		accentColor = Color3.fromRGB(255, 110, 35)
		warningText = "⚡ TITAN: MOLTEN SLAG SLAM! Springen/Dashen!"
		Workspace:SetAttribute("LastBossTelegraphKind", "MoltenSlagSlam")
		Remotes.get("BossTelegraphFx"):FireAllClients({
			kind = "MoltenSlagSlam",
			origin = origin,
			radius = radius,
			windupSec = telegraphDuration,
			accentColor = accentColor,
			isCounterWindow = false,
		})
	elseif kind == "OrbitalArcBarrage" then
		radius = 11
		telegraphDuration = 1.8
		accentColor = Color3.fromRGB(0, 225, 255)
		warningText = "⚡ TITAN: ORBITAL ARC BARRAGE! Aus den Zonen!"
		Workspace:SetAttribute("LastBossTelegraphKind", "OrbitalArcBarrage")
	elseif kind == "AbyssalCorePulse" then
		radius = 32
		telegraphDuration = 2.0
		accentColor = Color3.fromRGB(185, 65, 255)
		warningText = "◆ TITAN: ABYSSAL CORE PULSE! Danach 4s COUNTER-FENSTER!"
		Workspace:SetAttribute("LastBossTelegraphKind", "AbyssalCorePulse")
		Remotes.get("BossTelegraphFx"):FireAllClients({
			kind = "AbyssalCorePulse",
			origin = origin,
			radius = radius,
			windupSec = telegraphDuration,
			accentColor = accentColor,
			isCounterWindow = true,
		})
	end

	local barrageZones: { Vector3 }? = nil
	if kind == "OrbitalArcBarrage" then
		local zones = _buildBarrageZones(origin, pitPlayers, math.random(3, 4))
		barrageZones = zones
		Remotes.get("BossTelegraphFx"):FireAllClients({
			kind = "OrbitalArcBarrage",
			origin = origin,
			zones = zones,
			radius = radius,
			windupSec = telegraphDuration,
			accentColor = accentColor,
			isCounterWindow = false,
		})
	end

	if kind ~= "MoltenSlagSlam" and kind ~= "OrbitalArcBarrage" and kind ~= "AbyssalCorePulse" then
		Remotes.get("BossAttackTelegraph"):FireAllClients({
			kind = kind :: "LaserSweep" | "SeismicSlam" | "SlagMortar" | "MagnetPulse",
			origin = origin,
			targetPos = targetPos,
			radius = radius,
			duration = telegraphDuration,
			accentColor = accentColor,
		})
	end
	Remotes.get("ActionFeed"):FireAllClients({
		text = warningText,
		color = accentColor,
	})

	if kind == "SeismicSlam" then
		_fireAnimEvent("StompWindup", telegraphDuration, 1.0, nil)
	elseif kind == "SlagMortar" then
		_fireAnimEvent(
			"MortarCharge",
			telegraphDuration,
			if aliveCannons == 1 then 0.6 else 1.0,
			nil
		)
	elseif kind == "MagnetPulse" then
		_fireAnimEvent("MagnetPulse", telegraphDuration, 0.9, nil)
	elseif kind == "LaserSweep" then
		_fireAnimEvent("LaserSweep", telegraphDuration, 1.0, nil)
	elseif kind == "VoidPull" then
		_fireAnimEvent("MagnetPulse", telegraphDuration, 1.2, nil)
	elseif kind == "SolarFlareSweep" then
		_fireAnimEvent("LaserSweep", telegraphDuration, 1.25, nil)
	elseif kind == "MoltenSlagSlam" then
		_fireAnimEvent("StompWindup", telegraphDuration, 1.15, nil)
	elseif kind == "OrbitalArcBarrage" then
		_fireAnimEvent("MortarCharge", telegraphDuration, 1.0, nil)
	elseif kind == "AbyssalCorePulse" then
		_fireAnimEvent("MagnetPulse", telegraphDuration, 1.3, nil)
	end

	-- hoechster Punkt kurz vor und nach dem Einschlag: der Server sieht Spruenge etwas verspaetet
	local peaks: { [BasePart]: number } = {}
	if isEndgameAttack then
		task.wait(telegraphDuration)
	else
		task.wait(telegraphDuration - JUMP_GRACE_BEFORE)
		local untilTime = os.clock() + JUMP_GRACE_BEFORE + JUMP_GRACE_AFTER
		while os.clock() < untilTime do
			for _, entry in _getAlivePlayersNear(TitanConfig.PIT_CENTER, 80) do
				peaks[entry.hrp] = math.max(peaks[entry.hrp] or 0, entry.hrp.Position.Y)
			end
			task.wait()
		end
	end

	if isEndgameAttack then
		if _activeEndgameToken ~= endgameToken or _endgameDisrupted then
			return
		end
		_activeEndgameAttack = nil
		Workspace:SetAttribute("EndgameAttackKind", "")
		Workspace:SetAttribute("EndgameAttackUntil", 0)
		local counterUntilAttr = Workspace:GetAttribute("EndgameAttackCounterUntil")
		if type(counterUntilAttr) ~= "number" or counterUntilAttr <= os.clock() then
			WorldBuilderService.setEndgameCounterNodeState("Idle")
		end
	end

	if not Workspace:FindFirstChild("ActiveTitan") then
		return
	end

	if kind == "SeismicSlam" or kind == "MoltenSlagSlam" then
		_fireAnimEvent("StompImpact", 0.6, 1.0, nil)
	elseif kind == "SlagMortar" or kind == "OrbitalArcBarrage" then
		_fireAnimEvent("MortarFire", 0.45, if aliveCannons == 1 then 0.6 else 1.0, nil)
	end

	if kind == "AbyssalCorePulse" then
		_openBossCounterWindow(4.0)
		Remotes.get("ActionFeed"):FireAllClients({
			text = "⚡ CRITICAL BREACH! 4.0s COUNTER-FENSTER (×2.5 SCHADEN)!",
			color = Color3.fromRGB(0, 245, 255),
		})
	end

	if kind == "OrbitalArcBarrage" and barrageZones then
		local zoneTargets = _getAlivePlayersNear(TitanConfig.PIT_CENTER, PIT_CHECK_RADIUS)
		for _, entry in ipairs(zoneTargets) do
			local hrp = entry.hrp
			local hitZonePos: Vector3? = nil
			for _, zPos in ipairs(barrageZones) do
				local flatDist =
					Vector3.new(hrp.Position.X - zPos.X, 0, hrp.Position.Z - zPos.Z).Magnitude
				if flatDist <= radius then
					hitZonePos = zPos
					break
				end
			end
			if hitZonePos then
				entry.humanoid:TakeDamage(24 * _beginnerEase())
				local pushDir = _flatDirection(hitZonePos, hrp.Position)
				hrp.AssemblyLinearVelocity = pushDir * 34 + Vector3.new(0, 22, 0)
			end
		end
		return
	end

	local targets = _getAlivePlayersNear(targetPos, radius)
	_rewardDodge(kind, targets, origin, peaks)
	local pulseDirSign = if math.random() < 0.5 then 1 else -1

	for _, entry in ipairs(targets) do
		local hrp = entry.hrp
		local humanoid = entry.humanoid

		if kind == "SeismicSlam" then
			if (peaks[hrp] or hrp.Position.Y) <= 6.5 then
				humanoid:TakeDamage(22 * _beginnerEase())
				hrp.AssemblyLinearVelocity =
					Vector3.new(hrp.AssemblyLinearVelocity.X, 32, hrp.AssemblyLinearVelocity.Z)
			end
		elseif kind == "SlagMortar" then
			humanoid:TakeDamage(mortarDamage * _beginnerEase())
			local pushDir = _flatDirection(targetPos, hrp.Position)
			hrp.AssemblyLinearVelocity = pushDir * 36 + Vector3.new(0, 22, 0)
		elseif kind == "MagnetPulse" then
			humanoid:TakeDamage(12 * _beginnerEase())
			local dir = _flatDirection(TitanConfig.PIT_CENTER, hrp.Position) * pulseDirSign
			hrp.AssemblyLinearVelocity = dir * 42 + Vector3.new(0, 18, 0)
		elseif kind == "LaserSweep" then
			if (peaks[hrp] or hrp.Position.Y) <= 7.0 then
				humanoid:TakeDamage(24 * _beginnerEase())
				local pushDir = _flatDirection(TitanConfig.PIT_CENTER, hrp.Position)
				hrp.AssemblyLinearVelocity = pushDir * 36 + Vector3.new(0, 18, 0)
			end
		elseif kind == "VoidPull" then
			if hrp.Position.Y <= 7.0 then
				humanoid:TakeDamage(24 * _beginnerEase())
				local pullDir = _flatDirection(hrp.Position, TitanConfig.PIT_CENTER)
				hrp.AssemblyLinearVelocity = pullDir * 44 + Vector3.new(0, 14, 0)
			end
		elseif kind == "SolarFlareSweep" then
			if hrp.Position.Y <= 7.5 then
				humanoid:TakeDamage(28 * _beginnerEase())
				local sweepDir = _flatDirection(TitanConfig.PIT_CENTER, hrp.Position)
				hrp.AssemblyLinearVelocity = sweepDir * 40 + Vector3.new(0, 20, 0)
			end
		elseif kind == "MoltenSlagSlam" then
			if (peaks[hrp] or hrp.Position.Y) < origin.Y + 6 then
				humanoid:TakeDamage(28 * _beginnerEase())
				local slamDir = _flatDirection(origin, hrp.Position)
				hrp.AssemblyLinearVelocity = slamDir * 38 + Vector3.new(0, 28, 0)
			end
		elseif kind == "AbyssalCorePulse" then
			humanoid:TakeDamage(30 * _beginnerEase())
			local pulseDir = _flatDirection(origin, hrp.Position)
			hrp.AssemblyLinearVelocity = pulseDir * 44 + Vector3.new(0, 20, 0)
		end
	end
end

function TitanBossAttackService.triggerAttackForTest(kind: TelegraphedBossAttackKind): ()
	local origin = TitanConfig.PIT_CENTER + Vector3.new(0, 1.5, 0)
	Workspace:SetAttribute("LastBossTelegraphKind", kind)

	if kind == "MoltenSlagSlam" then
		Remotes.get("BossTelegraphFx"):FireAllClients({
			kind = "MoltenSlagSlam",
			origin = origin,
			radius = 24,
			windupSec = 1.8,
			accentColor = Color3.fromRGB(255, 110, 35),
			isCounterWindow = false,
		})
	elseif kind == "OrbitalArcBarrage" then
		local pitPlayers = _getAlivePlayersNear(TitanConfig.PIT_CENTER, PIT_CHECK_RADIUS)
		local zones = _buildBarrageZones(origin, pitPlayers, 3)
		Remotes.get("BossTelegraphFx"):FireAllClients({
			kind = "OrbitalArcBarrage",
			origin = origin,
			zones = zones,
			radius = 11,
			windupSec = 1.8,
			accentColor = Color3.fromRGB(0, 225, 255),
			isCounterWindow = false,
		})
	elseif kind == "AbyssalCorePulse" then
		_openBossCounterWindow(4.0)
		Remotes.get("BossTelegraphFx"):FireAllClients({
			kind = "AbyssalCorePulse",
			origin = origin,
			radius = 32,
			windupSec = 2.0,
			accentColor = Color3.fromRGB(185, 65, 255),
			isCounterWindow = true,
		})
	end
end

function TitanBossAttackService.triggerEndgameAttackForTest(kind: EndgameAttackKind): ()
	_activeEndgameToken += 1
	_activeEndgameAttack = kind
	_endgameDisrupted = false
	Workspace:SetAttribute("EndgameAttackKind", kind)
	Workspace:SetAttribute("EndgameAttackUntil", os.clock() + ENDGAME_TELEGRAPH_DURATION)
	WorldBuilderService.setEndgameCounterNodeState(kind)
end

function TitanBossAttackService.triggerCounterDisrupt(_player: Player?): boolean
	local kindAttr = Workspace:GetAttribute("EndgameAttackKind")
	local hasActiveEndgame = _activeEndgameAttack ~= nil
		or kindAttr == "VoidPull"
		or kindAttr == "SolarFlareSweep"
	if not hasActiveEndgame then
		return false
	end

	_activeEndgameToken += 1
	_activeEndgameAttack = nil
	_endgameDisrupted = true
	Workspace:SetAttribute("EndgameAttackKind", "")
	Workspace:SetAttribute("EndgameAttackUntil", 0)

	local counterUntil = os.clock() + ENDGAME_COUNTER_BUFF_DURATION
	Workspace:SetAttribute("EndgameAttackCounterUntil", counterUntil)
	WorldBuilderService.setEndgameCounterNodeState("Countered")

	Remotes.get("ActionFeed"):FireAllClients({
		text = "⚡ COUNTER-STRIKE! +25% TITAN-SCHADEN (8s)",
		color = Color3.fromRGB(0, 235, 255),
	})

	_endgameCounterToken += 1
	local counterToken = _endgameCounterToken
	task.delay(ENDGAME_COUNTER_BUFF_DURATION, function()
		if _endgameCounterToken == counterToken then
			Workspace:SetAttribute("EndgameAttackCounterUntil", 0)
			if _activeEndgameAttack == nil then
				WorldBuilderService.setEndgameCounterNodeState("Idle")
			end
		end
	end)

	return true
end

function TitanBossAttackService.resetEndgameAttackState(): ()
	_activeEndgameToken += 1
	_endgameCounterToken += 1
	_bossCounterWindowToken += 1
	_activeEndgameAttack = nil
	_endgameDisrupted = false
	Workspace:SetAttribute("EndgameAttackKind", "")
	Workspace:SetAttribute("EndgameAttackUntil", 0)
	Workspace:SetAttribute("EndgameAttackCounterUntil", 0)
	Workspace:SetAttribute("BossCounterWindowUntil", 0)
	Workspace:SetAttribute("LastBossTelegraphKind", "")
	WorldBuilderService.setEndgameCounterNodeState("Idle")
end

function TitanBossAttackService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_currentPhaseIndex = 1
	Workspace:SetAttribute("BossPhaseIndex", 1)
	Workspace:SetAttribute("BossPhaseLabel", BossPhaseConfig.getPhaseSpec(1).label)

	Workspace:SetAttribute("EndgameAttackKind", "")
	Workspace:SetAttribute("EndgameAttackUntil", 0)
	Workspace:SetAttribute("EndgameAttackCounterUntil", 0)
	Workspace:SetAttribute("BossCounterWindowUntil", 0)
	Workspace:SetAttribute("LastBossTelegraphKind", "")
	WorldBuilderService.setEndgameCounterCallback(function(player: Player, _nodeIndex: number)
		TitanBossAttackService.triggerCounterDisrupt(player)
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("TitanBossAttackService", function()
				local phaseBefore = BossPhaseConfig.resolvePhase(_readTitanHpRatio())
				local delaySeconds = (11 + math.random() * 3)
					* phaseBefore.attackCooldownMult
					/ _beginnerEase()
				task.wait(delaySeconds)

				local activeTitan = Workspace:FindFirstChild("ActiveTitan")
				if not activeTitan then
					_currentPhaseIndex = 1
					Workspace:SetAttribute("BossPhaseIndex", 1)
					Workspace:SetAttribute("BossPhaseLabel", BossPhaseConfig.getPhaseSpec(1).label)
					return
				end
				_refreshPhase(_readTitanHpRatio())

				local pitPlayers = _getAlivePlayersNear(TitanConfig.PIT_CENTER, PIT_CHECK_RADIUS)
				if #pitPlayers == 0 then
					return
				end

				local aliveCannons = TitanSpawnerService.getAliveCannonCount()
				local candidates: { AttackKind } = {}
				for _, attackKind in ipairs(ATTACK_KINDS) do
					if attackKind == "SlagMortar" and aliveCannons == 0 then
						continue
					end
					table.insert(candidates, attackKind)
				end

				local integrityAttr = activeTitan:GetAttribute("IntegrityPercent")
				if type(integrityAttr) == "number" and integrityAttr < 40 then
					table.insert(candidates, "AbyssalCorePulse")
					table.insert(candidates, "AbyssalCorePulse")
				end

				local tierAttr = Workspace:GetAttribute("TitanEndgameTier")
				local endgameTier = if type(tierAttr) == "number" then tierAttr else 1
				if endgameTier == 4 then
					table.insert(candidates, "VoidPull")
					table.insert(candidates, "VoidPull")
					table.insert(candidates, "VoidPull")
				elseif endgameTier == 5 then
					table.insert(candidates, "SolarFlareSweep")
					table.insert(candidates, "SolarFlareSweep")
					table.insert(candidates, "SolarFlareSweep")
				end

				local kind = candidates[math.random(1, #candidates)]
				_executeAttack(kind, pitPlayers, aliveCannons)
			end)
		end
	end)
end

return TitanBossAttackService
