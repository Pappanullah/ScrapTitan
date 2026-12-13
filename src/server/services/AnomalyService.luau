--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))

local AnomalyService = {}

local _active = false
local _model: Model? = nil
local _bodyPart: BasePart? = nil
local _conePart: BasePart? = nil
local _orbitAngle = 0
local _speedMultiplier = 1.0
local _exposure: { [Player]: number } = {}
local _heartbeatConn: RBXScriptConnection? = nil

local function _destroyModel(): ()
	if _model then
		_model:Destroy()
		_model = nil
	end
	_bodyPart = nil
	_conePart = nil
end

local function _spawnModel(): ()
	_destroyModel()

	local model = Instance.new("Model")
	model.Name = "TitanAnomaly"
	model.Parent = Workspace

	local body = Instance.new("Part")
	body.Name = "GuardianBody"
	body.Shape = Enum.PartType.Ball
	body.Size = Vector3.new(4.2, 4.2, 4.2)
	body.Anchored = true
	body.CanCollide = false
	body.Material = Enum.Material.Metal
	body.Color = Color3.fromRGB(28, 30, 36)
	body.Position = TitanConfig.PIT_CENTER + Vector3.new(TitanConfig.ANOMALY_PATROL_RADIUS, 8.5, 0)
	body.Parent = model

	local eye = Instance.new("Part")
	eye.Name = "GuardianEye"
	eye.Shape = Enum.PartType.Ball
	eye.Size = Vector3.new(1.5, 1.5, 1.5)
	eye.Anchored = true
	eye.CanCollide = false
	eye.Material = Enum.Material.Neon
	eye.Color = Color3.fromRGB(255, 35, 35)
	eye.CFrame = body.CFrame * CFrame.new(0, 0, -1.8)
	eye.Parent = model

	local spot = Instance.new("SpotLight")
	spot.Color = Color3.fromRGB(255, 55, 55)
	spot.Brightness = 4
	spot.Range = TitanConfig.ANOMALY_CONE_RANGE + 8
	spot.Angle = TitanConfig.ANOMALY_CONE_HALF_ANGLE_DEG * 2
	spot.Face = Enum.NormalId.Front
	spot.Parent = body

	local cone = Instance.new("Part")
	cone.Name = "SearchlightCone"
	cone.Size = Vector3.new(9, 9, TitanConfig.ANOMALY_CONE_RANGE)
	cone.Anchored = true
	cone.CanCollide = false
	cone.Material = Enum.Material.Neon
	cone.Color = Color3.fromRGB(255, 45, 45)
	cone.Transparency = 0.78
	cone.Parent = model

	_model = model
	_bodyPart = body
	_conePart = cone
end

local function _isInsideSmoke(pos: Vector3): boolean
	local gadgetsFolder = Workspace:FindFirstChild("ActiveGadgets")
	if not gadgetsFolder then
		return false
	end
	for _, obj in ipairs(gadgetsFolder:GetChildren()) do
		if obj:IsA("BasePart") and obj:GetAttribute("IsSmokeCloud") == true then
			local r = (obj:GetAttribute("SmokeRadius") :: number?) or 18
			if (pos - obj.Position).Magnitude <= r then
				return true
			end
		end
	end
	return false
end

local function _isPlayerInBeam(body: BasePart, player: Player): boolean
	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false
	end

	if _isInsideSmoke(hrp.Position) then
		return false
	end

	local toPlayer = hrp.Position - body.Position
	local dist = toPlayer.Magnitude
	if dist <= 0.1 or dist > TitanConfig.ANOMALY_CONE_RANGE then
		return false
	end

	local forward = body.CFrame.LookVector
	local dot = math.clamp(forward:Dot(toPlayer.Unit), -1, 1)
	local angleDeg = math.deg(math.acos(dot))
	if angleDeg > TitanConfig.ANOMALY_CONE_HALF_ANGLE_DEG then
		return false
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { _model :: Instance, character }

	local hit = Workspace:Raycast(body.Position, toPlayer, params)
	return hit == nil
end

