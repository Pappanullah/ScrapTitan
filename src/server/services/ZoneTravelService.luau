--!strict
-- Weltausbau W1: Inseln der Zonen aus WorldConfig, Seilbahn-Plaetze, Zugangs-Huerde und Beute.
-- Zugang heute ueber besiegte Titanen (profile.titanCount), bis es eine Spielerstufe gibt.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local WorldConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldConfig"))

local world = script.Parent.Parent:WaitForChild("world")
local ZoneIsland = require(world:WaitForChild("areas"):WaitForChild("ZoneIsland"))
local Kit = require(world:WaitForChild("StationKit"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(Shared:WaitForChild("utils"):WaitForChild("SafeLoop"))
local Giesserei = require(world:WaitForChild("areas"):WaitForChild("Giesserei"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local ZoneTravelService = {}

-- Welche Zonen als Insel gebaut sind, und was dort am Boden liegt
local BUILT: { { zoneId: WorldConfig.ZoneId, ore: string, value: number, count: number, color: Color3 } } =
	{
		{
			zoneId = "GearDesert",
			ore = "Zahnrad-Rohling",
			value = 45,
			count = 14,
			color = Color3.fromRGB(226, 160, 48),
		},
		{
			zoneId = "AcidSwamp",
			ore = "Moor-Erz",
			value = 80,
			count = 14,
			color = Color3.fromRGB(130, 235, 70),
		},
		{
			zoneId = "IceFactory",
			ore = "Eis-Zahnrad",
			value = 130,
			count = 14,
			color = Color3.fromRGB(130, 210, 255),
		},
		{
			zoneId = "LavaForge",
			ore = "Glut-Barren",
			value = 200,
			count = 14,
			color = Color3.fromRGB(255, 130, 40),
		},
		{
			zoneId = "SkyArchipelago",
			ore = "Wolken-Kristall",
			value = 290,
			count = 14,
			color = Color3.fromRGB(190, 225, 255),
		},
		{
			zoneId = "AbyssWreck",
			ore = "Tiefen-Perle",
			value = 420,
			count = 14,
			color = Color3.fromRGB(90, 220, 200),
		},
		{
			zoneId = "NeonRuins",
			ore = "Neon-Platine",
			value = 600,
			count = 14,
			color = Color3.fromRGB(255, 90, 210),
		},
		{
			zoneId = "ReactorCore",
			ore = "Kern-Brocken",
			value = 900,
			count = 14,
			color = Color3.fromRGB(255, 220, 60),
		},
	}
local ORE_WEIGHT = 5
local ORE_RESPAWN = 30

local PAD_LABEL: { [string]: string } = {
	GearDesert = "WUESTE",
	AcidSwamp = "SUEMPFE",
	IceFactory = "EISFABRIK",
	LavaForge = "LAVA-SCHMIEDE",
	SkyArchipelago = "HIMMEL",
	AbyssWreck = "TIEFSEE",
	NeonRuins = "NEON-STADT",
	ReactorCore = "REAKTOR",
}

local _lastTouch: { [Player]: number } = {}
local _initialized = false
local _layouts: { [string]: ZoneIsland.Layout } = {}

local function _ride(player: Player, to: Vector3, lookAt: Vector3): ()
	local character = player.Character
	if not character then
		return
	end
	character:PivotTo(CFrame.lookAt(to, Vector3.new(lookAt.X, to.Y, lookAt.Z)))
end

local function _pad(
	parent: Instance,
	at: Vector3,
	text: string,
	color: Color3,
	onTouch: (Player) -> ()
): ()
	local pad = Kit.part(
		parent,
		"LiftTouch",
		Vector3.new(9, 5, 9),
		CFrame.new(at + Vector3.new(0, 2.8, 0)),
		color
	)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	Kit.sign(pad, text, color, 11, 55, nil)
	pad.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		local now = os.clock()
		if now - (_lastTouch[player] or 0) < 2 then
			return
		end
		_lastTouch[player] = now
		onTouch(player)
	end)
end

local function _spawnOre(zoneId: WorldConfig.ZoneId, entry: typeof(BUILT[1]), position: Vector3): ()
	local part = Instance.new("Part")
	part.Name = "ZoneOre"
	part.Size = Vector3.new(2.2, 1.8, 2.2)
	part.Color = entry.color
	part.Material = Enum.Material.Neon
	part:SetAttribute("KeepColor", true)
	part.CFrame = CFrame.new(position + Vector3.new(0, 1.4, 0))
		* CFrame.Angles(0.4, math.random() * 6, 0.3)
	if AssetRegistry.has("BEUTE_start") then
		local lootMesh = AssetRegistry.cloneVisual("BEUTE_start", part.CFrame, part, {
			anchored = false,
			canCollide = false,
			alignBottom = false,
			skipPbrAutoMap = true,
			maxExtent = 3.0,
		})
		if lootMesh then
			part.Transparency = 1
			local function weldLoot(p: BasePart): ()
				p.Anchored = false
				p.CanCollide = false
				p.CanQuery = false
				p.Massless = true
				local w = Instance.new("WeldConstraint")
				w.Part0 = part
				w.Part1 = p
				w.Parent = p
			end
			if lootMesh:IsA("BasePart") then
				weldLoot(lootMesh)
			else
				for _, desc in ipairs(lootMesh:GetDescendants()) do
					if desc:IsA("BasePart") then
						weldLoot(desc)
					end
				end
			end
		end
	end
	local light = Instance.new("PointLight")
	light.Color = entry.color
	light.Range = 8
	light.Brightness = 1
	light.Parent = part
	CarryService.registerDrop(part, {
		id = HttpService:GenerateGUID(false),
		name = entry.ore,
		value = entry.value,
		weight = ORE_WEIGHT,
		isCore = false,
		passiveCashPerSec = 0,
		mutationId = "Normal",
		mutationColor = entry.color,
	}, 0.6)
	part.Destroying:Once(function()
		task.delay(ORE_RESPAWN, _spawnOre, zoneId, entry, position)
	end)
end

-- ---------------------------------------------------------------------------
-- Karte und Schnellreise
-- ---------------------------------------------------------------------------
local ZONES_KEY = "_zones"
local HOME_ARRIVAL = Vector3.new(0, 6, 100)
local TRAVEL_FEE_BASE = 150
local FIRST_VISIT_BASE = 250
local SEEN_RADIUS = ZoneIsland.RADIUS + 10

local _mapLimiter = SecurityAudit.createLimiter("ZoneMap", 8, 1)

-- Reiseziele der Karte; Zonen aus WorldConfig kommen mit ihrer Insel dazu
type MapNode = {
	id: string,
	name: string,
	center: Vector3,
	color: Color3,
	needTitans: number,
	cashMult: number,
	arrival: Vector3?,
	bit: number?,
}

local function _nodes(): { MapNode }
	local list: { MapNode } = {
		{
			id = "Home",
			name = "Heimatinsel",
			center = Vector3.zero,
			color = Color3.fromRGB(255, 176, 32),
			needTitans = 0,
			cashMult = 1,
			arrival = HOME_ARRIVAL,
			bit = nil,
		},
		{
			id = "Harbor",
			name = "Schrotthafen",
			center = Vector3.new(0, 0, -520),
			color = Color3.fromRGB(80, 190, 255),
			needTitans = 0,
			cashMult = 1,
			arrival = nil,
			bit = nil,
		},
		{
			id = "Foundry",
			name = "Giesserei",
			center = Giesserei.CENTER,
			color = Color3.fromRGB(255, 128, 28),
			needTitans = 2,
			cashMult = 1,
			arrival = nil,
			bit = nil,
		},
	}
	for index, entry in BUILT do
		local def = WorldConfig.get(entry.zoneId)
		local layout = _layouts[entry.zoneId]
		table.insert(list, {
			id = entry.zoneId,
			name = def.name,
			center = def.center :: Vector3,
			color = def.accent,
			needTitans = def.needTitans,
			cashMult = def.cashMult,
			arrival = if layout then layout.areaArrival else nil,
			bit = index,
		})
	end
	return list
end

local function _seenMask(session: PlayerDataService.PlayerSession): number
	local value = session.profile.questProgress[ZONES_KEY]
	return if type(value) == "number" then value else 0
end

local function _fee(node: MapNode): number
	return math.floor(TRAVEL_FEE_BASE * node.cashMult)
end

local function _sendMap(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	local done = session.profile.titanCount or 0
	local mask = _seenMask(session)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local entries = {}
	for _, node in _nodes() do
		local here = false
		if root and root:IsA("BasePart") then
			local flat = Vector3.new(root.Position.X, 0, root.Position.Z)
			here = (flat - Vector3.new(node.center.X, 0, node.center.Z)).Magnitude < 170
				and (node.id ~= "Home" or flat.Magnitude < 170)
		end
		local seen = node.bit == nil or bit32.btest(mask, bit32.lshift(1, node.bit - 1))
		table.insert(entries, {
			id = node.id,
			name = node.name,
			x = node.center.X,
			z = node.center.Z,
			color = node.color,
			need = node.needTitans,
			done = done,
			fee = _fee(node),
			here = here,
			seen = seen,
			travel = node.arrival ~= nil,
		})
	end
	Remotes.get("ZoneMapState"):FireClient(player, { kind = "map", zones = entries })
end

local function _markSeen(player: Player, node: MapNode): ()
	local session = PlayerDataService.get(player)
	if not session or node.bit == nil then
		return
	end
	local mask = _seenMask(session)
	local flag = bit32.lshift(1, node.bit - 1)
	if bit32.btest(mask, flag) then
		return
	end
	session.profile.questProgress[ZONES_KEY] = bit32.bor(mask, flag)
	local reward = math.floor(FIRST_VISIT_BASE * node.cashMult)
	PlayerDataService.addCash(player, reward)
	Remotes.get("ActionFeed"):FireClient(player, {
		text = string.format("★ %s entdeckt! Schnellreise frei. +$%d", node.name, reward),
		color = node.color,
	})
	PlayerDataService.sync(player)
end

local function _travel(player: Player, id: string): ()
	local alive, root = SecurityAudit.isAlive(player)
	local session = PlayerDataService.get(player)
	if not alive or not root or not session then
		return
	end
	local target: MapNode? = nil
	for _, node in _nodes() do
		if node.id == id then
			target = node
		end
	end
	if not target or not target.arrival then
		return
	end
	local color = Color3.fromRGB(255, 195, 85)
	local done = session.profile.titanCount or 0
	if done < target.needTitans then
		PlayerDataService.sendToast(
			player,
			string.format(
				"Erst %d Titanen besiegen (%d/%d)",
				target.needTitans,
				done,
				target.needTitans
			),
			color
		)
		return
	end
	if
		target.bit ~= nil and not bit32.btest(_seenMask(session), bit32.lshift(1, target.bit - 1))
	then
		PlayerDataService.sendToast(player, "Erst zu Fuss entdecken: Seilbahn nehmen", color)
		return
	end
	local fee = if target.id == "Home" then 0 else _fee(target)
	if fee > 0 and not PlayerDataService.spendCash(player, fee) then
		PlayerDataService.sendToast(player, string.format("Schnellreise kostet $%d", fee), color)
		return
	end
	_ride(player, target.arrival, target.center)
	PlayerDataService.sync(player)
end

local function _watchVisits(): ()
	task.spawn(function()
		while true do
			SafeLoop.step("ZoneTravelService", function()
				task.wait(2)
				local nodes = _nodes()
				for _, player in Players:GetPlayers() do
					local alive, root = SecurityAudit.isAlive(player)
					if alive and root then
						for _, node in nodes do
							local flat = Vector3.new(root.Position.X, 0, root.Position.Z)
							local middle = Vector3.new(node.center.X, 0, node.center.Z)
							if node.bit ~= nil and (flat - middle).Magnitude < SEEN_RADIUS then
								_markSeen(player, node)
							end
						end
					end
				end
			end)
		end
	end)
end

local function _initMap(): ()
	Remotes.get("ZoneMapAction").OnServerEvent
		:Connect(function(player: Player, action: any, id: any)
			if not _mapLimiter.consume(player) then
				return
			end
			if action == "state" then
				_sendMap(player)
			elseif action == "travel" and SecurityAudit.isValidString(id, 32) then
				_travel(player, id :: string)
				_sendMap(player)
			end
		end)
	_watchVisits()
	Players.PlayerRemoving:Connect(function(player: Player)
		_mapLimiter.clear(player)
	end)
end

function ZoneTravelService.getLayout(zoneId: string): ZoneIsland.Layout?
	return _layouts[zoneId]
end

function ZoneTravelService.init(): ()
	if _initialized or not FeatureFlags.NEW_ISLAND then
		return
	end
	_initialized = true

	for _, entry in BUILT do
		local def = WorldConfig.get(entry.zoneId)
		local folder, layout = ZoneIsland.build(Workspace, entry.zoneId)
		_layouts[entry.zoneId] = layout
		if entry.zoneId == "GearDesert" and AssetRegistry.has("LAND_wueste") then
			AssetRegistry.cloneVisual(
				"LAND_wueste",
				CFrame.new(layout.center + Vector3.new(0, 0.75, -52)),
				folder,
				{
					anchored = true,
					canCollide = true,
					alignBottom = true,
					skipPbrAutoMap = true,
					maxExtent = 58,
				}
			)
		elseif entry.zoneId == "AcidSwamp" and AssetRegistry.has("LAND_sumpf") then
			AssetRegistry.cloneVisual(
				"LAND_sumpf",
				CFrame.new(layout.center + Vector3.new(0, 0.75, -52)),
				folder,
				{
					anchored = true,
					canCollide = true,
					alignBottom = true,
					skipPbrAutoMap = true,
					maxExtent = 58,
				}
			)
		elseif entry.zoneId == "IceFactory" and AssetRegistry.has("LAND_eis") then
			AssetRegistry.cloneVisual(
				"LAND_eis",
				CFrame.new(layout.center + Vector3.new(0, 0.75, -52)),
				folder,
				{
					anchored = true,
					canCollide = true,
					alignBottom = true,
					skipPbrAutoMap = true,
					maxExtent = 58,
				}
			)
		elseif entry.zoneId == "LavaForge" and AssetRegistry.has("LAND_lava") then
			AssetRegistry.cloneVisual(
				"LAND_lava",
				CFrame.new(layout.center + Vector3.new(0, 0.75, -52)),
				folder,
				{
					anchored = true,
					canCollide = true,
					alignBottom = true,
					skipPbrAutoMap = true,
					maxExtent = 58,
				}
			)
		end
		local label = PAD_LABEL[entry.zoneId]
		_pad(folder, layout.homePad, label, def.accent, function(player: Player)
			local session = PlayerDataService.get(player)
			if not session then
				return
			end
			local done = session.profile.titanCount or 0
			if done < def.needTitans then
				PlayerDataService.sendToast(
					player,
					string.format(
						"Erst %d Titanen besiegen (%d/%d)",
						def.needTitans,
						done,
						def.needTitans
					),
					Color3.fromRGB(255, 195, 85)
				)
				return
			end
			_ride(player, layout.areaArrival, layout.center)
		end)
		_pad(folder, layout.areaPad, "ZUM TITAN", def.accent, function(player: Player)
			_ride(player, layout.homeArrival, Vector3.zero)
		end)

		local rng = Random.new(entry.value)
		for i = 1, entry.count do
			local angle = (i / entry.count) * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
			local reach = rng:NextNumber(24, 74)
			_spawnOre(
				entry.zoneId,
				entry,
				layout.center + Vector3.new(math.cos(angle) * reach, 0, math.sin(angle) * reach)
			)
		end
	end

	_initMap()
	Players.PlayerRemoving:Connect(function(player: Player)
		_lastTouch[player] = nil
	end)
end

return ZoneTravelService
