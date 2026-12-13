--!strict

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local WorldHazardBoundaryService = {}

-- Die neue Inselwelt ist viel groesser als die alte Arena (Lageplan docs/o77/lageplan.md)
local ISLAND = FeatureFlags.NEW_ISLAND
local BOUNDARY_MIN_X = if ISLAND then -900 else -430
local BOUNDARY_MAX_X = if ISLAND then 900 else 430
local BOUNDARY_MIN_Z = if ISLAND then -900 else -290
local BOUNDARY_MAX_Z = if ISLAND then 900 else 440
local BOUNDARY_MIN_Y = -40
local BOUNDARY_MAX_Y = 320

local OOB_MIN_X = BOUNDARY_MIN_X + 5
local OOB_MAX_X = BOUNDARY_MAX_X - 5
local OOB_MIN_Z = BOUNDARY_MIN_Z + 5
local OOB_MAX_Z = BOUNDARY_MAX_Z - 5
local OOB_MAX_Y = 315
local VOID_KILL_Y = -20

local PIT_LAVA_MIN_R_SQ = 109 * 109
local PIT_LAVA_MAX_R_SQ = 170 * 170
local PIT_LAVA_MAX_Y = -0.5

local _boundaryFolder: Folder? = nil
local _boundaryActive = false
local _hazardDeathRemote: RemoteEvent? = nil
local _lavaVolumes: { BasePart } = {}
local _voltageVolumes: { BasePart } = {}
local _killCooldown: { [Player]: number } = {}
local _touchedConns: { [BasePart]: RBXScriptConnection } = {}
local _heartbeatConn: RBXScriptConnection? = nil

local function _spawnBurnBurst(pos: Vector3, kind: Remotes.HazardDeathKind): ()
	local host = Instance.new("Part")
	host.Name = "HazardBurst_" .. kind
	host.Size = Vector3.new(1, 1, 1)
	host.Position = pos
	host.Anchored = true
	host.CanCollide = false
	host.CanQuery = false
	host.Transparency = 1
	host.Parent = Workspace

	local emitter = Instance.new("ParticleEmitter")
	if kind == "VOLTAGE" then
		emitter.Color =
			ColorSequence.new(Color3.fromRGB(0, 235, 255), Color3.fromRGB(220, 250, 255))
	elseif kind == "ACID" then
		emitter.Color =
			ColorSequence.new(Color3.fromRGB(90, 255, 110), Color3.fromRGB(190, 255, 80))
	elseif kind == "VOID" or kind == "OOB" then
		emitter.Color =
			ColorSequence.new(Color3.fromRGB(205, 65, 255), Color3.fromRGB(255, 140, 255))
	else
		emitter.Color = ColorSequence.new(Color3.fromRGB(255, 110, 20), Color3.fromRGB(255, 45, 10))
	end
	emitter.LightEmission = 1
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(0.35, 0.75)
	emitter.Speed = NumberRange.new(8, 18)
	emitter.Size = NumberSequence.new(1.2, 0.1)
	emitter.Parent = host
	emitter:Emit(24)

	Debris:AddItem(host, 1.2)
end

local function _killPlayerWithHazard(
	player: Player,
	hum: Humanoid,
	hrp: BasePart,
	kind: Remotes.HazardDeathKind
): ()
	local now = os.clock()
	local last = _killCooldown[player]
	if last and (now - last) < 1.0 then
		return
	end
	if hum.Health <= 0 then
		return
	end

	_killCooldown[player] = now
	hum.Health = 0

	if _hazardDeathRemote then
		local payload: Remotes.HazardDeathFxPayload = {
			kind = kind,
			position = hrp.Position,
		}
		_hazardDeathRemote:FireClient(player, payload)
	end

	_spawnBurnBurst(hrp.Position, kind)
end

local function _isInsidePart(part: BasePart, worldPos: Vector3): boolean
	if not part.Parent then
		return false
	end
	local localPos = part.CFrame:PointToObjectSpace(worldPos)
	local half = part.Size * 0.5
	return math.abs(localPos.X) <= (half.X + 1.2)
		and math.abs(localPos.Y) <= (half.Y + 2.2)
		and math.abs(localPos.Z) <= (half.Z + 1.2)
end

function WorldHazardBoundaryService.isPositionInPitLavaTrench(pos: Vector3): boolean
	if pos.Y > PIT_LAVA_MAX_Y then
		return false
	end
	local rSq = pos.X * pos.X + pos.Z * pos.Z
	return rSq >= PIT_LAVA_MIN_R_SQ and rSq <= PIT_LAVA_MAX_R_SQ
end

