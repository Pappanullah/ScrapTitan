--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

type TrophySlotDef = {
	id: string,
	titleName: string,
	assetName: string,
	primaryColor: Color3,
	secondaryColor: Color3,
	offsetX: number,
}

local TROPHY_SLOTS: { TrophySlotDef } = {
	{
		id = "cannon_hunter",
		titleName = "Kanonen-Schlächter",
		assetName = AssetRegistry.NAMES.TrophyCannonSlayer,
		primaryColor = Color3.fromRGB(255, 196, 54),
		secondaryColor = Color3.fromRGB(255, 132, 24),
		offsetX = -3.0,
	},
	{
		id = "overload_breaker",
		titleName = "Overload-Bändiger",
		assetName = AssetRegistry.NAMES.TrophyOverloadBreaker,
		primaryColor = Color3.fromRGB(255, 112, 34),
		secondaryColor = Color3.fromRGB(0, 224, 255),
		offsetX = -1.0,
	},
	{
		id = "crit_specialist",
		titleName = "Bazaar-Kontraktor",
		assetName = AssetRegistry.NAMES.TrophyBazaarContractor,
		primaryColor = Color3.fromRGB(52, 232, 148),
		secondaryColor = Color3.fromRGB(255, 212, 74),
		offsetX = 1.0,
	},
	{
		id = "aerial_ace",
		titleName = "Luft-Chirurg",
		assetName = AssetRegistry.NAMES.TrophyAerialAce,
		primaryColor = Color3.fromRGB(72, 228, 255),
		secondaryColor = Color3.fromRGB(255, 206, 68),
		offsetX = 3.0,
	},
}

local DockTrophyService = {}
local _trophyFolder: Folder? = nil
local _inspectLimiter = SecurityAudit.createLimiter("InspectDockShowcase", 4, 2)

local function _getDockCFrame(dockIndex: number): CFrame
	-- O76: dem echten Dock folgen (auf der Insel liegt es tiefer als frueher)
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	local dockModel = arena and arena:FindFirstChild("Dock_" .. tostring(dockIndex))
	local platform = dockModel and dockModel:FindFirstChild("Platform")
	if platform and platform:IsA("BasePart") then
		return platform.CFrame
	end

	local angle = TitanConfig.dockAngle(dockIndex)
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

local function _isTitleUnlocked(
	unlockedTitles: unknown,
	titleName: string,
	contractId: string
): boolean
	if type(unlockedTitles) ~= "table" then
		return false
	end
	local tbl = unlockedTitles :: { [any]: any }
	if tbl[titleName] == true or tbl[contractId] == true then
		return true
	end
	for _, value in ipairs(tbl) do
		if value == titleName or value == contractId then
			return true
		end
	end
	return false
end

local function _attachPlaqueGui(
	plinth: BasePart,
	text: string,
	accentColor: Color3,
	unlocked: boolean
): ()
	local sgui = Instance.new("SurfaceGui")
	sgui.Name = "TrophyPlaqueGui"
	sgui.Face = Enum.NormalId.Front
	sgui.LightInfluence = 0
	sgui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sgui.PixelsPerStud = 64
	sgui.AlwaysOnTop = false
	sgui.MaxDistance = 42
	sgui.Parent = plinth

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(0.92, 0.82)
	frame.Position = UDim2.fromScale(0.04, 0.09)
	frame.BackgroundColor3 = if unlocked
		then Color3.fromRGB(16, 20, 28)
		else Color3.fromRGB(12, 15, 22)
	frame.BackgroundTransparency = if unlocked then 0.08 else 0.25
	frame.BorderSizePixel = 0
	frame.Parent = sgui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.14, 0)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = if unlocked then accentColor else Color3.fromRGB(72, 82, 98)
	stroke.Transparency = if unlocked then 0.1 else 0.45
	stroke.Parent = frame

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(0.92, 0.86)
	lbl.Position = UDim2.fromScale(0.04, 0.07)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextWrapped = true
	lbl.TextColor3 = if unlocked then accentColor else Color3.fromRGB(142, 154, 174)
	lbl.TextStrokeTransparency = 0.25
	lbl.Text = text
	lbl.Parent = frame
end

