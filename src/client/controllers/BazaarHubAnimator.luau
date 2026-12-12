--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

export type StationKey = "Forge" | "Gadgets" | "Fusion"

type RelativePartEntry = {
	part: BasePart,
	relCF: CFrame,
}

type CachedNpc = {
	model: Model,
	role: StationKey,
	basePos: Vector3,
	restTorsoCF: CFrame,
	torso: BasePart,
	head: BasePart?,
	headRelTorso: CFrame,
	visor: BasePart?,
	visorRestColor: Color3,
	visorRelHead: CFrame,
	visorLight: PointLight?,
	leftArm: BasePart?,
	leftArmRelTorso: CFrame,
	leftArmShoulderOffset: Vector3,
	rightArm: BasePart?,
	rightArmRelTorso: CFrame,
	rightArmShoulderOffset: Vector3,
	leftLeg: BasePart?,
	leftLegRelTorso: CFrame,
	rightLeg: BasePart?,
	rightLegRelTorso: CFrame,
	toolRoot: BasePart?,
	anchoredToolParts: { RelativePartEntry },
	toolGlowParts: { BasePart },
	toolLight: PointLight?,
	sparkAnchor: BasePart?,
	sparkEmitter: ParticleEmitter?,
	sparkLight: PointLight?,
	lastStrikeCycle: number,
	sparkFlashUntil: number,
	smoothYaw: number,
	smoothPitch: number,
	conns: { RBXScriptConnection },
}

type HoloPartEntry = {
	part: BasePart,
	localCF: CFrame,
}

type HoloAssembly = {
	station: StationKey,
	rootModel: Model,
	anchorPos: Vector3,
	phaseOffset: number,
	spinSpeed: number,
	ringASpeed: number,
	ringBSpeed: number,
	beamPart: BasePart,
	beamHeight: number,
	coreLight: PointLight,
	bodyParts: { HoloPartEntry },
	ringAParts: { HoloPartEntry },
	ringBParts: { HoloPartEntry },
}

type DockTrophyEntry = {
	instance: Instance,
	model: Model?,
	part: BasePart?,
	restCF: CFrame,
	phase: number,
	emitters: { ParticleEmitter },
	conns: { RBXScriptConnection },
}

local BazaarHubAnimator = {}

local PLAYER_ACTIVE_RANGE = 140
local CAMERA_ACTIVE_RANGE = 120
local HOLO_HOVER_AMPLITUDE = 0.45
local HOLO_PROJECTOR_Y_OFFSET = 3.8
local KLANG_CYCLE_PERIOD = 1.35
local KLANG_STRIKE_PHASE = 0.56

local HUB_Y = TitanConfig.HUB_HEIGHT + 1.0
local HUB_Z_POS = TitanConfig.HUB_Z - 11

local FALLBACK_HOLO_POSITIONS: { [StationKey]: Vector3 } = {
	Forge = Vector3.new(-24, HUB_Y + 6.5, HUB_Z_POS - 2),
	Gadgets = Vector3.new(-8, HUB_Y + 6.5, HUB_Z_POS - 2),
	Fusion = Vector3.new(10, HUB_Y + 6.5, HUB_Z_POS - 2),
}

local PROJECTOR_NAME_TO_STATION: { [string]: StationKey } = {
	HubHoloProjector_Forge = "Forge",
	HubHoloProjector_Gadgets = "Gadgets",
	HubHoloProjector_Fusion = "Fusion",
}

local STATION_TOOL_NAMES: { [StationKey]: string } = {
	Forge = "ForgeHammer",
	Gadgets = "HoloScannerPad",
	Fusion = "ReactorProbe",
}

local _localPlayer = Players.LocalPlayer
local _initialized = false
local _elapsed = 0
local _hubCenter = Vector3.new(-8, HUB_Y + 2.5, HUB_Z_POS)

local _holoFolder: Folder? = nil
local _holoAssemblies: { [StationKey]: HoloAssembly } = {}
local _projectorParts: { [StationKey]: BasePart } = {}
local _cachedNpcs: { [Model]: CachedNpc } = {}
local _npcList: { CachedNpc } = {}

local _globalConns: { RBXScriptConnection } = {}
local _arenaConns: { RBXScriptConnection } = {}
local _npcFolderConn: RBXScriptConnection? = nil
local _trackedArena: Instance? = nil
local _trackedNpcFolder: Instance? = nil
local _dockTrophyConns: { RBXScriptConnection } = {}
local _trackedDockTrophies: Instance? = nil
local _cachedDockTrophies: { [Instance]: DockTrophyEntry } = {}
local _dockTrophyList: { DockTrophyEntry } = {}
local _dockTrophyCounter = 0

local function _isLowVfx(): boolean
	return _localPlayer:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
end

local function _ensureHoloFolder(): Folder
	if _holoFolder and _holoFolder.Parent then
		return _holoFolder
	end
	local existing = Workspace:FindFirstChild("ClientBazaarHolograms")
	if existing and existing:IsA("Folder") then
		_holoFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "ClientBazaarHolograms"
	folder.Parent = Workspace
	_holoFolder = folder
	return folder
end

local function _recomputeHubCenter(): ()
	local sum = Vector3.zero
	local count = 0
	for _, npc in ipairs(_npcList) do
		sum += npc.basePos
		count += 1
	end
	if count > 0 then
		_hubCenter = sum / count
		return
	end
	for _, holo in pairs(_holoAssemblies) do
		sum += holo.anchorPos
		count += 1
	end
	if count > 0 then
		_hubCenter = sum / count
	else
		_hubCenter = Vector3.new(-8, HUB_Y + 2.5, HUB_Z_POS)
	end
end

local function _toStationKey(value: unknown): StationKey?
	if value == "Forge" then
		return "Forge"
	elseif value == "Gadgets" then
		return "Gadgets"
	elseif value == "Fusion" then
		return "Fusion"
	end
	return nil
end

local function _inferStationRole(model: Model): StationKey?
	local roleKey = _toStationKey(model:GetAttribute("NpcRole"))
	if roleKey then
		return roleKey :: StationKey
	end
	local stationKey = _toStationKey(model:GetAttribute("NpcStationId"))
	if stationKey then
		return stationKey :: StationKey
	end

	local lowerName = string.lower(model.Name)
	if string.find(lowerName, "klang", 1, true) or string.find(lowerName, "forge", 1, true) then
		return "Forge"
	elseif
		string.find(lowerName, "spark", 1, true) or string.find(lowerName, "gadget", 1, true)
	then
		return "Gadgets"
	elseif string.find(lowerName, "vex", 1, true) or string.find(lowerName, "fusion", 1, true) then
		return "Fusion"
	end
	return nil
end

local function _inferProjectorStation(inst: Instance): StationKey?
	local mapped = PROJECTOR_NAME_TO_STATION[inst.Name]
	if mapped then
		return mapped :: StationKey
	end
	return _toStationKey(inst:GetAttribute("HoloStation"))
end

local function _getProjectorBasePart(inst: Instance): BasePart?
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("Model") then
		if inst.PrimaryPart then
			return inst.PrimaryPart
		end
		for _, child in ipairs(inst:GetChildren()) do
			if child:IsA("BasePart") then
				return child
			end
		end
	end
	return nil
end

local function _createHoloPart(
	parent: Instance,
	name: string,
	size: Vector3,
	color: Color3,
	material: Enum.Material,
	transparency: number,
	shape: Enum.PartType?
): BasePart
	local part = Instance.new("Part")
	part.Name = name
	if shape then
		part.Shape = shape
	end
	part.Size = size
	part.Color = color
	part.Material = material
	part.Transparency = transparency
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

