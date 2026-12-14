--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local ToolVisualService = require(script.Parent:WaitForChild("ToolVisualService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local WorldBuilderService = {}

local _arenaFolder: Folder? = nil
local _acidPart: BasePart? = nil
local _acidY = TitanConfig.ACID_MIN_Y
local _acidRising = false
local _acidColorOverride: Color3? = nil
local _acidHeightOverride: number? = nil
local _acidDamageCooldown: { [Player]: number } = {}
local _jumpPadCooldown: { [Player]: number } = {}
local _boosterRingDebounce: { [Player]: number } = {}
local _aerialBoosterRingHandler: ((Player, BasePart) -> ())? = nil
local _telemetryConsoleHandler: ((Player) -> ())? = nil
local _contractTerminalHandler: ((Player) -> ())? = nil
local _monumentPrestigeHandler: ((Player) -> ())? = nil
local _endgameCounterCallback: ((Player, number) -> ())? = nil
local _prestigeSeasonCallback: ((Player) -> ())? = nil
local _flashDealCallback: ((Player) -> ())? = nil
local _mutationCodexCallback: ((Player) -> ())? = nil
local _ziplineActive: { [Player]: boolean } = {}
local _ziplineLimiter = SecurityAudit.createLimiter("Zipline", 3, 1)
local _hubBoothLimiter = SecurityAudit.createLimiter("HubBooth", 4, 2)
local _telemetryConsoleLimiter = SecurityAudit.createLimiter("TelemetryConsole", 1, 1 / 1.5)
local _contractTerminalLimiter = SecurityAudit.createLimiter("ContractTerminal", 1, 1 / 1.5)
local _monumentPrestigeLimiter = SecurityAudit.createLimiter("MonumentPrestige", 1, 0.5)
local _endgameCounterLimiter = SecurityAudit.createLimiter("EndgameCounterNode", 2, 0.5)
local _prestigeSeasonLimiter = SecurityAudit.createLimiter("PrestigeSeasonTerminal", 1, 1 / 1.5)
local _flashDealLimiter = SecurityAudit.createLimiter("FlashDealKiosk", 1, 1 / 1.5)
local _mutationCodexLimiter = SecurityAudit.createLimiter("MutationCodexWall", 1, 1 / 1.5)
type MonumentPrestigeDisplayRef = {
	killLabel: TextLabel,
	statusLabel: TextLabel,
	stroke: UIStroke,
	light: PointLight?,
}
local _monumentPrestigeDisplays: { MonumentPrestigeDisplayRef } = {}
local _leaderboardLabels: { TextLabel } = {}
local _pitHoloLabels: { TextLabel } = {}
local _pitHoloRing: BasePart? = nil
local _geyserPositions: { Vector3 } = {}
local _geyserGlowRings: { [number]: BasePart } = {}
local _mutatorBeaconEmitters: { BasePart } = {}
local _mutatorBeaconLights: { PointLight } = {}

type ResonanceNodeVisual = {
	index: number,
	core: BasePart,
	light: PointLight,
	label: TextLabel,
	beam: Beam,
}
local _resonanceNodes: { ResonanceNodeVisual } = {}
local _resonanceNodesActive = false
local RESONANCE_IDLE_CYAN = Color3.fromRGB(0, 225, 255)
local RESONANCE_ACTIVE_GOLD = Color3.fromRGB(255, 210, 60)

local PIT_IDLE_CYAN = Color3.fromRGB(0, 210, 255)
local PIT_OVERHEAT_ORANGE = Color3.fromRGB(255, 92, 24)
local _pitCoolingGrateCores: { BasePart } = {}
local _pitCoolingGrateLights: { PointLight } = {}
local _pitCoolingGrateEmitters: { ParticleEmitter } = {}
local _pitPowerConduitSegments: { BasePart } = {}
local _pitPowerConduitLights: { PointLight } = {}

export type ArenaFloodlightMode = "Idle" | "Overload" | "Stagger" | "Execution"
export type RailgunCapacitorState = "Idle" | "Charging" | "Ready" | "Overcharged"

type RailgunCapacitorBankEntry = {
	side: "West" | "East",
	state: RailgunCapacitorState,
	coils: { BasePart },
	chargeBars: { BasePart },
	light: PointLight,
}

local _railgunCapacitorBanks: { [string]: RailgunCapacitorBankEntry } = {}
local CAPACITOR_IDLE_COLOR = Color3.fromRGB(48, 92, 122)
local CAPACITOR_CHARGING_COLOR = Color3.fromRGB(255, 165, 45)
local CAPACITOR_READY_COLOR = Color3.fromRGB(0, 235, 255)

export type ContractTerminalEntry = {
	title: string,
	progressText: string,
	rewardText: string,
	completed: boolean,
}

type ContractTerminalRowRefs = {
	rowFrame: Frame,
	rowStroke: UIStroke,
	titleLabel: TextLabel,
	progressLabel: TextLabel,
	rewardLabel: TextLabel,
}

type ContractTerminalRefs = {
	rows: { ContractTerminalRowRefs },
	emptyLabel: TextLabel,
	light: PointLight,
}

local _contractTerminalRefs: ContractTerminalRefs? = nil

type CoreExtractionPodEntry = {
	dockIndex: number,
	rings: { BasePart },
	baseColors: { Color3 },
	light: PointLight,
	token: number,
}

local _coreExtractionPods: { [number]: CoreExtractionPodEntry } = {}
local _droneLandingPadPositions: { Vector3 } = {}
local POD_IDLE_RING_CYAN = Color3.fromRGB(0, 215, 255)
local POD_IDLE_RING_GOLD = Color3.fromRGB(235, 185, 55)
local POD_PULSE_GOLD = Color3.fromRGB(255, 215, 75)
local POD_PULSE_CYAN = Color3.fromRGB(95, 250, 255)

export type HazardSirenMode = "Idle" | "Overload" | "Critical"

type ShieldGeneratorEntry = {
	index: number,
	active: boolean,
	cores: { BasePart },
	light: PointLight,
}

type HazardSirenEntry = {
	index: number,
	lens: BasePart,
	lensPivot: CFrame,
	light: PointLight,
}

local _shieldGenerators: { [number]: ShieldGeneratorEntry } = {}
local _hazardSirenBeacons: { HazardSirenEntry } = {}
local _hazardSirenMode: HazardSirenMode = "Idle"
local _hazardSirenToken = 0
local SHIELD_GEN_ACTIVE_COLOR = Color3.fromRGB(0, 230, 255)
local SHIELD_GEN_BROKEN_COLOR = Color3.fromRGB(68, 36, 44)
local SIREN_IDLE_COLOR = Color3.fromRGB(70, 92, 118)
local SIREN_OVERLOAD_A = Color3.fromRGB(255, 115, 28)
local SIREN_OVERLOAD_B = Color3.fromRGB(255, 200, 60)
local SIREN_CRITICAL_A = Color3.fromRGB(255, 38, 62)
local SIREN_CRITICAL_B = Color3.fromRGB(255, 210, 75)

export type SteamManifoldMode = "Idle" | "Overdrive"

type SteamManifoldEntry = {
	index: number,
	valves: { BasePart },
	light: PointLight,
}

export type MagneticArcCoilMode = "Idle" | "Charging" | "Surge"

type MagneticArcCoilEntry = {
	index: number,
	coils: { BasePart },
	light: PointLight,
}

local _magneticArcCoils: { MagneticArcCoilEntry } = {}
local _magneticArcCoilMode: MagneticArcCoilMode = "Idle"
local ARC_COIL_IDLE_COLOR = Color3.fromRGB(55, 115, 145)
local ARC_COIL_CHARGING_COLOR = Color3.fromRGB(255, 175, 45)
local ARC_COIL_SURGE_A = Color3.fromRGB(0, 235, 255)
local ARC_COIL_SURGE_B = Color3.fromRGB(165, 95, 255)

local _steamManifolds: { SteamManifoldEntry } = {}
local _steamManifoldMode: SteamManifoldMode = "Idle"
local MANIFOLD_IDLE_COLOR = Color3.fromRGB(68, 175, 215)
local MANIFOLD_OVERDRIVE_A = Color3.fromRGB(255, 205, 65)
local MANIFOLD_OVERDRIVE_B = Color3.fromRGB(70, 245, 255)

export type EndgameCounterNodeMode = "Idle" | "VoidPull" | "SolarFlareSweep" | "Countered"

type EndgameCounterNodeEntry = {
	index: number,
	emitterRing: BasePart,
	light: PointLight,
	titleLabel: TextLabel,
	statusLabel: TextLabel,
	stroke: UIStroke,
	prompt: ProximityPrompt,
}

local _endgameCounterNodes: { EndgameCounterNodeEntry } = {}
local _endgameCounterNodeMode: EndgameCounterNodeMode = "Idle"
local COUNTER_NODE_IDLE_COLOR = Color3.fromRGB(70, 145, 185)
local COUNTER_NODE_VOID_COLOR = Color3.fromRGB(195, 75, 255)
local COUNTER_NODE_SOLAR_COLOR = Color3.fromRGB(255, 206, 78)
local COUNTER_NODE_COUNTERED_COLOR = Color3.fromRGB(0, 235, 255)

export type BossRushWorldMode = "Idle" | "Stage1" | "Stage2" | "Stage3" | "Victory"

export type PrestigeSeasonEntry = {
	name: string,
	score: number,
}

type PrestigeSeasonRowRefs = {
	rowFrame: Frame,
	rankLabel: TextLabel,
	nameLabel: TextLabel,
	scoreLabel: TextLabel,
}

type PrestigeSeasonTerminalRefs = {
	rushHeaderLabel: TextLabel,
	rows: { PrestigeSeasonRowRefs },
	emptyLabel: TextLabel,
	rootStroke: UIStroke,
	light: PointLight,
}

type BossRushLandmarkEntry = {
	emitters: { BasePart },
	lights: { PointLight },
}

type FlashDealKioskRefs = {
	titleLabel: TextLabel,
	bonusLabel: TextLabel,
	timerLabel: TextLabel,
	rootStroke: UIStroke,
	light: PointLight,
}

type MutationCodexWallRefs = {
	leaderLabel: TextLabel,
	totalLabel: TextLabel,
	bonusLabel: TextLabel,
	rootStroke: UIStroke,
	light: PointLight,
}

local _prestigeSeasonRefs: PrestigeSeasonTerminalRefs? = nil
local _flashDealRefs: FlashDealKioskRefs? = nil
local _mutationCodexRefs: MutationCodexWallRefs? = nil
local _bossRushLandmarks: { BossRushLandmarkEntry } = {}
local _bossRushWorldMode: BossRushWorldMode = "Idle"
local BOSS_RUSH_IDLE_COLOR = Color3.fromRGB(65, 165, 215)
local BOSS_RUSH_STAGE1_COLOR = Color3.fromRGB(255, 204, 64)
local BOSS_RUSH_STAGE2_COLOR = Color3.fromRGB(205, 78, 255)
local BOSS_RUSH_STAGE3_COLOR = Color3.fromRGB(255, 216, 82)
local BOSS_RUSH_VICTORY_COLOR = Color3.fromRGB(68, 245, 185)

export type TelemetryConsoleSnapshot = {
	active: boolean?,
	titanName: string?,
	rarityLabel: string?,
	integrityPercent: number?,
	remainingBreakGroups: number?,
	totalBreakGroups: number?,
	coreExposed: boolean?,
	coreHarvested: boolean?,
	nextSpawnIn: number?,
	mutatorBadge: string?,
	mutatorColor: Color3?,
	overloadActive: boolean?,
	geyserStage: string?,
	staggerActive: boolean?,
	executionActive: boolean?,
	railgunWestReady: boolean?,
	railgunEastReady: boolean?,
	coopSynergyActive: boolean?,
	coopPlayerCount: number?,
	coopMultiplier: number?,
	synergyOverdriveActive: boolean?,
}

type TelemetryConsoleState = {
	active: boolean,
	titanName: string,
	rarityLabel: string,
	integrityPercent: number,
	remainingBreakGroups: number,
	totalBreakGroups: number,
	coreExposed: boolean,
	coreHarvested: boolean,
	nextSpawnIn: number,
	mutatorBadge: string,
	mutatorColor: Color3,
	overloadActive: boolean,
	geyserStage: string,
	staggerActive: boolean,
	executionActive: boolean,
	railgunWestReady: boolean,
	railgunEastReady: boolean,
	coopSynergyActive: boolean,
	coopPlayerCount: number,
	coopMultiplier: number,
	synergyOverdriveActive: boolean,
}

type TelemetryConsoleRefs = {
	bgStroke: UIStroke,
	consoleLight: PointLight,
	titanNameLabel: TextLabel,
	titanTierLabel: TextLabel,
	hpFill: Frame,
	hpTextLabel: TextLabel,
	partsLabel: TextLabel,
	coreLabel: TextLabel,
	phaseBadge: TextLabel,
	phaseStroke: UIStroke,
	mutatorBadge: TextLabel,
	mutatorStroke: UIStroke,
	geyserBadge: TextLabel,
	geyserStroke: UIStroke,
	railgunBadge: TextLabel,
	railgunStroke: UIStroke,
	coopBadge: TextLabel,
	coopStroke: UIStroke,
}

local _telemetryConsoleRefs: TelemetryConsoleRefs? = nil
local _telemetryHpTween: Tween? = nil
local _telemetryState: TelemetryConsoleState = {
	active = false,
	titanName = "KEIN TITAN",
	rarityLabel = "STANDBY",
	integrityPercent = 0,
	remainingBreakGroups = 0,
	totalBreakGroups = 0,
	coreExposed = false,
	coreHarvested = false,
	nextSpawnIn = 0,
	mutatorBadge = "STANDARD",
	mutatorColor = Color3.fromRGB(130, 175, 210),
	overloadActive = false,
	geyserStage = "Idle",
	staggerActive = false,
	executionActive = false,
	railgunWestReady = true,
	railgunEastReady = true,
	coopSynergyActive = false,
	coopPlayerCount = 0,
	coopMultiplier = 1.0,
	synergyOverdriveActive = false,
}

type FinisherChainPylonEntry = {
	stackRings: { BasePart },
	light: PointLight,
	statusLabel: TextLabel,
	titleLabel: TextLabel,
	stroke: UIStroke,
}
local _finisherChainPylons: { FinisherChainPylonEntry } = {}
local CHAIN_PYLON_IDLE_COLOR = Color3.fromRGB(95, 130, 165)
local CHAIN_PYLON_OFF_COLOR = Color3.fromRGB(36, 44, 58)
local CHAIN_PYLON_AMBER_COLOR = Color3.fromRGB(255, 175, 45)
local CHAIN_PYLON_MAGENTA_COLOR = Color3.fromRGB(255, 75, 220)
local CHAIN_PYLON_GOLD_COLOR = Color3.fromRGB(255, 215, 65)

type WeatherSensorEntry = {
	beacon: BasePart,
	light: PointLight,
	titleLabel: TextLabel,
	modeLabel: TextLabel,
	bonusLabel: TextLabel,
	stroke: UIStroke,
}
local _weatherSensors: { WeatherSensorEntry } = {}
local WEATHER_SENSOR_IDLE_COLOR = Color3.fromRGB(115, 175, 225)
local WEATHER_SENSOR_ION_COLOR = Color3.fromRGB(0, 235, 255)
local WEATHER_SENSOR_ACID_COLOR = Color3.fromRGB(255, 185, 55)
local WEATHER_SENSOR_ECLIPSE_COLOR = Color3.fromRGB(255, 75, 220)

type ArenaStatusPylonEntry = {
	statusTitleLabel: TextLabel,
	statusDetailLabel: TextLabel,
	beaconPart: BasePart,
	pointLight: PointLight,
}
local _arenaStatusPylons: { ArenaStatusPylonEntry } = {}
local _arenaPylonLockMode: ("Stagger" | "Execution")? = nil
local _arenaPylonLockUntil = 0

type ArenaFloodlightEntry = {
	headPart: BasePart,
	baseCFrame: CFrame,
	spotLight: SpotLight,
	lensPart: BasePart,
	headTween: Tween?,
	lightTween: Tween?,
	lensTween: Tween?,
}
local _arenaFloodlights: { ArenaFloodlightEntry } = {}
local _arenaFloodlightToken = 0
local FLOODLIGHT_HEAD_TWEEN_INFO =
	TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local FLOODLIGHT_LIGHT_TWEEN_INFO =
	TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function _cancelFloodlightTweens(entry: ArenaFloodlightEntry): ()
	if entry.headTween then
		entry.headTween:Cancel()
		entry.headTween = nil
	end
	if entry.lightTween then
		entry.lightTween:Cancel()
		entry.lightTween = nil
	end
	if entry.lensTween then
		entry.lensTween:Cancel()
		entry.lensTween = nil
	end
end

local STEAM_GEYSER_RADIUS = 46
local STEAM_GEYSER_Y = 1.2
local STEAM_GEYSER_ANGLES: { number } = {
	math.pi * 0.25,
	math.pi * 0.75,
	math.pi * 1.25,
	math.pi * 1.75,
}

local function _makePart(props: {
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	parent: Instance,
	canCollide: boolean?,
	transparency: number?,
	shape: Enum.PartType?,
}): BasePart
	local p = Instance.new("Part")
	p.Name = props.name
	p.Size = props.size
	p.CFrame = props.cf
	p.Color = props.color
	p.Material = props.material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = if props.canCollide ~= nil then props.canCollide else true
	p.Transparency = props.transparency or 0
	if props.shape then
		p.Shape = props.shape
	end
	p.Parent = props.parent
	return p
end

local function _addSign(
	parent: Instance,
	text: string,
	size: UDim2,
	offset: Vector3,
	color: Color3
): ()
	local bb = Instance.new("BillboardGui")
	bb.Size = size
	bb.StudsOffset = offset
	bb.MaxDistance = 48
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	lbl.BackgroundTransparency = 0.2
	lbl.Text = text
	lbl.TextColor3 = color
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = lbl
end

local function _hideModelParts(model: Model): ()
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Transparency = 1
			desc.CanCollide = false
		elseif desc:IsA("Light") then
			desc.Enabled = false
		end
	end
end

local function _applyIndustrialGrateVariant(model: Model): ()
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Material == Enum.Material.Metal then
			desc.MaterialVariant = "ScrapIndustrialGrate"
		end
	end
end

local function _applyCarbonAlloyVariant(model: Model): ()
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Material == Enum.Material.Metal then
			pcall(function()
				desc.MaterialVariant = "ScrapCarbonAlloy"
			end)
		end
	end
end

local function _buildJumpPad(arena: Folder, pos: Vector3, idx: number): ()
	local padModel = Instance.new("Model")
	padModel.Name = "IndustrialJumpPad_" .. tostring(idx)
	padModel.Parent = arena

	local baseCF = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))

	local visualModel = Instance.new("Model")
	visualModel.Name = "ProceduralVisual"
	visualModel.Parent = padModel

	-- Abgeschrägter Dunkelstahl-Sockel
	_makePart({
		name = "BasePlinth",
		size = Vector3.new(8.2, 0.55, 8.2),
		cf = baseCF * CFrame.new(0, -0.35, 0),
		color = Color3.fromRGB(30, 35, 44),
		material = Enum.Material.DiamondPlate,
		parent = visualModel,
	})
	_makePart({
		name = "PlinthBevelTrim",
		size = Vector3.new(7.4, 0.28, 7.4),
		cf = baseCF * CFrame.new(0, 0.02, 0),
		color = Color3.fromRGB(52, 60, 72),
		material = Enum.Material.Metal,
		parent = visualModel,
	})

	-- 2 angewinkelte Hydraulik-Stoßdämpferzylinder (links & rechts)
	for _, side in ipairs({ -1, 1 }) do
		local shockCF = baseCF
			* CFrame.new(side * 3.55, 0.65, 0.35)
			* CFrame.Angles(math.rad(-18), 0, math.rad(side * 16))
		local cylinder = _makePart({
			name = if side < 0 then "HydraulicShockL" else "HydraulicShockR",
			size = Vector3.new(1.85, 0.65, 0.65),
			cf = shockCF * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(92, 102, 116),
			material = Enum.Material.Metal,
			parent = visualModel,
			shape = Enum.PartType.Cylinder,
		})
		cylinder.CanQuery = false
		local piston = _makePart({
			name = if side < 0 then "HydraulicCollarL" else "HydraulicCollarR",
			size = Vector3.new(0.28, 0.78, 0.78),
			cf = shockCF * CFrame.new(0, 0.48, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(65, 225, 255),
			material = Enum.Material.Neon,
			parent = visualModel,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		piston.CanQuery = false
	end

	-- Zentrales leuchtendes Cyan-Launchpad (Touched-Trigger)
	local pad = _makePart({
		name = "JumpPad_" .. tostring(idx),
		size = Vector3.new(6.2, 0.36, 6.2),
		cf = baseCF * CFrame.new(0, 0.22, 0),
		color = Color3.fromRGB(65, 225, 255),
		material = Enum.Material.Neon,
		parent = padModel,
	})

	-- Richtungs-Chevrons (zeigen nach vorne in Richtung Arena-Zentrum)
	for _, cz in ipairs({ 0.9, -0.7 }) do
		for _, side in ipairs({ -1, 1 }) do
			local chevron = _makePart({
				name = "DirectionChevron",
				size = Vector3.new(1.7, 0.08, 0.34),
				cf = baseCF
					* CFrame.new(side * 0.68, 0.43, cz)
					* CFrame.Angles(0, math.rad(side * -34), 0),
				color = Color3.fromRGB(215, 252, 255),
				material = Enum.Material.Neon,
				parent = visualModel,
				canCollide = false,
			})
			chevron.CanQuery = false
		end
	end

	local padLight = Instance.new("PointLight")
	padLight.Name = "LaunchPadLight"
	padLight.Color = Color3.fromRGB(65, 225, 255)
	padLight.Range = 16
	padLight.Brightness = 2
	padLight.Parent = pad

	_addSign(
		pad,
		"JUMP PAD",
		UDim2.fromOffset(110, 30),
		Vector3.new(0, 3.2, 0),
		Color3.fromRGB(115, 240, 255)
	)

	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.IndustrialJumpPad, baseCF, padModel) then
		pad.Transparency = 1
		_hideModelParts(visualModel)
	end

	-- Overhaul 44: PitEmergencyJumpPad_1..4 an den Jump-Pad-Positionen
	do
		local emergencyCF = baseCF * CFrame.new(0, -0.62, 5.4)
		local emergencyModel = Instance.new("Model")
		emergencyModel.Name = "PitEmergencyJumpPad_" .. tostring(idx)
		emergencyModel.Parent = arena

		local procEmergency = Instance.new("Model")
		procEmergency.Name = "ProceduralPitEmergencyJumpPad"
		procEmergency.Parent = emergencyModel

		_makePart({
			name = "EmergencyPadHousing",
			size = Vector3.new(4.2, 0.55, 2.8),
			cf = emergencyCF * CFrame.new(0, 0.275, 0),
			color = Color3.fromRGB(34, 40, 48),
			material = Enum.Material.DiamondPlate,
			parent = procEmergency,
		})
		local hazardPlate = _makePart({
			name = "EmergencyPadHazardPlate",
			size = Vector3.new(3.6, 0.2, 2.2),
			cf = emergencyCF * CFrame.new(0, 0.62, 0),
			color = Color3.fromRGB(245, 175, 40),
			material = Enum.Material.Metal,
			parent = procEmergency,
			canCollide = false,
		})
		hazardPlate.CanQuery = false
		local beaconRing = _makePart({
			name = "EmergencyPadCyanRing",
			size = Vector3.new(2.8, 0.14, 1.6),
			cf = emergencyCF * CFrame.new(0, 0.74, 0),
			color = Color3.fromRGB(0, 235, 255),
			material = Enum.Material.Neon,
			parent = procEmergency,
			canCollide = false,
		})
		beaconRing.CanQuery = false

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.PitEmergencyJumpPad,
				emergencyCF,
				emergencyModel
			)
		then
			_hideModelParts(procEmergency)
		end
	end

	pad.Touched:Connect(function(hit: BasePart)
		local char = hit.Parent
		if not char or not char:IsA("Model") then
			return
		end
		local player = Players:GetPlayerFromCharacter(char)
		if not player then
			return
		end
		local now = os.clock()
		if _jumpPadCooldown[player] and now - _jumpPadCooldown[player] < 1.2 then
			return
		end
		_jumpPadCooldown[player] = now

		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
			local inward = (Vector3.new(0, pos.Y, 0) - pos)
			local dir = if inward.Magnitude > 0.1 then inward.Unit else Vector3.new(0, 0, -1)
			hum.Jump = true
			hrp.AssemblyLinearVelocity = dir * 32 + Vector3.new(0, TitanConfig.JUMP_PAD_POWER, 0)

			local expiresAt = os.clock() + 4.0
			player:SetAttribute("AirborneBoostUntil", expiresAt)
			local boostPayload: Remotes.AerialBoostPayload = {
				active = true,
				expiresAt = expiresAt,
				source = "JumpPad",
			}
			Remotes.get("AerialBoostState"):FireClient(player, boostPayload)
		end
	end)
end

local function _buildHazardTrimStrip(
	parent: Instance,
	namePrefix: string,
	startPos: Vector3,
	endPos: Vector3,
	segmentCount: number,
	width: number
): ()
	local delta = endPos - startPos
	local segLen = delta.Magnitude / segmentCount
	local dir = if delta.Magnitude > 0.001 then delta.Unit else Vector3.new(1, 0, 0)
	for i = 1, segmentCount do
		local t = (i - 0.5) / segmentCount
		local pos = startPos:Lerp(endPos, t)
		local isYellow = i % 2 == 1
		local strip = _makePart({
			name = namePrefix .. "_" .. tostring(i),
			size = Vector3.new(width, 0.12, segLen - 0.08),
			cf = CFrame.lookAt(pos, pos + dir),
			color = if isYellow then Color3.fromRGB(245, 190, 34) else Color3.fromRGB(24, 28, 34),
			material = if isYellow then Enum.Material.Metal else Enum.Material.DiamondPlate,
			parent = parent,
			canCollide = false,
		})
		strip.CanQuery = false
	end
end

local function _addScaffoldGuardrail(
	parent: Instance,
	cf: CFrame,
	startLocal: Vector3,
	endLocal: Vector3,
	namePrefix: string
): ()
	local worldStart = (cf * startLocal)
	local worldEnd = (cf * endLocal)
	local span = worldEnd - worldStart
	local len = span.Magnitude
	if len < 0.1 then
		return
	end
	local mid = worldStart:Lerp(worldEnd, 0.5)
	local railColor = Color3.fromRGB(235, 178, 42)
	local postColor = Color3.fromRGB(56, 61, 71)

	for _, heightOffset in ipairs({ 1.6, 3.2 }) do
		_makePart({
			name = namePrefix .. "_Rail_" .. tostring(math.floor(heightOffset * 10)),
			size = Vector3.new(0.24, 0.24, len),
			cf = CFrame.lookAt(
				mid + Vector3.new(0, heightOffset, 0),
				worldEnd + Vector3.new(0, heightOffset, 0)
			),
			color = railColor,
			material = Enum.Material.Metal,
			parent = parent,
		})
	end

	for idx, endPos in ipairs({ worldStart, worldEnd }) do
		_makePart({
			name = namePrefix .. "_Post_" .. tostring(idx),
			size = Vector3.new(0.32, 3.4, 0.32),
			cf = CFrame.new(endPos + Vector3.new(0, 1.7, 0)),
			color = postColor,
			material = Enum.Material.Metal,
			parent = parent,
		})
	end
end

local function _buildScaffolding(arena: Folder, angleRad: number, idx: number): ()
	local radius = 54
	local basePos = Vector3.new(math.cos(angleRad) * radius, 0.5, math.sin(angleRad) * radius)
	local cf = CFrame.lookAt(basePos, Vector3.new(0, 0.5, 0))

	local model = Instance.new("Model")
	model.Name = "Scaffold_" .. tostring(idx)
	model.Parent = arena

	local procedural = Instance.new("Model")
	procedural.Name = "ProceduralCatwalk"
	procedural.Parent = model

	-- 4 verstärkte Stahl-Stützen bis Y=16 + schwere Fußplatten
	local cornerIdx = 0
	for _, ox in ipairs({ -6, 6 }) do
		for _, oz in ipairs({ -6, 6 }) do
			cornerIdx += 1
			_makePart({
				name = "Pillar",
				size = Vector3.new(1.2, 16.5, 1.2),
				cf = cf * CFrame.new(ox, 8.25, oz),
				color = Color3.fromRGB(56, 61, 71),
				material = Enum.Material.Metal,
				parent = procedural,
			})
			_makePart({
				name = "Footplate_" .. tostring(cornerIdx),
				size = Vector3.new(2.6, 0.5, 2.6),
				cf = cf * CFrame.new(ox, 0.25, oz),
				color = Color3.fromRGB(40, 44, 52),
				material = Enum.Material.DiamondPlate,
				parent = procedural,
			})
		end
	end

	-- Diagonale Stahl-X-Kreuzstreben an beiden Z-Seiten (lässt -X/+X Rampenzugänge frei)
	local braceIdx = 0
	for _, oz in ipairs({ -6, 6 }) do
		for _, bay in ipairs({ { yBot = 0.8, yTop = 7.6 }, { yBot = 8.4, yTop = 15.6 } }) do
			for _, dir in ipairs({ 1, -1 }) do
				braceIdx += 1
				local pA = (cf * CFrame.new(-5.8 * dir, bay.yBot, oz)).Position
				local pB = (cf * CFrame.new(5.8 * dir, bay.yTop, oz)).Position
				local braceLen = (pB - pA).Magnitude
				local brace = _makePart({
					name = "CrossBrace_" .. tostring(braceIdx),
					size = Vector3.new(0.32, 0.32, braceLen),
					cf = CFrame.lookAt(pA:Lerp(pB, 0.5), pB),
					color = Color3.fromRGB(72, 78, 90),
					material = Enum.Material.Metal,
					parent = procedural,
					canCollide = false,
				})
				brace.CanQuery = false
			end
		end
	end

	-- Begehbare Plattform 1 (Y=8) & Plattform 2 (Y=16) als stabile Kollider direkt im Modell
	local deckMid = _makePart({
		name = "Deck_Mid",
		size = Vector3.new(14, 0.8, 14),
		cf = cf * CFrame.new(0, 8, 0),
		color = Color3.fromRGB(212, 155, 75),
		material = Enum.Material.DiamondPlate,
		parent = model,
	})
	local deckTop = _makePart({
		name = "Deck_Top",
		size = Vector3.new(14, 0.8, 14),
		cf = cf * CFrame.new(0, 16, 0),
		color = Color3.fromRGB(125, 133, 144),
		material = Enum.Material.DiamondPlate,
		parent = model,
	})

	-- Sicherheitsgeländer um Deck_Mid (Z-Seiten voll, -X/+X mit Rampenöffnung in der Mitte)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(-6.8, 8.4, -6.8),
		Vector3.new(6.8, 8.4, -6.8),
		"GuardMid_N"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(-6.8, 8.4, 6.8),
		Vector3.new(6.8, 8.4, 6.8),
		"GuardMid_S"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(-6.8, 8.4, -6.8),
		Vector3.new(-6.8, 8.4, -3.2),
		"GuardMid_W1"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(-6.8, 8.4, 3.2),
		Vector3.new(-6.8, 8.4, 6.8),
		"GuardMid_W2"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(6.8, 8.4, -6.8),
		Vector3.new(6.8, 8.4, -3.2),
		"GuardMid_E1"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(6.8, 8.4, 3.2),
		Vector3.new(6.8, 8.4, 6.8),
		"GuardMid_E2"
	)

	-- Sicherheitsgeländer um Deck_Top (-X/-Z/+Z voll, +X mit Öffnung für RampHigh)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(-6.8, 16.4, -6.8),
		Vector3.new(6.8, 16.4, -6.8),
		"GuardTop_N"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(-6.8, 16.4, 6.8),
		Vector3.new(6.8, 16.4, 6.8),
		"GuardTop_S"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(-6.8, 16.4, -6.8),
		Vector3.new(-6.8, 16.4, 6.8),
		"GuardTop_W"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(6.8, 16.4, -6.8),
		Vector3.new(6.8, 16.4, -3.2),
		"GuardTop_E1"
	)
	_addScaffoldGuardrail(
		procedural,
		cf,
		Vector3.new(6.8, 16.4, 3.2),
		Vector3.new(6.8, 16.4, 6.8),
		"GuardTop_E2"
	)

	-- Gelb-schwarze Warnmarkierungs-Streifen entlang der Außenkanten von Deck_Mid & Deck_Top
	for _, deckInfo in ipairs({ { tag = "Mid", y = 8.44 }, { tag = "Top", y = 16.44 } }) do
		local y = deckInfo.y
		_buildHazardTrimStrip(
			procedural,
			"HazardEdge_" .. deckInfo.tag .. "_N",
			(cf * CFrame.new(-6.7, y, -6.7)).Position,
			(cf * CFrame.new(6.7, y, -6.7)).Position,
			10,
			0.45
		)
		_buildHazardTrimStrip(
			procedural,
			"HazardEdge_" .. deckInfo.tag .. "_S",
			(cf * CFrame.new(-6.7, y, 6.7)).Position,
			(cf * CFrame.new(6.7, y, 6.7)).Position,
			10,
			0.45
		)
	end

	-- Warm-amber Arbeitsleuchte unter Deck_Top
	_makePart({
		name = "WorklightHousing",
		size = Vector3.new(2.2, 0.35, 1.2),
		cf = cf * CFrame.new(0, 15.42, 0),
		color = Color3.fromRGB(38, 42, 48),
		material = Enum.Material.Metal,
		parent = procedural,
		canCollide = false,
	})
	local lightLens = _makePart({
		name = "WorklightLens",
		size = Vector3.new(1.8, 0.2, 0.9),
		cf = cf * CFrame.new(0, 15.22, 0),
		color = Color3.fromRGB(255, 182, 85),
		material = Enum.Material.Neon,
		parent = procedural,
		canCollide = false,
	})
	lightLens.CanQuery = false

	local workLight = Instance.new("PointLight")
	workLight.Range = 24
	workLight.Brightness = 1.8
	workLight.Color = Color3.fromRGB(255, 182, 85)
	workLight.Parent = lightLens

	-- Begehbare Treppen-Rampe Boden -> Y=8 (-X Seite)
	local ramp1 = Instance.new("WedgePart")
	ramp1.Name = "RampLow"
	ramp1.Size = Vector3.new(5, 8, 16)
	ramp1.CFrame = cf * CFrame.new(-9.5, 4, 0) * CFrame.Angles(0, math.pi, 0)
	ramp1.Anchored = true
	ramp1.Material = Enum.Material.Metal
	ramp1.Color = Color3.fromRGB(196, 90, 50)
	ramp1.Parent = model

	-- Begehbare Treppen-Rampe Y=8 -> Y=16 (+X Seite)
	local ramp2 = Instance.new("WedgePart")
	ramp2.Name = "RampHigh"
	ramp2.Size = Vector3.new(5, 8, 16)
	ramp2.CFrame = cf * CFrame.new(9.5, 12, 0)
	ramp2.Anchored = true
	ramp2.Material = Enum.Material.Metal
	ramp2.Color = Color3.fromRGB(230, 184, 48)
	ramp2.Parent = model

	if
		AssetRegistry.cloneVisual(
			AssetRegistry.NAMES.ScaffoldCatwalkTower,
			cf,
			model,
			{ anchored = true, canCollide = false }
		)
	then
		_hideModelParts(procedural)
		deckMid.Transparency = 1
		deckTop.Transparency = 1
		ramp1.Transparency = 1
		ramp2.Transparency = 1
	end
	_applyIndustrialGrateVariant(model)

	-- Overhaul 40: PitEmergencyCatwalkGate_1..4 auf dem Pit-Catwalk (Deck_Top RampHigh-Zugang)
	do
		local gateCF = cf * CFrame.new(6.4, 16.4, 0) * CFrame.Angles(0, math.rad(90), 0)
		local gateModel = Instance.new("Model")
		gateModel.Name = "PitEmergencyCatwalkGate_" .. tostring(idx)
		gateModel.Parent = model

		local procGate = Instance.new("Model")
		procGate.Name = "ProceduralPitEmergencyCatwalkGate"
		procGate.Parent = gateModel

		for _, gx in ipairs({ -2.4, 2.4 }) do
			_makePart({
				name = "CatwalkGatePost",
				size = Vector3.new(0.45, 4.4, 0.55),
				cf = gateCF * CFrame.new(gx, 2.2, 0),
				color = Color3.fromRGB(48, 54, 64),
				material = Enum.Material.Metal,
				parent = procGate,
			})
			local beacon = _makePart({
				name = "CatwalkGateBeacon",
				size = Vector3.new(0.32, 0.32, 0.32),
				cf = gateCF * CFrame.new(gx, 4.55, 0),
				color = Color3.fromRGB(255, 168, 45),
				material = Enum.Material.Neon,
				parent = procGate,
				canCollide = false,
			})
			beacon.CanQuery = false
		end
		local lintel = _makePart({
			name = "CatwalkGateLintel",
			size = Vector3.new(5.4, 0.55, 0.65),
			cf = gateCF * CFrame.new(0, 4.25, 0),
			color = Color3.fromRGB(212, 155, 48),
			material = Enum.Material.DiamondPlate,
			parent = procGate,
			canCollide = false,
		})
		lintel.CanQuery = false
		local gateLight = Instance.new("PointLight")
		gateLight.Name = "CatwalkGateLight"
		gateLight.Color = Color3.fromRGB(255, 175, 65)
		gateLight.Brightness = 1.2
		gateLight.Range = 14
		gateLight.Parent = lintel

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.PitEmergencyCatwalkGate,
				gateCF,
				gateModel,
				{ anchored = true, canCollide = false }
			)
		then
			_hideModelParts(procGate)
		end
	end
end

local function _grantZiplineAerialBoost(player: Player): ()
	local expiresAt = os.clock() + 4.0
	player:SetAttribute("AirborneBoostUntil", expiresAt)
	local boostPayload: Remotes.AerialBoostPayload = {
		active = true,
		expiresAt = expiresAt,
		source = "Zipline",
		chainCount = 1,
		multiplier = 1.6,
	}
	Remotes.get("AerialBoostState"):FireClient(player, boostPayload)
end

local function _rideZipline(player: Player, startPos: Vector3, endPos: Vector3): ()
	if _ziplineActive[player] then
		return
	end
	if not _ziplineLimiter.consume(player) then
		return
	end
	if not SecurityAudit.isWithinDistance(player, startPos, 16, "Zipline") then
		return
	end

	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 then
		return
	end

	_ziplineActive[player] = true
	hrp.Anchored = true
	hum.PlatformStand = true
	_grantZiplineAerialBoost(player)

	local duration = TitanConfig.ZIPLINE_DURATION
	local elapsed = 0
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		local alpha = math.clamp(elapsed / duration, 0, 1)
		if not hrp.Parent or not hum.Parent or hum.Health <= 0 or alpha >= 1 then
			conn:Disconnect()
			_ziplineActive[player] = nil
			if hrp.Parent then
				hrp.CFrame = CFrame.lookAt(
					endPos,
					Vector3.new(endPos.X, endPos.Y, endPos.Z) + (endPos - startPos)
				)
				hrp.Anchored = false
				hrp.AssemblyLinearVelocity = Vector3.new(0, 10, 0)
			end
			if hum.Parent then
				hum.PlatformStand = false
			end
			if alpha >= 1 and hrp.Parent and hum.Parent and hum.Health > 0 then
				_grantZiplineAerialBoost(player)
			end
			return
		end

		local pos = startPos:Lerp(endPos, alpha)
		hrp.CFrame = CFrame.lookAt(pos, endPos)
	end)
end

local function _addZiplinePylonRig(
	arena: Folder,
	pylon: BasePart,
	pylonCF: CFrame,
	lookTarget: Vector3,
	tag: string,
	idx: number
): ()
	local rigVisuals = Instance.new("Model")
	rigVisuals.Name = "ZiplineRigVisual_" .. tag .. "_" .. tostring(idx)
	rigVisuals.Parent = arena

	local orientedCF =
		CFrame.lookAt(pylonCF.Position, Vector3.new(lookTarget.X, pylonCF.Position.Y, lookTarget.Z))
	for sideIdx, sideX in ipairs({ -1.35, 1.35 }) do
		local strut = _makePart({
			name = "ZiplineTensionBrace_" .. tag .. "_" .. tostring(idx) .. "_" .. tostring(
				sideIdx
			),
			size = Vector3.new(0.32, 4.4, 0.32),
			cf = orientedCF * CFrame.new(sideX, -0.8, 1.1) * CFrame.Angles(math.rad(-24), 0, 0),
			color = Color3.fromRGB(58, 64, 74),
			material = Enum.Material.Metal,
			parent = rigVisuals,
			canCollide = false,
		})
		strut.CanQuery = false
	end

	for chevIdx, yOff in ipairs({ 1.4, 2.5 }) do
		local chevron = _makePart({
			name = "ZiplineArrow_" .. tag .. "_" .. tostring(idx) .. "_" .. tostring(chevIdx),
			size = Vector3.new(0.9, 0.22, 0.35),
			cf = orientedCF * CFrame.new(0, yOff, -1.65) * CFrame.Angles(math.rad(-25), 0, 0),
			color = Color3.fromRGB(0, 240, 255),
			material = Enum.Material.Neon,
			parent = rigVisuals,
			canCollide = false,
		})
		chevron.CanQuery = false
	end

	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.ZiplineAnchorRig, pylonCF, arena) then
		pylon.Transparency = 1
		_hideModelParts(rigVisuals)
	elseif AssetRegistry.cloneVisual(AssetRegistry.NAMES.ZiplinePylon, pylonCF, arena) then
		pylon.Transparency = 1
	end
end

local function _buildZipline(arena: Folder, angleRad: number, idx: number): ()
	local startPos = Vector3.new(math.cos(angleRad) * 62, 6, math.sin(angleRad) * 62)
	local endPos = Vector3.new(
		math.cos(angleRad) * 114,
		TitanConfig.DOCK_HEIGHT + 2.5,
		math.sin(angleRad) * 114
	)
	local delta = endPos - startPos

	local startPylon = _makePart({
		name = "ZiplineStart_" .. tostring(idx),
		size = Vector3.new(3, 8, 3),
		cf = CFrame.new(startPos - Vector3.new(0, 2, 0)),
		color = Color3.fromRGB(230, 184, 48),
		material = Enum.Material.Metal,
		parent = arena,
	})
	_addZiplinePylonRig(arena, startPylon, startPylon.CFrame, endPos, "Start", idx)

	local endPylon = _makePart({
		name = "ZiplineEnd_" .. tostring(idx),
		size = Vector3.new(3.5, 5, 3.5),
		cf = CFrame.new(endPos - Vector3.new(0, 1, 0)),
		color = Color3.fromRGB(230, 184, 48),
		material = Enum.Material.Metal,
		parent = arena,
	})
	_addZiplinePylonRig(arena, endPylon, endPylon.CFrame, startPos, "End", idx)

	_makePart({
		name = "ZiplineCable_" .. tostring(idx),
		size = Vector3.new(0.35, 0.35, delta.Magnitude),
		cf = CFrame.lookAt(
			startPos:Lerp(endPos, 0.5) + Vector3.new(0, 2, 0),
			endPos + Vector3.new(0, 2, 0)
		),
		color = Color3.fromRGB(0, 240, 255),
		material = Enum.Material.Neon,
		parent = arena,
		canCollide = false,
	})

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Zipline hochfahren"
	prompt.ObjectText = "Schnell-Flucht zum Rim"
	prompt.MaxActivationDistance = 12
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.Parent = startPylon

	_addSign(
		startPylon,
		"ZIPLINE [E]",
		UDim2.fromOffset(120, 32),
		Vector3.new(0, 5.5, 0),
		Color3.fromRGB(0, 240, 255)
	)

	prompt.Triggered:Connect(function(player: Player)
		if not SecurityAudit.isAlive(player) then
			return
		end
		if not SecurityAudit.isWithinDistance(player, startPylon.Position, 16, "Zipline") then
			return
		end
		_rideZipline(player, startPos + Vector3.new(0, 2, 0), endPos + Vector3.new(0, 2, 0))
	end)
end

local function _buildCanopyBay(
	parent: Instance,
	name: string,
	centerX: number,
	width: number,
	hubTopY: number,
	hubZ: number,
	lightColor: Color3
): ()
	local canopy = Instance.new("Model")
	canopy.Name = name
	canopy.Parent = parent

	local frontZ = hubZ - 1.5
	local backZ = hubZ - 13.5
	local midZ = (frontZ + backZ) * 0.5
	local pillarHeight = 10.6
	local steelDark = Color3.fromRGB(36, 40, 48)
	local steelMid = Color3.fromRGB(56, 62, 72)
	local roofSteel = Color3.fromRGB(68, 74, 84)
	local rustTrim = Color3.fromRGB(168, 88, 42)
	local halfW = width * 0.5 - 0.9

	-- 4 Stahl-Stützen + diagonale Truss-Streben
	for _, ox in ipairs({ -halfW, halfW }) do
		local px = centerX + ox
		for _, pz in ipairs({ frontZ, backZ }) do
			_makePart({
				name = "CanopyPillar",
				size = Vector3.new(0.85, pillarHeight, 0.85),
				cf = CFrame.new(px, hubTopY + pillarHeight * 0.5, pz),
				color = steelDark,
				material = Enum.Material.Metal,
				parent = canopy,
			})
			_makePart({
				name = "PillarFoot",
				size = Vector3.new(1.5, 0.5, 1.5),
				cf = CFrame.new(px, hubTopY + 0.25, pz),
				color = steelMid,
				material = Enum.Material.DiamondPlate,
				parent = canopy,
			})
		end

		-- Seitlicher Dach-Träger (schräg nach hinten abfallend)
		local pFrontTop = Vector3.new(px, hubTopY + pillarHeight + 0.6, frontZ + 0.8)
		local pBackTop = Vector3.new(px, hubTopY + pillarHeight - 1.3, backZ - 0.8)
		local sideSpan = (pBackTop - pFrontTop).Magnitude
		_makePart({
			name = "SideTrussBeam",
			size = Vector3.new(0.65, 0.65, sideSpan),
			cf = CFrame.lookAt(pFrontTop:Lerp(pBackTop, 0.5), pBackTop),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = canopy,
			canCollide = false,
		})

		-- Diagonale Eck-Stützstreben (Truss-Braces)
		local braceStartF = Vector3.new(px, hubTopY + pillarHeight - 2.6, frontZ)
		local braceEndF = Vector3.new(px, hubTopY + pillarHeight + 0.1, frontZ - 2.6)
		_makePart({
			name = "DiagBraceFront",
			size = Vector3.new(0.42, 0.42, (braceEndF - braceStartF).Magnitude),
			cf = CFrame.lookAt(braceStartF:Lerp(braceEndF, 0.5), braceEndF),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = canopy,
			canCollide = false,
		})
		local braceStartB = Vector3.new(px, hubTopY + pillarHeight - 3.6, backZ)
		local braceEndB = Vector3.new(px, hubTopY + pillarHeight - 1.0, backZ + 2.6)
		_makePart({
			name = "DiagBraceBack",
			size = Vector3.new(0.42, 0.42, (braceEndB - braceStartB).Magnitude),
			cf = CFrame.lookAt(braceStartB:Lerp(braceEndB, 0.5), braceEndB),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = canopy,
			canCollide = false,
		})
	end

	-- Querbalken vorn & hinten + schräge Wellblech-Dachplatten (CorrugatedMetal)
	_makePart({
		name = "FrontHeaderBeam",
		size = Vector3.new(width, 0.85, 0.85),
		cf = CFrame.new(centerX, hubTopY + pillarHeight + 0.5, frontZ),
		color = steelDark,
		material = Enum.Material.Metal,
		parent = canopy,
		canCollide = false,
	})
	_makePart({
		name = "FrontRustFascia",
		size = Vector3.new(width + 0.4, 0.48, 0.3),
		cf = CFrame.new(centerX, hubTopY + pillarHeight + 0.95, frontZ + 0.65),
		color = rustTrim,
		material = Enum.Material.CorrodedMetal,
		parent = canopy,
		canCollide = false,
	})
	_makePart({
		name = "BackHeaderBeam",
		size = Vector3.new(width, 0.75, 0.75),
		cf = CFrame.new(centerX, hubTopY + pillarHeight - 1.2, backZ),
		color = steelDark,
		material = Enum.Material.Metal,
		parent = canopy,
		canCollide = false,
	})

	local roofTilt = math.rad(-9)
	local roofCF = CFrame.new(centerX, hubTopY + pillarHeight - 0.1, midZ)
		* CFrame.Angles(roofTilt, 0, 0)
	_makePart({
		name = "CorrugatedRoofDeck",
		size = Vector3.new(width + 1.4, 0.45, 14.8),
		cf = roofCF,
		color = roofSteel,
		material = Enum.Material.CorrodedMetal,
		parent = canopy,
	})
	-- Erhöhte Wellblech-Rippen (Corrugation Ribs) auf der schrägen Dachfläche
	local ribCount = math.floor(width / 2.6)
	for rIdx = 0, ribCount do
		local rx = -width * 0.5 + (rIdx / ribCount) * width
		local roofRib = _makePart({
			name = "RoofCorrugationRib_" .. tostring(rIdx),
			size = Vector3.new(0.42, 0.24, 14.9),
			cf = roofCF * CFrame.new(rx, 0.32, 0),
			color = if rIdx % 2 == 0 then steelMid else steelDark,
			material = Enum.Material.Metal,
			parent = canopy,
			canCollide = false,
		})
		roofRib.CanQuery = false
	end

	-- Warme Bernstein-Lichtleisten (SurfaceLight + PointLight) unter dem Dach
	local stripCount = 2
	for s = 1, stripCount do
		local sx = centerX + (if s == 1 then -width * 0.24 else width * 0.24)
		local fixture = _makePart({
			name = "AmberStripHousing_" .. tostring(s),
			size = Vector3.new(width * 0.36, 0.28, 0.7),
			cf = CFrame.new(sx, hubTopY + pillarHeight - 0.35, midZ + 1.6),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = canopy,
			canCollide = false,
		})
		fixture.CanQuery = false

		local lightBar = _makePart({
			name = "AmberLightStrip_" .. tostring(s),
			size = Vector3.new(width * 0.34, 0.18, 0.48),
			cf = CFrame.new(sx, hubTopY + pillarHeight - 0.52, midZ + 1.6),
			color = lightColor,
			material = Enum.Material.Neon,
			parent = canopy,
			canCollide = false,
		})
		lightBar.CanQuery = false

		local surfLight = Instance.new("SurfaceLight")
		surfLight.Face = Enum.NormalId.Bottom
		surfLight.Color = lightColor
		surfLight.Brightness = 2.0
		surfLight.Range = 22
		surfLight.Angle = 120
		surfLight.Parent = lightBar

		local ptLight = Instance.new("PointLight")
		ptLight.Color = lightColor
		ptLight.Brightness = 1.4
		ptLight.Range = 18
		ptLight.Parent = lightBar
	end
end

local function _buildHubHoloProjector(
	hub: Model,
	station: "Forge" | "Gadgets" | "Fusion",
	emitterPos: Vector3,
	accentColor: Color3,
	hubTopY: number,
	addFloorStand: boolean
): BasePart
	local pad = _makePart({
		name = "HubHoloProjector_" .. station,
		size = Vector3.new(0.42, 2.5, 2.5),
		cf = CFrame.new(emitterPos) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(46, 52, 62),
		material = Enum.Material.Metal,
		parent = hub,
		canCollide = false,
		shape = Enum.PartType.Cylinder,
	})
	pad.CanQuery = false
	pad:SetAttribute("HoloStation", station)

	local visualModel = Instance.new("Model")
	visualModel.Name = "HubHoloProjectorVisual_" .. station
	visualModel.Parent = hub

	if addFloorStand then
		local standHeight = math.max(0.8, (emitterPos.Y - 0.22) - hubTopY)
		local plinth = _makePart({
			name = "HoloStandPlinth",
			size = Vector3.new(0.45, 2.8, 2.8),
			cf = CFrame.new(emitterPos.X, hubTopY + 0.225, emitterPos.Z)
				* CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(36, 40, 48),
			material = Enum.Material.DiamondPlate,
			parent = visualModel,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		plinth.CanQuery = false

		local column = _makePart({
			name = "HoloStandColumn",
			size = Vector3.new(standHeight, 1.15, 1.15),
			cf = CFrame.new(emitterPos.X, hubTopY + standHeight * 0.5, emitterPos.Z)
				* CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(54, 60, 72),
			material = Enum.Material.Metal,
			parent = visualModel,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		column.CanQuery = false
	end

	-- Abgeschrägter Metall-Kragen & leuchtender Emitter-Linsenring
	local collar = _makePart({
		name = "HoloEmitterCollar",
		size = Vector3.new(0.28, 2.9, 2.9),
		cf = CFrame.new(emitterPos + Vector3.new(0, -0.06, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(32, 36, 44),
		material = Enum.Material.DiamondPlate,
		parent = visualModel,
		canCollide = false,
		shape = Enum.PartType.Cylinder,
	})
	collar.CanQuery = false

	local lens = _makePart({
		name = "HoloEmitterLens",
		size = Vector3.new(0.14, 1.75, 1.75),
		cf = CFrame.new(emitterPos + Vector3.new(0, 0.22, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color = accentColor,
		material = Enum.Material.Neon,
		parent = visualModel,
		canCollide = false,
		transparency = 0.12,
		shape = Enum.PartType.Cylinder,
	})
	lens.CanQuery = false

	local beamCone = _makePart({
		name = "HoloEmitterCone",
		size = Vector3.new(1.5, 2.1, 2.1),
		cf = CFrame.new(emitterPos + Vector3.new(0, 1.0, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color = accentColor,
		material = Enum.Material.ForceField,
		parent = visualModel,
		canCollide = false,
		transparency = 0.72,
		shape = Enum.PartType.Cylinder,
	})
	beamCone.CanQuery = false

	local emitterLight = Instance.new("PointLight")
	emitterLight.Name = "HoloEmitterLight"
	emitterLight.Color = accentColor
	emitterLight.Brightness = 1.35
	emitterLight.Range = 11
	emitterLight.Parent = pad

	if
		AssetRegistry.cloneVisual(AssetRegistry.NAMES.HubHoloProjector, CFrame.new(emitterPos), hub)
	then
		pad.Transparency = 1
		_hideModelParts(visualModel)
	end

	return pad
end

local function _buildBlackMarketHub(arena: Folder): ()
	table.clear(_leaderboardLabels)

	local hub = Instance.new("Model")
	hub.Name = "BlackMarketHub"
	hub.Parent = arena

	local hubPos = Vector3.new(0, TitanConfig.HUB_HEIGHT, TitanConfig.HUB_Z)
	local hubTopY = TitanConfig.HUB_HEIGHT + 1.0
	local steelDark = Color3.fromRGB(36, 40, 48)
	local steelMid = Color3.fromRGB(64, 70, 80)
	local brassAccent = Color3.fromRGB(212, 155, 75)
	local amberLight = Color3.fromRGB(255, 188, 86)

	-- Hauptplattform (90 x 2 x 54, deckt PodiumStageDeck + ArenaStatusPylons + TelemetryConsole voll ab)
	_makePart({
		name = "HubFloor",
		size = Vector3.new(90, 2, 54),
		cf = CFrame.new(hubPos + Vector3.new(0, 0, 1)),
		color = Color3.fromRGB(44, 48, 56),
		material = Enum.Material.Slate,
		parent = hub,
	})

	-- Geerdete Stahl-Fundamentpfeiler unter dem HubFloor bis ins Terrain (Y = -10)
	for _, px in ipairs({ -36, 0, 36 }) do
		for _, pz in ipairs({ TitanConfig.HUB_Z - 18, TitanConfig.HUB_Z + 18 }) do
			local pierH = TitanConfig.HUB_HEIGHT - -10
			_makePart({
				name = string.format("HubFoundationPier_%d_%d", px, math.abs(pz)),
				size = Vector3.new(pierH, 4.8, 4.8),
				cf = CFrame.new(px, -10 + pierH * 0.5, pz) * CFrame.Angles(0, 0, math.rad(90)),
				color = Color3.fromRGB(40, 46, 54),
				material = Enum.Material.Metal,
				parent = hub,
				shape = Enum.PartType.Cylinder,
			})
		end
	end

	-- Metallische DiamondPlate-Laufwege (Runways) über das Hub-Deck
	local entryRunway = _makePart({
		name = "HubRunway_Center",
		size = Vector3.new(12, 0.14, 24),
		cf = CFrame.new(0, hubTopY + 0.05, TitanConfig.HUB_Z + 12),
		color = Color3.fromRGB(78, 84, 94),
		material = Enum.Material.DiamondPlate,
		parent = hub,
		canCollide = false,
	})
	entryRunway.CanQuery = false

	local bazaarPromenade = _makePart({
		name = "HubRunway_Promenade",
		size = Vector3.new(66, 0.14, 8),
		cf = CFrame.new(1, hubTopY + 0.05, TitanConfig.HUB_Z + 2),
		color = Color3.fromRGB(78, 84, 94),
		material = Enum.Material.DiamondPlate,
		parent = hub,
		canCollide = false,
	})
	bazaarPromenade.CanQuery = false

	for _, rx in ipairs({ -6.2, 6.2 }) do
		local guideStrip = _makePart({
			name = "RunwayGuideStrip",
			size = Vector3.new(0.28, 0.16, 22),
			cf = CFrame.new(rx, hubTopY + 0.06, TitanConfig.HUB_Z + 13),
			color = Color3.fromRGB(245, 185, 42),
			material = Enum.Material.Neon,
			parent = hub,
			canCollide = false,
			transparency = 0.2,
		})
		guideStrip.CanQuery = false
	end

	-- Podium-Bühnendeck (Top 1 / 2 / 3 bei X = -38, -28, -18, Z = HUB_Z + 12) + Hazard-Warnstreifen
	local podiumZ = TitanConfig.HUB_Z + 12
	_makePart({
		name = "HubPodiumStageDeck",
		size = Vector3.new(31, 2.08, 10.5),
		cf = CFrame.new(-28, TitanConfig.HUB_HEIGHT + 0.04, podiumZ),
		color = Color3.fromRGB(52, 58, 68),
		material = Enum.Material.DiamondPlate,
		parent = hub,
	})
	local trimY = hubTopY + 0.12
	-- Äußerer Hazard-Gelb/Schwarz-Rahmen um die 3 Podium-Zonen
	_buildHazardTrimStrip(
		hub,
		"PodiumTrim_Front",
		Vector3.new(-43, trimY, podiumZ + 4.8),
		Vector3.new(-13, trimY, podiumZ + 4.8),
		18,
		0.75
	)
	_buildHazardTrimStrip(
		hub,
		"PodiumTrim_Back",
		Vector3.new(-43, trimY, podiumZ - 4.8),
		Vector3.new(-13, trimY, podiumZ - 4.8),
		18,
		0.75
	)
	_buildHazardTrimStrip(
		hub,
		"PodiumTrim_Left",
		Vector3.new(-43, trimY, podiumZ - 4.8),
		Vector3.new(-43, trimY, podiumZ + 4.8),
		6,
		0.75
	)
	_buildHazardTrimStrip(
		hub,
		"PodiumTrim_Right",
		Vector3.new(-13, trimY, podiumZ - 4.8),
		Vector3.new(-13, trimY, podiumZ + 4.8),
		6,
		0.75
	)
	-- Einzelne Hazard-Umrandungs-Markierungen vor jedem der 3 Podeste (Top 1 / 2 / 3)
	for rankIdx, px in ipairs({ -38, -28, -18 }) do
		_buildHazardTrimStrip(
			hub,
			"PodiumZone_" .. tostring(rankIdx),
			Vector3.new(px - 3.4, trimY + 0.02, podiumZ + 3.45),
			Vector3.new(px + 3.4, trimY + 0.02, podiumZ + 3.45),
			6,
			0.45
		)
	end

	-- Breite Stahl-Brückenrampe vom Nord-Rim (Y=18, Z=-118) hoch zum Hub (Y=30, Z=-148)
	local bridgeStart = Vector3.new(0, TitanConfig.DOCK_HEIGHT, -118)
	local bridgeEnd = Vector3.new(0, TitanConfig.HUB_HEIGHT, -148)
	local bridgeLen = (bridgeEnd - bridgeStart).Magnitude
	_makePart({
		name = "HubAccessBridge",
		size = Vector3.new(18, 1.5, bridgeLen + 4),
		cf = CFrame.lookAt(bridgeStart:Lerp(bridgeEnd, 0.5), bridgeEnd),
		color = Color3.fromRGB(95, 102, 112),
		material = Enum.Material.DiamondPlate,
		parent = hub,
	})

	-- BazaarGateArch am Bazaar-Hub-Zugang (2 Stahl-Sockelpfeiler, Querträger mit X-Streben, Kabeltrassen, 2 Amber-Leuchten + SurfaceGui)
	do
		local gateCF = CFrame.new(0, hubTopY, -150)
		local gateArchModel = Instance.new("Model")
		gateArchModel.Name = "BazaarGateArch"
		gateArchModel.Parent = hub

		local procGateArch = Instance.new("Model")
		procGateArch.Name = "ProceduralBazaarGateArch"
		procGateArch.Parent = gateArchModel

		local gateAmber = Color3.fromRGB(255, 175, 48)
		local gateCyan = Color3.fromRGB(0, 225, 255)

		-- 2 Stahl-Sockelpfeiler + Kabeltrassen + Amber-Portalleuchten
		for sideIdx, ax in ipairs({ -12.5, 12.5 }) do
			_makePart({
				name = "GatePillarPlinth_" .. tostring(sideIdx),
				size = Vector3.new(3.6, 1.2, 3.8),
				cf = gateCF * CFrame.new(ax, 0.6, 0),
				color = steelDark,
				material = Enum.Material.DiamondPlate,
				parent = procGateArch,
			})
			_makePart({
				name = "GatePillar_" .. tostring(sideIdx),
				size = Vector3.new(2.4, 13.5, 2.6),
				cf = gateCF * CFrame.new(ax, 7.35, 0),
				color = steelMid,
				material = Enum.Material.Metal,
				parent = procGateArch,
			})
			_makePart({
				name = "GatePillarCollar_" .. tostring(sideIdx),
				size = Vector3.new(2.8, 0.6, 3.0),
				cf = gateCF * CFrame.new(ax, 12.2, 0),
				color = brassAccent,
				material = Enum.Material.Metal,
				parent = procGateArch,
				canCollide = false,
			})

			-- Vertikale Kabeltrasse an der Außenseite jedes Pfeilers
			local sideSign = if ax < 0 then -1 else 1
			local tray = _makePart({
				name = "GateCableTray_" .. tostring(sideIdx),
				size = Vector3.new(0.45, 11.4, 0.9),
				cf = gateCF * CFrame.new(ax + sideSign * 1.35, 6.8, 0),
				color = steelDark,
				material = Enum.Material.Metal,
				parent = procGateArch,
				canCollide = false,
			})
			tray.CanQuery = false

			local cableRun = _makePart({
				name = "GateCableLine_" .. tostring(sideIdx),
				size = Vector3.new(0.18, 11.2, 0.24),
				cf = gateCF * CFrame.new(ax + sideSign * 1.52, 6.8, 0.22),
				color = gateCyan,
				material = Enum.Material.Neon,
				parent = procGateArch,
				canCollide = false,
			})
			cableRun.CanQuery = false

			-- Amber-Portalleuchte + PointLight
			local lantern = _makePart({
				name = "GatePortalLantern_" .. tostring(sideIdx),
				size = Vector3.new(0.85, 1.5, 0.85),
				cf = gateCF * CFrame.new(ax - sideSign * 1.35, 9.6, 1.15),
				color = gateAmber,
				material = Enum.Material.Neon,
				parent = procGateArch,
				canCollide = false,
			})
			lantern.CanQuery = false

			local portalLight = Instance.new("PointLight")
			portalLight.Name = "GatePortalPointLight_" .. tostring(sideIdx)
			portalLight.Color = gateAmber
			portalLight.Range = 28
			portalLight.Brightness = 2.4
			portalLight.Parent = lantern
		end

		-- Unterer & oberer Querträger
		_makePart({
			name = "GateCrossBeam_Lower",
			size = Vector3.new(27.5, 1.1, 2.8),
			cf = gateCF * CFrame.new(0, 12.6, 0),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procGateArch,
		})
		_makePart({
			name = "GateCrossBeam_Upper",
			size = Vector3.new(28.0, 1.1, 2.8),
			cf = gateCF * CFrame.new(0, 15.6, 0),
			color = brassAccent,
			material = Enum.Material.Metal,
			parent = procGateArch,
		})

		-- Horizontale Dach-Kabeltrasse
		local topTray = _makePart({
			name = "GateOverheadCableTray",
			size = Vector3.new(26.0, 0.4, 0.8),
			cf = gateCF * CFrame.new(0, 16.35, -0.6),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procGateArch,
			canCollide = false,
		})
		topTray.CanQuery = false

		-- X-Streben zwischen unterem und oberem Querträger
		local braceAngle = math.atan2(2.6, 5.2)
		local braceLen = math.sqrt(2.6 * 2.6 + 5.2 * 5.2)
		for bayIdx, bayX in ipairs({ -8.4, -2.8, 2.8, 8.4 }) do
			for diagIdx, sign in ipairs({ -1, 1 }) do
				local strut = _makePart({
					name = string.format("GateXBrace_%d_%d", bayIdx, diagIdx),
					size = Vector3.new(braceLen, 0.34, 0.34),
					cf = gateCF
						* CFrame.new(bayX, 14.1, 0)
						* CFrame.Angles(0, 0, sign * braceAngle),
					color = steelMid,
					material = Enum.Material.Metal,
					parent = procGateArch,
					canCollide = false,
				})
				strut.CanQuery = false
			end
		end

		-- Beidseitiges SurfaceGui-Schild ("INDUSTRIAL BAZAAR", LightInfluence = 0, PixelsPerStud = 28)
		local signPanel = _makePart({
			name = "GateSignPanel",
			size = Vector3.new(15.5, 2.4, 0.65),
			cf = gateCF * CFrame.new(0, 14.1, 0),
			color = Color3.fromRGB(20, 24, 32),
			material = Enum.Material.SmoothPlastic,
			parent = procGateArch,
			canCollide = false,
		})
		signPanel.CanQuery = false

		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local gateGui = Instance.new("SurfaceGui")
			gateGui.Name = "BazaarGateGui_" .. face.Name
			gateGui.Face = face
			gateGui.LightInfluence = 0
			gateGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gateGui.PixelsPerStud = 28
			gateGui.Parent = signPanel

			local bg = Instance.new("Frame")
			bg.Size = UDim2.fromScale(1, 1)
			bg.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
			bg.BorderSizePixel = 0
			bg.Parent = gateGui

			local stroke = Instance.new("UIStroke")
			stroke.Color = gateAmber
			stroke.Thickness = 4
			stroke.Parent = bg

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(0.94, 0.86)
			lbl.Position = UDim2.fromScale(0.03, 0.07)
			lbl.BackgroundTransparency = 1
			lbl.Text = "INDUSTRIAL BAZAAR"
			lbl.TextColor3 = Color3.fromRGB(255, 210, 95)
			lbl.TextScaled = true
			lbl.Font = Enum.Font.GothamBlack
			lbl.Parent = bg
		end

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.BazaarGateArch, gateCF, gateArchModel) then
			_hideModelParts(procGateArch)
		end
	end

	-- Overhaul 44: HubMasterControlArch am zentralen Bazaar-Durchgang
	do
		local masterArchCF = CFrame.new(0, hubTopY, TitanConfig.HUB_Z + 14)
		local masterArchModel = Instance.new("Model")
		masterArchModel.Name = "HubMasterControlArch"
		masterArchModel.Parent = hub

		local procMasterArch = Instance.new("Model")
		procMasterArch.Name = "ProceduralHubMasterControlArch"
		procMasterArch.Parent = masterArchModel

		for sideIdx, ax in ipairs({ -8.6, 8.6 }) do
			_makePart({
				name = "MasterArchPlinth_" .. tostring(sideIdx),
				size = Vector3.new(2.6, 0.9, 2.8),
				cf = masterArchCF * CFrame.new(ax, 0.45, 0),
				color = steelDark,
				material = Enum.Material.DiamondPlate,
				parent = procMasterArch,
			})
			_makePart({
				name = "MasterArchPillar_" .. tostring(sideIdx),
				size = Vector3.new(1.8, 10.6, 2.0),
				cf = masterArchCF * CFrame.new(ax, 6.2, 0),
				color = steelMid,
				material = Enum.Material.Metal,
				parent = procMasterArch,
			})
			local accentStrip = _makePart({
				name = "MasterArchCyanStrip_" .. tostring(sideIdx),
				size = Vector3.new(0.24, 9.2, 0.24),
				cf = masterArchCF * CFrame.new(ax + (if ax < 0 then 0.95 else -0.95), 5.8, 0),
				color = Color3.fromRGB(0, 230, 255),
				material = Enum.Material.Neon,
				parent = procMasterArch,
				canCollide = false,
			})
			accentStrip.CanQuery = false
		end

		local archHeader = _makePart({
			name = "MasterArchHeaderBeam",
			size = Vector3.new(19.6, 1.4, 2.2),
			cf = masterArchCF * CFrame.new(0, 11.4, 0),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procMasterArch,
		})
		local archCrown = _makePart({
			name = "MasterArchBrassCrown",
			size = Vector3.new(14.5, 0.5, 2.4),
			cf = masterArchCF * CFrame.new(0, 12.25, 0),
			color = brassAccent,
			material = Enum.Material.Metal,
			parent = procMasterArch,
			canCollide = false,
		})
		archCrown.CanQuery = false

		local masterArchLight = Instance.new("PointLight")
		masterArchLight.Name = "HubMasterControlArchLight"
		masterArchLight.Color = Color3.fromRGB(0, 225, 255)
		masterArchLight.Brightness = 1.4
		masterArchLight.Range = 22
		masterArchLight.Parent = archHeader

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.HubMasterControlArch,
				masterArchCF,
				masterArchModel
			)
		then
			_hideModelParts(procMasterArch)
		end
	end

	-- DockRepairGantry am Dock-/Hub-Eingang (Brückenkopf Z = -120)
	do
		local repairGantryCF = CFrame.new(0, TitanConfig.DOCK_HEIGHT, -120)
		local gantryModel = Instance.new("Model")
		gantryModel.Name = "DockRepairGantry"
		gantryModel.Parent = hub

		local procGantry = Instance.new("Model")
		procGantry.Name = "ProceduralDockRepairGantry"
		procGantry.Parent = gantryModel

		for sideIdx, gx in ipairs({ -10.5, 10.5 }) do
			_makePart({
				name = "RepairGantryPlinth_" .. tostring(sideIdx),
				size = Vector3.new(2.8, 1.0, 3.0),
				cf = repairGantryCF * CFrame.new(gx, 0.5, 0),
				color = steelDark,
				material = Enum.Material.DiamondPlate,
				parent = procGantry,
			})
			_makePart({
				name = "RepairGantryColumn_" .. tostring(sideIdx),
				size = Vector3.new(1.5, 10.5, 1.8),
				cf = repairGantryCF * CFrame.new(gx, 6.0, 0),
				color = steelMid,
				material = Enum.Material.Metal,
				parent = procGantry,
			})
			local beacon = _makePart({
				name = "RepairGantryBeacon_" .. tostring(sideIdx),
				size = Vector3.new(0.45, 1.4, 0.45),
				cf = repairGantryCF * CFrame.new(gx * 0.88, 9.6, 0),
				color = Color3.fromRGB(255, 175, 48),
				material = Enum.Material.Neon,
				parent = procGantry,
				canCollide = false,
			})
			beacon.CanQuery = false
		end

		local gantryBeam = _makePart({
			name = "RepairGantryCrossbeam",
			size = Vector3.new(22.6, 1.3, 2.2),
			cf = repairGantryCF * CFrame.new(0, 11.4, 0),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procGantry,
			canCollide = false,
		})
		gantryBeam.CanQuery = false

		local serviceRail = _makePart({
			name = "RepairGantryServiceRail",
			size = Vector3.new(16.0, 0.3, 0.4),
			cf = repairGantryCF * CFrame.new(0, 10.55, 0),
			color = Color3.fromRGB(0, 225, 255),
			material = Enum.Material.Neon,
			parent = procGantry,
			canCollide = false,
		})
		serviceRail.CanQuery = false

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.DockRepairGantry,
				repairGantryCF,
				gantryModel
			)
		then
			_hideModelParts(procGantry)
		end
	end

	-- 2 ArenaStatusPylon_1..2 links & rechts vom Bazaar-Eingang
	table.clear(_arenaStatusPylons)
	for pylonIdx, px in ipairs({ -11.5, 11.5 }) do
		local pylonPos = Vector3.new(px, hubTopY, -146.0)
		local pylonCF = CFrame.lookAt(pylonPos, Vector3.new(0, hubTopY, -132.0))

		local pylonModel = Instance.new("Model")
		pylonModel.Name = "ArenaStatusPylon_" .. tostring(pylonIdx)
		pylonModel.Parent = hub

		local procPylon = Instance.new("Model")
		procPylon.Name = "ProceduralArenaStatusPylon"
		procPylon.Parent = pylonModel

		_makePart({
			name = "PylonBasePlinth",
			size = Vector3.new(2.4, 0.6, 2.4),
			cf = pylonCF * CFrame.new(0, 0.3, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procPylon,
		})
		_makePart({
			name = "PylonColumn",
			size = Vector3.new(1.3, 5.2, 1.3),
			cf = pylonCF * CFrame.new(0, 3.2, 0),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procPylon,
		})

		-- Schräges Display-Gehäuse
		local displayCF = pylonCF * CFrame.new(0, 4.4, -0.75) * CFrame.Angles(math.rad(-22), 0, 0)
		_makePart({
			name = "PylonDisplayHousing",
			size = Vector3.new(2.6, 1.8, 0.45),
			cf = displayCF,
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procPylon,
			canCollide = false,
		})
		_applyCarbonAlloyVariant(procPylon)
		local displayScreen = _makePart({
			name = "PylonDisplayScreen",
			size = Vector3.new(2.3, 1.45, 0.12),
			cf = displayCF * CFrame.new(0, 0, -0.24),
			color = Color3.fromRGB(14, 22, 34),
			material = Enum.Material.SmoothPlastic,
			parent = procPylon,
			canCollide = false,
		})
		displayScreen.CanQuery = false

		local statusGui = Instance.new("SurfaceGui")
		statusGui.Name = "ArenaStatusGui"
		statusGui.Face = Enum.NormalId.Front
		statusGui.LightInfluence = 0
		statusGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		statusGui.PixelsPerStud = 36
		statusGui.Parent = displayScreen

		local sBg = Instance.new("Frame")
		sBg.Size = UDim2.fromScale(1, 1)
		sBg.BackgroundColor3 = Color3.fromRGB(12, 20, 30)
		sBg.BorderSizePixel = 0
		sBg.Parent = statusGui

		local sStroke = Instance.new("UIStroke")
		sStroke.Color = Color3.fromRGB(0, 225, 255)
		sStroke.Thickness = 3
		sStroke.Parent = sBg

		local statusTitleLabel = Instance.new("TextLabel")
		statusTitleLabel.Name = "StatusTitleLabel"
		statusTitleLabel.Size = UDim2.fromScale(0.92, 0.44)
		statusTitleLabel.Position = UDim2.fromScale(0.04, 0.08)
		statusTitleLabel.BackgroundTransparency = 1
		statusTitleLabel.Text = "ARENA STATUS: ONLINE"
		statusTitleLabel.TextColor3 = Color3.fromRGB(0, 235, 255)
		statusTitleLabel.TextScaled = true
		statusTitleLabel.Font = Enum.Font.GothamBold
		statusTitleLabel.Parent = sBg

		local statusDetailLabel = Instance.new("TextLabel")
		statusDetailLabel.Name = "StatusDetailLabel"
		statusDetailLabel.Size = UDim2.fromScale(0.92, 0.38)
		statusDetailLabel.Position = UDim2.fromScale(0.04, 0.54)
		statusDetailLabel.BackgroundTransparency = 1
		statusDetailLabel.Text = "SYSTEMS NOMINAL · STANDBY"
		statusDetailLabel.TextColor3 = Color3.fromRGB(205, 225, 240)
		statusDetailLabel.TextScaled = true
		statusDetailLabel.Font = Enum.Font.GothamMedium
		statusDetailLabel.Parent = sBg

		-- Cyan-Gold-Signalspitze
		_makePart({
			name = "PylonGoldCollar",
			size = Vector3.new(1.55, 0.4, 1.55),
			cf = pylonCF * CFrame.new(0, 6.0, 0),
			color = brassAccent,
			material = Enum.Material.Metal,
			parent = procPylon,
			canCollide = false,
		})
		local spireBeacon = _makePart({
			name = "PylonCyanSpire",
			size = Vector3.new(0.75, 1.15, 0.75),
			cf = pylonCF * CFrame.new(0, 6.75, 0),
			color = Color3.fromRGB(0, 228, 255),
			material = Enum.Material.Neon,
			parent = procPylon,
			canCollide = false,
		})
		spireBeacon.CanQuery = false

		local spireLight = Instance.new("PointLight")
		spireLight.Name = "PylonSpireLight"
		spireLight.Color = Color3.fromRGB(0, 228, 255)
		spireLight.Range = 16
		spireLight.Brightness = 1.6
		spireLight.Parent = spireBeacon

		table.insert(_arenaStatusPylons, {
			statusTitleLabel = statusTitleLabel,
			statusDetailLabel = statusDetailLabel,
			beaconPart = spireBeacon,
			pointLight = spireLight,
		})

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.ArenaStatusPylon, pylonCF, pylonModel) then
			_hideModelParts(procPylon)
		end
	end

	-- Schräges Industrie-Diagnosepult (ArenaTelemetryConsole) am Bazaar-Eingang zwischen ArenaStatusPylon_1..2
	do
		local consolePos = Vector3.new(0, hubTopY, -146.5)
		local consoleCF = CFrame.lookAt(consolePos, Vector3.new(0, hubTopY, -132.0))

		local consoleModel = Instance.new("Model")
		consoleModel.Name = "ArenaTelemetryConsole"
		consoleModel.Parent = hub

		local procConsole = Instance.new("Model")
		procConsole.Name = "ProceduralArenaTelemetryConsole"
		procConsole.Parent = consoleModel

		_makePart({
			name = "ConsoleBasePlinth",
			size = Vector3.new(4.2, 0.45, 2.4),
			cf = consoleCF * CFrame.new(0, 0.225, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procConsole,
		})
		_makePart({
			name = "ConsolePedestal",
			size = Vector3.new(3.4, 2.2, 1.6),
			cf = consoleCF * CFrame.new(0, 1.55, 0.1),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procConsole,
		})

		local deskCF = consoleCF * CFrame.new(0, 2.85, -0.25) * CFrame.Angles(math.rad(-28), 0, 0)
		local consoleDesk = _makePart({
			name = "ConsoleDeskHousing",
			size = Vector3.new(4.4, 2.3, 0.5),
			cf = deskCF,
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procConsole,
		})

		local telemetryPrompt = Instance.new("ProximityPrompt")
		telemetryPrompt.Name = "TelemetryConsolePrompt"
		telemetryPrompt.ActionText = "Telemetrie abfragen"
		telemetryPrompt.ObjectText = "Arena-Telemetrie"
		telemetryPrompt.MaxActivationDistance = 12
		telemetryPrompt.HoldDuration = 0
		telemetryPrompt.RequiresLineOfSight = false
		telemetryPrompt.Parent = consoleDesk
		telemetryPrompt.Triggered:Connect(function(player: Player)
			if not SecurityAudit.isAlive(player) then
				return
			end
			if not _telemetryConsoleLimiter.consume(player) then
				return
			end
			if
				not SecurityAudit.isWithinDistance(
					player,
					consoleDesk.Position,
					16,
					"TelemetryConsole"
				)
			then
				return
			end
			if _telemetryConsoleHandler then
				_telemetryConsoleHandler(player)
			end
		end)
		for _, sideSign in ipairs({ -1, 1 }) do
			local trim = _makePart({
				name = "ConsoleSideTrim_" .. tostring(sideSign),
				size = Vector3.new(0.2, 2.4, 0.56),
				cf = deskCF * CFrame.new(sideSign * 2.25, 0, 0),
				color = brassAccent,
				material = Enum.Material.Metal,
				parent = procConsole,
				canCollide = false,
			})
			trim.CanQuery = false
		end

		local consoleScreen = _makePart({
			name = "ConsoleScreen",
			size = Vector3.new(3.9, 1.9, 0.12),
			cf = deskCF * CFrame.new(0, 0, -0.26),
			color = Color3.fromRGB(10, 18, 28),
			material = Enum.Material.SmoothPlastic,
			parent = consoleModel,
			canCollide = false,
		})
		consoleScreen.CanQuery = false

		local telemetryGui = Instance.new("SurfaceGui")
		telemetryGui.Name = "TelemetryConsoleGui"
		telemetryGui.Face = Enum.NormalId.Front
		telemetryGui.LightInfluence = 0
		telemetryGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		telemetryGui.PixelsPerStud = 64
		telemetryGui.Parent = consoleScreen

		local tBg = Instance.new("Frame")
		tBg.Name = "DashboardRoot"
		tBg.Size = UDim2.fromScale(1, 1)
		tBg.BackgroundColor3 = Color3.fromRGB(9, 15, 24)
		tBg.BorderSizePixel = 0
		tBg.Parent = telemetryGui

		local tStroke = Instance.new("UIStroke")
		tStroke.Color = Color3.fromRGB(0, 225, 255)
		tStroke.Thickness = 3
		tStroke.Parent = tBg

		-- Zone 1: Titan Status & HP Bar
		local zone1 = Instance.new("Frame")
		zone1.Name = "Zone1_TitanStatus"
		zone1.Size = UDim2.fromScale(0.94, 0.42)
		zone1.Position = UDim2.fromScale(0.03, 0.04)
		zone1.BackgroundColor3 = Color3.fromRGB(14, 24, 38)
		zone1.BorderSizePixel = 0
		zone1.Parent = tBg

		local z1Corner = Instance.new("UICorner")
		z1Corner.CornerRadius = UDim.new(0, 6)
		z1Corner.Parent = zone1

		local titanNameLabel = Instance.new("TextLabel")
		titanNameLabel.Name = "TitanName"
		titanNameLabel.Size = UDim2.fromScale(0.64, 0.34)
		titanNameLabel.Position = UDim2.fromScale(0.02, 0.04)
		titanNameLabel.BackgroundTransparency = 1
		titanNameLabel.Text = "KEIN TITAN AKTIV"
		titanNameLabel.TextColor3 = Color3.fromRGB(235, 248, 255)
		titanNameLabel.TextXAlignment = Enum.TextXAlignment.Left
		titanNameLabel.TextScaled = true
		titanNameLabel.Font = Enum.Font.GothamBold
		titanNameLabel.Parent = zone1

		local titanTierLabel = Instance.new("TextLabel")
		titanTierLabel.Name = "TitanTier"
		titanTierLabel.Size = UDim2.fromScale(0.32, 0.34)
		titanTierLabel.Position = UDim2.fromScale(0.66, 0.04)
		titanTierLabel.BackgroundTransparency = 1
		titanTierLabel.Text = "STANDBY"
		titanTierLabel.TextColor3 = Color3.fromRGB(140, 195, 230)
		titanTierLabel.TextXAlignment = Enum.TextXAlignment.Right
		titanTierLabel.TextScaled = true
		titanTierLabel.Font = Enum.Font.GothamBold
		titanTierLabel.Parent = zone1

		local hpTrack = Instance.new("Frame")
		hpTrack.Name = "HpTrack"
		hpTrack.Size = UDim2.fromScale(0.96, 0.28)
		hpTrack.Position = UDim2.fromScale(0.02, 0.40)
		hpTrack.BackgroundColor3 = Color3.fromRGB(20, 32, 48)
		hpTrack.BorderSizePixel = 0
		hpTrack.ClipsDescendants = true
		hpTrack.Parent = zone1

		local hpTrackCorner = Instance.new("UICorner")
		hpTrackCorner.CornerRadius = UDim.new(0, 4)
		hpTrackCorner.Parent = hpTrack

		local hpFill = Instance.new("Frame")
		hpFill.Name = "HpFill"
		hpFill.Size = UDim2.fromScale(0, 1)
		hpFill.BackgroundColor3 = Color3.fromRGB(0, 225, 255)
		hpFill.BorderSizePixel = 0
		hpFill.Parent = hpTrack

		local hpFillCorner = Instance.new("UICorner")
		hpFillCorner.CornerRadius = UDim.new(0, 4)
		hpFillCorner.Parent = hpFill

		local hpTextLabel = Instance.new("TextLabel")
		hpTextLabel.Name = "HpText"
		hpTextLabel.Size = UDim2.fromScale(1, 1)
		hpTextLabel.BackgroundTransparency = 1
		hpTextLabel.Text = "0% HP"
		hpTextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		hpTextLabel.TextStrokeTransparency = 0.35
		hpTextLabel.TextScaled = true
		hpTextLabel.Font = Enum.Font.GothamBold
		hpTextLabel.ZIndex = 2
		hpTextLabel.Parent = hpTrack

		local partsLabel = Instance.new("TextLabel")
		partsLabel.Name = "PartsStatus"
		partsLabel.Size = UDim2.fromScale(0.48, 0.24)
		partsLabel.Position = UDim2.fromScale(0.02, 0.72)
		partsLabel.BackgroundTransparency = 1
		partsLabel.Text = "TEILE: 0/0"
		partsLabel.TextColor3 = Color3.fromRGB(185, 215, 235)
		partsLabel.TextXAlignment = Enum.TextXAlignment.Left
		partsLabel.TextScaled = true
		partsLabel.Font = Enum.Font.GothamMedium
		partsLabel.Parent = zone1

		local coreLabel = Instance.new("TextLabel")
		coreLabel.Name = "CoreStatus"
		coreLabel.Size = UDim2.fromScale(0.48, 0.24)
		coreLabel.Position = UDim2.fromScale(0.50, 0.72)
		coreLabel.BackgroundTransparency = 1
		coreLabel.Text = "KERN: STANDBY"
		coreLabel.TextColor3 = Color3.fromRGB(255, 195, 70)
		coreLabel.TextXAlignment = Enum.TextXAlignment.Right
		coreLabel.TextScaled = true
		coreLabel.Font = Enum.Font.GothamBold
		coreLabel.Parent = zone1

		-- Zone 2: Phase & Resonance Indicator + Active Mutator
		local zone2 = Instance.new("Frame")
		zone2.Name = "Zone2_PhaseResonance"
		zone2.Size = UDim2.fromScale(0.94, 0.22)
		zone2.Position = UDim2.fromScale(0.03, 0.49)
		zone2.BackgroundTransparency = 1
		zone2.Parent = tBg

		local function _makeConsoleBadge(
			name: string,
			size: UDim2,
			pos: UDim2,
			defaultText: string,
			accent: Color3,
			parentInst: Instance
		): (TextLabel, UIStroke)
			local lbl = Instance.new("TextLabel")
			lbl.Name = name
			lbl.Size = size
			lbl.Position = pos
			lbl.BackgroundColor3 = Color3.fromRGB(16, 28, 44)
			lbl.BorderSizePixel = 0
			lbl.Text = defaultText
			lbl.TextColor3 = accent
			lbl.TextScaled = true
			lbl.Font = Enum.Font.GothamBold
			lbl.Parent = parentInst

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 5)
			corner.Parent = lbl

			local stroke = Instance.new("UIStroke")
			stroke.Color = accent
			stroke.Thickness = 2
			stroke.Parent = lbl
			return lbl, stroke
		end

		local phaseBadge, phaseStroke = _makeConsoleBadge(
			"PhaseBadge",
			UDim2.fromScale(0.57, 1),
			UDim2.fromScale(0, 0),
			"NORMAL",
			Color3.fromRGB(70, 225, 175),
			zone2
		)
		local mutatorBadge, mutatorStroke = _makeConsoleBadge(
			"MutatorBadge",
			UDim2.fromScale(0.41, 1),
			UDim2.fromScale(0.59, 0),
			"MUTATOR: STANDARD",
			Color3.fromRGB(130, 175, 210),
			zone2
		)

		-- Zone 3: Readiness Strip (Geysir-Druck, Railgun West/Ost, Co-op Synergy)
		local zone3 = Instance.new("Frame")
		zone3.Name = "Zone3_ReadinessStrip"
		zone3.Size = UDim2.fromScale(0.94, 0.22)
		zone3.Position = UDim2.fromScale(0.03, 0.74)
		zone3.BackgroundTransparency = 1
		zone3.Parent = tBg

		local geyserBadge, geyserStroke = _makeConsoleBadge(
			"GeyserBadge",
			UDim2.fromScale(0.32, 1),
			UDim2.fromScale(0, 0),
			"GEYSIR: RUHE",
			Color3.fromRGB(130, 170, 200),
			zone3
		)
		local railgunBadge, railgunStroke = _makeConsoleBadge(
			"RailgunBadge",
			UDim2.fromScale(0.32, 1),
			UDim2.fromScale(0.34, 0),
			"RG W:OK · O:OK",
			Color3.fromRGB(0, 225, 255),
			zone3
		)
		local coopBadge, coopStroke = _makeConsoleBadge(
			"CoopBadge",
			UDim2.fromScale(0.32, 1),
			UDim2.fromScale(0.68, 0),
			"CO-OP: SOLO",
			Color3.fromRGB(130, 170, 200),
			zone3
		)

		local consoleLight = Instance.new("PointLight")
		consoleLight.Name = "ConsoleScreenLight"
		consoleLight.Color = Color3.fromRGB(0, 225, 255)
		consoleLight.Range = 12
		consoleLight.Brightness = 1.2
		consoleLight.Parent = consoleScreen

		_telemetryConsoleRefs = {
			bgStroke = tStroke,
			consoleLight = consoleLight,
			titanNameLabel = titanNameLabel,
			titanTierLabel = titanTierLabel,
			hpFill = hpFill,
			hpTextLabel = hpTextLabel,
			partsLabel = partsLabel,
			coreLabel = coreLabel,
			phaseBadge = phaseBadge,
			phaseStroke = phaseStroke,
			mutatorBadge = mutatorBadge,
			mutatorStroke = mutatorStroke,
			geyserBadge = geyserBadge,
			geyserStroke = geyserStroke,
			railgunBadge = railgunBadge,
			railgunStroke = railgunStroke,
			coopBadge = coopBadge,
			coopStroke = coopStroke,
		}

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.ArenaTelemetryConsole,
				consoleCF,
				consoleModel
			)
		then
			_hideModelParts(procConsole)
		end

		-- TelemetryHoloProjector als Emitter-Aufsatz über ArenaTelemetryConsole (verdeckt TelemetryConsoleGui nicht)
		local holoProjectorCF = consoleCF * CFrame.new(0, 4.35, 0.55)
		local holoProjectorModel = Instance.new("Model")
		holoProjectorModel.Name = "TelemetryHoloProjector"
		holoProjectorModel.Parent = consoleModel

		local procHolo = Instance.new("Model")
		procHolo.Name = "ProceduralTelemetryHoloProjector"
		procHolo.Parent = holoProjectorModel

		local holoHousing = _makePart({
			name = "HoloProjectorHousing",
			size = Vector3.new(1.5, 0.42, 0.9),
			cf = holoProjectorCF,
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procHolo,
			canCollide = false,
		})
		holoHousing.CanQuery = false

		local holoCollar = _makePart({
			name = "HoloProjectorCollar",
			size = Vector3.new(0.28, 1.1, 1.1),
			cf = holoProjectorCF * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = brassAccent,
			material = Enum.Material.Metal,
			parent = procHolo,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		holoCollar.CanQuery = false

		local holoLens = _makePart({
			name = "HoloProjectorLens",
			size = Vector3.new(0.14, 0.78, 0.78),
			cf = holoProjectorCF * CFrame.new(0, 0.38, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(0, 230, 255),
			material = Enum.Material.Neon,
			parent = procHolo,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		holoLens.CanQuery = false

		local holoCone = _makePart({
			name = "HoloProjectorField",
			size = Vector3.new(1.5, 1.35, 1.35),
			cf = holoProjectorCF * CFrame.new(0, 1.25, -0.08) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(0, 230, 255),
			material = Enum.Material.ForceField,
			parent = procHolo,
			canCollide = false,
			transparency = 0.74,
			shape = Enum.PartType.Cylinder,
		})
		holoCone.CanQuery = false

		local holoLightAnchor = _makePart({
			name = "HoloProjectorLightAnchor",
			size = Vector3.new(0.2, 0.2, 0.2),
			cf = holoProjectorCF * CFrame.new(0, 0.45, 0),
			color = Color3.fromRGB(0, 230, 255),
			material = Enum.Material.SmoothPlastic,
			parent = holoProjectorModel,
			canCollide = false,
			transparency = 1,
		})
		holoLightAnchor.CanQuery = false

		local holoEmitterLight = Instance.new("PointLight")
		holoEmitterLight.Name = "HoloEmitterLight"
		holoEmitterLight.Color = Color3.fromRGB(0, 230, 255)
		holoEmitterLight.Brightness = 1.4
		holoEmitterLight.Range = 12
		holoEmitterLight.Parent = holoLightAnchor

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.TelemetryHoloProjector,
				holoProjectorCF,
				holoProjectorModel,
				{ anchored = true, canCollide = false }
			)
		then
			_hideModelParts(procHolo)
		end
	end

	-- 2 Industrielle PA-Audio-Lautsprechertürme (DockAudioSpeaker_1..2) flankierend am Hub-Eingangstor
	for speakerIdx, sx in ipairs({ -16.2, 16.2 }) do
		local speakerBasePos = Vector3.new(sx, hubTopY, -150)
		local speakerCF = CFrame.lookAt(speakerBasePos, Vector3.new(0, hubTopY, -135))

		local speakerTower = Instance.new("Model")
		speakerTower.Name = "DockAudioSpeaker_" .. tostring(speakerIdx)
		speakerTower.Parent = hub

		local speakerVisual = Instance.new("Model")
		speakerVisual.Name = "DockAudioSpeakerVisual"
		speakerVisual.Parent = speakerTower

		-- Schwerer Sockel + Stahlmast + Messing-Manschetten
		_makePart({
			name = "SpeakerBasePlinth",
			size = Vector3.new(3.2, 0.7, 3.2),
			cf = speakerCF * CFrame.new(0, 0.35, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = speakerVisual,
		})
		_makePart({
			name = "SpeakerMast",
			size = Vector3.new(1.15, 10.6, 1.15),
			cf = speakerCF * CFrame.new(0, 5.6, 0),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = speakerVisual,
		})
		for _, bandY in ipairs({ 3.2, 6.8, 9.6 }) do
			_makePart({
				name = "SpeakerMastBand",
				size = Vector3.new(1.45, 0.35, 1.45),
				cf = speakerCF * CFrame.new(0, bandY, 0),
				color = brassAccent,
				material = Enum.Material.Metal,
				parent = speakerVisual,
				canCollide = false,
			})
		end

		-- Dual-PA-Horn-Lautsprecher-Einheiten oben auf dem Mast
		for hornIdx, hornY in ipairs({ 9.0, 10.9 }) do
			local hornCF = speakerCF
				* CFrame.new(0, hornY, -0.45)
				* CFrame.Angles(math.rad(-10), 0, 0)
			_makePart({
				name = "SpeakerCabinet_" .. tostring(hornIdx),
				size = Vector3.new(2.8, 1.55, 1.8),
				cf = hornCF,
				color = steelDark,
				material = Enum.Material.Metal,
				parent = speakerVisual,
				canCollide = false,
			})
			_makePart({
				name = "SpeakerGrille_" .. tostring(hornIdx),
				size = Vector3.new(2.4, 1.15, 0.2),
				cf = hornCF * CFrame.new(0, 0, -0.92),
				color = Color3.fromRGB(22, 26, 32),
				material = Enum.Material.DiamondPlate,
				parent = speakerVisual,
				canCollide = false,
			})
			_makePart({
				name = "SpeakerLedBar_" .. tostring(hornIdx),
				size = Vector3.new(2.2, 0.14, 0.14),
				cf = hornCF * CFrame.new(0, 0.62, -0.96),
				color = if hornIdx == 1
					then Color3.fromRGB(255, 188, 56)
					else Color3.fromRGB(0, 228, 255),
				material = Enum.Material.Neon,
				parent = speakerVisual,
				canCollide = false,
			})
		end

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.DockAudioSpeakerTower,
				speakerCF,
				speakerTower
			)
		then
			_hideModelParts(speakerVisual)
		end
	end

	-- Industrielle Wellblech-Überdachungen (Canopies) mit diagonalen Stahl-Trusses & warmen Bernstein-Lichtern
	_buildCanopyBay(hub, "BazaarCanopy_West", -16, 33, hubTopY, TitanConfig.HUB_Z, amberLight)
	_buildCanopyBay(hub, "BazaarCanopy_East", 18.5, 33, hubTopY, TitanConfig.HUB_Z, amberLight)

	-- Stand 1: Tool-Schmiede (Schnell-Kauf CutterPower) — Amboss, Glutofen & Werkzeug-Rack
	local smithPos = Vector3.new(-24, hubTopY + 1.75, TitanConfig.HUB_Z - 6)
	local smith = _makePart({
		name = "Booth_ToolSmith",
		size = Vector3.new(10.5, 3.5, 5.4),
		cf = CFrame.new(smithPos),
		color = Color3.fromRGB(44, 48, 56),
		material = Enum.Material.Metal,
		parent = hub,
	})
	local forgeVisual = Instance.new("Model")
	forgeVisual.Name = "ForgeStationVisual"
	forgeVisual.Parent = hub

	-- Werkbank-Platte & Kupfer-Frontblende
	_makePart({
		name = "ForgeCounterTop",
		size = Vector3.new(11.0, 0.45, 5.8),
		cf = CFrame.new(smithPos.X, hubTopY + 3.6, smithPos.Z),
		color = Color3.fromRGB(72, 78, 88),
		material = Enum.Material.DiamondPlate,
		parent = forgeVisual,
	})
	_makePart({
		name = "ForgeRustTrim",
		size = Vector3.new(10.6, 0.55, 0.25),
		cf = CFrame.new(smithPos.X, hubTopY + 3.1, smithPos.Z + 2.8),
		color = Color3.fromRGB(196, 90, 44),
		material = Enum.Material.CorrodedMetal,
		parent = forgeVisual,
		canCollide = false,
	})

	-- Glühender Ember-Ofen mit Eisen-Gitterrost (links auf dem Stand)
	local furnaceX = smithPos.X - 2.8
	_makePart({
		name = "FurnaceBody",
		size = Vector3.new(3.8, 3.2, 3.8),
		cf = CFrame.new(furnaceX, hubTopY + 5.3, smithPos.Z - 0.5),
		color = Color3.fromRGB(34, 38, 44),
		material = Enum.Material.Metal,
		parent = forgeVisual,
	})
	local emberBed = _makePart({
		name = "FurnaceEmbers",
		size = Vector3.new(2.7, 1.35, 1.8),
		cf = CFrame.new(furnaceX, hubTopY + 4.85, smithPos.Z + 0.65),
		color = Color3.fromRGB(255, 108, 24),
		material = Enum.Material.Neon,
		parent = forgeVisual,
		canCollide = false,
	})
	local emberLight = Instance.new("PointLight")
	emberLight.Color = Color3.fromRGB(255, 120, 35)
	emberLight.Brightness = 2.1
	emberLight.Range = 16
	emberLight.Parent = emberBed
	for barIdx = -2, 2 do
		_makePart({
			name = "FurnaceGrateBar_" .. tostring(barIdx),
			size = Vector3.new(0.18, 1.5, 0.22),
			cf = CFrame.new(furnaceX + barIdx * 0.52, hubTopY + 4.85, smithPos.Z + 1.55),
			color = Color3.fromRGB(26, 28, 34),
			material = Enum.Material.Metal,
			parent = forgeVisual,
			canCollide = false,
		})
	end
	_makePart({
		name = "FurnaceFlue",
		size = Vector3.new(1.5, 3.6, 1.5),
		cf = CFrame.new(furnaceX, hubTopY + 8.4, smithPos.Z - 0.5),
		color = steelMid,
		material = Enum.Material.Metal,
		parent = forgeVisual,
		canCollide = false,
	})

	-- Mehrteiliger Metall-Amboss (rechts auf dem Stand)
	local anvilX = smithPos.X + 2.6
	_makePart({
		name = "AnvilBase",
		size = Vector3.new(2.4, 0.6, 1.8),
		cf = CFrame.new(anvilX, hubTopY + 4.1, smithPos.Z + 0.4),
		color = steelDark,
		material = Enum.Material.Metal,
		parent = forgeVisual,
		canCollide = false,
	})
	_makePart({
		name = "AnvilWaist",
		size = Vector3.new(1.5, 0.85, 1.2),
		cf = CFrame.new(anvilX, hubTopY + 4.75, smithPos.Z + 0.4),
		color = Color3.fromRGB(54, 60, 70),
		material = Enum.Material.Metal,
		parent = forgeVisual,
		canCollide = false,
	})
	_makePart({
		name = "AnvilFace",
		size = Vector3.new(2.8, 0.72, 1.5),
		cf = CFrame.new(anvilX, hubTopY + 5.45, smithPos.Z + 0.4),
		color = Color3.fromRGB(108, 116, 128),
		material = Enum.Material.Metal,
		parent = forgeVisual,
		canCollide = false,
	})
	local anvilHorn = Instance.new("WedgePart")
	anvilHorn.Name = "AnvilHorn"
	anvilHorn.Size = Vector3.new(1.1, 0.65, 1.35)
	anvilHorn.CFrame = CFrame.new(anvilX - 1.95, hubTopY + 5.48, smithPos.Z + 0.4)
		* CFrame.Angles(0, math.rad(-90), 0)
	anvilHorn.Anchored = true
	anvilHorn.CanCollide = false
	anvilHorn.Material = Enum.Material.Metal
	anvilHorn.Color = Color3.fromRGB(108, 116, 128)
	anvilHorn.Parent = forgeVisual

	-- Hängendes Werkzeug-Rack über dem Schmiede-Tresen
	for _, rx in ipairs({ -4.6, 4.6 }) do
		_makePart({
			name = "ToolRackPost",
			size = Vector3.new(0.32, 4.2, 0.32),
			cf = CFrame.new(smithPos.X + rx, hubTopY + 5.8, smithPos.Z - 2.3),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = forgeVisual,
			canCollide = false,
		})
	end
	_makePart({
		name = "ToolRackBar",
		size = Vector3.new(9.6, 0.3, 0.35),
		cf = CFrame.new(smithPos.X, hubTopY + 7.7, smithPos.Z - 2.3),
		color = brassAccent,
		material = Enum.Material.Metal,
		parent = forgeVisual,
		canCollide = false,
	})
	for toolIdx = 1, 4 do
		local tx = smithPos.X - 3.0 + (toolIdx - 1) * 2.0
		_makePart({
			name = "RackToolHandle_" .. tostring(toolIdx),
			size = Vector3.new(0.24, 1.5, 0.24),
			cf = CFrame.new(tx, hubTopY + 6.85, smithPos.Z - 2.15),
			color = Color3.fromRGB(165, 95, 48),
			material = Enum.Material.Metal,
			parent = forgeVisual,
			canCollide = false,
		})
		_makePart({
			name = "RackToolHead_" .. tostring(toolIdx),
			size = Vector3.new(0.75, 0.38, 0.34),
			cf = CFrame.new(tx, hubTopY + 6.1, smithPos.Z - 2.15),
			color = if toolIdx % 2 == 0
				then Color3.fromRGB(255, 165, 65)
				else Color3.fromRGB(130, 140, 152),
			material = if toolIdx % 2 == 0 then Enum.Material.Neon else Enum.Material.Metal,
			parent = forgeVisual,
			canCollide = false,
		})
	end

	if
		AssetRegistry.cloneVisual(
			AssetRegistry.NAMES.HubForgeStation,
			CFrame.new(smithPos.X, hubTopY, smithPos.Z),
			hub
		)
	then
		smith.Transparency = 1
		smith.CanCollide = false
		_hideModelParts(forgeVisual)
	end

	_buildHubHoloProjector(
		hub,
		"Forge",
		Vector3.new(smithPos.X, hubTopY + 4.02, smithPos.Z + 1.8),
		Color3.fromRGB(255, 162, 52),
		hubTopY,
		false
	)

	_addSign(
		smith,
		"TOOL-SCHMIEDE\n(Cutter-Upgrade)",
		UDim2.fromOffset(170, 46),
		Vector3.new(0, 6.2, 0),
		Color3.fromRGB(255, 180, 95)
	)
	local smithPrompt = Instance.new("ProximityPrompt")
	smithPrompt.ActionText = "Säge verbessern"
	smithPrompt.ObjectText = "Tool-Schmiede"
	smithPrompt.MaxActivationDistance = 12
	smithPrompt.HoldDuration = 0
	smithPrompt.Parent = smith
	smithPrompt.Triggered:Connect(function(player: Player)
		if not SecurityAudit.isAlive(player) then
			return
		end
		if not _hubBoothLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isWithinDistance(player, smith.Position, 16, "ToolSmith") then
			return
		end
		local lvl = PlayerDataService.getUpgradeLevel(player, "CutterPower")
		local cost = Upgrades.getNextCost("CutterPower", lvl)
		if not cost then
			PlayerDataService.sendToast(
				player,
				"Cutter bereits auf Max-Level!",
				Color3.fromRGB(255, 210, 90)
			)
			return
		end
		if not PlayerDataService.spendCash(player, cost) then
			PlayerDataService.sendToast(
				player,
				string.format("Du brauchst $%d. Verkauf mehr Schrott!", cost),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end
		PlayerDataService.setUpgradeLevel(player, "CutterPower", lvl + 1)
		ToolVisualService.refreshTool(player)
		AnalyticsService.logEconomySink(player, cost, "HubUpgrade", "CutterPower")
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("Schmiede: Cutter auf Lv.%d!", lvl + 1),
			Color3.fromRGB(110, 255, 145)
		)
	end)

	-- Stand 2: Gadget-Händler (Carry-Upgrade) — Taktische Dunkelstahl-Werkbank, gekippte Cyan-Monitore & Kisten
	local gadgetPos = Vector3.new(-8, hubTopY + 1.7, TitanConfig.HUB_Z - 6)
	local gadget = _makePart({
		name = "Booth_Gadgets",
		size = Vector3.new(10.4, 3.4, 5.2),
		cf = CFrame.new(gadgetPos),
		color = Color3.fromRGB(34, 40, 50),
		material = Enum.Material.Metal,
		parent = hub,
	})
	local gadgetVisual = Instance.new("Model")
	gadgetVisual.Name = "GadgetWorkbenchVisual"
	gadgetVisual.Parent = hub

	-- Werkbank-Arbeitsplatte & Cyan-Akzentleiste
	_makePart({
		name = "BenchTop",
		size = Vector3.new(10.8, 0.42, 5.6),
		cf = CFrame.new(gadgetPos.X, hubTopY + 3.55, gadgetPos.Z),
		color = Color3.fromRGB(58, 66, 78),
		material = Enum.Material.DiamondPlate,
		parent = gadgetVisual,
	})
	_makePart({
		name = "BenchCyanTrim",
		size = Vector3.new(10.2, 0.2, 0.18),
		cf = CFrame.new(gadgetPos.X, hubTopY + 3.1, gadgetPos.Z + 2.68),
		color = Color3.fromRGB(0, 225, 255),
		material = Enum.Material.Neon,
		parent = gadgetVisual,
		canCollide = false,
	})

	-- 3 gekippte, leuchtende Cyan-Taktikmonitore auf Haltearmen
	local monitorSpecs: { { ox: number, yaw: number, w: number, h: number } } = {
		{ ox = -2.8, yaw = math.rad(16), w = 2.4, h = 1.6 },
		{ ox = 0.0, yaw = 0, w = 2.8, h = 1.85 },
		{ ox = 2.8, yaw = math.rad(-16), w = 2.4, h = 1.6 },
	}
	for mIdx, spec in ipairs(monitorSpecs) do
		local mPos = Vector3.new(gadgetPos.X + spec.ox, hubTopY + 5.15, gadgetPos.Z - 1.35)
		local mCF = CFrame.new(mPos) * CFrame.Angles(math.rad(12), spec.yaw, 0)
		_makePart({
			name = "MonitorArm_" .. tostring(mIdx),
			size = Vector3.new(0.28, 1.5, 0.28),
			cf = CFrame.new(mPos.X, hubTopY + 4.35, mPos.Z - 0.15),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = gadgetVisual,
			canCollide = false,
		})
		_makePart({
			name = "MonitorBezel_" .. tostring(mIdx),
			size = Vector3.new(spec.w, spec.h, 0.26),
			cf = mCF,
			color = Color3.fromRGB(24, 28, 36),
			material = Enum.Material.Metal,
			parent = gadgetVisual,
			canCollide = false,
		})
		local screen = _makePart({
			name = "MonitorScreen_" .. tostring(mIdx),
			size = Vector3.new(spec.w - 0.28, spec.h - 0.28, 0.08),
			cf = mCF * CFrame.new(0, 0, 0.14),
			color = Color3.fromRGB(38, 220, 255),
			material = Enum.Material.Neon,
			parent = gadgetVisual,
			canCollide = false,
			transparency = 0.08,
		})
		if mIdx == 2 then
			local screenLight = Instance.new("PointLight")
			screenLight.Color = Color3.fromRGB(65, 225, 255)
			screenLight.Brightness = 1.3
			screenLight.Range = 13
			screenLight.Parent = screen
		end
	end

	-- Gestapelte Salvage-Kisten neben und auf der Werkbank
	local crateSpecs: { { pos: Vector3, size: Vector3, color: Color3, yaw: number } } = {
		{
			pos = Vector3.new(gadgetPos.X - 6.3, hubTopY + 1.1, gadgetPos.Z - 0.6),
			size = Vector3.new(2.2, 2.2, 2.2),
			color = Color3.fromRGB(68, 82, 72),
			yaw = math.rad(10),
		},
		{
			pos = Vector3.new(gadgetPos.X - 6.2, hubTopY + 3.05, gadgetPos.Z - 0.8),
			size = Vector3.new(1.75, 1.7, 1.75),
			color = Color3.fromRGB(82, 90, 102),
			yaw = math.rad(-14),
		},
		{
			pos = Vector3.new(gadgetPos.X + 6.2, hubTopY + 1.0, gadgetPos.Z + 0.4),
			size = Vector3.new(2.1, 2.0, 2.1),
			color = Color3.fromRGB(76, 86, 98),
			yaw = math.rad(-8),
		},
		{
			pos = Vector3.new(gadgetPos.X + 3.5, hubTopY + 4.35, gadgetPos.Z + 1.0),
			size = Vector3.new(1.6, 1.2, 1.3),
			color = Color3.fromRGB(184, 132, 46),
			yaw = math.rad(18),
		},
	}
	for cIdx, cSpec in ipairs(crateSpecs) do
		local cCF = CFrame.new(cSpec.pos) * CFrame.Angles(0, cSpec.yaw, 0)
		_makePart({
			name = "SalvageCrate_" .. tostring(cIdx),
			size = cSpec.size,
			cf = cCF,
			color = cSpec.color,
			material = Enum.Material.Metal,
			parent = gadgetVisual,
		})
		_makePart({
			name = "CrateStrap_" .. tostring(cIdx),
			size = Vector3.new(cSpec.size.X + 0.08, 0.22, cSpec.size.Z + 0.08),
			cf = cCF,
			color = Color3.fromRGB(220, 168, 44),
			material = Enum.Material.Metal,
			parent = gadgetVisual,
			canCollide = false,
		})
	end

	_buildHubHoloProjector(
		hub,
		"Gadgets",
		Vector3.new(gadgetPos.X, hubTopY + 3.96, gadgetPos.Z + 1.8),
		Color3.fromRGB(45, 230, 255),
		hubTopY,
		false
	)

	_addSign(
		gadget,
		"GADGET-HÄNDLER\n(Carry-Upgrade)",
		UDim2.fromOffset(170, 46),
		Vector3.new(0, 6.2, 0),
		Color3.fromRGB(95, 235, 255)
	)
	local gadgetPrompt = Instance.new("ProximityPrompt")
	gadgetPrompt.ActionText = "Tasche vergrößern"
	gadgetPrompt.ObjectText = "Gadget-Händler"
	gadgetPrompt.MaxActivationDistance = 12
	gadgetPrompt.HoldDuration = 0
	gadgetPrompt.Parent = gadget
	gadgetPrompt.Triggered:Connect(function(player: Player)
		if not SecurityAudit.isAlive(player) then
			return
		end
		if not _hubBoothLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isWithinDistance(player, gadget.Position, 16, "GadgetDealer") then
			return
		end
		local lvl = PlayerDataService.getUpgradeLevel(player, "CarryCapacity")
		local cost = Upgrades.getNextCost("CarryCapacity", lvl)
		if not cost then
			PlayerDataService.sendToast(
				player,
				"Carry bereits auf Max-Level!",
				Color3.fromRGB(255, 210, 90)
			)
			return
		end
		if not PlayerDataService.spendCash(player, cost) then
			PlayerDataService.sendToast(
				player,
				string.format("Du brauchst $%d. Verkauf mehr Schrott!", cost),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end
		PlayerDataService.setUpgradeLevel(player, "CarryCapacity", lvl + 1)
		CarryService.recalculateWalkSpeed(player)
		AnalyticsService.logEconomySink(player, cost, "HubUpgrade", "CarryCapacity")
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("Händler: Carry auf Lv.%d!", lvl + 1),
			Color3.fromRGB(110, 255, 145)
		)
	end)

	-- Stand 3: Kern-Fusions-Reaktor — Multi-Ring-Containment-Gehäuse + ForceField-Röhre + innerer Plasma-Kern
	local reactorBasePos = Vector3.new(10, hubTopY, TitanConfig.HUB_Z - 6)
	local reactor = _makePart({
		name = "Booth_FusionReactor",
		size = Vector3.new(6.8, 7.6, 6.8),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 3.8, 0)),
		color = Color3.fromRGB(48, 54, 66),
		material = Enum.Material.Metal,
		parent = hub,
		canCollide = false,
		transparency = 1,
	})
	local reactorVisual = Instance.new("Model")
	reactorVisual.Name = "FusionReactorVisual"
	reactorVisual.Parent = hub

	-- Unterer & oberer zylindrischer/oktagonaler Stahl-Kragen
	_makePart({
		name = "ReactorBottomPlinth",
		size = Vector3.new(1.3, 8.2, 8.2),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 0.65, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = steelDark,
		material = Enum.Material.Metal,
		parent = reactorVisual,
		shape = Enum.PartType.Cylinder,
	})
	_makePart({
		name = "ReactorBottomCollar",
		size = Vector3.new(0.75, 6.8, 6.8),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 1.55, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = steelMid,
		material = Enum.Material.DiamondPlate,
		parent = reactorVisual,
		shape = Enum.PartType.Cylinder,
	})
	_makePart({
		name = "ReactorBottomRingAccent",
		size = Vector3.new(0.24, 7.2, 7.2),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 1.98, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(0, 225, 255),
		material = Enum.Material.Neon,
		parent = reactorVisual,
		canCollide = false,
		shape = Enum.PartType.Cylinder,
	})

	_makePart({
		name = "ReactorTopCollar",
		size = Vector3.new(1.1, 7.2, 7.2),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 7.45, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = steelDark,
		material = Enum.Material.Metal,
		parent = reactorVisual,
		shape = Enum.PartType.Cylinder,
	})
	_makePart({
		name = "ReactorTopCap",
		size = Vector3.new(0.65, 5.2, 5.2),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 8.25, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = brassAccent,
		material = Enum.Material.Metal,
		parent = reactorVisual,
		shape = Enum.PartType.Cylinder,
	})
	_makePart({
		name = "ReactorTopRingAccent",
		size = Vector3.new(0.24, 7.35, 7.35),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 6.85, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(165, 110, 255),
		material = Enum.Material.Neon,
		parent = reactorVisual,
		canCollide = false,
		shape = Enum.PartType.Cylinder,
	})

	-- 4 dunkle vertikale Stahl-Streben rund um die Kammer + Mittelring
	for sIdx = 1, 4 do
		local ang = ((sIdx - 0.5) / 4) * math.pi * 2
		local strutPos = reactorBasePos
			+ Vector3.new(math.cos(ang) * 3.25, 4.5, math.sin(ang) * 3.25)
		local strutCF =
			CFrame.lookAt(strutPos, Vector3.new(reactorBasePos.X, strutPos.Y, reactorBasePos.Z))
		_makePart({
			name = "ReactorStrut_" .. tostring(sIdx),
			size = Vector3.new(0.75, 5.8, 0.95),
			cf = strutCF,
			color = Color3.fromRGB(32, 36, 44),
			material = Enum.Material.Metal,
			parent = reactorVisual,
		})
	end
	_makePart({
		name = "ReactorMidBand",
		size = Vector3.new(0.45, 7.1, 7.1),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 4.5, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = steelMid,
		material = Enum.Material.Metal,
		parent = reactorVisual,
		canCollide = false,
		transparency = 0.25,
		shape = Enum.PartType.Cylinder,
	})

	-- Transluzente Cyan-Violett ForceField-Containment-Röhre
	_makePart({
		name = "ReactorContainmentTube",
		size = Vector3.new(5.1, 5.2, 5.2),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 4.5, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(115, 165, 255),
		material = Enum.Material.ForceField,
		parent = reactorVisual,
		canCollide = false,
		transparency = 0.24,
		shape = Enum.PartType.Cylinder,
	})

	-- Leuchtender innerer Plasma-Kern (Sphere) + Stabilisierungs-Ring
	local plasmaCore = _makePart({
		name = "ReactorPlasmaCore",
		size = Vector3.new(2.7, 2.7, 2.7),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 4.5, 0)),
		color = Color3.fromRGB(155, 95, 255),
		material = Enum.Material.Neon,
		parent = reactorVisual,
		canCollide = false,
		shape = Enum.PartType.Ball,
	})
	_makePart({
		name = "ReactorCoreHalo",
		size = Vector3.new(0.28, 3.8, 3.8),
		cf = CFrame.new(reactorBasePos + Vector3.new(0, 4.5, 0))
			* CFrame.Angles(math.rad(28), 0, math.rad(68)),
		color = Color3.fromRGB(45, 235, 255),
		material = Enum.Material.Neon,
		parent = reactorVisual,
		canCollide = false,
		transparency = 0.2,
		shape = Enum.PartType.Cylinder,
	})
	local coreLight = Instance.new("PointLight")
	coreLight.Color = Color3.fromRGB(130, 155, 255)
	coreLight.Brightness = 2.2
	coreLight.Range = 20
	coreLight.Parent = plasmaCore

	if
		AssetRegistry.cloneVisual(
			AssetRegistry.NAMES.HubFusionReactor,
			CFrame.new(reactorBasePos),
			hub
		)
	then
		_hideModelParts(reactorVisual)
	end

	_buildHubHoloProjector(
		hub,
		"Fusion",
		Vector3.new(reactorBasePos.X, hubTopY + 3.6, reactorBasePos.Z + 5.0),
		Color3.fromRGB(175, 115, 255),
		hubTopY,
		true
	)

	_addSign(
		reactor,
		"KERN-FUSIONS-REAKTOR\n(Kern aufwerten: $400)",
		UDim2.fromOffset(200, 48),
		Vector3.new(0, 5.8, 0),
		Color3.fromRGB(175, 210, 255)
	)
	local reactorPrompt = Instance.new("ProximityPrompt")
	reactorPrompt.ActionText = "Kern überladen ($400)"
	reactorPrompt.ObjectText = "Fusions-Reaktor"
	reactorPrompt.MaxActivationDistance = 12
	reactorPrompt.HoldDuration = 0.5
	reactorPrompt.Parent = reactor
	reactorPrompt.Triggered:Connect(function(player: Player)
		if not SecurityAudit.isAlive(player) then
			return
		end
		if not _hubBoothLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isWithinDistance(player, reactor.Position, 16, "FusionReactor") then
			return
		end
		local session = PlayerDataService.get(player)
		if not session then
			return
		end
		local targetCore: PlayerDataService.CarriedItem? = nil
		for _, item in ipairs(session.carriedItems) do
			-- jeder Kern darf nur einmal verschmolzen werden
			if
				item.isCore
				and not (item :: any).fused
				and not string.find(item.name, "[FUSION]", 1, true)
			then
				targetCore = item
				break
			end
		end
		if not targetCore then
			PlayerDataService.sendToast(
				player,
				"Bringe einen Titan-Kern zum Reaktor!",
				Color3.fromRGB(255, 195, 85)
			)
			return
		end
		if not PlayerDataService.spendCash(player, 400) then
			PlayerDataService.sendToast(
				player,
				"Du brauchst $400. Verkauf mehr Schrott!",
				Color3.fromRGB(255, 95, 95)
			)
			return
		end
		targetCore.passiveCashPerSec = math.ceil(targetCore.passiveCashPerSec * 1.5)
		targetCore.value = math.ceil(targetCore.value * 1.5)
		targetCore.mutationColor = Color3.fromRGB(195, 50, 255);
		(targetCore :: any).fused = true
		if not string.find(targetCore.name, "FUSION") then
			targetCore.name = "[FUSION] " .. targetCore.name
		end
		AnalyticsService.logEconomySink(player, 400, "CoreFusion", targetCore.id)
		CarryService.updateCarryVisuals(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("KERN FUSIONIERT! Jetzt +$%d/s!", targetCore.passiveCashPerSec),
			Color3.fromRGB(215, 100, 255)
		)
	end)

	-- Stand 4: Live Top-Sammler Leaderboard-Tafel (doppelseitig beleuchtet im gebürsteten Metall-Bezel mit Gold-Akzent)
	local boardCenter = Vector3.new(26, hubTopY + 5.2, TitanConfig.HUB_Z - 6)
	local boardW = 15.2
	local boardH = 8.4
	local bezelMetal = Color3.fromRGB(88, 96, 110)

	-- Standfüße bis Hub-Boden
	for _, lx in ipairs({ -5.8, 5.8 }) do
		_makePart({
			name = "LeaderboardLeg",
			size = Vector3.new(1.1, 2.0, 1.6),
			cf = CFrame.new(boardCenter.X + lx, hubTopY + 0.9, boardCenter.Z),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = hub,
		})
	end

	-- Versenkte Display-Kernplatte
	local board = _makePart({
		name = "Booth_Leaderboard",
		size = Vector3.new(boardW, boardH, 0.9),
		cf = CFrame.new(boardCenter),
		color = Color3.fromRGB(24, 30, 42),
		material = Enum.Material.SmoothPlastic,
		parent = hub,
	})

	-- Gebürsteter Metall-Bezel-Rahmen (überstehend für echten versenkten Look)
	_makePart({
		name = "LeaderboardBezel_Top",
		size = Vector3.new(boardW + 1.4, 0.75, 1.55),
		cf = CFrame.new(boardCenter + Vector3.new(0, boardH * 0.5 + 0.35, 0)),
		color = bezelMetal,
		material = Enum.Material.Metal,
		parent = hub,
	})
	_makePart({
		name = "LeaderboardBezel_Bottom",
		size = Vector3.new(boardW + 1.4, 0.75, 1.55),
		cf = CFrame.new(boardCenter + Vector3.new(0, -boardH * 0.5 - 0.35, 0)),
		color = bezelMetal,
		material = Enum.Material.Metal,
		parent = hub,
	})
	for _, bx in ipairs({ -(boardW * 0.5 + 0.35), boardW * 0.5 + 0.35 }) do
		_makePart({
			name = "LeaderboardBezel_Side",
			size = Vector3.new(0.7, boardH + 0.2, 1.55),
			cf = CFrame.new(boardCenter + Vector3.new(bx, 0, 0)),
			color = bezelMetal,
			material = Enum.Material.Metal,
			parent = hub,
		})
	end
	-- Gold-Akzent-Krone oben
	_makePart({
		name = "LeaderboardGoldTrim",
		size = Vector3.new(boardW + 1.6, 0.42, 1.72),
		cf = CFrame.new(boardCenter + Vector3.new(0, boardH * 0.5 + 0.88, 0)),
		color = Color3.fromRGB(245, 198, 58),
		material = Enum.Material.Metal,
		parent = hub,
		canCollide = false,
	})
	_makePart({
		name = "LeaderboardGoldGlow",
		size = Vector3.new(boardW + 0.6, 0.16, 1.78),
		cf = CFrame.new(boardCenter + Vector3.new(0, boardH * 0.5 + 0.62, 0)),
		color = Color3.fromRGB(255, 214, 82),
		material = Enum.Material.Neon,
		parent = hub,
		canCollide = false,
	})

	-- Beleuchtetes SurfaceGui auf Front UND Back (LightInfluence = 0, niemals schwarz aus irgendeinem Winkel!)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sgui = Instance.new("SurfaceGui")
		sgui.Name = "LeaderboardGui_" .. face.Name
		sgui.Face = face
		sgui.LightInfluence = 0
		sgui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sgui.PixelsPerStud = 34
		sgui.Parent = board

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
		bg.BorderSizePixel = 0
		bg.Parent = sgui

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(245, 198, 58)
		stroke.Thickness = 4
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = bg

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 14)
		pad.PaddingBottom = UDim.new(0, 14)
		pad.PaddingLeft = UDim.new(0, 18)
		pad.PaddingRight = UDim.new(0, 18)
		pad.Parent = bg

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(255, 222, 108)
		lbl.Text = "TOP SAMMLER\nLade..."
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.TextYAlignment = Enum.TextYAlignment.Top
		lbl.Parent = bg

		table.insert(_leaderboardLabels, lbl)
	end

	-- Overhaul 39: BazaarHoloLeaderboard (am Leaderboard-Standort mit AssetRegistry + prozeduralem Fallback)
	do
		local holoBoardPos = Vector3.new(26, hubTopY, TitanConfig.HUB_Z - 3.0)
		local holoBoardCF =
			CFrame.lookAt(holoBoardPos, Vector3.new(26, hubTopY, TitanConfig.HUB_Z + 18))

		local holoBoardModel = Instance.new("Model")
		holoBoardModel.Name = "BazaarHoloLeaderboard"
		holoBoardModel.Parent = hub

		local procHoloBoard = Instance.new("Model")
		procHoloBoard.Name = "ProceduralBazaarHoloLeaderboard"
		procHoloBoard.Parent = holoBoardModel

		_makePart({
			name = "HoloBoardBase",
			size = Vector3.new(4.2, 0.5, 2.2),
			cf = holoBoardCF * CFrame.new(0, 0.25, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procHoloBoard,
		})
		_makePart({
			name = "HoloBoardEmitter",
			size = Vector3.new(3.0, 0.25, 1.2),
			cf = holoBoardCF * CFrame.new(0, 0.62, 0),
			color = Color3.fromRGB(0, 225, 255),
			material = Enum.Material.Neon,
			parent = procHoloBoard,
			canCollide = false,
		})
		_makePart({
			name = "HoloBoardFrame",
			size = Vector3.new(3.8, 2.6, 0.22),
			cf = holoBoardCF * CFrame.new(0, 2.35, 0),
			color = brassAccent,
			material = Enum.Material.Metal,
			parent = procHoloBoard,
			canCollide = false,
		})
		local holoPane = _makePart({
			name = "HoloBoardProjection",
			size = Vector3.new(3.4, 2.2, 0.12),
			cf = holoBoardCF * CFrame.new(0, 2.35, 0),
			color = Color3.fromRGB(65, 225, 255),
			material = Enum.Material.Neon,
			parent = procHoloBoard,
			canCollide = false,
			transparency = 0.35,
		})
		holoPane.CanQuery = false

		local holoBoardLight = Instance.new("PointLight")
		holoBoardLight.Name = "BazaarHoloLeaderboardLight"
		holoBoardLight.Color = Color3.fromRGB(0, 225, 255)
		holoBoardLight.Brightness = 1.2
		holoBoardLight.Range = 16
		holoBoardLight.Parent = holoPane

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.BazaarHoloLeaderboard,
				holoBoardCF,
				holoBoardModel
			)
		then
			_hideModelParts(procHoloBoard)
		end
	end

	-- Overhaul 39: TitanDebrisCrusher (am Bazaar-Rand mit AssetRegistry + prozeduralem Fallback)
	do
		local crusherPos = Vector3.new(33.5, hubTopY, TitanConfig.HUB_Z + 12)
		local crusherCF = CFrame.lookAt(crusherPos, Vector3.new(0, hubTopY, TitanConfig.HUB_Z + 12))

		local crusherModel = Instance.new("Model")
		crusherModel.Name = "TitanDebrisCrusher"
		crusherModel.Parent = hub

		local procCrusher = Instance.new("Model")
		procCrusher.Name = "ProceduralTitanDebrisCrusher"
		procCrusher.Parent = crusherModel

		_makePart({
			name = "CrusherPlinth",
			size = Vector3.new(5.6, 1.0, 4.8),
			cf = crusherCF * CFrame.new(0, 0.5, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procCrusher,
		})
		_makePart({
			name = "CrusherHopper",
			size = Vector3.new(4.8, 2.8, 4.0),
			cf = crusherCF * CFrame.new(0, 2.4, 0),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procCrusher,
		})
		for _, rx in ipairs({ -1.1, 1.1 }) do
			_makePart({
				name = "CrusherRoller",
				size = Vector3.new(1.2, 1.2, 3.2),
				cf = crusherCF * CFrame.new(rx, 3.4, 0) * CFrame.Angles(math.rad(90), 0, 0),
				color = brassAccent,
				material = Enum.Material.Metal,
				parent = procCrusher,
				shape = Enum.PartType.Cylinder,
			})
		end
		local crusherBeacon = _makePart({
			name = "CrusherStatusStrip",
			size = Vector3.new(4.9, 0.25, 0.3),
			cf = crusherCF * CFrame.new(0, 3.85, -2.05),
			color = Color3.fromRGB(255, 175, 45),
			material = Enum.Material.Neon,
			parent = procCrusher,
			canCollide = false,
		})
		crusherBeacon.CanQuery = false

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.TitanDebrisCrusher,
				crusherCF,
				crusherModel
			)
		then
			_hideModelParts(procCrusher)
		end
	end

	-- Overhaul 40: ScrapTitanMonumentStatue (80-Asset-Meilenstein-Wahrzeichen auf Sockel im Zentrum des Bazaar Hub)
	do
		local monumentPos = Vector3.new(0, hubTopY, TitanConfig.HUB_Z + 2)
		local monumentCF =
			CFrame.lookAt(monumentPos, Vector3.new(0, hubTopY, TitanConfig.HUB_Z + 28))

		local monumentModel = Instance.new("Model")
		monumentModel.Name = "ScrapTitanMonumentStatue"
		monumentModel.Parent = hub

		local pedestal = _makePart({
			name = "MonumentPedestalBase",
			size = Vector3.new(6.8, 1.2, 6.8),
			cf = monumentCF * CFrame.new(0, 0.6, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = monumentModel,
		})
		_makePart({
			name = "MonumentPedestalUpper",
			size = Vector3.new(5.2, 0.8, 5.2),
			cf = monumentCF * CFrame.new(0, 1.6, 0),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = monumentModel,
		})
		local trimRing = _makePart({
			name = "MonumentBrassTrim",
			size = Vector3.new(5.4, 0.22, 5.4),
			cf = monumentCF * CFrame.new(0, 2.02, 0),
			color = brassAccent,
			material = Enum.Material.Metal,
			parent = monumentModel,
			canCollide = false,
		})
		trimRing.CanQuery = false

		local monumentLight = Instance.new("PointLight")
		monumentLight.Name = "MonumentGoldLight"
		monumentLight.Color = Color3.fromRGB(255, 205, 95)
		monumentLight.Brightness = 1.45
		monumentLight.Range = 22
		monumentLight.Parent = pedestal

		local statueCF = monumentCF * CFrame.new(0, 2.0, 0)
		local procStatue = Instance.new("Model")
		procStatue.Name = "ProceduralScrapTitanMonumentStatue"
		procStatue.Parent = monumentModel

		_makePart({
			name = "StatueLegs",
			size = Vector3.new(2.8, 2.6, 2.0),
			cf = statueCF * CFrame.new(0, 1.3, 0),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procStatue,
		})
		_makePart({
			name = "StatueTorso",
			size = Vector3.new(3.6, 3.2, 2.4),
			cf = statueCF * CFrame.new(0, 4.1, 0),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procStatue,
		})
		_makePart({
			name = "StatueShoulderCannons",
			size = Vector3.new(4.8, 1.1, 1.6),
			cf = statueCF * CFrame.new(0, 5.3, 0),
			color = brassAccent,
			material = Enum.Material.Metal,
			parent = procStatue,
		})
		local coreEmblem = _makePart({
			name = "StatueCoreEmblem",
			size = Vector3.new(1.1, 1.1, 0.3),
			cf = statueCF * CFrame.new(0, 4.2, -1.25),
			color = Color3.fromRGB(0, 235, 255),
			material = Enum.Material.Neon,
			parent = procStatue,
			canCollide = false,
		})
		coreEmblem.CanQuery = false

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.ScrapTitanMonumentStatue,
				statueCF,
				monumentModel
			)
		then
			_hideModelParts(procStatue)
		end

		local monumentPrompt = Instance.new("ProximityPrompt")
		monumentPrompt.Name = "MonumentPrestigePrompt"
		monumentPrompt.ActionText = "Monument inspirieren"
		monumentPrompt.ObjectText = "ScrapTitan Monument"
		monumentPrompt.MaxActivationDistance = 12
		monumentPrompt.RequiresLineOfSight = false
		monumentPrompt.Parent = pedestal
		monumentPrompt.Triggered:Connect(function(player: Player)
			if not _monumentPrestigeLimiter.consume(player) then
				return
			end
			if not SecurityAudit.isAlive(player) then
				return
			end
			if
				not SecurityAudit.isWithinDistance(
					player,
					pedestal.Position,
					16,
					"MonumentPrestige"
				)
			then
				return
			end
			if _monumentPrestigeHandler then
				_monumentPrestigeHandler(player)
			end
		end)

		-- Overhaul 42: BazaarPrestigePedestal_1..2 flankierend neben ScrapTitanMonumentStatue
		local pedestalOffsets = { -7.0, 7.0 }
		for pedIdx, offsetX in ipairs(pedestalOffsets) do
			local pedCF = monumentCF * CFrame.new(offsetX, 0, 0)
			local pedModel = Instance.new("Model")
			pedModel.Name = "BazaarPrestigePedestal_" .. tostring(pedIdx)
			pedModel.Parent = hub

			local procPed = Instance.new("Model")
			procPed.Name = "ProceduralBazaarPrestigePedestal_" .. tostring(pedIdx)
			procPed.Parent = pedModel

			_makePart({
				name = "PrestigePedestalPlinth",
				size = Vector3.new(3.4, 0.5, 3.4),
				cf = pedCF * CFrame.new(0, 0.25, 0),
				color = steelDark,
				material = Enum.Material.DiamondPlate,
				parent = procPed,
			})
			_makePart({
				name = "PrestigePedestalColumn",
				size = Vector3.new(2.2, 2.2, 2.2),
				cf = pedCF * CFrame.new(0, 1.6, 0),
				color = steelMid,
				material = Enum.Material.Metal,
				parent = procPed,
			})
			local brassCollar = _makePart({
				name = "PrestigePedestalBrassCollar",
				size = Vector3.new(2.5, 0.24, 2.5),
				cf = pedCF * CFrame.new(0, 2.75, 0),
				color = brassAccent,
				material = Enum.Material.Metal,
				parent = procPed,
				canCollide = false,
			})
			brassCollar.CanQuery = false

			if
				AssetRegistry.cloneVisual(
					AssetRegistry.NAMES.BazaarPrestigePedestal,
					pedCF,
					pedModel
				)
			then
				_hideModelParts(procPed)
			end

			-- Eigener Screen-Part direkt unter dem Root-Model (außerhalb _hideModelParts)
			local pedScreen = _makePart({
				name = "MonumentPrestigeScreen_" .. tostring(pedIdx),
				size = Vector3.new(2.6, 1.5, 0.14),
				cf = pedCF * CFrame.new(0, 3.65, -0.35) * CFrame.Angles(math.rad(-12), 0, 0),
				color = Color3.fromRGB(14, 18, 26),
				material = Enum.Material.SmoothPlastic,
				parent = pedModel,
				canCollide = false,
			})
			pedScreen.CanQuery = false

			local pedLight = Instance.new("PointLight")
			pedLight.Name = "MonumentPrestigeLight"
			pedLight.Color = Color3.fromRGB(235, 175, 65)
			pedLight.Brightness = 1.35
			pedLight.Range = 12
			pedLight.Parent = pedScreen

			local prestigeGui = Instance.new("SurfaceGui")
			prestigeGui.Name = "MonumentPrestigeGui"
			prestigeGui.Face = Enum.NormalId.Front
			prestigeGui.LightInfluence = 0
			prestigeGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			prestigeGui.PixelsPerStud = 64
			prestigeGui.Parent = pedScreen

			local prestigeFrame = Instance.new("Frame")
			prestigeFrame.Name = "PrestigeRoot"
			prestigeFrame.Size = UDim2.fromScale(1, 1)
			prestigeFrame.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
			prestigeFrame.BorderSizePixel = 0
			prestigeFrame.Parent = prestigeGui

			local prestigeStroke = Instance.new("UIStroke")
			prestigeStroke.Color = Color3.fromRGB(215, 165, 55)
			prestigeStroke.Thickness = 3
			prestigeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			prestigeStroke.Parent = prestigeFrame

			local headerLbl = Instance.new("TextLabel")
			headerLbl.Name = "HeaderLabel"
			headerLbl.Size = UDim2.fromScale(0.92, 0.26)
			headerLbl.Position = UDim2.fromScale(0.04, 0.06)
			headerLbl.BackgroundTransparency = 1
			headerLbl.Font = Enum.Font.GothamBlack
			headerLbl.TextScaled = true
			headerLbl.TextColor3 = Color3.fromRGB(255, 210, 75)
			headerLbl.Text = "★ MONUMENT PRESTIGE ★"
			headerLbl.Parent = prestigeFrame

			local killLbl = Instance.new("TextLabel")
			killLbl.Name = "KillCounterLabel"
			killLbl.Size = UDim2.fromScale(0.92, 0.3)
			killLbl.Position = UDim2.fromScale(0.04, 0.34)
			killLbl.BackgroundTransparency = 1
			killLbl.Font = Enum.Font.GothamBold
			killLbl.TextScaled = true
			killLbl.TextColor3 = Color3.fromRGB(240, 246, 255)
			killLbl.Text = "TITAN-KILLS: 0  (0/3)"
			killLbl.Parent = prestigeFrame

			local statusLbl = Instance.new("TextLabel")
			statusLbl.Name = "StatusLabel"
			statusLbl.Size = UDim2.fromScale(0.92, 0.28)
			statusLbl.Position = UDim2.fromScale(0.04, 0.66)
			statusLbl.BackgroundTransparency = 1
			statusLbl.Font = Enum.Font.GothamBold
			statusLbl.TextScaled = true
			statusLbl.TextWrapped = true
			statusLbl.TextColor3 = Color3.fromRGB(190, 225, 255)
			statusLbl.Text = "3 KILLS = +15% CASH & +10% SALVAGE-SPEED"
			statusLbl.Parent = prestigeFrame

			table.insert(_monumentPrestigeDisplays, {
				killLabel = killLbl,
				statusLabel = statusLbl,
				stroke = prestigeStroke,
				light = pedLight,
			})
		end

		-- Overhaul 43: BazaarNeonSignBanner_1..2 im Bazaar Hub
		local bannerOffsets = { -11.5, 11.5 }
		for bannerIdx, offsetX in ipairs(bannerOffsets) do
			local bannerCF = monumentCF * CFrame.new(offsetX, 0, 2.5)
			local bannerModel = Instance.new("Model")
			bannerModel.Name = "BazaarNeonSignBanner_" .. tostring(bannerIdx)
			bannerModel.Parent = hub

			local procBanner = Instance.new("Model")
			procBanner.Name = "ProceduralBazaarNeonSignBanner_" .. tostring(bannerIdx)
			procBanner.Parent = bannerModel

			for _, postX in ipairs({ -2.2, 2.2 }) do
				_makePart({
					name = "NeonBannerPost",
					size = Vector3.new(0.45, 7.2, 0.45),
					cf = bannerCF * CFrame.new(postX, 3.6, 0),
					color = steelDark,
					material = Enum.Material.Metal,
					parent = procBanner,
				})
			end
			_makePart({
				name = "NeonBannerFrame",
				size = Vector3.new(5.2, 2.5, 0.35),
				cf = bannerCF * CFrame.new(0, 5.8, 0),
				color = Color3.fromRGB(18, 24, 34),
				material = Enum.Material.SmoothPlastic,
				parent = procBanner,
			})
			local neonTrim = _makePart({
				name = "NeonBannerTrim",
				size = Vector3.new(5.4, 2.7, 0.18),
				cf = bannerCF * CFrame.new(0, 5.8, 0.02),
				color = if bannerIdx == 1
					then Color3.fromRGB(0, 235, 255)
					else Color3.fromRGB(255, 175, 45),
				material = Enum.Material.Neon,
				parent = procBanner,
				canCollide = false,
			})
			neonTrim.CanQuery = false

			if
				AssetRegistry.cloneVisual(
					AssetRegistry.NAMES.BazaarNeonSignBanner,
					bannerCF,
					bannerModel
				)
			then
				_hideModelParts(procBanner)
			end

			local bannerScreen = _makePart({
				name = "BazaarNeonBannerScreen_" .. tostring(bannerIdx),
				size = Vector3.new(4.8, 2.1, 0.12),
				cf = bannerCF * CFrame.new(0, 5.8, -0.22),
				color = Color3.fromRGB(10, 14, 22),
				material = Enum.Material.SmoothPlastic,
				parent = bannerModel,
				canCollide = false,
			})
			bannerScreen.CanQuery = false

			local bannerLight = Instance.new("PointLight")
			bannerLight.Name = "BazaarNeonBannerLight"
			bannerLight.Color = if bannerIdx == 1
				then Color3.fromRGB(0, 235, 255)
				else Color3.fromRGB(255, 175, 45)
			bannerLight.Brightness = 1.4
			bannerLight.Range = 16
			bannerLight.Parent = bannerScreen

			local bannerGui = Instance.new("SurfaceGui")
			bannerGui.Name = "BazaarNeonBannerGui"
			bannerGui.Face = Enum.NormalId.Front
			bannerGui.LightInfluence = 0
			bannerGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			bannerGui.PixelsPerStud = 50
			bannerGui.Parent = bannerScreen

			local bannerFrame = Instance.new("Frame")
			bannerFrame.Size = UDim2.fromScale(1, 1)
			bannerFrame.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
			bannerFrame.BorderSizePixel = 0
			bannerFrame.Parent = bannerGui

			local bannerLbl = Instance.new("TextLabel")
			bannerLbl.Size = UDim2.fromScale(0.94, 0.86)
			bannerLbl.Position = UDim2.fromScale(0.03, 0.07)
			bannerLbl.BackgroundTransparency = 1
			bannerLbl.Font = Enum.Font.GothamBlack
			bannerLbl.TextScaled = true
			bannerLbl.TextColor3 = if bannerIdx == 1
				then Color3.fromRGB(95, 240, 255)
				else Color3.fromRGB(255, 205, 80)
			bannerLbl.Text = if bannerIdx == 1 then "⚡ BAZAAR HUB" else "★ SCRAP & UPGRADES"
			bannerLbl.Parent = bannerFrame
		end

		-- Overhaul 44: 90. Hero-Asset ScrapTitanApexTrophyCore auf dem zentralen Prestige-Sockel
		do
			local trophyBaseCF = monumentCF * CFrame.new(0, 0, 5.4)
			local trophyModel = Instance.new("Model")
			trophyModel.Name = "ScrapTitanApexTrophyCore"
			trophyModel.Parent = hub

			local trophyPlinth = _makePart({
				name = "ApexTrophyPlinthBase",
				size = Vector3.new(3.8, 0.85, 3.8),
				cf = trophyBaseCF * CFrame.new(0, 0.425, 0),
				color = steelDark,
				material = Enum.Material.DiamondPlate,
				parent = trophyModel,
			})
			_makePart({
				name = "ApexTrophyPlinthCollar",
				size = Vector3.new(3.1, 0.45, 3.1),
				cf = trophyBaseCF * CFrame.new(0, 1.075, 0),
				color = brassAccent,
				material = Enum.Material.Metal,
				parent = trophyModel,
			})

			local trophyGoldLight = Instance.new("PointLight")
			trophyGoldLight.Name = "ApexTrophyGoldLight"
			trophyGoldLight.Color = Color3.fromRGB(255, 205, 85)
			trophyGoldLight.Brightness = 1.25
			trophyGoldLight.Range = 16
			trophyGoldLight.Parent = trophyPlinth

			local trophyCoreCF = trophyBaseCF * CFrame.new(0, 1.3, 0)
			local procTrophy = Instance.new("Model")
			procTrophy.Name = "ProceduralScrapTitanApexTrophyCore"
			procTrophy.Parent = trophyModel

			_makePart({
				name = "ApexTrophyCageBase",
				size = Vector3.new(2.2, 0.35, 2.2),
				cf = trophyCoreCF * CFrame.new(0, 0.175, 0),
				color = steelMid,
				material = Enum.Material.Metal,
				parent = procTrophy,
			})
			local coreCrystal = _makePart({
				name = "ApexTrophyEnergyCore",
				size = Vector3.new(1.3, 1.6, 1.3),
				cf = trophyCoreCF * CFrame.new(0, 1.55, 0) * CFrame.Angles(0, math.rad(45), 0),
				color = Color3.fromRGB(0, 235, 255),
				material = Enum.Material.Neon,
				parent = procTrophy,
				canCollide = false,
			})
			coreCrystal.CanQuery = false
			local goldRing = _makePart({
				name = "ApexTrophyGoldCageRing",
				size = Vector3.new(2.4, 0.24, 2.4),
				cf = trophyCoreCF * CFrame.new(0, 1.55, 0),
				color = Color3.fromRGB(255, 205, 78),
				material = Enum.Material.Neon,
				parent = procTrophy,
				canCollide = false,
			})
			goldRing.CanQuery = false
			for finIdx = 1, 4 do
				local finAngle = ((finIdx - 1) / 4) * math.pi * 2
				local finCF = trophyCoreCF
					* CFrame.Angles(0, finAngle, 0)
					* CFrame.new(0, 1.5, 1.15)
				_makePart({
					name = "ApexTrophyStabilizerFin_" .. tostring(finIdx),
					size = Vector3.new(0.28, 2.1, 0.55),
					cf = finCF,
					color = brassAccent,
					material = Enum.Material.Metal,
					parent = procTrophy,
					canCollide = false,
				})
			end

			local trophyCyanAnchor = _makePart({
				name = "ApexTrophyCyanLightAnchor",
				size = Vector3.new(0.3, 0.3, 0.3),
				cf = trophyCoreCF * CFrame.new(0, 1.6, 0),
				color = Color3.fromRGB(0, 235, 255),
				material = Enum.Material.SmoothPlastic,
				parent = trophyModel,
				canCollide = false,
				transparency = 1,
			})
			trophyCyanAnchor.CanQuery = false
			local trophyCyanLight = Instance.new("PointLight")
			trophyCyanLight.Name = "ApexTrophyCyanLight"
			trophyCyanLight.Color = Color3.fromRGB(0, 235, 255)
			trophyCyanLight.Brightness = 1.35
			trophyCyanLight.Range = 14
			trophyCyanLight.Parent = trophyCyanAnchor

			local clonedTrophy = AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.ScrapTitanApexTrophyCore,
				trophyCoreCF,
				trophyModel
			)
			if clonedTrophy then
				clonedTrophy.Name = "Mesh_ScrapTitanApexTrophyCore"
				_hideModelParts(procTrophy)
			end
		end

		-- Overhaul 49: 100. Hero-Asset ScrapTitanCenturyCore am Bazaar/Arena-Overlook (ohne Kollision mit ApexTrophyCore)
		do
			local centuryBasePos = Vector3.new(18.0, hubTopY, TitanConfig.HUB_Z + 18.0)
			local centuryBaseCF =
				CFrame.lookAt(centuryBasePos, Vector3.new(18.0, hubTopY, TitanConfig.HUB_Z + 32.0))
			local centuryModel = Instance.new("Model")
			centuryModel.Name = "ScrapTitanCenturyCore"
			centuryModel.Parent = hub

			local centuryPlinth = _makePart({
				name = "CenturyCorePlinthBase",
				size = Vector3.new(4.2, 0.9, 4.2),
				cf = centuryBaseCF * CFrame.new(0, 0.45, 0),
				color = steelDark,
				material = Enum.Material.DiamondPlate,
				parent = centuryModel,
			})
			_makePart({
				name = "CenturyCorePlinthCollar",
				size = Vector3.new(3.4, 0.45, 3.4),
				cf = centuryBaseCF * CFrame.new(0, 1.125, 0),
				color = brassAccent,
				material = Enum.Material.Metal,
				parent = centuryModel,
			})

			local centuryGoldLight = Instance.new("PointLight")
			centuryGoldLight.Name = "CenturyCoreGoldLight"
			centuryGoldLight.Color = Color3.fromRGB(255, 205, 85)
			centuryGoldLight.Brightness = 1.4
			centuryGoldLight.Range = 18
			centuryGoldLight.Parent = centuryPlinth

			local centuryCoreCF = centuryBaseCF * CFrame.new(0, 1.35, 0)
			local procCore = Instance.new("Model")
			procCore.Name = "ProceduralScrapTitanCenturyCore"
			procCore.Parent = centuryModel

			_makePart({
				name = "CenturyObeliskBase",
				size = Vector3.new(2.4, 0.4, 2.4),
				cf = centuryCoreCF * CFrame.new(0, 0.2, 0),
				color = steelMid,
				material = Enum.Material.Metal,
				parent = procCore,
			})
			_makePart({
				name = "CenturyObeliskShaft",
				size = Vector3.new(1.2, 4.2, 1.2),
				cf = centuryCoreCF * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, math.rad(45), 0),
				color = Color3.fromRGB(0, 235, 255),
				material = Enum.Material.Neon,
				parent = procCore,
				canCollide = false,
			})
			for ringIdx = 1, 2 do
				local ringY = 1.6 + (ringIdx - 1) * 1.5
				local ringPart = _makePart({
					name = "CenturyContainmentRing_" .. tostring(ringIdx),
					size = Vector3.new(2.8 - (ringIdx - 1) * 0.4, 0.26, 2.8 - (ringIdx - 1) * 0.4),
					cf = centuryCoreCF * CFrame.new(0, ringY, 0),
					color = Color3.fromRGB(255, 205, 78),
					material = Enum.Material.Neon,
					parent = procCore,
					canCollide = false,
				})
				ringPart.CanQuery = false
			end
			for finIdx = 1, 4 do
				local finAngle = ((finIdx - 1) / 4) * math.pi * 2
				local finCF = centuryCoreCF
					* CFrame.Angles(0, finAngle, 0)
					* CFrame.new(0, 2.2, 1.25)
				_makePart({
					name = "CenturyCoolingFin_" .. tostring(finIdx),
					size = Vector3.new(0.28, 3.2, 0.58),
					cf = finCF,
					color = brassAccent,
					material = Enum.Material.Metal,
					parent = procCore,
					canCollide = false,
				})
			end

			local centuryCyanAnchor = _makePart({
				name = "CenturyCoreCyanLightAnchor",
				size = Vector3.new(0.3, 0.3, 0.3),
				cf = centuryCoreCF * CFrame.new(0, 2.6, 0),
				color = Color3.fromRGB(0, 235, 255),
				material = Enum.Material.SmoothPlastic,
				parent = centuryModel,
				canCollide = false,
				transparency = 1,
			})
			centuryCyanAnchor.CanQuery = false
			local centuryCyanLight = Instance.new("PointLight")
			centuryCyanLight.Name = "CenturyCoreCyanLight"
			centuryCyanLight.Color = Color3.fromRGB(0, 235, 255)
			centuryCyanLight.Brightness = 1.45
			centuryCyanLight.Range = 16
			centuryCyanLight.Parent = centuryCyanAnchor

			if
				AssetRegistry.cloneVisual(
					AssetRegistry.NAMES.ScrapTitanCenturyCore,
					centuryCoreCF,
					centuryModel
				)
			then
				_hideModelParts(procCore)
			end

			-- Root Screen part directly under ScrapTitanCenturyCore (outside _hideModelParts)
			local centuryScreen = _makePart({
				name = "Screen",
				size = Vector3.new(3.4, 1.4, 0.14),
				cf = centuryBaseCF
					* CFrame.new(0, 1.05, -2.25)
					* CFrame.Angles(math.rad(-14), 0, 0),
				color = Color3.fromRGB(14, 18, 26),
				material = Enum.Material.SmoothPlastic,
				parent = centuryModel,
				canCollide = false,
			})
			centuryScreen.CanQuery = false

			local centuryGui = Instance.new("SurfaceGui")
			centuryGui.Name = "CenturyCoreGui"
			centuryGui.Face = Enum.NormalId.Front
			centuryGui.LightInfluence = 0
			centuryGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			centuryGui.PixelsPerStud = 64
			centuryGui.Parent = centuryScreen

			local centuryFrame = Instance.new("Frame")
			centuryFrame.Name = "CenturyCoreRoot"
			centuryFrame.Size = UDim2.fromScale(1, 1)
			centuryFrame.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
			centuryFrame.BorderSizePixel = 0
			centuryFrame.Parent = centuryGui

			local centuryStroke = Instance.new("UIStroke")
			centuryStroke.Color = Color3.fromRGB(255, 205, 78)
			centuryStroke.Thickness = 3
			centuryStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			centuryStroke.Parent = centuryFrame

			local milestoneLbl = Instance.new("TextLabel")
			milestoneLbl.Name = "MilestoneLabel"
			milestoneLbl.Size = UDim2.fromScale(0.92, 0.42)
			milestoneLbl.Position = UDim2.fromScale(0.04, 0.08)
			milestoneLbl.BackgroundTransparency = 1
			milestoneLbl.Font = Enum.Font.GothamBlack
			milestoneLbl.TextScaled = true
			milestoneLbl.TextColor3 = Color3.fromRGB(255, 210, 75)
			milestoneLbl.Text = "★ 100 PBR ASSETS"
			milestoneLbl.Parent = centuryFrame

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Name = "TitleLabel"
			titleLbl.Size = UDim2.fromScale(0.92, 0.38)
			titleLbl.Position = UDim2.fromScale(0.04, 0.54)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextScaled = true
			titleLbl.TextColor3 = Color3.fromRGB(0, 235, 255)
			titleLbl.Text = "SCRAP TITAN CENTURY CORE"
			titleLbl.Parent = centuryFrame
		end
	end

	-- Stand 5: Interaktives Weekly Contract Board Terminal (direkt neben Booth_Leaderboard)
	local terminalBasePos = Vector3.new(32.0, hubTopY, TitanConfig.HUB_Z - 0.5)
	local terminalCF = CFrame.new(terminalBasePos) * CFrame.Angles(0, math.rad(-24), 0)

	local terminalVisual = Instance.new("Model")
	terminalVisual.Name = "HubContractTerminalVisual"
	terminalVisual.Parent = hub

	-- Dunkelstahl-Sockel & Pedestal-Säule mit Cyan-Gold-Akzenten
	_makePart({
		name = "ContractTerminalPlinth",
		size = Vector3.new(4.4, 0.55, 3.2),
		cf = terminalCF * CFrame.new(0, 0.275, 0),
		color = steelDark,
		material = Enum.Material.DiamondPlate,
		parent = terminalVisual,
	})
	_makePart({
		name = "ContractTerminalPedestal",
		size = Vector3.new(2.4, 3.4, 1.8),
		cf = terminalCF * CFrame.new(0, 2.1, 0),
		color = Color3.fromRGB(30, 34, 42),
		material = Enum.Material.Metal,
		parent = terminalVisual,
	})
	_makePart({
		name = "ContractTerminalAccentStrip",
		size = Vector3.new(1.8, 2.5, 0.14),
		cf = terminalCF * CFrame.new(0, 2.1, 0.92),
		color = Color3.fromRGB(0, 228, 255),
		material = Enum.Material.Neon,
		parent = terminalVisual,
		canCollide = false,
	})
	_makePart({
		name = "ContractTerminalGoldCollar",
		size = Vector3.new(2.8, 0.28, 2.1),
		cf = terminalCF * CFrame.new(0, 3.65, 0),
		color = Color3.fromRGB(245, 198, 58),
		material = Enum.Material.Metal,
		parent = terminalVisual,
		canCollide = false,
	})

	-- Angewinkelter Cyan-Gold-Terminal-Rahmen & doppelseitiger Screen
	local screenCF = terminalCF * CFrame.new(0, 5.05, 0) * CFrame.Angles(math.rad(-14), 0, 0)
	_makePart({
		name = "ContractTerminalBezel",
		size = Vector3.new(5.1, 3.6, 0.65),
		cf = screenCF,
		color = steelMid,
		material = Enum.Material.Metal,
		parent = terminalVisual,
	})
	_makePart({
		name = "ContractTerminalCrown",
		size = Vector3.new(5.3, 0.28, 0.78),
		cf = screenCF * CFrame.new(0, 1.92, 0),
		color = Color3.fromRGB(245, 198, 58),
		material = Enum.Material.Metal,
		parent = terminalVisual,
		canCollide = false,
	})

	local terminalScreen = _makePart({
		name = "HubContractTerminal",
		size = Vector3.new(4.5, 3.0, 0.72),
		cf = screenCF,
		color = Color3.fromRGB(16, 24, 38),
		material = Enum.Material.SmoothPlastic,
		parent = hub,
	})

	local terminalLight = Instance.new("PointLight")
	terminalLight.Name = "ContractTerminalLight"
	terminalLight.Color = Color3.fromRGB(55, 220, 255)
	terminalLight.Brightness = 1.4
	terminalLight.Range = 13
	terminalLight.Parent = terminalScreen

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local tGui = Instance.new("SurfaceGui")
		tGui.Name = "ContractTerminalGui_" .. face.Name
		tGui.Face = face
		tGui.LightInfluence = 0
		tGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		tGui.PixelsPerStud = 42
		tGui.Parent = terminalScreen

		local tBg = Instance.new("Frame")
		tBg.Size = UDim2.fromScale(1, 1)
		tBg.BackgroundColor3 = Color3.fromRGB(14, 22, 34)
		tBg.BorderSizePixel = 0
		tBg.Parent = tGui

		local tStroke = Instance.new("UIStroke")
		tStroke.Color = Color3.fromRGB(0, 228, 255)
		tStroke.Thickness = 4
		tStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		tStroke.Parent = tBg

		local tPad = Instance.new("UIPadding")
		tPad.PaddingTop = UDim.new(0, 12)
		tPad.PaddingBottom = UDim.new(0, 12)
		tPad.PaddingLeft = UDim.new(0, 14)
		tPad.PaddingRight = UDim.new(0, 14)
		tPad.Parent = tBg

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.fromScale(1, 1)
		tLbl.BackgroundTransparency = 1
		tLbl.TextColor3 = Color3.fromRGB(255, 218, 92)
		tLbl.Text = "AUFTRAGS-TERMINAL\n3 WEEKLY CONTRACTS\n[E] ÖFFNEN"
		tLbl.TextScaled = true
		tLbl.Font = Enum.Font.GothamBold
		tLbl.Parent = tBg
	end

	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.HubContractTerminal, terminalCF, hub) then
		terminalScreen.Transparency = 1
		terminalScreen.CanCollide = false
		_hideModelParts(terminalVisual)
	end

	local contractPrompt = Instance.new("ProximityPrompt")
	contractPrompt.ActionText = "Aufträge öffnen"
	contractPrompt.ObjectText = "Wochen-Aufträge"
	contractPrompt.MaxActivationDistance = 12
	contractPrompt.HoldDuration = 0
	contractPrompt.RequiresLineOfSight = false
	contractPrompt.Parent = terminalScreen
	contractPrompt.Triggered:Connect(function(player: Player)
		if not SecurityAudit.isAlive(player) then
			return
		end
		if not _hubBoothLimiter.consume(player) then
			return
		end
		if
			not SecurityAudit.isWithinDistance(
				player,
				terminalScreen.Position,
				16,
				"ContractTerminal"
			)
		then
			return
		end
		Remotes.get("OpenContractBoard"):FireClient(player)
	end)

	-- Overhaul 37: BazaarContractTerminal (neben Booth_Leaderboard mit Live-SurfaceGui & ProximityPrompt)
	do
		local bazaarTermPos = Vector3.new(16.8, hubTopY, TitanConfig.HUB_Z + 0.5)
		local bazaarTermCF =
			CFrame.lookAt(bazaarTermPos, Vector3.new(16.8, hubTopY, TitanConfig.HUB_Z + 18))

		local bazaarTermModel = Instance.new("Model")
		bazaarTermModel.Name = "BazaarContractTerminal"
		bazaarTermModel.Parent = hub

		local procBazaarTerm = Instance.new("Model")
		procBazaarTerm.Name = "ProceduralBazaarContractTerminal"
		procBazaarTerm.Parent = bazaarTermModel

		_makePart({
			name = "BazaarTerminalPlinth",
			size = Vector3.new(4.8, 0.5, 3.0),
			cf = bazaarTermCF * CFrame.new(0, 0.25, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procBazaarTerm,
		})
		_makePart({
			name = "BazaarTerminalPedestal",
			size = Vector3.new(2.8, 3.3, 1.6),
			cf = bazaarTermCF * CFrame.new(0, 2.15, 0.2),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procBazaarTerm,
		})

		local screenMountCF = bazaarTermCF
			* CFrame.new(0, 4.9, -0.15)
			* CFrame.Angles(math.rad(-14), 0, 0)
		_makePart({
			name = "BazaarTerminalBezel",
			size = Vector3.new(5.6, 3.9, 0.55),
			cf = screenMountCF,
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procBazaarTerm,
		})
		_makePart({
			name = "BazaarTerminalGoldTrim",
			size = Vector3.new(5.8, 0.26, 0.65),
			cf = screenMountCF * CFrame.new(0, 2.04, 0),
			color = Color3.fromRGB(245, 198, 58),
			material = Enum.Material.Metal,
			parent = procBazaarTerm,
			canCollide = false,
		})

		-- Eigener Screen-Part direkt unter dem Root-Model (außerhalb _hideModelParts)
		local bazaarScreen = _makePart({
			name = "BazaarContractTerminalScreen",
			size = Vector3.new(5.1, 3.4, 0.14),
			cf = screenMountCF * CFrame.new(0, 0, -0.32),
			color = Color3.fromRGB(12, 18, 28),
			material = Enum.Material.SmoothPlastic,
			parent = bazaarTermModel,
			canCollide = false,
		})
		bazaarScreen.CanQuery = false

		local bazaarTermLight = Instance.new("PointLight")
		bazaarTermLight.Name = "BazaarContractTerminalLight"
		bazaarTermLight.Color = Color3.fromRGB(55, 225, 255)
		bazaarTermLight.Brightness = 1.6
		bazaarTermLight.Range = 14
		bazaarTermLight.Parent = bazaarScreen

		local contractGui = Instance.new("SurfaceGui")
		contractGui.Name = "ContractTerminalGui"
		contractGui.Face = Enum.NormalId.Front
		contractGui.LightInfluence = 0
		contractGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		contractGui.PixelsPerStud = 64
		contractGui.Parent = bazaarScreen

		local rootBg = Instance.new("Frame")
		rootBg.Name = "RootBackground"
		rootBg.Size = UDim2.fromScale(1, 1)
		rootBg.BackgroundColor3 = Color3.fromRGB(10, 16, 26)
		rootBg.BorderSizePixel = 0
		rootBg.Parent = contractGui

		local rootStroke = Instance.new("UIStroke")
		rootStroke.Color = Color3.fromRGB(0, 225, 255)
		rootStroke.Thickness = 4
		rootStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rootStroke.Parent = rootBg

		local rootPad = Instance.new("UIPadding")
		rootPad.PaddingTop = UDim.new(0, 10)
		rootPad.PaddingBottom = UDim.new(0, 10)
		rootPad.PaddingLeft = UDim.new(0, 12)
		rootPad.PaddingRight = UDim.new(0, 12)
		rootPad.Parent = rootBg

		local headerLbl = Instance.new("TextLabel")
		headerLbl.Name = "HeaderLabel"
		headerLbl.Size = UDim2.fromScale(1, 0.16)
		headerLbl.BackgroundTransparency = 1
		headerLbl.Font = Enum.Font.GothamBold
		headerLbl.Text = "WEEKLY CONTRACTS"
		headerLbl.TextColor3 = Color3.fromRGB(255, 215, 75)
		headerLbl.TextScaled = true
		headerLbl.Parent = rootBg

		local rowsContainer = Instance.new("Frame")
		rowsContainer.Name = "RowsContainer"
		rowsContainer.Position = UDim2.fromScale(0, 0.19)
		rowsContainer.Size = UDim2.fromScale(1, 0.81)
		rowsContainer.BackgroundTransparency = 1
		rowsContainer.Parent = rootBg

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 6)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = rowsContainer

		local rowRefs: { ContractTerminalRowRefs } = {}
		for rIdx = 1, 3 do
			local rowFrame = Instance.new("Frame")
			rowFrame.Name = "ContractRow_" .. tostring(rIdx)
			rowFrame.LayoutOrder = rIdx
			rowFrame.Size = UDim2.fromScale(1, 0.30)
			rowFrame.BackgroundColor3 = Color3.fromRGB(18, 28, 42)
			rowFrame.BorderSizePixel = 0
			rowFrame.Parent = rowsContainer

			local rowCorner = Instance.new("UICorner")
			rowCorner.CornerRadius = UDim.new(0, 6)
			rowCorner.Parent = rowFrame

			local rowStroke = Instance.new("UIStroke")
			rowStroke.Color = Color3.fromRGB(0, 195, 235)
			rowStroke.Thickness = 2
			rowStroke.Parent = rowFrame

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Name = "TitleLabel"
			titleLbl.Position = UDim2.fromScale(0.03, 0.08)
			titleLbl.Size = UDim2.fromScale(0.56, 0.84)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.Text = "-"
			titleLbl.TextColor3 = Color3.fromRGB(225, 240, 255)
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextScaled = true
			titleLbl.Parent = rowFrame

			local progressLbl = Instance.new("TextLabel")
			progressLbl.Name = "ProgressLabel"
			progressLbl.Position = UDim2.fromScale(0.60, 0.08)
			progressLbl.Size = UDim2.fromScale(0.18, 0.84)
			progressLbl.BackgroundTransparency = 1
			progressLbl.Font = Enum.Font.GothamBold
			progressLbl.Text = "0/0"
			progressLbl.TextColor3 = Color3.fromRGB(95, 235, 255)
			progressLbl.TextScaled = true
			progressLbl.Parent = rowFrame

			local rewardLbl = Instance.new("TextLabel")
			rewardLbl.Name = "RewardLabel"
			rewardLbl.Position = UDim2.fromScale(0.79, 0.08)
			rewardLbl.Size = UDim2.fromScale(0.19, 0.84)
			rewardLbl.BackgroundTransparency = 1
			rewardLbl.Font = Enum.Font.GothamBold
			rewardLbl.Text = "+$0"
			rewardLbl.TextColor3 = Color3.fromRGB(255, 215, 75)
			rewardLbl.TextXAlignment = Enum.TextXAlignment.Right
			rewardLbl.TextScaled = true
			rewardLbl.Parent = rowFrame

			table.insert(rowRefs, {
				rowFrame = rowFrame,
				rowStroke = rowStroke,
				titleLabel = titleLbl,
				progressLabel = progressLbl,
				rewardLabel = rewardLbl,
			})
		end

		local emptyLbl = Instance.new("TextLabel")
		emptyLbl.Name = "EmptyLabel"
		emptyLbl.Position = UDim2.fromScale(0, 0.25)
		emptyLbl.Size = UDim2.fromScale(1, 0.5)
		emptyLbl.BackgroundTransparency = 1
		emptyLbl.Font = Enum.Font.GothamBold
		emptyLbl.Text = "LADE AUFTRÄGE..."
		emptyLbl.TextColor3 = Color3.fromRGB(160, 215, 240)
		emptyLbl.TextScaled = true
		emptyLbl.Visible = false
		emptyLbl.Parent = rootBg

		_contractTerminalRefs = {
			rows = rowRefs,
			emptyLabel = emptyLbl,
			light = bazaarTermLight,
		}

		local bazaarPrompt = Instance.new("ProximityPrompt")
		bazaarPrompt.Name = "ContractTerminalPrompt"
		bazaarPrompt.ActionText = "Aufträge prüfen"
		bazaarPrompt.ObjectText = "Auftrags-Tafel"
		bazaarPrompt.MaxActivationDistance = 12
		bazaarPrompt.HoldDuration = 0
		bazaarPrompt.RequiresLineOfSight = false
		bazaarPrompt.Parent = bazaarScreen
		bazaarPrompt.Triggered:Connect(function(player: Player)
			if not SecurityAudit.isAlive(player) then
				return
			end
			if not _contractTerminalLimiter.consume(player) then
				return
			end
			if
				not SecurityAudit.isWithinDistance(
					player,
					bazaarScreen.Position,
					16,
					"ContractTerminal"
				)
			then
				return
			end
			if _contractTerminalHandler then
				_contractTerminalHandler(player)
			end
		end)

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.BazaarContractTerminal,
				bazaarTermCF,
				bazaarTermModel
			)
		then
			_hideModelParts(procBazaarTerm)
		end
	end

	-- Overhaul 46: BazaarPrestigeSeasonTerminal (Top-5 Prestige Season Board + Boss-Rush Status)
	do
		local prestigeTermPos = Vector3.new(-14.5, hubTopY, TitanConfig.HUB_Z + 0.5)
		local prestigeTermCF =
			CFrame.lookAt(prestigeTermPos, Vector3.new(-14.5, hubTopY, TitanConfig.HUB_Z + 18))

		local prestigeModel = Instance.new("Model")
		prestigeModel.Name = "BazaarPrestigeSeasonTerminal"
		prestigeModel.Parent = hub

		local procPrestige = Instance.new("Model")
		procPrestige.Name = "ProceduralBazaarPrestigeSeasonTerminal"
		procPrestige.Parent = prestigeModel

		_makePart({
			name = "PrestigePlinth",
			size = Vector3.new(5.2, 0.6, 3.2),
			cf = prestigeTermCF * CFrame.new(0, 0.3, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procPrestige,
		})
		_makePart({
			name = "PrestigePedestal",
			size = Vector3.new(3.0, 3.4, 1.8),
			cf = prestigeTermCF * CFrame.new(0, 2.3, 0.2),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procPrestige,
		})

		local screenMountCF = prestigeTermCF
			* CFrame.new(0, 5.2, -0.15)
			* CFrame.Angles(math.rad(-12), 0, 0)
		_makePart({
			name = "PrestigeBezel",
			size = Vector3.new(6.2, 4.4, 0.55),
			cf = screenMountCF,
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procPrestige,
		})
		_makePart({
			name = "PrestigeGoldCrown",
			size = Vector3.new(6.4, 0.3, 0.68),
			cf = screenMountCF * CFrame.new(0, 2.3, 0),
			color = BOSS_RUSH_STAGE1_COLOR,
			material = Enum.Material.Neon,
			parent = procPrestige,
			canCollide = false,
		})

		-- Screen direkt unter root Model (außerhalb von _hideModelParts)
		local prestigeScreen = _makePart({
			name = "Screen",
			size = Vector3.new(5.7, 3.9, 0.14),
			cf = screenMountCF * CFrame.new(0, 0, -0.32),
			color = Color3.fromRGB(12, 16, 26),
			material = Enum.Material.SmoothPlastic,
			parent = prestigeModel,
			canCollide = false,
		})
		prestigeScreen.CanQuery = false

		local prestigeLight = Instance.new("PointLight")
		prestigeLight.Name = "PrestigeSeasonLight"
		prestigeLight.Color = BOSS_RUSH_STAGE1_COLOR
		prestigeLight.Brightness = 1.6
		prestigeLight.Range = 16
		prestigeLight.Parent = prestigeScreen

		local prestigeGui = Instance.new("SurfaceGui")
		prestigeGui.Name = "PrestigeSeasonGui"
		prestigeGui.Face = Enum.NormalId.Front
		prestigeGui.LightInfluence = 0
		prestigeGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		prestigeGui.PixelsPerStud = 64
		prestigeGui.Parent = prestigeScreen

		local rootBg = Instance.new("Frame")
		rootBg.Name = "RootBackground"
		rootBg.Size = UDim2.fromScale(1, 1)
		rootBg.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
		rootBg.BorderSizePixel = 0
		rootBg.Parent = prestigeGui

		local rootStroke = Instance.new("UIStroke")
		rootStroke.Color = BOSS_RUSH_STAGE1_COLOR
		rootStroke.Thickness = 4
		rootStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rootStroke.Parent = rootBg

		local rootPad = Instance.new("UIPadding")
		rootPad.PaddingTop = UDim.new(0, 8)
		rootPad.PaddingBottom = UDim.new(0, 8)
		rootPad.PaddingLeft = UDim.new(0, 12)
		rootPad.PaddingRight = UDim.new(0, 12)
		rootPad.Parent = rootBg

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "TitleLabel"
		titleLbl.Size = UDim2.fromScale(1, 0.13)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.Text = "★ PRESTIGE SEASON BOARD"
		titleLbl.TextColor3 = BOSS_RUSH_STAGE1_COLOR
		titleLbl.TextScaled = true
		titleLbl.Parent = rootBg

		local rushHeaderLbl = Instance.new("TextLabel")
		rushHeaderLbl.Name = "BossRushStatusHeader"
		rushHeaderLbl.Position = UDim2.fromScale(0, 0.14)
		rushHeaderLbl.Size = UDim2.fromScale(1, 0.11)
		rushHeaderLbl.BackgroundColor3 = Color3.fromRGB(20, 26, 40)
		rushHeaderLbl.BorderSizePixel = 0
		rushHeaderLbl.Font = Enum.Font.GothamBold
		rushHeaderLbl.Text = "◆ BOSS RUSH: STANDBY"
		rushHeaderLbl.TextColor3 = Color3.fromRGB(110, 230, 255)
		rushHeaderLbl.TextScaled = true
		rushHeaderLbl.Parent = rootBg

		local headerCorner = Instance.new("UICorner")
		headerCorner.CornerRadius = UDim.new(0, 5)
		headerCorner.Parent = rushHeaderLbl

		local rowsContainer = Instance.new("Frame")
		rowsContainer.Name = "RowsContainer"
		rowsContainer.Position = UDim2.fromScale(0, 0.28)
		rowsContainer.Size = UDim2.fromScale(1, 0.72)
		rowsContainer.BackgroundTransparency = 1
		rowsContainer.Parent = rootBg

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 4)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = rowsContainer

		local rowRefs: { PrestigeSeasonRowRefs } = {}
		for rIdx = 1, 5 do
			local rowFrame = Instance.new("Frame")
			rowFrame.Name = "PrestigeRow_" .. tostring(rIdx)
			rowFrame.LayoutOrder = rIdx
			rowFrame.Size = UDim2.fromScale(1, 0.18)
			rowFrame.BackgroundColor3 = Color3.fromRGB(16, 24, 38)
			rowFrame.BorderSizePixel = 0
			rowFrame.Parent = rowsContainer

			local rowCorner = Instance.new("UICorner")
			rowCorner.CornerRadius = UDim.new(0, 5)
			rowCorner.Parent = rowFrame

			local rankLbl = Instance.new("TextLabel")
			rankLbl.Name = "RankLabel"
			rankLbl.Position = UDim2.fromScale(0.02, 0.08)
			rankLbl.Size = UDim2.fromScale(0.12, 0.84)
			rankLbl.BackgroundTransparency = 1
			rankLbl.Font = Enum.Font.GothamBold
			rankLbl.Text = string.format("#%d", rIdx)
			rankLbl.TextColor3 = if rIdx == 1
				then Color3.fromRGB(255, 215, 75)
				elseif rIdx == 2 then Color3.fromRGB(210, 222, 238)
				elseif rIdx == 3 then Color3.fromRGB(218, 145, 78)
				else Color3.fromRGB(150, 200, 230)
			rankLbl.TextScaled = true
			rankLbl.Parent = rowFrame

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Name = "NameLabel"
			nameLbl.Position = UDim2.fromScale(0.15, 0.08)
			nameLbl.Size = UDim2.fromScale(0.55, 0.84)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.Text = "-"
			nameLbl.TextColor3 = Color3.fromRGB(235, 244, 255)
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextScaled = true
			nameLbl.Parent = rowFrame

			local scoreLbl = Instance.new("TextLabel")
			scoreLbl.Name = "ScoreLabel"
			scoreLbl.Position = UDim2.fromScale(0.71, 0.08)
			scoreLbl.Size = UDim2.fromScale(0.27, 0.84)
			scoreLbl.BackgroundTransparency = 1
			scoreLbl.Font = Enum.Font.GothamBold
			scoreLbl.Text = "0 PTS"
			scoreLbl.TextColor3 = Color3.fromRGB(255, 215, 75)
			scoreLbl.TextXAlignment = Enum.TextXAlignment.Right
			scoreLbl.TextScaled = true
			scoreLbl.Parent = rowFrame

			table.insert(rowRefs, {
				rowFrame = rowFrame,
				rankLabel = rankLbl,
				nameLabel = nameLbl,
				scoreLabel = scoreLbl,
			})
		end

		local emptyLbl = Instance.new("TextLabel")
		emptyLbl.Name = "EmptyLabel"
		emptyLbl.Position = UDim2.fromScale(0, 0.42)
		emptyLbl.Size = UDim2.fromScale(1, 0.32)
		emptyLbl.BackgroundTransparency = 1
		emptyLbl.Font = Enum.Font.GothamBold
		emptyLbl.Text = "KEINE SAISON-DATEN"
		emptyLbl.TextColor3 = Color3.fromRGB(160, 205, 235)
		emptyLbl.TextScaled = true
		emptyLbl.Visible = false
		emptyLbl.Parent = rootBg

		_prestigeSeasonRefs = {
			rushHeaderLabel = rushHeaderLbl,
			rows = rowRefs,
			emptyLabel = emptyLbl,
			rootStroke = rootStroke,
			light = prestigeLight,
		}

		local prestigePrompt = Instance.new("ProximityPrompt")
		prestigePrompt.Name = "PrestigeSeasonPrompt"
		prestigePrompt.ActionText = "Boss-Rush & Rang prüfen"
		prestigePrompt.ObjectText = "Saison-Terminal"
		prestigePrompt.MaxActivationDistance = 12
		prestigePrompt.HoldDuration = 0
		prestigePrompt.RequiresLineOfSight = false
		prestigePrompt.Parent = prestigeScreen
		local anchorPos = prestigeScreen.Position
		prestigePrompt.Triggered:Connect(function(player: Player)
			if not SecurityAudit.isAlive(player) then
				return
			end
			if not _prestigeSeasonLimiter.consume(player) then
				return
			end
			if
				not SecurityAudit.isWithinDistance(player, anchorPos, 16, "PrestigeSeasonTerminal")
			then
				return
			end
			if _prestigeSeasonCallback then
				_prestigeSeasonCallback(player)
			end
		end)

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.PrestigeSeasonObelisk,
				prestigeTermCF,
				prestigeModel
			)
		then
			_hideModelParts(procPrestige)
		end
	end

	-- Overhaul 51: BazaarFlashDealKiosk (Bazaar-Hub Flash-Deal Terminal mit Live-SurfaceGui & ProximityPrompt)
	do
		local kioskPos = Vector3.new(9.5, hubTopY, TitanConfig.HUB_Z + 6.5)
		local kioskCF = CFrame.lookAt(kioskPos, Vector3.new(9.5, hubTopY, TitanConfig.HUB_Z + 20))

		local kioskModel = Instance.new("Model")
		kioskModel.Name = "BazaarFlashDealKiosk"
		kioskModel.Parent = hub

		local procKiosk = Instance.new("Model")
		procKiosk.Name = "ProceduralBazaarFlashDealKiosk"
		procKiosk.Parent = kioskModel

		_makePart({
			name = "FlashDealPlinth",
			size = Vector3.new(4.4, 0.5, 2.8),
			cf = kioskCF * CFrame.new(0, 0.25, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procKiosk,
		})
		_makePart({
			name = "FlashDealPedestal",
			size = Vector3.new(2.6, 3.1, 1.5),
			cf = kioskCF * CFrame.new(0, 2.05, 0.2),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procKiosk,
		})

		local kioskScreenMountCF = kioskCF
			* CFrame.new(0, 4.7, -0.15)
			* CFrame.Angles(math.rad(-12), 0, 0)
		_makePart({
			name = "FlashDealBezel",
			size = Vector3.new(5.4, 3.6, 0.5),
			cf = kioskScreenMountCF,
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procKiosk,
		})
		_makePart({
			name = "FlashDealGoldCrown",
			size = Vector3.new(5.6, 0.28, 0.62),
			cf = kioskScreenMountCF * CFrame.new(0, 1.9, 0),
			color = Color3.fromRGB(255, 205, 65),
			material = Enum.Material.Neon,
			parent = procKiosk,
			canCollide = false,
		})

		-- Screen direkt unter root Model (außerhalb von _hideModelParts)
		local kioskScreen = _makePart({
			name = "Screen",
			size = Vector3.new(4.9, 3.1, 0.14),
			cf = kioskScreenMountCF * CFrame.new(0, 0, -0.30),
			color = Color3.fromRGB(12, 16, 26),
			material = Enum.Material.SmoothPlastic,
			parent = kioskModel,
			canCollide = false,
		})
		kioskScreen.CanQuery = false

		local kioskLight = Instance.new("PointLight")
		kioskLight.Name = "FlashDealKioskLight"
		kioskLight.Color = Color3.fromRGB(255, 205, 65)
		kioskLight.Brightness = 1.6
		kioskLight.Range = 16
		kioskLight.Parent = kioskScreen

		local flashGui = Instance.new("SurfaceGui")
		flashGui.Name = "FlashDealGui"
		flashGui.Face = Enum.NormalId.Front
		flashGui.LightInfluence = 0
		flashGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		flashGui.PixelsPerStud = 64
		flashGui.Parent = kioskScreen

		local rootBg = Instance.new("Frame")
		rootBg.Name = "RootBackground"
		rootBg.Size = UDim2.fromScale(1, 1)
		rootBg.BackgroundColor3 = Color3.fromRGB(14, 16, 26)
		rootBg.BorderSizePixel = 0
		rootBg.Parent = flashGui

		local rootStroke = Instance.new("UIStroke")
		rootStroke.Color = Color3.fromRGB(255, 205, 65)
		rootStroke.Thickness = 3
		rootStroke.Parent = rootBg

		local headerLbl = Instance.new("TextLabel")
		headerLbl.Name = "HeaderLabel"
		headerLbl.Size = UDim2.fromScale(0.94, 0.20)
		headerLbl.Position = UDim2.fromScale(0.03, 0.05)
		headerLbl.BackgroundTransparency = 1
		headerLbl.Font = Enum.Font.GothamBlack
		headerLbl.Text = "◆ BAZAAR FLASH DEAL"
		headerLbl.TextColor3 = Color3.fromRGB(255, 205, 65)
		headerLbl.TextScaled = true
		headerLbl.Parent = rootBg

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "TitleLabel"
		titleLbl.Size = UDim2.fromScale(0.92, 0.24)
		titleLbl.Position = UDim2.fromScale(0.04, 0.27)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.Text = "BEREIT"
		titleLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
		titleLbl.TextScaled = true
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.Parent = rootBg

		local bonusLbl = Instance.new("TextLabel")
		bonusLbl.Name = "BonusLabel"
		bonusLbl.Size = UDim2.fromScale(0.92, 0.22)
		bonusLbl.Position = UDim2.fromScale(0.04, 0.53)
		bonusLbl.BackgroundTransparency = 1
		bonusLbl.Font = Enum.Font.GothamBold
		bonusLbl.Text = "PRÄMIE WARTET"
		bonusLbl.TextColor3 = Color3.fromRGB(80, 235, 215)
		bonusLbl.TextScaled = true
		bonusLbl.TextTruncate = Enum.TextTruncate.AtEnd
		bonusLbl.Parent = rootBg

		local timerLbl = Instance.new("TextLabel")
		timerLbl.Name = "TimerLabel"
		timerLbl.Size = UDim2.fromScale(0.92, 0.18)
		timerLbl.Position = UDim2.fromScale(0.04, 0.77)
		timerLbl.BackgroundTransparency = 1
		timerLbl.Font = Enum.Font.GothamBold
		timerLbl.Text = "◆ RESTZEIT: --:--"
		timerLbl.TextColor3 = Color3.fromRGB(255, 205, 65)
		timerLbl.TextScaled = true
		timerLbl.Parent = rootBg

		_flashDealRefs = {
			titleLabel = titleLbl,
			bonusLabel = bonusLbl,
			timerLabel = timerLbl,
			rootStroke = rootStroke,
			light = kioskLight,
		}

		local flashPrompt = Instance.new("ProximityPrompt")
		flashPrompt.Name = "FlashDealPrompt"
		flashPrompt.ActionText = "Flash-Deal abholen"
		flashPrompt.ObjectText = "Blitzangebot-Kiosk"
		flashPrompt.MaxActivationDistance = 12
		flashPrompt.HoldDuration = 0
		flashPrompt.RequiresLineOfSight = false
		flashPrompt.Parent = kioskScreen
		local anchorPos = kioskScreen.Position
		flashPrompt.Triggered:Connect(function(player: Player)
			if not SecurityAudit.isAlive(player) then
				return
			end
			if not _flashDealLimiter.consume(player) then
				return
			end
			if not SecurityAudit.isWithinDistance(player, anchorPos, 16, "FlashDealKiosk") then
				return
			end
			if _flashDealCallback then
				_flashDealCallback(player)
			end
		end)

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.BazaarFlashDealKiosk, kioskCF, kioskModel)
		then
			_hideModelParts(procKiosk)
		end
	end

	-- Overhaul 53: BazaarMutationCodexWall (Bazaar-Hub Mutation-Mastery Wand mit Live-SurfaceGui & ProximityPrompt)
	do
		local codexPos = Vector3.new(-6.5, hubTopY, TitanConfig.HUB_Z + 6.5)
		local codexCF = CFrame.lookAt(codexPos, Vector3.new(-6.5, hubTopY, TitanConfig.HUB_Z + 20))

		local codexModel = Instance.new("Model")
		codexModel.Name = "BazaarMutationCodexWall"
		codexModel.Parent = hub

		local procCodex = Instance.new("Model")
		procCodex.Name = "ProceduralBazaarMutationCodexWall"
		procCodex.Parent = codexModel

		_makePart({
			name = "MutationCodexPlinth",
			size = Vector3.new(6.8, 0.55, 2.6),
			cf = codexCF * CFrame.new(0, 0.275, 0),
			color = steelDark,
			material = Enum.Material.DiamondPlate,
			parent = procCodex,
		})
		_makePart({
			name = "MutationCodexLeftPillar",
			size = Vector3.new(0.75, 5.2, 1.1),
			cf = codexCF * CFrame.new(-2.9, 3.15, 0.15),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procCodex,
		})
		_makePart({
			name = "MutationCodexRightPillar",
			size = Vector3.new(0.75, 5.2, 1.1),
			cf = codexCF * CFrame.new(2.9, 3.15, 0.15),
			color = steelMid,
			material = Enum.Material.Metal,
			parent = procCodex,
		})
		_makePart({
			name = "MutationCodexBezel",
			size = Vector3.new(5.4, 3.8, 0.48),
			cf = codexCF * CFrame.new(0, 3.55, 0.1),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = procCodex,
		})
		_makePart({
			name = "MutationCodexCrown",
			size = Vector3.new(6.6, 0.34, 1.25),
			cf = codexCF * CFrame.new(0, 5.85, 0.15),
			color = Color3.fromRGB(220, 75, 255),
			material = Enum.Material.Neon,
			parent = procCodex,
			canCollide = false,
		})

		-- Screen direkt unter root Model (außerhalb von _hideModelParts)
		local codexScreen = _makePart({
			name = "Screen",
			size = Vector3.new(4.9, 3.3, 0.14),
			cf = codexCF * CFrame.new(0, 3.55, -0.20),
			color = Color3.fromRGB(14, 12, 24),
			material = Enum.Material.SmoothPlastic,
			parent = codexModel,
			canCollide = false,
		})
		codexScreen.CanQuery = false

		local codexLight = Instance.new("PointLight")
		codexLight.Name = "MutationCodexLight"
		codexLight.Color = Color3.fromRGB(220, 75, 255)
		codexLight.Brightness = 1.6
		codexLight.Range = 16
		codexLight.Parent = codexScreen

		local codexGui = Instance.new("SurfaceGui")
		codexGui.Name = "MutationCodexGui"
		codexGui.Face = Enum.NormalId.Front
		codexGui.LightInfluence = 0
		codexGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		codexGui.PixelsPerStud = 64
		codexGui.Parent = codexScreen

		local rootBg = Instance.new("Frame")
		rootBg.Name = "RootBackground"
		rootBg.Size = UDim2.fromScale(1, 1)
		rootBg.BackgroundColor3 = Color3.fromRGB(14, 12, 24)
		rootBg.BorderSizePixel = 0
		rootBg.Parent = codexGui

		local rootStroke = Instance.new("UIStroke")
		rootStroke.Color = Color3.fromRGB(220, 75, 255)
		rootStroke.Thickness = 3
		rootStroke.Parent = rootBg

		local headerLbl = Instance.new("TextLabel")
		headerLbl.Name = "HeaderLabel"
		headerLbl.Size = UDim2.fromScale(0.94, 0.22)
		headerLbl.Position = UDim2.fromScale(0.03, 0.05)
		headerLbl.BackgroundTransparency = 1
		headerLbl.Font = Enum.Font.GothamBlack
		headerLbl.Text = "◆ MUTATION CODEX"
		headerLbl.TextColor3 = Color3.fromRGB(220, 75, 255)
		headerLbl.TextScaled = true
		headerLbl.Parent = rootBg

		local leaderLbl = Instance.new("TextLabel")
		leaderLbl.Name = "LeaderLabel"
		leaderLbl.Size = UDim2.fromScale(0.92, 0.24)
		leaderLbl.Position = UDim2.fromScale(0.04, 0.29)
		leaderLbl.BackgroundTransparency = 1
		leaderLbl.Font = Enum.Font.GothamBold
		leaderLbl.Text = "◆ ANFÜHRER: KEINE"
		leaderLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
		leaderLbl.TextScaled = true
		leaderLbl.TextTruncate = Enum.TextTruncate.AtEnd
		leaderLbl.Parent = rootBg

		local totalLbl = Instance.new("TextLabel")
		totalLbl.Name = "TotalLabel"
		totalLbl.Size = UDim2.fromScale(0.92, 0.20)
		totalLbl.Position = UDim2.fromScale(0.04, 0.55)
		totalLbl.BackgroundTransparency = 1
		totalLbl.Font = Enum.Font.GothamBold
		totalLbl.Text = "ZERSTÖRT: 0"
		totalLbl.TextColor3 = Color3.fromRGB(80, 235, 215)
		totalLbl.TextScaled = true
		totalLbl.TextTruncate = Enum.TextTruncate.AtEnd
		totalLbl.Parent = rootBg

		local bonusLbl = Instance.new("TextLabel")
		bonusLbl.Name = "BonusLabel"
		bonusLbl.Size = UDim2.fromScale(0.92, 0.18)
		bonusLbl.Position = UDim2.fromScale(0.04, 0.77)
		bonusLbl.BackgroundTransparency = 1
		bonusLbl.Font = Enum.Font.GothamBold
		bonusLbl.Text = "MASTERY BONUS: +0%"
		bonusLbl.TextColor3 = Color3.fromRGB(255, 205, 65)
		bonusLbl.TextScaled = true
		bonusLbl.Parent = rootBg

		_mutationCodexRefs = {
			leaderLabel = leaderLbl,
			totalLabel = totalLbl,
			bonusLabel = bonusLbl,
			rootStroke = rootStroke,
			light = codexLight,
		}

		local codexPrompt = Instance.new("ProximityPrompt")
		codexPrompt.Name = "MutationCodexPrompt"
		codexPrompt.ActionText = "Buch ansehen"
		codexPrompt.ObjectText = "Farben-Buch"
		codexPrompt.MaxActivationDistance = 12
		codexPrompt.HoldDuration = 0
		codexPrompt.RequiresLineOfSight = false
		codexPrompt.Parent = codexScreen
		local anchorPos = codexScreen.Position
		codexPrompt.Triggered:Connect(function(player: Player)
			if not SecurityAudit.isAlive(player) then
				return
			end
			if not _mutationCodexLimiter.consume(player) then
				return
			end
			if not SecurityAudit.isWithinDistance(player, anchorPos, 16, "MutationCodexWall") then
				return
			end
			if _mutationCodexCallback then
				_mutationCodexCallback(player)
			end
		end)

		local codexAssetName = (AssetRegistry.NAMES :: any).BazaarMutationCodexWall
		if
			type(codexAssetName) == "string"
			and AssetRegistry.cloneVisual(codexAssetName, codexCF, codexModel)
		then
			_hideModelParts(procCodex)
		end
	end
end

local function _hideDefaultBaseplate(): ()
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate.Transparency = 1
		baseplate.CanCollide = false
		baseplate.CanQuery = false
		for _, child in ipairs(baseplate:GetChildren()) do
			if child:IsA("Texture") or child:IsA("Decal") then
				child.Transparency = 1
			end
		end
	end

	-- Standard-SpawnLocation aus dem Titan-Zentrum (0, 0.5, 0) auf den sicheren Rim verlegen
	local defaultSpawn = Workspace:FindFirstChild("SpawnLocation")
	if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then
		local safeRimPos = Vector3.new(0, TitanConfig.DOCK_HEIGHT + 0.6, TitanConfig.PIT_RADIUS + 8)
		defaultSpawn.CFrame =
			CFrame.lookAt(safeRimPos, Vector3.new(0, TitanConfig.DOCK_HEIGHT + 0.6, 0))
		defaultSpawn.Anchored = true
		defaultSpawn.CanCollide = false
		defaultSpawn.Transparency = 1
		defaultSpawn.Duration = 0
		for _, child in ipairs(defaultSpawn:GetChildren()) do
			if child:IsA("Decal") or child:IsA("Texture") then
				child.Transparency = 1
			end
		end
	end
end

local function _buildSmoothTerrainCanyon(): ()
	local terrain = Workspace.Terrain
	terrain:Clear()

	-- Glühende CrackedLava-Schlacke-Simse & dunkles Basalt-Fundament unter dem äußeren Gruben-Graben (Y = -4)
	local trenchSegments = 36
	for i = 1, trenchSegments do
		local ang = ((i - 0.5) / trenchSegments) * math.pi * 2
		local cosA = math.cos(ang)
		local sinA = math.sin(ang)

		-- Tiefes Basalt-Fundament unter dem äußeren Graben (R = 114..170, Y = -12..-6)
		local bedPos = Vector3.new(cosA * 142, -9.5, sinA * 142)
		local bedCF = CFrame.lookAt(bedPos, Vector3.new(0, bedPos.Y, 0))
		terrain:FillBlock(bedCF, Vector3.new(32, 6, 56), Enum.Material.Basalt)

		-- Glühende CrackedLava-Schlacke-Simse (Y = -4) unter den Dock-Brücken & äußerem Pit-Graben
		local ledgeJitter = math.sin(ang * 5) * 4
		local lavaR = 134 + ledgeJitter
		local lavaPos = Vector3.new(cosA * lavaR, -4, sinA * lavaR)
		local lavaCF = CFrame.lookAt(lavaPos, Vector3.new(0, lavaPos.Y, 0))
		terrain:FillBlock(lavaCF, Vector3.new(27, 4.5, 36), Enum.Material.CrackedLava)

		-- Abgestufte Schlacke-Ausläufer am äußeren Rand des Grabens (R = 156, Y = -4)
		if i % 2 == 0 then
			local shelfPos = Vector3.new(cosA * 156, -4, sinA * 156)
			local shelfCF = CFrame.lookAt(shelfPos, Vector3.new(0, shelfPos.Y, 0))
			terrain:FillBlock(shelfCF, Vector3.new(22, 4, 18), Enum.Material.CrackedLava)
		end
	end

	-- Abgestufter industrieller Basalt- & Rock-Canyon-Rand um das 350x350-Perimeter (R = 166..228, Y = -12..62)
	-- Nord-Korridor (X in [-36, 36], Z < -140) bleibt komplett frei für den Black Market Hub!
	local cliffSegments = 48
	for i = 1, cliffSegments do
		local ang = ((i - 0.5) / cliffSegments) * math.pi * 2
		local cosA = math.cos(ang)
		local sinA = math.sin(ang)

		-- Prüfen ob dieser Winkel im Nord-Korridor (Hub) oder in den 4 Outer-Zone-Brückenkorridoren liegt
		local probeX = cosA * 185
		local probeZ = sinA * 185
		if probeZ < -136 and math.abs(probeX) < 52 then
			continue
		end
		if probeX < -130 and math.abs(probeZ) < 28 then
			continue
		end
		if probeX > 130 and math.abs(probeZ) < 28 then
			continue
		end
		if probeX < -85 and probeZ > 85 and math.abs(probeX + probeZ) < 34 then
			continue
		end
		if probeX > 85 and probeZ > 85 and math.abs(probeX - probeZ) < 34 then
			continue
		end

		local wave1 = math.sin(ang * 7 + 0.4) * 4.5 + math.cos(ang * 3) * 2.5
		local wave2 = math.cos(ang * 5 - 0.8) * 6.5 + math.sin(ang * 9) * 3.0
		local wave3 = math.sin(ang * 6 + 1.2) * 8.0 + math.cos(ang * 11) * 4.0

		-- Stufe 1: Innerer Basalt-Absatz (R = 166..184, Y = -12..18..25)
		local top1 = math.clamp(18 + wave1, 12, 26)
		local h1 = top1 - -12
		local p1 = Vector3.new(cosA * 175, -12 + h1 * 0.5, sinA * 175)
		local cf1 = CFrame.lookAt(p1, Vector3.new(0, p1.Y, 0))
		terrain:FillBlock(cf1, Vector3.new(29, h1, 18), Enum.Material.Basalt)

		-- Stufe 2: Mittlere abgestufte Basalt/Rock-Klippe (R = 182..206, Y = -12..34..46)
		local top2 = math.clamp(38 + wave2, 28, 48)
		local h2 = top2 - -12
		local p2 = Vector3.new(cosA * 194, -12 + h2 * 0.5, sinA * 194)
		local cf2 = CFrame.lookAt(p2, Vector3.new(0, p2.Y, 0))
		local mat2 = if i % 3 == 0 then Enum.Material.Rock else Enum.Material.Basalt
		terrain:FillBlock(cf2, Vector3.new(33, h2, 24), mat2)

		-- Stufe 3: Äußerer hoher Canyon-Grat (R = 204..228, Y = -12..50..62)
		local top3 = math.clamp(52 + wave3, 44, 62)
		local h3 = top3 - -12
		local p3 = Vector3.new(cosA * 216, -12 + h3 * 0.5, sinA * 216)
		local cf3 = CFrame.lookAt(p3, Vector3.new(0, p3.Y, 0))
		local mat3 = if i % 2 == 0 then Enum.Material.Rock else Enum.Material.Basalt
		terrain:FillBlock(cf3, Vector3.new(38, h3, 24), mat3)

		-- Organische Basalt-Felsvorsprünge & zerklüftete Gratspitzen
		if i % 2 == 1 then
			local cragPos = Vector3.new(cosA * 174, top1 - 4, sinA * 174)
			terrain:FillBall(cragPos, 8, Enum.Material.Basalt)
		end
		if i % 3 == 1 then
			local spirePos = Vector3.new(cosA * 214, math.min(54, top3 - 4), sinA * 214)
			terrain:FillBall(spirePos, 8, Enum.Material.Rock)
		end
	end

	-- Sauberer Nord-Korridor (X in [-36, 36], Z < -140) für Black Market Hub & Zufahrtsbrücke
	terrain:FillBlock(CFrame.new(0, 42, -196), Vector3.new(74, 76, 112), Enum.Material.Air)
end

local function _buildPitFloodlightTowers(arena: Folder): ()
	local rimRadius = 104.5
	local headRadius = 88
	local headY = 34
	local rimY = TitanConfig.DOCK_HEIGHT

	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2 + math.pi * 0.15
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))

		local tower = Instance.new("Model")
		tower.Name = "PitFloodlightTower_" .. tostring(i)
		tower.Parent = arena

		local mastBasePos = dir * rimRadius + Vector3.new(0, rimY, 0)
		local mastTopPos = dir * rimRadius + Vector3.new(0, headY + 1.5, 0)
		local headPos = dir * headRadius + Vector3.new(0, headY, 0)
		local mastCF = CFrame.lookAt(mastBasePos, Vector3.new(0, rimY, 0))
		local headCF = CFrame.lookAt(headPos, TitanConfig.PIT_CENTER)

		-- Stabiler Sockel am inneren Rim
		_makePart({
			name = "TowerBase",
			size = Vector3.new(5.4, 1.4, 5.4),
			cf = mastCF * CFrame.new(0, 0.7, 0),
			color = Color3.fromRGB(212, 155, 75),
			material = Enum.Material.DiamondPlate,
			parent = tower,
		})

		-- Vertikaler Stahlmast auf dem Rim
		local mastHeight = (headY + 2) - rimY
		_makePart({
			name = "TowerMast",
			size = Vector3.new(3, mastHeight, 3),
			cf = mastCF * CFrame.new(0, mastHeight * 0.5, 0),
			color = Color3.fromRGB(54, 60, 70),
			material = Enum.Material.Metal,
			parent = tower,
		})

		-- Ausleger-Arm zum Lampenkopf (R = 88, Y = 34)
		local boomVec = headPos - mastTopPos
		_makePart({
			name = "CantileverBoom",
			size = Vector3.new(1.8, 1.8, boomVec.Magnitude + 1),
			cf = CFrame.lookAt(mastTopPos:Lerp(headPos, 0.5), headPos),
			color = Color3.fromRGB(68, 74, 84),
			material = Enum.Material.Metal,
			parent = tower,
		})

		-- Diagonale Stahl-Stützstrebe
		local strutStart = dir * rimRadius + Vector3.new(0, rimY + 7.5, 0)
		local strutEnd = dir * (headRadius + 3) + Vector3.new(0, headY - 0.5, 0)
		local strutVec = strutEnd - strutStart
		_makePart({
			name = "SupportStrut",
			size = Vector3.new(1.1, 1.1, strutVec.Magnitude),
			cf = CFrame.lookAt(strutStart:Lerp(strutEnd, 0.5), strutEnd),
			color = Color3.fromRGB(212, 155, 75),
			material = Enum.Material.Metal,
			parent = tower,
		})

		-- Scheinwerfer-Gehäuse hinter der Linse (kein Self-Shadowing)
		_makePart({
			name = "LampHousing",
			size = Vector3.new(7.4, 3.2, 2.2),
			cf = headCF * CFrame.new(0, 0, 1.4),
			color = Color3.fromRGB(44, 50, 58),
			material = Enum.Material.Metal,
			parent = tower,
			canCollide = false,
		})

		-- Subtil leuchtender Lampenkopf auf R = 88, Y = 34 Richtung PIT_CENTER
		local lampHead = _makePart({
			name = "LampHead",
			size = Vector3.new(6.4, 2.2, 0.5),
			cf = headCF,
			color = Color3.fromRGB(255, 242, 215),
			material = Enum.Material.Neon,
			parent = tower,
			canCollide = false,
			transparency = 0.15,
		})
		lampHead.CanQuery = false

		local spotLight = Instance.new("SpotLight")
		spotLight.Name = "PitFloodSpotLight"
		spotLight.Face = Enum.NormalId.Front
		spotLight.Color = Color3.fromRGB(255, 240, 214)
		spotLight.Range = 60
		spotLight.Brightness = 3.2
		spotLight.Angle = 75
		spotLight.Shadows = true
		spotLight.Parent = lampHead
	end
end

local function _buildDockBridgeSpans(arena: Folder): ()
	local bridgeRadius = 127
	local bridgeY = TitanConfig.DOCK_HEIGHT - 0.35
	local spanLength = 22
	local spanWidth = 10
	local darkSteel = Color3.fromRGB(44, 50, 60)
	local midSteel = Color3.fromRGB(78, 86, 98)
	local deckSteel = Color3.fromRGB(108, 116, 128)
	local hazardYellow = Color3.fromRGB(245, 190, 35)
	local hazardBlack = Color3.fromRGB(26, 28, 34)

	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2 + math.pi * 0.125
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		local bridgeCF = CFrame.lookAt(
			dir * bridgeRadius + Vector3.new(0, bridgeY, 0),
			Vector3.new(0, bridgeY, 0)
		)

		local bridgeModel = Instance.new("Model")
		bridgeModel.Name = "DockBridgeSpan_" .. tostring(i)
		bridgeModel.Parent = arena

		local procBridge = Instance.new("Model")
		procBridge.Name = "ProceduralDockBridgeSpan"
		procBridge.Parent = bridgeModel

		-- Geriffelte Stahl-Deckplatte (CanCollide = true)
		local bridgeDeck = _makePart({
			name = "BridgeDeckPlate",
			size = Vector3.new(spanWidth, 0.7, spanLength),
			cf = bridgeCF,
			color = deckSteel,
			material = Enum.Material.DiamondPlate,
			parent = procBridge,
			canCollide = true,
		})

		-- Unterseitige Stützträger (2 Längs-I-Träger + 4 Querträger)
		for _, sideSign in ipairs({ -1, 1 }) do
			local girder = _makePart({
				name = "UndersideGirder_" .. tostring(sideSign),
				size = Vector3.new(0.65, 1.35, spanLength - 1.0),
				cf = bridgeCF * CFrame.new(sideSign * (spanWidth * 0.5 - 1.1), -1.02, 0),
				color = darkSteel,
				material = Enum.Material.Metal,
				parent = procBridge,
				canCollide = false,
			})
			girder.CanQuery = false
		end
		for crossIdx = 1, 4 do
			local zOff = -spanLength * 0.375 + (crossIdx - 1) * (spanLength * 0.25)
			local crossBeam = _makePart({
				name = "UndersideCrossBeam_" .. tostring(crossIdx),
				size = Vector3.new(spanWidth - 1.4, 0.75, 0.55),
				cf = bridgeCF * CFrame.new(0, -0.85, zOff),
				color = midSteel,
				material = Enum.Material.Metal,
				parent = procBridge,
				canCollide = false,
			})
			crossBeam.CanQuery = false
		end

		-- Beidseitige Fachwerk-Geländer mit Warnstreifen
		for sideIdx, sideSign in ipairs({ -1, 1 }) do
			local railX = sideSign * (spanWidth * 0.5 - 0.35)
			_makePart({
				name = "TrussTopRail_" .. tostring(sideIdx),
				size = Vector3.new(0.4, 0.35, spanLength),
				cf = bridgeCF * CFrame.new(railX, 3.25, 0),
				color = midSteel,
				material = Enum.Material.Metal,
				parent = procBridge,
				canCollide = true,
			})

			local segCount = 6
			local segLen = spanLength / segCount
			for segIdx = 1, segCount do
				local zOff = -spanLength * 0.5 + (segIdx - 0.5) * segLen
				local curb = _makePart({
					name = string.format("BridgeHazardCurb_%d_%d", sideIdx, segIdx),
					size = Vector3.new(0.48, 0.45, segLen - 0.12),
					cf = bridgeCF * CFrame.new(railX, 0.55, zOff),
					color = if segIdx % 2 == 1 then hazardYellow else hazardBlack,
					material = Enum.Material.Metal,
					parent = procBridge,
					canCollide = false,
				})
				curb.CanQuery = false
			end

			for postIdx = 0, 4 do
				local zOff = -spanLength * 0.45 + postIdx * (spanLength * 0.225)
				local post = _makePart({
					name = string.format("TrussPost_%d_%d", sideIdx, postIdx),
					size = Vector3.new(0.36, 2.7, 0.36),
					cf = bridgeCF * CFrame.new(railX, 1.75, zOff),
					color = darkSteel,
					material = Enum.Material.Metal,
					parent = procBridge,
					canCollide = false,
				})
				post.CanQuery = false

				if postIdx < 4 then
					local diagZ = zOff + spanLength * 0.1125
					local diag = _makePart({
						name = string.format("TrussDiagonal_%d_%d", sideIdx, postIdx),
						size = Vector3.new(0.24, 0.24, spanLength * 0.26),
						cf = bridgeCF
							* CFrame.new(railX, 1.85, diagZ)
							* CFrame.Angles(math.rad(if postIdx % 2 == 0 then 28 else -28), 0, 0),
						color = midSteel,
						material = Enum.Material.Metal,
						parent = procBridge,
						canCollide = false,
					})
					diag.CanQuery = false
				end
			end
		end

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.DockBridgeSpan, bridgeCF, bridgeModel) then
			_hideModelParts(procBridge)
			bridgeDeck.CanCollide = true
		end
		_applyIndustrialGrateVariant(bridgeModel)
	end
end

local function _buildOverheadCableGantries(arena: Folder): ()
	local gantryRadius = TitanConfig.PIT_RADIUS + 1.5
	local baseY = TitanConfig.DOCK_HEIGHT
	local halfSpan = 11.0
	local archHeight = 14.5
	local darkSteel = Color3.fromRGB(40, 46, 56)
	local midSteel = Color3.fromRGB(68, 76, 88)
	local cableDark = Color3.fromRGB(22, 24, 30)
	local amberLightColor = Color3.fromRGB(255, 175, 48)

	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		local gantryCF =
			CFrame.lookAt(dir * gantryRadius + Vector3.new(0, baseY, 0), Vector3.new(0, baseY, 0))

		local gantryModel = Instance.new("Model")
		gantryModel.Name = "OverheadCableGantry_" .. tostring(i)
		gantryModel.Parent = arena

		local procGantry = Instance.new("Model")
		procGantry.Name = "ProceduralOverheadCableGantry"
		procGantry.Parent = gantryModel

		-- Linker & rechter Stützpfeiler + warme Amber-Positionsleuchten
		for sideIdx, sideSign in ipairs({ -1, 1 }) do
			local legX = sideSign * halfSpan
			_makePart({
				name = "GantryBasePlinth_" .. tostring(sideIdx),
				size = Vector3.new(2.8, 1.0, 2.8),
				cf = gantryCF * CFrame.new(legX, 0.5, 0),
				color = darkSteel,
				material = Enum.Material.DiamondPlate,
				parent = procGantry,
			})
			_makePart({
				name = "GantryPillar_" .. tostring(sideIdx),
				size = Vector3.new(1.5, archHeight - 1.0, 1.5),
				cf = gantryCF * CFrame.new(legX, archHeight * 0.5 + 0.5, 0),
				color = midSteel,
				material = Enum.Material.Metal,
				parent = procGantry,
			})

			local beaconPart = _makePart({
				name = "GantryAmberBeacon_" .. tostring(sideIdx),
				size = Vector3.new(0.85, 0.85, 0.85),
				cf = gantryCF * CFrame.new(legX, archHeight + 1.85, 0),
				color = amberLightColor,
				material = Enum.Material.Neon,
				parent = procGantry,
				canCollide = false,
			})
			beaconPart.CanQuery = false

			local amberLight = Instance.new("PointLight")
			amberLight.Name = "GantryAmberLight"
			amberLight.Color = amberLightColor
			amberLight.Range = 24
			amberLight.Brightness = 1.6
			amberLight.Parent = beaconPart
		end

		-- Stahl-Trägerbogen (Untergurt + Obergurt + Fachwerk-Streben)
		local lowerChord = _makePart({
			name = "GantryLowerBeam",
			size = Vector3.new(halfSpan * 2 + 2.4, 0.9, 1.8),
			cf = gantryCF * CFrame.new(0, archHeight - 0.5, 0),
			color = darkSteel,
			material = Enum.Material.Metal,
			parent = procGantry,
			canCollide = false,
		})
		lowerChord.CanQuery = false

		local upperChord = _makePart({
			name = "GantryUpperBeam",
			size = Vector3.new(halfSpan * 2 + 1.6, 0.75, 1.5),
			cf = gantryCF * CFrame.new(0, archHeight + 1.15, 0),
			color = midSteel,
			material = Enum.Material.Metal,
			parent = procGantry,
			canCollide = false,
		})
		upperChord.CanQuery = false

		for strutIdx = -4, 4 do
			local xOff = strutIdx * 2.4
			local vStrut = _makePart({
				name = "GantryTrussStrut_" .. tostring(strutIdx),
				size = Vector3.new(0.35, 1.65, 0.35),
				cf = gantryCF * CFrame.new(xOff, archHeight + 0.32, 0),
				color = midSteel,
				material = Enum.Material.Metal,
				parent = procGantry,
				canCollide = false,
			})
			vStrut.CanQuery = false
		end

		-- Hängende Energiekabel (CanCollide = false)
		for cableIdx, zOff in ipairs({ -0.55, 0.55 }) do
			for segIdx = -3, 3 do
				local xPos = segIdx * 2.8
				local sag = (1 - (segIdx * segIdx) / 12) * 1.65
				local tilt = math.rad(segIdx * 6)
				local cable = _makePart({
					name = string.format("HangingPowerCable_%d_%d", cableIdx, segIdx),
					size = Vector3.new(3.0, 0.28, 0.28),
					cf = gantryCF
						* CFrame.new(xPos, archHeight - 1.25 - sag, zOff)
						* CFrame.Angles(0, 0, tilt),
					color = cableDark,
					material = Enum.Material.Metal,
					parent = procGantry,
					canCollide = false,
				})
				cable.CanQuery = false
			end
		end

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.OverheadCableGantry,
				gantryCF,
				gantryModel
			)
		then
			_hideModelParts(procGantry)
		end
	end
end

local function _buildArenaFloodlightTowers(arena: Folder): ()
	for _, entry in ipairs(_arenaFloodlights) do
		_cancelFloodlightTweens(entry)
	end
	table.clear(_arenaFloodlights)
	local outerRadius = 125.5
	local baseY = TitanConfig.DOCK_HEIGHT
	local mastHeight = 34
	local legOffset = 1.9
	local darkSteel = Color3.fromRGB(40, 46, 56)
	local midSteel = Color3.fromRGB(64, 72, 84)
	local idleColor = Color3.fromRGB(255, 240, 210)

	for i = 1, 4 do
		local ang = ((i - 0.5) / 4) * math.pi * 2
		local cosA = math.cos(ang)
		local sinA = math.sin(ang)
		local basePos = Vector3.new(cosA * outerRadius, baseY, sinA * outerRadius)
		local baseCF = CFrame.lookAt(basePos, Vector3.new(0, baseY, 0))

		local towerModel = Instance.new("Model")
		towerModel.Name = "ArenaFloodlightTower_" .. tostring(i)
		towerModel.Parent = arena

		local procTower = Instance.new("Model")
		procTower.Name = "ProceduralArenaFloodlightTower"
		procTower.Parent = towerModel

		-- Schwerer Fundament-Sockel an der äußeren Pit-Rim-Ecke
		_makePart({
			name = "LatticeTowerBase",
			size = Vector3.new(6.4, 1.3, 6.4),
			cf = baseCF * CFrame.new(0, 0.65, 0),
			color = darkSteel,
			material = Enum.Material.DiamondPlate,
			parent = procTower,
		})

		-- 4 vertikale Stahl-Gittermast-Beine
		for _, legCorner in ipairs({
			Vector3.new(-legOffset, mastHeight * 0.5 + 1.0, -legOffset),
			Vector3.new(legOffset, mastHeight * 0.5 + 1.0, -legOffset),
			Vector3.new(-legOffset, mastHeight * 0.5 + 1.0, legOffset),
			Vector3.new(legOffset, mastHeight * 0.5 + 1.0, legOffset),
		}) do
			_makePart({
				name = "LatticeMastLeg",
				size = Vector3.new(0.65, mastHeight, 0.65),
				cf = baseCF * CFrame.new(legCorner),
				color = midSteel,
				material = Enum.Material.Metal,
				parent = procTower,
			})
		end

		-- Horizontale Gitter-Ringe & Kreuzstreben über die gesamte Masthöhe
		for bayIdx = 1, 5 do
			local bayY = bayIdx * 6.0 + 0.5
			for _, sideOff in ipairs({ -legOffset, legOffset }) do
				local hBarX = _makePart({
					name = "LatticeCrossBarX_" .. tostring(bayIdx),
					size = Vector3.new(legOffset * 2 + 0.4, 0.35, 0.35),
					cf = baseCF * CFrame.new(0, bayY, sideOff),
					color = darkSteel,
					material = Enum.Material.Metal,
					parent = procTower,
					canCollide = false,
				})
				hBarX.CanQuery = false

				local hBarZ = _makePart({
					name = "LatticeCrossBarZ_" .. tostring(bayIdx),
					size = Vector3.new(0.35, 0.35, legOffset * 2 + 0.4),
					cf = baseCF * CFrame.new(sideOff, bayY, 0),
					color = darkSteel,
					material = Enum.Material.Metal,
					parent = procTower,
					canCollide = false,
				})
				hBarZ.CanQuery = false
			end
		end

		-- Mastkopf-Plattform
		_makePart({
			name = "MastHeadPlatform",
			size = Vector3.new(5.6, 0.7, 5.6),
			cf = baseCF * CFrame.new(0, mastHeight + 1.15, 0),
			color = darkSteel,
			material = Enum.Material.DiamondPlate,
			parent = procTower,
		})

		-- Schräges Scheinwerfergehäuse Richtung Arena-Zentrum
		local headWorldPos = (baseCF * CFrame.new(0, mastHeight + 3.1, -1.6)).Position
		local headCF = CFrame.lookAt(headWorldPos, TitanConfig.PIT_CENTER)

		local housing = _makePart({
			name = "FloodlightHousing",
			size = Vector3.new(8.2, 3.8, 2.4),
			cf = headCF * CFrame.new(0, 0, 1.35),
			color = darkSteel,
			material = Enum.Material.Metal,
			parent = procTower,
			canCollide = false,
		})
		housing.CanQuery = false

		local emitterLens = _makePart({
			name = "FloodlightEmitter",
			size = Vector3.new(7.2, 2.8, 0.45),
			cf = headCF,
			color = idleColor,
			material = Enum.Material.Neon,
			parent = procTower,
			canCollide = false,
			transparency = 0.1,
		})
		emitterLens.CanQuery = false

		local spotLight = Instance.new("SpotLight")
		spotLight.Name = "ArenaFloodSpotLight"
		spotLight.Face = Enum.NormalId.Front
		spotLight.Color = idleColor
		spotLight.Range = 140
		spotLight.Brightness = 3.2
		spotLight.Angle = 58
		spotLight.Shadows = true
		spotLight.Parent = emitterLens

		table.insert(_arenaFloodlights, {
			headPart = emitterLens,
			baseCFrame = headCF,
			spotLight = spotLight,
			lensPart = emitterLens,
			headTween = nil,
			lightTween = nil,
			lensTween = nil,
		})

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.ArenaFloodlightTower, baseCF, towerModel)
		then
			_hideModelParts(procTower)
		end
	end
end

local function _buildPitMutatorBeacons(arena: Folder): ()
	table.clear(_mutatorBeaconEmitters)
	table.clear(_mutatorBeaconLights)

	local rimRadius = 103
	local rimY = TitanConfig.DOCK_HEIGHT
	local defaultColor = Color3.fromRGB(0, 228, 255)
	local steelDark = Color3.fromRGB(40, 46, 56)
	local steelMid = Color3.fromRGB(72, 80, 94)

	for idx, ang in ipairs({ 0, math.pi }) do
		local basePos = Vector3.new(math.cos(ang) * rimRadius, rimY, math.sin(ang) * rimRadius)
		local baseCF = CFrame.lookAt(basePos, Vector3.new(0, rimY, 0))

		local beaconModel = Instance.new("Model")
		beaconModel.Name = "TitanMutatorBeacon_" .. tostring(idx)
		beaconModel.Parent = arena

		local tripodVisual = Instance.new("Model")
		tripodVisual.Name = "BeaconTripodVisual"
		tripodVisual.Parent = beaconModel

		-- Metallischer 3-Bein-Stativ-Rahmen (Tripod) auf dem inneren Pit Rim
		local hubHeight = 5.4
		local hubCenter = baseCF * CFrame.new(0, hubHeight, 0)
		for legIdx = 1, 3 do
			local legAng = ((legIdx - 1) / 3) * math.pi * 2
			local footLocal = Vector3.new(math.cos(legAng) * 2.5, 0.15, math.sin(legAng) * 2.5)
			local topLocal =
				Vector3.new(math.cos(legAng) * 0.7, hubHeight - 0.3, math.sin(legAng) * 0.7)
			local footWorld = baseCF:PointToWorldSpace(footLocal)
			local topWorld = baseCF:PointToWorldSpace(topLocal)
			local legLen = (topWorld - footWorld).Magnitude

			_makePart({
				name = "TripodLeg_" .. tostring(legIdx),
				size = Vector3.new(0.55, 0.55, legLen),
				cf = CFrame.lookAt(footWorld:Lerp(topWorld, 0.5), topWorld),
				color = steelDark,
				material = Enum.Material.Metal,
				parent = tripodVisual,
			})
			_makePart({
				name = "TripodFoot_" .. tostring(legIdx),
				size = Vector3.new(1.25, 0.38, 1.25),
				cf = CFrame.new(footWorld),
				color = steelMid,
				material = Enum.Material.DiamondPlate,
				parent = tripodVisual,
			})
		end

		-- Zentrales Emitter-Gehäuse & Kragen
		_makePart({
			name = "BeaconCollar",
			size = Vector3.new(1.2, 2.8, 2.8),
			cf = hubCenter * CFrame.Angles(0, 0, math.rad(90)),
			color = steelMid,
			material = Enum.Material.DiamondPlate,
			parent = tripodVisual,
			shape = Enum.PartType.Cylinder,
		})
		_makePart({
			name = "BeaconCrownRing",
			size = Vector3.new(0.5, 3.2, 3.2),
			cf = hubCenter * CFrame.new(0, 1.0, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = steelDark,
			material = Enum.Material.Metal,
			parent = tripodVisual,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})

		-- Leuchtender Kristall- & Linsen-Emitter (wird von updateMutatorBeacons live eingefärbt)
		local lensRing = _makePart({
			name = "BeaconLensRing",
			size = Vector3.new(0.32, 2.3, 2.3),
			cf = hubCenter * CFrame.new(0, 0.75, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = defaultColor,
			material = Enum.Material.Neon,
			parent = beaconModel,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		lensRing.CanQuery = false
		table.insert(_mutatorBeaconEmitters, lensRing)

		local crystal = _makePart({
			name = "BeaconCrystal",
			size = Vector3.new(1.6, 2.6, 1.6),
			cf = hubCenter * CFrame.new(0, 2.1, 0) * CFrame.Angles(0, math.rad(45), 0),
			color = defaultColor,
			material = Enum.Material.Neon,
			parent = beaconModel,
			canCollide = false,
		})
		crystal.CanQuery = false
		table.insert(_mutatorBeaconEmitters, crystal)

		local beaconLight = Instance.new("PointLight")
		beaconLight.Name = "MutatorBeaconLight"
		beaconLight.Color = defaultColor
		beaconLight.Brightness = 2.4
		beaconLight.Range = 28
		beaconLight.Parent = crystal
		table.insert(_mutatorBeaconLights, beaconLight)

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.TitanMutatorBeacon, baseCF, beaconModel)
		then
			_hideModelParts(tripodVisual)
		end
	end
end

local function _buildPitWallConduits(arena: Folder): ()
	local conduitFolder = Instance.new("Folder")
	conduitFolder.Name = "PitWallConduits"
	conduitFolder.Parent = arena

	-- 12 gleichmäßig verteilte industrielle Wand-Rohrleitungen & Kabel-Klammern an der inneren Grubenwand (Y = 1..17)
	-- Hinweis: PitRim-Innenfläche liegt bei R = PIT_RADIUS - 1 (= 104); Rohre sitzen bündig an der Innenwand,
	-- während der Verankerungs-Sockel Richtung R = PIT_RADIUS + 1.5 in die Wand greift.
	local pipeRadius = TitanConfig.PIT_RADIUS - 1.6
	local bracketRadius = TitanConfig.PIT_RADIUS - 0.8
	local pipeHeight = 16.0
	local pipeMidY = 9.0 -- deckt Y = 1..17 ab

	local darkSteel = Color3.fromRGB(38, 43, 52)
	local midSteel = Color3.fromRGB(58, 64, 76)
	local clampBrass = Color3.fromRGB(168, 122, 54)
	local amberGlow = Color3.fromRGB(255, 166, 48)
	local cyanGlow = Color3.fromRGB(52, 218, 248)

	for i = 1, 12 do
		local ang = ((i - 0.5) / 12) * math.pi * 2
		local cosA = math.cos(ang)
		local sinA = math.sin(ang)

		local baseCenter = Vector3.new(cosA * pipeRadius, pipeMidY, sinA * pipeRadius)
		local wallCF = CFrame.lookAt(baseCenter, Vector3.new(0, pipeMidY, 0))
		local bracketCenter = Vector3.new(cosA * bracketRadius, pipeMidY, sinA * bracketRadius)
		local bracketCF = CFrame.lookAt(bracketCenter, Vector3.new(0, pipeMidY, 0))

		-- Zwillings-Druckrohre aus dunklem Stahl (vertikal Y = 1..17)
		local mainPipe = _makePart({
			name = "PitWallPipe_" .. tostring(i) .. "_A",
			size = Vector3.new(pipeHeight, 1.25, 1.25),
			cf = wallCF * CFrame.new(-1.35, 0, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = darkSteel,
			material = Enum.Material.Metal,
			parent = conduitFolder,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		mainPipe.CanQuery = false

		local auxPipe = _makePart({
			name = "PitWallPipe_" .. tostring(i) .. "_B",
			size = Vector3.new(pipeHeight, 0.9, 0.9),
			cf = wallCF * CFrame.new(1.35, 0, 0.1) * CFrame.Angles(0, 0, math.rad(90)),
			color = midSteel,
			material = Enum.Material.Metal,
			parent = conduitFolder,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		auxPipe.CanQuery = false

		-- Dezenter leuchtender Bernstein-/Cyan-Leitungsstreifen zwischen den Druckrohren
		local stripColor = if i % 2 == 1 then amberGlow else cyanGlow
		local conduitStrip = _makePart({
			name = "PitWallConduitStrip_" .. tostring(i),
			size = Vector3.new(0.24, pipeHeight - 1.2, 0.24),
			cf = wallCF * CFrame.new(0, 0, 0.18),
			color = stripColor,
			material = Enum.Material.Neon,
			parent = conduitFolder,
			canCollide = false,
			transparency = 0.16,
		})
		conduitStrip.CanQuery = false

		-- 3 horizontale geklemmte Kabel-Bügel (Y = 3.5, 9.0, 14.5)
		for cIdx, yOff in ipairs({ -5.5, 0, 5.5 }) do
			local clamp = _makePart({
				name = "PitWallClamp_" .. tostring(i) .. "_" .. tostring(cIdx),
				size = Vector3.new(4.8, 0.65, 1.8),
				cf = bracketCF * CFrame.new(0, yOff, 0),
				color = if cIdx == 2 then clampBrass else darkSteel,
				material = Enum.Material.DiamondPlate,
				parent = conduitFolder,
				canCollide = false,
			})
			clamp.CanQuery = false

			-- Horizontale Kabel-Führung über die Klammer hinaus
			local cableRun = _makePart({
				name = "PitWallCableBar_" .. tostring(i) .. "_" .. tostring(cIdx),
				size = Vector3.new(7.4, 0.28, 0.34),
				cf = wallCF * CFrame.new(0, yOff - 0.52, -0.18),
				color = midSteel,
				material = Enum.Material.Metal,
				parent = conduitFolder,
				canCollide = false,
			})
			cableRun.CanQuery = false
		end
	end
end

local function _buildPitPowerConduits(arena: Folder): ()
	table.clear(_pitPowerConduitSegments)
	table.clear(_pitPowerConduitLights)

	local pipeRadius = TitanConfig.PIT_RADIUS - 1.75
	local bracketRadius = TitanConfig.PIT_RADIUS - 0.75
	local pipeHeight = 16.5
	local pipeMidY = 9.25

	local darkSteel = Color3.fromRGB(34, 40, 48)
	local midSteel = Color3.fromRGB(58, 66, 78)
	local clampSteel = Color3.fromRGB(78, 86, 98)

	for i = 1, 8 do
		local ang = ((i - 0.5) / 8) * math.pi * 2
		local cosA = math.cos(ang)
		local sinA = math.sin(ang)

		local wallPos = Vector3.new(cosA * pipeRadius, pipeMidY, sinA * pipeRadius)
		local wallCF = CFrame.lookAt(wallPos, Vector3.new(0, pipeMidY, 0))
		local bracketPos = Vector3.new(cosA * bracketRadius, pipeMidY, sinA * bracketRadius)
		local bracketCF = CFrame.lookAt(bracketPos, Vector3.new(0, pipeMidY, 0))

		local conduitModel = Instance.new("Model")
		conduitModel.Name = "PitPowerConduit_" .. tostring(i)
		conduitModel.Parent = arena

		local procConduit = Instance.new("Model")
		procConduit.Name = "ProceduralPitPowerConduit"
		procConduit.Parent = conduitModel

		-- Schweres Stahl-Rohrbündel (Zentralrohr + 2 Begleitrohre)
		local centerPipe = _makePart({
			name = "PowerBundleMainPipe",
			size = Vector3.new(pipeHeight, 1.5, 1.5),
			cf = wallCF * CFrame.Angles(0, 0, math.rad(90)),
			color = darkSteel,
			material = Enum.Material.Metal,
			parent = procConduit,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		centerPipe.CanQuery = false

		for _, xOff in ipairs({ -1.55, 1.55 }) do
			local sidePipe = _makePart({
				name = "PowerBundleSidePipe",
				size = Vector3.new(pipeHeight, 1.0, 1.0),
				cf = wallCF * CFrame.new(xOff, 0, 0.15) * CFrame.Angles(0, 0, math.rad(90)),
				color = midSteel,
				material = Enum.Material.Metal,
				parent = procConduit,
				canCollide = false,
				shape = Enum.PartType.Cylinder,
			})
			sidePipe.CanQuery = false
		end

		-- 4 schwere Halteklammern an der Pit-Wand
		for _, yOff in ipairs({ -6.0, -2.0, 2.0, 6.0 }) do
			local clamp = _makePart({
				name = "PowerConduitClamp",
				size = Vector3.new(5.2, 0.72, 2.2),
				cf = bracketCF * CFrame.new(0, yOff, 0),
				color = clampSteel,
				material = Enum.Material.DiamondPlate,
				parent = procConduit,
				canCollide = false,
			})
			clamp.CanQuery = false
		end

		-- 3 leuchtende Neon-Energie-Segmente (Idle-Cyan -> Overheat Plasma-Orange-Rot)
		for segIdx, yOff in ipairs({ -4.0, 0, 4.0 }) do
			local segPart = _makePart({
				name = "PowerConduitEnergySegment_" .. tostring(segIdx),
				size = Vector3.new(0.45, 2.8, 0.45),
				cf = wallCF * CFrame.new(0, yOff, -0.78),
				color = PIT_IDLE_CYAN,
				material = Enum.Material.Neon,
				parent = procConduit,
				canCollide = false,
				transparency = 0.1,
			})
			segPart.CanQuery = false
			table.insert(_pitPowerConduitSegments, segPart)

			if segIdx == 2 then
				local conduitLight = Instance.new("PointLight")
				conduitLight.Name = "PowerConduitLight"
				conduitLight.Color = PIT_IDLE_CYAN
				conduitLight.Range = 18
				conduitLight.Brightness = 1.1
				conduitLight.Parent = segPart
				table.insert(_pitPowerConduitLights, conduitLight)
			end
		end

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitPowerConduit, wallCF, conduitModel) then
			_hideModelParts(procConduit)
		end
	end
end

local function _buildWorld(): ()
	_hideDefaultBaseplate()
	_buildSmoothTerrainCanyon()

	local existing = Workspace:FindFirstChild("ScrapTitanArena")
	if existing then
		existing:Destroy()
	end

	local arena = Instance.new("Folder")
	arena.Name = "ScrapTitanArena"
	arena.Parent = Workspace
	_arenaFolder = arena

	-- EBENE 1: The Deep Pit (Radius 105)
	_makePart({
		name = "PitFloor",
		size = Vector3.new(1, TitanConfig.PIT_RADIUS * 2, TitanConfig.PIT_RADIUS * 2),
		cf = CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(48, 52, 58),
		material = Enum.Material.Concrete,
		parent = arena,
		shape = Enum.PartType.Cylinder,
	})

	-- Mehrschichtige Titan Reactor Pit Base: TitanPitPedestal + PitCoolingGrate_1..4 + TitanAnchorClamp_1..4
	local pedestalCF = CFrame.new(0, 0.75, 0)
	local pedestalModel = Instance.new("Model")
	pedestalModel.Name = "TitanPitPedestal"
	pedestalModel.Parent = arena

	local procPedestal = Instance.new("Model")
	procPedestal.Name = "ProceduralTitanPitPedestal"
	procPedestal.Parent = pedestalModel

	-- Zentrales Schwerlast-Reaktordeck
	_makePart({
		name = "PitReactorDeck",
		size = Vector3.new(1.1, 56, 56),
		cf = CFrame.new(0, 1.05, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(46, 52, 60),
		material = Enum.Material.DiamondPlate,
		parent = procPedestal,
		shape = Enum.PartType.Cylinder,
	})

	-- Schwerer achteckiger Stahl-Fundamentring
	for i = 1, 8 do
		local octAng = ((i - 1) / 8) * math.pi * 2
		local octPos = Vector3.new(math.cos(octAng) * 26.5, 1.3, math.sin(octAng) * 26.5)
		local octCF = CFrame.lookAt(octPos, Vector3.new(0, 1.3, 0))
		_makePart({
			name = "PitFoundationOctRing_" .. tostring(i),
			size = Vector3.new(23.2, 1.3, 6.2),
			cf = octCF,
			color = Color3.fromRGB(58, 64, 74),
			material = Enum.Material.Metal,
			parent = procPedestal,
		})
	end

	-- Erhöhter Reaktor-Kragen + glühender Energie-Ring
	_makePart({
		name = "PitReactorCollar",
		size = Vector3.new(1.45, 36, 36),
		cf = CFrame.new(0, 1.75, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(36, 42, 50),
		material = Enum.Material.Metal,
		parent = procPedestal,
		shape = Enum.PartType.Cylinder,
	})
	for i = 1, 8 do
		local colAng = ((i - 0.5) / 8) * math.pi * 2
		local colPos = Vector3.new(math.cos(colAng) * 18.2, 2.05, math.sin(colAng) * 18.2)
		_makePart({
			name = "PitCollarGuard_" .. tostring(i),
			size = Vector3.new(12.8, 0.9, 2.2),
			cf = CFrame.lookAt(colPos, Vector3.new(0, 2.05, 0)),
			color = Color3.fromRGB(72, 78, 90),
			material = Enum.Material.DiamondPlate,
			parent = procPedestal,
		})
	end
	local reactorEnergyRing = _makePart({
		name = "PitReactorEnergyRing",
		size = Vector3.new(0.42, 33.4, 33.4),
		cf = CFrame.new(0, 2.42, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(0, 225, 255),
		material = Enum.Material.Neon,
		parent = procPedestal,
		canCollide = false,
		transparency = 0.15,
		shape = Enum.PartType.Cylinder,
	})
	reactorEnergyRing.CanQuery = false
	_makePart({
		name = "PitReactorInnerCap",
		size = Vector3.new(0.55, 29.5, 29.5),
		cf = CFrame.new(0, 2.45, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(28, 32, 40),
		material = Enum.Material.DiamondPlate,
		parent = procPedestal,
		shape = Enum.PartType.Cylinder,
	})
	local reactorLight = Instance.new("PointLight")
	reactorLight.Name = "PitReactorLight"
	reactorLight.Color = Color3.fromRGB(0, 215, 255)
	reactorLight.Range = 36
	reactorLight.Brightness = 1.6
	reactorLight.Parent = reactorEnergyRing

	if
		AssetRegistry.cloneVisual(AssetRegistry.NAMES.TitanPitPedestal, pedestalCF, pedestalModel)
	then
		_hideModelParts(procPedestal)
	end
	AssetRegistry.cloneVisual(
		AssetRegistry.NAMES.ReactorOverheatCore,
		CFrame.new(0, 0.4, 0),
		pedestalModel,
		{ anchored = true, canCollide = false }
	)

	-- 4 eingelassene glühende Plasma-/Kühlkanäle mit Stahl-Laufgittern (PitCoolingGrate_1..4)
	table.clear(_pitCoolingGrateCores)
	table.clear(_pitCoolingGrateLights)
	table.clear(_pitCoolingGrateEmitters)
	for i = 1, 4 do
		local cAng = ((i - 1) / 4) * math.pi * 2
		local cPos = Vector3.new(math.cos(cAng) * 23.0, 1.58, math.sin(cAng) * 23.0)
		local cCF = CFrame.lookAt(cPos, Vector3.new(0, 1.58, 0))

		local grateModel = Instance.new("Model")
		grateModel.Name = "PitCoolingGrate_" .. tostring(i)
		grateModel.Parent = arena

		local procGrate = Instance.new("Model")
		procGrate.Name = "ProceduralPitCoolingGrate"
		procGrate.Parent = grateModel

		_makePart({
			name = "CoolingChannelTrough",
			size = Vector3.new(6.8, 0.35, 9.6),
			cf = cCF,
			color = Color3.fromRGB(20, 24, 30),
			material = Enum.Material.Metal,
			parent = procGrate,
			canCollide = false,
		}).CanQuery =
			false

		local plasmaGlow = _makePart({
			name = "CoolingPlasmaGlow",
			size = Vector3.new(5.6, 0.18, 8.8),
			cf = cCF * CFrame.new(0, 0.08, 0),
			color = PIT_IDLE_CYAN,
			material = Enum.Material.Neon,
			parent = procGrate,
			canCollide = false,
			transparency = 0.15,
		})
		plasmaGlow.CanQuery = false
		table.insert(_pitCoolingGrateCores, plasmaGlow)

		local grateLight = Instance.new("PointLight")
		grateLight.Name = "CoolingGrateLight"
		grateLight.Color = PIT_IDLE_CYAN
		grateLight.Range = 18
		grateLight.Brightness = 1.4
		grateLight.Parent = plasmaGlow
		table.insert(_pitCoolingGrateLights, grateLight)

		local heatEmitter = Instance.new("ParticleEmitter")
		heatEmitter.Name = "CoolingHeatSteamEmitter"
		heatEmitter.EmissionDirection = Enum.NormalId.Top
		heatEmitter.Color = ColorSequence.new(PIT_IDLE_CYAN, Color3.fromRGB(160, 245, 255))
		heatEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.6, 2.0),
			NumberSequenceKeypoint.new(1, 3.2),
		})
		heatEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.7, 0.65),
			NumberSequenceKeypoint.new(1, 1),
		})
		heatEmitter.Lifetime = NumberRange.new(1.1, 1.9)
		heatEmitter.Speed = NumberRange.new(5, 11)
		heatEmitter.SpreadAngle = Vector2.new(18, 18)
		heatEmitter.Rate = 4
		heatEmitter.LightEmission = 0.8
		heatEmitter.Enabled = false
		heatEmitter.Parent = plasmaGlow
		table.insert(_pitCoolingGrateEmitters, heatEmitter)

		for barIdx = -3, 3 do
			local grateBar = _makePart({
				name = "CoolingGrateBar_" .. tostring(barIdx),
				size = Vector3.new(6.6, 0.2, 0.42),
				cf = cCF * CFrame.new(0, 0.22, barIdx * 1.25),
				color = Color3.fromRGB(68, 74, 86),
				material = Enum.Material.DiamondPlate,
				parent = procGrate,
			})
			grateBar.CanQuery = false
		end

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitCoolingGrate, cCF, grateModel) then
			_hideModelParts(procGrate)
		end
	end

	-- 4 massive Verankerungsklemmen mit Warnstreifen und warmen Amber-Bodenleuchten (TitanAnchorClamp_1..4)
	for i = 1, 4 do
		local aAng = ((i - 0.5) / 4) * math.pi * 2
		local aPos = Vector3.new(math.cos(aAng) * 29.8, 1.35, math.sin(aAng) * 29.8)
		local aCF = CFrame.lookAt(aPos, Vector3.new(0, 1.35, 0))

		local clampModel = Instance.new("Model")
		clampModel.Name = "TitanAnchorClamp_" .. tostring(i)
		clampModel.Parent = arena

		_makePart({
			name = "ClampBaseBlock",
			size = Vector3.new(6.2, 1.8, 5.4),
			cf = aCF,
			color = Color3.fromRGB(44, 50, 58),
			material = Enum.Material.Metal,
			parent = clampModel,
		})
		_makePart({
			name = "ClampJawArm",
			size = Vector3.new(3.6, 1.5, 4.4),
			cf = aCF * CFrame.new(0, 1.35, -1.3) * CFrame.Angles(math.rad(-22), 0, 0),
			color = Color3.fromRGB(66, 74, 86),
			material = Enum.Material.DiamondPlate,
			parent = clampModel,
		})
		for stripeIdx = -1, 1 do
			local isAmber = stripeIdx % 2 == 0
			_makePart({
				name = "ClampHazardStripe_" .. tostring(stripeIdx),
				size = Vector3.new(1.8, 0.32, 0.65),
				cf = aCF * CFrame.new(stripeIdx * 1.9, 0.92, -2.1),
				color = if isAmber
					then Color3.fromRGB(245, 185, 32)
					else Color3.fromRGB(24, 28, 34),
				material = Enum.Material.Metal,
				parent = clampModel,
				canCollide = false,
			}).CanQuery =
				false
		end
		local amberLens = _makePart({
			name = "ClampAmberBeacon",
			size = Vector3.new(1.4, 0.45, 0.8),
			cf = aCF * CFrame.new(0, 0.55, -2.75),
			color = Color3.fromRGB(255, 175, 55),
			material = Enum.Material.Neon,
			parent = clampModel,
			canCollide = false,
		})
		amberLens.CanQuery = false
		local clampLight = Instance.new("PointLight")
		clampLight.Name = "ClampAmberLight"
		clampLight.Color = Color3.fromRGB(255, 175, 55)
		clampLight.Range = 22
		clampLight.Brightness = 1.9
		clampLight.Parent = amberLens
	end

	-- Blast-Deck: 8 radiale Stahl-Expansionsrippen über PitFloor (zwischen Kanälen & Gerüsten)
	for i = 1, 8 do
		local ribAng = ((i - 0.5) / 8) * math.pi * 2
		local ribDir = Vector3.new(math.cos(ribAng), 0, math.sin(ribAng))
		local ribPos = ribDir * 66.5 + Vector3.new(0, 0.72, 0)
		local ribCF = CFrame.lookAt(ribPos, Vector3.new(0, 0.72, 0))
		local rib = _makePart({
			name = "PitBlastRib_" .. tostring(i),
			size = Vector3.new(2.5, 0.28, 71),
			cf = ribCF,
			color = Color3.fromRGB(70, 76, 86),
			material = Enum.Material.DiamondPlate,
			parent = arena,
			canCollide = false,
		})
		rib.CanQuery = false
		local seam = _makePart({
			name = "PitBlastRibSeam_" .. tostring(i),
			size = Vector3.new(0.45, 0.32, 70.6),
			cf = ribCF,
			color = Color3.fromRGB(32, 36, 44),
			material = Enum.Material.Metal,
			parent = arena,
			canCollide = false,
		})
		seam.CanQuery = false
	end

	-- Segmentierter Hazard-Gelb/Dunkel-Warnkragen rund um TitanPedestal (R = 31.2)
	local collarSegments = 24
	for i = 1, collarSegments do
		local cAng = ((i - 0.5) / collarSegments) * math.pi * 2
		local cPos = Vector3.new(math.cos(cAng) * 31.3, 0.88, math.sin(cAng) * 31.3)
		local isYellow = i % 2 == 1
		local seg = _makePart({
			name = "PedestalHazardCollar_" .. tostring(i),
			size = Vector3.new(7.9, 0.36, 2.5),
			cf = CFrame.lookAt(cPos, Vector3.new(0, 0.88, 0)),
			color = if isYellow then Color3.fromRGB(245, 190, 32) else Color3.fromRGB(28, 32, 38),
			material = if isYellow then Enum.Material.Metal else Enum.Material.DiamondPlate,
			parent = arena,
			canCollide = false,
		})
		seg.CanQuery = false
	end

	-- 4 versenkte Pit-Dampfgeysir-Düsen (Radius 46, Winkel pi/4, 3pi/4, 5pi/4, 7pi/4) mit Schwerlast-Kragen & Druck-Leuchtring
	table.clear(_geyserPositions)
	table.clear(_geyserGlowRings)
	for i, gAng in ipairs(STEAM_GEYSER_ANGLES) do
		local gPos = Vector3.new(
			math.cos(gAng) * STEAM_GEYSER_RADIUS,
			STEAM_GEYSER_Y,
			math.sin(gAng) * STEAM_GEYSER_RADIUS
		)
		table.insert(_geyserPositions, gPos)

		local gCenter = Vector3.new(gPos.X, 0.78, gPos.Z)
		local gCF = CFrame.lookAt(gCenter, Vector3.new(0, 0.78, 0))

		local ventWell = _makePart({
			name = "PitSteamGrate_" .. tostring(i),
			size = Vector3.new(6.2, 0.18, 6.2),
			cf = gCF,
			color = Color3.fromRGB(20, 24, 30),
			material = Enum.Material.Metal,
			parent = arena,
			canCollide = false,
		})
		ventWell.CanQuery = false
		ventWell:SetAttribute("GeyserIndex", i)

		for barIdx = -2, 2 do
			local grateBar = _makePart({
				name = "SteamGrateBar_" .. tostring(i) .. "_" .. tostring(barIdx),
				size = Vector3.new(6.4, 0.24, 0.42),
				cf = gCF * CFrame.new(0, 0.08, barIdx * 1.15),
				color = Color3.fromRGB(64, 70, 80),
				material = Enum.Material.DiamondPlate,
				parent = arena,
				canCollide = false,
			})
			grateBar.CanQuery = false
		end

		-- Schwerlast-Industrie-Düsenkragen (GeyserNozzleRing_1..4) auf exakter Geysir-Position (Y = 1.2)
		local nozzleRing = _makePart({
			name = "GeyserNozzleRing_" .. tostring(i),
			size = Vector3.new(0.75, 8.2, 8.2),
			cf = CFrame.new(gPos) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(48, 54, 64),
			material = Enum.Material.DiamondPlate,
			parent = arena,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		nozzleRing.CanQuery = false
		nozzleRing:SetAttribute("GeyserIndex", i)

		local nozzleCollarModel = Instance.new("Model")
		nozzleCollarModel.Name = "GeyserNozzleCollar_" .. tostring(i)
		nozzleCollarModel.Parent = arena

		-- 8 abgeschrägte Stahl-Düsenklammern rund um den Kragen für industrielles Profil
		for lugIdx = 1, 8 do
			local lugAng = ((lugIdx - 1) / 8) * math.pi * 2
			local lugPos = gPos
				+ Vector3.new(math.cos(lugAng) * 3.85, 0.12, math.sin(lugAng) * 3.85)
			local lugCF = CFrame.lookAt(lugPos, Vector3.new(gPos.X, lugPos.Y + 0.12, gPos.Z))
				* CFrame.Angles(math.rad(-18), 0, 0)
			local lug = _makePart({
				name = "NozzleBevelLug_" .. tostring(lugIdx),
				size = Vector3.new(1.35, 0.85, 0.95),
				cf = lugCF,
				color = if lugIdx % 2 == 0
					then Color3.fromRGB(196, 138, 48)
					else Color3.fromRGB(62, 68, 78),
				material = Enum.Material.Metal,
				parent = nozzleCollarModel,
				canCollide = false,
			})
			lug.CanQuery = false
		end

		-- Leuchtender Neon-Druckindikator-Ring (GeyserGlowRing_1..4 — Amber bei Telegraph, Cyan-Weiß bei Eruption)
		local glowRing = _makePart({
			name = "GeyserGlowRing_" .. tostring(i),
			size = Vector3.new(0.26, 7.2, 7.2),
			cf = CFrame.new(gPos + Vector3.new(0, 0.32, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(72, 185, 220),
			material = Enum.Material.Neon,
			parent = arena,
			canCollide = false,
			transparency = 0.25,
			shape = Enum.PartType.Cylinder,
		})
		glowRing.CanQuery = false
		glowRing:SetAttribute("GeyserIndex", i)
		_geyserGlowRings[i] = glowRing

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.SteamGeyserNozzle,
				CFrame.new(gPos),
				arena
			)
		then
			nozzleRing.Transparency = 1
			_hideModelParts(nozzleCollarModel)
		end

		local steam = Instance.new("ParticleEmitter")
		steam.Name = "PitSteamEmitter"
		steam.Color =
			ColorSequence.new(Color3.fromRGB(210, 220, 230), Color3.fromRGB(155, 165, 175))
		steam.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.3),
			NumberSequenceKeypoint.new(0.5, 3.0),
			NumberSequenceKeypoint.new(1, 4.8),
		})
		steam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.45, 0.82),
			NumberSequenceKeypoint.new(1, 1),
		})
		steam.Lifetime = NumberRange.new(2, 3.5)
		steam.Rate = 6
		steam.Speed = NumberRange.new(3.5, 6.0)
		steam.SpreadAngle = Vector2.new(14, 14)
		steam.EmissionDirection = Enum.NormalId.Top
		steam.LightEmission = 0.08
		steam.Parent = ventWell

		-- Schwebender Aerial Booster Guide Ring über jedem Dampf-Geysir (R = 46, Y = 18)
		local ringPos = Vector3.new(
			math.cos(gAng) * STEAM_GEYSER_RADIUS,
			18,
			math.sin(gAng) * STEAM_GEYSER_RADIUS
		)
		local ringCF = CFrame.lookAt(ringPos, Vector3.new(0, 18, 0))
		local boosterModel = Instance.new("Model")
		boosterModel.Name = "AerialBoosterRing_" .. tostring(i)
		boosterModel.Parent = arena

		local boosterProcedural = Instance.new("Model")
		boosterProcedural.Name = "ProceduralRing"
		boosterProcedural.Parent = boosterModel

		local ringRadius = 4.6
		for seg = 1, 8 do
			local segAng = ((seg - 1) / 8) * math.pi * 2
			local segCF = ringCF
				* CFrame.new(math.cos(segAng) * ringRadius, 0, math.sin(segAng) * ringRadius)
				* CFrame.Angles(0, -segAng, 0)
			local segPart = _makePart({
				name = "BoosterFrameSeg_" .. tostring(seg),
				size = Vector3.new(0.65, 0.55, 3.8),
				cf = segCF,
				color = Color3.fromRGB(40, 46, 56),
				material = Enum.Material.Metal,
				parent = boosterProcedural,
				canCollide = false,
			})
			segPart.CanQuery = false
		end

		local finParts: { { part: BasePart, baseColor: Color3 } } = {}
		for fin = 1, 4 do
			local finAng = ((fin - 1) / 4) * math.pi * 2 + (math.pi * 0.25)
			local isCyan = (fin % 2 == 1)
			local baseColor = if isCyan
				then Color3.fromRGB(65, 225, 255)
				else Color3.fromRGB(255, 175, 55)
			local finCF = ringCF
				* CFrame.new(
					math.cos(finAng) * (ringRadius + 0.55),
					0.35,
					math.sin(finAng) * (ringRadius + 0.55)
				)
				* CFrame.Angles(0, -finAng, math.rad(20))
			local finPart = _makePart({
				name = "BoosterGuideFin_" .. tostring(fin),
				size = Vector3.new(1.4, 0.24, 0.9),
				cf = finCF,
				color = baseColor,
				material = Enum.Material.Neon,
				parent = boosterProcedural,
				canCollide = false,
			})
			finPart.CanQuery = false
			table.insert(finParts, { part = finPart, baseColor = baseColor })
		end

		local ringTrigger = _makePart({
			name = "BoosterRingTrigger",
			size = Vector3.new(ringRadius * 2.1, ringRadius * 2.1, 3.2),
			cf = ringCF,
			color = Color3.fromRGB(65, 225, 255),
			material = Enum.Material.SmoothPlastic,
			parent = boosterModel,
			canCollide = false,
			transparency = 1,
		})
		ringTrigger.CanTouch = true
		ringTrigger.CanQuery = false

		ringTrigger.Touched:Connect(function(hit: BasePart)
			local char = hit.Parent
			if not char or not char:IsA("Model") then
				return
			end
			local player = Players:GetPlayerFromCharacter(char)
			if not player then
				return
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not hum or hum.Health <= 0 or not hrp or not hrp:IsA("BasePart") then
				return
			end

			local now = os.clock()
			local airborneUntil = player:GetAttribute("AirborneBoostUntil")
			local isAirborne = hum.FloorMaterial == Enum.Material.Air
				or (typeof(airborneUntil) == "number" and airborneUntil > now)
			if not isAirborne then
				return
			end

			if _boosterRingDebounce[player] and now - _boosterRingDebounce[player] < 1.0 then
				return
			end
			_boosterRingDebounce[player] = now

			local toTitan = Vector3.new(0, 18, 0) - hrp.Position
			local forwardDir = if toTitan.Magnitude > 0.1
				then toTitan.Unit
				else Vector3.new(0, 0, -1)
			local boostVel = Vector3.new(0, 14, 0) + forwardDir * 46

			local att = Instance.new("Attachment")
			att.Parent = hrp
			local lv = Instance.new("LinearVelocity")
			lv.Attachment0 = att
			lv.MaxForce = math.huge
			lv.VectorVelocity = boostVel
			lv.Parent = hrp
			task.delay(0.12, function()
				if lv.Parent then
					lv:Destroy()
				end
				if att.Parent then
					att:Destroy()
				end
			end)

			for _, entry in ipairs(finParts) do
				if entry.part.Parent then
					entry.part.Color = Color3.fromRGB(220, 255, 255)
				end
			end
			task.delay(0.22, function()
				for _, entry in ipairs(finParts) do
					if entry.part.Parent then
						entry.part.Color = entry.baseColor
					end
				end
			end)

			if _aerialBoosterRingHandler then
				_aerialBoosterRingHandler(player, ringTrigger)
			end
		end)

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.AerialBoosterRing,
				ringCF,
				boosterModel,
				{ anchored = true, canCollide = false }
			)
		then
			_hideModelParts(boosterProcedural)
		end

		AssetRegistry.cloneVisual(
			AssetRegistry.NAMES.AerialComboBeacon,
			ringCF * CFrame.new(0, 2.2, 0),
			boosterModel,
			{ anchored = true, canCollide = false }
		)

		-- Industrieller Stützpylon direkt unter AerialBoosterRing_1..4 (straddelt den Geysir)
		local pylonModel = Instance.new("Model")
		pylonModel.Name = "PitAerialRingPylon_" .. tostring(i)
		pylonModel.Parent = arena

		local procPylon = Instance.new("Model")
		procPylon.Name = "ProceduralPitAerialRingPylon"
		procPylon.Parent = pylonModel

		local pylonCF = CFrame.lookAt(Vector3.new(gPos.X, 0, gPos.Z), Vector3.new(0, 0, 0))
		for _, sideSign in ipairs({ -1, 1 }) do
			_makePart({
				name = "PylonFoot_" .. tostring(sideSign),
				size = Vector3.new(2.2, 0.7, 2.6),
				cf = pylonCF * CFrame.new(sideSign * 4.8, 0.35, 0),
				color = Color3.fromRGB(32, 36, 44),
				material = Enum.Material.DiamondPlate,
				parent = procPylon,
			})
			_makePart({
				name = "PylonColumn_" .. tostring(sideSign),
				size = Vector3.new(1.1, 13.6, 1.3),
				cf = pylonCF * CFrame.new(sideSign * 4.8, 7.1, 0),
				color = Color3.fromRGB(52, 58, 68),
				material = Enum.Material.Metal,
				parent = procPylon,
			})
			local neonStrip = _makePart({
				name = "PylonBeaconStrip_" .. tostring(sideSign),
				size = Vector3.new(0.24, 9.5, 0.28),
				cf = pylonCF * CFrame.new(sideSign * 4.2, 7.1, 0),
				color = Color3.fromRGB(0, 215, 255),
				material = Enum.Material.Neon,
				parent = procPylon,
				canCollide = false,
			})
			neonStrip.CanQuery = false
		end
		_makePart({
			name = "PylonCrossBrace",
			size = Vector3.new(10.6, 0.9, 1.4),
			cf = pylonCF * CFrame.new(0, 13.5, 0),
			color = Color3.fromRGB(38, 44, 54),
			material = Enum.Material.Metal,
			parent = procPylon,
			canCollide = false,
		})

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.PitAerialRingPylon,
				pylonCF,
				pylonModel,
				{ anchored = true, canCollide = false }
			)
		then
			_hideModelParts(procPylon)
		end
	end

	-- 4 leuchtende Schlacke-/Säure-Kanäle + Stahl-Brücken
	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		_makePart({
			name = "SlagChannel_" .. tostring(i),
			size = Vector3.new(6, 0.3, 62),
			cf = CFrame.lookAt(dir * 64 + Vector3.new(0, 0.65, 0), Vector3.new(0, 0.65, 0)),
			color = Color3.fromRGB(95, 235, 70),
			material = Enum.Material.Neon,
			parent = arena,
			canCollide = false,
		})
		_makePart({
			name = "ChannelGrate_" .. tostring(i),
			size = Vector3.new(9, 0.5, 10),
			cf = CFrame.lookAt(dir * 60 + Vector3.new(0, 1.1, 0), Vector3.new(0, 1.1, 0)),
			color = Color3.fromRGB(115, 122, 130),
			material = Enum.Material.DiamondPlate,
			parent = arena,
		})
	end

	-- 4 Kletter-Gerüste (NE, NW, SE, SW)
	for i = 1, 4 do
		local diagAngle = ((i - 1) * 0.5 + 0.25) * math.pi
		_buildScaffolding(arena, diagAngle, i)
	end

	-- 4 Jump Pads (N, S, O, W)
	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		_buildJumpPad(arena, Vector3.new(math.cos(ang) * 38, 1.1, math.sin(ang) * 38), i)
	end

	-- Dynamisch steigender Säure-Pegel
	_acidY = TitanConfig.ACID_MIN_Y
	_acidRising = false
	_acidPart = _makePart({
		name = "AcidSurface",
		size = Vector3.new(0.8, TitanConfig.PIT_RADIUS * 1.98, TitanConfig.PIT_RADIUS * 1.98),
		cf = CFrame.new(0, _acidY, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(90, 255, 75),
		material = Enum.Material.Neon,
		parent = arena,
		canCollide = false,
		transparency = 0.42,
		shape = Enum.PartType.Cylinder,
	})

	-- EBENE 2: The Industrial Rim (Y = 18) + 24 Segmente + Lichtmasten + 4 Ziplines + 4 breite Rampen
	local rimSegments = 24
	for i = 1, rimSegments do
		local ang = ((i - 0.5) / rimSegments) * math.pi * 2
		local pos = Vector3.new(
			math.cos(ang) * (TitanConfig.PIT_RADIUS + 11),
			TitanConfig.DOCK_HEIGHT * 0.5,
			math.sin(ang) * (TitanConfig.PIT_RADIUS + 11)
		)
		_makePart({
			name = "PitRim_" .. tostring(i),
			size = Vector3.new(32, TitanConfig.DOCK_HEIGHT, 24),
			cf = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0)),
			color = Color3.fromRGB(64, 68, 76),
			material = Enum.Material.Slate,
			parent = arena,
		})
	end

	local rampLength = 48
	local rampSlopeAngle = math.atan2(TitanConfig.DOCK_HEIGHT, rampLength)
	local rampHypotenuse =
		math.sqrt(rampLength * rampLength + TitanConfig.DOCK_HEIGHT * TitanConfig.DOCK_HEIGHT)
	local rampSteel = Color3.fromRGB(115, 122, 132)
	local rampRailSteel = Color3.fromRGB(48, 54, 64)
	local hazardYellow = Color3.fromRGB(245, 190, 35)
	local hazardBlack = Color3.fromRGB(28, 30, 36)
	local rampCyan = Color3.fromRGB(0, 225, 255)

	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		local pos = dir * (TitanConfig.PIT_RADIUS - 12)
			+ Vector3.new(0, TitanConfig.DOCK_HEIGHT * 0.5, 0)
		local rampCF = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
		local slopeCF = rampCF * CFrame.Angles(-rampSlopeAngle, 0, 0)

		local rampModel = Instance.new("Model")
		rampModel.Name = "PitEntryRamp_" .. tostring(i)
		rampModel.Parent = arena

		local procRamp = Instance.new("Model")
		procRamp.Name = "ProceduralPitEntryRamp"
		procRamp.Parent = rampModel

		-- Geriffelter Stahl-Laufsteg (CanCollide = true)
		local rampDeck = Instance.new("WedgePart")
		rampDeck.Name = "RampDeck"
		rampDeck.Size = Vector3.new(18, TitanConfig.DOCK_HEIGHT, rampLength)
		rampDeck.CFrame = rampCF
		rampDeck.Anchored = true
		rampDeck.CanCollide = true
		rampDeck.Material = Enum.Material.DiamondPlate
		rampDeck.Color = rampSteel
		rampDeck.Parent = procRamp

		-- Beidseitige Leitplanken mit gelb-schwarzen Warnkanten + eingelassenen Cyan-Neon-Leitstreifen
		for sideIdx, sideSign in ipairs({ -1, 1 }) do
			local railX = sideSign * 8.65
			local railTop = _makePart({
				name = "RampGuardRail_" .. tostring(sideIdx),
				size = Vector3.new(0.45, 0.35, rampHypotenuse),
				cf = slopeCF * CFrame.new(railX, 2.2, 0),
				color = rampRailSteel,
				material = Enum.Material.Metal,
				parent = procRamp,
			})
			railTop.CanQuery = false

			-- Gelb-schwarze Warnkanten entlang der Rampenseite
			local segCount = 6
			local segLen = rampHypotenuse / segCount
			for segIdx = 1, segCount do
				local zOff = -rampHypotenuse * 0.5 + (segIdx - 0.5) * segLen
				local curb = _makePart({
					name = string.format("RampHazardCurb_%d_%d", sideIdx, segIdx),
					size = Vector3.new(0.55, 0.45, segLen - 0.12),
					cf = slopeCF * CFrame.new(railX, 0.25, zOff),
					color = if segIdx % 2 == 1 then hazardYellow else hazardBlack,
					material = Enum.Material.Metal,
					parent = procRamp,
					canCollide = false,
				})
				curb.CanQuery = false
			end

			-- Stützpfosten der Leitplanke
			for postIdx = 0, 4 do
				local zOff = -rampHypotenuse * 0.45 + postIdx * (rampHypotenuse * 0.225)
				local post = _makePart({
					name = string.format("RampRailPost_%d_%d", sideIdx, postIdx),
					size = Vector3.new(0.38, 2.1, 0.38),
					cf = slopeCF * CFrame.new(railX, 1.1, zOff),
					color = rampRailSteel,
					material = Enum.Material.Metal,
					parent = procRamp,
					canCollide = false,
				})
				post.CanQuery = false
			end

			-- Eingelassener Cyan-Neon-Leitstreifen (CanCollide = false)
			local strip = _makePart({
				name = "RampCyanGuideStrip_" .. tostring(sideIdx),
				size = Vector3.new(0.32, 0.14, rampHypotenuse - 1.5),
				cf = slopeCF * CFrame.new(sideSign * 7.6, 0.08, 0),
				color = rampCyan,
				material = Enum.Material.Neon,
				parent = procRamp,
				canCollide = false,
			})
			strip.CanQuery = false
		end

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitEntryRamp, rampCF, rampModel) then
			_hideModelParts(procRamp)
			rampDeck.CanCollide = true
		end

		_buildZipline(arena, ang + math.pi * 0.25, i)
	end

	-- 4 erhöhte Pit-Flutlichtmasten am inneren Rim (R = 88, Y = 34, gerichtet auf PIT_CENTER)
	_buildPitFloodlightTowers(arena)

	-- 4 hohe Arena-Flutlicht-Gittermasten an den 4 diagonalen äußeren Ecken des Pit-Rands
	_buildArenaFloodlightTowers(arena)

	-- 2 industrielle Titan-Mutator-Beacons am inneren Pit Rim (R = 103, Winkel 0 & pi)
	_buildPitMutatorBeacons(arena)

	-- 12 vertikale Industrie-Rohrleitungen, Kabel-Klammern & Leuchtstreifen an den inneren Grubenwänden
	_buildPitWallConduits(arena)

	-- 8 vertikale Industrial Pit Power Conduits an der inneren Pit-Wand
	_buildPitPowerConduits(arena)

	-- 12 Verbindungsbrücken zwischen den Docks auf Y=18
	for i = 1, TitanConfig.DOCK_COUNT do
		local a1 = TitanConfig.dockAngle(i)
		local a2 = (i / TitanConfig.DOCK_COUNT) * math.pi * 2
		local p1 = Vector3.new(
			math.cos(a1) * TitanConfig.DOCK_RADIUS,
			TitanConfig.DOCK_HEIGHT - 0.5,
			math.sin(a1) * TitanConfig.DOCK_RADIUS
		)
		local p2 = Vector3.new(
			math.cos(a2) * TitanConfig.DOCK_RADIUS,
			TitanConfig.DOCK_HEIGHT - 0.5,
			math.sin(a2) * TitanConfig.DOCK_RADIUS
		)
		_makePart({
			name = "DockBridge_" .. tostring(i),
			size = Vector3.new(7, 0.8, (p2 - p1).Magnitude - 14),
			cf = CFrame.lookAt(p1:Lerp(p2, 0.5), p2),
			color = Color3.fromRGB(92, 98, 108),
			material = Enum.Material.Metal,
			parent = arena,
		})
	end

	-- 4 Schwerlast-Verbindungsbrücken zwischen Dock-Ring & Arena-Sektoren + 4 Überkopf-Kabelbrücken über Pit-Zugängen
	_buildDockBridgeSpans(arena)
	_buildOverheadCableGantries(arena)

	-- TitanCoreExtractionPod an jedem Spieler-Dock-Smelter (1..DOCK_COUNT)
	table.clear(_coreExtractionPods)
	for dockIdx = 1, TitanConfig.DOCK_COUNT do
		local dAngle = TitanConfig.dockAngle(dockIdx)
		local dPos = Vector3.new(
			math.cos(dAngle) * TitanConfig.DOCK_RADIUS,
			TitanConfig.DOCK_HEIGHT - 0.5,
			math.sin(dAngle) * TitanConfig.DOCK_RADIUS
		)
		local dockCF = CFrame.lookAt(dPos, Vector3.new(0, dPos.Y, 0))
		local podCF = dockCF * CFrame.new(-7.4, 0.7, -9.4)

		local podModel = Instance.new("Model")
		podModel.Name = "TitanCoreExtractionPod_" .. tostring(dockIdx)
		podModel.Parent = arena

		local procPod = Instance.new("Model")
		procPod.Name = "ProceduralTitanCoreExtractionPod"
		procPod.Parent = podModel

		_makePart({
			name = "PodBasePlinth",
			size = Vector3.new(3.2, 0.45, 3.2),
			cf = podCF * CFrame.new(0, 0.225, 0),
			color = Color3.fromRGB(32, 36, 44),
			material = Enum.Material.DiamondPlate,
			parent = procPod,
		})
		_makePart({
			name = "PodChamberCore",
			size = Vector3.new(1.8, 3.4, 1.8),
			cf = podCF * CFrame.new(0, 2.15, 0),
			color = Color3.fromRGB(28, 36, 48),
			material = Enum.Material.Metal,
			parent = procPod,
		})
		_makePart({
			name = "PodTopCap",
			size = Vector3.new(2.6, 0.4, 2.6),
			cf = podCF * CFrame.new(0, 4.05, 0),
			color = Color3.fromRGB(38, 44, 54),
			material = Enum.Material.Metal,
			parent = procPod,
		})

		local podRings: { BasePart } = {}
		local podBaseColors: { Color3 } = {}
		for ringIdx = 1, 3 do
			local ringColor = if ringIdx == 2 then POD_IDLE_RING_GOLD else POD_IDLE_RING_CYAN
			local ringPart = _makePart({
				name = "PodEmissiveRing_" .. tostring(ringIdx),
				size = Vector3.new(2.25, 0.24, 2.25),
				cf = podCF * CFrame.new(0, 0.2 + ringIdx * 1.0, 0),
				color = ringColor,
				material = Enum.Material.Neon,
				parent = procPod,
				canCollide = false,
			})
			ringPart.CanQuery = false
			table.insert(podRings, ringPart)
			table.insert(podBaseColors, ringColor)
		end

		local podLightAnchor = _makePart({
			name = "PodLightAnchor",
			size = Vector3.new(0.4, 0.4, 0.4),
			cf = podCF * CFrame.new(0, 2.4, 0),
			color = POD_IDLE_RING_CYAN,
			material = Enum.Material.SmoothPlastic,
			parent = podModel,
			canCollide = false,
			transparency = 1,
		})
		podLightAnchor.CanQuery = false

		local podLight = Instance.new("PointLight")
		podLight.Name = "PodPulseLight"
		podLight.Color = POD_IDLE_RING_CYAN
		podLight.Brightness = 1.4
		podLight.Range = 14
		podLight.Parent = podLightAnchor

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.TitanCoreExtractionPod, podCF, podModel)
		then
			_hideModelParts(procPod)
		end

		_coreExtractionPods[dockIdx] = {
			dockIndex = dockIdx,
			rings = podRings,
			baseColors = podBaseColors,
			light = podLight,
			token = 0,
		}
	end

	-- Overhaul 40: DockDroneLandingPad an jedem Spieler-Dock (1..DOCK_COUNT)
	table.clear(_droneLandingPadPositions)
	for dockIdx = 1, TitanConfig.DOCK_COUNT do
		local dAngle = TitanConfig.dockAngle(dockIdx)
		local dPos = Vector3.new(
			math.cos(dAngle) * TitanConfig.DOCK_RADIUS,
			TitanConfig.DOCK_HEIGHT - 0.5,
			math.sin(dAngle) * TitanConfig.DOCK_RADIUS
		)
		local dockCF = CFrame.lookAt(dPos, Vector3.new(0, dPos.Y, 0))
		local padCF = dockCF * CFrame.new(7.4, 0.7, -9.4)

		local padModel = Instance.new("Model")
		padModel.Name = "DockDroneLandingPad_" .. tostring(dockIdx)
		padModel.Parent = arena

		local procPad = Instance.new("Model")
		procPad.Name = "ProceduralDockDroneLandingPad"
		procPad.Parent = padModel

		_makePart({
			name = "DronePadBase",
			size = Vector3.new(4.2, 0.4, 4.2),
			cf = padCF * CFrame.new(0, 0.2, 0),
			color = Color3.fromRGB(40, 46, 56),
			material = Enum.Material.DiamondPlate,
			parent = procPad,
		})
		local padRing = _makePart({
			name = "DronePadBeaconRing",
			size = Vector3.new(0.18, 3.0, 3.0),
			cf = padCF * CFrame.new(0, 0.42, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(0, 235, 255),
			material = Enum.Material.Neon,
			parent = procPad,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		padRing.CanQuery = false
		local padLight = Instance.new("PointLight")
		padLight.Name = "DronePadLight"
		padLight.Color = Color3.fromRGB(0, 235, 255)
		padLight.Brightness = 1.15
		padLight.Range = 12
		padLight.Parent = padRing

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.DockDroneLandingPad, padCF, padModel) then
			_hideModelParts(procPad)
		end

		table.insert(_droneLandingPadPositions, padCF.Position + Vector3.new(0, 1.4, 0))

		-- Overhaul 43: DockScrapConveyorChute_1..12 an jedem Spieler-Dock
		local chuteCF = dockCF * CFrame.new(-7.4, 0.7, -9.4)
		local chuteModel = Instance.new("Model")
		chuteModel.Name = "DockScrapConveyorChute_" .. tostring(dockIdx)
		chuteModel.Parent = arena

		local procChute = Instance.new("Model")
		procChute.Name = "ProceduralDockScrapConveyorChute"
		procChute.Parent = chuteModel

		_makePart({
			name = "ConveyorChuteBase",
			size = Vector3.new(3.6, 0.6, 5.4),
			cf = chuteCF * CFrame.new(0, 0.3, 0),
			color = Color3.fromRGB(40, 46, 56),
			material = Enum.Material.DiamondPlate,
			parent = procChute,
		})
		_makePart({
			name = "ConveyorChuteBed",
			size = Vector3.new(2.8, 0.35, 5.0),
			cf = chuteCF * CFrame.new(0, 0.9, 0) * CFrame.Angles(math.rad(-10), 0, 0),
			color = Color3.fromRGB(24, 28, 34),
			material = Enum.Material.Metal,
			parent = procChute,
		})
		for _, railX in ipairs({ -1.55, 1.55 }) do
			_makePart({
				name = "ConveyorChuteRail",
				size = Vector3.new(0.28, 0.65, 5.1),
				cf = chuteCF * CFrame.new(railX, 1.15, 0) * CFrame.Angles(math.rad(-10), 0, 0),
				color = Color3.fromRGB(215, 145, 35),
				material = Enum.Material.Metal,
				parent = procChute,
			})
		end
		local chuteStrip = _makePart({
			name = "ConveyorChuteNeonStrip",
			size = Vector3.new(0.22, 0.12, 4.6),
			cf = chuteCF * CFrame.new(0, 1.12, 0) * CFrame.Angles(math.rad(-10), 0, 0),
			color = Color3.fromRGB(0, 225, 255),
			material = Enum.Material.Neon,
			parent = procChute,
			canCollide = false,
		})
		chuteStrip.CanQuery = false

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.DockScrapConveyorChute,
				chuteCF,
				chuteModel
			)
		then
			_hideModelParts(procChute)
		end
	end

	-- Overhaul 38: TitanOverloadShieldGen_1..3 symmetrisch um den Grubenrand
	table.clear(_shieldGenerators)
	for genIdx = 1, 3 do
		local genAngle = ((genIdx - 1) / 3) * math.pi * 2 + math.rad(30)
		local genPos = Vector3.new(
			math.cos(genAngle) * 103.5,
			TitanConfig.DOCK_HEIGHT,
			math.sin(genAngle) * 103.5
		)
		local genCF = CFrame.lookAt(genPos, Vector3.new(0, TitanConfig.DOCK_HEIGHT, 0))

		local genModel = Instance.new("Model")
		genModel.Name = "TitanOverloadShieldGen_" .. tostring(genIdx)
		genModel.Parent = arena

		local procGen = Instance.new("Model")
		procGen.Name = "ProceduralTitanOverloadShieldGen"
		procGen.Parent = genModel

		_makePart({
			name = "ShieldGenPlinth",
			size = Vector3.new(4.4, 0.7, 4.4),
			cf = genCF * CFrame.new(0, 0.35, 0),
			color = Color3.fromRGB(34, 38, 46),
			material = Enum.Material.DiamondPlate,
			parent = procGen,
		})
		for legIdx = 1, 3 do
			local legAng = ((legIdx - 1) / 3) * math.pi * 2
			_makePart({
				name = "ShieldGenLeg_" .. tostring(legIdx),
				size = Vector3.new(0.8, 3.8, 1.1),
				cf = genCF
					* CFrame.Angles(0, legAng, 0)
					* CFrame.new(0, 2.2, 1.4)
					* CFrame.Angles(math.rad(-18), 0, 0),
				color = Color3.fromRGB(54, 60, 72),
				material = Enum.Material.Metal,
				parent = procGen,
			})
		end
		local genCore = _makePart({
			name = "ShieldGenCore",
			size = Vector3.new(1.8, 3.4, 1.8),
			cf = genCF * CFrame.new(0, 3.2, 0),
			color = SHIELD_GEN_BROKEN_COLOR,
			material = Enum.Material.Neon,
			parent = procGen,
			canCollide = false,
		})
		genCore.CanQuery = false
		local genCoil = _makePart({
			name = "ShieldGenCoilRing",
			size = Vector3.new(2.8, 0.45, 2.8),
			cf = genCF * CFrame.new(0, 4.6, 0),
			color = SHIELD_GEN_BROKEN_COLOR,
			material = Enum.Material.Neon,
			parent = procGen,
			canCollide = false,
		})
		genCoil.CanQuery = false

		local genLightAnchor = _makePart({
			name = "ShieldGenLightAnchor",
			size = Vector3.new(0.4, 0.4, 0.4),
			cf = genCF * CFrame.new(0, 4.2, 0),
			color = SHIELD_GEN_BROKEN_COLOR,
			material = Enum.Material.SmoothPlastic,
			parent = genModel,
			canCollide = false,
			transparency = 1,
		})
		genLightAnchor.CanQuery = false

		local genLight = Instance.new("PointLight")
		genLight.Name = "ShieldGenLight"
		genLight.Color = SHIELD_GEN_BROKEN_COLOR
		genLight.Brightness = 0.25
		genLight.Range = 18
		genLight.Parent = genLightAnchor

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.TitanOverloadShieldGen, genCF, genModel)
		then
			_hideModelParts(procGen)
		end

		_shieldGenerators[genIdx] = {
			index = genIdx,
			active = false,
			cores = { genCore, genCoil },
			light = genLight,
		}
	end

	-- Overhaul 38: PitHazardSirenBeacon_1..4 an den 4 Gruben-Ecken
	table.clear(_hazardSirenBeacons)
	_hazardSirenMode = "Idle"
	for sirenIdx = 1, 4 do
		local sirenAngle = ((sirenIdx - 0.5) / 4) * math.pi * 2
		local sirenPos = Vector3.new(
			math.cos(sirenAngle) * 104.0,
			TitanConfig.DOCK_HEIGHT,
			math.sin(sirenAngle) * 104.0
		)
		local sirenCF = CFrame.lookAt(sirenPos, Vector3.new(0, TitanConfig.DOCK_HEIGHT, 0))

		local sirenModel = Instance.new("Model")
		sirenModel.Name = "PitHazardSirenBeacon_" .. tostring(sirenIdx)
		sirenModel.Parent = arena

		local procSiren = Instance.new("Model")
		procSiren.Name = "ProceduralPitHazardSirenBeacon"
		procSiren.Parent = sirenModel

		_makePart({
			name = "SirenBase",
			size = Vector3.new(2.4, 1.2, 2.4),
			cf = sirenCF * CFrame.new(0, 0.6, 0),
			color = Color3.fromRGB(36, 40, 48),
			material = Enum.Material.DiamondPlate,
			parent = procSiren,
		})
		_makePart({
			name = "SirenMast",
			size = Vector3.new(0.9, 3.6, 0.9),
			cf = sirenCF * CFrame.new(0, 3.0, 0),
			color = Color3.fromRGB(58, 64, 74),
			material = Enum.Material.Metal,
			parent = procSiren,
		})
		local lensPivot = sirenCF * CFrame.new(0, 5.2, 0)
		local sirenLens = _makePart({
			name = "SirenLens",
			size = Vector3.new(1.5, 1.2, 1.5),
			cf = lensPivot,
			color = SIREN_IDLE_COLOR,
			material = Enum.Material.Neon,
			parent = procSiren,
			canCollide = false,
		})
		sirenLens.CanQuery = false

		local sirenLightAnchor = _makePart({
			name = "SirenLightAnchor",
			size = Vector3.new(0.4, 0.4, 0.4),
			cf = lensPivot,
			color = SIREN_IDLE_COLOR,
			material = Enum.Material.SmoothPlastic,
			parent = sirenModel,
			canCollide = false,
			transparency = 1,
		})
		sirenLightAnchor.CanQuery = false

		local sirenLight = Instance.new("PointLight")
		sirenLight.Name = "SirenLight"
		sirenLight.Color = SIREN_IDLE_COLOR
		sirenLight.Brightness = 0.6
		sirenLight.Range = 22
		sirenLight.Parent = sirenLightAnchor

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitHazardSirenBeacon, sirenCF, sirenModel)
		then
			_hideModelParts(procSiren)
		end

		table.insert(_hazardSirenBeacons, {
			index = sirenIdx,
			lens = sirenLens,
			lensPivot = lensPivot,
			light = sirenLight,
		})
	end

	-- Overhaul 43: PitMagneticArcCoil_1..4 rund um den Grubenrand
	table.clear(_magneticArcCoils)
	_magneticArcCoilMode = "Idle"
	for coilIdx = 1, 4 do
		local coilAngle = ((coilIdx - 1) / 4) * math.pi * 2 + math.rad(18)
		local coilPos = Vector3.new(
			math.cos(coilAngle) * 103.8,
			TitanConfig.DOCK_HEIGHT,
			math.sin(coilAngle) * 103.8
		)
		local coilCF = CFrame.lookAt(coilPos, Vector3.new(0, TitanConfig.DOCK_HEIGHT, 0))

		local coilModel = Instance.new("Model")
		coilModel.Name = "PitMagneticArcCoil_" .. tostring(coilIdx)
		coilModel.Parent = arena

		local procCoil = Instance.new("Model")
		procCoil.Name = "ProceduralPitMagneticArcCoil"
		procCoil.Parent = coilModel

		_makePart({
			name = "ArcCoilBase",
			size = Vector3.new(3.2, 1.0, 3.2),
			cf = coilCF * CFrame.new(0, 0.5, 0),
			color = Color3.fromRGB(36, 42, 52),
			material = Enum.Material.DiamondPlate,
			parent = procCoil,
		})
		_makePart({
			name = "ArcCoilPylon",
			size = Vector3.new(1.3, 5.6, 1.3),
			cf = coilCF * CFrame.new(0, 3.8, 0),
			color = Color3.fromRGB(54, 62, 74),
			material = Enum.Material.Metal,
			parent = procCoil,
		})
		local coilRingLower = _makePart({
			name = "ArcCoilRingLower",
			size = Vector3.new(2.5, 0.45, 2.5),
			cf = coilCF * CFrame.new(0, 4.4, 0),
			color = ARC_COIL_IDLE_COLOR,
			material = Enum.Material.Neon,
			parent = procCoil,
			canCollide = false,
		})
		coilRingLower.CanQuery = false
		local coilRingUpper = _makePart({
			name = "ArcCoilRingUpper",
			size = Vector3.new(2.1, 0.45, 2.1),
			cf = coilCF * CFrame.new(0, 5.7, 0),
			color = ARC_COIL_IDLE_COLOR,
			material = Enum.Material.Neon,
			parent = procCoil,
			canCollide = false,
		})
		coilRingUpper.CanQuery = false
		local coilEmitter = _makePart({
			name = "ArcCoilEmitter",
			size = Vector3.new(1.5, 1.5, 1.5),
			cf = coilCF * CFrame.new(0, 7.1, 0),
			color = ARC_COIL_IDLE_COLOR,
			material = Enum.Material.Neon,
			parent = procCoil,
			canCollide = false,
			shape = Enum.PartType.Ball,
		})
		coilEmitter.CanQuery = false

		local arcLightAnchor = _makePart({
			name = "ArcCoilLightAnchor",
			size = Vector3.new(0.4, 0.4, 0.4),
			cf = coilCF * CFrame.new(0, 7.1, 0),
			color = ARC_COIL_IDLE_COLOR,
			material = Enum.Material.SmoothPlastic,
			parent = coilModel,
			canCollide = false,
			transparency = 1,
		})
		arcLightAnchor.CanQuery = false

		local arcLight = Instance.new("PointLight")
		arcLight.Name = "MagneticArcCoilLight"
		arcLight.Color = ARC_COIL_IDLE_COLOR
		arcLight.Brightness = 0.6
		arcLight.Range = 18
		arcLight.Parent = arcLightAnchor

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitMagneticArcCoil, coilCF, coilModel) then
			_hideModelParts(procCoil)
		end

		table.insert(_magneticArcCoils, {
			index = coilIdx,
			coils = { coilRingLower, coilRingUpper, coilEmitter },
			light = arcLight,
		})
	end

	-- Overhaul 44: ArenaSkyCraneBoom_1..2 hoch über den Grubenflanken
	for craneIdx, craneX in ipairs({ -128, 128 }) do
		local craneBaseY = TitanConfig.DOCK_HEIGHT
		local craneCF = CFrame.lookAt(
			Vector3.new(craneX, craneBaseY + 34, 0),
			Vector3.new(0, craneBaseY + 34, 0)
		)
		local craneModel = Instance.new("Model")
		craneModel.Name = "ArenaSkyCraneBoom_" .. tostring(craneIdx)
		craneModel.Parent = arena

		local procCrane = Instance.new("Model")
		procCrane.Name = "ProceduralArenaSkyCraneBoom"
		procCrane.Parent = craneModel

		_makePart({
			name = "SkyCraneTowerMast",
			size = Vector3.new(4.2, 34, 4.2),
			cf = craneCF * CFrame.new(0, -17, 0),
			color = Color3.fromRGB(46, 52, 62),
			material = Enum.Material.Metal,
			parent = procCrane,
		})
		_makePart({
			name = "SkyCraneMainBoom",
			size = Vector3.new(3.2, 2.8, 38),
			cf = craneCF * CFrame.new(0, 1.4, -14),
			color = Color3.fromRGB(178, 124, 38),
			material = Enum.Material.Metal,
			parent = procCrane,
			canCollide = false,
		})
		_makePart({
			name = "SkyCraneCounterweight",
			size = Vector3.new(4.8, 3.6, 7.5),
			cf = craneCF * CFrame.new(0, 1.2, 7.5),
			color = Color3.fromRGB(38, 42, 50),
			material = Enum.Material.Concrete,
			parent = procCrane,
			canCollide = false,
		})
		local craneBeacon = _makePart({
			name = "SkyCraneWarningBeacon",
			size = Vector3.new(1.4, 1.2, 1.4),
			cf = craneCF * CFrame.new(0, 3.4, -31),
			color = Color3.fromRGB(255, 165, 35),
			material = Enum.Material.Neon,
			parent = procCrane,
			canCollide = false,
		})
		craneBeacon.CanQuery = false
		local craneLight = Instance.new("PointLight")
		craneLight.Name = "SkyCraneBeaconLight"
		craneLight.Color = Color3.fromRGB(255, 175, 45)
		craneLight.Brightness = 1.6
		craneLight.Range = 28
		craneLight.Parent = craneBeacon

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.ArenaSkyCraneBoom, craneCF, craneModel)
		then
			_hideModelParts(procCrane)
		end
	end

	-- Overhaul 39: PitSteamPipeManifold_1..4 zwischen den 4 Steam Geysers
	table.clear(_steamManifolds)
	_steamManifoldMode = "Idle"
	for mIdx = 1, 4 do
		local mAng = ((mIdx - 1) / 4) * math.pi * 2
		local mPos = Vector3.new(math.cos(mAng) * 48.5, STEAM_GEYSER_Y, math.sin(mAng) * 48.5)
		local mCF = CFrame.lookAt(mPos, Vector3.new(0, STEAM_GEYSER_Y, 0))

		local manifoldModel = Instance.new("Model")
		manifoldModel.Name = "PitSteamPipeManifold_" .. tostring(mIdx)
		manifoldModel.Parent = arena

		local procManifold = Instance.new("Model")
		procManifold.Name = "ProceduralPitSteamPipeManifold"
		procManifold.Parent = manifoldModel

		_makePart({
			name = "ManifoldPlinth",
			size = Vector3.new(5.2, 0.8, 3.2),
			cf = mCF * CFrame.new(0, 0.4, 0),
			color = Color3.fromRGB(36, 42, 52),
			material = Enum.Material.DiamondPlate,
			parent = procManifold,
		})
		_makePart({
			name = "ManifoldHeader",
			size = Vector3.new(4.4, 1.4, 1.8),
			cf = mCF * CFrame.new(0, 1.5, 0),
			color = Color3.fromRGB(58, 66, 78),
			material = Enum.Material.Metal,
			parent = procManifold,
		})

		local valves: { BasePart } = {}
		for _, vx in ipairs({ -1.4, 0, 1.4 }) do
			_makePart({
				name = "ManifoldPipe",
				size = Vector3.new(0.85, 2.2, 0.85),
				cf = mCF * CFrame.new(vx, 3.1, 0),
				color = Color3.fromRGB(72, 80, 94),
				material = Enum.Material.Metal,
				parent = procManifold,
			})
			local valveRing = _makePart({
				name = "ManifoldValveGlow",
				size = Vector3.new(1.05, 0.35, 1.05),
				cf = mCF * CFrame.new(vx, 3.6, 0),
				color = MANIFOLD_IDLE_COLOR,
				material = Enum.Material.Neon,
				parent = procManifold,
				canCollide = false,
			})
			valveRing.CanQuery = false
			table.insert(valves, valveRing)
		end

		local manifoldLightAnchor = _makePart({
			name = "ManifoldLightAnchor",
			size = Vector3.new(0.4, 0.4, 0.4),
			cf = mCF * CFrame.new(0, 4.0, 0),
			color = MANIFOLD_IDLE_COLOR,
			material = Enum.Material.SmoothPlastic,
			parent = manifoldModel,
			canCollide = false,
			transparency = 1,
		})
		manifoldLightAnchor.CanQuery = false

		local manifoldLight = Instance.new("PointLight")
		manifoldLight.Name = "ManifoldLight"
		manifoldLight.Color = MANIFOLD_IDLE_COLOR
		manifoldLight.Brightness = 0.7
		manifoldLight.Range = 18
		manifoldLight.Parent = manifoldLightAnchor

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitSteamPipeManifold, mCF, manifoldModel)
		then
			_hideModelParts(procManifold)
		end

		table.insert(_steamManifolds, {
			index = mIdx,
			valves = valves,
			light = manifoldLight,
		})
	end

	-- Overhaul 38: DockUpgradeWorkbench an den Spieler-Docks
	do
		local wbPos = Vector3.new(12, TitanConfig.DOCK_HEIGHT, -122)
		local wbCF = CFrame.lookAt(wbPos, Vector3.new(0, TitanConfig.DOCK_HEIGHT, -120))
		local wbModel = Instance.new("Model")
		wbModel.Name = "DockUpgradeWorkbench"
		wbModel.Parent = arena

		local procWb = Instance.new("Model")
		procWb.Name = "ProceduralDockUpgradeWorkbench"
		procWb.Parent = wbModel

		_makePart({
			name = "WorkbenchBase",
			size = Vector3.new(6.8, 3.0, 3.2),
			cf = wbCF * CFrame.new(0, 1.5, 0),
			color = Color3.fromRGB(44, 50, 58),
			material = Enum.Material.Metal,
			parent = procWb,
		})
		_makePart({
			name = "WorkbenchTop",
			size = Vector3.new(7.2, 0.35, 3.6),
			cf = wbCF * CFrame.new(0, 3.18, 0),
			color = Color3.fromRGB(78, 84, 94),
			material = Enum.Material.DiamondPlate,
			parent = procWb,
		})
		_makePart({
			name = "WorkbenchToolRack",
			size = Vector3.new(6.8, 2.4, 0.35),
			cf = wbCF * CFrame.new(0, 4.55, 1.55),
			color = Color3.fromRGB(34, 38, 46),
			material = Enum.Material.Metal,
			parent = procWb,
		})
		local wbLamp = _makePart({
			name = "WorkbenchAmberLamp",
			size = Vector3.new(3.6, 0.35, 0.6),
			cf = wbCF * CFrame.new(0, 5.75, 0.8),
			color = Color3.fromRGB(255, 185, 65),
			material = Enum.Material.Neon,
			parent = procWb,
			canCollide = false,
		})
		wbLamp.CanQuery = false
		local wbLight = Instance.new("PointLight")
		wbLight.Name = "WorkbenchLight"
		wbLight.Color = Color3.fromRGB(255, 190, 75)
		wbLight.Brightness = 1.6
		wbLight.Range = 16
		wbLight.Parent = wbLamp

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.DockUpgradeWorkbench, wbCF, wbModel) then
			_hideModelParts(procWb)
		end
	end

	-- EBENE 3: Black Market Hub
	_buildBlackMarketHub(arena)

	-- SKYLINE, SCHORNSTEINE, VENTILATOREN & GRUBEN-HOLOGRAMM
	local towerTopAttachments: { Attachment } = {}
	for i = 1, 6 do
		local ang = ((i - 1) / 6) * math.pi * 2 + 0.25
		local tPos = Vector3.new(math.cos(ang) * 175, 0, math.sin(ang) * 175)
		local tower = Instance.new("Model")
		tower.Name = "SmokestackTower_" .. tostring(i)
		tower.Parent = arena

		local towerBase = _makePart({
			name = "TowerBase",
			size = Vector3.new(16, 26, 16),
			cf = CFrame.new(tPos + Vector3.new(0, 13, 0)),
			color = Color3.fromRGB(56, 61, 71),
			material = Enum.Material.Concrete,
			parent = tower,
		})
		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.SmokestackTower, towerBase.CFrame, tower)
		then
			towerBase.Transparency = 1
			towerBase.CanCollide = false
		end
		_makePart({
			name = "TowerShaft",
			size = Vector3.new(9, 52, 9),
			cf = CFrame.new(tPos + Vector3.new(0, 52, 0)),
			color = Color3.fromRGB(72, 78, 88),
			material = Enum.Material.Metal,
			parent = tower,
		})
		local topCap = _makePart({
			name = "TowerBeacon",
			size = Vector3.new(4, 3, 4),
			cf = CFrame.new(tPos + Vector3.new(0, 79.5, 0)),
			color = Color3.fromRGB(255, 45, 55),
			material = Enum.Material.Neon,
			parent = tower,
		})
		local bLight = Instance.new("PointLight")
		bLight.Color = Color3.fromRGB(255, 50, 50)
		bLight.Range = 36
		bLight.Brightness = 2
		bLight.Parent = topCap

		local smoke = Instance.new("ParticleEmitter")
		smoke.Name = "AmbientSmoke"
		smoke.Color = ColorSequence.new(Color3.fromRGB(80, 86, 95), Color3.fromRGB(35, 38, 44))
		smoke.Size = NumberSequence.new(4, 14)
		smoke.Transparency = NumberSequence.new(0.45, 1)
		smoke.Lifetime = NumberRange.new(4, 7)
		smoke.Rate = 12
		smoke.Speed = NumberRange.new(6, 12)
		smoke.Parent = topCap

		local att = Instance.new("Attachment")
		att.Position = Vector3.new(0, -10, 0)
		att.Parent = topCap
		table.insert(towerTopAttachments, att)
	end

	-- Overhaul 40: TitanCoolingTower_1..2 als markante Außen-Silhouette links/rechts hinter der Grube
	for ctIdx, ctPos in ipairs({ Vector3.new(-172, 0, 132), Vector3.new(172, 0, 132) }) do
		local ctCF = CFrame.lookAt(ctPos, Vector3.new(0, 0, 0))
		local ctModel = Instance.new("Model")
		ctModel.Name = "TitanCoolingTower_" .. tostring(ctIdx)
		ctModel.Parent = arena

		local procTower = Instance.new("Model")
		procTower.Name = "ProceduralTitanCoolingTower"
		procTower.Parent = ctModel

		_makePart({
			name = "CoolingTowerPlinth",
			size = Vector3.new(32, 10, 32),
			cf = ctCF * CFrame.new(0, 5, 0),
			color = Color3.fromRGB(44, 48, 56),
			material = Enum.Material.Concrete,
			parent = procTower,
		})
		_makePart({
			name = "CoolingTowerLowerShell",
			size = Vector3.new(36, 26, 26),
			cf = ctCF * CFrame.new(0, 23, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(64, 70, 80),
			material = Enum.Material.Concrete,
			parent = procTower,
			shape = Enum.PartType.Cylinder,
		})
		_makePart({
			name = "CoolingTowerUpperShell",
			size = Vector3.new(34, 21, 21),
			cf = ctCF * CFrame.new(0, 56, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(74, 80, 92),
			material = Enum.Material.Metal,
			parent = procTower,
			shape = Enum.PartType.Cylinder,
		})
		local rimGlow = _makePart({
			name = "CoolingTowerRimBeacon",
			size = Vector3.new(1.2, 21.5, 21.5),
			cf = ctCF * CFrame.new(0, 73.2, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = Color3.fromRGB(0, 215, 255),
			material = Enum.Material.Neon,
			parent = procTower,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		rimGlow.CanQuery = false

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.TitanCoolingTower, ctCF, ctModel) then
			_hideModelParts(procTower)
		end
	end

	local godrayAnchor = _makePart({
		name = "PitGodrayAnchor",
		size = Vector3.new(1, 1, 1),
		cf = CFrame.new(TitanConfig.PIT_CENTER + Vector3.new(0, 6, 0)),
		color = Color3.fromRGB(0, 0, 0),
		material = Enum.Material.SmoothPlastic,
		parent = arena,
		canCollide = false,
		transparency = 1,
	})
	godrayAnchor.CanQuery = false
	local godrayTargetAtt = Instance.new("Attachment")
	godrayTargetAtt.Name = "GodrayTarget"
	godrayTargetAtt.Parent = godrayAnchor

	for i = 1, #towerTopAttachments do
		local nextIdx = (i % #towerTopAttachments) + 1
		local beam = Instance.new("Beam")
		beam.Name = "SkylineCable_" .. tostring(i)
		beam.Attachment0 = towerTopAttachments[i]
		beam.Attachment1 = towerTopAttachments[nextIdx]
		beam.Color = ColorSequence.new(Color3.fromRGB(35, 38, 44))
		beam.Width0 = 0.65
		beam.Width1 = 0.65
		beam.CurveSize0 = -16
		beam.CurveSize1 = -16
		beam.FaceCamera = true
		beam.Parent = arena

		-- Volumetric Spotlight Godray cone from each SmokestackTower top into the pit
		local godray = Instance.new("Beam")
		godray.Name = "TowerGodray_" .. tostring(i)
		godray.Attachment0 = towerTopAttachments[i]
		godray.Attachment1 = godrayTargetAtt
		godray.Color =
			ColorSequence.new(Color3.fromRGB(255, 198, 120), Color3.fromRGB(95, 225, 255))
		godray.FaceCamera = true
		godray.LightEmission = 0.9
		godray.Width0 = 3
		godray.Width1 = 28
		godray.Transparency = NumberSequence.new(0.78, 1)
		godray.Parent = arena
	end

	-- 8 rotierende Abluft-Ventilatoren an den Grubenwänden
	for i = 1, 8 do
		local ang = ((i - 1) / 8) * math.pi * 2 + 0.15
		local fanPos = Vector3.new(math.cos(ang) * 102, 10, math.sin(ang) * 102)
		local fanCF = CFrame.lookAt(fanPos, Vector3.new(0, 10, 0))
		_makePart({
			name = "FanShroud_" .. tostring(i),
			size = Vector3.new(8.5, 8.5, 1.5),
			cf = fanCF,
			color = Color3.fromRGB(42, 46, 54),
			material = Enum.Material.Metal,
			parent = arena,
		})
		local fanBlade = _makePart({
			name = "SpinningFanBlade",
			size = Vector3.new(6.8, 1.1, 0.4),
			cf = fanCF * CFrame.new(0, 0, -0.9),
			color = Color3.fromRGB(212, 155, 75),
			material = Enum.Material.Metal,
			parent = arena,
			canCollide = false,
		})
		AssetRegistry.attachVisualToPart(AssetRegistry.NAMES.IndustrialFan, fanBlade)
	end

	-- Leuchtende Industrie-Rohrleitungen rund um den Rim
	for i = 1, 12 do
		local ang = ((i - 1) / 12) * math.pi * 2
		local pPos =
			Vector3.new(math.cos(ang) * 120, TitanConfig.DOCK_HEIGHT + 0.8, math.sin(ang) * 120)
		local conduitPipe = _makePart({
			name = "ConduitPipe_" .. tostring(i),
			size = Vector3.new(1.2, 1.2, 22),
			cf = CFrame.lookAt(pPos, Vector3.new(0, pPos.Y, 0))
				* CFrame.Angles(0, math.pi * 0.5, 0),
			color = if i % 2 == 0 then Color3.fromRGB(0, 225, 255) else Color3.fromRGB(95, 235, 70),
			material = Enum.Material.Neon,
			parent = arena,
			canCollide = false,
		})
		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.AcidPipeSegment,
				conduitPipe.CFrame,
				arena
			)
		then
			conduitPipe.Transparency = 1
		end
	end

	-- Mehrteilige Industrial Hazard Barriers rund um den Grubenrand (Pit Rim, Lücken an den 4 Rampen)
	local barrierCount = 16
	local steelDark = Color3.fromRGB(38, 42, 50)
	local hazardAmber = Color3.fromRGB(255, 175, 35)
	local beaconAlert = Color3.fromRGB(255, 95, 35)
	for i = 1, barrierCount do
		local ang = ((i - 0.5) / barrierCount) * math.pi * 2
		local rPos =
			Vector3.new(math.cos(ang) * 104.2, TitanConfig.DOCK_HEIGHT, math.sin(ang) * 104.2)
		local rCF = CFrame.lookAt(rPos, Vector3.new(0, rPos.Y, 0))

		local barrierModel = Instance.new("Model")
		barrierModel.Name = "PitHazardBarrier_" .. tostring(i)
		barrierModel.Parent = arena

		local procVisual = Instance.new("Model")
		procVisual.Name = "ProceduralBarrierVisual"
		procVisual.Parent = barrierModel

		-- Schwere Stahl-Rammpoller (links & rechts) + Verankerungsplatten
		for _, sideX in ipairs({ -4.4, 4.4 }) do
			_makePart({
				name = "BarrierBollardBase_" .. (if sideX < 0 then "L" else "R"),
				size = Vector3.new(1.8, 0.35, 1.8),
				cf = rCF * CFrame.new(sideX, 0.175, 0),
				color = steelDark,
				material = Enum.Material.DiamondPlate,
				parent = procVisual,
			})
			_makePart({
				name = "BarrierBollard_" .. (if sideX < 0 then "L" else "R"),
				size = Vector3.new(1.05, 3.2, 1.05),
				cf = rCF * CFrame.new(sideX, 1.75, 0),
				color = Color3.fromRGB(54, 60, 70),
				material = Enum.Material.Metal,
				parent = procVisual,
			})
			_makePart({
				name = "BarrierStrut_" .. (if sideX < 0 then "L" else "R"),
				size = Vector3.new(0.45, 0.45, 2.2),
				cf = rCF * CFrame.new(sideX, 1.05, 0.85) * CFrame.Angles(math.rad(-35), 0, 0),
				color = steelDark,
				material = Enum.Material.Metal,
				parent = procVisual,
				canCollide = false,
			})
		end

		-- Schräge Warnstreifen-Träger (oberer & unterer Querträger mit abwechselnden Warn-Segmenten)
		for rowIdx, rowY in ipairs({ 1.35, 2.55 }) do
			_makePart({
				name = "BarrierBeam_" .. tostring(rowIdx),
				size = Vector3.new(8.6, 0.55, 0.45),
				cf = rCF * CFrame.new(0, rowY, 0) * CFrame.Angles(math.rad(-12), 0, 0),
				color = steelDark,
				material = Enum.Material.Metal,
				parent = procVisual,
			})
			for segIdx = -2, 2 do
				local isAmber = (segIdx + rowIdx) % 2 == 0
				_makePart({
					name = "BarrierHazardStripe_" .. tostring(rowIdx) .. "_" .. tostring(segIdx),
					size = Vector3.new(1.45, 0.42, 0.52),
					cf = rCF
						* CFrame.new(segIdx * 1.65, rowY, 0)
						* CFrame.Angles(math.rad(-12), 0, math.rad(18)),
					color = if isAmber then hazardAmber else Color3.fromRGB(24, 28, 34),
					material = if isAmber then Enum.Material.Neon else Enum.Material.Metal,
					parent = procVisual,
					canCollide = false,
				})
			end
		end

		-- Rot-Amber leuchtender Warn-Beacon auf dem linken Poller
		local beacon = _makePart({
			name = "BarrierWarnBeacon",
			size = Vector3.new(0.65, 0.5, 0.65),
			cf = rCF * CFrame.new(-4.4, 3.6, 0),
			color = if i % 2 == 0 then beaconAlert else hazardAmber,
			material = Enum.Material.Neon,
			parent = procVisual,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		beacon.CFrame = rCF * CFrame.new(-4.4, 3.6, 0) * CFrame.Angles(0, 0, math.rad(90))
		if i % 2 == 1 then
			local bLight = Instance.new("PointLight")
			bLight.Name = "BarrierBeaconLight"
			bLight.Color = beaconAlert
			bLight.Range = 12
			bLight.Brightness = 1.4
			bLight.Parent = beacon
		end

		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitHazardBarrier, rCF, barrierModel) then
			_hideModelParts(procVisual)
		end
	end

	-- 4 Pit-Kardinal-Resonanzpunkte (StaggerResonanceNode_1..4)
	table.clear(_resonanceNodes)
	_resonanceNodesActive = false
	local resonanceBeamTarget = _makePart({
		name = "ResonanceBeamTarget",
		size = Vector3.new(0.5, 0.5, 0.5),
		cf = CFrame.new(0, 14, 0),
		color = RESONANCE_IDLE_CYAN,
		material = Enum.Material.SmoothPlastic,
		parent = arena,
		canCollide = false,
		transparency = 1,
	})
	resonanceBeamTarget.CanQuery = false
	local targetAttachment = Instance.new("Attachment")
	targetAttachment.Name = "ResonanceTargetAttachment"
	targetAttachment.Parent = resonanceBeamTarget

	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		local nodePos =
			Vector3.new(math.cos(ang) * 68, TitanConfig.PIT_CENTER.Y, math.sin(ang) * 68)
		local nodeCF = CFrame.lookAt(nodePos, TitanConfig.PIT_CENTER)

		local nodeModel = Instance.new("Model")
		nodeModel.Name = "StaggerResonanceNode_" .. tostring(i)
		nodeModel.Parent = arena

		local procNode = Instance.new("Model")
		procNode.Name = "ProceduralResonanceVisual"
		procNode.Parent = nodeModel

		_makePart({
			name = "ResonanceBase",
			size = Vector3.new(5.2, 0.9, 5.2),
			cf = nodeCF * CFrame.new(0, 0.45, 0),
			color = Color3.fromRGB(40, 46, 56),
			material = Enum.Material.DiamondPlate,
			parent = procNode,
		})
		_makePart({
			name = "ResonancePylon",
			size = Vector3.new(2.4, 3.4, 2.4),
			cf = nodeCF * CFrame.new(0, 2.5, 0),
			color = Color3.fromRGB(58, 66, 78),
			material = Enum.Material.Metal,
			parent = procNode,
		})
		local corePart = _makePart({
			name = "ResonanceCore",
			size = Vector3.new(1.5, 1.5, 1.5),
			cf = nodeCF * CFrame.new(0, 4.8, 0),
			color = RESONANCE_IDLE_CYAN,
			material = Enum.Material.Neon,
			parent = procNode,
			canCollide = false,
			shape = Enum.PartType.Ball,
		})
		local rLight = Instance.new("PointLight")
		rLight.Name = "ResonanceLight"
		rLight.Color = RESONANCE_IDLE_CYAN
		rLight.Range = 18
		rLight.Brightness = 1.8
		rLight.Parent = corePart

		local beamAtt = Instance.new("Attachment")
		beamAtt.Name = "ResonanceEmitterAttachment"
		beamAtt.Parent = corePart

		local rBeam = Instance.new("Beam")
		rBeam.Name = "ResonanceEnergyBeam"
		rBeam.Attachment0 = beamAtt
		rBeam.Attachment1 = targetAttachment
		rBeam.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, RESONANCE_IDLE_CYAN),
			ColorSequenceKeypoint.new(0.5, RESONANCE_ACTIVE_GOLD),
			ColorSequenceKeypoint.new(1, RESONANCE_IDLE_CYAN),
		})
		rBeam.Width0 = 0.55
		rBeam.Width1 = 0.25
		rBeam.LightEmission = 1
		rBeam.LightInfluence = 0
		rBeam.Transparency = NumberSequence.new(0.15)
		rBeam.FaceCamera = true
		rBeam.Enabled = false
		rBeam.Parent = nodeModel

		local displayPlate = _makePart({
			name = "ResonanceDisplayPlate",
			size = Vector3.new(2.2, 0.85, 0.2),
			cf = nodeCF * CFrame.new(0, 2.6, -1.25),
			color = Color3.fromRGB(16, 20, 28),
			material = Enum.Material.SmoothPlastic,
			parent = nodeModel,
			canCollide = false,
		})
		local rGui = Instance.new("SurfaceGui")
		rGui.Name = "ResonanceSurfaceGui"
		rGui.Face = Enum.NormalId.Front
		rGui.LightInfluence = 0
		rGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		rGui.PixelsPerStud = 32
		rGui.Parent = displayPlate

		local rLbl = Instance.new("TextLabel")
		rLbl.Size = UDim2.fromScale(1, 1)
		rLbl.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
		rLbl.BackgroundTransparency = 0.1
		rLbl.Text = string.format("RESONANCE #%d", i)
		rLbl.TextColor3 = RESONANCE_IDLE_CYAN
		rLbl.TextScaled = true
		rLbl.Font = Enum.Font.GothamBold
		rLbl.Parent = rGui

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.StaggerResonanceNode, nodeCF, nodeModel)
		then
			_hideModelParts(procNode)
		end

		table.insert(_resonanceNodes, {
			index = i,
			core = corePart,
			light = rLight,
			label = rLbl,
			beam = rBeam,
		})
	end

	-- Leuchtende Säure-Kanal-Gitter (Acid-Channel Grates) rund um den Rim
	for i = 1, 12 do
		local ang = ((i - 0.5) / 12) * math.pi * 2
		local gPos =
			Vector3.new(math.cos(ang) * 111, TitanConfig.DOCK_HEIGHT + 0.08, math.sin(ang) * 111)
		local gCF = CFrame.lookAt(gPos, Vector3.new(0, gPos.Y, 0))
		local glow = _makePart({
			name = "AcidChannelGlow_" .. tostring(i),
			size = Vector3.new(12, 0.14, 3.2),
			cf = gCF,
			color = Color3.fromRGB(85, 240, 75),
			material = Enum.Material.Neon,
			parent = arena,
			canCollide = false,
			transparency = 0.2,
		})
		glow.CanQuery = false

		for barIdx = -1, 1 do
			local bar = _makePart({
				name = "AcidGrateBar_" .. tostring(i) .. "_" .. tostring(barIdx),
				size = Vector3.new(12.2, 0.22, 0.45),
				cf = gCF * CFrame.new(0, 0.08, barIdx * 1.05),
				color = Color3.fromRGB(36, 40, 48),
				material = Enum.Material.DiamondPlate,
				parent = arena,
				canCollide = false,
			})
			bar.CanQuery = false
		end
	end

	-- Riesiges diegetisches Titan-Hologramm über der Grube (Y = 56)
	table.clear(_pitHoloLabels)
	local holoRing = _makePart({
		name = "PitHologramRing",
		size = Vector3.new(1.2, 34, 34),
		cf = CFrame.new(0, 56, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(0, 228, 255),
		material = Enum.Material.Neon,
		parent = arena,
		canCollide = false,
		transparency = 0.55,
		shape = Enum.PartType.Cylinder,
	})
	_pitHoloRing = holoRing

	local holoCore = _makePart({
		name = "PitHologramDisplay",
		size = Vector3.new(24, 9, 24),
		cf = CFrame.new(0, 62, 0),
		color = Color3.fromRGB(16, 20, 28),
		material = Enum.Material.ForceField,
		parent = arena,
		canCollide = false,
		transparency = 0.35,
	})
	for _, face in ipairs({
		Enum.NormalId.Front,
		Enum.NormalId.Back,
		Enum.NormalId.Left,
		Enum.NormalId.Right,
	}) do
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 24
		sg.LightInfluence = 0
		sg.Parent = holoCore

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Text = "SCRAP TITAN\nBEREIT"
		lbl.TextColor3 = Color3.fromRGB(0, 228, 255)
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Parent = sg
		table.insert(_pitHoloLabels, lbl)
	end
	AssetRegistry.cloneVisual(
		AssetRegistry.NAMES.OverchargeBreachCore,
		CFrame.new(0, 4, 0),
		arena,
		{ anchored = true, canCollide = false }
	)

	-- PitRailgunCapacitorBank_West & PitRailgunCapacitorBank_East neben PitRailgun_West/East
	table.clear(_railgunCapacitorBanks)
	local bankSpecs: { { side: "West" | "East", pos: Vector3 } } = {
		{ side = "West", pos = Vector3.new(-78, TitanConfig.DOCK_HEIGHT, -9.0) },
		{ side = "East", pos = Vector3.new(78, TitanConfig.DOCK_HEIGHT, -9.0) },
	}
	for _, spec in ipairs(bankSpecs) do
		local bankCF = CFrame.lookAt(spec.pos, Vector3.new(0, TitanConfig.DOCK_HEIGHT, 0))
		local bankModel = Instance.new("Model")
		bankModel.Name = "PitRailgunCapacitorBank_" .. spec.side
		bankModel.Parent = arena

		local procBank = Instance.new("Model")
		procBank.Name = "ProceduralPitRailgunCapacitorBank"
		procBank.Parent = bankModel

		_makePart({
			name = "CapacitorPlinth",
			size = Vector3.new(5.6, 0.8, 4.2),
			cf = bankCF * CFrame.new(0, 0.4, 0),
			color = Color3.fromRGB(32, 37, 46),
			material = Enum.Material.DiamondPlate,
			parent = procBank,
		})
		_makePart({
			name = "CapacitorHousing",
			size = Vector3.new(4.8, 3.6, 3.2),
			cf = bankCF * CFrame.new(0, 2.6, 0),
			color = Color3.fromRGB(48, 56, 68),
			material = Enum.Material.Metal,
			parent = procBank,
		})

		local coils: { BasePart } = {}
		local chargeBars: { BasePart } = {}
		for idx = -1, 1 do
			local bar = _makePart({
				name = "CapacitorChargeBar_" .. tostring(idx + 2),
				size = Vector3.new(0.45, 2.5, 0.25),
				cf = bankCF * CFrame.new(idx * 1.15, 2.65, -1.65),
				color = CAPACITOR_READY_COLOR,
				material = Enum.Material.Neon,
				parent = procBank,
				canCollide = false,
			})
			bar.CanQuery = false
			table.insert(chargeBars, bar)
		end
		for _, ox in ipairs({ -1.35, 1.35 }) do
			local coil = _makePart({
				name = "CapacitorCoil_" .. (if ox < 0 then "L" else "R"),
				size = Vector3.new(1.4, 1.4, 1.4),
				cf = bankCF * CFrame.new(ox, 5.05, 0) * CFrame.Angles(0, 0, math.rad(90)),
				color = CAPACITOR_READY_COLOR,
				material = Enum.Material.Neon,
				parent = procBank,
				canCollide = false,
				shape = Enum.PartType.Cylinder,
			})
			coil.CanQuery = false
			table.insert(coils, coil)
		end

		local lightAnchor = _makePart({
			name = "CapacitorLightAnchor",
			size = Vector3.new(0.2, 0.2, 0.2),
			cf = bankCF * CFrame.new(0, 4.8, -1.2),
			color = CAPACITOR_READY_COLOR,
			material = Enum.Material.SmoothPlastic,
			parent = bankModel,
			canCollide = false,
			transparency = 1,
		})
		lightAnchor.CanQuery = false

		local bankLight = Instance.new("PointLight")
		bankLight.Name = "CapacitorLight"
		bankLight.Color = CAPACITOR_READY_COLOR
		bankLight.Brightness = 3.0
		bankLight.Range = 24
		bankLight.Parent = lightAnchor

		local clonedBank = AssetRegistry.cloneVisual(
			AssetRegistry.NAMES.PitRailgunCapacitorBank,
			bankCF,
			bankModel
		)
		if clonedBank then
			_hideModelParts(procBank)
			for _, desc in ipairs(clonedBank:GetDescendants()) do
				if desc:IsA("BasePart") and desc.Material == Enum.Material.Neon then
					table.insert(coils, desc)
				end
			end
		end

		_railgunCapacitorBanks[spec.side] = {
			side = spec.side,
			state = "Ready",
			coils = coils,
			chargeBars = chargeBars,
			light = bankLight,
		}
	end

	-- Overhaul 45: 4 diegetische PitEndgameCounterNode_1..4 rund um den inneren Grubenrand
	table.clear(_endgameCounterNodes)
	local counterNodeRadius = 38
	local counterNodeY = TitanConfig.PIT_CENTER.Y
	for i = 1, 4 do
		local ang = ((i - 1) * 0.5) * math.pi
		local nodePos = Vector3.new(
			TitanConfig.PIT_CENTER.X + math.cos(ang) * counterNodeRadius,
			counterNodeY,
			TitanConfig.PIT_CENTER.Z + math.sin(ang) * counterNodeRadius
		)
		local nodeCF = CFrame.lookAt(
			nodePos,
			Vector3.new(TitanConfig.PIT_CENTER.X, counterNodeY, TitanConfig.PIT_CENTER.Z)
		)

		local nodeModel = Instance.new("Model")
		nodeModel.Name = "PitEndgameCounterNode_" .. tostring(i)
		nodeModel.Parent = arena

		local procNode = Instance.new("Model")
		procNode.Name = "ProceduralPitEndgameCounterNode_" .. tostring(i)
		procNode.Parent = nodeModel

		_makePart({
			name = "CounterNodePlinth",
			size = Vector3.new(4.2, 0.7, 4.2),
			cf = nodeCF * CFrame.new(0, 0.35, 0),
			color = Color3.fromRGB(30, 35, 44),
			material = Enum.Material.DiamondPlate,
			parent = procNode,
		})
		local body = _makePart({
			name = "CounterNodeBody",
			size = Vector3.new(2.8, 3.8, 2.4),
			cf = nodeCF * CFrame.new(0, 2.6, 0),
			color = Color3.fromRGB(44, 52, 64),
			material = Enum.Material.Metal,
			parent = procNode,
		})
		local emitterRing = _makePart({
			name = "CounterNodeEmitterRing",
			size = Vector3.new(0.45, 3.4, 3.4),
			cf = nodeCF * CFrame.new(0, 4.75, 0) * CFrame.Angles(0, 0, math.rad(90)),
			color = COUNTER_NODE_IDLE_COLOR,
			material = Enum.Material.Neon,
			parent = nodeModel,
			canCollide = false,
			shape = Enum.PartType.Cylinder,
		})
		emitterRing.CanQuery = false

		local nodeLight = Instance.new("PointLight")
		nodeLight.Name = "CounterNodeLight"
		nodeLight.Color = COUNTER_NODE_IDLE_COLOR
		nodeLight.Brightness = 1.4
		nodeLight.Range = 20
		nodeLight.Parent = emitterRing

		-- Screen direkt unter root Model (außerhalb von _hideModelParts)
		local screen = _makePart({
			name = "Screen",
			size = Vector3.new(2.4, 1.4, 0.16),
			cf = nodeCF * CFrame.new(0, 3.05, -1.28),
			color = Color3.fromRGB(16, 20, 28),
			material = Enum.Material.SmoothPlastic,
			parent = nodeModel,
			canCollide = false,
		})
		screen.CanQuery = false

		local gui = Instance.new("SurfaceGui")
		gui.Name = "CounterNodeGui"
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 36
		gui.Parent = screen

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
		bg.BackgroundTransparency = 0.08
		bg.BorderSizePixel = 0
		bg.Parent = gui

		local stroke = Instance.new("UIStroke")
		stroke.Color = COUNTER_NODE_IDLE_COLOR
		stroke.Thickness = 2.5
		stroke.Parent = bg

		local titleLabel = Instance.new("TextLabel")
		titleLabel.Name = "TitleLabel"
		titleLabel.Size = UDim2.fromScale(0.94, 0.44)
		titleLabel.Position = UDim2.fromScale(0.03, 0.06)
		titleLabel.BackgroundTransparency = 1
		titleLabel.Text = string.format("⚡ COUNTER-NODE #%d", i)
		titleLabel.TextColor3 = COUNTER_NODE_IDLE_COLOR
		titleLabel.TextScaled = true
		titleLabel.Font = Enum.Font.GothamBold
		titleLabel.Parent = bg

		local statusLabel = Instance.new("TextLabel")
		statusLabel.Name = "StatusLabel"
		statusLabel.Size = UDim2.fromScale(0.94, 0.42)
		statusLabel.Position = UDim2.fromScale(0.03, 0.52)
		statusLabel.BackgroundTransparency = 1
		statusLabel.Text = "BEREITSCHAFT"
		statusLabel.TextColor3 = Color3.fromRGB(185, 220, 240)
		statusLabel.TextScaled = true
		statusLabel.Font = Enum.Font.GothamBold
		statusLabel.Parent = bg

		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "EndgameCounterPrompt"
		prompt.ActionText = "Kontern"
		prompt.ObjectText = string.format("Counter-Node #%d", i)
		prompt.MaxActivationDistance = 12
		prompt.HoldDuration = 0.2
		prompt.RequiresLineOfSight = false
		prompt.Enabled = true
		prompt.Parent = body

		local nodeIndex = i
		local anchorPos = body.Position
		prompt.Triggered:Connect(function(player: Player)
			if not SecurityAudit.isAlive(player) then
				return
			end
			if not _endgameCounterLimiter.consume(player) then
				return
			end
			if not SecurityAudit.isWithinDistance(player, anchorPos, 16, "EndgameCounterNode") then
				return
			end
			if _endgameCounterCallback then
				_endgameCounterCallback(player, nodeIndex)
			end
		end)

		if
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitEndgameCounterNode, nodeCF, nodeModel)
		then
			_hideModelParts(procNode)
		end

		table.insert(_endgameCounterNodes, {
			index = nodeIndex,
			emitterRing = emitterRing,
			light = nodeLight,
			titleLabel = titleLabel,
			statusLabel = statusLabel,
			stroke = stroke,
			prompt = prompt,
		})
	end

	-- Overhaul 46: PitBossRushBeacon_1..2 & ApexBossRushGate am Arena-Portal
	table.clear(_bossRushLandmarks)
	local portalY = TitanConfig.DOCK_HEIGHT
	local portalZ = -108

	-- ApexBossRushGate (überspannt den nördlichen Arena-Zugang)
	do
		local gateCF = CFrame.new(0, portalY, portalZ)
		local gateModel = Instance.new("Model")
		gateModel.Name = "ApexBossRushGate"
		gateModel.Parent = arena

		local procGate = Instance.new("Model")
		procGate.Name = "ProceduralApexBossRushGate"
		procGate.Parent = gateModel

		local gateEmitters: { BasePart } = {}
		local gateLights: { PointLight } = {}

		for sideIdx, gx in ipairs({ -9.5, 9.5 }) do
			_makePart({
				name = "GatePlinth_" .. tostring(sideIdx),
				size = Vector3.new(3.2, 1.0, 3.4),
				cf = gateCF * CFrame.new(gx, 0.5, 0),
				color = Color3.fromRGB(28, 33, 42),
				material = Enum.Material.DiamondPlate,
				parent = procGate,
			})
			_makePart({
				name = "GatePillar_" .. tostring(sideIdx),
				size = Vector3.new(2.2, 13.0, 2.4),
				cf = gateCF * CFrame.new(gx, 7.5, 0),
				color = Color3.fromRGB(48, 56, 68),
				material = Enum.Material.Metal,
				parent = procGate,
			})
			local ring = _makePart({
				name = "GateEmitterRing_" .. tostring(sideIdx),
				size = Vector3.new(0.45, 3.2, 3.2),
				cf = gateCF * CFrame.new(gx, 11.2, 0) * CFrame.Angles(0, 0, math.rad(90)),
				color = BOSS_RUSH_IDLE_COLOR,
				material = Enum.Material.Neon,
				parent = procGate,
				canCollide = false,
				shape = Enum.PartType.Cylinder,
			})
			ring.CanQuery = false
			table.insert(gateEmitters, ring)
		end

		_makePart({
			name = "GateHeaderBeam",
			size = Vector3.new(22.0, 1.8, 2.8),
			cf = gateCF * CFrame.new(0, 14.2, 0),
			color = Color3.fromRGB(32, 38, 48),
			material = Enum.Material.Metal,
			parent = procGate,
		})
		local crownEmitter = _makePart({
			name = "GateCrownRing",
			size = Vector3.new(16.5, 0.42, 0.55),
			cf = gateCF * CFrame.new(0, 15.25, 0),
			color = BOSS_RUSH_IDLE_COLOR,
			material = Enum.Material.Neon,
			parent = gateModel,
			canCollide = false,
		})
		crownEmitter.CanQuery = false
		table.insert(gateEmitters, crownEmitter)

		local gateLight = Instance.new("PointLight")
		gateLight.Name = "ApexBossRushGateLight"
		gateLight.Color = BOSS_RUSH_IDLE_COLOR
		gateLight.Brightness = 1.6
		gateLight.Range = 28
		gateLight.Parent = crownEmitter
		table.insert(gateLights, gateLight)

		local clonedGate =
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.ApexBossRushGate, gateCF, gateModel)
		if clonedGate then
			_hideModelParts(procGate)
			for _, desc in ipairs(clonedGate:GetDescendants()) do
				if desc:IsA("BasePart") and desc.Material == Enum.Material.Neon then
					table.insert(gateEmitters, desc)
				end
			end
		end

		table.insert(_bossRushLandmarks, {
			emitters = gateEmitters,
			lights = gateLights,
		})
	end

	-- PitBossRushBeacon_1 & PitBossRushBeacon_2 (flankieren das Arena-Portal)
	for beaconIdx, bx in ipairs({ -14.2, 14.2 }) do
		local beaconCF = CFrame.new(bx, portalY, portalZ + 2.2)
		local beaconModel = Instance.new("Model")
		beaconModel.Name = "PitBossRushBeacon_" .. tostring(beaconIdx)
		beaconModel.Parent = arena

		local procBeacon = Instance.new("Model")
		procBeacon.Name = "ProceduralPitBossRushBeacon_" .. tostring(beaconIdx)
		procBeacon.Parent = beaconModel

		local beaconEmitters: { BasePart } = {}
		local beaconLights: { PointLight } = {}

		_makePart({
			name = "BeaconPlinth",
			size = Vector3.new(3.6, 0.8, 3.6),
			cf = beaconCF * CFrame.new(0, 0.4, 0),
			color = Color3.fromRGB(30, 35, 44),
			material = Enum.Material.DiamondPlate,
			parent = procBeacon,
		})
		_makePart({
			name = "BeaconMast",
			size = Vector3.new(1.6, 8.6, 1.6),
			cf = beaconCF * CFrame.new(0, 5.1, 0),
			color = Color3.fromRGB(50, 58, 70),
			material = Enum.Material.Metal,
			parent = procBeacon,
		})
		for ringIdx, ry in ipairs({ 6.4, 8.4, 10.0 }) do
			local ring = _makePart({
				name = "BeaconEmitterRing_" .. tostring(ringIdx),
				size = Vector3.new(0.38, 2.7 - (ringIdx - 1) * 0.35, 2.7 - (ringIdx - 1) * 0.35),
				cf = beaconCF * CFrame.new(0, ry, 0) * CFrame.Angles(0, 0, math.rad(90)),
				color = BOSS_RUSH_IDLE_COLOR,
				material = Enum.Material.Neon,
				parent = beaconModel,
				canCollide = false,
				shape = Enum.PartType.Cylinder,
			})
			ring.CanQuery = false
			table.insert(beaconEmitters, ring)
		end

		local beaconLight = Instance.new("PointLight")
		beaconLight.Name = "BossRushBeaconLight"
		beaconLight.Color = BOSS_RUSH_IDLE_COLOR
		beaconLight.Brightness = 1.5
		beaconLight.Range = 24
		beaconLight.Parent = beaconEmitters[#beaconEmitters]
		table.insert(beaconLights, beaconLight)

		local clonedBeacon =
			AssetRegistry.cloneVisual(AssetRegistry.NAMES.BossRushBeacon, beaconCF, beaconModel)
		if clonedBeacon then
			_hideModelParts(procBeacon)
			for _, desc in ipairs(clonedBeacon:GetDescendants()) do
				if desc:IsA("BasePart") and desc.Material == Enum.Material.Neon then
					table.insert(beaconEmitters, desc)
				end
			end
		end

		table.insert(_bossRushLandmarks, {
			emitters = beaconEmitters,
			lights = beaconLights,
		})
	end

	-- Overhaul 50: 2 diegetische PitChainResonancePylon_1..2 am Grubenrand
	table.clear(_finisherChainPylons)
	local chainPylonRadius = 39
	local chainPylonY = TitanConfig.PIT_CENTER.Y
	local chainPylonAngles: { number } = {
		math.pi * 0.38,
		math.pi * 1.38,
	}
	for i, ang in ipairs(chainPylonAngles) do
		local pylonPos = Vector3.new(
			TitanConfig.PIT_CENTER.X + math.cos(ang) * chainPylonRadius,
			chainPylonY,
			TitanConfig.PIT_CENTER.Z + math.sin(ang) * chainPylonRadius
		)
		local pylonCF = CFrame.lookAt(
			pylonPos,
			Vector3.new(TitanConfig.PIT_CENTER.X, chainPylonY, TitanConfig.PIT_CENTER.Z)
		)

		local pylonModel = Instance.new("Model")
		pylonModel.Name = "PitChainResonancePylon_" .. tostring(i)
		pylonModel.Parent = arena

		local procPylon = Instance.new("Model")
		procPylon.Name = "ProceduralPitChainResonancePylon_" .. tostring(i)
		procPylon.Parent = pylonModel

		_makePart({
			name = "ChainPylonPlinth",
			size = Vector3.new(4.0, 0.7, 4.0),
			cf = pylonCF * CFrame.new(0, 0.35, 0),
			color = Color3.fromRGB(30, 35, 44),
			material = Enum.Material.DiamondPlate,
			parent = procPylon,
		})
		_makePart({
			name = "ChainPylonColumn",
			size = Vector3.new(2.2, 5.2, 2.2),
			cf = pylonCF * CFrame.new(0, 3.3, 0),
			color = Color3.fromRGB(44, 52, 64),
			material = Enum.Material.Metal,
			parent = procPylon,
		})

		local stackRings: { BasePart } = {}
		for ringIdx = 1, 5 do
			local ringY = 2.0 + (ringIdx - 1) * 0.95
			local ringPart = _makePart({
				name = "ChainStackRing_" .. tostring(ringIdx),
				size = Vector3.new(0.28, 2.8, 2.8),
				cf = pylonCF * CFrame.new(0, ringY, 0) * CFrame.Angles(0, 0, math.rad(90)),
				color = CHAIN_PYLON_OFF_COLOR,
				material = Enum.Material.Neon,
				parent = pylonModel,
				canCollide = false,
				shape = Enum.PartType.Cylinder,
				transparency = 0.35,
			})
			ringPart.CanQuery = false
			table.insert(stackRings, ringPart)
		end

		local pylonLight = Instance.new("PointLight")
		pylonLight.Name = "ChainPylonLight"
		pylonLight.Color = CHAIN_PYLON_IDLE_COLOR
		pylonLight.Brightness = 0.8
		pylonLight.Range = 18
		pylonLight.Parent = stackRings[5]

		-- Screen direkt unter root Model (außerhalb von _hideModelParts)
		local screen = _makePart({
			name = "Screen",
			size = Vector3.new(2.6, 1.35, 0.16),
			cf = pylonCF * CFrame.new(0, 1.45, -1.35),
			color = Color3.fromRGB(14, 18, 26),
			material = Enum.Material.SmoothPlastic,
			parent = pylonModel,
			canCollide = false,
		})
		screen.CanQuery = false

		local gui = Instance.new("SurfaceGui")
		gui.Name = "ChainPylonGui"
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 36
		gui.Parent = screen

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
		bg.BackgroundTransparency = 0.08
		bg.BorderSizePixel = 0
		bg.Parent = gui

		local stroke = Instance.new("UIStroke")
		stroke.Color = CHAIN_PYLON_IDLE_COLOR
		stroke.Thickness = 2.5
		stroke.Parent = bg

		local titleLabel = Instance.new("TextLabel")
		titleLabel.Name = "TitleLabel"
		titleLabel.Size = UDim2.fromScale(0.94, 0.40)
		titleLabel.Position = UDim2.fromScale(0.03, 0.06)
		titleLabel.BackgroundTransparency = 1
		titleLabel.Text = "⚡ FINISHER CHAIN"
		titleLabel.TextColor3 = CHAIN_PYLON_IDLE_COLOR
		titleLabel.TextScaled = true
		titleLabel.Font = Enum.Font.GothamBold
		titleLabel.Parent = bg

		local statusLabel = Instance.new("TextLabel")
		statusLabel.Name = "StatusLabel"
		statusLabel.Size = UDim2.fromScale(0.94, 0.46)
		statusLabel.Position = UDim2.fromScale(0.03, 0.48)
		statusLabel.BackgroundTransparency = 1
		statusLabel.Text = "⚡ CHAIN ×0/5"
		statusLabel.TextColor3 = CHAIN_PYLON_IDLE_COLOR
		statusLabel.TextScaled = true
		statusLabel.Font = Enum.Font.GothamBold
		statusLabel.Parent = bg

		if
			AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.PitChainResonancePylon,
				pylonCF,
				pylonModel
			)
		then
			_hideModelParts(procPylon)
		end
		_applyCarbonAlloyVariant(procPylon)

		table.insert(_finisherChainPylons, {
			stackRings = stackRings,
			light = pylonLight,
			statusLabel = statusLabel,
			titleLabel = titleLabel,
			stroke = stroke,
		})
	end

	-- Overhaul 52: 2 diegetische PitWeatherSensorArray_1..2 am Grubenrand
	table.clear(_weatherSensors)
	local sensorRadius = 40
	local sensorY = TitanConfig.PIT_CENTER.Y
	local sensorAngles: { number } = {
		math.pi * 0.88,
		math.pi * 1.88,
	}
	for i, ang in ipairs(sensorAngles) do
		local sensorPos = Vector3.new(
			TitanConfig.PIT_CENTER.X + math.cos(ang) * sensorRadius,
			sensorY,
			TitanConfig.PIT_CENTER.Z + math.sin(ang) * sensorRadius
		)
		local sensorCF = CFrame.lookAt(
			sensorPos,
			Vector3.new(TitanConfig.PIT_CENTER.X, sensorY, TitanConfig.PIT_CENTER.Z)
		)

		local sensorModel = Instance.new("Model")
		sensorModel.Name = "PitWeatherSensorArray_" .. tostring(i)
		sensorModel.Parent = arena

		local procSensor = Instance.new("Model")
		procSensor.Name = "ProceduralPitWeatherSensorArray_" .. tostring(i)
		procSensor.Parent = sensorModel

		_makePart({
			name = "WeatherSensorPlinth",
			size = Vector3.new(3.8, 0.7, 3.8),
			cf = sensorCF * CFrame.new(0, 0.35, 0),
			color = Color3.fromRGB(28, 34, 42),
			material = Enum.Material.DiamondPlate,
			parent = procSensor,
		})
		_makePart({
			name = "WeatherSensorMast",
			size = Vector3.new(1.8, 5.4, 1.8),
			cf = sensorCF * CFrame.new(0, 3.4, 0),
			color = Color3.fromRGB(42, 50, 62),
			material = Enum.Material.Metal,
			parent = procSensor,
		})
		_applyCarbonAlloyVariant(procSensor)

		local beacon = _makePart({
			name = "WeatherSensorBeacon",
			size = Vector3.new(0.8, 0.8, 0.8),
			cf = sensorCF * CFrame.new(0, 6.6, 0),
			color = WEATHER_SENSOR_IDLE_COLOR,
			material = Enum.Material.Neon,
			parent = sensorModel,
			canCollide = false,
			shape = Enum.PartType.Ball,
		})
		beacon.CanQuery = false

		local sensorLight = Instance.new("PointLight")
		sensorLight.Name = "WeatherSensorLight"
		sensorLight.Color = WEATHER_SENSOR_IDLE_COLOR
		sensorLight.Brightness = 1.0
		sensorLight.Range = 20
		sensorLight.Parent = beacon

		-- Screen direkt unter root Model (außerhalb von _hideModelParts)
		local screen = _makePart({
			name = "Screen",
			size = Vector3.new(2.8, 1.5, 0.16),
			cf = sensorCF * CFrame.new(0, 2.2, -1.25),
			color = Color3.fromRGB(14, 18, 26),
			material = Enum.Material.SmoothPlastic,
			parent = sensorModel,
			canCollide = false,
		})
		screen.CanQuery = false

		local gui = Instance.new("SurfaceGui")
		gui.Name = "WeatherSensorGui"
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 36
		gui.Parent = screen

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
		bg.BackgroundTransparency = 0.08
		bg.BorderSizePixel = 0
		bg.Parent = gui

		local stroke = Instance.new("UIStroke")
		stroke.Color = WEATHER_SENSOR_IDLE_COLOR
		stroke.Thickness = 2.5
		stroke.Parent = bg

		local titleLabel = Instance.new("TextLabel")
		titleLabel.Name = "TitleLabel"
		titleLabel.Size = UDim2.fromScale(0.94, 0.28)
		titleLabel.Position = UDim2.fromScale(0.03, 0.05)
		titleLabel.BackgroundTransparency = 1
		titleLabel.Text = "◆ WETTER-SENSOR"
		titleLabel.TextColor3 = WEATHER_SENSOR_IDLE_COLOR
		titleLabel.TextScaled = true
		titleLabel.Font = Enum.Font.GothamBold
		titleLabel.Parent = bg

		local modeLabel = Instance.new("TextLabel")
		modeLabel.Name = "ModeLabel"
		modeLabel.Size = UDim2.fromScale(0.94, 0.34)
		modeLabel.Position = UDim2.fromScale(0.03, 0.33)
		modeLabel.BackgroundTransparency = 1
		modeLabel.Text = "◆ STANDBY"
		modeLabel.TextColor3 = WEATHER_SENSOR_IDLE_COLOR
		modeLabel.TextScaled = true
		modeLabel.Font = Enum.Font.GothamBold
		modeLabel.Parent = bg

		local bonusLabel = Instance.new("TextLabel")
		bonusLabel.Name = "BonusLabel"
		bonusLabel.Size = UDim2.fromScale(0.94, 0.26)
		bonusLabel.Position = UDim2.fromScale(0.03, 0.68)
		bonusLabel.BackgroundTransparency = 1
		bonusLabel.Text = "STANDARDBETRIEB (1.0×)"
		bonusLabel.TextColor3 = Color3.fromRGB(220, 230, 242)
		bonusLabel.TextScaled = true
		bonusLabel.Font = Enum.Font.GothamBold
		bonusLabel.Parent = bg

		local sensorAssetName = (AssetRegistry.NAMES :: any).PitWeatherSensorArray
		if
			type(sensorAssetName) == "string"
			and AssetRegistry.cloneVisual(sensorAssetName, sensorCF, sensorModel)
		then
			_hideModelParts(procSensor)
		end

		table.insert(_weatherSensors, {
			beacon = beacon,
			light = sensorLight,
			titleLabel = titleLabel,
			modeLabel = modeLabel,
			bonusLabel = bonusLabel,
			stroke = stroke,
		})
	end
end

function WorldBuilderService.setAerialBoosterRingHandler(handler: (Player, BasePart) -> ()): ()
	_aerialBoosterRingHandler = handler
end

function WorldBuilderService.setTelemetryConsoleHandler(handler: ((Player) -> ())?): ()
	_telemetryConsoleHandler = handler
end

function WorldBuilderService.updatePitHologram(
	title: string,
	subtitle: string,
	accentColor: Color3
): ()
	if _pitHoloRing and _pitHoloRing.Parent then
		_pitHoloRing.Color = accentColor
	end
	for _, lbl in ipairs(_pitHoloLabels) do
		if lbl.Parent then
			lbl.Text = string.format("%s\n%s", title, subtitle)
			lbl.TextColor3 = accentColor
		end
	end
end

function WorldBuilderService.updateMutatorBeacons(color: Color3): ()
	for _, emitter in ipairs(_mutatorBeaconEmitters) do
		if emitter.Parent then
			emitter.Color = color
		end
	end
	for _, light in ipairs(_mutatorBeaconLights) do
		if light.Parent then
			light.Color = color
		end
	end
end

function WorldBuilderService.getArenaFolder(): Folder
	if not _arenaFolder then
		_buildWorld()
	end
	return _arenaFolder :: Folder
end

function WorldBuilderService.getSteamGeyserPositions(): { Vector3 }
	if #_geyserPositions == 0 then
		local fallback: { Vector3 } = {}
		for _, gAng in ipairs(STEAM_GEYSER_ANGLES) do
			table.insert(
				fallback,
				Vector3.new(
					math.cos(gAng) * STEAM_GEYSER_RADIUS,
					STEAM_GEYSER_Y,
					math.sin(gAng) * STEAM_GEYSER_RADIUS
				)
			)
		end
		return fallback
	end
	return table.clone(_geyserPositions)
end

function WorldBuilderService.getDroneLandingPadPositions(): { Vector3 }
	if #_droneLandingPadPositions == 0 then
		local fallback: { Vector3 } = {}
		for dockIdx = 1, TitanConfig.DOCK_COUNT do
			local dAngle = TitanConfig.dockAngle(dockIdx)
			local dPos = Vector3.new(
				math.cos(dAngle) * TitanConfig.DOCK_RADIUS,
				TitanConfig.DOCK_HEIGHT - 0.5,
				math.sin(dAngle) * TitanConfig.DOCK_RADIUS
			)
			local dockCF = CFrame.lookAt(dPos, Vector3.new(0, dPos.Y, 0))
			local padCF = dockCF * CFrame.new(7.4, 0.7, -9.4)
			table.insert(fallback, padCF.Position + Vector3.new(0, 1.4, 0))
		end
		return fallback
	end
	return table.clone(_droneLandingPadPositions)
end

function WorldBuilderService.getDroneLandingPadPosition(dockIndex: number): Vector3?
	local positions = WorldBuilderService.getDroneLandingPadPositions()
	return positions[dockIndex]
end

function WorldBuilderService.setGeyserRingState(
	telegraph: boolean,
	active: boolean,
	geyserIndices: { number }?
): ()
	local activeSet: { [number]: boolean }? = nil
	if geyserIndices and #geyserIndices > 0 then
		local map: { [number]: boolean } = {}
		for _, idx in ipairs(geyserIndices) do
			map[idx] = true
		end
		activeSet = map
	end

	for idx, ring in pairs(_geyserGlowRings) do
		if ring.Parent then
			local selected = activeSet == nil or activeSet[idx] == true
			if active and selected then
				ring.Color = Color3.fromRGB(185, 250, 255)
				ring.Transparency = 0.05
			elseif telegraph and selected then
				ring.Color = Color3.fromRGB(255, 165, 38)
				ring.Transparency = 0.08
			else
				ring.Color = Color3.fromRGB(72, 185, 220)
				ring.Transparency = 0.25
			end
		end
	end
end

function WorldBuilderService.setAcidRising(rising: boolean): ()
	_acidRising = rising and FeatureFlags.ACID_RISE
end

function WorldBuilderService.setAcidOverride(color: Color3?, minHeight: number?): ()
	_acidColorOverride = color
	_acidHeightOverride = minHeight
	if _acidPart and _acidPart.Parent then
		_acidPart.Color = color or Color3.fromRGB(90, 255, 75)
	end
end

function WorldBuilderService.getAcidState(): (number, boolean)
	return _acidY, _acidRising
end

function WorldBuilderService.setResonanceNodesActive(active: boolean): ()
	_resonanceNodesActive = active
	for _, node in ipairs(_resonanceNodes) do
		node.beam.Enabled = active
		if active then
			node.core.Color = RESONANCE_ACTIVE_GOLD
			node.light.Color = RESONANCE_ACTIVE_GOLD
			node.light.Brightness = 3.0
			node.light.Range = 28
			node.label.TextColor3 = RESONANCE_ACTIVE_GOLD
			node.label.Text = string.format("RESONANCE #%d\nAKTIV", node.index)
		else
			node.core.Color = RESONANCE_IDLE_CYAN
			node.light.Color = RESONANCE_IDLE_CYAN
			node.light.Brightness = 1.8
			node.light.Range = 18
			node.label.TextColor3 = RESONANCE_IDLE_CYAN
			node.label.Text = string.format("RESONANCE #%d", node.index)
		end
	end
end

function WorldBuilderService.setPitGratesOverheated(active: boolean): ()
	local targetColor = if active then PIT_OVERHEAT_ORANGE else PIT_IDLE_CYAN
	local grateBrightness = if active then 3.6 else 1.4
	local grateRange = if active then 28 else 18
	local conduitBrightness = if active then 2.4 else 1.1
	local particleColors = if active
		then ColorSequence.new(PIT_OVERHEAT_ORANGE, Color3.fromRGB(255, 58, 18))
		else ColorSequence.new(PIT_IDLE_CYAN, Color3.fromRGB(160, 245, 255))

	for _, core in ipairs(_pitCoolingGrateCores) do
		if core.Parent then
			core.Color = targetColor
		end
	end
	for _, light in ipairs(_pitCoolingGrateLights) do
		if light.Parent then
			light.Color = targetColor
			light.Brightness = grateBrightness
			light.Range = grateRange
		end
	end
	for _, emitter in ipairs(_pitCoolingGrateEmitters) do
		if emitter.Parent then
			emitter.Color = particleColors
			emitter.Rate = if active then 28 else 4
			emitter.Enabled = active
		end
	end
	for _, segment in ipairs(_pitPowerConduitSegments) do
		if segment.Parent then
			segment.Color = targetColor
		end
	end
	for _, light in ipairs(_pitPowerConduitLights) do
		if light.Parent then
			light.Color = targetColor
			light.Brightness = conduitBrightness
		end
	end
end

local function _applyArenaStatusPylons(title: string, detail: string, accentColor: Color3): ()
	for _, pylon in ipairs(_arenaStatusPylons) do
		if pylon.statusTitleLabel.Parent then
			pylon.statusTitleLabel.Text = title
			pylon.statusTitleLabel.TextColor3 = accentColor
		end
		if pylon.statusDetailLabel.Parent then
			pylon.statusDetailLabel.Text = detail
		end
		if pylon.beaconPart.Parent then
			pylon.beaconPart.Color = accentColor
		end
		if pylon.pointLight.Parent then
			pylon.pointLight.Color = accentColor
		end
	end
end

function WorldBuilderService.isArenaStatusPylonPriorityActive(): boolean
	if _arenaPylonLockMode ~= nil and os.clock() < _arenaPylonLockUntil then
		return true
	end
	if _arenaPylonLockMode ~= nil then
		_arenaPylonLockMode = nil
		_arenaPylonLockUntil = 0
	end
	return false
end

function WorldBuilderService.setArenaStatusPylonPriority(
	mode: "Stagger" | "Execution",
	title: string,
	detail: string,
	accentColor: Color3,
	durationSec: number
): ()
	if
		mode == "Stagger"
		and _arenaPylonLockMode == "Execution"
		and os.clock() < _arenaPylonLockUntil
	then
		return
	end
	_arenaPylonLockMode = mode
	_arenaPylonLockUntil = os.clock() + math.max(0.1, durationSec)
	_applyArenaStatusPylons(title, detail, accentColor)
end

function WorldBuilderService.clearArenaStatusPylonPriority(mode: ("Stagger" | "Execution")?): ()
	if mode == nil or _arenaPylonLockMode == mode then
		_arenaPylonLockMode = nil
		_arenaPylonLockUntil = 0
	end
end

function WorldBuilderService.updateArenaStatusPylons(
	title: string,
	detail: string,
	accentColor: Color3
): ()
	if WorldBuilderService.isArenaStatusPylonPriorityActive() then
		return
	end
	_applyArenaStatusPylons(title, detail, accentColor)
end

function WorldBuilderService.setArenaFloodlightMode(mode: ArenaFloodlightMode): ()
	_arenaFloodlightToken += 1
	local token = _arenaFloodlightToken

	local color: Color3
	local brightness: number
	local angle: number
	local range: number
	local lookAtCenter = false

	if mode == "Overload" then
		color = Color3.fromRGB(255, 105, 32)
		brightness = 5.2
		angle = 54
		range = 155
	elseif mode == "Stagger" then
		color = Color3.fromRGB(90, 245, 255)
		brightness = 6.2
		angle = 38
		range = 165
		lookAtCenter = true
	elseif mode == "Execution" then
		color = Color3.fromRGB(255, 215, 75)
		brightness = 7.5
		angle = 46
		range = 170
	else
		color = Color3.fromRGB(255, 240, 210)
		brightness = 3.2
		angle = 58
		range = 140
	end

	local staggerTarget = Vector3.new(0, 14, 0)
	for _, entry in ipairs(_arenaFloodlights) do
		_cancelFloodlightTweens(entry)
		if _arenaFloodlightToken ~= token then
			return
		end

		if entry.headPart.Parent then
			local targetCFrame = if lookAtCenter
				then CFrame.lookAt(entry.baseCFrame.Position, staggerTarget)
				else entry.baseCFrame
			local headTween = TweenService:Create(entry.headPart, FLOODLIGHT_HEAD_TWEEN_INFO, {
				CFrame = targetCFrame,
			})
			entry.headTween = headTween
			headTween:Play()
		end
		if entry.lensPart.Parent then
			local lensTween = TweenService:Create(entry.lensPart, FLOODLIGHT_LIGHT_TWEEN_INFO, {
				Color = color,
			})
			entry.lensTween = lensTween
			lensTween:Play()
		end
		if entry.spotLight.Parent then
			local lightTween = TweenService:Create(entry.spotLight, FLOODLIGHT_LIGHT_TWEEN_INFO, {
				Color = color,
				Brightness = brightness,
				Angle = angle,
				Range = range,
			})
			entry.lightTween = lightTween
			lightTween:Play()
		end
	end

	if mode == "Overload" then
		task.spawn(function()
			task.wait(0.36)
			local elapsed = 0
			while _arenaFloodlightToken == token do
				local dt = task.wait(0.08)
				if _arenaFloodlightToken ~= token then
					break
				end
				elapsed += dt
				local pulse = 5.1 + 0.7 * math.sin(elapsed * 6.5)
				for _, entry in ipairs(_arenaFloodlights) do
					if entry.spotLight.Parent then
						entry.spotLight.Brightness = pulse
					end
				end
			end
		end)
	elseif mode == "Execution" then
		task.delay(2.2, function()
			if _arenaFloodlightToken == token then
				WorldBuilderService.setArenaFloodlightMode("Idle")
			end
		end)
	end
end

local function _readRailgunReady(modelName: string): boolean?
	local model = Workspace:FindFirstChild(modelName, true)
	if not model then
		return nil
	end
	local prompt = model:FindFirstChild("FireRailgunPrompt", true)
	if prompt and prompt:IsA("ProximityPrompt") then
		return prompt.Enabled
	end
	return nil
end

local function _applyBadgeVisual(lbl: TextLabel, stroke: UIStroke, text: string, color: Color3): ()
	lbl.Text = text
	lbl.TextColor3 = color
	stroke.Color = color
end

function WorldBuilderService.updateTelemetryConsoleDisplay(snapshot: TelemetryConsoleSnapshot): ()
	if snapshot.active ~= nil then
		_telemetryState.active = snapshot.active
	end
	if snapshot.titanName ~= nil then
		_telemetryState.titanName = snapshot.titanName
	end
	if snapshot.rarityLabel ~= nil then
		_telemetryState.rarityLabel = snapshot.rarityLabel
	end
	if snapshot.integrityPercent ~= nil then
		_telemetryState.integrityPercent = math.clamp(snapshot.integrityPercent, 0, 100)
	end
	if snapshot.remainingBreakGroups ~= nil then
		_telemetryState.remainingBreakGroups = math.max(0, snapshot.remainingBreakGroups)
	end
	if snapshot.totalBreakGroups ~= nil then
		_telemetryState.totalBreakGroups = math.max(0, snapshot.totalBreakGroups)
	end
	if snapshot.coreExposed ~= nil then
		_telemetryState.coreExposed = snapshot.coreExposed
	end
	if snapshot.coreHarvested ~= nil then
		_telemetryState.coreHarvested = snapshot.coreHarvested
	end
	if snapshot.nextSpawnIn ~= nil then
		_telemetryState.nextSpawnIn = math.max(0, snapshot.nextSpawnIn)
	end
	if snapshot.mutatorBadge ~= nil then
		_telemetryState.mutatorBadge = snapshot.mutatorBadge
	end
	if snapshot.mutatorColor ~= nil then
		_telemetryState.mutatorColor = snapshot.mutatorColor
	end
	if snapshot.overloadActive ~= nil then
		_telemetryState.overloadActive = snapshot.overloadActive
	end
	if snapshot.geyserStage ~= nil then
		_telemetryState.geyserStage = snapshot.geyserStage
	end
	if snapshot.staggerActive ~= nil then
		_telemetryState.staggerActive = snapshot.staggerActive
	end
	if snapshot.executionActive ~= nil then
		_telemetryState.executionActive = snapshot.executionActive
	end
	if snapshot.railgunWestReady ~= nil then
		_telemetryState.railgunWestReady = snapshot.railgunWestReady
	else
		local west = _readRailgunReady("PitRailgun_West")
		if west ~= nil then
			_telemetryState.railgunWestReady = west
		end
	end
	if snapshot.railgunEastReady ~= nil then
		_telemetryState.railgunEastReady = snapshot.railgunEastReady
	else
		local east = _readRailgunReady("PitRailgun_East")
		if east ~= nil then
			_telemetryState.railgunEastReady = east
		end
	end
	if snapshot.coopSynergyActive ~= nil then
		_telemetryState.coopSynergyActive = snapshot.coopSynergyActive
	end
	if snapshot.coopPlayerCount ~= nil then
		_telemetryState.coopPlayerCount = math.max(0, snapshot.coopPlayerCount)
	end
	if snapshot.coopMultiplier ~= nil then
		_telemetryState.coopMultiplier = snapshot.coopMultiplier
	end
	if snapshot.synergyOverdriveActive ~= nil then
		_telemetryState.synergyOverdriveActive = snapshot.synergyOverdriveActive
	end

	local refs = _telemetryConsoleRefs
	if not refs or not refs.hpFill.Parent then
		return
	end

	local state = _telemetryState
	local hpPct = if state.active then state.integrityPercent else 0
	local hpRatio = math.clamp(hpPct / 100, 0, 1)
	local hpColor: Color3
	if not state.active then
		hpColor = Color3.fromRGB(95, 130, 165)
	elseif hpPct <= 15 then
		hpColor = Color3.fromRGB(255, 55, 55)
	elseif hpPct < 40 then
		hpColor = Color3.fromRGB(255, 105, 32)
	elseif hpPct <= 75 then
		hpColor = Color3.fromRGB(255, 195, 55)
	else
		hpColor = Color3.fromRGB(0, 225, 255)
	end

	-- Zone 1: Titan Status & HP Bar
	if state.active then
		refs.titanNameLabel.Text = string.upper(state.titanName)
		refs.titanTierLabel.Text = string.upper(state.rarityLabel)
		refs.hpTextLabel.Text = string.format("%d%% HP", hpPct)
		refs.partsLabel.Text =
			string.format("TEILE: %d/%d", state.remainingBreakGroups, state.totalBreakGroups)
		if state.coreHarvested then
			refs.coreLabel.Text = "KERN: GEERNTET"
			refs.coreLabel.TextColor3 = Color3.fromRGB(110, 240, 170)
		elseif state.coreExposed then
			refs.coreLabel.Text = "KERN: OFFEN!"
			refs.coreLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
		else
			refs.coreLabel.Text = "KERN: VERSIEGELT"
			refs.coreLabel.TextColor3 = Color3.fromRGB(255, 195, 70)
		end
	else
		refs.titanNameLabel.Text = "KEIN TITAN AKTIV"
		refs.titanTierLabel.Text = "STANDBY"
		refs.hpTextLabel.Text = string.format("RESPAWN IN %ds", state.nextSpawnIn)
		refs.partsLabel.Text = "TEILE: 0/0"
		refs.coreLabel.Text = "KERN: STANDBY"
		refs.coreLabel.TextColor3 = Color3.fromRGB(130, 165, 195)
	end

	if _telemetryHpTween then
		_telemetryHpTween:Cancel()
	end
	local hpTween = TweenService:Create(
		refs.hpFill,
		TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Size = UDim2.fromScale(hpRatio, 1),
			BackgroundColor3 = hpColor,
		}
	)
	_telemetryHpTween = hpTween
	hpTween:Play()

	-- Zone 2: Phase & Resonance Indicator + Active Mutator
	local phaseText: string
	local phaseColor: Color3
	if not state.active then
		phaseText = "STANDBY"
		phaseColor = Color3.fromRGB(130, 170, 205)
	elseif state.executionActive then
		phaseText = "STAGGER EXECUTION"
		phaseColor = Color3.fromRGB(255, 215, 75)
	elseif state.staggerActive then
		phaseText = "RESONANCE STAGGER 1.5×"
		phaseColor = Color3.fromRGB(0, 235, 255)
	elseif state.overloadActive then
		phaseText = "OVERLOAD +25%"
		phaseColor = Color3.fromRGB(255, 105, 32)
	else
		phaseText = "NORMAL"
		phaseColor = Color3.fromRGB(70, 225, 175)
	end
	_applyBadgeVisual(refs.phaseBadge, refs.phaseStroke, phaseText, phaseColor)
	_applyBadgeVisual(
		refs.mutatorBadge,
		refs.mutatorStroke,
		"MUT: " .. string.upper(state.mutatorBadge),
		state.mutatorColor
	)

	-- Zone 3: Readiness Strip
	local geyserText: string
	local geyserColor: Color3
	if state.geyserStage == "Active" then
		geyserText = "GEYSIR: AKTIV"
		geyserColor = Color3.fromRGB(95, 240, 255)
	elseif state.geyserStage == "Telegraph" then
		geyserText = "GEYSIR: DRUCK+"
		geyserColor = Color3.fromRGB(255, 195, 55)
	elseif state.geyserStage == "Cooldown" then
		geyserText = "GEYSIR: LÄDT"
		geyserColor = Color3.fromRGB(255, 120, 60)
	else
		geyserText = "GEYSIR: RUHE"
		geyserColor = Color3.fromRGB(130, 170, 200)
	end
	_applyBadgeVisual(refs.geyserBadge, refs.geyserStroke, geyserText, geyserColor)

	local wStr = if state.railgunWestReady then "OK" else "--"
	local eStr = if state.railgunEastReady then "OK" else "--"
	local rgColor = if state.railgunWestReady and state.railgunEastReady
		then Color3.fromRGB(0, 225, 255)
		elseif state.railgunWestReady or state.railgunEastReady then Color3.fromRGB(
			255,
			195,
			55
		)
		else Color3.fromRGB(255, 90, 90)
	_applyBadgeVisual(
		refs.railgunBadge,
		refs.railgunStroke,
		string.format("RG W:%s · O:%s", wStr, eStr),
		rgColor
	)

	local coopText: string
	local coopColor: Color3
	if state.synergyOverdriveActive then
		coopText = "SYNERGY +25%!"
		coopColor = Color3.fromRGB(255, 205, 65)
	elseif state.coopSynergyActive and state.coopPlayerCount >= 2 then
		coopText = string.format("CO-OP: %.1f× (%d)", state.coopMultiplier, state.coopPlayerCount)
		coopColor = Color3.fromRGB(90, 235, 190)
	else
		coopText = "CO-OP: SOLO"
		coopColor = Color3.fromRGB(130, 170, 200)
	end
	_applyBadgeVisual(refs.coopBadge, refs.coopStroke, coopText, coopColor)

	local frameAccent = if state.active then phaseColor else hpColor
	refs.bgStroke.Color = frameAccent
	if refs.consoleLight.Parent then
		refs.consoleLight.Color = frameAccent
	end
end

local function _applyCapacitorBankVisual(
	entry: RailgunCapacitorBankEntry,
	color: Color3,
	brightness: number,
	range: number,
	activeBars: number
): ()
	for _, coil in ipairs(entry.coils) do
		if coil.Parent then
			coil.Color = color
		end
	end
	for idx, bar in ipairs(entry.chargeBars) do
		if bar.Parent then
			if idx <= activeBars then
				bar.Color = color
				bar.Transparency = 0
			else
				bar.Color = CAPACITOR_IDLE_COLOR
				bar.Transparency = 0.55
			end
		end
	end
	if entry.light.Parent then
		entry.light.Color = color
		entry.light.Brightness = brightness
		entry.light.Range = range
	end
end

function WorldBuilderService.setRailgunCapacitorState(
	state: RailgunCapacitorState,
	side: ("West" | "East")?
): ()
	for bankSide, entry in pairs(_railgunCapacitorBanks) do
		if not side or bankSide == side then
			entry.state = state
			if state == "Idle" then
				_applyCapacitorBankVisual(entry, CAPACITOR_IDLE_COLOR, 0.8, 14, 1)
			elseif state == "Charging" then
				_applyCapacitorBankVisual(entry, CAPACITOR_CHARGING_COLOR, 2.0, 20, 2)
			elseif state == "Ready" then
				_applyCapacitorBankVisual(entry, CAPACITOR_READY_COLOR, 3.0, 24, #entry.chargeBars)
			elseif state == "Overcharged" then
				_applyCapacitorBankVisual(entry, RESONANCE_ACTIVE_GOLD, 3.8, 30, #entry.chargeBars)
			end
		end
	end
end

function WorldBuilderService.triggerCoreExtractionPodPulse(dockIndex: number): ()
	local entry = _coreExtractionPods[dockIndex]
	if not entry then
		return
	end

	entry.token += 1
	local token = entry.token
	local upInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local midInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	local downInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

	if entry.light.Parent then
		TweenService:Create(entry.light, upInfo, {
			Color = POD_PULSE_GOLD,
			Brightness = 4.2,
			Range = 22,
		}):Play()
	end
	for _, ring in ipairs(entry.rings) do
		if ring.Parent then
			TweenService:Create(ring, upInfo, { Color = POD_PULSE_GOLD }):Play()
		end
	end

	task.delay(0.2, function()
		if entry.token ~= token then
			return
		end
		if entry.light.Parent then
			TweenService:Create(entry.light, midInfo, {
				Color = POD_PULSE_CYAN,
				Brightness = 3.2,
				Range = 18,
			}):Play()
		end
		for _, ring in ipairs(entry.rings) do
			if ring.Parent then
				TweenService:Create(ring, midInfo, { Color = POD_PULSE_CYAN }):Play()
			end
		end
	end)

	task.delay(0.55, function()
		if entry.token ~= token then
			return
		end
		if entry.light.Parent then
			TweenService:Create(entry.light, downInfo, {
				Color = POD_IDLE_RING_CYAN,
				Brightness = 1.4,
				Range = 14,
			}):Play()
		end
		for idx, ring in ipairs(entry.rings) do
			if ring.Parent then
				TweenService:Create(ring, downInfo, {
					Color = entry.baseColors[idx] or POD_IDLE_RING_CYAN,
				}):Play()
			end
		end
	end)
end

function WorldBuilderService.setContractTerminalHandler(fn: ((Player) -> ())?): ()
	_contractTerminalHandler = fn
end

function WorldBuilderService.setMonumentPrestigeHandler(fn: ((Player) -> ())?): ()
	_monumentPrestigeHandler = fn
end

function WorldBuilderService.updateMonumentPrestigeDisplay(
	kills: number,
	buffActive: boolean,
	remainingSec: number
): ()
	local milestoneProgress = kills % 3
	for _, ref in ipairs(_monumentPrestigeDisplays) do
		if ref.killLabel.Parent then
			ref.killLabel.Text = string.format("TITAN-KILLS: %d  (%d/3)", kills, milestoneProgress)
		end
		if ref.statusLabel.Parent then
			if buffActive then
				ref.statusLabel.Text = string.format(
					"★ SEGEN AKTIV: +15%% CASH & +10%% SPEED (%.0fs)",
					math.max(0, remainingSec)
				)
				ref.statusLabel.TextColor3 = Color3.fromRGB(255, 224, 92)
			else
				ref.statusLabel.Text = "3 KILLS = +15% CASH & +10% SALVAGE-SPEED"
				ref.statusLabel.TextColor3 = Color3.fromRGB(190, 225, 255)
			end
		end
		if ref.stroke.Parent then
			ref.stroke.Color = if buffActive
				then Color3.fromRGB(255, 215, 75)
				else Color3.fromRGB(215, 165, 55)
		end
		if ref.light and ref.light.Parent then
			ref.light.Color = if buffActive
				then Color3.fromRGB(255, 215, 75)
				else Color3.fromRGB(235, 175, 65)
			ref.light.Brightness = if buffActive then 2.2 else 1.35
		end
	end
end

function WorldBuilderService.updateContractTerminalDisplay(entries: { ContractTerminalEntry }): ()
	local refs = _contractTerminalRefs
	if not refs then
		return
	end

	local count = math.min(#refs.rows, #entries)
	refs.emptyLabel.Visible = (count == 0)

	local hasReady = false
	for idx, row in ipairs(refs.rows) do
		local entry = entries[idx]
		if entry and idx <= 3 then
			row.rowFrame.Visible = true
			row.titleLabel.Text = entry.title
			row.progressLabel.Text = entry.progressText
			row.rewardLabel.Text = entry.rewardText
			if entry.completed then
				hasReady = true
				row.rowFrame.BackgroundColor3 = Color3.fromRGB(28, 34, 22)
				row.rowStroke.Color = Color3.fromRGB(255, 215, 75)
				row.progressLabel.TextColor3 = Color3.fromRGB(130, 255, 145)
			else
				row.rowFrame.BackgroundColor3 = Color3.fromRGB(18, 28, 42)
				row.rowStroke.Color = Color3.fromRGB(0, 195, 235)
				row.progressLabel.TextColor3 = Color3.fromRGB(95, 235, 255)
			end
		else
			row.rowFrame.Visible = false
		end
	end

	if refs.light.Parent then
		refs.light.Color = if hasReady
			then Color3.fromRGB(255, 215, 75)
			else Color3.fromRGB(55, 225, 255)
	end
end

function WorldBuilderService.setShieldGeneratorState(index: number, active: boolean): ()
	local entry = _shieldGenerators[index]
	if not entry then
		return
	end
	entry.active = active
	local targetColor = if active then SHIELD_GEN_ACTIVE_COLOR else SHIELD_GEN_BROKEN_COLOR
	for _, corePart in ipairs(entry.cores) do
		if corePart.Parent then
			corePart.Color = targetColor
			corePart.Transparency = if active then 0 else 0.45
		end
	end
	if entry.light.Parent then
		entry.light.Color = targetColor
		entry.light.Brightness = if active then 2.8 else 0.25
		entry.light.Range = if active then 24 else 14
	end
end

function WorldBuilderService.setHazardSirensActive(mode: HazardSirenMode): ()
	_hazardSirenToken += 1
	_hazardSirenMode = mode
	if mode == "Idle" then
		for _, entry in ipairs(_hazardSirenBeacons) do
			if entry.lens.Parent then
				entry.lens.Color = SIREN_IDLE_COLOR
				entry.lens.CFrame = entry.lensPivot
			end
			if entry.light.Parent then
				entry.light.Color = SIREN_IDLE_COLOR
				entry.light.Brightness = 0.6
				entry.light.Range = 22
			end
		end
	end
end

function WorldBuilderService.setSteamManifoldState(mode: SteamManifoldMode): ()
	_steamManifoldMode = mode
	local color = if mode == "Overdrive" then MANIFOLD_OVERDRIVE_A else MANIFOLD_IDLE_COLOR
	local brightness = if mode == "Overdrive" then 2.2 else 0.7
	local range = if mode == "Overdrive" then 26 else 18
	for _, entry in ipairs(_steamManifolds) do
		for _, valve in ipairs(entry.valves) do
			if valve.Parent then
				valve.Color = color
			end
		end
		if entry.light.Parent then
			entry.light.Color = color
			entry.light.Brightness = brightness
			entry.light.Range = range
		end
	end
end

function WorldBuilderService.setMagneticArcCoilsState(mode: MagneticArcCoilMode): ()
	_magneticArcCoilMode = mode
	local color = if mode == "Surge"
		then ARC_COIL_SURGE_A
		elseif mode == "Charging" then ARC_COIL_CHARGING_COLOR
		else ARC_COIL_IDLE_COLOR
	local brightness = if mode == "Surge" then 3.2 elseif mode == "Charging" then 2.0 else 0.6
	local range = if mode == "Surge" then 36 elseif mode == "Charging" then 28 else 18
	for _, entry in ipairs(_magneticArcCoils) do
		for _, coilPart in ipairs(entry.coils) do
			if coilPart.Parent then
				coilPart.Color = color
			end
		end
		if entry.light.Parent then
			entry.light.Color = color
			entry.light.Brightness = brightness
			entry.light.Range = range
		end
	end
end

function WorldBuilderService.setEndgameCounterCallback(cb: ((Player, number) -> ())?): ()
	_endgameCounterCallback = cb
end

function WorldBuilderService.setEndgameCounterNodeState(mode: EndgameCounterNodeMode): ()
	_endgameCounterNodeMode = mode
	local color: Color3
	local brightness: number
	local range: number
	local statusText: string
	local actionText: string

	if mode == "VoidPull" then
		color = COUNTER_NODE_VOID_COLOR
		brightness = 3.4
		range = 32
		statusText = "⚡ VOID-SOG KONTERN!"
		actionText = "⚡ VOID KONTERN"
	elseif mode == "SolarFlareSweep" then
		color = COUNTER_NODE_SOLAR_COLOR
		brightness = 3.6
		range = 34
		statusText = "★ SOLAR-FLARE KONTERN!"
		actionText = "★ SOLAR KONTERN"
	elseif mode == "Countered" then
		color = COUNTER_NODE_COUNTERED_COLOR
		brightness = 3.0
		range = 28
		statusText = "✓ +25% SCHADEN (8s)"
		actionText = "✓ GEKONTERT"
	else
		color = COUNTER_NODE_IDLE_COLOR
		brightness = 1.4
		range = 20
		statusText = "BEREITSCHAFT"
		actionText = "Kontern"
	end

	for _, entry in ipairs(_endgameCounterNodes) do
		if entry.emitterRing.Parent then
			entry.emitterRing.Color = color
		end
		if entry.light.Parent then
			entry.light.Color = color
			entry.light.Brightness = brightness
			entry.light.Range = range
		end
		if entry.titleLabel.Parent then
			entry.titleLabel.TextColor3 = color
		end
		if entry.statusLabel.Parent then
			entry.statusLabel.Text = statusText
			entry.statusLabel.TextColor3 = if mode == "Idle"
				then Color3.fromRGB(185, 220, 240)
				else color
		end
		if entry.stroke.Parent then
			entry.stroke.Color = color
		end
		if entry.prompt.Parent then
			entry.prompt.ActionText = actionText
		end
	end
end

function WorldBuilderService.setPrestigeSeasonCallback(cb: ((Player) -> ())?): ()
	_prestigeSeasonCallback = cb
end

function WorldBuilderService.setFlashDealCallback(cb: ((Player) -> ())?): ()
	_flashDealCallback = cb
end

function WorldBuilderService.updateFlashDealDisplay(
	title: string,
	bonusText: string,
	remainingText: string
): ()
	local refs = _flashDealRefs
	if not refs then
		return
	end
	if refs.titleLabel.Parent then
		refs.titleLabel.Text = title
	end
	if refs.bonusLabel.Parent then
		refs.bonusLabel.Text = bonusText
	end
	if refs.timerLabel.Parent then
		refs.timerLabel.Text = "◆ RESTZEIT: " .. remainingText
	end
end

function WorldBuilderService.setMutationCodexCallback(cb: ((Player) -> ())?): ()
	_mutationCodexCallback = cb
end

function WorldBuilderService.updateMutationCodexDisplay(
	leader: string,
	total: number,
	bonusPct: number
): ()
	local refs = _mutationCodexRefs
	if not refs then
		return
	end
	if refs.leaderLabel.Parent then
		refs.leaderLabel.Text = "◆ ANFÜHRER: " .. leader
	end
	if refs.totalLabel.Parent then
		refs.totalLabel.Text = string.format("ZERSTÖRT: %d", total)
	end
	if refs.bonusLabel.Parent then
		refs.bonusLabel.Text = string.format("MASTERY BONUS: +%d%%", bonusPct)
	end
end

function WorldBuilderService.updatePrestigeSeasonBoard(
	entries: { PrestigeSeasonEntry },
	rushStatus: string?
): ()
	local refs = _prestigeSeasonRefs
	if not refs then
		return
	end

	if rushStatus and refs.rushHeaderLabel.Parent then
		refs.rushHeaderLabel.Text = rushStatus
	end

	local count = math.min(#refs.rows, #entries)
	refs.emptyLabel.Visible = (count == 0)

	for idx, row in ipairs(refs.rows) do
		local entry = entries[idx]
		if entry then
			row.rowFrame.Visible = true
			row.nameLabel.Text = entry.name
			row.scoreLabel.Text = string.format("%d PTS", math.floor(math.max(0, entry.score)))
		else
			row.rowFrame.Visible = false
		end
	end
end

function WorldBuilderService.setBossRushWorldState(mode: BossRushWorldMode): ()
	_bossRushWorldMode = mode
	local color: Color3
	local brightness: number
	local range: number
	local statusHeader: string

	if mode == "Stage1" then
		color = BOSS_RUSH_STAGE1_COLOR
		brightness = 2.8
		range = 32
		statusHeader = "★ BOSS RUSH 1/3 — +35% CASH"
	elseif mode == "Stage2" then
		color = BOSS_RUSH_STAGE2_COLOR
		brightness = 3.2
		range = 36
		statusHeader = "⚡ BOSS RUSH 2/3 — +35% CASH"
	elseif mode == "Stage3" then
		color = BOSS_RUSH_STAGE3_COLOR
		brightness = 3.8
		range = 42
		statusHeader = "★ BOSS RUSH 3/3 — FINALE +35% CASH"
	elseif mode == "Victory" then
		color = BOSS_RUSH_VICTORY_COLOR
		brightness = 3.4
		range = 38
		statusHeader = "✓ BOSS RUSH SIEG — PRESTIGE BONUS!"
	else
		color = BOSS_RUSH_IDLE_COLOR
		brightness = 1.5
		range = 24
		statusHeader = "◆ BOSS RUSH: STANDBY"
	end

	for _, entry in ipairs(_bossRushLandmarks) do
		for _, emitter in ipairs(entry.emitters) do
			if emitter.Parent then
				emitter.Color = color
			end
		end
		for _, light in ipairs(entry.lights) do
			if light.Parent then
				light.Color = color
				light.Brightness = brightness
				light.Range = range
			end
		end
	end

	local refs = _prestigeSeasonRefs
	if refs then
		if refs.rushHeaderLabel.Parent then
			refs.rushHeaderLabel.Text = statusHeader
			refs.rushHeaderLabel.TextColor3 = color
		end
		if refs.rootStroke.Parent then
			refs.rootStroke.Color = color
		end
		if refs.light.Parent then
			refs.light.Color = color
			refs.light.Brightness = if mode == "Idle" then 1.6 else 2.6
		end
	end
end

function WorldBuilderService.setFinisherChainPylonState(count: number): ()
	local clamped = math.clamp(math.floor(count + 0.5), 0, 5)
	local activeColor = if clamped >= 5
		then CHAIN_PYLON_GOLD_COLOR
		elseif clamped == 4 then CHAIN_PYLON_MAGENTA_COLOR
		elseif clamped >= 1 then CHAIN_PYLON_AMBER_COLOR
		else CHAIN_PYLON_IDLE_COLOR

	local statusText = if clamped >= 5
		then "★ APEX CHAIN ×5"
		elseif clamped >= 1 then string.format(
			"⚡ CHAIN ×%d/5 (+%d%%)",
			clamped,
			clamped * 8
		)
		else "⚡ CHAIN ×0/5"

	local brightness = if clamped <= 0 then 0.8 else 1.6 + clamped * 0.4
	local range = 18 + clamped * 3

	for _, entry in ipairs(_finisherChainPylons) do
		for ringIdx, ringPart in ipairs(entry.stackRings) do
			if ringPart.Parent then
				local lit = ringIdx <= clamped
				ringPart.Color = if lit then activeColor else CHAIN_PYLON_OFF_COLOR
				ringPart.Transparency = if lit then 0 else 0.35
			end
		end
		if entry.light.Parent then
			entry.light.Color = activeColor
			entry.light.Brightness = brightness
			entry.light.Range = range
		end
		if entry.titleLabel.Parent then
			entry.titleLabel.TextColor3 = activeColor
		end
		if entry.statusLabel.Parent then
			entry.statusLabel.Text = statusText
			entry.statusLabel.TextColor3 = activeColor
		end
		if entry.stroke.Parent then
			entry.stroke.Color = activeColor
		end
	end
end

function WorldBuilderService.setWeatherSensorState(mode: string, bonusText: string): ()
	local activeColor = WEATHER_SENSOR_IDLE_COLOR
	local modeText = "◆ STANDBY"
	local brightness = 1.0

	if mode == "IonStorm" then
		activeColor = WEATHER_SENSOR_ION_COLOR
		modeText = "⚡ IONEN-STURM"
		brightness = 2.2
	elseif mode == "AcidRain" then
		activeColor = WEATHER_SENSOR_ACID_COLOR
		modeText = "◆ SÄURE-REGEN"
		brightness = 2.2
	elseif mode == "SolarEclipse" then
		activeColor = WEATHER_SENSOR_ECLIPSE_COLOR
		modeText = "★ SONNENFINSTERNIS"
		brightness = 2.2
	end

	for _, entry in ipairs(_weatherSensors) do
		if entry.beacon.Parent then
			entry.beacon.Color = activeColor
		end
		if entry.light.Parent then
			entry.light.Color = activeColor
			entry.light.Brightness = brightness
		end
		if entry.titleLabel.Parent then
			entry.titleLabel.TextColor3 = activeColor
		end
		if entry.modeLabel.Parent then
			entry.modeLabel.Text = modeText
			entry.modeLabel.TextColor3 = activeColor
		end
		if entry.bonusLabel.Parent then
			entry.bonusLabel.Text = bonusText
		end
		if entry.stroke.Parent then
			entry.stroke.Color = activeColor
		end
	end
end

function WorldBuilderService.init(): ()
	_buildWorld()
	WorldBuilderService.setRailgunCapacitorState("Ready")
	WorldBuilderService.updateTelemetryConsoleDisplay({})
	WorldBuilderService.updateContractTerminalDisplay({})
	WorldBuilderService.setBossRushWorldState("Idle")
	WorldBuilderService.setFinisherChainPylonState(0)
	WorldBuilderService.setWeatherSensorState("None", "STANDARDBETRIEB (1.0×)")

	-- Säure-Pegel, Schaden, Hazard-Sirens & Resonance-Node-Pulse Loop
	RunService.Heartbeat:Connect(function(dt: number)
		if _hazardSirenMode ~= "Idle" then
			local nowSiren = os.clock()
			local isCritical = _hazardSirenMode == "Critical"
			local rotSpeed = if isCritical then 6.5 else 3.2
			local pulseAlpha = 0.5 + 0.5 * math.sin(nowSiren * (if isCritical then 10 else 5))
			local sirenColor = if isCritical
				then SIREN_CRITICAL_A:Lerp(SIREN_CRITICAL_B, pulseAlpha)
				else SIREN_OVERLOAD_A:Lerp(SIREN_OVERLOAD_B, pulseAlpha)
			local brightness = if isCritical then 2.2 + pulseAlpha * 2.0 else 1.4 + pulseAlpha * 1.4
			local range = if isCritical then 34 else 28
			local spinAngle = nowSiren * rotSpeed
			for _, entry in ipairs(_hazardSirenBeacons) do
				if entry.lens.Parent then
					entry.lens.Color = sirenColor
					entry.lens.CFrame = entry.lensPivot * CFrame.Angles(0, spinAngle, 0)
				end
				if entry.light.Parent then
					entry.light.Color = sirenColor
					entry.light.Brightness = brightness
					entry.light.Range = range
				end
			end
		end
		if _magneticArcCoilMode ~= "Idle" then
			local nowCoil = os.clock()
			local isSurge = _magneticArcCoilMode == "Surge"
			local coilAlpha = 0.5 + 0.5 * math.sin(nowCoil * (if isSurge then 12 else 5))
			local coilColor = if isSurge
				then ARC_COIL_SURGE_A:Lerp(ARC_COIL_SURGE_B, coilAlpha)
				else ARC_COIL_CHARGING_COLOR
			local coilBrightness = if isSurge then 2.6 + coilAlpha * 1.6 else 1.5 + coilAlpha * 1.1
			local coilRange = if isSurge then 36 else 28
			for _, entry in ipairs(_magneticArcCoils) do
				for _, coilPart in ipairs(entry.coils) do
					if coilPart.Parent then
						coilPart.Color = coilColor
					end
				end
				if entry.light.Parent then
					entry.light.Color = coilColor
					entry.light.Brightness = coilBrightness
					entry.light.Range = coilRange
				end
			end
		end
		if _resonanceNodesActive then
			local alpha = 0.5 + 0.5 * math.sin(os.clock() * 6)
			local pulseColor = RESONANCE_IDLE_CYAN:Lerp(RESONANCE_ACTIVE_GOLD, alpha)
			for _, node in ipairs(_resonanceNodes) do
				node.core.Color = pulseColor
				node.light.Color = pulseColor
			end
		end
		if _steamManifoldMode == "Overdrive" then
			local alpha = 0.5 + 0.5 * math.sin(os.clock() * 8)
			local pulseColor = MANIFOLD_OVERDRIVE_A:Lerp(MANIFOLD_OVERDRIVE_B, alpha)
			local brightness = 1.8 + alpha * 1.1
			for _, entry in ipairs(_steamManifolds) do
				for _, valve in ipairs(entry.valves) do
					if valve.Parent then
						valve.Color = pulseColor
					end
				end
				if entry.light.Parent then
					entry.light.Color = pulseColor
					entry.light.Brightness = brightness
				end
			end
		end
		if
			_endgameCounterNodeMode == "VoidPull"
			or _endgameCounterNodeMode == "SolarFlareSweep"
		then
			local alpha = 0.5 + 0.5 * math.sin(os.clock() * 9)
			local baseColor = if _endgameCounterNodeMode == "VoidPull"
				then COUNTER_NODE_VOID_COLOR
				else COUNTER_NODE_SOLAR_COLOR
			local pulseColor = baseColor:Lerp(Color3.fromRGB(255, 255, 255), alpha * 0.35)
			local pulseBrightness = 2.6 + alpha * 1.8
			for _, entry in ipairs(_endgameCounterNodes) do
				if entry.emitterRing.Parent then
					entry.emitterRing.Color = pulseColor
				end
				if entry.light.Parent then
					entry.light.Color = pulseColor
					entry.light.Brightness = pulseBrightness
				end
			end
		end
		if
			_bossRushWorldMode == "Stage1"
			or _bossRushWorldMode == "Stage2"
			or _bossRushWorldMode == "Stage3"
		then
			local alpha = 0.5
				+ 0.5
					* math.sin(os.clock() * (if _bossRushWorldMode == "Stage3" then 10 else 6))
			local baseColor = if _bossRushWorldMode == "Stage2"
				then BOSS_RUSH_STAGE2_COLOR
				elseif _bossRushWorldMode == "Stage3" then BOSS_RUSH_STAGE3_COLOR
				else BOSS_RUSH_STAGE1_COLOR
			local targetColor = if _bossRushWorldMode == "Stage3"
				then Color3.fromRGB(0, 235, 255)
				else Color3.fromRGB(255, 255, 255)
			local pulseColor = baseColor:Lerp(targetColor, alpha * 0.45)
			local pulseBrightness = 2.6 + alpha * 1.6
			for _, entry in ipairs(_bossRushLandmarks) do
				for _, emitter in ipairs(entry.emitters) do
					if emitter.Parent then
						emitter.Color = pulseColor
					end
				end
				for _, light in ipairs(entry.lights) do
					if light.Parent then
						light.Color = pulseColor
						light.Brightness = pulseBrightness
					end
				end
			end
		end
		local overchargePulse: Color3? = nil
		for _, entry in pairs(_railgunCapacitorBanks) do
			if entry.state == "Overcharged" then
				if not overchargePulse then
					local alpha = 0.5 + 0.5 * math.sin(os.clock() * 7)
					overchargePulse = CAPACITOR_READY_COLOR:Lerp(RESONANCE_ACTIVE_GOLD, alpha)
				end
				local c = overchargePulse :: Color3
				for _, coil in ipairs(entry.coils) do
					if coil.Parent then
						coil.Color = c
					end
				end
				for _, bar in ipairs(entry.chargeBars) do
					if bar.Parent then
						bar.Color = c
					end
				end
				if entry.light.Parent then
					entry.light.Color = c
				end
			end
		end
		local baseTarget = if _acidRising then TitanConfig.ACID_MAX_Y else TitanConfig.ACID_MIN_Y
		local targetY = math.max(baseTarget, _acidHeightOverride or TitanConfig.ACID_MIN_Y)
		if math.abs(_acidY - targetY) > 0.02 then
			local step = TitanConfig.ACID_RISE_SPEED * dt
			if _acidY < targetY then
				_acidY = math.min(targetY, _acidY + step)
			else
				_acidY = math.max(targetY, _acidY - step * 1.8)
			end
			if _acidPart and _acidPart.Parent then
				_acidPart.CFrame = CFrame.new(0, _acidY, 0) * CFrame.Angles(0, 0, math.rad(90))
			end
		end

		if _acidY > 0.8 then
			local now = os.clock()
			for _, player in ipairs(Players:GetPlayers()) do
				local char = player.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
					if
						hrp.Position.Magnitude <= TitanConfig.PIT_RADIUS
						and hrp.Position.Y < _acidY + 1.5
					then
						if
							not _acidDamageCooldown[player]
							or now - _acidDamageCooldown[player] >= 0.8
						then
							_acidDamageCooldown[player] = now
							hum:TakeDamage(TitanConfig.ACID_DAMAGE_PER_TICK)
							PlayerDataService.sendToast(
								player,
								"SÄURE-ALARM! Hoch auf Gerüste oder Zipline!",
								Color3.fromRGB(115, 255, 80)
							)
						end
					end
				end
			end
		end
	end)

	-- Leaderboard-Update alle 3s (aktualisiert Front- & Back-Tafel)
	task.spawn(function()
		while true do
			SafeLoop.step("WorldBuilderService", function()
				task.wait(3)
				if #_leaderboardLabels > 0 then
					local entries: { { name: string, cash: number, passive: number } } = {}
					for _, p in ipairs(Players:GetPlayers()) do
						local s = PlayerDataService.get(p)
						if s then
							table.insert(entries, {
								name = p.DisplayName,
								cash = s.cash,
								passive = PlayerDataService.getPassiveIncome(p),
							})
						end
					end
					table.sort(entries, function(a, b)
						return a.cash > b.cash
					end)
					local lines = { "TOP SAMMLER" }
					for idx = 1, math.min(5, #entries) do
						local e = entries[idx]
						table.insert(
							lines,
							string.format("#%d %s — $%d (+$%d/s)", idx, e.name, e.cash, e.passive)
						)
					end
					local boardText = table.concat(lines, "\n")
					for _, lbl in ipairs(_leaderboardLabels) do
						if lbl.Parent then
							lbl.Text = boardText
						end
					end
				end
			end)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_acidDamageCooldown[player] = nil
		_jumpPadCooldown[player] = nil
		_boosterRingDebounce[player] = nil
		_ziplineActive[player] = nil
		_ziplineLimiter.clear(player)
		_hubBoothLimiter.clear(player)
		_telemetryConsoleLimiter.clear(player)
		_contractTerminalLimiter.clear(player)
		_monumentPrestigeLimiter.clear(player)
		_endgameCounterLimiter.clear(player)
		_prestigeSeasonLimiter.clear(player)
		_flashDealLimiter.clear(player)
		_mutationCodexLimiter.clear(player)
	end)
end

return WorldBuilderService
