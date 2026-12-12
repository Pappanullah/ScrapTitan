--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local ToolTiers = require(Shared:WaitForChild("config"):WaitForChild("ToolTiers"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local ToolVisualService = {}

local EXO_TIER_PALETTE: { [number]: { accent: Color3, beam: Color3 } } = {
	[1] = {
		accent = Color3.fromRGB(255, 165, 42),
		beam = Color3.fromRGB(255, 145, 42),
	},
	[2] = {
		accent = Color3.fromRGB(255, 125, 32),
		beam = Color3.fromRGB(255, 160, 48),
	},
	[3] = {
		accent = Color3.fromRGB(0, 235, 255),
		beam = Color3.fromRGB(0, 235, 255),
	},
	[4] = {
		accent = Color3.fromRGB(255, 208, 64),
		beam = Color3.fromRGB(220, 60, 255),
	},
}

local function _addToolPart(
	model: Model,
	hand: BasePart,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material
): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.CanCollide = false
	p.CanQuery = false
	p.Massless = true
	p.CFrame = hand.CFrame * offset
	p.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hand
	weld.Part1 = p
	weld.Parent = p
	return p
end

function ToolVisualService.refreshTool(player: Player): ()
	local character = player.Character
	if not character then
		return
	end

	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end

	local existing = character:FindFirstChild("EquippedCutter")
	if existing then
		existing:Destroy()
	end
	if FeatureFlags.NEW_CUT then
		return -- nur noch ein Werkzeug: ExoCutterVisualService
	end

	local cutterLevel = PlayerDataService.getUpgradeLevel(player, "CutterPower")
	local tierDef = ToolTiers.getForLevel(cutterLevel)

	local exoAttr = player:GetAttribute("ActiveExoTier")
	local exoTier = if typeof(exoAttr) == "number" and exoAttr >= 1
		then math.clamp(math.floor(exoAttr), 1, 4)
		else 0
	local exoPalette = if exoTier >= 1 then EXO_TIER_PALETTE[exoTier] else nil
	local accentColor = if exoPalette then exoPalette.accent else tierDef.accentColor
	local beamColor = if exoPalette then exoPalette.beam else tierDef.beamColor

	local model = Instance.new("Model")
	model.Name = "EquippedCutter"
	model:SetAttribute("ToolTier", tierDef.tier)
	model:SetAttribute("ToolName", tierDef.name)
	if exoTier >= 1 then
		model:SetAttribute("ExoTier", exoTier)
	end
	model.Parent = character

	-- Basis-Ausrichtung: zeigt nach vorne (-Z relativ zur Hand)
	local baseOffset = CFrame.new(0, -0.25, -0.45)

	local cutterAssetName = if tierDef.tier == 1
		then AssetRegistry.NAMES.Cutter_T1_RustTorch
		elseif tierDef.tier == 3 then AssetRegistry.NAMES.Cutter_T3_LaserLance
		elseif tierDef.tier == 5 then AssetRegistry.NAMES.Cutter_T5_AbyssalReaper
		else AssetRegistry.NAMES.PlasmaCutterTool

	local meshAttached = AssetRegistry.attachToHand(cutterAssetName, hand, baseOffset, model)
	local auraTarget: BasePart? = nil

	if not meshAttached then
		-- Griff
		_addToolPart(
			model,
			hand,
			"Grip",
			Vector3.new(0.28, 0.75, 0.32),
			baseOffset * CFrame.new(0, -0.1, 0.45),
			Color3.fromRGB(32, 35, 42),
			Enum.Material.SmoothPlastic
		)

		-- Haupt-Gehäuse
		_addToolPart(
			model,
			hand,
			"Chassis",
			Vector3.new(0.42, 0.48, 1.3),
			baseOffset * CFrame.new(0, 0.25, 0),
			tierDef.bodyColor,
			Enum.Material.Metal
		)

		-- Leuchtende Energiezelle
		auraTarget = _addToolPart(
			model,
			hand,
			"EnergyCell",
			Vector3.new(0.46, 0.26, 0.65),
			baseOffset * CFrame.new(0, 0.34, 0.1),
			accentColor,
			Enum.Material.Neon
		)

		-- Lauf / Barrel
		local barrelZ = -(0.65 + tierDef.barrelLength * 0.5)
		_addToolPart(
			model,
			hand,
			"Barrel",
			Vector3.new(0.24, 0.24, tierDef.barrelLength),
			baseOffset * CFrame.new(0, 0.24, barrelZ),
			Color3.fromRGB(68, 74, 84),
			Enum.Material.Metal
		)

		-- Optionale Kryo-Ringe (Tier 4+)
		if tierDef.hasCryoRings then
			for i = 1, 2 do
				_addToolPart(
					model,
					hand,
					"CryoRing_" .. tostring(i),
					Vector3.new(0.36, 0.36, 0.14),
					baseOffset * CFrame.new(0, 0.24, barrelZ + (i - 1.5) * 0.65),
					accentColor,
					Enum.Material.Neon
				)
			end
		end

		-- Optionale schwebende Seitenklingen (Tier 5)
		if tierDef.hasSideBlades then
			for _, sx in ipairs({ -0.32, 0.32 }) do
				_addToolPart(
					model,
					hand,
					"SideBlade",
					Vector3.new(0.08, 0.22, 1.25),
					baseOffset * CFrame.new(sx, 0.24, barrelZ - 0.1),
					accentColor,
					Enum.Material.Neon
				)
			end
		end
	end

	-- Glühende Düsenspitze + NozzleAttachment für Plasma-Beam
	local nozzleTip = _addToolPart(
		model,
		hand,
		"NozzleTip",
		Vector3.new(0.2, 0.2, 0.26),
		baseOffset * CFrame.new(0, 0.24, -(0.65 + tierDef.barrelLength + 0.1)),
		beamColor,
		Enum.Material.Neon
	)

	-- Rebirth-Aura auf dem Cutter (ab Lizenz I Gold, ab Lizenz V Abyssal-Violett)
	local rebirths = PlayerDataService.getRebirths(player)
	if rebirths >= 1 then
		local auraColor = if rebirths >= 5
			then Color3.fromRGB(185, 85, 255)
			else Color3.fromRGB(255, 215, 70)
		local aura = Instance.new("ParticleEmitter")
		aura.Name = "RebirthCutterAura"
		aura.Color = ColorSequence.new(auraColor)
		aura.Size = NumberSequence.new(0.22, 0)
		aura.Transparency = NumberSequence.new(0.25, 1)
		aura.Lifetime = NumberRange.new(0.45, 0.85)
		aura.Rate = if rebirths >= 5 then 18 else 11
		aura.Speed = NumberRange.new(1, 2.5)
		aura.Parent = auraTarget or nozzleTip
	end

	local att = Instance.new("Attachment")
	att.Name = "NozzleAttachment"
	att.Position = Vector3.new(0, 0, -0.14)
	att.Parent = nozzleTip

	local light = Instance.new("PointLight")
	light.Color = beamColor
	light.Range = 8
	light.Brightness = 1.2
	light.Parent = nozzleTip
end

local function _bindPlayer(player: Player): ()
	player.CharacterAdded:Connect(function()
		task.defer(function()
			ToolVisualService.refreshTool(player)
		end)
	end)
	player:GetAttributeChangedSignal("ActiveExoTier"):Connect(function()
		if player.Character then
			task.defer(function()
				ToolVisualService.refreshTool(player)
			end)
		end
	end)
	if player.Character then
		task.defer(function()
			ToolVisualService.refreshTool(player)
		end)
	end
end

function ToolVisualService.init(): ()
	Players.PlayerAdded:Connect(_bindPlayer)

	for _, player in ipairs(Players:GetPlayers()) do
		_bindPlayer(player)
	end
end

return ToolVisualService