local function _addSegmentedRing(
	parent: Instance,
	targetList: { HoloPartEntry },
	prefix: string,
	radius: number,
	segments: number,
	thickness: number,
	color: Color3,
	transparency: number,
	ringTilt: CFrame
): ()
	local segLength = (2 * math.pi * radius / segments) * 0.88
	for i = 1, segments do
		local angle = ((i - 1) / segments) * math.pi * 2
		local localPos = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		local segCF = ringTilt * CFrame.new(localPos) * CFrame.Angles(0, -angle, 0)
		local seg = _createHoloPart(
			parent,
			string.format("%s_%d", prefix, i),
			Vector3.new(thickness, thickness * 0.75, segLength),
			color,
			Enum.Material.Neon,
			transparency,
			nil
		)
		table.insert(targetList, { part = seg, localCF = segCF })
	end
end

local function _buildForgeHologram(
	model: Model,
	bodyParts: { HoloPartEntry },
	ringAParts: { HoloPartEntry }
): ()
	local orange = Color3.fromRGB(255, 145, 42)
	local brightGold = Color3.fromRGB(255, 205, 80)
	local cyan = Color3.fromRGB(60, 235, 255)
	local tilt = CFrame.Angles(math.rad(-22), 0, math.rad(16))

	-- Plasma Cutter Torch Grip & Housing
	local grip = _createHoloPart(
		model,
		"TorchGrip",
		Vector3.new(0.42, 1.35, 0.42),
		orange,
		Enum.Material.ForceField,
		0.22,
		nil
	)
	table.insert(
		bodyParts,
		{
			part = grip,
			localCF = tilt * CFrame.new(0, -1.05, -0.32) * CFrame.Angles(math.rad(-18), 0, 0),
		}
	)

	local housing = _createHoloPart(
		model,
		"TorchHousing",
		Vector3.new(0.85, 0.72, 1.85),
		orange,
		Enum.Material.ForceField,
		0.18,
		nil
	)
	table.insert(bodyParts, { part = housing, localCF = tilt * CFrame.new(0, -0.15, 0.15) })

	-- Energy Core Cylinder inside Torch
	local core = _createHoloPart(
		model,
		"PlasmaCore",
		Vector3.new(1.15, 0.48, 0.48),
		cyan,
		Enum.Material.Neon,
		0.15,
		Enum.PartType.Cylinder
	)
	table.insert(
		bodyParts,
		{
			part = core,
			localCF = tilt * CFrame.new(0, -0.12, 0.12) * CFrame.Angles(0, math.rad(90), 0),
		}
	)

	-- Twin Cyan Emitter Prongs
	local prongL = _createHoloPart(
		model,
		"EmitterProngL",
		Vector3.new(0.16, 0.22, 1.2),
		cyan,
		Enum.Material.Neon,
		0.12,
		nil
	)
	table.insert(bodyParts, { part = prongL, localCF = tilt * CFrame.new(-0.32, 0.05, 1.25) })

	local prongR = _createHoloPart(
		model,
		"EmitterProngR",
		Vector3.new(0.16, 0.22, 1.2),
		cyan,
		Enum.Material.Neon,
		0.12,
		nil
	)
	table.insert(bodyParts, { part = prongR, localCF = tilt * CFrame.new(0.32, 0.05, 1.25) })

	-- Glowing Plasma Cutter Blade (tapered multi-segment energy blade)
	local bladeBase = _createHoloPart(
		model,
		"PlasmaBladeBase",
		Vector3.new(0.12, 0.62, 1.95),
		brightGold,
		Enum.Material.Neon,
		0.1,
		nil
	)
	table.insert(bodyParts, { part = bladeBase, localCF = tilt * CFrame.new(0, 0.16, 1.65) })

	local bladeTip = _createHoloPart(
		model,
		"PlasmaBladeTip",
		Vector3.new(0.08, 0.36, 1.1),
		cyan,
		Enum.Material.Neon,
		0.08,
		nil
	)
	table.insert(
		bodyParts,
		{
			part = bladeTip,
			localCF = tilt * CFrame.new(0, 0.24, 2.75) * CFrame.Angles(math.rad(-8), 0, 0),
		}
	)

	-- Floating Outer Ring
	_addSegmentedRing(
		model,
		ringAParts,
		"ForgeHoloRing",
		2.35,
		10,
		0.11,
		orange:Lerp(cyan, 0.35),
		0.18,
		CFrame.Angles(math.rad(14), 0, math.rad(-10))
	)
end

local function _buildGadgetsHologram(
	model: Model,
	bodyParts: { HoloPartEntry },
	ringAParts: { HoloPartEntry }
): ()
	local cyan = Color3.fromRGB(0, 225, 255)
	local iceCyan = Color3.fromRGB(165, 250, 255)
	local steelCyan = Color3.fromRGB(35, 155, 215)

	-- Tactical Drone Chassis
	local hull = _createHoloPart(
		model,
		"DroneChassis",
		Vector3.new(1.55, 0.65, 1.8),
		cyan,
		Enum.Material.ForceField,
		0.18,
		nil
	)
	table.insert(bodyParts, { part = hull, localCF = CFrame.new(0, 0.05, 0) })

	local dome = _createHoloPart(
		model,
		"DroneOpticDome",
		Vector3.new(0.9, 0.9, 0.9),
		iceCyan,
		Enum.Material.Neon,
		0.15,
		Enum.PartType.Ball
	)
	table.insert(bodyParts, { part = dome, localCF = CFrame.new(0, 0.12, 0.62) })

	-- Twin Wing Pods & Grapple Claws
	for _, sign in ipairs({ -1, 1 }) do
		local suffix = if sign < 0 then "L" else "R"
		local wing = _createHoloPart(
			model,
			"DroneWing_" .. suffix,
			Vector3.new(1.1, 0.16, 0.85),
			steelCyan,
			Enum.Material.ForceField,
			0.2,
			nil
		)
		table.insert(
			bodyParts,
			{
				part = wing,
				localCF = CFrame.new(sign * 1.25, 0.18, -0.1)
					* CFrame.Angles(0, 0, math.rad(sign * -14)),
			}
		)

		local rotor = _createHoloPart(
			model,
			"DroneThruster_" .. suffix,
			Vector3.new(0.18, 0.72, 0.72),
			cyan,
			Enum.Material.Neon,
			0.14,
			Enum.PartType.Cylinder
		)
		table.insert(
			bodyParts,
			{
				part = rotor,
				localCF = CFrame.new(sign * 1.75, 0.32, -0.1) * CFrame.Angles(0, 0, math.rad(90)),
			}
		)

		local claw = _createHoloPart(
			model,
			"GrappleClaw_" .. suffix,
			Vector3.new(0.16, 0.16, 0.95),
			iceCyan,
			Enum.Material.Neon,
			0.12,
			nil
		)
		table.insert(
			bodyParts,
			{
				part = claw,
				localCF = CFrame.new(sign * 0.45, -0.38, 0.85)
					* CFrame.Angles(math.rad(18), math.rad(sign * -14), 0),
			}
		)
	end

	-- Scanning Ring + Cross-Scan Bar
	local scanTilt = CFrame.Angles(math.rad(20), 0, math.rad(12))
	_addSegmentedRing(model, ringAParts, "GadgetScanRing", 2.4, 12, 0.1, cyan, 0.16, scanTilt)

	local scanBar = _createHoloPart(
		model,
		"GadgetScanBar",
		Vector3.new(4.4, 0.06, 0.12),
		iceCyan,
		Enum.Material.Neon,
		0.22,
		nil
	)
	table.insert(ringAParts, { part = scanBar, localCF = scanTilt })
