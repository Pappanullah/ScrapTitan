--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetRegistry = {}

AssetRegistry.NAMES = table.freeze({
	-- Titanen & Kerne
	TitanHead_MK1_Krake = "TitanHead_MK1_Krake",
	TitanHead_MK2_Engel = "TitanHead_MK2_Engel",
	TitanHead_MK3_Abyssal = "TitanHead_MK3_Abyssal",
	TitanHeadChest = "TitanHeadChest",
	TitanTorsoArmor = "TitanTorsoArmor",
	TitanLegArmor = "TitanLegArmor",
	TitanShoulderCannon = "TitanShoulderCannon",
	CoreStandard = "CoreStandard",
	CoreAbyssal = "CoreAbyssal",

	-- Werkzeuge
	Cutter_T1_RustTorch = "Cutter_T1_RustTorch",
	PlasmaCutterTool = "PlasmaCutterTool",
	Cutter_T3_LaserLance = "Cutter_T3_LaserLance",
	Cutter_T5_AbyssalReaper = "Cutter_T5_AbyssalReaper",

	-- Dock-Verteidigung & Dock-Umgebung
	Turret_StunLaser = "Turret_StunLaser",
	Turret_TripLaserPylon = "Turret_TripLaserPylon",
	DockCraneBoom = "DockCraneBoom",
	PlayerDockPlatform = "PlayerDockPlatform",
	DockControlConsole = "DockControlConsole",

	-- Welt, Hub & Drops
	BlackMarketBooth = "BlackMarketBooth",
	MarketNpcBot = "MarketNpcBot",
	SmokestackTower = "SmokestackTower",
	IndustrialFan = "IndustrialFan",
	AcidPipeSegment = "AcidPipeSegment",
	ZiplinePylon = "ZiplinePylon",
	ScrapPlate = "ScrapPlate",
	ScrapCoil = "ScrapCoil",
	ScrapFuelPod = "ScrapFuelPod",
	ScrapCrawler = "ScrapCrawler",
	CannonWeaponModule = "CannonWeaponModule",
	HubFusionReactor = "HubFusionReactor",
	HubForgeStation = "HubForgeStation",
	OverloadHeatVent = "OverloadHeatVent",
	SteamGeyserNozzle = "SteamGeyserNozzle",
	HubHoloProjector = "HubHoloProjector",
	HubContractTerminal = "HubContractTerminal",
	TitanMutatorBeacon = "TitanMutatorBeacon",
	DockAudioSpeakerTower = "DockAudioSpeakerTower",
	TrophyCannonSlayer = "TrophyCannonSlayer",
	TrophyOverloadBreaker = "TrophyOverloadBreaker",
	TrophyBazaarContractor = "TrophyBazaarContractor",
	IndustrialJumpPad = "IndustrialJumpPad",
	AerialBoosterRing = "AerialBoosterRing",
	TrophyAerialAce = "TrophyAerialAce",
	ScaffoldCatwalkTower = "ScaffoldCatwalkTower",
	ZiplineAnchorRig = "ZiplineAnchorRig",
	AerialComboBeacon = "AerialComboBeacon",
	DockCraneGantry = "DockCraneGantry",
	ScrapSmelterHopper = "ScrapSmelterHopper",
	OverchargeBreachCore = "OverchargeBreachCore",
	PitRailgunTurret = "PitRailgunTurret",
	PitHazardBarrier = "PitHazardBarrier",
	StaggerResonanceNode = "StaggerResonanceNode",
	TitanPitPedestal = "TitanPitPedestal",
	PitCoolingGrate = "PitCoolingGrate",
	RailgunOverchargeCoil = "RailgunOverchargeCoil",
	PitPowerConduit = "PitPowerConduit",
	ArenaFloodlightTower = "ArenaFloodlightTower",
	ReactorOverheatCore = "ReactorOverheatCore",
	BazaarGateArch = "BazaarGateArch",
	PitEntryRamp = "PitEntryRamp",
	ArenaStatusPylon = "ArenaStatusPylon",
	DockBridgeSpan = "DockBridgeSpan",
	OverheadCableGantry = "OverheadCableGantry",
	ArenaTelemetryConsole = "ArenaTelemetryConsole",
	TelemetryHoloProjector = "TelemetryHoloProjector",
	PitRailgunCapacitorBank = "PitRailgunCapacitorBank",
	DockRepairGantry = "DockRepairGantry",
	TitanCoreExtractionPod = "TitanCoreExtractionPod",
	PitAerialRingPylon = "PitAerialRingPylon",
	BazaarContractTerminal = "BazaarContractTerminal",
	TitanOverloadShieldGen = "TitanOverloadShieldGen",
	DockUpgradeWorkbench = "DockUpgradeWorkbench",
	PitHazardSirenBeacon = "PitHazardSirenBeacon",
	BazaarHoloLeaderboard = "BazaarHoloLeaderboard",
	PitSteamPipeManifold = "PitSteamPipeManifold",
	TitanDebrisCrusher = "TitanDebrisCrusher",
	TitanCoolingTower = "TitanCoolingTower",
	DockDroneLandingPad = "DockDroneLandingPad",
	PitEmergencyCatwalkGate = "PitEmergencyCatwalkGate",
	ScrapTitanMonumentStatue = "ScrapTitanMonumentStatue",
	TitanSolarCoreReactor = "TitanSolarCoreReactor",
	TitanAbyssalPauldron = "TitanAbyssalPauldron",
	BazaarPrestigePedestal = "BazaarPrestigePedestal",
	PitMagneticArcCoil = "PitMagneticArcCoil",
	DockScrapConveyorChute = "DockScrapConveyorChute",
	BazaarNeonSignBanner = "BazaarNeonSignBanner",
	ArenaSkyCraneBoom = "ArenaSkyCraneBoom",
	PitEmergencyJumpPad = "PitEmergencyJumpPad",
	HubMasterControlArch = "HubMasterControlArch",
	ScrapTitanApexTrophyCore = "ScrapTitanApexTrophyCore",
	PitEndgameCounterNode = "PitEndgameCounterNode",
	AbyssalVoidEmitter = "AbyssalVoidEmitter",
	SolarFlarePylon = "SolarFlarePylon",
	BossRushBeacon = "BossRushBeacon",
	PrestigeSeasonObelisk = "PrestigeSeasonObelisk",
	ApexBossRushGate = "ApexBossRushGate",
	PbrMaterialFoundry = "PbrMaterialFoundry",
	ArenaFloodlightGantry = "ArenaFloodlightGantry",
	TitanSalvageCraneHook = "TitanSalvageCraneHook",
	ScrapTitanCenturyCore = "ScrapTitanCenturyCore",
	PitChainResonancePylon = "PitChainResonancePylon",
	MilestoneFiftyArch = "MilestoneFiftyArch",
	BazaarFlashDealKiosk = "BazaarFlashDealKiosk",
	DockPrestigeTrophyPedestal = "DockPrestigeTrophyPedestal",
	PitWeatherSensorArray = "PitWeatherSensorArray",
	CarbonAlloyChassisRack = "CarbonAlloyChassisRack",
	SolarEclipseDish = "SolarEclipseDish",
	BazaarMutationCodexWall = "BazaarMutationCodexWall",
	AbyssalMutationVat = "AbyssalMutationVat",
	ScrapTitanOverlordBanner = "ScrapTitanOverlordBanner",
	RustCanyonMechHand = "RustCanyonMechHand",
	MoltenFoundryCrucible = "MoltenFoundryCrucible",
	AbyssalTitanRibArch = "AbyssalTitanRibArch",
	TitanRebuildBayGantry = "TitanRebuildBayGantry",
	ReactorPlasmaTurbine = "ReactorPlasmaTurbine",
	ZonePortalArchway = "ZonePortalArchway",
	ApexExoPackUnit = "ApexExoPackUnit",
	ColossusBossWeakpointCore = "ColossusBossWeakpointCore",
	HangarShowcaseTerminal = "HangarShowcaseTerminal",
})

