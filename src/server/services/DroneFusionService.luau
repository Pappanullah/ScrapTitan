--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

export type DroneTierDef = {
	tier: number,
	name: string,
	cost: number,
	salvageSpeedMult: number,
	mutationLuckBonus: number,
	magnetRadiusMult: number,
	bonusPct: number,
	summary: string,
	accentColor: Color3,
}

local DRONE_TIERS: { DroneTierDef } = {
	{
		tier = 1,
		name = "Scrap Scout",
		cost = 0,
		salvageSpeedMult = 1.00,
		mutationLuckBonus = 0.00,
		magnetRadiusMult = 1.10,
		bonusPct = 10,
		summary = "+10%% Magnet-Radius",
		accentColor = Color3.fromRGB(0, 240, 255),
	},
	{
		tier = 2,
		name = "Overclocked Cutter",
		cost = 750,
		salvageSpeedMult = 1.15,
		mutationLuckBonus = 0.00,
		magnetRadiusMult = 1.10,
		bonusPct = 15,
		summary = "+15%% Salvage-Speed + Support-Laser-Tick",
		accentColor = Color3.fromRGB(255, 175, 55),
	},
	{
		tier = 3,
		name = "Neon Plasma Drone",
		cost = 3500,
		salvageSpeedMult = 1.25,
		mutationLuckBonus = 0.15,
		magnetRadiusMult = 1.15,
		bonusPct = 25,
		summary = "+25%% Salvage-Speed + +15%% Mutation-Luck",
		accentColor = Color3.fromRGB(220, 80, 255),
	},
	{
		tier = 4,
		name = "Apex Solar Drone",
		cost = 12000,
		salvageSpeedMult = 1.40,
		mutationLuckBonus = 0.25,
		magnetRadiusMult = 1.25,
		bonusPct = 40,
		summary = "+40%% Salvage-Speed + +25%% Mutation-Luck + Gold-Aura",
		accentColor = Color3.fromRGB(255, 215, 70),
	},
}

local STATION_NAME = "DroneFusionForgeStation"
local STATION_OFFSET = Vector3.new(-18, 0, -6)

local DroneFusionService = {}

local _initialized = false
local _trove = Trove.new()
local _playerTiers: { [Player]: number } = {}
local _fusionLimiter = SecurityAudit.createLimiter("DroneFusion", 2, 1)
local _promptLimiter = SecurityAudit.createLimiter("DroneFusionForge", 2, 1)
local _stationAnchorPos: Vector3? = nil