end

local function _buildFusionHologram(
	model: Model,
	bodyParts: { HoloPartEntry },
	ringAParts: { HoloPartEntry },
	ringBParts: { HoloPartEntry }
): ()
	local violet = Color3.fromRGB(185, 60, 255)
	local cyan = Color3.fromRGB(70, 240, 255)
	local magenta = Color3.fromRGB(230, 110, 255)

	-- Octahedral Abyssal Core (interlocked diamond-rotated crystal prisms + glowing inner nucleus)
	local crystalA = _createHoloPart(
		model,
		"OctaCoreA",
		Vector3.new(1.55, 1.55, 1.55),
		violet,
		Enum.Material.ForceField,
		0.18,
		nil
	)
	table.insert(
		bodyParts,
		{ part = crystalA, localCF = CFrame.Angles(math.rad(45), math.rad(45), 0) }
	)

	local crystalB = _createHoloPart(
		model,
		"OctaCoreB",
		Vector3.new(1.55, 1.55, 1.55),
		magenta,
		Enum.Material.ForceField,
		0.24,
		nil
	)
	table.insert(
		bodyParts,
		{ part = crystalB, localCF = CFrame.Angles(math.rad(-45), math.rad(45), math.rad(45)) }
	)

	local spireTop = _createHoloPart(
		model,
		"OctaSpireTop",
		Vector3.new(0.52, 1.15, 0.52),
		cyan,
		Enum.Material.Neon,
		0.12,
		nil
	)
	table.insert(
		bodyParts,
		{ part = spireTop, localCF = CFrame.new(0, 1.05, 0) * CFrame.Angles(0, math.rad(45), 0) }
	)

	local spireBot = _createHoloPart(
		model,
		"OctaSpireBot",
		Vector3.new(0.52, 1.15, 0.52),
		cyan,
		Enum.Material.Neon,
		0.12,
		nil
	)
	table.insert(
		bodyParts,
		{ part = spireBot, localCF = CFrame.new(0, -1.05, 0) * CFrame.Angles(0, math.rad(45), 0) }
	)

	local nucleus = _createHoloPart(
		model,
		"AbyssalNucleus",
		Vector3.new(0.95, 0.95, 0.95),
		cyan,
		Enum.Material.Neon,
		0.05,
		Enum.PartType.Ball
	)
	table.insert(bodyParts, { part = nucleus, localCF = CFrame.identity })

	-- Dual Orbital Gyroscopic Rings
	_addSegmentedRing(
		model,
		ringAParts,
		"FusionOrbitA",
		2.25,
		10,
		0.1,
		violet,
		0.15,
		CFrame.Angles(math.rad(34), 0, math.rad(22))
	)
	_addSegmentedRing(
		model,
		ringBParts,
		"FusionOrbitB",
		2.65,
		12,
		0.09,
		cyan,
		0.18,
		CFrame.Angles(math.rad(-32), math.rad(25), math.rad(-28))
	)
end

local function _updateHoloBeamCFrame(holo: HoloAssembly): ()
	if holo.beamPart.Parent then
		holo.beamPart.CFrame = CFrame.new(
			holo.anchorPos - Vector3.new(0, holo.beamHeight * 0.5 + 0.35, 0)
		) * CFrame.Angles(0, 0, math.rad(90))
	end
end

local function _buildStationHologram(station: StationKey, anchorPos: Vector3): HoloAssembly
	local folder = _ensureHoloFolder()
	local existing = folder:FindFirstChild("BazaarHolo_" .. station)
	if existing then
		existing:Destroy()
	end

	local model = Instance.new("Model")
	model.Name = "BazaarHolo_" .. station
	model.Parent = folder

	local accentColor = if station == "Forge"
		then Color3.fromRGB(255, 155, 48)
		elseif station == "Gadgets" then Color3.fromRGB(0, 225, 255)
		else Color3.fromRGB(185, 65, 255)

	local beamHeight = 3.2
	local beam = _createHoloPart(
		model,
		"ProjectionBeam",
		Vector3.new(beamHeight, 2.2, 2.2),
		accentColor,
		Enum.Material.ForceField,
		0.76,
		Enum.PartType.Cylinder
	)

	local coreLight = Instance.new("PointLight")
	coreLight.Name = "HoloLight"
	coreLight.Color = accentColor
	coreLight.Brightness = 3.2
	coreLight.Range = 18
	coreLight.Parent = beam

	local bodyParts: { HoloPartEntry } = {}
	local ringAParts: { HoloPartEntry } = {}
	local ringBParts: { HoloPartEntry } = {}

	local phaseOffset = 0
	local spinSpeed = 1.05
	local ringASpeed = -1.65
	local ringBSpeed = 1.35

	if station == "Forge" then
		_buildForgeHologram(model, bodyParts, ringAParts)
		phaseOffset = 0
		spinSpeed = 1.05
		ringASpeed = -1.5
	elseif station == "Gadgets" then
		_buildGadgetsHologram(model, bodyParts, ringAParts)
		phaseOffset = 2.1
		spinSpeed = 0.92
		ringASpeed = 1.85
	else
		_buildFusionHologram(model, bodyParts, ringAParts, ringBParts)
		phaseOffset = 4.2
		spinSpeed = 0.85
		ringASpeed = -1.45
		ringBSpeed = 1.75
	end

	local assembly: HoloAssembly = {
		station = station,
		rootModel = model,
		anchorPos = anchorPos,
		phaseOffset = phaseOffset,
		spinSpeed = spinSpeed,
		ringASpeed = ringASpeed,
		ringBSpeed = ringBSpeed,
		beamPart = beam,
		beamHeight = beamHeight,
		coreLight = coreLight,
		bodyParts = bodyParts,
		ringAParts = ringAParts,
		ringBParts = ringBParts,
	}

	_updateHoloBeamCFrame(assembly)
	return assembly
end

local function _updateSingleHologram(holo: HoloAssembly, t: number): ()
	if not holo.rootModel.Parent then
		return
	end
	local hoverY = math.sin(t * 1.85 + holo.phaseOffset) * HOLO_HOVER_AMPLITUDE
	local centerCF = CFrame.new(holo.anchorPos + Vector3.new(0, hoverY, 0))
	local bodyCF = centerCF * CFrame.Angles(0, t * holo.spinSpeed + holo.phaseOffset, 0)

	for _, item in ipairs(holo.bodyParts) do
		if item.part.Parent then
			item.part.CFrame = bodyCF * item.localCF
		end
	end

	local ringACF = centerCF * CFrame.Angles(0, t * holo.ringASpeed + holo.phaseOffset, 0)
	for _, item in ipairs(holo.ringAParts) do
		if item.part.Parent then
			item.part.CFrame = ringACF * item.localCF
		end
	end

	if #holo.ringBParts > 0 then
		local ringBCF = centerCF * CFrame.Angles(t * 0.65, t * holo.ringBSpeed, 0)
		for _, item in ipairs(holo.ringBParts) do
			if item.part.Parent then
				item.part.CFrame = ringBCF * item.localCF
			end
		end
	end

	if holo.coreLight.Parent then
		holo.coreLight.Brightness = 2.6 + 0.9 * (0.5 + 0.5 * math.sin(t * 3.2 + holo.phaseOffset))
	end
end