export type CloneVisualOptions = {
	anchored: boolean?,
	canCollide: boolean?,
	color: Color3?,
	scale: number?,
}

function AssetRegistry.getFolder(): Folder?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets and assets:IsA("Folder") then
		return assets
	end
	return nil
end

function AssetRegistry.has(name: string): boolean
	local folder = AssetRegistry.getFolder()
	if not folder then
		return false
	end
	return folder:FindFirstChild(name) ~= nil
end

local function _configureParts(
	root: Instance,
	anchored: boolean,
	canCollide: boolean,
	color: Color3?
): ()
	if root:IsA("BasePart") then
		root.Anchored = anchored
		root.CanCollide = canCollide
		if color then
			root.Color = color
		end
	end
	for _, desc in ipairs(root:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = anchored
			desc.CanCollide = canCollide
			if color then
				desc.Color = color
			end
		end
	end
end

function AssetRegistry.cloneVisual(
	name: string,
	cf: CFrame,
	parent: Instance,
	opts: CloneVisualOptions?
): Instance?
	local folder = AssetRegistry.getFolder()
	if not folder then
		return nil
	end
	local template = folder:FindFirstChild(name)
	if not template then
		return nil
	end

	local anchored = if opts and opts.anchored ~= nil then opts.anchored else true
	local canCollide = if opts and opts.canCollide ~= nil then opts.canCollide else false
	local color = if opts then opts.color else nil

	local clone = template:Clone()
	_configureParts(clone, anchored, canCollide, color)

	if opts and opts.scale and opts.scale > 0 then
		if clone:IsA("Model") then
			clone:ScaleTo(opts.scale)
		elseif clone:IsA("BasePart") then
			clone.Size *= opts.scale
		end
	end

	if clone:IsA("BasePart") then
		clone.CFrame = cf
	elseif clone:IsA("Model") then
		clone:PivotTo(cf)
	end

	clone.Name = "Mesh_" .. name
	clone.Parent = parent
	return clone
end

function AssetRegistry.attachVisualToPart(
	name: string,
	hostPart: BasePart,
	opts: CloneVisualOptions?
): Instance?
	local folder = AssetRegistry.getFolder()
	if not folder then
		return nil
	end
	local template = folder:FindFirstChild(name)
	if not template then
		return nil
	end

	local clone = template:Clone()
	local color = if opts then opts.color else nil
	_configureParts(clone, false, false, color)

	if opts and opts.scale and opts.scale > 0 then
		if clone:IsA("Model") then
			clone:ScaleTo(opts.scale)
		elseif clone:IsA("BasePart") then
			clone.Size *= opts.scale
		end
	end

	if clone:IsA("BasePart") then
		clone.Massless = true
		clone.CFrame = hostPart.CFrame
		local w = Instance.new("WeldConstraint")
		w.Part0 = hostPart
		w.Part1 = clone
		w.Parent = clone
	elseif clone:IsA("Model") then
		clone:PivotTo(hostPart.CFrame)
		for _, desc in ipairs(clone:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Massless = true
				local w = Instance.new("WeldConstraint")
				w.Part0 = hostPart
				w.Part1 = desc
				w.Parent = desc
			end
		end
	else
		clone:Destroy()
		return nil
	end

	hostPart.Transparency = 1
	clone.Parent = hostPart
	return clone
end

function AssetRegistry.attachToHand(
	name: string,
	hand: BasePart,
	offsetCF: CFrame,
	parent: Instance
): Instance?
	local folder = AssetRegistry.getFolder()
	if not folder then
		return nil
	end
	local template = folder:FindFirstChild(name)
	if not template then
		return nil
	end

	local clone = template:Clone()
	local targetCF = hand.CFrame * offsetCF

	if clone:IsA("BasePart") then
		clone.Anchored = false
		clone.CanCollide = false
		clone.Massless = true
		clone.CFrame = targetCF
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = clone
		weld.Parent = clone
	elseif clone:IsA("Model") then
		clone:PivotTo(targetCF)
		for _, desc in ipairs(clone:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = false
				desc.CanCollide = false
				desc.Massless = true
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = hand
				weld.Part1 = desc
				weld.Parent = desc
			end
		end
	else
		clone:Destroy()
		return nil
	end

	clone.Name = "Mesh_" .. name
	clone.Parent = parent
	return clone
end

return AssetRegistry
