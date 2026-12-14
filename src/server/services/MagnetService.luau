--!strict

-- O76 P4: Magnet. Abgeschnittene Teile fallen erst sichtbar, dann fliegen sie zum Spieler.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local areas = script.Parent.Parent:WaitForChild("world"):WaitForChild("areas")
local Giesserei = require(areas:WaitForChild("Giesserei"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local GoldScrews = require(Shared:WaitForChild("config"):WaitForChild("GoldScrews"))

local PASS_BONUS = 18
local RADIUS_PER_DRONE_TIER = 1.5
-- selbst abgeschnittene Teile holt der Magnet auch von weiter weg
local OWN_CUT_FACTOR = 2.5
local PICKUP_DISTANCE = 4
local START_SPEED = 20
local ACCELERATION = 140
-- je Magnet-Stufe fliegen die Teile schneller
local ACCELERATION_PER_LEVEL = 30
local FULL_TOAST_INTERVAL = 20

-- position: nur gerechnet. Das Teil selbst fliegt auf jedem Geraet (MagnetFlight), sonst ruckelt es
type Pull = { player: Player, speed: number, position: Vector3 }

local MagnetService = {}
local _pulls: { [BasePart]: Pull } = {}
local _lastFullToast: { [Player]: number } = {}

local function _rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid and humanoid.Health > 0 and hrp and hrp:IsA("BasePart") then
		return hrp
	end
	return nil
end

local function _findCollector(part: BasePart, weight: number): Player?
	local best: Player? = nil
	local bestDist = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local hrp = _rootOf(player)
		if not hrp then
			continue
		end
		local tier = player:GetAttribute("DroneFusionTier")
		local radius = Upgrades.getValue(
			"MagnetRadius",
			PlayerDataService.getUpgradeLevel(player, "MagnetRadius")
		) + RADIUS_PER_DRONE_TIER * (if type(tier) == "number" then tier else 0)
		if PlayerDataService.hasSkill(player, "Phan_StealthDur") then
			radius += 8
		end
		if PlayerDataService.ownsPass(player, "AutoMagnet") then
			radius += PASS_BONUS
		end
		local screws = player:GetAttribute("Screws")
		if type(screws) == "number" then
			local petTier = GoldScrews.petTier(GoldScrews.countMask(screws))
			radius += petTier * GoldScrews.PET_MAGNET
		end
		if part:GetAttribute("CutterId") == player.UserId then
			radius *= OWN_CUT_FACTOR
		end
		local dist = (part.Position - hrp.Position).Magnitude
		if dist > radius or dist >= bestDist then
			continue
		end
		if
			PlayerDataService.getCarriedWeight(player) + weight
			> PlayerDataService.getMaxWeight(player)
		then
			local now = os.clock()
			if now - (_lastFullToast[player] or 0) >= FULL_TOAST_INTERVAL then
				_lastFullToast[player] = now
				PlayerDataService.sendToast(
					player,
					-- mit Kern ist das Dock das Ziel; drueben in der Giesserei zahlt der Ofen doppelt
					if PlayerDataService.isCarryingCore(player)
						then "Tasche voll! Bring den Kern zum Dock"
						elseif
							(hrp.Position - Giesserei.CENTER).Magnitude < Giesserei.RADIUS
						then "Tasche voll! Ab zum Schmelzen"
						else "Tasche voll! Ab zum Verkauf",
					Color3.fromRGB(255, 138, 31)
				)
			end
			continue
		end
		best, bestDist = player, dist
	end
	return best
end

local function _release(part: BasePart): ()
	local pull = _pulls[part]
	if pull then
		part.CFrame = part.CFrame + (pull.position - part.Position)
	end
	_pulls[part] = nil
	part:SetAttribute("PullUserId", nil)
	part.Anchored = false
	part.CanCollide = true
end

local function _step(dt: number): ()
	local folder = Workspace:FindFirstChild("WorldDrops")
	if not folder then
		return
	end
	local now = os.clock()
	for _, child in ipairs(folder:GetChildren()) do
		if not child:IsA("BasePart") then
			continue
		end
		local readyAt = child:GetAttribute("MagnetAt")
		local dropId = child:GetAttribute("DropId")
		if type(dropId) ~= "string" or type(readyAt) ~= "number" or now < readyAt then
			continue
		end
		local pull = _pulls[child]
		if not pull then
			local weight = child:GetAttribute("DropWeight")
			local player = _findCollector(child, if type(weight) == "number" then weight else 0)
			if not player then
				continue
			end
			pull = { player = player, speed = START_SPEED, position = child.Position }
			_pulls[child] = pull
			child.Anchored = true
			child.CanCollide = false
			local level = PlayerDataService.getUpgradeLevel(player, "MagnetRadius")
			child:SetAttribute("PullAccel", ACCELERATION + ACCELERATION_PER_LEVEL * (level - 1))
			child:SetAttribute("PullSpeed", START_SPEED)
			child:SetAttribute("PullUserId", player.UserId)
		end
		local active = pull :: Pull
		local hrp = _rootOf(active.player)
		if not hrp then
			_release(child)
			continue
		end
		local level = PlayerDataService.getUpgradeLevel(active.player, "MagnetRadius")
		active.speed += (ACCELERATION + ACCELERATION_PER_LEVEL * (level - 1)) * dt
		local delta = hrp.Position - active.position
		local step = math.min(delta.Magnitude, active.speed * dt)
		if delta.Magnitude - step <= PICKUP_DISTANCE then
			child.CFrame = child.CFrame + (hrp.Position - child.Position)
			active.position = hrp.Position
			if not CarryService.tryPickup(active.player, dropId) then
				_release(child)
				-- kurz warten, sonst haengt das Teil am Spieler fest
				child:SetAttribute("MagnetAt", now + 1)
			else
				_pulls[child] = nil
			end
		else
			active.position += delta.Unit * step
		end
	end
end

function MagnetService.init(): ()
	RunService.Heartbeat:Connect(_step)
	Players.PlayerRemoving:Connect(function(player: Player)
		_lastFullToast[player] = nil
		for part, pull in pairs(_pulls) do
			if pull.player == player then
				_release(part)
			end
		end
	end)
end

return MagnetService
