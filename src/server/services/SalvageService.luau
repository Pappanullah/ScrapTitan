--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local RateLimiter = require(Shared:WaitForChild("utils"):WaitForChild("RateLimiter"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))

local SalvageService = {}
local _limiter = RateLimiter.new(4, 3.5)
local _lastCutAt: { [Player]: number } = {}

function SalvageService.init(): ()
	Remotes.get("CutBreakGroup").OnServerEvent:Connect(function(player: Player, targetPart: unknown)
		if not _limiter:consume(player.UserId) then
			return
		end

		local now = os.clock()
		if _lastCutAt[player] and now - _lastCutAt[player] < (TitanConfig.CUT_COOLDOWN - 0.05) then
			return
		end
		_lastCutAt[player] = now

		if typeof(targetPart) ~= "Instance" or not targetPart:IsA("BasePart") then
			return
		end

		local character = player.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
			return
		end

		local distance = (hrp.Position - targetPart.Position).Magnitude
		if distance > TitanConfig.MAX_CUT_REACH + 4 then
			return
		end

		local cutterLevel = PlayerDataService.getUpgradeLevel(player, "CutterPower")
		local damage = Upgrades.getValue("CutterPower", cutterLevel)

		local hitAccepted = TitanSpawnerService.damagePart(player, targetPart, damage)
		if hitAccepted then
			Remotes.get("CutFeedback"):FireClient(player, targetPart)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter:clear(player.UserId)
		_lastCutAt[player] = nil
	end)
end

return SalvageService
