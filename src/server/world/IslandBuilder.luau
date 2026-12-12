--!strict
-- O76 P3: runde Schrottinsel mit Gelaender, hellem Weg und einem gemeinsamen Verkaufstrichter.
-- Die alte Welt wird nur unsichtbar geschaltet, damit andere Services ihre Objekte weiter finden.
-- Abschalten: FeatureFlags.NEW_ISLAND = false

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local IslandBuilder = {}

-- Alte Weltordner; Titan, Schildmasten, Gegner und Docks bleiben sichtbar
local LEGACY_FOLDERS = {
	"ScrapTitanArena",
	"ScrapTitanZones",
	"ScrapTitanBoundary",
	"ZoneWrecks",
	"ZonePortals",
	"ZoneJumpPads",
	"ZoneFastTravelPads",
	"ZoneExtractionPods",
	"PitRailguns",
	"HubCatapult",
	"PitReturnCatapult",
	"HubLeaderboardStatues",
	"ServerOverdriveBeaconStation",
	"ServerBountyBoardStation",
	"DroneFusionForgeStation",
}

local TOP = TitanConfig.ISLAND_TOP
local RADIUS = TitanConfig.ISLAND_RADIUS
local SPAWN = TitanConfig.ISLAND_SPAWN
local FUNNEL = Vector3.new(22, TOP, 70)

local GROUND = Color3.fromRGB(167, 180, 212)
local ARENA = Color3.fromRGB(138, 152, 188)
local PATH = Color3.fromRGB(255, 233, 176) -- #FFE9B0
local METAL = Color3.fromRGB(143, 160, 189) -- #8FA0BD
local ROCK = Color3.fromRGB(196, 146, 108)
local ROCK_DARK = Color3.fromRGB(180, 130, 96)
local CLOUD = Color3.fromRGB(232, 244, 252)
local MONEY = Color3.fromRGB(53, 201, 74) -- #35C94A
local OUTLINE = Color3.fromRGB(20, 24, 36) -- #141824

local function _part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.Parent = parent
	return part
end

-- Flache Scheibe, deren Oberseite auf der Hoehe "top" liegt
local function _disc(
	parent: Instance,
	name: string,
	radius: number,
	thickness: number,
	center: Vector3,
	top: number,
	color: Color3
): Part
	local cf = CFrame.new(center.X, top - thickness / 2, center.Z)
		* CFrame.Angles(0, 0, math.pi / 2)
	local part = _part(parent, name, Vector3.new(thickness, radius * 2, radius * 2), cf, color)
	part.Shape = Enum.PartType.Cylinder
	return part
end

local function _hide(instance: Instance): ()
	if instance:IsA("BasePart") then
		instance.Transparency = 1
		instance.CanCollide = false
		instance.CanTouch = false
		instance.CanQuery = false
		instance.CastShadow = false
	elseif instance:IsA("Decal") or instance:IsA("Texture") then
		instance.Transparency = 1
	elseif
		instance:IsA("BillboardGui")
		or instance:IsA("SurfaceGui")
		or instance:IsA("ProximityPrompt")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("Beam")
		or instance:IsA("Trail")
		or instance:IsA("Light")
		or instance:IsA("Highlight")
	then
		(instance :: any).Enabled = false
	end
end

local function _isDockPart(instance: Instance, root: Instance): boolean
	local current: Instance? = instance
	while current and current ~= root do
		if string.find(current.Name, "^Dock_%d+$") then
			return true
		end
		current = current.Parent
	end
	return false
end

local function _hideLegacyWorld(): ()
	for _, folderName in ipairs(LEGACY_FOLDERS) do
		local folder = Workspace:FindFirstChild(folderName)
		if folder then
			_hide(folder)
			for _, instance in ipairs(folder:GetDescendants()) do
				if not _isDockPart(instance, folder) then
					_hide(instance)
				end
			end
		end
	end
	Workspace.Terrain:Clear()
end

local function _buildGround(island: Folder): ()
	_disc(island, "IslandGround", RADIUS, 4, Vector3.zero, TOP, GROUND)
	_disc(island, "IslandRockUpper", RADIUS * 0.82, 14, Vector3.zero, TOP - 4, ROCK)
	_disc(island, "IslandRockMiddle", RADIUS * 0.55, 18, Vector3.zero, TOP - 18, ROCK_DARK)
	_disc(island, "IslandRockTip", RADIUS * 0.25, 20, Vector3.zero, TOP - 36, ROCK)
	_disc(island, "ArenaFloor", 44, 0.1, Vector3.zero, TOP + 0.04, ARENA)

	local pathStart = SPAWN.Z + 10
	local pathEnd = 40
	local pathCf = CFrame.new(0, TOP + 0.04, (pathStart + pathEnd) / 2)
	_part(island, "HomePath", Vector3.new(18, 0.12, pathStart - pathEnd), pathCf, PATH).CanCollide =
		false
	local branchCf = CFrame.new(FUNNEL.X / 2, TOP + 0.03, FUNNEL.Z)
	_part(island, "SellPath", Vector3.new(FUNNEL.X, 0.1, 12), branchCf, PATH).CanCollide = false
