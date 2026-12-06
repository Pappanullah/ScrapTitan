--!strict

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local WorldZonesService = {}

local _zonesFolder: Folder? = nil

type PartSpec = {
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	materialVariant: string?,
	parent: Instance,
	shape: Enum.PartType?,
	canCollide: boolean?,
	transparency: number?,
	tag: string?,
}

local function _makePart(spec: PartSpec): Part
	local p = Instance.new("Part")
	p.Name = spec.name
	p.Size = spec.size
	p.CFrame = spec.cf
	p.Color = spec.color
	p.Material = spec.material
	if spec.materialVariant then
		p.MaterialVariant = spec.materialVariant
	end
	if spec.shape then
		p.Shape = spec.shape
	end
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = if spec.canCollide ~= nil then spec.canCollide else true
	p.Transparency = spec.transparency or 0
	p.Parent = spec.parent
	if spec.tag then
		CollectionService:AddTag(p, spec.tag)
	end
	return p
end

local function _makeWedge(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	materialVariant: string?,
	parent: Instance
): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material
	if materialVariant then
		w.MaterialVariant = materialVariant
	end
	w.Anchored = true
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = parent
	return w
end

local function _makeTruss(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	parent: Instance
): TrussPart
	local t = Instance.new("TrussPart")
	t.Name = name
	t.Size = size
	t.CFrame = cf
	t.Color = color
	t.Material = Enum.Material.Metal
	t.MaterialVariant = "ScrapGunmetal"
	t.Anchored = true
	t.Parent = parent
	return t
end

local function _addPointLight(
	parent: Instance,
	color: Color3,
	brightness: number,
	range: number
): PointLight
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = false
	light.Parent = parent
	return light
end

local function _addZoneVolume(
	parent: Instance,
	zoneId: string,
	zoneTitle: string,
	center: Vector3,
	size: Vector3
): Part
	local vol = _makePart({
		name = "ZoneVolume_" .. zoneId,
		size = size,
		cf = CFrame.new(center),
		color = Color3.fromRGB(0, 200, 255),
		material = Enum.Material.SmoothPlastic,
		parent = parent,
		canCollide = false,
		transparency = 1,
		tag = "WorldZoneVolume",
	})
	vol.CanQuery = false
	vol:SetAttribute("ZoneId", zoneId)
	vol:SetAttribute("ZoneTitle", zoneTitle)
	return vol
end

local function _addGroundedPier(
	parent: Instance,
	name: string,
	x: number,
	topY: number,
	z: number,
	radius: number,
	bottomY: number?,
	materialVariant: string?
): ()
	local minY = bottomY or -10
	local height = math.max(6, topY - minY)
	local midY = minY + height * 0.5
	_makePart({
		name = name,
		size = Vector3.new(height, radius * 2, radius * 2),
		cf = CFrame.new(x, midY, z) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(48, 54, 62),
		material = Enum.Material.Metal,
		materialVariant = materialVariant or "ScrapGunmetal",
		parent = parent,
		shape = Enum.PartType.Cylinder,
	})
	_makePart({
		name = name .. "_Footing",
		size = Vector3.new(radius * 2.8, 3, radius * 2.8),
		cf = CFrame.new(x, minY + 1.5, z),
		color = Color3.fromRGB(38, 42, 48),
		material = Enum.Material.Basalt,
		materialVariant = "ScrapMoltenSlag",
		parent = parent,
	})
end

local function _addGuardrailRun(
	parent: Instance,
	name: string,
	p1: Vector3,
	p2: Vector3,
	accentColor: Color3
): ()
	local diff = p2 - p1
	local len = diff.Magnitude
	if len < 1 then
		return
	end
	local mid = p1:Lerp(p2, 0.5)
	local look = CFrame.lookAt(mid, p2)

	_makePart({
		name = name .. "_TopRail",
		size = Vector3.new(0.28, 0.28, len),
		cf = look * CFrame.new(0, 3.2, 0),
		color = accentColor,
		material = Enum.Material.DiamondPlate,
		materialVariant = "ScrapHazardStripes",
		parent = parent,
	})
	_makePart({
		name = name .. "_MidRail",
		size = Vector3.new(0.2, 0.2, len),
		cf = look * CFrame.new(0, 1.7, 0),
		color = Color3.fromRGB(64, 70, 80),
		material = Enum.Material.Metal,
		materialVariant = "ScrapGunmetal",
		parent = parent,
	})

	local posts = math.max(2, math.floor(len / 12) + 1)
	for i = 0, posts - 1 do
		local alpha = i / math.max(1, posts - 1)
		local pos = p1:Lerp(p2, alpha)
		_makePart({
			name = string.format("%s_Post_%d", name, i + 1),
			size = Vector3.new(0.38, 3.4, 0.38),
			cf = CFrame.new(pos + Vector3.new(0, 1.7, 0)),
			color = Color3.fromRGB(48, 54, 64),
			material = Enum.Material.Metal,
			materialVariant = "ScrapGunmetal",
			parent = parent,
		})
	end
end