local function _buildProceduralTrophy(
	parent: Instance,
	slot: TrophySlotDef,
	mountCF: CFrame
): BasePart
	if slot.id == "cannon_hunter" then
		-- Gold-Amber Zwillingskanonen-Monument
		_makePart(
			parent,
			"CannonCollar",
			Vector3.new(0.95, 0.22, 0.95),
			mountCF * CFrame.new(0, 0.11, 0),
			Color3.fromRGB(74, 54, 24),
			Enum.Material.Metal
		)
		local turret = _makePart(
			parent,
			"CannonTurret",
			Vector3.new(0.82, 0.46, 0.72),
			mountCF * CFrame.new(0, 0.45, 0.05),
			slot.primaryColor,
			Enum.Material.Metal
		)
		local barrelTilt = CFrame.Angles(math.rad(22), 0, 0)
		_makePart(
			parent,
			"CannonBarrelL",
			Vector3.new(0.2, 0.2, 1.05),
			mountCF * CFrame.new(-0.26, 0.64, -0.35) * barrelTilt,
			Color3.fromRGB(92, 70, 30),
			Enum.Material.Metal
		)
		_makePart(
			parent,
			"CannonBarrelR",
			Vector3.new(0.2, 0.2, 1.05),
			mountCF * CFrame.new(0.26, 0.64, -0.35) * barrelTilt,
			Color3.fromRGB(92, 70, 30),
			Enum.Material.Metal
		)
		_makePart(
			parent,
			"CannonMuzzleL",
			Vector3.new(0.24, 0.24, 0.14),
			mountCF * CFrame.new(-0.26, 0.84, -0.84) * barrelTilt,
			slot.secondaryColor,
			Enum.Material.Neon
		)
		_makePart(
			parent,
			"CannonMuzzleR",
			Vector3.new(0.24, 0.24, 0.14),
			mountCF * CFrame.new(0.26, 0.84, -0.84) * barrelTilt,
			slot.secondaryColor,
			Enum.Material.Neon
		)
		local core = _makePart(
			parent,
			"CannonCore",
			Vector3.new(0.32, 0.32, 0.32),
			mountCF * CFrame.new(0, 0.78, 0.05),
			slot.primaryColor,
			Enum.Material.Neon
		)
		core.Shape = Enum.PartType.Ball
		return turret
	elseif slot.id == "overload_breaker" then
		-- Orange-Cyan Hitzevent-Reaktor-Monument
		_makePart(
			parent,
			"ReactorBase",
			Vector3.new(1.0, 0.2, 1.0),
			mountCF * CFrame.new(0, 0.1, 0),
			Color3.fromRGB(46, 36, 38),
			Enum.Material.Metal
		)
		local core = _makePart(
			parent,
			"ReactorPlasmaCore",
			Vector3.new(0.46, 1.15, 0.46),
			mountCF * CFrame.new(0, 0.72, 0),
			slot.secondaryColor,
			Enum.Material.Neon
		)
		for i = 1, 3 do
			local finY = 0.34 + ((i - 1) * 0.34)
			_makePart(
				parent,
				"VentFin_" .. tostring(i),
				Vector3.new(0.96 - ((i - 1) * 0.08), 0.12, 0.96 - ((i - 1) * 0.08)),
				mountCF * CFrame.new(0, finY, 0),
				slot.primaryColor,
				Enum.Material.Neon
			)
		end
		_makePart(
			parent,
			"ReactorCrown",
			Vector3.new(0.68, 0.16, 0.68),
			mountCF * CFrame.new(0, 1.36, 0),
			Color3.fromRGB(64, 48, 42),
			Enum.Material.Metal
		)
		return core
	elseif slot.id == "aerial_ace" then
		-- Geflügeltes Gold-Cyan Luft-Chirurg-Monument
		_makePart(
			parent,
			"AerialBase",
			Vector3.new(0.86, 0.22, 0.86),
			mountCF * CFrame.new(0, 0.11, 0),
			slot.secondaryColor,
			Enum.Material.Metal
		)
		_makePart(
			parent,
			"AerialPylon",
			Vector3.new(0.32, 0.72, 0.32),
			mountCF * CFrame.new(0, 0.56, 0),
			Color3.fromRGB(36, 46, 58),
			Enum.Material.Metal
		)
		local core = _makePart(
			parent,
			"AerialCore",
			Vector3.new(0.46, 0.46, 0.46),
			mountCF * CFrame.new(0, 1.02, 0) * CFrame.Angles(math.rad(45), math.rad(45), 0),
			slot.primaryColor,
			Enum.Material.Neon
		)
		for _, side in ipairs({ -1, 1 }) do
			_makePart(
				parent,
				if side < 0 then "WingInnerL" else "WingInnerR",
				Vector3.new(0.68, 0.22, 0.14),
				mountCF
					* CFrame.new(side * 0.48, 0.96, 0.04)
					* CFrame.Angles(0, 0, math.rad(side * 24)),
				slot.secondaryColor,
				Enum.Material.Metal
			)
			_makePart(
				parent,
				if side < 0 then "WingTipL" else "WingTipR",
				Vector3.new(0.56, 0.16, 0.12),
				mountCF
					* CFrame.new(side * 0.86, 1.18, 0.04)
					* CFrame.Angles(0, 0, math.rad(side * 38)),
				slot.primaryColor,
				Enum.Material.Neon
			)
		end
		return core
	else
		-- Smaragd-Gold Bergungs-Emblem-Monument
		_makePart(
			parent,
			"EmblemStem",
			Vector3.new(0.34, 0.42, 0.34),
			mountCF * CFrame.new(0, 0.21, 0),
			slot.secondaryColor,
			Enum.Material.Metal
		)
		_makePart(
			parent,
			"EmblemFrame",
			Vector3.new(0.92, 0.92, 0.18),
			mountCF * CFrame.new(0, 0.88, 0) * CFrame.Angles(0, 0, math.rad(45)),
			slot.secondaryColor,
			Enum.Material.Metal
		)
		local gem = _makePart(
			parent,
			"EmblemEmerald",
			Vector3.new(0.56, 0.56, 0.34),
			mountCF * CFrame.new(0, 0.88, 0) * CFrame.Angles(0, 0, math.rad(45)),
			slot.primaryColor,
			Enum.Material.Neon
		)
		_makePart(
			parent,
			"EmblemWingL",
			Vector3.new(0.24, 0.52, 0.14),
			mountCF * CFrame.new(-0.62, 0.88, 0) * CFrame.Angles(0, 0, math.rad(-18)),
			slot.secondaryColor,
			Enum.Material.Neon
		)
		_makePart(
			parent,
			"EmblemWingR",
			Vector3.new(0.24, 0.52, 0.14),
			mountCF * CFrame.new(0.62, 0.88, 0) * CFrame.Angles(0, 0, math.rad(18)),
			slot.secondaryColor,
			Enum.Material.Neon
		)
		return gem
	end
