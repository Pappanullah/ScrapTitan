--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

local _lastAutoHaulToastAt: { [Player]: number } = {}

local SCAN_INTERVAL = 1.5
local BASE_SCAN_RADIUS = 16
local PICKUP_PULL_THRESHOLD = 13.5
local DOCK_REST_RADIUS = 14
local SHOULDER_OFFSET = Vector3.new(2.2, 2.8, 1.5)
local FALLBACK_LANDING_PAD_POS = Vector3.new(136, 19.4, 0)
local SUPPORT_LASER_COOLDOWN = 1.2

type TierVisualSpec = {
	color: Color3,
	size: Vector3,
	lightRange: number,
	lightBrightness: number,
	magnetMult: number,
	hasSupportLaser: boolean,
	hasGoldAura: boolean,
}

local TIER_VISUALS: { [number]: TierVisualSpec } = {
	[1] = {
		color = Color3.fromRGB(0, 240, 255),
		size = Vector3.new(1.1, 1.1, 1.1),
		lightRange = 8,
		lightBrightness = 1.1,
		magnetMult = 1.10,
		hasSupportLaser = false,
		hasGoldAura = false,
	},
	[2] = {
		color = Color3.fromRGB(255, 175, 55),
		size = Vector3.new(1.3, 1.3, 1.3),
		lightRange = 10,
		lightBrightness = 1.4,
		magnetMult = 1.10,
		hasSupportLaser = true,
		hasGoldAura = false,
	},
	[3] = {
		color = Color3.fromRGB(220, 80, 255),
		size = Vector3.new(1.5, 1.5, 1.5),
		lightRange = 12,
		lightBrightness = 1.8,
		magnetMult = 1.15,
		hasSupportLaser = true,
		hasGoldAura = false,
	},
	[4] = {
		color = Color3.fromRGB(255, 215, 70),
		size = Vector3.new(1.75, 1.75, 1.75),
		lightRange = 15,
		lightBrightness = 2.4,
		magnetMult = 1.25,
		hasSupportLaser = true,
		hasGoldAura = true,
	},
}

local CompanionDroneService = {}

local _initialized = false
local _drones: { [Player]: Part } = {}
local _diedConns: { [Player]: RBXScriptConnection } = {}
local _tierConns: { [Player]: RBXScriptConnection } = {}
local _removingConn: RBXScriptConnection? = nil
local _addedConn: RBXScriptConnection? = nil
local _cutConn: RBXScriptConnection? = nil
local _heartbeatConn: RBXScriptConnection? = nil
local _landingPadPositions: { Vector3 } = {}
local _lastCutAt: { [Player]: number } = {}
local _lastCutPos: { [Player]: Vector3 } = {}
local _lastLaserTickAt: { [Player]: number } = {}

local function _getFusionTier(player: Player): number
	local attr = player:GetAttribute("DroneFusionTier")
	if typeof(attr) == "number" and attr >= 1 then
		return math.clamp(math.floor(attr), 1, 4)
	end
	return 0
end

local function _getTierVisualSpec(tier: number): TierVisualSpec
	local clamped = math.clamp(tier, 1, 4)
	return TIER_VISUALS[clamped]
end

local function _getLandingPadPositions(): { Vector3 }
	if #_landingPadPositions == 0 then
		local ok, positions = pcall(WorldBuilderService.getDroneLandingPadPositions)
		if ok and type(positions) == "table" and #positions > 0 then
			_landingPadPositions = positions :: { Vector3 }
		else
			_landingPadPositions = { FALLBACK_LANDING_PAD_POS }
		end
	end
	return _landingPadPositions
end

local function _findNearestLandingPad(position: Vector3): (Vector3, number)
	local pads = _getLandingPadPositions()
	local bestPos = pads[1] or FALLBACK_LANDING_PAD_POS
	local bestDist = (bestPos - position).Magnitude
	for i = 2, #pads do
		local dist = (pads[i] - position).Magnitude
		if dist < bestDist then
			bestDist = dist
			bestPos = pads[i]
		end
	end
	return bestPos, bestDist