local function _addZoneSignGui(
	hostPart: Part,
	face: Enum.NormalId,
	title: string,
	subtitle: string,
	accentColor: Color3
): ()
	local gui = Instance.new("SurfaceGui")
	gui.Name = "ZoneSignGui"
	gui.Face = face
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 36
	gui.Parent = hostPart

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
	bg.BorderSizePixel = 0
	bg.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentColor
	stroke.Thickness = 3
	stroke.Parent = bg

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -16, 0.56, 0)
	titleLbl.Position = UDim2.fromOffset(8, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.Text = title
	titleLbl.TextColor3 = accentColor
	titleLbl.TextScaled = true
	titleLbl.Parent = bg

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -16, 0.34, 0)
	subLbl.Position = UDim2.new(0, 8, 0.6, 0)
	subLbl.BackgroundTransparency = 1
	subLbl.Font = Enum.Font.GothamBold
	subLbl.Text = subtitle
	subLbl.TextColor3 = Color3.fromRGB(220, 228, 238)
	subLbl.TextScaled = true
	subLbl.Parent = bg
end

local function _buildConnectedBridge(
	parent: Instance,
	name: string,
	startPos: Vector3,
	endPos: Vector3,
	width: number,
	deckVariant: string,
	accentColor: Color3
): ()
	local diff = endPos - startPos
	local len = diff.Magnitude
	local mid = startPos:Lerp(endPos, 0.5)
	local look = CFrame.lookAt(mid, endPos)

	_makePart({
		name = name .. "_Deck",
		size = Vector3.new(width, 1.8, len + 6),
		cf = look,
		color = Color3.fromRGB(70, 76, 86),
		material = Enum.Material.Metal,
		materialVariant = deckVariant,
		parent = parent,
	})

	for _, side in ipairs({ -1, 1 }) do
		local edgeOffset = Vector3.new(side * (width * 0.5 - 0.5), 0.9, 0)
		_makePart({
			name = name .. (if side < 0 then "_TrimL" else "_TrimR"),
			size = Vector3.new(1.0, 0.4, len + 4),
			cf = look * CFrame.new(edgeOffset),
			color = accentColor,
			material = Enum.Material.DiamondPlate,
			materialVariant = "ScrapHazardStripes",
			parent = parent,
		})
		local p1 = (look * CFrame.new(side * (width * 0.5 - 0.4), 0.9, len * 0.5)).Position
		local p2 = (look * CFrame.new(side * (width * 0.5 - 0.4), 0.9, -len * 0.5)).Position
		_addGuardrailRun(
			parent,
			name .. (if side < 0 then "_RailL" else "_RailR"),
			p1,
			p2,
			accentColor
		)
	end

	-- Grounded piers along bridge span
	for _, alpha in ipairs({ 0.2, 0.5, 0.8 }) do
		local p = startPos:Lerp(endPos, alpha)
		for _, side in ipairs({ -1, 1 }) do
			local pierPos = (CFrame.lookAt(p, endPos) * CFrame.new(side * (width * 0.42), 0, 0)).Position
			_addGroundedPier(
				parent,
				string.format("%s_Pier_%.0f_%d", name, alpha * 100, side),
				pierPos.X,
				p.Y - 0.8,
				pierPos.Z,
				1.5,
				-10
			)
		end
	end
end

