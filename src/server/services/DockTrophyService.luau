--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local DockTrophyService = {}
local _trophyFolder: Folder? = nil

local function _getDockCFrame(dockIndex: number): CFrame
	local angle = ((dockIndex - 1) / TitanConfig.DOCK_COUNT) * math.pi * 2
	local pos = Vector3.new(
		math.cos(angle) * TitanConfig.DOCK_RADIUS,
		TitanConfig.DOCK_HEIGHT - 0.5,
		math.sin(angle) * TitanConfig.DOCK_RADIUS
	)
	return CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
end

local function _getTierVisuals(rebirths: number): (Color3, Enum.Material, Color3)
	if rebirths >= 8 then
		return Color3.fromRGB(35, 22, 55), Enum.Material.Metal, Color3.fromRGB(180, 76, 255)
	elseif rebirths >= 5 then
		return Color3.fromRGB(70, 56, 20), Enum.Material.Metal, Color3.fromRGB(255, 215, 0)
	elseif rebirths >= 3 then
		return Color3.fromRGB(26, 48, 62), Enum.Material.Metal, Color3.fromRGB(0, 216, 255)
	end
	return Color3.fromRGB(58, 46, 36), Enum.Material.CorrodedMetal, Color3.fromRGB(215, 130, 45)
end

local function _ensureFolder(): Folder
	if _trophyFolder and _trophyFolder.Parent then
		return _trophyFolder
	end
	local existing = Workspace:FindFirstChild("DockTrophies")
	if existing and existing:IsA("Folder") then
		_trophyFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "DockTrophies"
	folder.Parent = Workspace
	_trophyFolder = folder
	return folder
end

local function _makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = true
	part.CanCollide = false
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

function DockTrophyService.clearDock(dockIndex: number): ()
	local folder = _ensureFolder()
	local old = folder:FindFirstChild("Trophy_" .. tostring(dockIndex))
	if old then
		old:Destroy()
	end
end

function DockTrophyService.refreshTrophy(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session or session.dockIndex <= 0 then
		return
	end

	local dockIndex = session.dockIndex
	local rebirths = PlayerDataService.getRebirths(player)
	DockTrophyService.clearDock(dockIndex)

	local folder = _ensureFolder()
	local model = Instance.new("Model")
	model.Name = "Trophy_" .. tostring(dockIndex)

	local dockCF = _getDockCFrame(dockIndex)
	local baseCF = dockCF * CFrame.new(8.5, 0.8, 3.5)

	local ped = _makePart(
		model,
		"Pedestal",
		Vector3.new(3.8, 1.0, 3.8),
		baseCF,
		Color3.fromRGB(34, 38, 46),
		Enum.Material.DiamondPlate
	)
	ped.CanCollide = true

	local trimColor = if rebirths > 0 then Color3.fromRGB(255, 200, 60) else Color3.fromRGB(90, 96, 110)
	_makePart(
		model,
		"PedestalTrim",
		Vector3.new(4.0, 0.2, 4.0),
		baseCF * CFrame.new(0, 0.5, 0),
		trimColor,
		Enum.Material.Neon
	)

	if rebirths > 0 then
		local scale = 0.55 + (rebirths * 0.08)
		local bodyColor, bodyMat, glowColor = _getTierVisuals(rebirths)
		local standCF = baseCF * CFrame.new(0, 0.6, 0)

		-- Beine
		_makePart(model, "LeftLeg", Vector3.new(0.7, 1.8, 0.7) * scale, standCF * CFrame.new(-0.55 * scale, 0.9 * scale, 0), bodyColor, bodyMat)
		_makePart(model, "RightLeg", Vector3.new(0.7, 1.8, 0.7) * scale, standCF * CFrame.new(0.55 * scale, 0.9 * scale, 0), bodyColor, bodyMat)

		-- Torso & Kern
		local torso = _makePart(model, "Torso", Vector3.new(1.8, 2.0, 1.1) * scale, standCF * CFrame.new(0, 2.7 * scale, 0), bodyColor, bodyMat)
		local core = _makePart(model, "ChestCore", Vector3.new(0.7, 0.7, 0.3) * scale, standCF * CFrame.new(0, 2.8 * scale, -0.52 * scale), glowColor, Enum.Material.Neon)
		core.Shape = Enum.PartType.Ball

		-- Schultern & Arme
		_makePart(model, "LeftArm", Vector3.new(0.65, 1.9, 0.65) * scale, standCF * CFrame.new(-1.35 * scale, 2.75 * scale, 0), bodyColor, bodyMat)
		_makePart(model, "RightArm", Vector3.new(0.65, 1.9, 0.65) * scale, standCF * CFrame.new(1.35 * scale, 2.75 * scale, 0), bodyColor, bodyMat)

		-- Kopf & Visier
		local head = _makePart(model, "Head", Vector3.new(1.0, 0.95, 1.0) * scale, standCF * CFrame.new(0, 4.25 * scale, 0), bodyColor, bodyMat)
		_makePart(model, "Visor", Vector3.new(0.85, 0.25, 0.2) * scale, standCF * CFrame.new(0, 4.3 * scale, -0.48 * scale), glowColor, Enum.Material.Neon)

		if rebirths >= 5 then
			local light = Instance.new("PointLight")
			light.Color = glowColor
			light.Range = 14
			light.Brightness = 1.6
			light.Parent = torso
		end

		if rebirths >= 8 then
			_makePart(model, "ShoulderSpikeL", Vector3.new(0.45, 0.9, 0.45) * scale, standCF * CFrame.new(-1.45 * scale, 4.0 * scale, 0) * CFrame.Angles(0, 0, math.rad(20)), glowColor, Enum.Material.Neon)
			_makePart(model, "ShoulderSpikeR", Vector3.new(0.45, 0.9, 0.45) * scale, standCF * CFrame.new(1.45 * scale, 4.0 * scale, 0) * CFrame.Angles(0, 0, math.rad(-20)), glowColor, Enum.Material.Neon)

			local emitter = Instance.new("ParticleEmitter")
			emitter.Color = ColorSequence.new(glowColor)
			emitter.Size = NumberSequence.new(0.25, 0)
			emitter.Lifetime = NumberRange.new(0.8, 1.4)
			emitter.Rate = 12
			emitter.Speed = NumberRange.new(1.5, 3)
			emitter.Parent = core
		end

		local bbg = Instance.new("BillboardGui")
		bbg.Size = UDim2.fromOffset(190, 42)
		bbg.StudsOffset = Vector3.new(0, 1.6 * scale, 0)
		bbg.AlwaysOnTop = false
		bbg.MaxDistance = 85
		bbg.Parent = head

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.TextColor3 = glowColor
		lbl.TextStrokeTransparency = 0.2
		lbl.Text = string.format("%s\n%s", player.Name, SkillTreeConfig.getRankLabel(rebirths))
		lbl.Parent = bbg
	end

	model.Parent = folder
end

function DockTrophyService.init(): ()
	_ensureFolder()
end

return DockTrophyService
