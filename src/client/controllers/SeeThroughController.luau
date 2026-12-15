--!strict

-- Steht die Kamera im Titan oder verdeckt er die Figur, werden genau diese Teile
-- fuer diesen Spieler durchsichtig. Am Spiel selbst aendert sich nichts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SafeLoop =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("utils"):WaitForChild("SafeLoop"))

local SeeThroughController = {}

local STEP = 0.1
local NEAR_CAMERA = 7
local FADE = 0.75

local _faded: { [BasePart]: boolean } = {}

-- Phase 7 (Mangel 1): auch ein kleines Welt-Teil (Katapult, Deko) vor der Kamera wird durchsichtig.
-- Grosse Teile (Boden, Waende, Hallen) und alle Figuren bleiben, wie sie sind.
local MAX_SCENERY_SIZE = 30

local function _isSmallScenery(part: BasePart): boolean
	if not part.Anchored or part:IsA("Terrain") then
		return false
	end
	local size = part.Size
	if math.max(size.X, size.Y, size.Z) > MAX_SCENERY_SIZE then
		return false
	end
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return false
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return true
end

local function _blocking(): { [BasePart]: boolean }
	local found: { [BasePart]: boolean } = {}
	local titan = Workspace:FindFirstChild("ActiveTitan")
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = Workspace.CurrentCamera
	if not titan or not character or not root or not root:IsA("BasePart") then
		return found
	end
	-- zwischen Kamera und Figur, dazu links und rechts, damit man den Weg sieht
	local side = camera.CFrame.RightVector * 7
	local points = {
		root.Position,
		root.Position + Vector3.new(0, 2.5, 0),
		root.Position + side,
		root.Position - side,
	}
	for _, part in camera:GetPartsObscuringTarget(points, { character }) do
		if part:IsDescendantOf(titan) then
			found[part] = true
		end
	end
	-- Welt-Teile nur, wenn sie die Figur selbst verdecken (nicht den Weg daneben)
	for _, part in camera:GetPartsObscuringTarget({ points[1], points[2] }, { character }) do
		if _isSmallScenery(part) then
			found[part] = true
		end
	end
	-- und rund um die Kamera selbst, sonst schaut man in ein Teil hinein
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { titan }
	for _, part in Workspace:GetPartBoundsInRadius(camera.CFrame.Position, NEAR_CAMERA, params) do
		found[part] = true
	end
	return found
end

local function _update(): ()
	local blocking = _blocking()
	for part in _faded do
		if not blocking[part] then
			part.LocalTransparencyModifier = 0
			_faded[part] = nil
		end
	end
	for part in blocking do
		part.LocalTransparencyModifier = FADE
		_faded[part] = true
	end
end

function SeeThroughController.init(): ()
	task.spawn(function()
		while true do
			SafeLoop.step("SeeThroughController", _update)
			task.wait(STEP)
		end
	end)
end

return SeeThroughController