-- =========================================================================
-- HUB UPGRADE: SALVAGE CITADEL (Z = -170 .. -270)
-- =========================================================================
local function _buildSalvageCitadel(root: Folder): ()
	local model = Instance.new("Model")
	model.Name = "Zone0_SalvageCitadel"
	model.Parent = root

	local hubY = TitanConfig.HUB_HEIGHT
	local topY = hubY + 1.0

	-- Grounded plaza extension north of BlackMarketHub (Z = -196 .. -268)
	_makePart({
		name = "CitadelPlazaDeck",
		size = Vector3.new(78, 2.4, 72),
		cf = CFrame.new(0, hubY - 0.2, -232),
		color = Color3.fromRGB(46, 52, 60),
		material = Enum.Material.Metal,
		materialVariant = "ScrapCarbonAlloy",
		parent = model,
	})

	for _, px in ipairs({ -30, 0, 30 }) do
		for _, pz in ipairs({ -205, -235, -260 }) do
			_addGroundedPier(
				model,
				string.format("CitadelPier_%d_%d", px, math.abs(pz)),
				px,
				hubY - 1,
				pz,
				2.6,
				-10,
				"ScrapGunmetal"
			)
		end
	end

	-- Monumental steel welcome arch at Z = -202
	for _, side in ipairs({ -1, 1 }) do
		local ax = side * 22
		_makePart({
			name = "CitadelArchPillar_" .. tostring(side),
			size = Vector3.new(4.5, 28, 4.5),
			cf = CFrame.new(ax, topY + 14, -202),
			color = Color3.fromRGB(54, 60, 70),
			material = Enum.Material.Metal,
			materialVariant = "ScrapGunmetal",
			parent = model,
		})
		_makeWedge(
			"CitadelArchButtress_" .. tostring(side),
			Vector3.new(4.2, 16, 8),
			CFrame.new(ax + side * 4.5, topY + 8, -202)
				* CFrame.Angles(0, if side > 0 then math.rad(-90) else math.rad(90), 0),
			Color3.fromRGB(64, 70, 82),
			Enum.Material.Metal,
			"ScrapCarbonAlloy",
			model
		)
		_addGroundedPier(model, "CitadelArchFooting_" .. tostring(side), ax, topY, -202, 3.0, -10)
	end

	local archHeader = _makePart({
		name = "CitadelArchBeam",
		size = Vector3.new(52, 5.5, 5.2),
		cf = CFrame.new(0, topY + 27, -202),
		color = Color3.fromRGB(40, 46, 54),
		material = Enum.Material.DiamondPlate,
		materialVariant = "ScrapHazardStripes",
		parent = model,
	})
	_addZoneSignGui(
		archHeader,
		Enum.NormalId.Front,
		"SALVAGE CITADEL",
		"SECTOR 0 // CENTRAL COMMAND",
		Color3.fromRGB(0, 225, 255)
	)
	_addZoneSignGui(
		archHeader,
		Enum.NormalId.Back,
		"SALVAGE CITADEL",
		"GATEWAY TO OUTER ZONES",
		Color3.fromRGB(255, 185, 55)
	)
	_addPointLight(archHeader, Color3.fromRGB(0, 220, 255), 2.0, 42)

	-- Illuminated floor guide strips pointing to Pit + Zones 1-4
	local guideSpecs = {
		{
			name = "Guide_Pit",
			start = Vector3.new(0, topY + 0.12, -208),
			dir = Vector3.new(0, 0, 1),
			len = 26,
			color = Color3.fromRGB(0, 225, 255),
			label = "THE PIT",
		},
		{
			name = "Guide_RustCanyon",
			start = Vector3.new(-10, topY + 0.12, -225),
			dir = Vector3.new(-1, 0, 0.35),
			len = 24,
			color = Color3.fromRGB(255, 165, 45),
			label = "ZONE 1: RUST CANYON",
		},
		{
			name = "Guide_MoltenFoundry",
			start = Vector3.new(10, topY + 0.12, -225),
			dir = Vector3.new(1, 0, 0.35),
			len = 24,
			color = Color3.fromRGB(255, 88, 30),
			label = "ZONE 2: MOLTEN FOUNDRY",
		},
		{
			name = "Guide_ReactorCore",
			start = Vector3.new(-12, topY + 0.12, -240),
			dir = Vector3.new(-0.7, 0, 0.7),
			len = 22,
			color = Color3.fromRGB(60, 240, 255),
			label = "ZONE 3: REACTOR CORE",
		},
		{
			name = "Guide_AbyssalGraveyard",
			start = Vector3.new(12, topY + 0.12, -240),
			dir = Vector3.new(0.7, 0, 0.7),
			len = 22,
			color = Color3.fromRGB(205, 70, 255),
			label = "ZONE 4: GRAVEYARD",
		},
	}
	for _, spec in ipairs(guideSpecs) do
		local unitDir = spec.dir.Unit
		local mid = spec.start + unitDir * (spec.len * 0.5)
		local stripCF = CFrame.lookAt(mid, mid + unitDir)
		_makePart({
			name = spec.name .. "_Strip",
			size = Vector3.new(1.2, 0.18, spec.len),
			cf = stripCF,
			color = spec.color,
			material = Enum.Material.Neon,
			parent = model,
			canCollide = false,
		})
		local signPost = _makePart({
			name = spec.name .. "_Sign",
			size = Vector3.new(5.5, 2.2, 0.5),
			cf = CFrame.lookAt(
				spec.start + unitDir * (spec.len + 2) + Vector3.new(0, 2.2, 0),
				spec.start
			),
			color = Color3.fromRGB(32, 38, 46),
			material = Enum.Material.Metal,
			materialVariant = "ScrapCarbonAlloy",
			parent = model,
		})
		_addZoneSignGui(signPost, Enum.NormalId.Front, spec.label, "FOLLOW VECTOR", spec.color)
	end

	-- Optional AssetRegistry landmark centerpiece
	AssetRegistry.cloneVisual(
		AssetRegistry.NAMES.HubMasterControlArch,
		CFrame.new(0, topY, -252),
		model
	)

	_addZoneVolume(
		model,
		"SalvageCitadel",
		"SALVAGE CITADEL",
		Vector3.new(0, topY + 12, -232),
		Vector3.new(76, 32, 72)
	)
end

