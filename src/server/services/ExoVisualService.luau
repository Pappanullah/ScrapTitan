--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local EXO_TIER_NAMES: { [number]: string } = {
	[1] = "Rookie Scrap Pack",
	[2] = "Foundry Mk.II Rig",
	[3] = "Plasma Overclock Pack",
	[4] = "Apex Rebirth Overlord",
}

local ExoVisualService = {}

local _initialized = false
local _playerPacks: { [Player]: Model } = {}

local function _findTorsoAnchor(character: Model): BasePart?
	local upperTorso = character:FindFirstChild("UpperTorso")
	if upperTorso and upperTorso:IsA("BasePart") then
		return upperTorso
	end
	local torso = character:FindFirstChild("Torso")
	if torso and torso:IsA("BasePart") then
		return torso
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp
	end
	return nil
end

local function _addExoPart(
	model: Model,
	torso: BasePart,
	name: string,
	size: Vector3,
	offsetCF: CFrame,
	color: Color3,
	material: Enum.Material,
	materialVariant: string?,
	shape: Enum.PartType?,
	transparency: number?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	if materialVariant and materialVariant ~= "" then
		part.MaterialVariant = materialVariant
	end
	if shape then
		part.Shape = shape
	end
	part.Transparency = transparency or 0
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.Anchored = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = torso.CFrame * offsetCF
	part.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = torso
	weld.Part1 = part
	weld.Parent = part

	return part
end

local function _enforcePackPhysics(instance: Instance, torso: BasePart): ()
	if instance:IsA("BasePart") then
		instance.Massless = true
		instance.CanCollide = false
		instance.CanQuery = false
		instance.Anchored = false
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = torso
		weld.Part1 = instance
		weld.Parent = instance
	end
	for _, desc in ipairs(instance:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Massless = true
			desc.CanCollide = false
			desc.CanQuery = false
			desc.Anchored = false
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = torso
			weld.Part1 = desc
			weld.Parent = desc
		end
	end
end

local function _attachThrusterTrail(
	thruster: BasePart,
	colorStart: Color3,
	colorEnd: Color3,
	width: number
): ()
	local topAtt = Instance.new("Attachment")
	topAtt.Name = "TrailTop"
	topAtt.Position = Vector3.new(0, width * 0.5, 0)
	topAtt.Parent = thruster

	local botAtt = Instance.new("Attachment")
	botAtt.Name = "TrailBottom"
	botAtt.Position = Vector3.new(0, -width * 0.5, 0)
	botAtt.Parent = thruster

	local trail = Instance.new("Trail")
	trail.Name = "ExoThrusterTrail"
	trail.Attachment0 = topAtt
	trail.Attachment1 = botAtt
	trail.Color = ColorSequence.new(colorStart, colorEnd)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Lifetime = 0.35
	trail.MinLength = 0.08
	trail.LightEmission = 0.85
	trail.Enabled = false
	trail.Parent = thruster
end

local function _attachTierPackVfx(model: Model, torso: BasePart, tier: number): ()
	local colorSeq = if tier == 1
		then ColorSequence.new(Color3.fromRGB(255, 168, 46), Color3.fromRGB(255, 110, 20))
		elseif tier == 2 then ColorSequence.new(
			Color3.fromRGB(60, 235, 255),
			Color3.fromRGB(20, 140, 255)
		)
		elseif tier == 3 then ColorSequence.new(
			Color3.fromRGB(255, 230, 80),
			Color3.fromRGB(255, 150, 20)
		)
		else ColorSequence.new(Color3.fromRGB(210, 70, 255), Color3.fromRGB(255, 220, 80))
	local anchor = _addExoPart(
		model,
		torso,
		"PackVfxCore",
		Vector3.new(0.28, 0.28, 0.28),
		CFrame.new(0, 0.25, 1.3),
		colorSeq.Keypoints[1].Value,
		Enum.Material.Neon,
		nil,
		Enum.PartType.Ball,
		if tier >= 3 then 0.1 else 1
	)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "PackTierSignature"
	emitter.Color = colorSeq
	emitter.LightEmission = 0.85
	emitter.Rate = 4 + tier * 2
	emitter.Lifetime = NumberRange.new(0.25, 0.45 + tier * 0.08)
	emitter.Speed = NumberRange.new(0.8, 1.8 + tier * 0.4)
	emitter.SpreadAngle = Vector2.new(35, 35)
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.18 + tier * 0.04),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = anchor
	if tier >= 3 then
		_attachThrusterTrail(anchor, colorSeq.Keypoints[1].Value, colorSeq.Keypoints[2].Value, 0.45)
	end
end

local function _buildTier1Pack(model: Model, torso: BasePart): ()
	if AssetRegistry.has("AUSR_rucksack") then
		local packMesh = AssetRegistry.cloneVisual(
			"AUSR_rucksack",
			torso.CFrame * CFrame.new(0, 0.05, 0.88),
			model,
			{
				anchored = false,
				canCollide = false,
				alignBottom = false,
				skipPbrAutoMap = true,
				maxExtent = 2.1,
			}
		)
		if packMesh then
			_enforcePackPhysics(packMesh, torso)
			_attachTierPackVfx(model, torso, 1)
			return
		end
	end
	local steel = Color3.fromRGB(78, 86, 98)
	local darkTrim = Color3.fromRGB(44, 48, 56)
	local amber = Color3.fromRGB(255, 165, 42)

	-- Compact steel pack
	_addExoPart(
		model,
		torso,
		"MainPack",
		Vector3.new(1.15, 1.35, 0.55),
		CFrame.new(0, 0.05, 0.72),
		steel,
		Enum.Material.Metal,
		"ScrapGunmetal"
	)
	_addExoPart(
		model,
		torso,
		"PackLatchPlate",
		Vector3.new(0.86, 0.95, 0.14),
		CFrame.new(0, 0.05, 1.02),
		darkTrim,
		Enum.Material.Metal,
		"ScrapGunmetal"
	)
	-- Amber status bar
	_addExoPart(
		model,
		torso,
		"AmberStatusBar",
		Vector3.new(0.68, 0.16, 0.12),
		CFrame.new(0, 0.36, 1.08),
		amber,
		Enum.Material.Neon
	)
	-- Exhaust pipe
	_addExoPart(
		model,
		torso,
		"ExhaustPipe",
		Vector3.new(0.95, 0.24, 0.24),
		CFrame.new(0.42, 0.62, 0.78) * CFrame.Angles(0, 0, math.rad(90)),
		darkTrim,
		Enum.Material.Metal,
		nil,
		Enum.PartType.Cylinder
	)
	_addExoPart(
		model,
		torso,
		"ExhaustTip",
		Vector3.new(0.28, 0.28, 0.12),
		CFrame.new(0.42, 1.1, 0.78) * CFrame.Angles(math.rad(90), 0, 0),
		amber,
		Enum.Material.Neon
	)
end

local function _buildTier2Pack(model: Model, torso: BasePart): ()
	if AssetRegistry.has("AUSR_rucksack2") then
		local packMesh = AssetRegistry.cloneVisual(
			"AUSR_rucksack2",
			torso.CFrame * CFrame.new(0, 0.08, 0.9),
			model,
			{
				anchored = false,
				canCollide = false,
				alignBottom = false,
				skipPbrAutoMap = true,
				maxExtent = 2.4,
			}
		)
		if packMesh then
			_enforcePackPhysics(packMesh, torso)
			_attachTierPackVfx(model, torso, 2)
			return
		end
	end
	local gunmetal = Color3.fromRGB(60, 68, 80)
	local chrome = Color3.fromRGB(165, 175, 190)
	local coolingOrange = Color3.fromRGB(255, 125, 32)

	_addExoPart(
		model,
		torso,
		"FoundryChassis",
		Vector3.new(1.35, 1.55, 0.66),
		CFrame.new(0, 0.08, 0.76),
		gunmetal,
		Enum.Material.Metal,
		"ScrapGunmetal"
	)

	-- Twin hydraulic cylinders
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_addExoPart(
			model,
			torso,
			"HydraulicCylinder_" .. tag,
			Vector3.new(1.45, 0.32, 0.32),
			CFrame.new(side * 0.72, 0.12, 0.76) * CFrame.Angles(0, 0, math.rad(90)),
			chrome,
			Enum.Material.Metal,
			nil,
			Enum.PartType.Cylinder
		)
		-- Beveled ScrapGunmetal / ScrapHazardStripes plates
		_addExoPart(
			model,
			torso,
			"BeveledGunmetalPlate_" .. tag,
			Vector3.new(0.42, 1.15, 0.16),
			CFrame.new(side * 0.44, 0.08, 1.12) * CFrame.Angles(0, math.rad(side * -14), 0),
			gunmetal,
			Enum.Material.Metal,
			"ScrapGunmetal"
		)
		_addExoPart(
			model,
			torso,
			"HazardArmorPlate_" .. tag,
			Vector3.new(0.48, 0.44, 0.18),
			CFrame.new(side * 0.68, 0.78, 0.8)
				* CFrame.Angles(math.rad(-20), 0, math.rad(side * 16)),
			Color3.fromRGB(235, 180, 42),
			Enum.Material.Metal,
			"ScrapHazardStripes"
		)
	end

	-- Orange cooling fins
	for i = 1, 3 do
		_addExoPart(
			model,
			torso,
			"CoolingFin_" .. tostring(i),
			Vector3.new(0.76, 0.12, 0.18),
			CFrame.new(0, -0.22 + (i - 1) * 0.28, 1.15),
			coolingOrange,
			Enum.Material.Neon
		)
	end
end

local function _buildTier3Pack(model: Model, torso: BasePart): ()
	if AssetRegistry.has("AUSR_rucksack3") then
		local packMesh = AssetRegistry.cloneVisual(
			"AUSR_rucksack3",
			torso.CFrame * CFrame.new(0, 0.1, 0.92),
			model,
			{
				anchored = false,
				canCollide = false,
				alignBottom = false,
				skipPbrAutoMap = true,
				maxExtent = 2.6,
			}
		)
		if packMesh then
			_enforcePackPhysics(packMesh, torso)
			_attachTierPackVfx(model, torso, 3)
			return
		end
	end
	local darkAlloy = Color3.fromRGB(36, 44, 58)
	local plasmaCyan = Color3.fromRGB(0, 235, 255)
	local deepCyan = Color3.fromRGB(0, 115, 255)

	local core = _addExoPart(
		model,
		torso,
		"PlasmaPackCore",
		Vector3.new(1.42, 1.62, 0.7),
		CFrame.new(0, 0.1, 0.78),
		darkAlloy,
		Enum.Material.Metal,
		"ScrapGunmetal"
	)

	-- Cyan capacitor rings
	for i = 1, 3 do
		_addExoPart(
			model,
			torso,
			"CapacitorRing_" .. tostring(i),
			Vector3.new(0.95, 0.16, 0.22),
			CFrame.new(0, -0.32 + (i - 1) * 0.42, 1.16),
			plasmaCyan,
			Enum.Material.Neon
		)
	end

	local light = Instance.new("PointLight")
	light.Name = "PlasmaPackLight"
	light.Color = plasmaCyan
	light.Range = 10
	light.Brightness = 1.6
	light.Parent = core

	-- Twin plasma thrusters with cyan Trail attachments
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_addExoPart(
			model,
			torso,
			"ThrusterPod_" .. tag,
			Vector3.new(0.42, 0.95, 0.42),
			CFrame.new(side * 0.78, 0.12, 0.82)
				* CFrame.Angles(math.rad(-12), 0, math.rad(side * 8)),
			darkAlloy,
			Enum.Material.Metal,
			"ScrapGunmetal"
		)
		local nozzle = _addExoPart(
			model,
			torso,
			"PlasmaThruster_" .. tag,
			Vector3.new(0.32, 0.24, 0.32),
			CFrame.new(side * 0.82, -0.38, 0.9),
			plasmaCyan,
			Enum.Material.Neon
		)
		_attachThrusterTrail(nozzle, plasmaCyan, deepCyan, 0.28)
	end
end

local function _buildTier4Pack(model: Model, torso: BasePart): ()
	if AssetRegistry.has("AUSR_rucksack4") then
		local packMesh = AssetRegistry.cloneVisual(
			"AUSR_rucksack4",
			torso.CFrame * CFrame.new(0, 0.12, 0.94),
			model,
			{
				anchored = false,
				canCollide = false,
				alignBottom = false,
				skipPbrAutoMap = true,
				maxExtent = 2.8,
			}
		)
		if packMesh then
			_enforcePackPhysics(packMesh, torso)
			_attachTierPackVfx(model, torso, 4)
			return
		end
	end
	local obsidian = Color3.fromRGB(28, 24, 44)
	local gold = Color3.fromRGB(255, 208, 64)
	local magenta = Color3.fromRGB(220, 60, 255)

	_addExoPart(
		model,
		torso,
		"ApexReactorChassis",
		Vector3.new(1.5, 1.72, 0.74),
		CFrame.new(0, 0.12, 0.8),
		obsidian,
		Enum.Material.Metal,
		"ScrapGunmetal"
	)

	-- Central glowing reactor halo
	local haloCore = _addExoPart(
		model,
		torso,
		"ApexReactorCore",
		Vector3.new(0.68, 0.68, 0.36),
		CFrame.new(0, 0.2, 1.18),
		gold,
		Enum.Material.Neon,
		nil,
		Enum.PartType.Ball
	)
	local haloLight = Instance.new("PointLight")
	haloLight.Name = "ApexHaloLight"
	haloLight.Color = gold
	haloLight.Range = 13
	haloLight.Brightness = 2.0
	haloLight.Parent = haloCore

	for i = 1, 4 do
		local angle = ((i - 1) / 4) * math.pi * 2 + math.pi * 0.25
		_addExoPart(
			model,
			torso,
			"ReactorHaloSeg_" .. tostring(i),
			Vector3.new(0.46, 0.12, 0.14),
			CFrame.new(math.cos(angle) * 0.44, 0.2 + math.sin(angle) * 0.44, 1.2)
				* CFrame.Angles(0, 0, angle + math.pi * 0.5),
			magenta,
			Enum.Material.Neon
		)
	end

	-- Subtle prestige sparks
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "ApexPrestigeSparks"
	sparks.Color = ColorSequence.new(gold, magenta)
	sparks.Size = NumberSequence.new(0.14, 0)
	sparks.Transparency = NumberSequence.new(0.15, 1)
	sparks.Lifetime = NumberRange.new(0.45, 0.85)
	sparks.Rate = 10
	sparks.Speed = NumberRange.new(1.2, 2.8)
	sparks.SpreadAngle = Vector2.new(35, 35)
	sparks.Parent = haloCore

	-- Gold-magenta energy wing struts + thrusters
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_addExoPart(
			model,
			torso,
			"ApexWingStrut_" .. tag,
			Vector3.new(1.25, 0.22, 0.16),
			CFrame.new(side * 1.18, 0.58, 0.96)
				* CFrame.Angles(0, math.rad(side * -18), math.rad(side * 24)),
			gold,
			Enum.Material.Metal
		)
		_addExoPart(
			model,
			torso,
			"ApexEnergyWing_" .. tag,
			Vector3.new(1.38, 0.34, 0.08),
			CFrame.new(side * 1.32, 0.72, 1.04)
				* CFrame.Angles(0, math.rad(side * -18), math.rad(side * 28)),
			magenta,
			Enum.Material.Neon,
			nil,
			nil,
			0.18
		)
		local nozzle = _addExoPart(
			model,
			torso,
			"ApexThruster_" .. tag,
			Vector3.new(0.36, 0.26, 0.36),
			CFrame.new(side * 0.78, -0.44, 0.92),
			gold,
			Enum.Material.Neon
		)
		_attachThrusterTrail(nozzle, gold, magenta, 0.32)
	end

	-- Optional Studio-imported Blender asset accent
	local optionalMesh = AssetRegistry.cloneVisual(
		"ApexExoPackUnit",
		torso.CFrame * CFrame.new(0, 0.1, 0.82),
		model,
		{ anchored = false, canCollide = false }
	)
	if optionalMesh then
		_enforcePackPhysics(optionalMesh, torso)
	end
end

function ExoVisualService.getExoTier(player: Player): number
	local forced = player:GetAttribute("ForceExoTier")
	if typeof(forced) == "number" and forced >= 1 then
		return math.clamp(math.floor(forced), 1, 4)
	end

	local session = PlayerDataService.get(player)
	if not session then
		local activeAttr = player:GetAttribute("ActiveExoTier")
		if typeof(activeAttr) == "number" and activeAttr >= 1 then
			return math.clamp(math.floor(activeAttr), 1, 4)
		end
		return 1
	end

	local cutterPower = session.upgrades.CutterPower or 1
	local carryCapacity = session.upgrades.CarryCapacity or 1
	local rebirths = session.profile.rebirths or 0
	local cash = session.cash or 0

	local upgradeScore = math.max(0, cutterPower - 1) + math.max(0, carryCapacity - 1)
	local cashBonus = if cash >= 25000
		then 4
		elseif cash >= 5000 then 3
		elseif cash >= 1000 then 2
		elseif cash >= 250 then 1
		else 0

	local score = upgradeScore + (rebirths * 6) + cashBonus
	if score >= 12 or rebirths >= 2 then
		return 4
	elseif score >= 7 or rebirths >= 1 then
		return 3
	elseif score >= 3 then
		return 2
	end
	return 1
end

local function _clearPack(player: Player): ()
	local existing = _playerPacks[player]
	if existing then
		existing:Destroy()
		_playerPacks[player] = nil
	end
	local character = player.Character
	if character then
		local leftover = character:FindFirstChild("EquippedExoPack")
		if leftover then
			leftover:Destroy()
		end
	end
end

function ExoVisualService.refreshPlayerExo(player: Player): ()
	if not player.Parent then
		_clearPack(player)
		return
	end

	local tier = ExoVisualService.getExoTier(player)
	player:SetAttribute("ActiveExoTier", tier)

	local character = player.Character
	if not character then
		return
	end

	local torso = _findTorsoAnchor(character)
	if not torso then
		return
	end

	_clearPack(player)

	local model = Instance.new("Model")
	model.Name = "EquippedExoPack"
	model:SetAttribute("ExoTier", tier)
	model:SetAttribute("ExoName", EXO_TIER_NAMES[tier] or EXO_TIER_NAMES[1])

	if tier == 1 then
		_buildTier1Pack(model, torso)
	elseif tier == 2 then
		_buildTier2Pack(model, torso)
	elseif tier == 3 then
		_buildTier3Pack(model, torso)
	else
		_buildTier4Pack(model, torso)
	end

	model.Parent = character
	_playerPacks[player] = model
end

function ExoVisualService.setPreviewExoTierForTest(player: Player, tier: number?): ()
	if tier == nil or tier <= 0 then
		player:SetAttribute("ForceExoTier", nil)
	else
		local clamped = math.clamp(math.floor(tier), 1, 4)
		player:SetAttribute("ForceExoTier", clamped)
		player:SetAttribute("ActiveExoTier", clamped)
	end
	ExoVisualService.refreshPlayerExo(player)
end

local function _bindPlayer(player: Player): ()
	player.CharacterAdded:Connect(function()
		_clearPack(player)
		task.defer(function()
			ExoVisualService.refreshPlayerExo(player)
		end)
	end)
	if player.Character then
		task.defer(function()
			ExoVisualService.refreshPlayerExo(player)
		end)
	else
		player:SetAttribute("ActiveExoTier", ExoVisualService.getExoTier(player))
	end
end

function ExoVisualService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	Players.PlayerAdded:Connect(_bindPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		_clearPack(player)
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		_bindPlayer(player)
	end
end

return ExoVisualService
