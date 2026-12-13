--!strict
-- Zeigt die noch nicht gefundenen Goldschrauben (nur fuer diesen Spieler) und dreht sie.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GoldScrews = require(Shared:WaitForChild("config"):WaitForChild("GoldScrews"))

local GoldScrewController = {}

local GOLD = Color3.fromRGB(255, 196, 30)
local SHINE = Color3.fromRGB(255, 240, 150)
local SPIN_RANGE = 160

local _initialized = false

local function _part(
	model: Model,
	shape: Enum.PartType,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material
): ()
	local part = Instance.new("Part")
	part.Shape = shape
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = model
end

-- Sechskantkopf oben, Gewinde darunter, leicht gekippt
local function _screw(position: Vector3): Model
	local model = Instance.new("Model")
	model.Name = "GoldScrew"
	local base = CFrame.new(position)
	local upright = CFrame.Angles(0, 0, math.pi / 2)
	for i = 0, 2 do
		_part(
			model,
			Enum.PartType.Block,
			Vector3.new(2.4, 0.9, 1.4),
			base * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, i * math.pi / 3, 0),
			GOLD,
			Enum.Material.SmoothPlastic
		)
	end
	_part(
		model,
		Enum.PartType.Block,
		Vector3.new(1.4, 0.16, 0.34),
		base * CFrame.new(0, 1.7, 0),
		SHINE,
		Enum.Material.Neon
	)
	_part(
		model,
		Enum.PartType.Cylinder,
		Vector3.new(2, 0.9, 0.9),
		base * CFrame.new(0, -0.2, 0) * upright,
		GOLD,
		Enum.Material.SmoothPlastic
	)
	for i = 0, 2 do
		_part(
			model,
			Enum.PartType.Cylinder,
			Vector3.new(0.2, 1.3, 1.3),
			base * CFrame.new(0, 0.4 - i * 0.55, 0) * upright,
			SHINE,
			Enum.Material.Neon
		)
	end
	model.WorldPivot = base
	return model
end

function GoldScrewController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	local player = Players.LocalPlayer
	local shown: { [number]: Model } = {}

	local function refresh(): ()
		local mask = player:GetAttribute("Screws")
		if type(mask) ~= "number" then
			return
		end
		for i, position in GoldScrews.POSITIONS do
			local found = bit32.btest(mask, bit32.lshift(1, i - 1))
			if found and shown[i] then
				shown[i]:Destroy()
				shown[i] = nil
			elseif not found and not shown[i] then
				local model = _screw(position)
				model.Parent = Workspace
				shown[i] = model
			end
		end
	end

	player:GetAttributeChangedSignal("Screws"):Connect(refresh)
	refresh()

	local angle = 0
	RunService.RenderStepped:Connect(function(dt: number)
		angle += dt * 1.8
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		for i, model in shown do
			local position = GoldScrews.POSITIONS[i]
			if (camera.CFrame.Position - position).Magnitude < SPIN_RANGE then
				local bob = math.sin(angle * 1.4 + i) * 0.35
				model:PivotTo(
					CFrame.new(position + Vector3.new(0, bob, 0)) * CFrame.Angles(0, angle, 0.25)
				)
			end
		end
	end)
end

return GoldScrewController
