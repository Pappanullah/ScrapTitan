--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ContextOfferService = require(script.Parent:WaitForChild("ContextOfferService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

export type PulseEntry = {
	part: BasePart,
	baseColor: Color3,
	altColor: Color3,
	phaseOffset: number,
}

local TIER_TITLES: { [number]: string } = {
	[1] = "◆ DOCK STUFE 1",
	[2] = "◆ DOCK STUFE 2",
	[3] = "◆ DOCK STUFE 3",
	[4] = "★ DOCK STUFE 4",
}

local TIER_SHORT_NAMES: { [number]: string } = {
	[1] = "Dock Stufe 1",
	[2] = "Dock Stufe 2",
	[3] = "Dock Stufe 3",
	[4] = "Dock Stufe 4",
}

local DockVisualProgressionService = {}

local _initialized = false
local _folder: Folder? = nil
local _playerModels: { [Player]: Model } = {}
local _playerTiers: { [Player]: number } = {}
local _playerPulseEntries: { [Player]: { PulseEntry } } = {}
local _playerHypeLabels: { [Player]: TextLabel } = {}
local _playerTerminalAnchors: { [Player]: BasePart } = {}
local _hypeCounts: { [number]: number } = {}
local _hypeLimiter = SecurityAudit.createLimiter("HangarShowcaseHype", 3, 0.25)

local function _ensureFolder(): Folder
	if _folder and _folder.Parent then
		return _folder
	end
	local existing = Workspace:FindFirstChild("DockVisualProgression")
	if existing and existing:IsA("Folder") then
		_folder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "DockVisualProgression"
	folder.Parent = Workspace
	_folder = folder
	return folder
end

local function _getDockPlatformCFrame(dockIndex: number): (CFrame, number)
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if arena then
		local dockModel = arena:FindFirstChild("Dock_" .. tostring(dockIndex))
		if dockModel then
			local platform = dockModel:FindFirstChild("Platform")
			if platform and platform:IsA("BasePart") then
				return platform.CFrame, platform.Size.Y * 0.5
			end
		end
	end

	local angle = TitanConfig.dockAngle(dockIndex)
	local pos = Vector3.new(
		math.cos(angle) * TitanConfig.DOCK_RADIUS,
		TitanConfig.DOCK_HEIGHT - 0.5,
		math.sin(angle) * TitanConfig.DOCK_RADIUS
	)
	return CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0)), 0.7
end

local function _makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean?,
	transparency: number?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = true
	part.CanCollide = if canCollide ~= nil then canCollide else false
	part.Color = color
	part.Material = material
	part.Transparency = transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function _attachPadPlaque(plaquePart: BasePart, tier: number, displayName: string): ()
	local gui = Instance.new("SurfaceGui")
	gui.Name = "HangarPlaqueGui"
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 42
	gui.AlwaysOnTop = false
	gui.MaxDistance = 85
	gui.Parent = plaquePart

	local accent = if tier >= 4
		then Color3.fromRGB(255, 208, 64)
		elseif tier == 3 then Color3.fromRGB(0, 235, 255)
		elseif tier == 2 then Color3.fromRGB(255, 165, 55)
		else Color3.fromRGB(95, 220, 255)

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	frame.BackgroundTransparency = 0.08
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = accent
	stroke.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.94, 0.88)
	label.Position = UDim2.fromScale(0.03, 0.06)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = accent
	label.TextStrokeTransparency = 0.3
	label.Text = string.format("%s\n%s", TIER_TITLES[tier] or TIER_TITLES[1], displayName)
	label.Parent = frame
end

local function _buildBasePad(model: Model, bayCF: CFrame, tier: number, displayName: string): number
	local padHeight = 0.36
	local padColor = if tier >= 4
		then Color3.fromRGB(28, 30, 42)
		elseif tier >= 2 then Color3.fromRGB(44, 48, 58)
		else Color3.fromRGB(54, 62, 74)

	_makePart(
		model,
		"AssemblyPad",
		Vector3.new(10.6, padHeight, 5.2),
		bayCF * CFrame.new(0, padHeight * 0.5, 0),
		padColor,
		Enum.Material.DiamondPlate,
		true
	)

	-- 4 grounded corner footings
	local footingColor = if tier >= 4
		then Color3.fromRGB(212, 168, 48)
		else Color3.fromRGB(32, 36, 44)
	for _, xOff in ipairs({ -4.9, 4.9 }) do
		for _, zOff in ipairs({ -2.2, 2.2 }) do
			_makePart(
				model,
				"PadFooting",
				Vector3.new(1.1, 0.44, 1.1),
				bayCF * CFrame.new(xOff, 0.22, zOff),
				footingColor,
				Enum.Material.Metal,
				true
			)
		end
	end

	-- Front diegetic status plaque grounded on dock deck
	local plaque = _makePart(
		model,
		"HangarStatusPlaque",
		Vector3.new(5.8, 0.78, 0.28),
		bayCF * CFrame.new(0, 0.39, -2.68),
		Color3.fromRGB(20, 24, 32),
		Enum.Material.Metal,
		false
	)
	_attachPadPlaque(plaque, tier, displayName)

	return padHeight
