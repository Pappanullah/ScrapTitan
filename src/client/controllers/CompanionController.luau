--!strict
-- Weltausbau W7: zeigt den Begleiter jedes Spielers (Attribut PetId). Nur auf diesem Geraet,
-- ohne Kollision.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local PetConfig = require(Shared:WaitForChild("config"):WaitForChild("PetConfig"))

local CompanionController = {}

type Friend = { model: Model, id: string, at: Vector3 }

local function _part(
	model: Model,
	shape: Enum.PartType,
	size: Vector3,
	at: Vector3,
	color: Color3
): ()
	local part = Instance.new("Part")
	part.Shape = shape
	part.Size = size
	part.CFrame = CFrame.new(at)
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = model
end

local function _build(def: PetConfig.PetDef): Model
	if AssetRegistry.has(def.id) then
		local holder = Instance.new("Folder")
		local visual = AssetRegistry.cloneVisual(def.id, CFrame.new(), holder, {
			anchored = true,
			canCollide = false,
			alignBottom = false,
			skipPbrAutoMap = true,
		})
		if visual and visual:IsA("Model") then
			visual.Name = "Companion_" .. def.id
			for _, d in ipairs(visual:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
					d.CanQuery = false
					d.CanTouch = false
					d.CastShadow = false
				end
			end
			visual.WorldPivot = CFrame.new()
			visual.Parent = nil
			holder:Destroy()
			return visual
		end
		holder:Destroy()
	end

	local model = Instance.new("Model")
	model.Name = "Companion_" .. def.id
	local ball, block = Enum.PartType.Ball, Enum.PartType.Block
	local dark = Color3.fromRGB(46, 42, 66)
	_part(model, ball, Vector3.one * 2.4, Vector3.zero, def.color)
	_part(model, ball, Vector3.one * 1.6, Vector3.new(0, -0.3, -0.6), Color3.fromRGB(255, 246, 232))
	for _, x in { -0.45, 0.45 } do
		_part(model, ball, Vector3.one * 0.5, Vector3.new(x, 0.45, -1.05), dark)
		_part(model, ball, Vector3.one * 0.7, Vector3.new(x * 1.7, 1.2, 0), def.color)
	end
	if def.flies then
		for _, x in { -1.9, 1.9 } do
			_part(model, block, Vector3.new(1.6, 0.2, 1), Vector3.new(x, 0.3, 0.3), dark)
		end
	else
		for _, x in { -0.6, 0.6 } do
			_part(model, block, Vector3.new(0.6, 0.7, 0.8), Vector3.new(x, -1.3, 0), dark)
		end
	end
	model.WorldPivot = CFrame.new()
	return model
end

function CompanionController.init(): ()
	local friends: { [Player]: Friend } = {}

	local function remove(player: Player): ()
		local friend = friends[player]
		if friend then
			friend.model:Destroy()
			friends[player] = nil
		end
	end
	Players.PlayerRemoving:Connect(remove)

	RunService.Heartbeat:Connect(function(dt: number)
		for _, player in Players:GetPlayers() do
			local id = player:GetAttribute("PetId")
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local def = if type(id) == "string" then PetConfig.BY_ID[id] else nil
			if not def or not root or not root:IsA("BasePart") then
				remove(player)
				continue
			end
			local goal = (root.CFrame * CFrame.new(3.6, if def.flies then 1.8 else -1.3, 2.6)).Position
			local friend = friends[player]
			if not friend or friend.id ~= def.id then
				remove(player)
				friend = { model = _build(def), id = def.id, at = goal }
				friend.model.Parent = Workspace
				friends[player] = friend
			end
			local current = friend :: Friend
			current.at = if (goal - current.at).Magnitude > 40
				then goal
				else current.at:Lerp(goal, math.min(1, dt * 7))
			local bounce = if def.flies
				then math.sin(os.clock() * 3) * 0.4
				else math.abs(math.sin(os.clock() * 7)) * 0.5
			local at = current.at + Vector3.new(0, bounce, 0)
			local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
			current.model:PivotTo(
				if look.Magnitude > 0.1 then CFrame.lookAt(at, at + look) else CFrame.new(at)
			)
		end
	end)
end

return CompanionController