end

local function _buildContractShowcase(
	parentModel: Model,
	baseCF: CFrame,
	unlockedTitles: unknown,
	ownerPlayer: Player,
	dockIndex: number,
	rebirths: number
): { string }
	-- in der neuen Oberflaeche kann man keine Auftraege abholen: keine Sockel zeigen,
	-- die fuer immer GESPERRT waeren (schon erspielte bleiben)
	local anyUnlocked = false
	for _, slot in ipairs(TROPHY_SLOTS) do
		anyUnlocked = anyUnlocked or _isTitleUnlocked(unlockedTitles, slot.titleName, slot.id)
	end
	if FeatureFlags.NEW_HUD and not anyUnlocked then
		return {}
	end
	local showcaseModel = Instance.new("Model")
	showcaseModel.Name = "ContractTrophyShowcase"
	showcaseModel.Parent = parentModel

	local showcaseCF = baseCF * CFrame.new(0, 0, -5.2)

	local rackBase = _makePart(
		showcaseModel,
		"RackBase",
		Vector3.new(8.4, 0.36, 2.0),
		showcaseCF * CFrame.new(0, -0.32, 0),
		Color3.fromRGB(28, 32, 40),
		Enum.Material.DiamondPlate
	)
	rackBase.CanCollide = true

	_makePart(
		showcaseModel,
		"RackFrontTrim",
		Vector3.new(8.48, 0.08, 0.12),
		showcaseCF * CFrame.new(0, -0.14, -1.0),
		Color3.fromRGB(255, 196, 68),
		Enum.Material.Neon
	)

	local unlockedList: { string } = {}

	for _, slot in ipairs(TROPHY_SLOTS) do
		local unlocked = _isTitleUnlocked(unlockedTitles, slot.titleName, slot.id)
		if FeatureFlags.NEW_HUD and not unlocked then
			continue
		end
		local plinthCF = showcaseCF * CFrame.new(slot.offsetX, 0.28, 0)

		local plinth = _makePart(
			showcaseModel,
			"Plinth_" .. slot.id,
			Vector3.new(1.68, 0.86, 1.56),
			plinthCF,
			if unlocked then Color3.fromRGB(34, 40, 52) else Color3.fromRGB(22, 26, 34),
			Enum.Material.Metal
		)
		plinth.CanCollide = true

		if unlocked then
			table.insert(unlockedList, slot.titleName)

			local trim = _makePart(
				showcaseModel,
				"PlinthTrim_" .. slot.id,
				Vector3.new(1.76, 0.12, 1.64),
				plinthCF * CFrame.new(0, 0.46, 0),
				slot.primaryColor,
				Enum.Material.Neon
			)

			local mountCF = plinthCF * CFrame.new(0, 0.56, 0)
			local trophyRoot = Instance.new("Model")
			trophyRoot.Name = "TrophyVisual_" .. slot.id
			trophyRoot.Parent = showcaseModel

			local clonedVisual = AssetRegistry.cloneVisual(
				slot.assetName,
				mountCF,
				trophyRoot,
				{ anchored = true, canCollide = false }
			)

			local lightHost: BasePart = trim
			if not clonedVisual then
				lightHost = _buildProceduralTrophy(trophyRoot, slot, mountCF)
				trophyRoot.PrimaryPart = lightHost
			elseif clonedVisual:IsA("BasePart") then
				trophyRoot.PrimaryPart = clonedVisual
			elseif clonedVisual:IsA("Model") then
				trophyRoot.PrimaryPart = clonedVisual.PrimaryPart
					or clonedVisual:FindFirstChildWhichIsA("BasePart")
			end

			trophyRoot:SetAttribute("IsAnimatedDockTrophy", true)
			trophyRoot:SetAttribute("TrophyAccentColor", slot.primaryColor)

			local halo = Instance.new("PointLight")
			halo.Name = "TrophyHalo"
			halo.Color = slot.primaryColor
			halo.Range = 10
			halo.Brightness = 1.4
			halo.Parent = lightHost

			_attachPlaqueGui(plinth, "★ " .. slot.titleName, slot.primaryColor, true)
		else
			_makePart(
				showcaseModel,
				"LockedTrim_" .. slot.id,
				Vector3.new(1.72, 0.08, 1.6),
				plinthCF * CFrame.new(0, 0.45, 0),
				Color3.fromRGB(58, 66, 80),
				Enum.Material.Metal
			)

			local holo = _makePart(
				showcaseModel,
				"LockedHologram_" .. slot.id,
				Vector3.new(1.05, 1.25, 1.05),
				plinthCF * CFrame.new(0, 1.15, 0),
				Color3.fromRGB(68, 86, 110),
				Enum.Material.ForceField
			)
			holo.Transparency = 0.65

			_attachPlaqueGui(
				plinth,
				"GESPERRT\n" .. slot.titleName,
				Color3.fromRGB(110, 122, 142),
				false
			)
		end
	end

	local inspectPrompt = Instance.new("ProximityPrompt")
	inspectPrompt.Name = "InspectShowcasePrompt"
	inspectPrompt.ActionText = "Pokale ansehen"
	inspectPrompt.ObjectText = ownerPlayer.DisplayName .. " — Pokale"
	inspectPrompt.MaxActivationDistance = 10
	inspectPrompt.HoldDuration = 0
	inspectPrompt.RequiresLineOfSight = false
	inspectPrompt.Parent = rackBase

	local rackCenterPos = rackBase.Position
	local rankLabel = SkillTreeConfig.getRankLabel(rebirths)
	inspectPrompt.Triggered:Connect(function(visitor: Player)
		if not _inspectLimiter.consume(visitor) then
			return
		end
		if
			not SecurityAudit.isWithinDistance(visitor, rackCenterPos, 14, "InspectDockShowcase")
		then
			return
		end
		local payload: Remotes.InspectDockShowcasePayload = {
			ownerName = ownerPlayer.DisplayName,
			dockIndex = dockIndex,
			rebirths = rebirths,
			rankLabel = rankLabel,
			unlockedTrophies = unlockedList,
			totalSlots = #TROPHY_SLOTS,
		}
		Remotes.get("InspectDockShowcase"):FireClient(visitor, payload)
	end)

	return unlockedList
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

	local trimColor = if rebirths > 0
		then Color3.fromRGB(255, 200, 60)
		else Color3.fromRGB(90, 96, 110)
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
		_makePart(
			model,
			"LeftLeg",
			Vector3.new(0.7, 1.8, 0.7) * scale,
			standCF * CFrame.new(-0.55 * scale, 0.9 * scale, 0),
			bodyColor,
			bodyMat
		)
		_makePart(
			model,
			"RightLeg",
			Vector3.new(0.7, 1.8, 0.7) * scale,
			standCF * CFrame.new(0.55 * scale, 0.9 * scale, 0),
			bodyColor,
			bodyMat
		)

		-- Torso & Kern
		local torso = _makePart(
			model,
			"Torso",
			Vector3.new(1.8, 2.0, 1.1) * scale,
			standCF * CFrame.new(0, 2.7 * scale, 0),
			bodyColor,
			bodyMat
		)
		local core = _makePart(
			model,
			"ChestCore",
			Vector3.new(0.7, 0.7, 0.3) * scale,
			standCF * CFrame.new(0, 2.8 * scale, -0.52 * scale),
			glowColor,
			Enum.Material.Neon
		)
		core.Shape = Enum.PartType.Ball

		-- Schultern & Arme
		_makePart(
			model,
			"LeftArm",
			Vector3.new(0.65, 1.9, 0.65) * scale,
			standCF * CFrame.new(-1.35 * scale, 2.75 * scale, 0),
			bodyColor,
			bodyMat
		)
		_makePart(
			model,
			"RightArm",
			Vector3.new(0.65, 1.9, 0.65) * scale,
			standCF * CFrame.new(1.35 * scale, 2.75 * scale, 0),
			bodyColor,
			bodyMat
		)

		-- Kopf & Visier
		local head = _makePart(
			model,
			"Head",
			Vector3.new(1.0, 0.95, 1.0) * scale,
			standCF * CFrame.new(0, 4.25 * scale, 0),
			bodyColor,
			bodyMat
		)
		_makePart(
			model,
			"Visor",
			Vector3.new(0.85, 0.25, 0.2) * scale,
			standCF * CFrame.new(0, 4.3 * scale, -0.48 * scale),
			glowColor,
			Enum.Material.Neon
		)

		if rebirths >= 5 then
			local light = Instance.new("PointLight")
			light.Color = glowColor
			light.Range = 14
			light.Brightness = 1.6
			light.Parent = torso
		end

		if rebirths >= 8 then
			_makePart(
				model,
				"ShoulderSpikeL",
				Vector3.new(0.45, 0.9, 0.45) * scale,
				standCF
					* CFrame.new(-1.45 * scale, 4.0 * scale, 0)
					* CFrame.Angles(0, 0, math.rad(20)),
				glowColor,
				Enum.Material.Neon
			)
			_makePart(
				model,
				"ShoulderSpikeR",
				Vector3.new(0.45, 0.9, 0.45) * scale,
				standCF
					* CFrame.new(1.45 * scale, 4.0 * scale, 0)
					* CFrame.Angles(0, 0, math.rad(-20)),
				glowColor,
				Enum.Material.Neon
			)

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
		bbg.MaxDistance = 42
		bbg.LightInfluence = 0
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

	local profileAny = session.profile :: any
	local unlockedList = _buildContractShowcase(
		model,
		baseCF,
		profileAny.unlockedTitles,
		player,
		dockIndex,
		rebirths
	)

	model.Parent = folder

	local syncPayload: Remotes.TrophyShowcasePayload = {
		unlockedTrophies = unlockedList,
		dockIndex = dockIndex,
	}
	Remotes.get("TrophyShowcaseSync"):FireClient(player, syncPayload)
end

function DockTrophyService.init(): ()
	_ensureFolder()
	Players.PlayerRemoving:Connect(function(player: Player)
		_inspectLimiter.clear(player)
	end)
end

return DockTrophyService