-- =========================================================================
-- ZONE 1: RUST CANYON (X = -165 .. -380, Z = -110 .. +110)
-- =========================================================================
local function _buildRustCanyon(root: Folder): ()
	local model = Instance.new("Model")
	model.Name = "Zone1_RustCanyon"
	model.Parent = root

	-- Suspension bridge from West Pit rim (X=-150, Y=18, Z=0) to Canyon (X=-186, Y=18, Z=0)
	_buildConnectedBridge(
		model,
		"RustCanyonBridge",
		Vector3.new(-148, TitanConfig.DOCK_HEIGHT, 0),
		Vector3.new(-190, 18, 0),
		18,
		"ScrapRustedPlate",
		Color3.fromRGB(255, 165, 48)
	)

	-- Suspension bridge towers & cables
	for _, bx in ipairs({ -156, -184 }) do
		for _, bz in ipairs({ -9.5, 9.5 }) do
			_makeTruss(
				"RustBridgeTower_" .. tostring(bx) .. "_" .. tostring(bz),
				Vector3.new(2.5, 20, 2.5),
				CFrame.new(bx, 28, bz),
				Color3.fromRGB(122, 68, 42),
				model
			)
			_addGroundedPier(
				model,
				"RustBridgeTowerPier_" .. tostring(bx) .. "_" .. tostring(bz),
				bx,
				18,
				bz,
				1.8,
				-10,
				"ScrapRustedPlate"
			)
		end
	end

	-- Main Rust Canyon plateau + stepped mesas
	_makePart({
		name = "RustCanyonPlateau",
		size = Vector3.new(195, 28, 195),
		cf = CFrame.new(-280, 4, 0),
		color = Color3.fromRGB(108, 62, 42),
		material = Enum.Material.CorrodedMetal,
		materialVariant = "ScrapRustedPlate",
		parent = model,
	})
	_makePart({
		name = "RustCanyonSubBed",
		size = Vector3.new(205, 14, 205),
		cf = CFrame.new(-280, -10, 0),
		color = Color3.fromRGB(58, 38, 30),
		material = Enum.Material.Basalt,
		materialVariant = "ScrapMoltenSlag",
		parent = model,
	})

	-- Half-buried multi-part Titan arm & rib wreckage
	local wreckCenter = Vector3.new(-265, 18, -28)
	_makePart({
		name = "TitanWreckForearm",
		size = Vector3.new(12, 34, 12),
		cf = CFrame.new(wreckCenter + Vector3.new(0, 6, 0))
			* CFrame.Angles(math.rad(55), math.rad(20), math.rad(-25)),
		color = Color3.fromRGB(95, 58, 42),
		material = Enum.Material.CorrodedMetal,
		materialVariant = "ScrapRustedPlate",
		parent = model,
		shape = Enum.PartType.Cylinder,
	})
	for ribIdx = 1, 4 do
		local rz = 12 + ribIdx * 14
		_makeWedge(
			"TitanWreckRib_" .. tostring(ribIdx),
			Vector3.new(4, 24, 12),
			CFrame.new(-305, 22, -40 + rz) * CFrame.Angles(0, math.rad(90), math.rad(22)),
			Color3.fromRGB(84, 52, 38),
			Enum.Material.CorrodedMetal,
			"ScrapRustedPlate",
			model
		)
	end

	-- Rusted gantry crane grounded in the canyon
	local craneX, craneZ = -315, 36
	for _, ox in ipairs({ -16, 16 }) do
		for _, oz in ipairs({ -10, 10 }) do
			_makeTruss(
				string.format("RustGantryLeg_%d_%d", ox, oz),
				Vector3.new(3, 38, 3),
				CFrame.new(craneX + ox, 34, craneZ + oz),
				Color3.fromRGB(130, 72, 40),
				model
			)
			_addGroundedPier(
				model,
				string.format("RustGantryPier_%d_%d", ox, oz),
				craneX + ox,
				18,
				craneZ + oz,
				2.2,
				-10,
				"ScrapRustedPlate"
			)
		end
	end
	local craneBeam = _makePart({
		name = "RustGantryCrossbeam",
		size = Vector3.new(44, 4, 24),
		cf = CFrame.new(craneX, 54, craneZ),
		color = Color3.fromRGB(115, 64, 38),
		material = Enum.Material.DiamondPlate,
		materialVariant = "ScrapHazardStripes",
		parent = model,
	})
	_addZoneSignGui(
		craneBeam,
		Enum.NormalId.Right,
		"RUST CANYON",
		"SECTOR 1 // SCRAP EXCAVATION",
		Color3.fromRGB(255, 175, 55)
	)

	-- Grounded scrap mounds & warm amber beacons
	for i, moundPos in ipairs({
		Vector3.new(-225, 18, 42),
		Vector3.new(-245, 18, -56),
		Vector3.new(-340, 18, -32),
		Vector3.new(-345, 18, 52),
	}) do
		_makeWedge(
			"RustScrapMound_" .. tostring(i),
			Vector3.new(18, 10, 22),
			CFrame.new(moundPos + Vector3.new(0, 3.5, 0)) * CFrame.Angles(0, math.rad(i * 42), 0),
			Color3.fromRGB(92, 56, 38),
			Enum.Material.CorrodedMetal,
			"ScrapRustedPlate",
			model
		)
		local beacon = _makePart({
			name = "RustAmberBeacon_" .. tostring(i),
			size = Vector3.new(1.6, 8, 1.6),
			cf = CFrame.new(moundPos + Vector3.new(4, 4, 0)),
			color = Color3.fromRGB(255, 160, 40),
			material = Enum.Material.Neon,
			parent = model,
			tag = "AnimWarningBeacon",
		})
		_addPointLight(beacon, Color3.fromRGB(255, 160, 45), 1.8, 36)
		local dust = Instance.new("ParticleEmitter")
		dust.Color = ColorSequence.new(Color3.fromRGB(255, 175, 70))
		dust.Rate = 8
		dust.Lifetime = NumberRange.new(1.5, 3)
		dust.Speed = NumberRange.new(1, 3)
		dust.Size = NumberSequence.new(0.4, 1.2)
		dust.Parent = beacon
		AssetRegistry.cloneVisual(
			AssetRegistry.NAMES.ScrapPlate,
			CFrame.new(moundPos + Vector3.new(-4, 0, 4)),
			model
		)
	end

	_addZoneVolume(
		model,
		"RustCanyon",
		"RUST CANYON",
		Vector3.new(-272, 32, 0),
		Vector3.new(215, 56, 220)
	)