local function _ensureAllHolograms(): ()
	-- Auf der Insel gibt es den alten Basar nicht: die Hologramme schwebten im Nichts
	if require(game:GetService("ReplicatedStorage").Shared.config.FeatureFlags).NEW_ISLAND then
		return
	end
	local stations: { StationKey } =
		{ "Forge" :: StationKey, "Gadgets" :: StationKey, "Fusion" :: StationKey }
	for stationIdx = 1, #stations do
		local station: StationKey = stations[stationIdx]
		local projector = _projectorParts[station]
		local pos = if projector and projector.Parent
			then projector.Position + Vector3.new(0, HOLO_PROJECTOR_Y_OFFSET, 0)
			else FALLBACK_HOLO_POSITIONS[station]

		local existing = _holoAssemblies[station]
		if existing and existing.rootModel.Parent then
			existing.anchorPos = pos
			_updateHoloBeamCFrame(existing)
			_updateSingleHologram(existing, _elapsed)
		else
			local created = _buildStationHologram(station, pos)
			_holoAssemblies[station] = created
			_updateSingleHologram(created, _elapsed)
		end
	end
	_recomputeHubCenter()
end

local function _registerProjector(inst: Instance): ()
	local stationOpt = _inferProjectorStation(inst)
	if stationOpt == nil then
		return
	end
	local station: StationKey = stationOpt :: StationKey
	local basePart = _getProjectorBasePart(inst)
	if not basePart then
		return
	end
	if require(game:GetService("ReplicatedStorage").Shared.config.FeatureFlags).NEW_ISLAND then
		return
	end
	_projectorParts[station] = basePart

	local holo = _holoAssemblies[station]
	local anchorPos = basePart.Position + Vector3.new(0, HOLO_PROJECTOR_Y_OFFSET, 0)
	if holo and holo.rootModel.Parent then
		holo.anchorPos = anchorPos
		_updateHoloBeamCFrame(holo)
		_updateSingleHologram(holo, _elapsed)
	else
		local created = _buildStationHologram(station, anchorPos)
		_holoAssemblies[station] = created
		_updateSingleHologram(created, _elapsed)
	end
	_recomputeHubCenter()

	local ancestryConn: RBXScriptConnection
	ancestryConn = basePart.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			if ancestryConn.Connected then
				ancestryConn:Disconnect()
			end
			if _projectorParts[station] == basePart then
				_projectorParts[station] = nil
				local existingHolo = _holoAssemblies[station]
				if existingHolo then
					existingHolo.anchorPos = FALLBACK_HOLO_POSITIONS[station]
					_updateHoloBeamCFrame(existingHolo)
				end
			end
		end
	end)
	table.insert(_arenaConns, ancestryConn)
end

local function _cleanupNpcEntry(entry: CachedNpc): ()
	for _, conn in ipairs(entry.conns) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(entry.conns)

	if entry.sparkAnchor and entry.sparkAnchor.Parent then
		entry.sparkAnchor:Destroy()
	end
	if entry.visorLight and entry.visorLight.Parent then
		entry.visorLight:Destroy()
	end
	if entry.toolLight and entry.toolLight.Parent then
		entry.toolLight:Destroy()
	end
end

local function _removeNpcFromCache(model: Model): ()
	local entry = _cachedNpcs[model]
	if not entry then
		return
	end
	_cachedNpcs[model] = nil
	_cleanupNpcEntry(entry)

	for i = #_npcList, 1, -1 do
		if _npcList[i] == entry then
			table.remove(_npcList, i)
			break
		end
	end
	_recomputeHubCenter()
end

local function _collectToolParts(
	toolInst: Instance,
	rightArmCF: CFrame,
	anchoredOut: { RelativePartEntry },
	glowOut: { BasePart }
): BasePart?
	local rootPart: BasePart? = nil
	local function inspectPart(part: BasePart): ()
		if not rootPart then
			rootPart = part
		end
		if part.Anchored then
			table.insert(anchoredOut, {
				part = part,
				relCF = rightArmCF:ToObjectSpace(part.CFrame),
			})
		end
		if part.Material == Enum.Material.Neon or part == rootPart then
			table.insert(glowOut, part)
		end
	end

	if toolInst:IsA("BasePart") then
		inspectPart(toolInst)
	elseif toolInst:IsA("Model") then
		if toolInst.PrimaryPart then
			rootPart = toolInst.PrimaryPart
		end
		-- One-time cache scan outside RenderStepped/Heartbeat
		for _, desc in ipairs(toolInst:GetDescendants()) do
			if desc:IsA("BasePart") then
				inspectPart(desc)
			end
		end
	end
	return rootPart
end

