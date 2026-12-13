--!strict
-- Seilbahn zur Giesserei (ab zwei besiegten Titanen) und Glutbrocken zum Sammeln.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local areas = script.Parent.Parent:WaitForChild("world"):WaitForChild("areas")
local Giesserei = require(areas:WaitForChild("Giesserei"))
local Kit = require(script.Parent.Parent:WaitForChild("world"):WaitForChild("StationKit"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local FoundryService = {}

local NEED_TITANS = 2
local ORE_COUNT = 16
local ORE_VALUE = 20
local ORE_WEIGHT = 4
local ORE_RESPAWN = 25
local LAVA = Color3.fromRGB(255, 128, 28)

local _lastTouch: { [Player]: number } = {}
local _initialized = false

local function _ride(player: Player, to: Vector3, lookAt: Vector3): ()
	local character = player.Character
	if not character then
		return
	end
	character:PivotTo(CFrame.lookAt(to, Vector3.new(lookAt.X, to.Y, lookAt.Z)))
end

local function _pad(parent: Instance, at: Vector3, text: string, onTouch: (Player) -> ()): ()
	local pad = Kit.part(
		parent,
		"LiftTouch",
		Vector3.new(9, 5, 9),
		CFrame.new(at + Vector3.new(0, 2.8, 0)),
		Kit.ORANGE
	)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	Kit.sign(pad, text, Kit.ORANGE, 11, 55, nil)
	pad.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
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

local function _spawnOre(position: Vector3): ()
	local part = Instance.new("Part")
	part.Size = Vector3.new(2.4, 2, 2.2)
	part.Color = LAVA
	part.Material = Enum.Material.Neon
	part.CFrame = CFrame.new(position + Vector3.new(0, 1.5, 0))
		* CFrame.Angles(0.4, math.random() * 6, 0.3)
	CarryService.registerDrop(part, {
		id = HttpService:GenerateGUID(false),
		name = "Glutbrocken",
		value = ORE_VALUE,
		weight = ORE_WEIGHT,
		isCore = false,
		passiveCashPerSec = 0,
		mutationId = "Normal",
		mutationColor = LAVA,
	}, 0.6)
	-- aufgehoben oder verfallen: nach kurzer Zeit liegt wieder einer da
	part.Destroying:Once(function()
		task.delay(ORE_RESPAWN, _spawnOre, position)
	end)
end

function FoundryService.init(): ()
	if _initialized or not FeatureFlags.NEW_ISLAND then
		return
	end
	_initialized = true

	local model = Giesserei.build(Workspace)

	_pad(model, Giesserei.HOME_PAD, "GIESSEREI", function(player: Player)
		local session = PlayerDataService.get(player)
		if not session then
			return
		end
		local done = session.profile.titanCount or 0
		if done < NEED_TITANS then
			PlayerDataService.sendToast(
				player,
				string.format("Erst %d Titanen besiegen (%d/%d)", NEED_TITANS, done, NEED_TITANS),
				Color3.fromRGB(255, 195, 85)
			)
			return
		end
		_ride(player, Giesserei.AREA_ARRIVAL, Giesserei.CENTER)
	end)
	_pad(model, Giesserei.AREA_PAD, "ZUM TITAN", function(player: Player)
		_ride(player, Giesserei.HOME_ARRIVAL, Vector3.zero)
	end)

	local rng = Random.new(21)
	for i = 1, ORE_COUNT do
		local angle = (i / ORE_COUNT) * math.pi * 2
		local reach = rng:NextNumber(14, 34)
		_spawnOre(
			Giesserei.CENTER + Vector3.new(math.cos(angle) * reach, 0, math.sin(angle) * reach)
		)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_lastTouch[player] = nil
	end)
end

return FoundryService