end

local function _buildTier1Blueprint(
	model: Model,
	bayCF: CFrame,
	padTopY: number,
	pulseOut: { PulseEntry }
): ()
	local holoCyan = Color3.fromRGB(0, 225, 255)
	local holoDeep = Color3.fromRGB(0, 145, 210)

	-- Corner hologram emitters grounded on pad
	for idx, pos in ipairs({
		Vector3.new(-3.6, padTopY + 0.14, -1.6),
		Vector3.new(3.6, padTopY + 0.14, -1.6),
		Vector3.new(-3.6, padTopY + 0.14, 1.6),
		Vector3.new(3.6, padTopY + 0.14, 1.6),
	}) do
		local emitter = _makePart(
			model,
			"HoloEmitter_" .. tostring(idx),
			Vector3.new(0.48, 0.28, 0.48),
			bayCF * CFrame.new(pos),
			holoCyan,
			Enum.Material.Neon,
			false
		)
		table.insert(pulseOut, {
			part = emitter,
			baseColor = holoCyan,
			altColor = holoDeep,
			phaseOffset = idx * 0.7,
		})
	end

	-- Blueprint grid lines flush on assembly pad
	for i = -2, 2 do
		_makePart(
			model,
			"HoloGridZ_" .. tostring(i + 3),
			Vector3.new(8.2, 0.04, 0.08),
			bayCF * CFrame.new(0, padTopY + 0.02, i * 0.8),
			holoCyan,
			Enum.Material.Neon,
			false,
			0.35
		)
	end

	-- Glowing cyan blueprint hologram of Titan legs (grounded on padTopY)
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_makePart(
			model,
			"BlueprintFoot_" .. tag,
			Vector3.new(1.3, 0.6, 2.0),
			bayCF * CFrame.new(side * 1.6, padTopY + 0.3, -0.1),
			holoCyan,
			Enum.Material.Neon,
			false,
			0.42
		)
		_makePart(
			model,
			"BlueprintShin_" .. tag,
			Vector3.new(0.85, 2.0, 0.95),
			bayCF * CFrame.new(side * 1.6, padTopY + 1.6, 0.05),
			holoCyan,
			Enum.Material.ForceField,
			false,
			0.25
		)
		_makePart(
			model,
			"BlueprintKnee_" .. tag,
			Vector3.new(0.98, 0.55, 1.08),
			bayCF * CFrame.new(side * 1.6, padTopY + 2.78, 0),
			holoCyan,
			Enum.Material.Neon,
			false,
			0.45
		)
		_makePart(
			model,
			"BlueprintThigh_" .. tag,
			Vector3.new(0.92, 1.75, 0.98),
			bayCF * CFrame.new(side * 1.5, padTopY + 3.85, 0),
			holoCyan,
			Enum.Material.ForceField,
			false,
			0.25
		)
	end

	_makePart(
		model,
		"BlueprintPelvisFrame",
		Vector3.new(3.9, 0.78, 1.55),
		bayCF * CFrame.new(0, padTopY + 4.98, 0),
		holoCyan,
		Enum.Material.ForceField,
		false,
		0.25
	)
end

