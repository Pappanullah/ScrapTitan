--!strict

-- Laesst angezogene Beute auf diesem Geraet fliegen. Der Server rechnet nur mit und entscheidet
-- das Einsammeln; vom Server geschoben ruckelten die Kloetze ueber das Internet.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local MagnetFlight = {}

local _connection: RBXScriptConnection? = nil
local _speeds: { [BasePart]: number } = setmetatable({}, { __mode = "k" }) :: any

local function _rootOf(userId: number): BasePart?
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function MagnetFlight.init(): ()
	if _connection then
		return
	end
	_connection = RunService.RenderStepped:Connect(function(dt: number)
		local folder = Workspace:FindFirstChild("WorldDrops")
		if not folder then
			return
		end
		for _, drop in folder:GetChildren() do
			if not drop:IsA("BasePart") then
				continue
			end
			local userId = drop:GetAttribute("PullUserId")
			if type(userId) ~= "number" then
				_speeds[drop] = nil
				continue
			end
			local root = _rootOf(userId)
			if not root then
				continue
			end
			local accel = drop:GetAttribute("PullAccel")
			local speed = _speeds[drop] or (drop:GetAttribute("PullSpeed") :: number?) or 20
			speed += (if type(accel) == "number" then accel else 140) * dt
			_speeds[drop] = speed
			local delta = root.Position - drop.Position
			local step = math.min(delta.Magnitude, speed * dt)
			if step > 0 then
				drop.CFrame += delta.Unit * step
			end
		end
	end)
end

return MagnetFlight