end

-- =========================================================================
-- ZONE 2: MOLTEN FOUNDRY (X = +165 .. +400, Z = -110 .. +110)
-- =========================================================================
local function _buildMoltenFoundry(root: Folder): ()
	local model = Instance.new("Model")
	model.Name = "Zone2_MoltenFoundry"
	model.Parent = root

	-- Smelter bridge from East Pit rim (X=+150, Y=18, Z=0)
	_buildConnectedBridge(
		model,
		"MoltenFoundryBridge",
		Vector3.new(148, TitanConfig.DOCK_HEIGHT, 0),
		Vector3.new(192, 18, 0),
		18,
		"ScrapIndustrialGrate",
		Color3.fromRGB(255, 88, 28)
	)

	-- Deep basalt gorge floor
	_makePart({
		name = "FoundryBasaltBed",
		size = Vector3.new(225, 14, 215),
		cf = CFrame.new(288, -8, 0),
		color = Color3.fromRGB(28, 24, 26),
		material = Enum.Material.Basalt,
		materialVariant = "ScrapMoltenSlag",
		parent = model,
	})

	-- Glowing LethalLava rivers in the gorge
	for i, lavaSpec in ipairs({
		{ pos = Vector3.new(240, 4.5, 0), size = Vector3.new(75, 4, 195) },
		{ pos = Vector3.new(335, 4.5, 0), size = Vector3.new(85, 4, 195) },
	}) do
		local lava = _makePart({
			name = "FoundryLavaRiver_" .. tostring(i),
			size = lavaSpec.size,
			cf = CFrame.new(lavaSpec.pos),
			color = Color3.fromRGB(255, 76, 16),
			material = Enum.Material.CrackedLava,
			parent = model,
			canCollide = false,
			tag = "LethalLava",
		})
		_addPointLight(lava, Color3.fromRGB(255, 90, 20), 2.2, 55)
		local embers = Instance.new("ParticleEmitter")
		embers.Color = ColorSequence.new(Color3.fromRGB(255, 140, 30), Color3.fromRGB(255, 50, 10))
		embers.LightEmission = 1
		embers.Rate = 22
		embers.Lifetime = NumberRange.new(1.2, 2.8)
		embers.Speed = NumberRange.new(4, 9)
		embers.Size = NumberSequence.new(0.4, 0.1)
		embers.Parent = lava
	end

	-- Grounded steel catwalks (ScrapIndustrialGrate) with hazard-stripe edges above lava
	local catwalkSpecs = {
		{
			name = "FoundryCatwalk_Main",
			pos = Vector3.new(285, 18, 0),
			size = Vector3.new(190, 1.6, 18),
		},
		{
			name = "FoundryCatwalk_North",
			pos = Vector3.new(288, 18, -58),
			size = Vector3.new(150, 1.6, 14),
		},
		{
			name = "FoundryCatwalk_South",
			pos = Vector3.new(288, 18, 58),
			size = Vector3.new(150, 1.6, 14),
		},
		{
			name = "FoundryCatwalk_Cross",
			pos = Vector3.new(288, 18, 0),
			size = Vector3.new(16, 1.6, 130),
		},
	}
	for _, cw in ipairs(catwalkSpecs) do
		_makePart({
			name = cw.name,
			size = cw.size,
			cf = CFrame.new(cw.pos),
			color = Color3.fromRGB(62, 68, 76),
			material = Enum.Material.Metal,
			materialVariant = "ScrapIndustrialGrate",
			parent = model,
		})
		_addGroundedPier(
			model,
			cw.name .. "_PierA",
			cw.pos.X - cw.size.X * 0.35,
			cw.pos.Y,
			cw.pos.Z,
			2.0,
			-10,
			"ScrapMoltenSlag"
		)
		_addGroundedPier(
			model,
			cw.name .. "_PierB",
			cw.pos.X + cw.size.X * 0.35,
			cw.pos.Y,
			cw.pos.Z,
			2.0,
			-10,
			"ScrapMoltenSlag"
		)
	end

	-- Suspended pouring slag crucibles
	for idx, cx in ipairs({ 242, 336 }) do
		local cz = if idx == 1 then -28 else 28
		local gantry = _makePart({
			name = "FoundryCrucibleGantry_" .. tostring(idx),
			size = Vector3.new(28, 3.5, 4),
			cf = CFrame.new(cx, 48, cz),
			color = Color3.fromRGB(48, 52, 58),
			material = Enum.Material.DiamondPlate,
			materialVariant = "ScrapHazardStripes",
			parent = model,
		})
		_addGroundedPier(model, "FoundryCrucibleLegL_" .. tostring(idx), cx - 12, 48, cz, 1.8, -10)
		_addGroundedPier(model, "FoundryCrucibleLegR_" .. tostring(idx), cx + 12, 48, cz, 1.8, -10)
		_makePart({
			name = "FoundryCrucibleBucket_" .. tostring(idx),
			size = Vector3.new(10, 10, 10),
			cf = CFrame.new(cx, 40, cz) * CFrame.Angles(0, 0, math.rad(28)),
			color = Color3.fromRGB(55, 58, 64),
			material = Enum.Material.Metal,
			materialVariant = "ScrapGunmetal",
			parent = model,
			shape = Enum.PartType.Cylinder,
		})
		local magmaStream = _makePart({
			name = "FoundryMagmaStream_" .. tostring(idx),
			size = Vector3.new(2.6, 36, 2.6),
			cf = CFrame.new(cx + 3, 22, cz),
			color = Color3.fromRGB(255, 110, 24),
			material = Enum.Material.Neon,
			parent = model,
			canCollide = false,
			tag = "AnimMagmaCascade",
		})
		CollectionService:AddTag(magmaStream, "LethalLava")
		_addPointLight(magmaStream, Color3.fromRGB(255, 110, 24), 1.8, 38)
		_addZoneSignGui(
			gantry,
			Enum.NormalId.Left,
			"MOLTEN FOUNDRY",
			"SECTOR 2 // LETHAL SLAG HAZARD",
			Color3.fromRGB(255, 92, 28)
		)
	end

	_addZoneVolume(
		model,
		"MoltenFoundry",
		"MOLTEN FOUNDRY",
		Vector3.new(282, 30, 0),
		Vector3.new(235, 56, 220)
	)
