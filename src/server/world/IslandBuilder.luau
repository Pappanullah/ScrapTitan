--!strict
-- O76 P3: runde Schrottinsel mit Gelaender, hellem Weg und einem gemeinsamen Verkaufstrichter.
-- Die alte Welt wird nur unsichtbar geschaltet, damit andere Services ihre Objekte weiter finden.
-- Abschalten: FeatureFlags.NEW_ISLAND = false

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local Kit = require(script.Parent:WaitForChild("StationKit"))
local HubBuilder = require(script.Parent:WaitForChild("HubBuilder"))
local IslandDecor = require(script.Parent:WaitForChild("IslandDecor"))
local Scenery = require(script.Parent:WaitForChild("SceneryKit"))
local Schrotthafen = require(script.Parent:WaitForChild("areas"):WaitForChild("Schrotthafen"))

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

-- Gruen gegen blauen Himmel und warmer Sandplatz gegen den hellen Titan
local GROUND = Color3.fromRGB(94, 165, 82)
local ARENA = Color3.fromRGB(214, 158, 92)
local PATH = Kit.PATH
local METAL = Kit.METAL
local ROCK = Color3.fromRGB(196, 146, 108)
local ROCK_DARK = Color3.fromRGB(180, 130, 96)
local MONEY = Kit.MONEY
local OUTLINE = Kit.OUTLINE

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
	Kit.disc(island, "IslandGround", RADIUS, 4, Vector3.zero, TOP, GROUND)
	Kit.disc(island, "IslandRockUpper", RADIUS * 0.82, 14, Vector3.zero, TOP - 4, ROCK)
	Kit.disc(island, "IslandRockMiddle", RADIUS * 0.55, 18, Vector3.zero, TOP - 18, ROCK_DARK)
	Kit.disc(island, "IslandRockTip", RADIUS * 0.25, 20, Vector3.zero, TOP - 36, ROCK)
	Kit.disc(island, "ArenaFloor", 44, 0.1, Vector3.zero, TOP + 0.04, ARENA)

	local pathStart = SPAWN.Z + 10
	local pathEnd = 40
	local pathCf = CFrame.new(0, TOP + 0.04, (pathStart + pathEnd) / 2)
	Kit.part(island, "HomePath", Vector3.new(18, 0.12, pathStart - pathEnd), pathCf, PATH).CanCollide =
		false
	local branchCf = CFrame.new(FUNNEL.X / 2, TOP + 0.03, FUNNEL.Z)
	Kit.part(island, "SellPath", Vector3.new(FUNNEL.X, 0.1, 12), branchCf, PATH).CanCollide = false
end

local function _buildRailing(island: Folder): ()
	local segments = 48
	local length = 2 * math.pi * (RADIUS - 2) / segments
	for i = 1, segments do
		-- Luecke zum Pier in den Schrotthafen
		if i >= 35 and i <= 37 then
			continue
		end
		local angle = (i / segments) * math.pi * 2
		local pos = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (RADIUS - 2)
		local cf = CFrame.lookAt(pos + Vector3.new(0, TOP, 0), Vector3.new(0, TOP, 0))
		Kit.part(island, "RailPost", Vector3.new(2, 4, 2), cf * CFrame.new(length / 2, 2, 0), METAL)
		Kit.part(
			island,
			"RailBar",
			Vector3.new(length + 1, 1.2, 1.2),
			cf * CFrame.new(0, 3.6, 0),
			PATH
		)
		local wall = Kit.part(
			island,
			"RailWall",
			Vector3.new(length + 1, 40, 1),
			cf * CFrame.new(0, 20, 0),
			METAL
		)
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
		wall:SetAttribute("GewollteWand", true) -- niemand faellt von der Insel
	end
end

local function _buildClouds(island: Folder): ()
	local rng = Random.new(76)
	for i = 1, 16 do
		local angle = (i / 16) * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
		local high = i % 4 == 0
		local distance = RADIUS
			+ (if high then rng:NextNumber(230, 320) else rng:NextNumber(40, 190))
		local y = if high then rng:NextNumber(70, 130) else rng:NextNumber(-75, -35)
		local pos = Vector3.new(math.cos(angle) * distance, y, math.sin(angle) * distance)
		Scenery.cloud(island, pos, rng:NextNumber(0.9, 1.7), rng)
	end