local function _buildGantryArch(model: Model, bayCF: CFrame, padTopY: number, tier: number): ()
	local steelColor = if tier >= 4 then Color3.fromRGB(34, 32, 48) else Color3.fromRGB(52, 58, 68)
	local trimColor = if tier >= 4
		then Color3.fromRGB(255, 208, 64)
		elseif tier == 3 then Color3.fromRGB(0, 225, 255)
		else Color3.fromRGB(240, 175, 42)

	-- Grounded left & right gantry columns + gusset footings
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_makePart(
			model,
			"GantryColumn_" .. tag,
			Vector3.new(0.95, 9.6, 1.45),
			bayCF * CFrame.new(side * 4.7, padTopY + 4.8, 0),
			steelColor,
			Enum.Material.Metal,
			true
		)
		_makePart(
			model,
			"GantryGusset_" .. tag,
			Vector3.new(0.75, 0.9, 1.25),
			bayCF * CFrame.new(side * 4.05, padTopY + 0.45, 0),
			trimColor,
			Enum.Material.Metal,
			true
		)

		-- Work floodlight mounted under upper gantry corner
		local floodHousing = _makePart(
			model,
			"WorkFloodlight_" .. tag,
			Vector3.new(0.9, 0.45, 0.75),
			bayCF
				* CFrame.new(side * 3.85, padTopY + 9.15, -0.75)
				* CFrame.Angles(math.rad(-25), 0, 0),
			Color3.fromRGB(26, 30, 38),
			Enum.Material.Metal,
			false
		)
		_makePart(
			model,
			"WorkFloodLens_" .. tag,
			Vector3.new(0.75, 0.14, 0.6),
			floodHousing.CFrame * CFrame.new(0, -0.24, 0),
			Color3.fromRGB(255, 242, 210),
			Enum.Material.Neon,
			false
		)
		local spot = Instance.new("SpotLight")
		spot.Color = Color3.fromRGB(255, 236, 195)
		spot.Face = Enum.NormalId.Bottom
		spot.Angle = 70
		spot.Range = 28
		spot.Brightness = 2.4
		spot.Parent = floodHousing
	end

	-- Overhead gantry crossbeam
	_makePart(
		model,
		"GantryCrossbeam",
		Vector3.new(10.6, 0.92, 1.85),
		bayCF * CFrame.new(0, padTopY + 9.9, 0),
		steelColor,
		Enum.Material.Metal,
		true
	)
	_makePart(
		model,
		"GantryTrimBar",
		Vector3.new(10.2, 0.24, 1.94),
		bayCF * CFrame.new(0, padTopY + 10.05, 0),
		trimColor,
		Enum.Material.Neon,
		false
	)
end

local function _buildPhysicalLegsAndPelvis(
	model: Model,
	bayCF: CFrame,
	padTopY: number,
	tier: number
): ()
	local armorPrimary = if tier >= 4
		then Color3.fromRGB(40, 34, 58)
		elseif tier == 3 then Color3.fromRGB(56, 66, 82)
		else Color3.fromRGB(108, 114, 122)
	local armorAccent = if tier >= 4
		then Color3.fromRGB(255, 205, 60)
		elseif tier == 3 then Color3.fromRGB(0, 220, 255)
		else Color3.fromRGB(224, 136, 46)

	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_makePart(
			model,
			"TitanFoot_" .. tag,
			Vector3.new(1.48, 0.72, 2.25),
			bayCF * CFrame.new(side * 1.65, padTopY + 0.36, -0.15),
			armorPrimary,
			Enum.Material.Metal,
			true
		)
		_makePart(
			model,
			"TitanShin_" .. tag,
			Vector3.new(1.08, 1.9, 1.18),
			bayCF * CFrame.new(side * 1.65, padTopY + 1.65, 0.05),
			armorPrimary,
			Enum.Material.DiamondPlate,
			true
		)
		_makePart(
			model,
			"TitanKnee_" .. tag,
			Vector3.new(1.26, 0.66, 1.28),
			bayCF * CFrame.new(side * 1.65, padTopY + 2.82, -0.05),
			armorAccent,
			Enum.Material.Metal,
			true
		)
		_makePart(
			model,
			"TitanThigh_" .. tag,
			Vector3.new(1.16, 1.78, 1.18),
			bayCF * CFrame.new(side * 1.55, padTopY + 3.98, 0),
			armorPrimary,
			Enum.Material.Metal,
			true
		)
	end

	_makePart(
		model,
		"TitanPelvisChassis",
		Vector3.new(4.15, 0.94, 1.88),
		bayCF * CFrame.new(0, padTopY + 5.2, 0),
		armorPrimary,
		Enum.Material.Metal,
		true
	)
	_makePart(
		model,
		"TitanPelvisTrim",
		Vector3.new(4.25, 0.24, 1.98),
		bayCF * CFrame.new(0, padTopY + 5.42, 0),
		armorAccent,
		Enum.Material.Metal,
		false
	)
end

