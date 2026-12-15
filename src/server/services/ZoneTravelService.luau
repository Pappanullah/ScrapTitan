--!strict
-- Weltausbau W1: Inseln der Zonen aus WorldConfig, Seilbahn-Plaetze, Zugangs-Huerde und Beute.
-- Zugang heute ueber besiegte Titanen (profile.titanCount), bis es eine Spielerstufe gibt.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local WorldConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldConfig"))

local world = script.Parent.Parent:WaitForChild("world")
local ZoneIsland = require(world:WaitForChild("areas"):WaitForChild("ZoneIsland"))
local Kit = require(world:WaitForChild("StationKit"))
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
	}
local ORE_WEIGHT = 5
local ORE_RESPAWN = 30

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
		local label = if entry.zoneId == "GearDesert" then "WUESTE" else "SUEMPFE"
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

	Players.PlayerRemoving:Connect(function(player: Player)
		_lastTouch[player] = nil
	end)
end

return ZoneTravelService