end

-- =========================================================================
-- ZONE 3: HIGH-VOLTAGE REACTOR CORE (X = -300 .. -60, Z = +165 .. +380)
-- =========================================================================
local function _buildReactorCore(root: Folder): ()
	local model = Instance.new("Model")
	model.Name = "Zone3_ReactorCore"
	model.Parent = root

	-- Bridge from SW Pit rim
	_buildConnectedBridge(
		model,
		"ReactorCoreBridge",
		Vector3.new(-105, TitanConfig.DOCK_HEIGHT, 105),
		Vector3.new(-155, 18, 190),
		18,
		"ScrapCarbonAlloy",
		Color3.fromRGB(0, 235, 255)
	)

	local center = Vector3.new(-180, 18, 272)

	-- Reactor outer foundation deck & voltage pit floor
	_makePart({
		name = "ReactorDeckRing",
		size = Vector3.new(210, 14, 200),
		cf = CFrame.new(center.X, 0, center.Z),
		color = Color3.fromRGB(72, 84, 102),
		material = Enum.Material.Metal,
		materialVariant = "ScrapCarbonAlloy",
		parent = model,
	})

	-- LethalVoltage core pit below the catwalks
	local voltagePit = _makePart({
		name = "ReactorLethalVoltagePool",
		size = Vector3.new(4, 110, 110),
		cf = CFrame.new(center.X, 6.5, center.Z) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(0, 215, 255),
		material = Enum.Material.Neon,
		parent = model,
		canCollide = false,
		shape = Enum.PartType.Cylinder,
		tag = "LethalVoltage",
	})
	_addPointLight(voltagePit, Color3.fromRGB(0, 225, 255), 2.5, 60)

	-- Elevated ring catwalk around the reactor core
	for seg = 1, 12 do
		local ang = ((seg - 0.5) / 12) * math.pi * 2
		local r = 64
		local pos = Vector3.new(center.X + math.cos(ang) * r, 18, center.Z + math.sin(ang) * r)
		local cf = CFrame.lookAt(pos, Vector3.new(center.X, 18, center.Z))
		local catwalk = _makePart({
			name = "ReactorCatwalkSeg_" .. tostring(seg),
			size = Vector3.new(36, 1.8, 16),
			cf = cf,
			color = Color3.fromRGB(78, 90, 108),
			material = Enum.Material.Metal,
			materialVariant = "ScrapIndustrialGrate",
			parent = model,
		})
		if seg % 3 == 1 then
			_addPointLight(catwalk, Color3.fromRGB(115, 195, 255), 1.4, 44)
		end
		_addGroundedPier(
			model,
			"ReactorCatwalkPier_" .. tostring(seg),
			pos.X,
			18,
			pos.Z,
			1.8,
			-10,
			"ScrapCarbonAlloy"
		)
	end

	-- Giant angled pylon ribs + crackling cyan Beam electric arcs
	local arcAttachments: { Attachment } = {}
	for i = 1, 6 do
		local ang = ((i - 1) / 6) * math.pi * 2
		local basePos =
			Vector3.new(center.X + math.cos(ang) * 76, 18, center.Z + math.sin(ang) * 76)
		local topPos = Vector3.new(center.X + math.cos(ang) * 28, 68, center.Z + math.sin(ang) * 28)
		local mid = basePos:Lerp(topPos, 0.5)
		local len = (topPos - basePos).Magnitude
		local pylon = _makePart({
			name = "ReactorPylonRib_" .. tostring(i),
			size = Vector3.new(5.5, 5.5, len),
			cf = CFrame.lookAt(mid, topPos),
			color = Color3.fromRGB(72, 84, 102),
			material = Enum.Material.Metal,
			materialVariant = "ScrapCarbonAlloy",
			parent = model,
		})
		_addPointLight(pylon, Color3.fromRGB(100, 210, 255), 1.5, 46)
		_addGroundedPier(
			model,
			"ReactorPylonBase_" .. tostring(i),
			basePos.X,
			18,
			basePos.Z,
			2.8,
			-10
		)

		local tip = _makePart({
			name = "ReactorPylonEmitter_" .. tostring(i),
			size = Vector3.new(3.5, 3.5, 3.5),
			cf = CFrame.new(topPos),
			color = Color3.fromRGB(0, 240, 255),
			material = Enum.Material.Neon,
			parent = model,
			shape = Enum.PartType.Ball,
			tag = "AnimWarningBeacon",
		})
		local att = Instance.new("Attachment")
		att.Parent = tip
		table.insert(arcAttachments, att)
		if i == 1 then
			_addZoneSignGui(
				pylon,
				Enum.NormalId.Top,
				"REACTOR CORE",
				"SECTOR 3 // LETHAL VOLTAGE",
				Color3.fromRGB(0, 235, 255)
			)
		end
	end

	for i = 1, #arcAttachments do
		local nextIdx = (i % #arcAttachments) + 1
		local beam = Instance.new("Beam")
		beam.Attachment0 = arcAttachments[i]
		beam.Attachment1 = arcAttachments[nextIdx]
		beam.Color = ColorSequence.new(Color3.fromRGB(0, 240, 255))
		beam.Width0 = 1.4
		beam.Width1 = 1.4
		beam.LightEmission = 1
		beam.CurveSize0 = 8
		beam.CurveSize1 = -8
		beam.Parent = model
	end

	-- Glowing central turbine column & rings
	_makePart({
		name = "ReactorCoreColumn",
		size = Vector3.new(80, 14, 14),
		cf = CFrame.new(center.X, 34, center.Z) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(72, 84, 102),
		material = Enum.Material.Metal,
		materialVariant = "ScrapGunmetal",
		parent = model,
		shape = Enum.PartType.Cylinder,
	})
	for ringIdx, ry in ipairs({ 26, 40, 54 }) do
		local ring = _makePart({
			name = "ReactorTurbineRing_" .. tostring(ringIdx),
			size = Vector3.new(2.5, 28, 28),
			cf = CFrame.new(center.X, ry, center.Z) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(0, 230, 255),
			material = Enum.Material.Neon,
			parent = model,
			shape = Enum.PartType.Cylinder,
			tag = "AnimTurbineRing",
		})
		_addPointLight(ring, Color3.fromRGB(0, 230, 255), 2.0, 52)
	end

	_addZoneVolume(
		model,
		"ReactorCore",
		"HIGH-VOLTAGE REACTOR CORE",
		Vector3.new(-180, 36, 272),
		Vector3.new(240, 64, 215)
	)
end

-- =========================================================================
-- ZONE 4: ABYSSAL TITAN GRAVEYARD (X = +60 .. +350, Z = +165 .. +400)
-- =========================================================================
local function _buildAbyssalGraveyard(root: Folder): ()
	local model = Instance.new("Model")
	model.Name = "Zone4_AbyssalGraveyard"
	model.Parent = root

	-- Bridge from SE Pit rim
	_buildConnectedBridge(
		model,
		"AbyssalGraveyardBridge",
		Vector3.new(105, TitanConfig.DOCK_HEIGHT, 105),
		Vector3.new(155, 18, 190),
		18,
		"ScrapCarbonAlloy",
		Color3.fromRGB(195, 65, 255)
	)

	local center = Vector3.new(205, 18, 282)

	-- Readable slate crater floor grounded deep
	_makePart({
		name = "GraveyardCraterFloor",
		size = Vector3.new(260, 26, 225),
		cf = CFrame.new(center.X, 4, center.Z),
		color = Color3.fromRGB(72, 66, 88),
		material = Enum.Material.Basalt,
		materialVariant = "ScrapMoltenSlag",
		parent = model,
	})

	-- Colossal angled Titan ribcage arches
	for ribIdx = 1, 5 do
		local rz = center.Z - 55 + (ribIdx - 1) * 28
		for _, side in ipairs({ -1, 1 }) do
			local ribPos = Vector3.new(center.X + side * 44, 34, rz)
			local rib = _makeWedge(
				string.format("GraveyardTitanRib_%d_%d", ribIdx, side),
				Vector3.new(6, 48, 18),
				CFrame.new(ribPos)
					* CFrame.Angles(
						0,
						if side > 0 then math.rad(90) else math.rad(-90),
						math.rad(side * -18)
					),
				Color3.fromRGB(78, 70, 96),
				Enum.Material.Metal,
				"ScrapCarbonAlloy",
				model
			)
			if ribIdx % 2 == 1 then
				_addPointLight(rib, Color3.fromRGB(190, 125, 255), 1.4, 44)
			end
			_addGroundedPier(
				model,
				string.format("GraveyardRibPier_%d_%d", ribIdx, side),
				ribPos.X,
				18,
				rz,
				2.8,
				-10
			)
		end
	end

	-- Fallen Titan skull/chassis monolith
	local monolithPos = Vector3.new(center.X + 46, 26, center.Z + 52)
	local monolithCF = CFrame.new(monolithPos) * CFrame.Angles(math.rad(-14), math.rad(-35), 0)
	local monolith = _makePart({
		name = "GraveyardSkullMonolith",
		size = Vector3.new(26, 22, 24),
		cf = monolithCF,
		color = Color3.fromRGB(78, 70, 96),
		material = Enum.Material.Metal,
		materialVariant = "ScrapCarbonAlloy",
		parent = model,
	})
	_addPointLight(monolith, Color3.fromRGB(195, 145, 255), 1.8, 52)
	_addGroundedPier(model, "GraveyardSkullAnchor", monolithPos.X, 18, monolithPos.Z, 4.0, -10)
	for _, eyeOff in ipairs({ -5.5, 5.5 }) do
		local eye = _makePart({
			name = "GraveyardSkullEye_" .. tostring(eyeOff),
			size = Vector3.new(3.5, 2.5, 2.5),
			cf = monolithCF * CFrame.new(eyeOff, 2, -12.2),
			color = Color3.fromRGB(215, 60, 255),
			material = Enum.Material.Neon,
			parent = model,
		})
		_addPointLight(eye, Color3.fromRGB(205, 60, 255), 2.2, 48)
	end

	-- Elevated Boss Arena Shrine
	local shrinePos = Vector3.new(center.X, 20, center.Z)
	local shrineBase = _makePart({
		name = "GraveyardBossShrineBase",
		size = Vector3.new(4.5, 58, 58),
		cf = CFrame.new(shrinePos) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(78, 70, 96),
		material = Enum.Material.DiamondPlate,
		materialVariant = "ScrapHazardStripes",
		parent = model,
		shape = Enum.PartType.Cylinder,
	})
	_addPointLight(shrineBase, Color3.fromRGB(205, 130, 255), 1.8, 56)
	_makePart({
		name = "GraveyardShrineRing",
		size = Vector3.new(0.8, 52, 52),
		cf = CFrame.new(shrinePos + Vector3.new(0, 2.3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(195, 65, 255),
		material = Enum.Material.Neon,
		parent = model,
		shape = Enum.PartType.Cylinder,
		canCollide = false,
	})

	for cIdx = 1, 6 do
		local ang = ((cIdx - 1) / 6) * math.pi * 2
		local cPos = Vector3.new(center.X + math.cos(ang) * 34, 21.5, center.Z + math.sin(ang) * 34)
		local crystal = _makePart({
			name = "GraveyardAbyssalCrystal_" .. tostring(cIdx),
			size = Vector3.new(3.2, 8.5, 3.2),
			cf = CFrame.new(cPos) * CFrame.Angles(math.rad(12), ang, math.rad(8)),
			color = Color3.fromRGB(205, 75, 255),
			material = Enum.Material.Neon,
			parent = model,
			tag = "AnimAbyssalCrystal",
		})
		_addPointLight(crystal, Color3.fromRGB(205, 75, 255), 1.8, 36)
	end

	local shrineSign = _makePart({
		name = "GraveyardShrineSign",
		size = Vector3.new(18, 5, 1.2),
		cf = CFrame.new(center.X, 28, center.Z + 32),
		color = Color3.fromRGB(78, 70, 96),
		material = Enum.Material.Metal,
		materialVariant = "ScrapCarbonAlloy",
		parent = model,
	})
	_addGroundedPier(model, "GraveyardShrineSignPost_L", center.X - 7.5, 26, center.Z + 32, 0.7, 14)
	_addGroundedPier(model, "GraveyardShrineSignPost_R", center.X + 7.5, 26, center.Z + 32, 0.7, 14)
	_addZoneSignGui(
		shrineSign,
		Enum.NormalId.Front,
		"ABYSSAL GRAVEYARD",
		"SECTOR 4 // TITAN REMAINS",
		Color3.fromRGB(205, 75, 255)
	)

	-- Eerie magenta/void mist emitter
	local mistEmitter = Instance.new("ParticleEmitter")
	mistEmitter.Color = ColorSequence.new(Color3.fromRGB(185, 55, 255), Color3.fromRGB(70, 20, 120))
	mistEmitter.Rate = 18
	mistEmitter.Lifetime = NumberRange.new(2.5, 4.5)
	mistEmitter.Speed = NumberRange.new(1.5, 4)
	mistEmitter.Size = NumberSequence.new(4, 8)
	mistEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.75),
		NumberSequenceKeypoint.new(0.5, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	mistEmitter.Parent = shrineSign

	_addZoneVolume(
		model,
		"AbyssalGraveyard",
		"ABYSSAL TITAN GRAVEYARD",
		Vector3.new(205, 36, 282),
		Vector3.new(290, 64, 235)
	)
end

function WorldZonesService.init(): ()
	local existing = Workspace:FindFirstChild("ScrapTitanZones")
	if existing then
		existing:Destroy()
	end

	local root = Instance.new("Folder")
	root.Name = "ScrapTitanZones"
	root.Parent = Workspace
	_zonesFolder = root

	_buildSalvageCitadel(root)
	_buildRustCanyon(root)
	_buildMoltenFoundry(root)
	_buildReactorCore(root)
	_buildAbyssalGraveyard(root)

	Workspace:SetAttribute("ActiveZoneCount", 5)
end

function WorldZonesService.getZonesFolder(): Folder?
	return _zonesFolder
end

return WorldZonesService