local function _buildTier3DrydockAndTorso(
	model: Model,
	bayCF: CFrame,
	padTopY: number,
	tier: number,
	pulseOut: { PulseEntry }
): ()
	local conduitCyan = Color3.fromRGB(0, 235, 255)
	local conduitAlt = if tier >= 4
		then Color3.fromRGB(255, 205, 65)
		else Color3.fromRGB(0, 140, 220)

	-- Grounded neon energy conduits running up gantry pillars
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_makePart(
			model,
			"ConduitBox_" .. tag,
			Vector3.new(0.7, 0.6, 0.7),
			bayCF * CFrame.new(side * 4.15, padTopY + 0.3, 0.85),
			Color3.fromRGB(30, 36, 46),
			Enum.Material.Metal,
			true
		)
		local conduit = _makePart(
			model,
			"EnergyConduit_" .. tag,
			Vector3.new(0.22, 9.2, 0.22),
			bayCF * CFrame.new(side * 4.15, padTopY + 4.9, -0.58),
			conduitCyan,
			Enum.Material.Neon,
			false
		)
		table.insert(pulseOut, {
			part = conduit,
			baseColor = conduitCyan,
			altColor = conduitAlt,
			phaseOffset = side * 0.8,
		})
	end

	-- Pulsing octagonal maintenance ring framing the upper torso bay
	local ringCenterY = padTopY + 7.25
	local ringRadius = 3.25
	for i = 1, 8 do
		local angle = ((i - 1) / 8) * math.pi * 2
		local rx = math.cos(angle) * ringRadius
		local rz = math.sin(angle) * ringRadius * 0.52
		local seg = _makePart(
			model,
			"MaintenanceRing_" .. tostring(i),
			Vector3.new(1.55, 0.22, 0.24),
			bayCF * CFrame.new(rx, ringCenterY, rz) * CFrame.Angles(0, -angle + math.pi * 0.5, 0),
			conduitCyan,
			Enum.Material.Neon,
			false,
			0.18
		)
		table.insert(pulseOut, {
			part = seg,
			baseColor = conduitCyan,
			altColor = conduitAlt,
			phaseOffset = i * 0.45,
		})
	end

	-- Titan Torso, Reactor Core & Twin Shoulder Cannons
	local torsoColor = if tier >= 4 then Color3.fromRGB(38, 32, 56) else Color3.fromRGB(64, 74, 92)
	local accentColor = if tier >= 4
		then Color3.fromRGB(255, 208, 64)
		else Color3.fromRGB(0, 225, 255)

	_makePart(
		model,
		"TitanTorso",
		Vector3.new(4.35, 2.75, 2.25),
		bayCF * CFrame.new(0, padTopY + 7.0, 0),
		torsoColor,
		Enum.Material.Metal,
		true
	)

	-- Glowing Reactor Core
	local reactorCore = _makePart(
		model,
		"TitanReactorCore",
		Vector3.new(1.3, 1.3, 1.3),
		bayCF * CFrame.new(0, padTopY + 7.05, -1.12),
		conduitCyan,
		Enum.Material.Neon,
		false
	)
	reactorCore.Shape = Enum.PartType.Ball
	local coreLight = Instance.new("PointLight")
	coreLight.Color = conduitCyan
	coreLight.Range = 18
	coreLight.Brightness = 2.4
	coreLight.Parent = reactorCore

	table.insert(pulseOut, {
		part = reactorCore,
		baseColor = conduitCyan,
		altColor = conduitAlt,
		phaseOffset = 0,
	})

	-- Shoulder Pauldrons & Twin Shoulder Cannons
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_makePart(
			model,
			"ChestPlate_" .. tag,
			Vector3.new(1.55, 2.05, 0.4),
			bayCF * CFrame.new(side * 1.35, padTopY + 7.12, -1.08),
			torsoColor,
			Enum.Material.DiamondPlate,
			false
		)
		_makePart(
			model,
			"ShoulderPauldron_" .. tag,
			Vector3.new(1.55, 1.32, 1.95),
			bayCF * CFrame.new(side * 2.75, padTopY + 7.95, 0),
			accentColor,
			Enum.Material.Metal,
			true
		)
		_makePart(
			model,
			"ShoulderCannon_" .. tag,
			Vector3.new(0.72, 0.72, 2.75),
			bayCF * CFrame.new(side * 2.85, padTopY + 8.85, -0.55),
			Color3.fromRGB(30, 34, 42),
			Enum.Material.Metal,
			false
		)
		_makePart(
			model,
			"CannonMuzzle_" .. tag,
			Vector3.new(0.84, 0.84, 0.25),
			bayCF * CFrame.new(side * 2.85, padTopY + 8.85, -1.92),
			conduitCyan,
			Enum.Material.Neon,
			false
		)
	end

	-- Optional Blender asset accent if imported in Studio
	AssetRegistry.cloneVisual(
		AssetRegistry.NAMES.TitanTorsoArmor,
		bayCF * CFrame.new(0, padTopY + 7.0, 0),
		model,
		{
			anchored = true,
			canCollide = false,
		}
	)
end

