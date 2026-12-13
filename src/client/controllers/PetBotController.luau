--!strict
-- Roboter-Freund: huepft neben jedem Spieler, der genug Goldschrauben gefunden hat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GoldScrews = require(Shared:WaitForChild("config"):WaitForChild("GoldScrews"))

local PetBotController = {}

local DARK = Color3.fromRGB(40, 48, 84)
local EYE = Color3.fromRGB(120, 245, 255)
local CROWN = Color3.fromRGB(255, 60, 90)
-- je Stufe: Koerperfarbe, Bauchfarbe
local LOOKS = {
	{ Color3.fromRGB(60, 160, 255), Color3.fromRGB(230, 244, 255) },
	{ Color3.fromRGB(255, 96, 180), Color3.fromRGB(255, 228, 242) },
	{ Color3.fromRGB(255, 196, 30), Color3.fromRGB(255, 240, 160) },
}

type Pet = { model: Model, tier: number, at: Vector3, facing: Vector3, hop: number }

local _initialized = false

local function _part(
	model: Model,
	shape: Enum.PartType,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	neon: boolean?
): ()
	local part = Instance.new("Part")
	part.Shape = shape
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = model
end

-- Fuss am Ursprung, Blick nach -Z
local function _build(tier: number): Model
	local model = Instance.new("Model")
	model.Name = "PetBot"
	local body, belly = LOOKS[tier][1], LOOKS[tier][2]
	local o = CFrame.new()
	local ball, block = Enum.PartType.Ball, Enum.PartType.Block
	_part(model, ball, Vector3.one * 2.2, o * CFrame.new(0, 1.5, 0), body)
	_part(model, ball, Vector3.one * 1.5, o * CFrame.new(0, 1.3, -0.45), belly)
	_part(model, block, Vector3.new(1.5, 0.8, 0.3), o * CFrame.new(0, 2.0, -0.95), DARK)
	for _, side in { -1, 1 } do
		_part(model, ball, Vector3.one * 0.4, o * CFrame.new(side * 0.38, 2.0, -1.1), EYE, true)
		_part(model, block, Vector3.new(0.7, 0.5, 1), o * CFrame.new(side * 0.6, 0.25, -0.1), DARK)
		_part(model, ball, Vector3.one * 0.6, o * CFrame.new(side * 1.3, 1.4, 0), DARK)
	end
	_part(model, block, Vector3.new(0.15, 0.9, 0.15), o * CFrame.new(0, 2.95, 0), DARK)
	_part(model, ball, Vector3.one * 0.5, o * CFrame.new(0, 3.5, 0), EYE, true)
	if tier == 3 then
		-- Krone
		for i = -1, 1 do
			_part(
				model,
				block,
				Vector3.new(0.4, 0.9, 0.4),
				o * CFrame.new(i * 0.55, 2.9, 0.35),
				CROWN,
				true
			)
		end
		_part(model, block, Vector3.new(1.6, 0.3, 0.45), o * CFrame.new(0, 2.55, 0.35), CROWN, true)
	end
	model.WorldPivot = o
	return model
end

local function _tierOf(player: Player): number
	local mask = player:GetAttribute("Screws")
	if type(mask) ~= "number" then
		return 0
	end
	return GoldScrews.petTier(GoldScrews.countMask(mask))
end

function PetBotController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	local pets: { [Player]: Pet } = {}

	local function remove(player: Player): ()
		local pet = pets[player]
		if pet then
			pet.model:Destroy()
			pets[player] = nil
		end
	end
	Players.PlayerRemoving:Connect(remove)

	RunService.RenderStepped:Connect(function(dt: number)
		for _, player in Players:GetPlayers() do
			local tier = _tierOf(player)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if tier == 0 or not root or not root:IsA("BasePart") then
				remove(player)
				continue
			end
			local goal = root.CFrame:PointToWorldSpace(Vector3.new(3.4, -3, 1.5))
			local pet = pets[player]
			if pet and pet.tier ~= tier then
				remove(player)
				pet = nil
			end
			if not pet then
				pet = {
					model = _build(tier),
					tier = tier,
					at = goal,
					facing = Vector3.zAxis,
					hop = 0,
				}
				pet.model.Parent = Workspace
				pets[player] = pet
			end
			local before = pet.at
			-- nach Seilbahn oder Teleport sofort mitkommen
			pet.at = if (goal - before).Magnitude > 40
				then goal
				else before:Lerp(goal, math.min(1, dt * 7))
			local move = (pet.at - before) * Vector3.new(1, 0, 1)
			local speed = move.Magnitude / math.max(dt, 1 / 240)
			local look = if speed > 2
				then move.Unit
				else root.CFrame.LookVector * Vector3.new(1, 0, 1)
			if look.Magnitude > 0.1 then
				pet.facing = pet.facing:Lerp(look.Unit, math.min(1, dt * 10))
			end
			pet.hop += dt * (if speed > 2 then 11 else 3)
			local lift = math.abs(math.sin(pet.hop)) * (if speed > 2 then 1.1 else 0.25)
			local at = pet.at + Vector3.new(0, lift, 0)
			pet.model:PivotTo(CFrame.lookAt(at, at + pet.facing))
		end
	end)
end

return PetBotController
