--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local SabotageController = {}

local _localPlayer = Players.LocalPlayer
local _carrierSet: { [number]: boolean } = {}

local function _findBestSnatchTarget(): Player?
	local myChar = _localPlayer.Character
	local myHrp = if myChar then myChar:FindFirstChild("HumanoidRootPart") else nil
	if not myHrp or not myHrp:IsA("BasePart") then
		return nil
	end

	local camera = Workspace.CurrentCamera
	local bestPlayer: Player? = nil
	local bestScore = math.huge

	for _, candidate in ipairs(Players:GetPlayers()) do
		if candidate ~= _localPlayer then
			local char = candidate.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
			local hasCore = _carrierSet[candidate.UserId] == true
				or (char ~= nil and char:FindFirstChild("CoreCarrierHighlight") ~= nil)

			if hasCore and hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
				local delta = hrp.Position - myHrp.Position
				local dist = delta.Magnitude
				if dist <= TitanConfig.MAGNET_SNATCH_REACH then
					local anglePenalty = 0
					if camera and dist > 0.1 then
						local dot = camera.CFrame.LookVector:Dot(delta.Unit)
						anglePenalty = (1 - dot) * 15
					end
					local score = dist + anglePenalty
					if score < bestScore then
						bestScore = score
						bestPlayer = candidate
					end
				end
			end
		end
	end

	return bestPlayer
end

function SabotageController.triggerSnatch(): ()
	local target = _findBestSnatchTarget()
	if not target then
		return
	end
	Remotes.get("MagnetSnatch"):FireServer(target.UserId)
end

function SabotageController.init(): ()
	Remotes.get("CoreAlarmState").OnClientEvent:Connect(function(payload: Remotes.CoreAlarmPayload)
		table.clear(_carrierSet)
		for _, uid in ipairs(payload.carrierUserIds) do
			_carrierSet[uid] = true
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.F then
			SabotageController.triggerSnatch()
		end
	end)
end

return SabotageController
