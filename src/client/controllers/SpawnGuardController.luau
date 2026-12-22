--!strict
-- Schutz gegen Durchfallen: Beim Erscheinen ist der Boden um die Figur oft noch nicht
-- geladen (StreamingEnabled). Die Figur bleibt dann fest, bis unter ihr etwas Festes liegt.
-- Faellt sie trotzdem unter die Welt, kommt sie auf den letzten sicheren Punkt zurueck.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SpawnGuardController = {}

local WAIT_FOR_GROUND_SECONDS = 15
local WORLD_FLOOR_Y = -40
local RAY_LENGTH = 25

local _localPlayer = Players.LocalPlayer

local function _groundBelow(root: BasePart, character: Model): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = Workspace:Raycast(
		root.Position + Vector3.new(0, 3, 0),
		Vector3.new(0, -RAY_LENGTH, 0),
		params
	)
	if not hit or hit.Instance:IsA("SpawnLocation") then
		-- die Startplatte wird nach dem Weltbau unsichtbar und nicht mehr fest: kein Boden
		return false
	end
	return hit.Instance:IsA("Terrain") or hit.Instance.CanCollide
end

local function _guard(character: Model): ()
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	if not root or not humanoid then
		return
	end

	_localPlayer:SetAttribute("SpawnReady", false)
	-- 1) festhalten, bis Boden da ist
	root.Anchored = true
	task.spawn(function()
		pcall(function()
			Workspace:RequestStreamAroundAsync(root.Position, 4)
		end)
	end)
	local started = os.clock()
	while character.Parent and os.clock() - started < WAIT_FOR_GROUND_SECONDS do
		if _groundBelow(root, character) then
			break
		end
		task.wait(0.1)
	end
	if character.Parent and root.Parent then
		root.AssemblyLinearVelocity = Vector3.zero
		root.Anchored = false
	end

	_localPlayer:SetAttribute("SpawnReady", true)

	-- 2) Sicherheitsnetz: unter der Welt -> zurueck auf den letzten sicheren Punkt
	local lastSafe = root.CFrame + Vector3.new(0, 3, 0)
	local lastCheck = 0
	local connection: RBXScriptConnection? = nil
	connection = RunService.Heartbeat:Connect(function()
		if not character.Parent or not root.Parent then
			if connection then
				connection:Disconnect()
			end
			return
		end
		local now = os.clock()
		if now - lastCheck < 0.25 then
			return
		end
		lastCheck = now
		if root.Position.Y < WORLD_FLOOR_Y then
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = lastSafe
		elseif
			humanoid.FloorMaterial ~= Enum.Material.Air
			and humanoid.Health > 0
			and root.Position.Y > WORLD_FLOOR_Y + 10
		then
			lastSafe = root.CFrame + Vector3.new(0, 2, 0)
		end
	end)
end

function SpawnGuardController.init(): ()
	_localPlayer.CharacterAdded:Connect(function(character: Model)
		task.spawn(_guard, character)
	end)
	if _localPlayer.Character then
		task.spawn(_guard, _localPlayer.Character)
	end
end

return SpawnGuardController