local function _bindHazardVolume(
	part: BasePart,
	list: { BasePart },
	kind: Remotes.HazardDeathKind
): ()
	if not table.find(list, part) then
		table.insert(list, part)
	end
	if _touchedConns[part] then
		return
	end
	_touchedConns[part] = part.Touched:Connect(function(hit: BasePart)
		local model = hit.Parent
		if not model then
			return
		end
		local player = Players:GetPlayerFromCharacter(model)
		if not player then
			return
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		local hrp = model:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hrp:IsA("BasePart") then
			if not ISLAND then
				_killPlayerWithHazard(player, hum, hrp, kind)
			end
		end
	end)
end

local function _makeWallPart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	materialVariant: string?,
	transparency: number
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	if materialVariant then
		p.MaterialVariant = materialVariant
	end
	p.Anchored = true
	p.CanCollide = true
	p.Transparency = transparency
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	CollectionService:AddTag(p, "MapBoundaryWall")
	return p
end

local function _buildPerimeter(): ()
	local existing = Workspace:FindFirstChild("ScrapTitanBoundary")
	if existing then
		existing:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "ScrapTitanBoundary"
	folder.Parent = Workspace
	_boundaryFolder = folder

	local centerX = (BOUNDARY_MIN_X + BOUNDARY_MAX_X) * 0.5
	local centerZ = (BOUNDARY_MIN_Z + BOUNDARY_MAX_Z) * 0.5
	local spanX = BOUNDARY_MAX_X - BOUNDARY_MIN_X
	local spanZ = BOUNDARY_MAX_Z - BOUNDARY_MIN_Z
	local wallHeight = BOUNDARY_MAX_Y - BOUNDARY_MIN_Y
	local wallMidY = (BOUNDARY_MIN_Y + BOUNDARY_MAX_Y) * 0.5

	local sides = {
		{
			name = "North",
			pos = Vector3.new(centerX, wallMidY, BOUNDARY_MIN_Z),
			size = Vector3.new(spanX + 16, wallHeight, 8),
			visSize = Vector3.new(spanX, 42, 4),
			visPos = Vector3.new(centerX, 18, BOUNDARY_MIN_Z),
		},
		{
			name = "South",
			pos = Vector3.new(centerX, wallMidY, BOUNDARY_MAX_Z),
			size = Vector3.new(spanX + 16, wallHeight, 8),
			visSize = Vector3.new(spanX, 42, 4),
			visPos = Vector3.new(centerX, 18, BOUNDARY_MAX_Z),
		},
		{
			name = "West",
			pos = Vector3.new(BOUNDARY_MIN_X, wallMidY, centerZ),
			size = Vector3.new(8, wallHeight, spanZ + 16),
			visSize = Vector3.new(4, 42, spanZ),
			visPos = Vector3.new(BOUNDARY_MIN_X, 18, centerZ),
		},
		{
			name = "East",
			pos = Vector3.new(BOUNDARY_MAX_X, wallMidY, centerZ),
			size = Vector3.new(8, wallHeight, spanZ + 16),
			visSize = Vector3.new(4, 42, spanZ),
			visPos = Vector3.new(BOUNDARY_MAX_X, 18, centerZ),
		},
	}

	for _, side in ipairs(sides) do
		-- Seamless invisible full-height collision barrier (Y = -40 .. 320)
		_makeWallPart(
			folder,
			"InvisibleBoundary_" .. side.name,
			side.size,
			CFrame.new(side.pos),
			Color3.fromRGB(0, 0, 0),
			Enum.Material.SmoothPlastic,
			nil,
			1
		)
		-- Visible industrial blast wall (grounded to Y = -3); auf der Insel gibt es keine sichtbare Mauer
		local blast = _makeWallPart(
			folder,
			"BlastWall_" .. side.name,
			side.visSize,
			CFrame.new(side.visPos),
			Color3.fromRGB(38, 44, 52),
			Enum.Material.Metal,
			"ScrapCarbonAlloy",
			0
		)
		-- Glowing laser security fence strip along top of blast wall
		local laserSize = if side.visSize.X > side.visSize.Z
			then Vector3.new(side.visSize.X, 1.4, 1.2)
			else Vector3.new(1.2, 1.4, side.visSize.Z)
		local laser = _makeWallPart(
			folder,
			"LaserFence_" .. side.name,
			laserSize,
			CFrame.new(side.visPos + Vector3.new(0, 22, 0)),
			Color3.fromRGB(255, 62, 48),
			Enum.Material.Neon,
			nil,
			0.15
		)
		laser.CanCollide = false
		if ISLAND then
			blast.Transparency = 1
			laser.Transparency = 1
		end
	end

	-- Invisible ceiling slab at Y = 320
	_makeWallPart(
		folder,
		"InvisibleBoundary_Ceiling",
		Vector3.new(spanX + 20, 8, spanZ + 20),
		CFrame.new(centerX, BOUNDARY_MAX_Y + 4, centerZ),
		Color3.fromRGB(0, 0, 0),
		Enum.Material.SmoothPlastic,
		nil,
		1
	)

	_boundaryActive = true
	Workspace:SetAttribute("MapBoundaryActive", true)