end

local function _buildFunnel(island: Folder, onSellTouch: (BasePart) -> ()): ()
	local base = CFrame.new(FUNNEL)
	Kit.disc(island, "FunnelBase", 8, 0.6, FUNNEL, TOP + 0.6, OUTLINE)
	for side = 0, 3 do
		local turn = base * CFrame.Angles(0, side * math.pi / 2, 0)
		-- niedrig halten: die Figur soll beim Verkaufen zu sehen sein
		local wallCf = turn * CFrame.new(0, 2, -5.6) * CFrame.Angles(math.rad(-28), 0, 0)
		Kit.part(island, "FunnelWall", Vector3.new(11, 2.6, 1.2), wallCf, MONEY:Lerp(OUTLINE, 0.25)).CanCollide =
			false
		local rimCf = turn * CFrame.new(0, 3.1, -6.3)
		Kit.part(island, "FunnelRim", Vector3.new(14.8, 1.2, 1.2), rimCf, PATH).CanCollide = false
	end

	local pad =
		Kit.part(island, "SellPad", Vector3.new(11, 6, 11), base * CFrame.new(0, 3.6, 0), MONEY)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	pad.Touched:Connect(onSellTouch)

	local sign = Instance.new("BillboardGui")
	sign.Name = "SellSign"
	-- feste Pixelgroesse: aus der Naehe wird das Schild nicht riesig
	sign.Size = UDim2.fromOffset(170, 42)
	sign.StudsOffsetWorldSpace = Vector3.new(0, 7.5, 9) -- vor dem Stand, unter der Markise
	sign.LightInfluence = 0
	sign.MaxDistance = 55
	sign.Parent = pad
	sign:AddTag("WorldSign")

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = MONEY
	label.Text = "$ VERKAUF"
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeColor3 = OUTLINE
	label.TextStrokeTransparency = 0
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = sign

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = label

	local border = Instance.new("UIStroke")
	border.Thickness = 3
	border.Color = OUTLINE
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Parent = label
end

local function _placeSpawn(island: Folder): ()
	-- bunte Startplatte aus Ringen statt einer blassen Scheibe
	for i, ring in
		{
			{ 8, Color3.fromRGB(44, 52, 82) },
			{ 7.2, Color3.fromRGB(255, 208, 56) },
			{ 5.8, Color3.fromRGB(62, 146, 255) },
			{ 2.6, Color3.fromRGB(255, 255, 255) },
			{ 1.6, Color3.fromRGB(255, 122, 48) },
		}
	do
		Kit.disc(
			island,
			"SpawnPadRing",
			ring[1] :: number,
			0.3,
			SPAWN,
			TOP + 0.2 + i * 0.02,
			ring[2] :: Color3
		)
	end
	local spawnLocation = Workspace:FindFirstChild("SpawnLocation")
	if spawnLocation and spawnLocation:IsA("SpawnLocation") then
		local pos = SPAWN + Vector3.new(0, 0.6, 0)
		spawnLocation.CFrame = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
	end
end

-- Nach allen alten Weltbauern aufrufen
function IslandBuilder.init(onSellTouch: (BasePart) -> (), onCatapultTouch: (BasePart) -> ()): ()
	_hideLegacyWorld()

	local island = Instance.new("Folder")
	island.Name = "ScrapIsland"
	_buildGround(island)
	_buildRailing(island)
	_buildClouds(island)
	IslandDecor.build(island, TOP, RADIUS)
	_buildFunnel(island, onSellTouch)
	HubBuilder.build(island, TOP, onCatapultTouch)
	HubBuilder.buildSellShop(island, FUNNEL, TOP)
	_placeSpawn(island)
	-- winzige Deko braucht keinen Schatten (schwache Handys)
	for _, instance in island:GetDescendants() do
		if instance:IsA("BasePart") then
			local size = instance.Size
			if math.max(size.X, size.Y, size.Z) < 3 then
				instance.CastShadow = false
			end
		end
	end
	island.Parent = Workspace
	Schrotthafen.build(Workspace)
end

return IslandBuilder