local function _buildTier4ApexOverlord(
	model: Model,
	bayCF: CFrame,
	padTopY: number,
	displayName: string,
	pulseOut: { PulseEntry }
): ()
	local goldColor = Color3.fromRGB(255, 208, 64)
	local apexCyan = Color3.fromRGB(80, 235, 255)
	local helmColor = Color3.fromRGB(34, 28, 52)

	-- Apex Titan Head / Helm + Glowing Visor
	_makePart(
		model,
		"TitanNeckCollar",
		Vector3.new(1.65, 0.45, 1.55),
		bayCF * CFrame.new(0, padTopY + 8.5, 0),
		goldColor,
		Enum.Material.Metal,
		false
	)
	_makePart(
		model,
		"TitanApexHelm",
		Vector3.new(1.7, 1.35, 1.7),
		bayCF * CFrame.new(0, padTopY + 9.28, -0.05),
		helmColor,
		Enum.Material.Metal,
		false
	)
	_makePart(
		model,
		"TitanApexVisor",
		Vector3.new(1.36, 0.32, 0.22),
		bayCF * CFrame.new(0, padTopY + 9.32, -0.9),
		goldColor,
		Enum.Material.Neon,
		false
	)

	-- Dorsal Wing Stabilizers
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side < 0 then "L" else "R"
		_makePart(
			model,
			"ApexWing_" .. tag,
			Vector3.new(2.8, 0.35, 1.3),
			bayCF
				* CFrame.new(side * 2.8, padTopY + 8.75, 1.3)
				* CFrame.Angles(0, 0, math.rad(side * 28)),
			goldColor,
			Enum.Material.Neon,
			false
		)
	end

	-- Glowing Energy Shield Aura around the Apex Titan
	local aura = _makePart(
		model,
		"ApexShieldAura",
		Vector3.new(10.2, 10.8, 10.2),
		bayCF * CFrame.new(0, padTopY + 5.4, 0),
		apexCyan,
		Enum.Material.ForceField,
		false,
		0.72
	)
	aura.Shape = Enum.PartType.Ball

	-- Beacon Emitter Crown + Tall Sky Beacon Beam visible from Spawn
	_makePart(
		model,
		"BeaconCrown",
		Vector3.new(1.9, 0.65, 1.9),
		bayCF * CFrame.new(0, padTopY + 10.68, 0),
		goldColor,
		Enum.Material.Metal,
		false
	)
	local beam = _makePart(
		model,
		"SkyBeaconBeam",
		Vector3.new(1.35, 100, 1.35),
		bayCF * CFrame.new(0, padTopY + 60.95, 0),
		apexCyan,
		Enum.Material.Neon,
		false,
		0.7
	)
	beam.Shape = Enum.PartType.Cylinder
	beam.CFrame = bayCF * CFrame.new(0, padTopY + 60.95, 0) * CFrame.Angles(0, 0, math.rad(90))
	table.insert(pulseOut, {
		part = beam,
		baseColor = apexCyan,
		altColor = goldColor,
		phaseOffset = 0.25,
	})

	-- Crisp LightInfluence = 0 Nameplate visible from Spawn
	local anchor = _makePart(
		model,
		"ApexNameplateAnchor",
		Vector3.new(0.5, 0.5, 0.5),
		bayCF * CFrame.new(0, padTopY + 12.2, 0),
		goldColor,
		Enum.Material.Neon,
		false,
		1
	)
	local bb = Instance.new("BillboardGui")
	bb.Name = "ApexHangarNameplate"
	bb.Size = UDim2.fromOffset(310, 44)
	bb.StudsOffset = Vector3.new(0, 0, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 320
	bb.LightInfluence = 0
	-- auf der Insel traegt schon das grosse Schild den Namen; dahinter doppelt wirkt kaputt
	bb.Enabled = not FeatureFlags.NEW_ISLAND
	bb.Parent = anchor

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromScale(1, 1)
	pill.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	pill.BackgroundTransparency = 0.08
	pill.BorderSizePixel = 0
	pill.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = pill

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = goldColor
	stroke.Parent = pill

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.94, 0.86)
	label.Position = UDim2.fromScale(0.03, 0.07)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = goldColor
	label.TextStrokeTransparency = 0.25
	label.Text = string.format("★ APEX HANGAR — %s", displayName)
	label.Parent = pill
end

local function _fireHangarUpgradeFx(
	player: Player,
	oldTier: number,
	newTier: number,
	dockIndex: number
): ()
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotesFolder or not remotesFolder:FindFirstChild("HangarUpgradeFx") then
		return
	end
	local remote = Remotes.get("HangarUpgradeFx")
	remote:FireClient(player, {
		oldTier = oldTier,
		newTier = newTier,
		tier = newTier,
		tierName = TIER_SHORT_NAMES[newTier] or ("Tier " .. tostring(newTier)),
		dockIndex = dockIndex,
		displayName = player.DisplayName,
	})
end