end

local function _getDronesFolder(): Folder
	local existing = Workspace:FindFirstChild("CompanionDrones")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "CompanionDrones"
	folder.Parent = Workspace
	return folder
end

local function _destroyDrone(player: Player): ()
	if player.Parent then
		player:SetAttribute("CompanionDroneActive", nil)
	end
	local diedConn = _diedConns[player]
	if diedConn then
		diedConn:Disconnect()
		_diedConns[player] = nil
	end

	local drone = _drones[player]
	if drone then
		_drones[player] = nil
		if drone.Parent then
			drone:Destroy()
		end
	end
end

local function _isEligible(player: Player): boolean
	return _getFusionTier(player) >= 1
		or PlayerDataService.getRebirths(player) >= 1
		or PlayerDataService.ownsGadget(player, "MagnetDrone")
end

local function _getAliveCharacterParts(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end
	return hrp, humanoid
end

local function _applyTierVisuals(player: Player, drone: Part): ()
	local tier = math.max(1, _getFusionTier(player))
	local spec = _getTierVisualSpec(tier)

	drone.Size = spec.size
	drone.Color = spec.color
	drone:SetAttribute("DroneFusionTier", tier)

	local light = drone:FindFirstChildOfClass("PointLight")
	if not light then
		light = Instance.new("PointLight")
		light.Parent = drone
	end
	light.Color = spec.color
	light.Range = spec.lightRange
	light.Brightness = spec.lightBrightness

	local aura = drone:FindFirstChild("ApexGoldAura")
	if spec.hasGoldAura then
		if not aura or not aura:IsA("ParticleEmitter") then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = "ApexGoldAura"
			emitter.Color =
				ColorSequence.new(Color3.fromRGB(255, 225, 90), Color3.fromRGB(0, 240, 255))
			emitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(1, 0),
			})
			emitter.Lifetime = NumberRange.new(0.45, 0.85)
			emitter.Rate = 18
			emitter.Speed = NumberRange.new(1.2, 2.6)
			emitter.SpreadAngle = Vector2.new(180, 180)
			emitter.LightEmission = 1
			emitter.Parent = drone
		end
	elseif aura then
		aura:Destroy()
	end
end

local function _ensureDrone(player: Player, hrp: BasePart, humanoid: Humanoid): Part
	local existing = _drones[player]
	if existing and existing.Parent then
		_applyTierVisuals(player, existing)
		return existing
	end

	_destroyDrone(player)

	local drone = Instance.new("Part")
	drone.Name = "CompanionDrone"
	drone.Shape = Enum.PartType.Ball
	drone.Material = Enum.Material.Neon
	drone.Anchored = true
	drone.CanCollide = false
	drone.CanQuery = false
	drone.CanTouch = false
	local nearestPad, padDist = _findNearestLandingPad(hrp.Position)
	drone.Position = if padDist <= DOCK_REST_RADIUS
		then nearestPad + Vector3.new(0, 0.75, 0)
		else hrp.Position + SHOULDER_OFFSET
	_applyTierVisuals(player, drone)
	drone.Parent = _getDronesFolder()

	_drones[player] = drone
	player:SetAttribute("CompanionDroneActive", math.max(1, _getFusionTier(player)))
	_diedConns[player] = humanoid.Died:Connect(function()
		_destroyDrone(player)
	end)

	return drone
end

local function _getDropWeight(dropPart: BasePart): number
	local attrWeight = dropPart:GetAttribute("Weight")
	if typeof(attrWeight) == "number" then
		return attrWeight
	end
	local prompt = dropPart:FindFirstChild("PickupPrompt")
	if prompt and prompt:IsA("ProximityPrompt") then
		local parsed = string.match(prompt.ObjectText, "%((%d+)kg")
		if parsed then
			return tonumber(parsed) or 0
		end
	end
	return 0
end

