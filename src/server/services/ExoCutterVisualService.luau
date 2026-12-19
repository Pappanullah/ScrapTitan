--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

export type ExoCutterTierDef = {
	tier: number,
	name: string,
	bodyColor: Color3,
	accentColor: Color3,
	beamColor: Color3,
	dualEmitter: boolean,
	hasEnergyCoil: boolean,
	hasRotatingCore: boolean,
}

local TIER_DEFS: { [number]: ExoCutterTierDef } = {
	[1] = {
		tier = 1,
		name = "Industrial Torch",
		bodyColor = Color3.fromRGB(64, 68, 76),
		accentColor = Color3.fromRGB(255, 168, 46),
		beamColor = Color3.fromRGB(255, 148, 38),
		dualEmitter = false,
		hasEnergyCoil = false,
		hasRotatingCore = false,
	},
	[2] = {
		tier = 2,
		name = "Foundry Plasma Saw",
		bodyColor = Color3.fromRGB(78, 84, 96),
		accentColor = Color3.fromRGB(255, 132, 34),
		beamColor = Color3.fromRGB(255, 198, 62),
		dualEmitter = true,
		hasEnergyCoil = false,
		hasRotatingCore = false,
	},
	[3] = {
		tier = 3,
		name = "Cryo-Arc Lance",
		bodyColor = Color3.fromRGB(52, 68, 86),
		accentColor = Color3.fromRGB(0, 235, 255),
		beamColor = Color3.fromRGB(80, 245, 255),
		dualEmitter = true,
		hasEnergyCoil = true,
		hasRotatingCore = false,
	},
	[4] = {
		tier = 4,
		name = "Apex Solar Slicer",
		bodyColor = Color3.fromRGB(36, 34, 46),
		accentColor = Color3.fromRGB(255, 208, 64),
		beamColor = Color3.fromRGB(224, 64, 255),
		dualEmitter = true,
		hasEnergyCoil = true,
		hasRotatingCore = true,
	},
}

local ExoCutterVisualService = {}

local _initialized = false
local _playerTroves: { [Player]: Trove.Trove } = {}
local _charTroves: { [Player]: Trove.Trove } = {}

local function _resolveTierFromCutterPower(player: Player): number
	local level = 1
	local ok, dataLevel = pcall(function()
		return PlayerDataService.getUpgradeLevel(player, "CutterPower")
	end)
	if ok and type(dataLevel) == "number" then
		level = math.max(level, math.floor(dataLevel))
	end

	local attrLevel = player:GetAttribute("CutterPower")
	if typeof(attrLevel) == "number" then
		level = math.max(level, math.floor(attrLevel))
	end

	if level >= 7 then
		return 4
	elseif level >= 5 then
		return 3
	elseif level >= 3 then
		return 2
	end
	return 1
end

local function _findHandAnchor(character: Model): BasePart?
	local rightHand = character:FindFirstChild("RightHand")
	if rightHand and rightHand:IsA("BasePart") then
		return rightHand
	end
	local rightArm = character:FindFirstChild("Right Arm")
	if rightArm and rightArm:IsA("BasePart") then
		return rightArm
	end
	return nil
end

local function _weldPartToHand(part: BasePart, hand: BasePart): ()
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.Massless = true

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hand
	weld.Part1 = part
	weld.Parent = part
end