local function _fireHangarHypeFx(
	owner: Player,
	triggerPlayer: Player,
	dockIndex: number,
	position: Vector3,
	hypeCount: number
): ()
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotesFolder or not remotesFolder:FindFirstChild("HangarHypeFx") then
		return
	end
	local remote = Remotes.get("HangarHypeFx")
	remote:FireAllClients({
		ownerUserId = owner.UserId,
		triggerUserId = triggerPlayer.UserId,
		dockIndex = dockIndex,
		position = position,
		hypeCount = hypeCount,
	})
end

local function _performHype(
	owner: Player,
	triggerPlayer: Player,
	dockIndex: number,
	position: Vector3
): number
	local attrCount = owner:GetAttribute("HangarHypeCount")
	local prevAttr = if typeof(attrCount) == "number" then math.max(0, math.floor(attrCount)) else 0
	local prevMem = _hypeCounts[owner.UserId] or 0
	local nextCount = math.max(prevAttr, prevMem) + 1

	_hypeCounts[owner.UserId] = nextCount
	owner:SetAttribute("HangarHypeCount", nextCount)

	local label = _playerHypeLabels[owner]
	if label and label.Parent then
		label.Text = string.format("★ JUBEL: %d", nextCount)
	end

	_fireHangarHypeFx(owner, triggerPlayer, dockIndex, position, nextCount)
	if owner.Parent then
		PlayerDataService.sendToast(
			owner,
			string.format("★ %s hat deinen Hangar gehypt!", triggerPlayer.DisplayName),
			Color3.fromRGB(255, 208, 64)
		)
	end

	return nextCount
end

local function _makeTerminalLabel(
	parent: Instance,
	name: string,
	pos: UDim2,
	size: UDim2,
	text: string,
	color: Color3,
	font: Enum.Font
): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Name = name
	lbl.Position = pos
	lbl.Size = size
	lbl.BackgroundTransparency = 1
	lbl.Font = font
	lbl.TextScaled = true
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = color
	lbl.TextStrokeTransparency = 0.35
	lbl.Text = text
	lbl.Parent = parent
	return lbl
end

local function _buildShowcaseTerminal(
	model: Model,
	bayCF: CFrame,
	owner: Player,
	dockIndex: number,
	tier: number,
	coreCount: number,
	passiveIncome: number,
	hypeCount: number
): ()
	local terminalCF = bayCF * CFrame.new(-5.9, 0, -4.2) * CFrame.Angles(0, math.rad(25), 0)
	local accent = if tier >= 4
		then Color3.fromRGB(255, 208, 64)
		elseif tier == 3 then Color3.fromRGB(0, 235, 255)
		elseif tier == 2 then Color3.fromRGB(255, 165, 55)
		else Color3.fromRGB(95, 220, 255)

	-- Grounded pedestal embedded -2 studs into dock deck (bottom at Y - 2.0, top at Y + 0.8)
	local pedestal = _makePart(
		model,
		"ShowcaseTerminalPedestal",
		Vector3.new(2.2, 2.8, 1.4),
		terminalCF * CFrame.new(0, -0.6, 0),
		Color3.fromRGB(30, 34, 44),
		Enum.Material.Metal,
		true
	)
	pedestal.MaterialVariant = "ScrapGunmetal"

	_makePart(
		model,
		"ShowcaseTerminalTrim",
		Vector3.new(2.35, 0.16, 1.52),
		terminalCF * CFrame.new(0, 0.86, 0),
		accent,
		Enum.Material.Neon,
		false
	)

	local screenHousing = _makePart(
		model,
		"TerminalScreenHousing",
		Vector3.new(3.2, 2.2, 0.38),
		terminalCF * CFrame.new(0, 2.04, 0),
		Color3.fromRGB(22, 26, 36),
		Enum.Material.Metal,
		true
	)
	screenHousing.MaterialVariant = "ScrapGunmetal"
	_playerTerminalAnchors[owner] = screenHousing

	local screenPart = _makePart(
		model,
		"ShowcaseTerminalScreen",
		Vector3.new(2.96, 1.96, 0.08),
		terminalCF * CFrame.new(0, 2.04, -0.2),
		Color3.fromRGB(12, 16, 24),
		Enum.Material.SmoothPlastic,
		false
	)

	local gui = Instance.new("SurfaceGui")
	gui.Name = "HangarShowcaseGui"
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 48
	gui.AlwaysOnTop = false
	gui.MaxDistance = 75
	gui.Parent = screenPart

	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(1, 1)
	panel.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	panel.BackgroundTransparency = 0.06
	panel.BorderSizePixel = 0
	panel.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = accent
	stroke.Parent = panel

	_makeTerminalLabel(
		panel,
		"OwnerLabel",
		UDim2.fromScale(0.06, 0.06),
		UDim2.fromScale(0.88, 0.18),
		string.format("BESITZER: %s", owner.DisplayName),
		Color3.fromRGB(240, 246, 255),
		Enum.Font.GothamBlack
	)
	_makeTerminalLabel(
		panel,
		"TierLabel",
		UDim2.fromScale(0.06, 0.26),
		UDim2.fromScale(0.88, 0.17),
		string.format("◆ DOCK STUFE %d/4", tier),
		accent,
		Enum.Font.GothamBold
	)
	_makeTerminalLabel(
		panel,
		"CoresLabel",
		UDim2.fromScale(0.06, 0.45),
		UDim2.fromScale(0.88, 0.16),
		string.format("KERNE: %d", coreCount),
		Color3.fromRGB(175, 225, 255),
		Enum.Font.GothamBold
	)
	_makeTerminalLabel(
		panel,
		"PassiveLabel",
		UDim2.fromScale(0.06, 0.62),
		UDim2.fromScale(0.88, 0.16),
		string.format("PASSIV: +$%d/s", math.floor(passiveIncome)),
		Color3.fromRGB(115, 245, 160),
		Enum.Font.GothamBold
	)
	local hypeLabel = _makeTerminalLabel(
		panel,
		"HypeCountLabel",
		UDim2.fromScale(0.06, 0.8),
		UDim2.fromScale(0.88, 0.16),
		string.format("★ JUBEL: %d", hypeCount),
		Color3.fromRGB(255, 208, 64),
		Enum.Font.GothamBlack
	)
	_playerHypeLabels[owner] = hypeLabel

	-- Optional Studio-imported Blender terminal mesh
	AssetRegistry.cloneVisual("HangarShowcaseTerminal", terminalCF, model, {
		anchored = true,
		canCollide = false,
	})

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HangarHypePrompt"
	prompt.ActionText = "★ Bejubeln"
	prompt.ObjectText = string.format("%s · STUFE %d/4", owner.DisplayName, tier)
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = screenHousing

	prompt.Triggered:Connect(function(triggerPlayer: Player)
		if not SecurityAudit.isAlive(triggerPlayer) then
			return
		end
		if not _hypeLimiter.consume(triggerPlayer) then
			return
		end
		if
			not SecurityAudit.isWithinDistance(
				triggerPlayer,
				screenHousing.Position,
				16,
				"HangarShowcaseHype"
			)
		then
			return
		end
		_performHype(owner, triggerPlayer, dockIndex, screenHousing.Position)
	end)