local function _cacheNpcModel(model: Model): ()
	if _cachedNpcs[model] then
		return
	end
	local roleOpt = _inferStationRole(model)
	if roleOpt == nil then
		return
	end
	local role: StationKey = roleOpt :: StationKey
	local torsoInst = model:FindFirstChild("Torso")
	if not (torsoInst and torsoInst:IsA("BasePart")) then
		return
	end

	local torso = torsoInst
	local restTorsoCF = torso.CFrame

	local headInst = model:FindFirstChild("Head")
	local head: BasePart? = if headInst and headInst:IsA("BasePart") then headInst else nil
	local headRelTorso = if head
		then restTorsoCF:ToObjectSpace(head.CFrame)
		else CFrame.new(0, 2.3, 0)

	local visorInst = model:FindFirstChild("Visor")
	local visor: BasePart? = if visorInst and visorInst:IsA("BasePart") then visorInst else nil
	local visorRestColor = if visor then visor.Color else Color3.fromRGB(0, 235, 255)
	local visorRelHead = if visor and head
		then head.CFrame:ToObjectSpace(visor.CFrame)
		else CFrame.new(0, 0.1, 0.78)

	local leftArmInst = model:FindFirstChild("LeftArm")
	local leftArm: BasePart? = if leftArmInst and leftArmInst:IsA("BasePart")
		then leftArmInst
		else nil
	local leftArmRelTorso = if leftArm
		then restTorsoCF:ToObjectSpace(leftArm.CFrame)
		else CFrame.new(-1.55, 0, 0)
	local leftArmShoulderOffset = if leftArm
		then Vector3.new(0, leftArm.Size.Y * 0.42, 0)
		else Vector3.new(0, 0.9, 0)

	local rightArmInst = model:FindFirstChild("RightArm")
	local rightArm: BasePart? = if rightArmInst and rightArmInst:IsA("BasePart")
		then rightArmInst
		else nil
	local rightArmRelTorso = if rightArm
		then restTorsoCF:ToObjectSpace(rightArm.CFrame)
		else CFrame.new(1.55, 0, 0)
	local rightArmShoulderOffset = if rightArm
		then Vector3.new(0, rightArm.Size.Y * 0.42, 0)
		else Vector3.new(0, 0.9, 0)

	local leftLegInst = model:FindFirstChild("LeftLeg")
	local leftLeg: BasePart? = if leftLegInst and leftLegInst:IsA("BasePart")
		then leftLegInst
		else nil
	local leftLegRelTorso = if leftLeg
		then restTorsoCF:ToObjectSpace(leftLeg.CFrame)
		else CFrame.new(-0.55, -2.2, 0)

	local rightLegInst = model:FindFirstChild("RightLeg")
	local rightLeg: BasePart? = if rightLegInst and rightLegInst:IsA("BasePart")
		then rightLegInst
		else nil
	local rightLegRelTorso = if rightLeg
		then restTorsoCF:ToObjectSpace(rightLeg.CFrame)
		else CFrame.new(0.55, -2.2, 0)

	local anchoredToolParts: { RelativePartEntry } = {}
	local toolGlowParts: { BasePart } = {}
	local toolRoot: BasePart? = nil
	local expectedToolName = STATION_TOOL_NAMES[role]
	local toolInst = model:FindFirstChild(expectedToolName)
	if not toolInst then
		toolInst = model:FindFirstChild("ForgeHammer")
			or model:FindFirstChild("HoloScannerPad")
			or model:FindFirstChild("ReactorProbe")
	end
	if toolInst and rightArm then
		toolRoot = _collectToolParts(toolInst, rightArm.CFrame, anchoredToolParts, toolGlowParts)
	end

	-- Optional client VFX enhancers created ONCE during caching
	local visorLight: PointLight? = nil
	if role == "Gadgets" and visor then
		local light = Instance.new("PointLight")
		light.Name = "BazaarVisorPulseLight"
		light.Color = Color3.fromRGB(0, 235, 255)
		light.Brightness = 1.8
		light.Range = 10
		light.Parent = visor
		visorLight = light
	end

	local toolLight: PointLight? = nil
	if (role == "Gadgets" or role == "Fusion") and toolRoot then
		local light = Instance.new("PointLight")
		light.Name = "BazaarToolGlowLight"
		light.Color = if role == "Fusion"
			then Color3.fromRGB(185, 70, 255)
			else Color3.fromRGB(40, 235, 255)
		light.Brightness = 2.0
		light.Range = 12
		light.Parent = toolRoot
		toolLight = light
	end

	local sparkAnchor: BasePart? = nil
	local sparkEmitter: ParticleEmitter? = nil
	local sparkLight: PointLight? = nil
	if role == "Forge" then
		local folder = _ensureHoloFolder()
		local anchor = Instance.new("Part")
		anchor.Name = "KlangAnvilSparkAnchor"
		anchor.Size = Vector3.new(0.3, 0.3, 0.3)
		anchor.Transparency = 1
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.CastShadow = false
		anchor.CFrame = restTorsoCF * CFrame.new(1.15, -0.35, 1.55)
		anchor.Parent = folder

		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "KlangForgeSparks"
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 175)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 170, 45)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 70, 20)),
		})
		emitter.LightEmission = 1
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.24),
			NumberSequenceKeypoint.new(0.6, 0.14),
			NumberSequenceKeypoint.new(1, 0.02),
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Lifetime = NumberRange.new(0.25, 0.52)
		emitter.Rate = 0
		emitter.Speed = NumberRange.new(10, 22)
		emitter.SpreadAngle = Vector2.new(68, 68)
		emitter.EmissionDirection = Enum.NormalId.Top
		emitter.Acceleration = Vector3.new(0, -42, 0)
		emitter.Parent = anchor

		local light = Instance.new("PointLight")
		light.Name = "KlangSparkFlashLight"
		light.Color = Color3.fromRGB(255, 185, 65)
		light.Brightness = 0
		light.Range = 16
		light.Parent = anchor

		sparkAnchor = anchor
		sparkEmitter = emitter
		sparkLight = light
	end

	local entry: CachedNpc = {
		model = model,
		role = role :: StationKey,
		basePos = restTorsoCF.Position,
		restTorsoCF = restTorsoCF,
		torso = torso,
		head = head,
		headRelTorso = headRelTorso,
		visor = visor,
		visorRestColor = visorRestColor,
		visorRelHead = visorRelHead,
		visorLight = visorLight,
		leftArm = leftArm,
		leftArmRelTorso = leftArmRelTorso,
		leftArmShoulderOffset = leftArmShoulderOffset,
		rightArm = rightArm,
		rightArmRelTorso = rightArmRelTorso,
		rightArmShoulderOffset = rightArmShoulderOffset,
		leftLeg = leftLeg,
		leftLegRelTorso = leftLegRelTorso,
		rightLeg = rightLeg,
		rightLegRelTorso = rightLegRelTorso,
		toolRoot = toolRoot,
		anchoredToolParts = anchoredToolParts,
		toolGlowParts = toolGlowParts,
		toolLight = toolLight,
		sparkAnchor = sparkAnchor,
		sparkEmitter = sparkEmitter,
		sparkLight = sparkLight,
		lastStrikeCycle = -1,
		sparkFlashUntil = 0,
		smoothYaw = 0,
		smoothPitch = 0,
		conns = {},
	}

	local ancestryConn = model.AncestryChanged:Connect(function(_, parent)
		if parent == nil or not model:IsDescendantOf(Workspace) then
			_removeNpcFromCache(model)
		end
	end)
	table.insert(entry.conns, ancestryConn)

	local descRemConn = model.DescendantRemoving:Connect(function(desc: Instance)
		if desc == entry.torso then
			_removeNpcFromCache(model)
			return
		end
		if desc == entry.head then
			entry.head = nil
		elseif desc == entry.visor then
			entry.visor = nil
		elseif desc == entry.leftArm then
			entry.leftArm = nil
		elseif desc == entry.rightArm then
			entry.rightArm = nil
		elseif desc == entry.leftLeg then
			entry.leftLeg = nil
		elseif desc == entry.rightLeg then
			entry.rightLeg = nil
		elseif desc == entry.toolRoot then
			entry.toolRoot = nil
		end
		if desc:IsA("BasePart") then
			for i = #entry.anchoredToolParts, 1, -1 do
				if entry.anchoredToolParts[i].part == desc then
					table.remove(entry.anchoredToolParts, i)
				end
			end
			for i = #entry.toolGlowParts, 1, -1 do
				if entry.toolGlowParts[i] == desc then
					table.remove(entry.toolGlowParts, i)
				end
			end
		end
	end)
	table.insert(entry.conns, descRemConn)

	-- Catch late-replicated limbs or station props after the Model is added
	local childAddedConn = model.ChildAdded:Connect(function(child: Instance)
		if child:IsA("BasePart") then
			if child.Name == "Head" and not entry.head then
				entry.head = child
				entry.headRelTorso = entry.restTorsoCF:ToObjectSpace(child.CFrame)
			elseif child.Name == "Visor" and not entry.visor then
				entry.visor = child
				entry.visorRestColor = child.Color
				if entry.head then
					entry.visorRelHead = entry.head.CFrame:ToObjectSpace(child.CFrame)
				end
			elseif child.Name == "LeftArm" and not entry.leftArm then
				entry.leftArm = child
				entry.leftArmRelTorso = entry.restTorsoCF:ToObjectSpace(child.CFrame)
				entry.leftArmShoulderOffset = Vector3.new(0, child.Size.Y * 0.42, 0)
			elseif child.Name == "RightArm" and not entry.rightArm then
				entry.rightArm = child
				entry.rightArmRelTorso = entry.restTorsoCF:ToObjectSpace(child.CFrame)
				entry.rightArmShoulderOffset = Vector3.new(0, child.Size.Y * 0.42, 0)
			elseif child.Name == "LeftLeg" and not entry.leftLeg then
				entry.leftLeg = child
				entry.leftLegRelTorso = entry.restTorsoCF:ToObjectSpace(child.CFrame)
			elseif child.Name == "RightLeg" and not entry.rightLeg then
				entry.rightLeg = child
				entry.rightLegRelTorso = entry.restTorsoCF:ToObjectSpace(child.CFrame)
			end
		end
		if child.Name == expectedToolName and entry.rightArm and not entry.toolRoot then
			entry.toolRoot = _collectToolParts(
				child,
				entry.restTorsoCF * entry.rightArmRelTorso,
				entry.anchoredToolParts,
				entry.toolGlowParts
			)
		end
	end)
	table.insert(entry.conns, childAddedConn)

	_cachedNpcs[model] = entry
	table.insert(_npcList, entry)
	_recomputeHubCenter()
end

