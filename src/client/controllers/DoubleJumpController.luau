--!strict

-- Skill "Doppelsprung": einmal in der Luft nachspringen. Der Server setzt das Attribut.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local DoubleJumpController = {}

local BOOST = 58
local MIN_AIR_SECONDS = 0.22

function DoubleJumpController.init(): ()
	local player = Players.LocalPlayer
	local airSince: number? = nil
	local used = false

	local function watch(character: Model): ()
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not humanoid or not humanoid:IsA("Humanoid") then
			return
		end
		airSince, used = nil, false
		humanoid.StateChanged:Connect(function(_, state: Enum.HumanoidStateType)
			if
				state == Enum.HumanoidStateType.Jumping
				or state == Enum.HumanoidStateType.Freefall
			then
				airSince = airSince or os.clock()
			elseif
				state == Enum.HumanoidStateType.Landed
				or state == Enum.HumanoidStateType.Running
				or state == Enum.HumanoidStateType.Swimming
			then
				airSince, used = nil, false
			end
		end)
	end

	UserInputService.JumpRequest:Connect(function()
		if used or player:GetAttribute("SkillDoubleJump") ~= true then
			return
		end
		if not airSince or os.clock() - airSince < MIN_AIR_SECONDS then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			used = true
			local velocity = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(velocity.X, BOOST, velocity.Z)
		end
	end)

	player.CharacterAdded:Connect(watch)
	if player.Character then
		task.spawn(watch, player.Character)
	end
end

return DoubleJumpController