end

function DockVisualProgressionService.getTierForPlayer(player: Player): number
	local forced = player:GetAttribute("ForceHangarTier")
	if typeof(forced) == "number" and forced >= 1 then
		return math.clamp(math.floor(forced), 1, 4)
	end

	local session = PlayerDataService.get(player)
	if not session then
		return 1
	end

	local upgradeLevels = 0
	for _, level in pairs(session.upgrades) do
		if typeof(level) == "number" and level > 1 then
			upgradeLevels += (level - 1)
		end
	end

	local coreCount = 0
	for _, core in pairs(session.socketCores) do
		if core ~= nil then
			coreCount += 1
		end
	end

	local rebirths = session.profile.rebirths or 0
	local cash = session.cash or 0
	local cashBonus = if cash >= 25000
		then 6
		elseif cash >= 5000 then 4
		elseif cash >= 1000 then 2
		elseif cash >= 250 then 1
		else 0

	local score = upgradeLevels + (coreCount * 3) + (rebirths * 8) + cashBonus
	if score >= 18 or rebirths >= 2 then
		return 4
	elseif score >= 10 or rebirths >= 1 then
		return 3
	elseif score >= 4 or coreCount >= 1 then
		return 2
	end
	return 1
end

function DockVisualProgressionService.clearPlayerHangar(player: Player): ()
	local existing = _playerModels[player]
	if existing then
		existing:Destroy()
		_playerModels[player] = nil
	end
	_playerPulseEntries[player] = nil
	_playerTiers[player] = nil
	_playerHypeLabels[player] = nil
	_playerTerminalAnchors[player] = nil
end