local function _getTierDef(tier: number): DroneTierDef
	local clamped = math.clamp(math.floor(tier), 1, #DRONE_TIERS)
	return DRONE_TIERS[clamped]
end

local function _syncPlayerAttributes(player: Player, tier: number): ()
	local clamped = math.clamp(math.floor(tier), 1, #DRONE_TIERS)
	local def = _getTierDef(clamped)
	_playerTiers[player] = clamped
	player:SetAttribute("DroneFusionTier", clamped)
	player:SetAttribute("DroneFusionBonusPct", def.bonusPct)
end

-- gekaufte Stufe aus dem Spielstand holen, sobald er geladen ist
local function _restoreTier(player: Player): ()
	task.spawn(function()
		local session = PlayerDataService.ensureSession(player)
		if player.Parent then
			_syncPlayerAttributes(player, session.profile.droneTier or 1)
		end
	end)
end

local function _fireOptionalRemote(remoteName: string, payload: any): ()
	local ok, remote = pcall(Remotes.getEvent, remoteName)
	if ok and remote and remote:IsA("RemoteEvent") then
		remote:FireAllClients(payload)
	end
end

local function _tryFuseDrone(player: Player, fxOrigin: Vector3?): boolean
	local alive, hrp = SecurityAudit.isAlive(player)
	if not alive or not hrp then
		return false
	end

	local session = PlayerDataService.ensureSession(player)
	-- erst die gespeicherte Stufe, damit niemand doppelt bezahlt
	local currentTier = math.max(DroneFusionService.getTier(player), session.profile.droneTier or 1)
	if currentTier >= #DRONE_TIERS then
		PlayerDataService.sendToast(
			player,
			"★ Apex Solar Drone bereits auf Max-Tier (Tier 4)!",
			DRONE_TIERS[#DRONE_TIERS].accentColor
		)
		return false
	end

	local nextTier = math.clamp(currentTier + 1, 1, #DRONE_TIERS)
	local nextDef = _getTierDef(nextTier)

	if nextDef.cost > 0 then
		if not PlayerDataService.spendCash(player, nextDef.cost) then
			PlayerDataService.sendToast(
				player,
				string.format("Zu wenig Cash! Benötigt: $%d für %s.", nextDef.cost, nextDef.name),
				Color3.fromRGB(255, 110, 90)
			)
			return false
		end
	end

	session.profile.droneTier = nextTier
	_syncPlayerAttributes(player, nextTier)
	PlayerDataService.sync(player)

	local burstPos = fxOrigin or (hrp.Position + Vector3.new(0, 2.5, 0))
	_fireOptionalRemote("DroneFusionFx", {
		player = player,
		tier = nextTier,
		tierName = nextDef.name,
		accentColor = nextDef.accentColor,
		position = burstPos,
	})
	_fireOptionalRemote("LootOrbBurst", {
		origin = burstPos,
		count = 10 + nextTier * 4,
		color = nextDef.accentColor,
		rarityLabel = nextDef.name,
	})

	PlayerDataService.sendToast(
		player,
		"★ Neue Drohne aktiv!",
		nextDef.accentColor
	)
	return true
end

function DroneFusionService.getTier(player: Player): number
	local cached = _playerTiers[player]
	if cached then
		return cached
	end
	local attr = player:GetAttribute("DroneFusionTier")
	if typeof(attr) == "number" and attr >= 1 then
		return math.clamp(math.floor(attr), 1, #DRONE_TIERS)
	end
	return 1
end

function DroneFusionService.getSalvageSpeedMult(player: Player): number
	local tier = DroneFusionService.getTier(player)
	return _getTierDef(tier).salvageSpeedMult
end

function DroneFusionService.getMutationLuckBonus(player: Player): number
	local tier = DroneFusionService.getTier(player)
	return _getTierDef(tier).mutationLuckBonus
end

function DroneFusionService.spawnStation(): Model
	local existing = Workspace:FindFirstChild(STATION_NAME)
	if existing and existing:IsA("Model") then
		existing:Destroy()
	end

	local hubTopY = TitanConfig.HUB_HEIGHT + 1.0
	local basePos = Vector3.new(STATION_OFFSET.X, hubTopY, TitanConfig.HUB_Z + STATION_OFFSET.Z)
	_stationAnchorPos = basePos

	local station = Instance.new("Model")
	station.Name = STATION_NAME

	local plinthHeight = 1.2
	local plinth = Instance.new("Part")
	plinth.Name = "ForgePlinth"
	plinth.Size = Vector3.new(6.8, plinthHeight, 6.8)
	plinth.CFrame = CFrame.new(basePos.X, hubTopY + plinthHeight * 0.5, basePos.Z)
	plinth.Anchored = true
	plinth.Material = Enum.Material.DiamondPlate
	plinth.Color = Color3.fromRGB(34, 40, 50)
	plinth.Parent = station

	local trimRing = Instance.new("Part")
	trimRing.Name = "ForgeNeonTrim"
	trimRing.Size = Vector3.new(7.0, 0.22, 7.0)
	trimRing.CFrame = CFrame.new(basePos.X, hubTopY + plinthHeight + 0.11, basePos.Z)
	trimRing.Anchored = true
	trimRing.CanCollide = false
	trimRing.Material = Enum.Material.Neon
	trimRing.Color = Color3.fromRGB(0, 225, 255)
	trimRing.Parent = station

	local corePodPos = Vector3.new(basePos.X, hubTopY + plinthHeight + 2.1, basePos.Z)
	local clonedVisual =
		AssetRegistry.cloneVisual("FusionDroneCorePod", CFrame.new(corePodPos), station)
	if not clonedVisual then
		local pedestal = Instance.new("Part")
		pedestal.Name = "FusionPodPedestal"
		pedestal.Size = Vector3.new(2.4, 2.6, 2.4)
		pedestal.CFrame = CFrame.new(basePos.X, hubTopY + plinthHeight + 1.3, basePos.Z)
		pedestal.Anchored = true
		pedestal.Material = Enum.Material.Metal
		pedestal.Color = Color3.fromRGB(48, 56, 70)
		pedestal.Parent = station

		local coreOrb = Instance.new("Part")
		coreOrb.Name = "FusionCoreOrb"
		coreOrb.Shape = Enum.PartType.Ball
		coreOrb.Size = Vector3.new(2.2, 2.2, 2.2)
		coreOrb.CFrame = CFrame.new(basePos.X, hubTopY + plinthHeight + 3.4, basePos.Z)
		coreOrb.Anchored = true
		coreOrb.CanCollide = false
		coreOrb.Material = Enum.Material.Neon
		coreOrb.Color = Color3.fromRGB(0, 240, 255)
		coreOrb.Parent = station

		local halo = Instance.new("Part")
		halo.Name = "FusionHaloRing"
		halo.Size = Vector3.new(3.4, 0.28, 3.4)
		halo.CFrame = CFrame.new(basePos.X, hubTopY + plinthHeight + 3.4, basePos.Z)
			* CFrame.Angles(math.rad(18), 0, math.rad(12))
		halo.Anchored = true
		halo.CanCollide = false
		halo.Material = Enum.Material.Neon
		halo.Color = Color3.fromRGB(255, 215, 70)
		halo.Parent = station
	end

	local signBoard = Instance.new("Part")
	signBoard.Name = "ForgeSignBoard"
	signBoard.Size = Vector3.new(5.6, 2.0, 0.25)
	signBoard.CFrame = CFrame.new(basePos.X, hubTopY + 5.8, basePos.Z - 2.6)
	signBoard.Anchored = true
	signBoard.CanCollide = false
	signBoard.Material = Enum.Material.SmoothPlastic
	signBoard.Color = Color3.fromRGB(16, 20, 28)
	signBoard.Parent = station

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "ForgeSignGui"
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.LightInfluence = 0
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 42
	surfaceGui.Parent = signBoard

	local signLabel = Instance.new("TextLabel")
	signLabel.Size = UDim2.fromScale(1, 1)
	signLabel.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	signLabel.BackgroundTransparency = 0.08
	signLabel.Font = Enum.Font.GothamBlack
	signLabel.TextSize = 24
	signLabel.TextColor3 = Color3.fromRGB(0, 240, 255)
	signLabel.Text = "◆ DRONE FUSION FORGE\n[E] DRONE FUSIONIEREN"
	signLabel.TextWrapped = true
	signLabel.Parent = surfaceGui

	local signStroke = Instance.new("UIStroke")
	signStroke.Color = Color3.fromRGB(255, 215, 70)
	signStroke.Thickness = 2
	signStroke.Parent = signLabel

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "DroneFusionPrompt"
	prompt.ActionText = "Drone Fusionieren"
	prompt.ObjectText = "Drone Fusion Forge"
	prompt.MaxActivationDistance = 12
	prompt.HoldDuration = 0.35
	prompt.RequiresLineOfSight = false
	prompt.Parent = plinth

	prompt.Triggered:Connect(function(player: Player)
		if not _promptLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isAlive(player) then
			return
		end
		local anchor = _stationAnchorPos or plinth.Position
		if not SecurityAudit.isWithinDistance(player, anchor, 16, "DroneFusionForge") then
			return
		end
		_tryFuseDrone(player, corePodPos)
	end)

	station.PrimaryPart = plinth
	station.Parent = Workspace
	return station
end

function DroneFusionService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	for _, player in ipairs(Players:GetPlayers()) do
		if typeof(player:GetAttribute("DroneFusionTier")) ~= "number" then
			_syncPlayerAttributes(player, 1)
		else
			_syncPlayerAttributes(player, player:GetAttribute("DroneFusionTier") :: number)
		end
		_restoreTier(player)
	end

	_trove:Connect(Players.PlayerAdded, function(player: Player)
		_syncPlayerAttributes(player, 1)
		_restoreTier(player)
	end)

	_trove:Connect(Players.PlayerRemoving, function(player: Player)
		_playerTiers[player] = nil
		_fusionLimiter.clear(player)
		_promptLimiter.clear(player)
	end)

	_trove:Connect(Remotes.get("RequestDroneFusion").OnServerEvent, function(player: Player)
		if not _fusionLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isAlive(player) then
			return
		end
		_tryFuseDrone(player, nil)
	end)

	DroneFusionService.spawnStation()
end

return DroneFusionService