function AnomalyService.startPatrol(speedMultiplier: number?): ()
	if _active then
		return
	end
	_active = true
	_speedMultiplier = speedMultiplier or 1.0
	table.clear(_exposure)
	_spawnModel()

	if _heartbeatConn then
		_heartbeatConn:Disconnect()
	end

	_heartbeatConn = RunService.Heartbeat:Connect(function(dt: number)
		if not _active or not _bodyPart or not _conePart then
			return
		end

		local body = _bodyPart :: BasePart
		local cone = _conePart :: BasePart
		_orbitAngle += dt * 0.75 * _speedMultiplier

		local orbitPos = TitanConfig.PIT_CENTER
			+ Vector3.new(
				math.cos(_orbitAngle) * TitanConfig.ANOMALY_PATROL_RADIUS,
				8.5 + math.sin(_orbitAngle * 2) * 1.2,
				math.sin(_orbitAngle) * TitanConfig.ANOMALY_PATROL_RADIUS
			)

		-- Holo-Köder hat Vorrang; sonst nächsten ungetarnten Spieler im Umkreis von 36 Studs anvisieren
		local nearestPos: Vector3? = nil
		local nearestDist = 36
		local gadgetsFolder = Workspace:FindFirstChild("ActiveGadgets")
		if gadgetsFolder then
			for _, obj in ipairs(gadgetsFolder:GetChildren()) do
				if obj:IsA("BasePart") and obj:GetAttribute("IsHoloDecoy") == true then
					local d = (obj.Position - orbitPos).Magnitude
					if d <= 44 then
						nearestPos = obj.Position
						break
					end
				end
			end
		end

		if not nearestPos then
			for _, player in ipairs(Players:GetPlayers()) do
				local char = player.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				if
					hrp
					and hrp:IsA("BasePart")
					and hum
					and hum.Health > 0
					and not _isInsideSmoke(hrp.Position)
				then
					local d = (hrp.Position - orbitPos).Magnitude
					if d < nearestDist then
						nearestDist = d
						nearestPos = hrp.Position
					end
				end
			end
		end

		local lookTarget = if nearestPos
			then nearestPos
			else orbitPos + Vector3.new(-math.sin(_orbitAngle), -0.25, math.cos(_orbitAngle)) * 15

		local targetCF = CFrame.lookAt(orbitPos, lookTarget)
		body.CFrame = body.CFrame:Lerp(targetCF, math.clamp(dt * 4, 0, 1))

		local eye = (_model :: Model):FindFirstChild("GuardianEye")
		if eye and eye:IsA("BasePart") then
			eye.CFrame = body.CFrame * CFrame.new(0, 0, -1.8)
		end

		cone.CFrame = body.CFrame * CFrame.new(0, 0, -(TitanConfig.ANOMALY_CONE_RANGE * 0.5 + 1.5))

		for _, player in ipairs(Players:GetPlayers()) do
			local exposed = _exposure[player] or 0
			if _isPlayerInBeam(body, player) then
				exposed += dt
				if exposed >= TitanConfig.ANOMALY_EXPOSURE_LIMIT then
					_exposure[player] = 0
					local char = player.Character
					local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
					local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
					if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
						local away = hrp.Position - body.Position
						local awayDir = if away.Magnitude > 0.1
							then Vector3.new(away.X, 0, away.Z).Unit
							else Vector3.new(1, 0, 0)
						CarryService.knockDropCarriedItems(player, awayDir)
						hum.PlatformStand = true
						hrp.AssemblyLinearVelocity = awayDir * 48 + Vector3.new(0, 26, 0)
						task.delay(0.7, function()
							if hum.Parent then
								hum.PlatformStand = false
							end
						end)
						PlayerDataService.sendToast(
							player,
							"VOM WÄCHTER ERWISCHT! Beute fallen gelassen!",
							Color3.fromRGB(255, 65, 65)
						)
					end
				else
					_exposure[player] = exposed
				end
			else
				_exposure[player] = math.max(0, exposed - dt * 2)
			end
		end
	end)
end

function AnomalyService.stopPatrol(): ()
	_active = false
	table.clear(_exposure)
	if _heartbeatConn then
		_heartbeatConn:Disconnect()
		_heartbeatConn = nil
	end
	_destroyModel()
end

function AnomalyService.init(): ()
	Players.PlayerRemoving:Connect(function(player: Player)
		_exposure[player] = nil
	end)
end

return AnomalyService