local function _bindNpcFolder(npcFolder: Instance): ()
	if _trackedNpcFolder == npcFolder then
		return
	end
	if _npcFolderConn and _npcFolderConn.Connected then
		_npcFolderConn:Disconnect()
		_npcFolderConn = nil
	end
	_trackedNpcFolder = npcFolder

	for _, child in ipairs(npcFolder:GetChildren()) do
		if child:IsA("Model") then
			_cacheNpcModel(child)
		end
	end

	_npcFolderConn = npcFolder.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Model") then
			-- Brief defer so server finishes parenting Torso/limbs before we snapshot rest CFrames
			task.defer(function()
				if child.Parent then
					_cacheNpcModel(child)
				end
			end)
		end
	end)
end

local function _bindArena(arena: Instance): ()
	if _trackedArena == arena then
		return
	end
	for _, conn in ipairs(_arenaConns) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(_arenaConns)
	_trackedArena = arena

	-- ONE-TIME initial scan outside RenderStepped/Heartbeat
	local existingNpcs = arena:FindFirstChild("BlackMarketNpcs")
	if existingNpcs then
		_bindNpcFolder(existingNpcs)
	end

	for _, desc in ipairs(arena:GetDescendants()) do
		if _inferProjectorStation(desc) ~= nil then
			_registerProjector(desc)
		end
	end

	local descAddedConn = arena.DescendantAdded:Connect(function(desc: Instance)
		if desc.Name == "BlackMarketNpcs" then
			_bindNpcFolder(desc)
		elseif _inferProjectorStation(desc) ~= nil then
			task.defer(function()
				if desc.Parent then
					_registerProjector(desc)
				end
			end)
		end
	end)
	table.insert(_arenaConns, descAddedConn)
end

local function _isWithinActiveRange(): (boolean, Vector3?)
	local lookTarget: Vector3? = nil
	local active = false

	local character = _localPlayer.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if hrp and hrp:IsA("BasePart") then
		local playerPos = hrp.Position
		lookTarget = playerPos
		if (playerPos - _hubCenter).Magnitude <= PLAYER_ACTIVE_RANGE then
			active = true
		end
	end

	local camera = Workspace.CurrentCamera
	if camera then
		local camPos = camera.CFrame.Position
		if (camPos - _hubCenter).Magnitude <= CAMERA_ACTIVE_RANGE then
			active = true
			if not lookTarget then
				lookTarget = camPos
			end
		end
	end

	return active, lookTarget
end

local function _computeClampedHeadAngles(
	headRestWorldCF: CFrame,
	lookTarget: Vector3?,
	maxYaw: number,
	maxPitch: number
): (number, number)
	if not lookTarget then
		return 0, 0
	end
	local localTarget = headRestWorldCF:PointToObjectSpace(lookTarget)
	local horizDist = math.sqrt(localTarget.X * localTarget.X + localTarget.Z * localTarget.Z)
	if horizDist < 0.25 or localTarget.Z > 1.5 then
		-- Target behind NPC: gently return toward neutral forward
		return 0, 0
	end
	local yaw = math.atan2(-localTarget.X, -localTarget.Z)
	local pitch = math.atan2(localTarget.Y, horizDist)
	return math.clamp(yaw, -maxYaw, maxYaw), math.clamp(pitch, -maxPitch, maxPitch)
end

local function _applyToolTransform(entry: CachedNpc, rightArmCF: CFrame): ()
	for _, toolEntry in ipairs(entry.anchoredToolParts) do
		if toolEntry.part.Parent then
			toolEntry.part.CFrame = rightArmCF * toolEntry.relCF
		end
	end
end

local function _animateKlang(
	entry: CachedNpc,
	t: number,
	dt: number,
	lookTarget: Vector3?,
	lowVfx: boolean
): ()
	local cycleCount = math.floor(t / KLANG_CYCLE_PERIOD)
	local phase = (t % KLANG_CYCLE_PERIOD) / KLANG_CYCLE_PERIOD

	-- Rhythmic blacksmith strike curve: lift -> rapid downward hammer strike -> rebound -> settle
	local swingPitch: number
	local torsoLean: number
	if phase < 0.36 then
		local u = phase / 0.36
		local ease = 1 - (1 - u) * (1 - u)
		swingPitch = ease * 0.92
		torsoLean = -ease * 0.09
	elseif phase < KLANG_STRIKE_PHASE then
		local u = (phase - 0.36) / (KLANG_STRIKE_PHASE - 0.36)
		local strike = u * u
		swingPitch = 0.92 - strike * 2.08
		torsoLean = -0.09 + strike * 0.24
	elseif phase < 0.74 then
		local u = (phase - KLANG_STRIKE_PHASE) / (0.74 - KLANG_STRIKE_PHASE)
		local bounce = math.sin(u * math.pi)
		swingPitch = -1.16 + u * 0.86 + bounce * 0.14
		torsoLean = 0.15 * (1 - u)
	else
		local u = (phase - 0.74) / 0.26
		swingPitch = -0.3 * (1 - u)
		torsoLean = 0
	end

	local breathY = math.sin(t * 2.6) * 0.05
	local torsoCF = entry.restTorsoCF
		* CFrame.new(0, breathY, 0)
		* CFrame.Angles(torsoLean, math.sin(t * 1.4) * 0.05, 0)
	entry.torso.CFrame = torsoCF

	local head = entry.head
	if head and head.Parent then
		local rawYaw, rawPitch = _computeClampedHeadAngles(
			entry.restTorsoCF * entry.headRelTorso,
			lookTarget,
			0.65,
			0.24
		)
		local lerpAlpha = math.min(1, dt * 6)
		entry.smoothYaw += (rawYaw - entry.smoothYaw) * lerpAlpha
		entry.smoothPitch += (rawPitch - entry.smoothPitch) * lerpAlpha
		local strikeNod = -torsoLean * 0.45
		local headCF = torsoCF
			* entry.headRelTorso
			* CFrame.Angles(entry.smoothPitch + strikeNod, entry.smoothYaw, 0)
		head.CFrame = headCF
		if entry.visor and entry.visor.Parent and entry.visor.Anchored then
			entry.visor.CFrame = headCF * entry.visorRelHead
		end
	end

	if entry.leftArm and entry.leftArm.Parent and entry.leftArm.Anchored then
		local leftPivot = entry.leftArmShoulderOffset
		local holdAngle = -0.32 + math.sin(t * 2.6) * 0.08
		entry.leftArm.CFrame = torsoCF
			* entry.leftArmRelTorso
			* CFrame.new(leftPivot)
			* CFrame.Angles(holdAngle, 0.12, 0.08)
			* CFrame.new(-leftPivot)
	end

	if entry.rightArm and entry.rightArm.Parent and entry.rightArm.Anchored then
		local rightPivot = entry.rightArmShoulderOffset
		local rightArmCF = torsoCF
			* entry.rightArmRelTorso
			* CFrame.new(rightPivot)
			* CFrame.Angles(swingPitch, -0.06, -0.08)
			* CFrame.new(-rightPivot)
		entry.rightArm.CFrame = rightArmCF
		_applyToolTransform(entry, rightArmCF)
	end

	-- Periodic golden welding/anvil spark bursts on hammer strike
	if phase >= KLANG_STRIKE_PHASE and entry.lastStrikeCycle ~= cycleCount then
		entry.lastStrikeCycle = cycleCount
		if not lowVfx and entry.sparkEmitter and entry.sparkAnchor and entry.sparkAnchor.Parent then
			if entry.toolRoot and entry.toolRoot.Parent then
				entry.sparkAnchor.CFrame =
					CFrame.new(entry.toolRoot.Position + Vector3.new(0, -0.35, 0))
			end
			entry.sparkEmitter:Emit(14)
			entry.sparkFlashUntil = t + 0.14
		end
	end

	if entry.sparkLight and entry.sparkLight.Parent then
		if not lowVfx and t < entry.sparkFlashUntil then
			local remain = (entry.sparkFlashUntil - t) / 0.14
			entry.sparkLight.Brightness = 5.5 * remain
		else
			entry.sparkLight.Brightness = 0
		end
	end
