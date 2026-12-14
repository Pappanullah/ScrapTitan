--!strict

-- Bewegt die Begleit-Drohnen auf diesem Geraet, jedes Bild: vom Server bewegt ruckelten sie.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SHOULDER_OFFSET = Vector3.new(2.8, 1.6, -0.8)

local DroneFollow = {}

local _connection: RBXScriptConnection? = nil
local _shown: { [BasePart]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any

local function _target(drone: BasePart, t: number): Vector3?
	local rest = drone:GetAttribute("RestAt")
	if typeof(rest) == "Vector3" then
		return rest + Vector3.new(0, 0.75 + math.sin(t * 2) * 0.12, 0)
	end
	local ownerId = drone:GetAttribute("OwnerUserId")
	local owner = if type(ownerId) == "number" then Players:GetPlayerByUserId(ownerId) else nil
	local character = owner and owner.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil
	end
	local orbit =
		Vector3.new(math.cos(t * 2.2) * 0.45, math.sin(t * 3.1) * 0.25, math.sin(t * 2.2) * 0.45)
	return root.Position + SHOULDER_OFFSET + orbit
end

function DroneFollow.init(): ()
	if _connection then
		return
	end
	_connection = RunService.RenderStepped:Connect(function(dt: number)
		local folder = Workspace:FindFirstChild("CompanionDrones")
		if not folder then
			return
		end
		local t = os.clock()
		local alpha = math.clamp(dt * 8, 0, 1)
		for _, drone in folder:GetChildren() do
			if drone:IsA("BasePart") then
				local target = _target(drone, t)
				if target then
					local position = (_shown[drone] or drone.Position):Lerp(target, alpha)
					_shown[drone] = position
					drone.Position = position
				end
			end
		end
	end)
end

return DroneFollow