function DockVisualProgressionService.refreshPlayerHangar(player: Player): ()
	if not player.Parent then
		DockVisualProgressionService.clearPlayerHangar(player)
		return
	end

	local session = PlayerDataService.get(player)
	if not session or session.dockIndex <= 0 then
		DockVisualProgressionService.clearPlayerHangar(player)
		return
	end

	local folder = _ensureFolder()
	local oldTier = _playerTiers[player]
	local newTier = DockVisualProgressionService.getTierForPlayer(player)

	local existingModel = _playerModels[player]
	if existingModel then
		existingModel:Destroy()
		_playerModels[player] = nil
	end

	local dockCF, deckHalfHeight = _getDockPlatformCFrame(session.dockIndex)
	local bayCF = dockCF * CFrame.new(0, deckHalfHeight, 9.0)

	local model = Instance.new("Model")
	model.Name = string.format("Hangar_%d_%s", session.dockIndex, player.Name)
	model:SetAttribute("OwnerUserId", player.UserId)
	model:SetAttribute("HangarTier", newTier)
	model.Parent = folder

	local pulseEntries: { PulseEntry } = {}
	local padTopY = _buildBasePad(model, bayCF, newTier, player.DisplayName)

	if newTier == 1 then
		_buildTier1Blueprint(model, bayCF, padTopY, pulseEntries)
	else
		_buildGantryArch(model, bayCF, padTopY, newTier)
		_buildPhysicalLegsAndPelvis(model, bayCF, padTopY, newTier)
		if newTier >= 3 then
			_buildTier3DrydockAndTorso(model, bayCF, padTopY, newTier, pulseEntries)
		end
		if newTier >= 4 then
			_buildTier4ApexOverlord(model, bayCF, padTopY, player.DisplayName, pulseEntries)
		end
	end

	local coreCount = 0
	for _, core in pairs(session.socketCores) do
		if core ~= nil then
			coreCount += 1
		end
	end
	local passiveIncome = PlayerDataService.getPassiveIncome(player)
	local attrHypes = player:GetAttribute("HangarHypeCount")
	local hypeCount = math.max(
		_hypeCounts[player.UserId] or 0,
		if typeof(attrHypes) == "number" then math.max(0, math.floor(attrHypes)) else 0
	)
	_hypeCounts[player.UserId] = hypeCount
	player:SetAttribute("HangarHypeCount", hypeCount)

	_buildShowcaseTerminal(
		model,
		bayCF,
		player,
		session.dockIndex,
		newTier,
		coreCount,
		passiveIncome,
		hypeCount
	)

	_playerModels[player] = model
	_playerPulseEntries[player] = pulseEntries
	_playerTiers[player] = newTier

	if oldTier ~= nil and newTier > oldTier then
		_fireHangarUpgradeFx(player, oldTier, newTier, session.dockIndex)
		ContextOfferService.offerTierUp(player, newTier)
	end
end

function DockVisualProgressionService.triggerHypeForTest(player: Player): number
	local session = PlayerDataService.get(player)
	local dockIndex = if session and session.dockIndex > 0
		then session.dockIndex
		else (tonumber(player:GetAttribute("DockIndex")) or 1)
	local anchor = _playerTerminalAnchors[player]
	local pos = if anchor and anchor.Parent then anchor.Position else Vector3.zero

	local count = _performHype(player, player, dockIndex, pos)

	-- Fallback for isolated Studio eval VMs: update any matching SurfaceGui in Workspace
	local folder = _ensureFolder()
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Model") and child:GetAttribute("OwnerUserId") == player.UserId then
			local screen = child:FindFirstChild("ShowcaseTerminalScreen")
			local gui = if screen then screen:FindFirstChild("HangarShowcaseGui") else nil
			local lbl = if gui then gui:FindFirstChild("HypeCountLabel", true) else nil
			if lbl and lbl:IsA("TextLabel") then
				lbl.Text = string.format("★ JUBEL: %d", count)
			end
		end
	end

	return count
end

function DockVisualProgressionService.setPreviewTierForTest(player: Player, tier: number?): ()
	if tier == nil or tier <= 0 then
		player:SetAttribute("ForceHangarTier", nil)
	else
		player:SetAttribute("ForceHangarTier", math.clamp(math.floor(tier), 1, 4))
	end
	DockVisualProgressionService.refreshPlayerHangar(player)
end

function DockVisualProgressionService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_ensureFolder()

	Players.PlayerRemoving:Connect(function(player: Player)
		DockVisualProgressionService.clearPlayerHangar(player)
		_hypeCounts[player.UserId] = nil
		_hypeLimiter.clear(player)
	end)

	-- Lightweight pulse loop over direct part references (0 GetDescendants in frame loops)
	task.spawn(function()
		while true do
			SafeLoop.step("DockVisualProgressionService", function()
				task.wait(0.08)
				local t = os.clock() * 2.8
				for _, entries in pairs(_playerPulseEntries) do
					for _, entry in ipairs(entries) do
						if entry.part.Parent then
							local alpha = 0.5 + 0.5 * math.sin(t + entry.phaseOffset)
							entry.part.Color = entry.baseColor:Lerp(entry.altColor, alpha)
						end
					end
				end
			end)
		end
	end)
end

return DockVisualProgressionService