end

local function _refreshCachedHazards(): ()
	for _, inst in ipairs(CollectionService:GetTagged("LethalLava")) do
		if inst:IsA("BasePart") then
			_bindHazardVolume(inst, _lavaVolumes, "LAVA")
		end
	end
	for _, inst in ipairs(CollectionService:GetTagged("LethalVoltage")) do
		if inst:IsA("BasePart") then
			_bindHazardVolume(inst, _voltageVolumes, "VOLTAGE")
		end
	end
	Workspace:SetAttribute("CachedLethalLavaCount", #_lavaVolumes)
	Workspace:SetAttribute("CachedLethalVoltageCount", #_voltageVolumes)
end

local function _stepHeartbeat(): ()
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if not char then
			continue
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not (hum and hum.Health > 0 and hrp and hrp:IsA("BasePart")) then
			continue
		end

		local pos = hrp.Position

		-- Global void kill
		if pos.Y < VOID_KILL_Y then
			_killPlayerWithHazard(player, hum, hrp, "VOID")
			continue
		end

		-- OOB watchdog
		if
			pos.X < OOB_MIN_X
			or pos.X > OOB_MAX_X
			or pos.Z < OOB_MIN_Z
			or pos.Z > OOB_MAX_Z
			or pos.Y > OOB_MAX_Y
		then
			_killPlayerWithHazard(player, hum, hrp, "OOB")
			continue
		end

		-- Auf der Insel gibt es keine Lava und keine Stromfelder: sonst sterben Spieler an Unsichtbarem
		if ISLAND then
			continue
		end

		-- Pit CrackedLava outer trench fallback (R = 109..170, Y <= -0.5)
		if WorldHazardBoundaryService.isPositionInPitLavaTrench(pos) then
			_killPlayerWithHazard(player, hum, hrp, "LAVA")
			continue
		end

		-- Cached LethalLava volume fallback
		local killed = false
		for _, vol in ipairs(_lavaVolumes) do
			if _isInsidePart(vol, pos) then
				_killPlayerWithHazard(player, hum, hrp, "LAVA")
				killed = true
				break
			end
		end
		if killed then
			continue
		end

		-- Cached LethalVoltage volume fallback
		for _, vol in ipairs(_voltageVolumes) do
			if _isInsidePart(vol, pos) then
				_killPlayerWithHazard(player, hum, hrp, "VOLTAGE")
				break
			end
		end
	end
end

function WorldHazardBoundaryService.isBoundaryActive(): boolean
	return (_boundaryActive and _boundaryFolder ~= nil)
		or (
			Workspace:GetAttribute("MapBoundaryActive") == true
			and Workspace:FindFirstChild("ScrapTitanBoundary") ~= nil
		)
end

function WorldHazardBoundaryService.getCachedHazardCounts(): (number, number)
	local lavaCount = #_lavaVolumes
	if lavaCount == 0 then
		local attr = Workspace:GetAttribute("CachedLethalLavaCount")
		lavaCount = if type(attr) == "number"
			then attr
			else #CollectionService:GetTagged("LethalLava")
	end
	local voltageCount = #_voltageVolumes
	if voltageCount == 0 then
		local attr = Workspace:GetAttribute("CachedLethalVoltageCount")
		voltageCount = if type(attr) == "number"
			then attr
			else #CollectionService:GetTagged("LethalVoltage")
	end
	return lavaCount, voltageCount
end

function WorldHazardBoundaryService.init(): ()
	_hazardDeathRemote = Remotes.get("HazardDeathFx")

	_buildPerimeter()
	_refreshCachedHazards()

	CollectionService:GetInstanceAddedSignal("LethalLava"):Connect(function(inst: Instance)
		if inst:IsA("BasePart") then
			_bindHazardVolume(inst, _lavaVolumes, "LAVA")
		end
	end)
	CollectionService:GetInstanceAddedSignal("LethalVoltage"):Connect(function(inst: Instance)
		if inst:IsA("BasePart") then
			_bindHazardVolume(inst, _voltageVolumes, "VOLTAGE")
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_killCooldown[player] = nil
	end)

	if _heartbeatConn then
		_heartbeatConn:Disconnect()
	end
	_heartbeatConn = RunService.Heartbeat:Connect(_stepHeartbeat)
end

return WorldHazardBoundaryService
