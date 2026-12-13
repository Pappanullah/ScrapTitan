--!strict

-- Leben im Hafen (nur auf diesem Geraet): kreisende Moewen und Krabben-Geraeusche.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local HarbourLifeController = {}

local CENTER = Vector3.new(0, 0, -520)
local BIRDS = 6
local HEAR_RANGE = 90

type Bird = { body: Part, left: Part, right: Part, radius: number, height: number, phase: number }

local _birds: { Bird } = {}

local function _part(parent: Instance, size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function _buildBirds(): Folder
	local folder = Instance.new("Folder")
	folder.Name = "HafenMoewen"
	local white = Color3.fromRGB(248, 248, 244)
	local grey = Color3.fromRGB(150, 160, 178)
	for i = 1, BIRDS do
		table.insert(_birds, {
			body = _part(folder, Vector3.new(0.9, 0.7, 2.2), white),
			left = _part(folder, Vector3.new(2.6, 0.18, 0.9), grey),
			right = _part(folder, Vector3.new(2.6, 0.18, 0.9), grey),
			radius = 40 + i * 14,
			height = 30 + (i % 3) * 8,
			phase = i * 1.9,
		})
	end
	return folder
end

local function _animate(now: number): ()
	for _, bird in _birds do
		local angle = now * (14 / bird.radius) + bird.phase
		local at = CENTER
			+ Vector3.new(
				math.cos(angle) * bird.radius,
				bird.height + math.sin(now + bird.phase) * 2,
				math.sin(angle) * bird.radius
			)
		local ahead = Vector3.new(-math.sin(angle), 0, math.cos(angle))
		local frame = CFrame.lookAt(at, at + ahead)
		local flap = math.sin(now * 7 + bird.phase) * 0.55
		bird.body.CFrame = frame
		bird.left.CFrame = frame * CFrame.Angles(0, 0, -flap) * CFrame.new(-1.6, 0, 0)
		bird.right.CFrame = frame * CFrame.Angles(0, 0, flap) * CFrame.new(1.6, 0, 0)
	end
end

local function _near(position: Vector3): boolean
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil
		and root:IsA("BasePart")
		and (root.Position - position).Magnitude < HEAR_RANGE
end

local function _watchCrab(folder: Instance): ()
	folder.ChildRemoved:Connect(function(child: Instance)
		if child.Name == "CrabSlamMark" and child:IsA("BasePart") and _near(child.Position) then
			FeedbackController.playSfx("TITAN_IMPACT")
		elseif child.Name == "SchrottKrabbe" then
			local root = child:IsA("Model") and child.PrimaryPart
			if root and _near(root.Position) then
				FeedbackController.playHypeFanfare()
			end
		end
	end)
	folder.ChildAdded:Connect(function(child: Instance)
		if child.Name == "CrabSlamMark" and child:IsA("BasePart") and _near(child.Position) then
			FeedbackController.playSfx("REACTOR_PULSE")
		end
	end)
end

function HarbourLifeController.init(): ()
	local birds = _buildBirds()
	RunService.RenderStepped:Connect(function()
		local camera = Workspace.CurrentCamera
		local visible = camera ~= nil
			and (camera.CFrame.Position - CENTER).Magnitude < 320
			and Players.LocalPlayer:GetAttribute("LowVfxMode") ~= true
		birds.Parent = if visible then Workspace else nil
		if visible then
			_animate(os.clock())
		end
	end)

	task.spawn(function()
		local folder = Workspace:WaitForChild("HarbourBoss", 60)
		if folder then
			_watchCrab(folder)
		end
	end)
end

return HarbourLifeController