end

local function _buildRailing(island: Folder): ()
	local segments = 48
	local length = 2 * math.pi * (RADIUS - 2) / segments
	for i = 1, segments do
		local angle = (i / segments) * math.pi * 2
		local pos = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (RADIUS - 2)
		local cf = CFrame.lookAt(pos + Vector3.new(0, TOP, 0), Vector3.new(0, TOP, 0))
		_part(island, "RailPost", Vector3.new(2, 4, 2), cf * CFrame.new(length / 2, 2, 0), METAL)
		_part(
			island,
			"RailBar",
			Vector3.new(length + 1, 1.2, 1.2),
			cf * CFrame.new(0, 3.6, 0),
			PATH
		)
		local wall = _part(
			island,
			"RailWall",
			Vector3.new(length + 1, 40, 1),
			cf * CFrame.new(0, 20, 0),
			METAL
		)
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
	end
end

local function _buildClouds(island: Folder): ()
	local rng = Random.new(76)
	for i = 1, 14 do
		local angle = (i / 14) * math.pi * 2
		local distance = RADIUS + rng:NextNumber(20, 110)
		local pos = Vector3.new(math.cos(angle) * distance, -45, math.sin(angle) * distance)
		local size = Vector3.new(rng:NextNumber(60, 110), rng:NextNumber(14, 22), 50)
		local cloud = _part(island, "Cloud", size, CFrame.new(pos), CLOUD)
		cloud.CanCollide = false
		cloud.CanQuery = false
		cloud.CastShadow = false
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = cloud
	end
end

local function _buildFunnel(island: Folder, onSellTouch: (BasePart) -> ()): ()
	local base = CFrame.new(FUNNEL)
	_disc(island, "FunnelBase", 8, 0.6, FUNNEL, TOP + 0.6, OUTLINE)
	for side = 0, 3 do
		local turn = base * CFrame.Angles(0, side * math.pi / 2, 0)
		local wallCf = turn * CFrame.new(0, 3.4, -5.6) * CFrame.Angles(math.rad(-28), 0, 0)
		_part(island, "FunnelWall", Vector3.new(11, 5, 1.2), wallCf, MONEY).CanCollide = false
		local rimCf = turn * CFrame.new(0, 5.7, -6.8)
		_part(island, "FunnelRim", Vector3.new(14.8, 1.2, 1.2), rimCf, PATH).CanCollide = false
	end

	local pad =
		_part(island, "SellPad", Vector3.new(11, 6, 11), base * CFrame.new(0, 3.6, 0), MONEY)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	pad.Touched:Connect(onSellTouch)

	local sign = Instance.new("BillboardGui")
	sign.Name = "SellSign"
	sign.Size = UDim2.fromScale(12, 3)
	sign.StudsOffset = Vector3.new(0, 7, 0)
	sign.LightInfluence = 0
	sign.MaxDistance = 120
	sign.Parent = pad

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = OUTLINE
	label.Text = "$ VERKAUF"
	label.TextColor3 = MONEY
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = sign

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = label
end

local function _placeSpawn(island: Folder): ()
	_disc(island, "SpawnPadRing", 7, 0.3, SPAWN, TOP + 0.2, METAL)
	local spawnLocation = Workspace:FindFirstChild("SpawnLocation")
	if spawnLocation and spawnLocation:IsA("SpawnLocation") then
		local pos = SPAWN + Vector3.new(0, 0.6, 0)
		spawnLocation.CFrame = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
	end
end

-- Nach allen alten Weltbauern aufrufen
function IslandBuilder.init(onSellTouch: (BasePart) -> ()): ()
	_hideLegacyWorld()

	local island = Instance.new("Folder")
	island.Name = "ScrapIsland"
	_buildGround(island)
	_buildRailing(island)
	_buildClouds(island)
	_buildFunnel(island, onSellTouch)
	_placeSpawn(island)
	island.Parent = Workspace
end

return IslandBuilder