end

local function _animateSpark(entry: CachedNpc, t: number, dt: number, lookTarget: Vector3?): ()
	local breathY = math.sin(t * 2.2 + 1.1) * 0.06
	local torsoYaw = math.sin(t * 0.95) * 0.08
	local torsoCF = entry.restTorsoCF * CFrame.new(0, breathY, 0) * CFrame.Angles(0, torsoYaw, 0)
	entry.torso.CFrame = torsoCF

	local head = entry.head
	if head and head.Parent then
		local rawYaw, rawPitch = _computeClampedHeadAngles(
			entry.restTorsoCF * entry.headRelTorso,
			lookTarget,
			0.78,
			0.28
		)
		local scanGlance = math.sin(t * 1.35) * 0.12
		local lerpAlpha = math.min(1, dt * 7)
		entry.smoothYaw += (rawYaw - entry.smoothYaw) * lerpAlpha
		entry.smoothPitch += (rawPitch - entry.smoothPitch) * lerpAlpha
		local headCF = torsoCF
			* entry.headRelTorso
			* CFrame.Angles(
				entry.smoothPitch,
				entry.smoothYaw + scanGlance * 0.45,
				math.sin(t * 1.1) * 0.04
			)
		head.CFrame = headCF
		if entry.visor and entry.visor.Parent and entry.visor.Anchored then
			entry.visor.CFrame = headCF * entry.visorRelHead
		end
	end

	-- Cyan visor glow pulse
	local visorPulse = 0.5 + 0.5 * math.sin(t * 4.4)
	if entry.visor and entry.visor.Parent then
		entry.visor.Color = Color3.fromRGB(0, 145, 210)
			:Lerp(Color3.fromRGB(130, 250, 255), visorPulse)
	end
	if entry.visorLight and entry.visorLight.Parent then
		entry.visorLight.Brightness = 1.1 + visorPulse * 1.9
	end

	-- LeftArm holds steady
	if entry.leftArm and entry.leftArm.Parent and entry.leftArm.Anchored then
		local leftPivot = entry.leftArmShoulderOffset
		entry.leftArm.CFrame = torsoCF
			* entry.leftArmRelTorso
			* CFrame.new(leftPivot)
			* CFrame.Angles(-0.08 + math.sin(t * 1.5) * 0.03, 0, 0.05)
			* CFrame.new(-leftPivot)
	end

	-- RightArm + HoloScannerPad performs smooth tactical scan sweeps
	if entry.rightArm and entry.rightArm.Parent and entry.rightArm.Anchored then
		local rightPivot = entry.rightArmShoulderOffset
		local sweepYaw = math.sin(t * 1.65) * 0.54
		local sweepPitch = -0.62 + math.cos(t * 3.3) * 0.09
		local rightArmCF = torsoCF
			* entry.rightArmRelTorso
			* CFrame.new(rightPivot)
			* CFrame.Angles(sweepPitch, sweepYaw, -0.1)
			* CFrame.new(-rightPivot)
		entry.rightArm.CFrame = rightArmCF
		_applyToolTransform(entry, rightArmCF)
	end

	if entry.toolLight and entry.toolLight.Parent then
		entry.toolLight.Brightness = 1.4 + visorPulse * 1.6
	end
end

local function _animateVex(entry: CachedNpc, t: number, dt: number, lookTarget: Vector3?): ()
	local hoverY = 0.35 + math.sin(t * 2.1) * 0.38
	local swayRoll = math.sin(t * 1.25) * 0.06
	local swayPitch = math.cos(t * 1.5) * 0.04
	local torsoCF = entry.restTorsoCF
		* CFrame.new(0, hoverY, 0)
		* CFrame.Angles(swayPitch, math.sin(t * 0.8) * 0.09, swayRoll)
	entry.torso.CFrame = torsoCF

	-- Hovering legs drift gently beneath Vex
	if entry.leftLeg and entry.leftLeg.Parent and entry.leftLeg.Anchored then
		entry.leftLeg.CFrame = torsoCF
			* entry.leftLegRelTorso
			* CFrame.Angles(math.sin(t * 2.1) * 0.1 + 0.08, 0, 0.04)
	end
	if entry.rightLeg and entry.rightLeg.Parent and entry.rightLeg.Anchored then
		entry.rightLeg.CFrame = torsoCF
			* entry.rightLegRelTorso
			* CFrame.Angles(math.cos(t * 2.1) * 0.1 + 0.08, 0, -0.04)
	end

	local head = entry.head
	if head and head.Parent then
		local rawYaw, rawPitch = _computeClampedHeadAngles(
			entry.restTorsoCF * entry.headRelTorso,
			lookTarget,
			0.62,
			0.22
		)
		local lerpAlpha = math.min(1, dt * 5)
		entry.smoothYaw += (rawYaw - entry.smoothYaw) * lerpAlpha
		entry.smoothPitch += (rawPitch - entry.smoothPitch) * lerpAlpha
		local headCF = torsoCF
			* entry.headRelTorso
			* CFrame.Angles(entry.smoothPitch, entry.smoothYaw, -swayRoll * 1.1)
		head.CFrame = headCF
		if entry.visor and entry.visor.Parent and entry.visor.Anchored then
			entry.visor.CFrame = headCF * entry.visorRelHead
		end
	end

	-- Dual-arm inspection gesture
	if entry.leftArm and entry.leftArm.Parent and entry.leftArm.Anchored then
		local leftPivot = entry.leftArmShoulderOffset
		local leftPitch = -0.58 + math.sin(t * 1.9 + 0.6) * 0.18
		local leftYaw = 0.24 + math.cos(t * 1.4) * 0.16
		entry.leftArm.CFrame = torsoCF
			* entry.leftArmRelTorso
			* CFrame.new(leftPivot)
			* CFrame.Angles(leftPitch, leftYaw, 0.16)
			* CFrame.new(-leftPivot)
	end

	if entry.rightArm and entry.rightArm.Parent and entry.rightArm.Anchored then
		local rightPivot = entry.rightArmShoulderOffset
		local rightPitch = -0.66 + math.cos(t * 1.9) * 0.18
		local rightYaw = -0.24 - math.sin(t * 1.4) * 0.16
		local rightArmCF = torsoCF
			* entry.rightArmRelTorso
			* CFrame.new(rightPivot)
			* CFrame.Angles(rightPitch, rightYaw, -0.16)
			* CFrame.new(-rightPivot)
		entry.rightArm.CFrame = rightArmCF
		_applyToolTransform(entry, rightArmCF)
	end

	-- ReactorProbe pulsing violet-cyan energy
	local energyPulse = 0.5 + 0.5 * math.sin(t * 3.8)
	local probeColor = Color3.fromRGB(185, 60, 255):Lerp(Color3.fromRGB(60, 240, 255), energyPulse)
	for _, glowPart in ipairs(entry.toolGlowParts) do
		if glowPart.Parent then
			glowPart.Color = probeColor
		end
	end
	if entry.toolLight and entry.toolLight.Parent then
		entry.toolLight.Color = probeColor
		entry.toolLight.Brightness = 1.6 + energyPulse * 2.4
	end
end

local function _updateHolograms(t: number): ()
	for _, holo in pairs(_holoAssemblies) do
		_updateSingleHologram(holo, t)
	end