-- Overhaul 73: echter Auto-Haul. Steht der Spieler am Landing-Pad, liefert die Drohne
-- ~25 % des Nicht-Core-Carry-Werts atomar ab (Items werden entfernt, Cash gutgeschrieben).
local function _tryAutoHaul(player: Player, hrp: BasePart): ()
	local now = os.clock()
	if
		now - (_lastAutoHaulToastAt[player] or -math.huge) < Overhaul73Config.AUTOHAUL_COOLDOWN_SEC
	then
		return
	end
	local _, padDist = _findNearestLandingPad(hrp.Position)
	if padDist > Overhaul73Config.AUTOHAUL_PAD_RADIUS then
		return
	end
	local session = PlayerDataService.get(player)
	if not session or #session.carriedItems == 0 then
		return
	end

	local okLock, result = SecurityAudit.withTransferLock(
		player,
		function(): { count: number, value: number }
			local indices, total = Overhaul73Config.selectHaulItems(
				session.carriedItems :: any,
				Overhaul73Config.AUTOHAUL_PCT
			)
			if #indices == 0 or total <= 0 then
				return { count = 0, value = 0 }
			end
			for _, idx in ipairs(indices) do
				table.remove(session.carriedItems, idx)
			end
			local payout = math.floor(total * PlayerDataService.getCashMultiplier(player))
			PlayerDataService.addCash(player, payout)
			return { count = #indices, value = payout }
		end
	)
	if not okLock or not result or result.count <= 0 then
		return
	end

	_lastAutoHaulToastAt[player] = now
	-- O74: Cooldown-Anzeige fuer den Client-Chip (Server-Zeitbasis)
	player:SetAttribute(
		"DroneNextHaulAt",
		Workspace:GetServerTimeNow() + Overhaul73Config.AUTOHAUL_COOLDOWN_SEC
	)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	local fx: Remotes.DroneHaulFxPayload = { amount = result.value, itemCount = result.count }
	Remotes.get("DroneHaulFx"):FireClient(player, fx)
	PlayerDataService.sendToast(
		player,
		string.format("⚙ AUTO-HAUL +$%d (%d Teile)", result.value, result.count),
		Color3.fromRGB(110, 235, 150)
	)
end

local function _tryCollectNearbyDrop(player: Player, hrp: BasePart): ()
	local dropsFolder = Workspace:FindFirstChild("WorldDrops")
	if not dropsFolder then
		return
	end

	local tier = math.max(1, _getFusionTier(player))
	local spec = _getTierVisualSpec(tier)
	local scanRadius = BASE_SCAN_RADIUS * spec.magnetMult

	local carriedWeight = PlayerDataService.getCarriedWeight(player)
	local maxWeight = PlayerDataService.getMaxWeight(player)

	for _, child in ipairs(dropsFolder:GetChildren()) do
		if child:IsA("BasePart") and child.Parent then
			local dist = (child.Position - hrp.Position).Magnitude
			if dist <= scanRadius then
				local dropId = child:GetAttribute("DropId")
				if typeof(dropId) == "string" then
					local dropWeight = _getDropWeight(child)
					if carriedWeight + dropWeight <= maxWeight then
						if dist > PICKUP_PULL_THRESHOLD then
							child.CFrame = child.CFrame:Lerp(hrp.CFrame, 0.45)
						end
						if CarryService.tryPickup(player, dropId) then
							break
						end
					end
				end
			end
		end
	end
end

local function _trySupportLaserTick(player: Player, hrp: BasePart): ()
	local tier = _getFusionTier(player)
	if tier < 2 then
		return
	end
	local now = os.clock()
	local lastCut = _lastCutAt[player]
	local targetPos = _lastCutPos[player]
	if not lastCut or not targetPos or (now - lastCut) > 1.5 then
		return
	end
	if (targetPos - hrp.Position).Magnitude > 48 then
		return
	end
	local lastTick = _lastLaserTickAt[player] or 0
	if (now - lastTick) < SUPPORT_LASER_COOLDOWN then
		return
	end
	_lastLaserTickAt[player] = now

	local spec = _getTierVisualSpec(tier)
	local ok, beamRemote = pcall(Remotes.getEvent, "CutterBeamFx")
	if ok and beamRemote and beamRemote:IsA("RemoteEvent") then
		beamRemote:FireAllClients({
			cutterPlayer = player,
			targetPos = targetPos,
			beamColor = spec.color,
			tier = tier,
			isCrit = (tier >= 4),
		})
	end
end

local function _watchPlayerTier(player: Player): ()
	if _tierConns[player] then
		_tierConns[player]:Disconnect()
		_tierConns[player] = nil
	end
	_tierConns[player] = player:GetAttributeChangedSignal("DroneFusionTier"):Connect(function()
		local drone = _drones[player]
		if drone and drone.Parent then
			_applyTierVisuals(player, drone)
		end
	end)
end

function CompanionDroneService.getNearestLandingPadPosition(position: Vector3): Vector3
	local padPos = _findNearestLandingPad(position)
	return padPos
end

function CompanionDroneService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	for _, player in ipairs(Players:GetPlayers()) do
		_watchPlayerTier(player)
	end

	_addedConn = Players.PlayerAdded:Connect(function(player: Player)
		_watchPlayerTier(player)
	end)

	_removingConn = Players.PlayerRemoving:Connect(function(player: Player)
		_destroyDrone(player)
		if _tierConns[player] then
			_tierConns[player]:Disconnect()
			_tierConns[player] = nil
		end
		_lastCutAt[player] = nil
		_lastCutPos[player] = nil
		_lastLaserTickAt[player] = nil
		_lastAutoHaulToastAt[player] = nil
	end)

	local okCut, cutRemote = pcall(Remotes.getEvent, "CutBreakGroup")
	if okCut and cutRemote and cutRemote:IsA("RemoteEvent") then
		_cutConn = cutRemote.OnServerEvent:Connect(function(player: Player, targetPart: unknown)
			if typeof(targetPart) == "Instance" and targetPart:IsA("BasePart") then
				_lastCutAt[player] = os.clock()
				_lastCutPos[player] = targetPart.Position
			end
		end)
	end

	_heartbeatConn = RunService.Heartbeat:Connect(function(dt: number)
		local t = os.clock()
		local alpha = math.clamp(dt * 8, 0, 1)
		for player, drone in pairs(_drones) do
			if not drone.Parent then
				_drones[player] = nil
				continue
			end
			local hrp = _getAliveCharacterParts(player)
			if not hrp then
				_destroyDrone(player)
				continue
			end

			local nearestPad, padDist = _findNearestLandingPad(hrp.Position)
			local targetPos: Vector3
			if padDist <= DOCK_REST_RADIUS then
				targetPos = nearestPad + Vector3.new(0, 0.75 + math.sin(t * 2.0) * 0.12, 0)
			else
				local orbitOffset = Vector3.new(
					math.cos(t * 2.2) * 0.45,
					math.sin(t * 3.1) * 0.25,
					math.sin(t * 2.2) * 0.45
				)
				targetPos = hrp.Position + SHOULDER_OFFSET + orbitOffset
			end
			drone.Position = drone.Position:Lerp(targetPos, alpha)
		end
	end)

	task.spawn(function()
		while _initialized do
			for _, player in ipairs(Players:GetPlayers()) do
				if not _isEligible(player) then
					_destroyDrone(player)
					continue
				end

				local hrp, humanoid = _getAliveCharacterParts(player)
				if not hrp or not humanoid then
					_destroyDrone(player)
					continue
				end

				_ensureDrone(player, hrp, humanoid)
				_tryCollectNearbyDrop(player, hrp)
				_tryAutoHaul(player, hrp)
				_trySupportLaserTick(player, hrp)
			end
			task.wait(SCAN_INTERVAL)
		end
	end)
end

return CompanionDroneService
