--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))

local TitanBossAttackService = {}

type AttackKind = "SeismicSlam" | "SlagMortar" | "MagnetPulse" | "LaserSweep"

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
}

local TELEGRAPH_DURATION = 1.8
local PIT_CHECK_RADIUS = 95
local _initialized = false

local function _fireAnimEvent(animKind: string, duration: number, intensity: number, side: string?): ()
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

local function _executeAttack(kind: AttackKind, pitPlayers: { PitPlayer }, aliveCannons: number): ()
	local origin = TitanConfig.PIT_CENTER + Vector3.new(0, 1.5, 0)
	local targetPos = TitanConfig.PIT_CENTER
	local radius = 42
	local mortarDamage = 26
	local accentColor = Color3.fromRGB(255, 130, 50)
	local warningText = "⚠️ TITAN: Seismischer Schlag! Springen!"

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
			warningText = "🔥 TITAN: Geschwächter Mörser (1 Kanone)!"
		else
			radius = 14
			mortarDamage = 26
			warningText = "🔥 TITAN: Schlacke-Mörser im Anflug!"
		end
	elseif kind == "MagnetPulse" then
		radius = 48
		accentColor = Color3.fromRGB(95, 200, 255)
		warningText = "🧲 TITAN: Magnet-Impuls!"
	elseif kind == "LaserSweep" then
		radius = 52
		accentColor = Color3.fromRGB(255, 55, 85)
		warningText = "⚡ TITAN: Laser-Feger! Springen oder Deckung!"
	end

	Remotes.get("BossAttackTelegraph"):FireAllClients({
		kind = kind,
		origin = origin,
		targetPos = targetPos,
		radius = radius,
		duration = TELEGRAPH_DURATION,
		accentColor = accentColor,
	})
	Remotes.get("ActionFeed"):FireAllClients({
		text = warningText,
		color = accentColor,
	})

	if kind == "SeismicSlam" then
		_fireAnimEvent("StompWindup", TELEGRAPH_DURATION, 1.0, nil)
	elseif kind == "SlagMortar" then
		_fireAnimEvent("MortarCharge", TELEGRAPH_DURATION, if aliveCannons == 1 then 0.6 else 1.0, nil)
	elseif kind == "MagnetPulse" then
		_fireAnimEvent("MagnetPulse", TELEGRAPH_DURATION, 0.9, nil)
	elseif kind == "LaserSweep" then
		_fireAnimEvent("LaserSweep", TELEGRAPH_DURATION, 1.0, nil)
	end

	task.wait(TELEGRAPH_DURATION)

	if not Workspace:FindFirstChild("ActiveTitan") then
		return
	end

	if kind == "SeismicSlam" then
		_fireAnimEvent("StompImpact", 0.6, 1.0, nil)
	elseif kind == "SlagMortar" then
		_fireAnimEvent("MortarFire", 0.45, if aliveCannons == 1 then 0.6 else 1.0, nil)
	end

	local targets = _getAlivePlayersNear(targetPos, radius)
	local pulseDirSign = if math.random() < 0.5 then 1 else -1

	for _, entry in ipairs(targets) do
		local hrp = entry.hrp
		local humanoid = entry.humanoid

		if kind == "SeismicSlam" then
			if hrp.Position.Y <= 6.5 then
				humanoid:TakeDamage(22)
				hrp.AssemblyLinearVelocity = Vector3.new(
					hrp.AssemblyLinearVelocity.X,
					32,
					hrp.AssemblyLinearVelocity.Z
				)
			end
		elseif kind == "SlagMortar" then
			humanoid:TakeDamage(mortarDamage)
			local pushDir = _flatDirection(targetPos, hrp.Position)
			hrp.AssemblyLinearVelocity = pushDir * 36 + Vector3.new(0, 22, 0)
		elseif kind == "MagnetPulse" then
			humanoid:TakeDamage(12)
			local dir = _flatDirection(TitanConfig.PIT_CENTER, hrp.Position) * pulseDirSign
			hrp.AssemblyLinearVelocity = dir * 42 + Vector3.new(0, 18, 0)
		elseif kind == "LaserSweep" then
			if hrp.Position.Y <= 7.0 then
				humanoid:TakeDamage(24)
				local pushDir = _flatDirection(TitanConfig.PIT_CENTER, hrp.Position)
				hrp.AssemblyLinearVelocity = pushDir * 36 + Vector3.new(0, 18, 0)
			end
		end
	end
end

function TitanBossAttackService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	task.spawn(function()
		while true do
			local delaySeconds = 11 + math.random() * 3
			task.wait(delaySeconds)

			if not Workspace:FindFirstChild("ActiveTitan") then
				continue
			end

			local pitPlayers = _getAlivePlayersNear(TitanConfig.PIT_CENTER, PIT_CHECK_RADIUS)
			if #pitPlayers == 0 then
				continue
			end

			local aliveCannons = TitanSpawnerService.getAliveCannonCount()
			local candidates: { AttackKind } = {}
			for _, attackKind in ipairs(ATTACK_KINDS) do
				if attackKind == "SlagMortar" and aliveCannons == 0 then
					continue
				end
				table.insert(candidates, attackKind)
			end

			local kind = candidates[math.random(1, #candidates)]
			_executeAttack(kind, pitPlayers, aliveCannons)
		end
	end)
end

return TitanBossAttackService