end

local function _uncacheDockTrophy(inst: Instance): ()
	local entry = _cachedDockTrophies[inst]
	if not entry then
		return
	end
	_cachedDockTrophies[inst] = nil
	for _, conn in ipairs(entry.conns) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	for i = #_dockTrophyList, 1, -1 do
		if _dockTrophyList[i] == entry then
			table.remove(_dockTrophyList, i)
			break
		end
	end
end

local function _clearAllDockTrophies(): ()
	for _, entry in ipairs(_dockTrophyList) do
		for _, conn in ipairs(entry.conns) do
			if conn.Connected then
				conn:Disconnect()
			end
		end
	end
	table.clear(_dockTrophyList)
	table.clear(_cachedDockTrophies)
end

local function _cacheDockTrophy(inst: Instance): ()
	if _cachedDockTrophies[inst] then
		return
	end
	if inst:GetAttribute("IsAnimatedDockTrophy") ~= true then
		return
	end

	local model: Model? = nil
	local part: BasePart? = nil
	local restCF: CFrame
	if inst:IsA("Model") then
		model = inst
		restCF = inst:GetPivot()
	elseif inst:IsA("BasePart") then
		part = inst
		restCF = inst.CFrame
	else
		return
	end

	local emitters: { ParticleEmitter } = {}
	for _, desc in ipairs(inst:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			table.insert(emitters, desc)
		end
	end

	_dockTrophyCounter += 1
	local entry: DockTrophyEntry = {
		instance = inst,
		model = model,
		part = part,
		restCF = restCF,
		phase = (_dockTrophyCounter * 0.85) % (math.pi * 2),
		emitters = emitters,
		conns = {},
	}

	local destroyConn = inst.Destroying:Connect(function()
		_uncacheDockTrophy(inst)
	end)
	table.insert(entry.conns, destroyConn)

	_cachedDockTrophies[inst] = entry
	table.insert(_dockTrophyList, entry)
end

local function _bindDockTrophiesFolder(folder: Instance): ()
	if _trackedDockTrophies == folder then
		return
	end
	for _, conn in ipairs(_dockTrophyConns) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(_dockTrophyConns)
	_clearAllDockTrophies()
	_trackedDockTrophies = folder

	-- ONE-TIME initial scan outside RenderStepped/Heartbeat
	for _, desc in ipairs(folder:GetDescendants()) do
		if
			(desc:IsA("Model") or desc:IsA("BasePart"))
			and desc:GetAttribute("IsAnimatedDockTrophy") == true
		then
			_cacheDockTrophy(desc)
		end
	end

	local addedConn = folder.ChildAdded:Connect(function(child: Instance)
		task.defer(function()
			if not child.Parent then
				return
			end
			if
				(child:IsA("Model") or child:IsA("BasePart"))
				and child:GetAttribute("IsAnimatedDockTrophy") == true
			then
				_cacheDockTrophy(child)
			else
				for _, desc in ipairs(child:GetDescendants()) do
					if
						(desc:IsA("Model") or desc:IsA("BasePart"))
						and desc:GetAttribute("IsAnimatedDockTrophy") == true
					then
						_cacheDockTrophy(desc)
					end
				end
			end
		end)
	end)
	table.insert(_dockTrophyConns, addedConn)

	local removedConn = folder.ChildRemoved:Connect(function(child: Instance)
		_uncacheDockTrophy(child)
		for i = #_dockTrophyList, 1, -1 do
			local entry = _dockTrophyList[i]
			if not entry.instance.Parent or entry.instance:IsDescendantOf(child) then
				_uncacheDockTrophy(entry.instance)
			end
		end
	end)
	table.insert(_dockTrophyConns, removedConn)

	local folderDestroyingConn = folder.Destroying:Connect(function()
		if _trackedDockTrophies == folder then
			_trackedDockTrophies = nil
			_clearAllDockTrophies()
		end
	end)
	table.insert(_dockTrophyConns, folderDestroyingConn)
end

local function _updateDockTrophies(t: number, lowVfx: boolean): ()
	for _, entry in ipairs(_dockTrophyList) do
		if entry.instance.Parent then
			local bobY = math.sin(t * 2.2 + entry.phase) * 0.18
			local targetCF = entry.restCF * CFrame.new(0, bobY, 0) * CFrame.Angles(0, t * 0.85, 0)
			if entry.model then
				entry.model:PivotTo(targetCF)
			elseif entry.part then
				entry.part.CFrame = targetCF
			end

			for _, emitter in ipairs(entry.emitters) do
				if emitter.Parent then
					local wantEnabled = not lowVfx
					if emitter.Enabled ~= wantEnabled then
						emitter.Enabled = wantEnabled
					end
				end
			end
		end
	end
end

local function _onRenderStepped(dt: number): ()
	_elapsed += math.min(dt, 0.05)
	local t = _elapsed
	local lowVfx = _isLowVfx()

	_updateDockTrophies(t, lowVfx)

	local active, lookTarget = _isWithinActiveRange()
	if not active then
		return
	end

	for _, entry in ipairs(_npcList) do
		if entry.torso.Parent then
			if entry.role == "Forge" then
				_animateKlang(entry, t, dt, lookTarget, lowVfx)
			elseif entry.role == "Gadgets" then
				_animateSpark(entry, t, dt, lookTarget)
			else
				_animateVex(entry, t, dt, lookTarget)
			end
		end
	end

	_updateHolograms(t)
end

local function _cleanupAll(): ()
	for _, conn in ipairs(_globalConns) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(_globalConns)

	for _, conn in ipairs(_arenaConns) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(_arenaConns)

	for _, conn in ipairs(_dockTrophyConns) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(_dockTrophyConns)
	_trackedDockTrophies = nil
	_clearAllDockTrophies()

	if _npcFolderConn and _npcFolderConn.Connected then
		_npcFolderConn:Disconnect()
	end
	_npcFolderConn = nil
	_trackedNpcFolder = nil
	_trackedArena = nil

	for _, entry in ipairs(_npcList) do
		_cleanupNpcEntry(entry)
	end
	table.clear(_npcList)
	table.clear(_cachedNpcs)
	table.clear(_projectorParts)
	table.clear(_holoAssemblies)

	if _holoFolder and _holoFolder.Parent then
		_holoFolder:Destroy()
	end
	_holoFolder = nil
	_initialized = false
end

function BazaarHubAnimator.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_ensureHoloFolder()
	_ensureAllHolograms()

	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if arena then
		_bindArena(arena)
	end

	local dockTrophies = Workspace:FindFirstChild("DockTrophies")
	if dockTrophies then
		_bindDockTrophiesFolder(dockTrophies)
	end

	local wsChildConn = Workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == "ScrapTitanArena" then
			_bindArena(child)
		elseif child.Name == "DockTrophies" then
			_bindDockTrophiesFolder(child)
		end
	end)
	table.insert(_globalConns, wsChildConn)

	local wsRemovedConn = Workspace.ChildRemoved:Connect(function(child: Instance)
		if child == _trackedDockTrophies then
			for _, conn in ipairs(_dockTrophyConns) do
				if conn.Connected then
					conn:Disconnect()
				end
			end
			table.clear(_dockTrophyConns)
			_trackedDockTrophies = nil
			_clearAllDockTrophies()
		end
	end)
	table.insert(_globalConns, wsRemovedConn)

	local renderConn = RunService.RenderStepped:Connect(_onRenderStepped)
	table.insert(_globalConns, renderConn)

	local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
		if player == _localPlayer then
			_cleanupAll()
		end
	end)
	table.insert(_globalConns, removingConn)
end

return BazaarHubAnimator