local function _addProceduralPart(
	model: Model,
	hand: BasePart,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	if shape then
		part.Shape = shape
	end
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = hand.CFrame * offset
	part.Parent = model

	_weldPartToHand(part, hand)
	return part
end

local function _configureClonedRig(
	root: Instance,
	hand: BasePart,
	tierDef: ExoCutterTierDef
): BasePart?
	local anchorPart: BasePart? = nil
	if root:IsA("BasePart") then
		_weldPartToHand(root, hand)
		anchorPart = root
	end
	for _, desc in ipairs(root:GetDescendants()) do
		if desc:IsA("BasePart") then
			_weldPartToHand(desc, hand)
			if not anchorPart or desc.Name:lower():find("nozzle") then
				anchorPart = desc
			end
			if desc.Material == Enum.Material.Neon then
				desc.Color = tierDef.accentColor
			end
		end
	end
	return anchorPart
end

local function _buildTierAccents(
	model: Model,
	hand: BasePart,
	baseOffset: CFrame,
	tierDef: ExoCutterTierDef,
	charTrove: Trove.Trove
): ()
	if tierDef.dualEmitter then
		for _, sideX in ipairs({ -0.22, 0.22 }) do
			_addProceduralPart(
				model,
				hand,
				"DualEmitterGlow",
				Vector3.new(0.11, 0.14, 0.72),
				baseOffset * CFrame.new(sideX, 0.18, -0.58),
				tierDef.beamColor,
				Enum.Material.Neon,
				nil
			)
		end
	end

	if tierDef.hasEnergyCoil then
		for i = 1, 3 do
			_addProceduralPart(
				model,
				hand,
				"EnergyCoil_" .. tostring(i),
				Vector3.new(0.42, 0.42, 0.1),
				baseOffset * CFrame.new(0, 0.2, -0.35 - (i - 1) * 0.26),
				tierDef.accentColor,
				Enum.Material.Neon,
				Enum.PartType.Cylinder
			)
		end
	end

	if tierDef.hasRotatingCore then
		local coreRing = Instance.new("Part")
		coreRing.Name = "ApexRotatingCoreRing"
		coreRing.Shape = Enum.PartType.Cylinder
		coreRing.Size = Vector3.new(0.14, 0.62, 0.62)
		coreRing.Color = tierDef.beamColor
		coreRing.Material = Enum.Material.Neon
		coreRing.Anchored = false
		coreRing.CanCollide = false
		coreRing.CanQuery = false
		coreRing.Massless = true
		coreRing.CFrame = hand.CFrame * baseOffset * CFrame.new(0, 0.24, -0.22)
		coreRing.Parent = model

		local motor = Instance.new("Motor6D")
		motor.Name = "CoreRingMotor"
		motor.Part0 = hand
		motor.Part1 = coreRing
		motor.C0 = baseOffset * CFrame.new(0, 0.24, -0.22)
		motor.C1 = CFrame.new()
		motor.Parent = coreRing

		local spinTween = TweenService:Create(
			motor,
			TweenInfo.new(1.6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
			{ C1 = CFrame.Angles(0, 0, math.pi * 2) }
		)
		spinTween:Play()
		charTrove:Add(function()
			spinTween:Cancel()
		end)
	end
end

local function _cleanCharacterVisual(player: Player): ()
	local existingTrove = _charTroves[player]
	if existingTrove then
		existingTrove:Clean()
		_charTroves[player] = nil
	end
end

-- O76 Paket C: grosses, buntes Schneidwerkzeug. Lauf zeigt entlang des Arms nach vorn.
local TOOL_SCALE = 1.4

local function _buildChunkyCutter(model: Model, hand: BasePart, tierDef: ExoCutterTierDef): ()
	local grip = CFrame.new(0, -0.2, 0)
	local axis = Vector3.new(0, -1, -0.35).Unit
	local barrel = grip * CFrame.lookAt(Vector3.zero, axis)
	local cutterAsset = "WERK_cutter" .. tostring(math.clamp(tierDef.tier, 1, 4))
	if AssetRegistry.has(cutterAsset) then
		local cutterMesh = AssetRegistry.cloneVisual(
			cutterAsset,
			hand.CFrame * barrel * CFrame.new(0, 0.05, -0.9),
			model,
			{
				anchored = false,
				canCollide = false,
				alignBottom = false,
				skipPbrAutoMap = true,
				maxExtent = 3.2,
			}
		)
		if cutterMesh then
			if cutterMesh:IsA("BasePart") then
				_weldPartToHand(cutterMesh, hand)
			else
				for _, desc in ipairs(cutterMesh:GetDescendants()) do
					if desc:IsA("BasePart") then
						_weldPartToHand(desc, hand)
					end
				end
			end
			local tip = _addProceduralPart(
				model,
				hand,
				"Tip",
				Vector3.new(0.28, 0.28, 0.28),
				barrel * CFrame.new(0, 0.08, -2.55),
				tierDef.beamColor,
				Enum.Material.Neon,
				Enum.PartType.Ball
			)
			local att = Instance.new("Attachment")
			att.Name = "CutterNozzleAttachment"
			att.Parent = tip
			local light = Instance.new("PointLight")
			light.Name = "ExoCutterGlow"
			light.Color = tierDef.beamColor
			light.Range = 5 + tierDef.tier * 1.5
			light.Brightness = 0.5 + tierDef.tier * 0.25
			light.Parent = tip
			-- O83: Stufenweise eskalierende Cutter-Signatur (T1..T4)
			local sparkColor = if tierDef.tier == 1
				then ColorSequence.new(Color3.fromRGB(255, 168, 46), Color3.fromRGB(255, 110, 20))
				elseif tierDef.tier == 2 then ColorSequence.new(
					Color3.fromRGB(60, 235, 255),
					Color3.fromRGB(20, 140, 255)
				)
				elseif tierDef.tier == 3 then ColorSequence.new(
					Color3.fromRGB(255, 230, 80),
					Color3.fromRGB(255, 150, 20)
				)
				else ColorSequence.new(
					Color3.fromRGB(210, 70, 255),
					Color3.fromRGB(255, 220, 80)
				)
			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = "CutterTierSparks"
			emitter.Color = sparkColor
			emitter.LightEmission = 0.9
			emitter.Rate = 4 + tierDef.tier * 2
			emitter.Lifetime = NumberRange.new(0.18, 0.35 + tierDef.tier * 0.05)
			emitter.Speed = NumberRange.new(1.2, 2.5 + tierDef.tier * 0.6)
			emitter.SpreadAngle = Vector2.new(45, 45)
			emitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.14 + tierDef.tier * 0.03),
				NumberSequenceKeypoint.new(1, 0),
			})
			emitter.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.05),
				NumberSequenceKeypoint.new(1, 1),
			})
			emitter.Parent = att
			if tierDef.tier >= 3 then
				local trailA = Instance.new("Attachment")
				trailA.Name = "CutterTrailA"
				trailA.Position = Vector3.new(0, 0.18, 0)
				trailA.Parent = tip
				local trailB = Instance.new("Attachment")
				trailB.Name = "CutterTrailB"
				trailB.Position = Vector3.new(0, -0.18, 0)
				trailB.Parent = tip
				local trail = Instance.new("Trail")
				trail.Name = "CutterTierTrail"
				trail.Attachment0 = trailA
				trail.Attachment1 = trailB
				trail.Color = sparkColor
				trail.Lifetime = if tierDef.tier == 4 then 0.32 else 0.22
				trail.MinLength = 0.06
				trail.LightEmission = 0.9
				trail.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.25),
					NumberSequenceKeypoint.new(1, 1),
				})
				trail.Parent = tip
			end
			return
		end
	end
	local orange = tierDef.accentColor
	local cream = Color3.fromRGB(236, 228, 208)
	local dark = Color3.fromRGB(44, 48, 60)
	local plastic = Enum.Material.SmoothPlastic
	local cylinder = CFrame.Angles(0, math.rad(90), 0)

	local function add(
		name: string,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		material: Enum.Material,
		shape: Enum.PartType?
	): Part
		-- groesser als die Hand, damit man das Werkzeug auf dem Handy erkennt
		local scaled = offset.Rotation + offset.Position * TOOL_SCALE
		return _addProceduralPart(
			model,
			hand,
			name,
			size * TOOL_SCALE,
			barrel * scaled,
			color,
			material,
			shape
		)
	end

	local steel = Color3.fromRGB(190, 200, 215)
	local red = Color3.fromRGB(230, 60, 60)
	add("Grip", Vector3.new(0.24, 0.26, 0.5), CFrame.new(0, 0, 0.1), dark, plastic, nil)
	add("Body", Vector3.new(0.4, 0.4, 0.9), CFrame.new(0, 0.1, -0.5), orange, plastic, nil)
	add(
		"Bottle",
		Vector3.new(0.8, 0.38, 0.38),
		CFrame.new(0, -0.24, -0.55) * cylinder,
		red,
		plastic,
		Enum.PartType.Cylinder
	)
	add(
		"BottleCap",
		Vector3.new(0.14, 0.22, 0.22),
		CFrame.new(0, -0.24, -0.08) * cylinder,
		cream,
		plastic,
		Enum.PartType.Cylinder
	)
	add(
		"Neck",
		Vector3.new(0.9, 0.18, 0.18),
		CFrame.new(0, 0.1, -1.35) * cylinder,
		steel,
		plastic,
		Enum.PartType.Cylinder
	)
	-- Saegeblatt steht senkrecht an der Spitze: so erkennt man das Werkzeug sofort
	local disc = CFrame.new(0, 0.1, -1.95)
	add("Blade", Vector3.new(0.09, 1.05, 1.05), disc, cream, plastic, Enum.PartType.Cylinder)
	add(
		"Hub",
		Vector3.new(0.18, 0.4, 0.4),
		disc,
		tierDef.beamColor,
		Enum.Material.Neon,
		Enum.PartType.Cylinder
	)
	for i = 0, 7 do
		local turn = CFrame.Angles(math.rad(i * 45), 0, 0)
		add(
			"Tooth" .. tostring(i),
			Vector3.new(0.08, 0.2, 0.2),
			disc * turn * CFrame.new(0, 0.55, 0) * CFrame.Angles(math.rad(45), 0, 0),
			steel,
			plastic,
			nil
		)
	end
	local tip = add(
		"Tip",
		Vector3.new(0.26, 0.26, 0.26),
		CFrame.new(0, 0.1, -2.62),
		tierDef.beamColor,
		Enum.Material.Neon,
		Enum.PartType.Ball
	)

	local att = Instance.new("Attachment")
	att.Name = "CutterNozzleAttachment"
	att.Parent = tip

	local light = Instance.new("PointLight")
	light.Name = "ExoCutterGlow"
	light.Color = tierDef.beamColor
	light.Range = 6
	light.Brightness = 0.6
	light.Parent = tip
