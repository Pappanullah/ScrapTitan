--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

local SCAN_INTERVAL = 1.5
local SCAN_RADIUS = 16
local PICKUP_PULL_THRESHOLD = 13.5
local DOCK_REST_RADIUS = 14
local SHOULDER_OFFSET = Vector3.new(2.2, 2.8, 1.5)
local FALLBACK_LANDING_PAD_POS = Vector3.new(136, 19.4, 0)
local DRONE_COLOR = Color3.fromRGB(0, 240, 255)

local CompanionDroneService = {}

local _initialized = false
local _drones: { [Player]: Part } = {}
local _diedConns: { [Player]: RBXScriptConnection } = {}
local _removingConn: RBXScriptConnection? = nil
local _heartbeatConn: RBXScriptConnection? = nil
local _landingPadPositions: { Vector3 } = {}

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
	return PlayerDataService.getRebirths(player) >= 1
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

local function _ensureDrone(player: Player, hrp: BasePart, humanoid: Humanoid): Part
	local existing = _drones[player]
	if existing and existing.Parent then
		return existing
	end

	_destroyDrone(player)

	local drone = Instance.new("Part")
	drone.Name = "CompanionDrone"
	drone.Shape = Enum.PartType.Ball
	drone.Size = Vector3.new(1.1, 1.1, 1.1)
	drone.Material = Enum.Material.Neon
	drone.Color = DRONE_COLOR
	drone.Anchored = true
	drone.CanCollide = false
	drone.CanQuery = false
	drone.CanTouch = false
	local nearestPad, padDist = _findNearestLandingPad(hrp.Position)
	drone.Position = if padDist <= DOCK_REST_RADIUS
		then nearestPad + Vector3.new(0, 0.75, 0)
		else hrp.Position + SHOULDER_OFFSET
	drone.Parent = _getDronesFolder()

	_drones[player] = drone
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

local function _tryCollectNearbyDrop(player: Player, hrp: BasePart): ()
	local dropsFolder = Workspace:FindFirstChild("WorldDrops")
	if not dropsFolder then
		return
	end

	local carriedWeight = PlayerDataService.getCarriedWeight(player)
	local maxWeight = PlayerDataService.getMaxWeight(player)

	for _, child in ipairs(dropsFolder:GetChildren()) do
		if child:IsA("BasePart") and child.Parent then
			local dist = (child.Position - hrp.Position).Magnitude
			if dist <= SCAN_RADIUS then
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

function CompanionDroneService.getNearestLandingPadPosition(position: Vector3): Vector3
	local padPos = _findNearestLandingPad(position)
	return padPos
end

function CompanionDroneService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_removingConn = Players.PlayerRemoving:Connect(function(player: Player)
		_destroyDrone(player)
	end)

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
			end
			task.wait(SCAN_INTERVAL)
		end
	end)
end

return CompanionDroneService