end

function ExoCutterVisualService.refreshCutter(player: Player): ()
	_cleanCharacterVisual(player)

	local character = player.Character
	if not character then
		return
	end

	local hand = _findHandAnchor(character)
	if not hand then
		return
	end

	local existing = character:FindFirstChild("ExoCutterRig")
	if existing then
		existing:Destroy()
	end

	local tier = _resolveTierFromCutterPower(player)
	local tierDef = TIER_DEFS[tier] or TIER_DEFS[1]

	player:SetAttribute("ExoCutterTier", tier)
	player:SetAttribute("ExoCutterTierName", tierDef.name)

	local charTrove = Trove.new()
	_charTroves[player] = charTrove

	local model = Instance.new("Model")
	model.Name = "ExoCutterRig"
	model:SetAttribute("ExoCutterTier", tier)
	model:SetAttribute("ExoCutterTierName", tierDef.name)
	model.Parent = character
	charTrove:Add(model)

	if FeatureFlags.NEW_CUT then
		_buildChunkyCutter(model, hand, tierDef)
		return
	end

	local baseOffset = CFrame.new(0, -0.18, -0.42)
	local cloned =
		AssetRegistry.cloneVisual("PlasmaExoCutterRig", hand.CFrame * baseOffset, model, {
			anchored = false,
			canCollide = false,
			alignBottom = false,
		})

	local nozzleAnchor: BasePart? = nil
	if cloned then
		nozzleAnchor = _configureClonedRig(cloned, hand, tierDef)
	else
		-- Clean procedural fallback when PlasmaExoCutterRig is not yet hydrated
		_addProceduralPart(
			model,
			hand,
			"Grip",
			Vector3.new(0.24, 0.62, 0.28),
			baseOffset * CFrame.new(0, -0.06, 0.36),
			Color3.fromRGB(30, 34, 42),
			Enum.Material.SmoothPlastic,
			nil
		)
		_addProceduralPart(
			model,
			hand,
			"Chassis",
			Vector3.new(0.38, 0.42, 1.15),
			baseOffset * CFrame.new(0, 0.2, 0),
			tierDef.bodyColor,
			Enum.Material.Metal,
			nil
		)
		_addProceduralPart(
			model,
			hand,
			"PowerCore",
			Vector3.new(0.42, 0.22, 0.54),
			baseOffset * CFrame.new(0, 0.28, 0.08),
			tierDef.accentColor,
			Enum.Material.Neon,
			nil
		)
		nozzleAnchor = _addProceduralPart(
			model,
			hand,
			"NozzleEmitter",
			Vector3.new(0.22, 0.22, 0.46),
			baseOffset * CFrame.new(0, 0.2, -0.82),
			tierDef.beamColor,
			Enum.Material.Neon,
			nil
		)
	end

	_buildTierAccents(model, hand, baseOffset, tierDef, charTrove)

	local tipPart = nozzleAnchor
	if not tipPart then
		tipPart = _addProceduralPart(
			model,
			hand,
			"NozzleTipAnchor",
			Vector3.new(0.18, 0.18, 0.18),
			baseOffset * CFrame.new(0, 0.2, -1.05),
			tierDef.beamColor,
			Enum.Material.Neon,
			nil
		)
	end

	if tipPart then
		local existingAtt = tipPart:FindFirstChild("CutterNozzleAttachment")
		if not existingAtt then
			local att = Instance.new("Attachment")
			att.Name = "CutterNozzleAttachment"
			att.Position = Vector3.new(0, 0, -0.22)
			att.Parent = tipPart
		end

		local light = Instance.new("PointLight")
		light.Name = "ExoCutterGlow"
		light.Color = tierDef.beamColor
		light.Range = 7 + tier * 2
		light.Brightness = 1.1 + tier * 0.25
		light.Parent = tipPart
	end
end

local function _bindPlayer(player: Player): ()
	local existing = _playerTroves[player]
	if existing then
		existing:Clean()
	end

	local pTrove = Trove.new()
	_playerTroves[player] = pTrove

	pTrove:Connect(player.CharacterAdded, function()
		task.defer(function()
			if player.Parent then
				ExoCutterVisualService.refreshCutter(player)
			end
		end)
	end)

	pTrove:Connect(player:GetAttributeChangedSignal("CutterPower"), function()
		if player.Character then
			task.defer(function()
				if player.Parent then
					ExoCutterVisualService.refreshCutter(player)
				end
			end)
		end
	end)

	if player.Character then
		task.defer(function()
			if player.Parent then
				ExoCutterVisualService.refreshCutter(player)
			end
		end)
	end
end

function ExoCutterVisualService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	Players.PlayerAdded:Connect(_bindPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		_cleanCharacterVisual(player)
		local pTrove = _playerTroves[player]
		if pTrove then
			pTrove:Clean()
			_playerTroves[player] = nil
		end
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		_bindPlayer(player)
	end
end

return ExoCutterVisualService
