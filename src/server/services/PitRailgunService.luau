--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SalvageService = require(script.Parent:WaitForChild("SalvageService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local TitanShieldService = require(script.Parent:WaitForChild("TitanShieldService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

type RailgunTurret = {
	name: string,
	side: "West" | "East",
	base: BasePart,
	muzzlePos: Vector3,
	indicatorPart: BasePart,
	indicatorLight: PointLight,
	capacitorRings: { BasePart },
	statusLabel: TextLabel,
	surfaceLabel: TextLabel,
	prompt: ProximityPrompt,
	cooldownUntil: number,
}

local PitRailgunService = {}

local RAILGUN_DAMAGE = 320
local RAILGUN_COOLDOWN = 10
local RAILGUN_XP_REWARD = 30
local RAILGUN_COLOR = Color3.fromRGB(0, 235, 255)
local OVERCHARGE_COLOR = Color3.fromRGB(255, 210, 75)
local RECHARGE_COLOR = Color3.fromRGB(255, 130, 45)
local AIM_TARGET = Vector3.new(0, 14, 0)

local TURRET_SPECS: { { name: string, pos: Vector3 } } = {
	{ name = "PitRailgun_West", pos = Vector3.new(-78, 19.5, 0) },
	{ name = "PitRailgun_East", pos = Vector3.new(78, 19.5, 0) },
}

local _initialized = false
local _limiter = SecurityAudit.createLimiter("PitRailgun", 2, 0.5)
local _turrets: { RailgunTurret } = {}

local function _getFolder(): Folder
	local existing = Workspace:FindFirstChild("PitRailguns")
	if existing and existing:IsA("Folder") then
		for _, child in ipairs(existing:GetChildren()) do
			child:Destroy()
		end
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "PitRailguns"
	folder.Parent = Workspace
	return folder
end

local function _makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = canCollide
	if shape then
		part.Shape = shape
	end
	part.Parent = parent
	return part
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

local function _setTurretReadyVisual(turret: RailgunTurret, ready: boolean): ()
	local activeColor = if ready then RAILGUN_COLOR else RECHARGE_COLOR
	turret.indicatorPart.Color = activeColor
	turret.indicatorLight.Color = activeColor
	turret.indicatorLight.Brightness = if ready then 3.0 else 1.6

	for _, ring in ipairs(turret.capacitorRings) do
		if ring.Parent then
			ring.Color = activeColor
			ring.Transparency = if ready then 0 else 0.25
		end
	end

	local statusText = if ready then "PIT RAILGUN [E]" else "LÄDT NACH..."
	turret.statusLabel.Text = statusText
	turret.statusLabel.TextColor3 = activeColor
	turret.surfaceLabel.Text = if ready
		then "HEAVY RAILGUN\nBEREIT [E]"
		else "HEAVY RAILGUN\nLÄDT NACH..."
	turret.surfaceLabel.TextColor3 = activeColor
	turret.prompt.Enabled = ready

	local capState: WorldBuilderService.RailgunCapacitorState = if not ready
		then "Charging"
		elseif SalvageService.isStaggerActive() then "Overcharged"
		else "Ready"
	WorldBuilderService.setRailgunCapacitorState(capState, turret.side)

	if turret.side == "West" then
		WorldBuilderService.updateTelemetryConsoleDisplay({ railgunWestReady = ready })
	else
		WorldBuilderService.updateTelemetryConsoleDisplay({ railgunEastReady = ready })
	end
end

local function _handleFire(player: Player, turret: RailgunTurret): ()
	if not _limiter.consume(player) then
		return
	end
	if not SecurityAudit.isAlive(player) then
		return
	end
	if not SecurityAudit.isWithinDistance(player, turret.base.Position, 16, "PitRailgun") then
		return
	end

	local now = os.clock()
	if now < turret.cooldownUntil then
		local remaining = math.max(1, math.ceil(turret.cooldownUntil - now))
		PlayerDataService.sendToast(
			player,
			string.format("Railgun lädt nach (%ds)...", remaining),
			RECHARGE_COLOR
		)
		return
	end

	local targetPart: BasePart? = TitanShieldService.getAnyAlivePylon()
	local isPylon = targetPart ~= nil
	if not targetPart then
		targetPart = TitanSpawnerService.getAnyActiveTargetPart()
	end

	if not targetPart or not targetPart.Parent then
		PlayerDataService.sendToast(player, "Kein Ziel in der Grube!", Color3.fromRGB(255, 195, 80))
		return
	end

	turret.cooldownUntil = now + RAILGUN_COOLDOWN
	_setTurretReadyVisual(turret, false)

	local targetPos = targetPart.Position
	local isOvercharged = SalvageService.isStaggerActive()
	local finalDamage = if isOvercharged then math.round(RAILGUN_DAMAGE * 1.75) else RAILGUN_DAMAGE
	local activeColor = if isOvercharged then OVERCHARGE_COLOR else RAILGUN_COLOR

	if isPylon then
		TitanShieldService.damagePylon(player, targetPart, finalDamage)
	else
		SalvageService.damageTitanPartWithExecution(player, targetPart, finalDamage)
	end

	if isOvercharged then
		SalvageService.triggerRailgunOvercharge(player, targetPos)
	end

	local vfxPayload: Remotes.RailgunFirePayload = {
		origin = turret.muzzlePos,
		target = targetPos,
		color = activeColor,
		shooterName = player.DisplayName,
		isOvercharged = isOvercharged,
	}
	Remotes.get("RailgunFireVfx"):FireAllClients(vfxPayload)

	Remotes.get("DamageNumber"):FireClient(player, {
		position = targetPos,
		amount = finalDamage,
		isCrit = true,
		isOverdrive = false,
		isBreach = isOvercharged,
	})

	PlayerDataService.addSeasonXp(player, RAILGUN_XP_REWARD)
	PlayerDataService.sync(player)

	Remotes.get("ActionFeed"):FireAllClients({
		text = string.format(
			if isOvercharged
				then "⚡ %s feuert OVERCHARGED PIT RAILGUN! (%d DMG)"
				else "%s feuert die Pit Railgun! (%d DMG)",
			player.DisplayName,
			finalDamage
		),
		color = activeColor,
	})

	task.delay(RAILGUN_COOLDOWN, function()
		if turret.indicatorPart.Parent then
			_setTurretReadyVisual(turret, true)
		end
	end)
end

local function _buildTurret(folder: Folder, name: string, turretPos: Vector3): RailgunTurret
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = folder

	local aimCf = CFrame.lookAt(turretPos, AIM_TARGET)
	local signX = if turretPos.X < 0 then -1 else 1

	-- Begehbare Geschütz-Plattform & Steg zum Pit-Rim (Y = 18)
	_makePart(
		model,
		"GunDeck",
		Vector3.new(12, 1.2, 12),
		CFrame.new(turretPos.X, 17.9, turretPos.Z),
		Color3.fromRGB(58, 64, 74),
		Enum.Material.DiamondPlate,
		true,
		nil
	)
	_makePart(
		model,
		"RimCatwalk",
		Vector3.new(32, 1.0, 7.5),
		CFrame.new(signX * 100, 17.9, 0),
		Color3.fromRGB(72, 78, 88),
		Enum.Material.Metal,
		true,
		nil
	)
	for _, zSide in ipairs({ -5.5, 5.5 }) do
		_makePart(
			model,
			"DeckSupport",
			Vector3.new(1.4, 18, 1.4),
			CFrame.new(turretPos.X, 8.9, zSide),
			Color3.fromRGB(48, 52, 60),
			Enum.Material.Metal,
			false,
			nil
		)
	end

	-- Schwerer Metall-Sockel (Turntable-Anker für ProximityPrompt)
	local base = _makePart(
		model,
		"MetalBase",
		Vector3.new(2.0, 6.2, 6.2),
		CFrame.new(turretPos.X, turretPos.Y - 0.5, turretPos.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(40, 44, 52),
		Enum.Material.Metal,
		true,
		Enum.PartType.Cylinder
	)

	local turretVisual = Instance.new("Model")
	turretVisual.Name = "ProceduralTurretVisual"
	turretVisual.Parent = model

	-- Verstärkter Drehkranz (Turntable-Ring + 8 radial verschraubte Panzer-Segmente)
	_makePart(
		turretVisual,
		"TurntableRing",
		Vector3.new(0.85, 7.2, 7.2),
		CFrame.new(turretPos.X, turretPos.Y - 0.9, turretPos.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(34, 38, 46),
		Enum.Material.DiamondPlate,
		true,
		Enum.PartType.Cylinder
	)
	local flatAimCF = CFrame.lookAt(
		Vector3.new(turretPos.X, turretPos.Y - 0.5, turretPos.Z),
		Vector3.new(AIM_TARGET.X, turretPos.Y - 0.5, AIM_TARGET.Z)
	)
	for lugIdx = 1, 8 do
		local lugAng = ((lugIdx - 1) / 8) * math.pi * 2
		_makePart(
			turretVisual,
			"TurntableLug_" .. tostring(lugIdx),
			Vector3.new(0.7, 0.75, 1.0),
			flatAimCF * CFrame.Angles(0, lugAng, 0) * CFrame.new(0, -0.35, 3.35),
			Color3.fromRGB(76, 84, 96),
			Enum.Material.Metal,
			false,
			nil
		)
	end

	-- Verstärktes Dreh-Gehäuse (Heavy Breech + Seitenpanzerung + Heck-Kondensatorblock)
	local breech = _makePart(
		turretVisual,
		"TurretBreech",
		Vector3.new(4.4, 2.7, 5.0),
		aimCf * CFrame.new(0, 0.9, 0.35),
		Color3.fromRGB(58, 64, 76),
		Enum.Material.Metal,
		true,
		nil
	)
	for _, sideX in ipairs({ -2.45, 2.45 }) do
		_makePart(
			turretVisual,
			if sideX < 0 then "CheekArmor_L" else "CheekArmor_R",
			Vector3.new(0.65, 2.1, 4.2),
			aimCf
				* CFrame.new(sideX, 0.95, 0.1)
				* CFrame.Angles(0, 0, math.rad(if sideX < 0 then 12 else -12)),
			Color3.fromRGB(44, 48, 58),
			Enum.Material.DiamondPlate,
			false,
			nil
		)
	end
	_makePart(
		turretVisual,
		"RearCapacitorBank",
		Vector3.new(3.4, 1.9, 1.6),
		aimCf * CFrame.new(0, 1.05, 3.1),
		Color3.fromRGB(36, 40, 48),
		Enum.Material.Metal,
		false,
		nil
	)

	-- Doppel-Kühlrippen-Lauf (Twin Accelerator Rails + Panzer-Fassungen + Kühlrippen + Mündungsbremse)
	for _, railX in ipairs({ -1.05, 1.05 }) do
		_makePart(
			turretVisual,
			if railX < 0 then "AcceleratorRail_L" else "AcceleratorRail_R",
			Vector3.new(0.48, 0.7, 9.6),
			aimCf * CFrame.new(railX, 0.95, -5.0),
			RAILGUN_COLOR,
			Enum.Material.Neon,
			false,
			nil
		)
		_makePart(
			turretVisual,
			if railX < 0 then "RailCasing_L" else "RailCasing_R",
			Vector3.new(0.62, 1.25, 8.4),
			aimCf * CFrame.new(railX * 1.55, 0.95, -4.5),
			Color3.fromRGB(44, 48, 56),
			Enum.Material.DiamondPlate,
			false,
			nil
		)
	end

	for finIdx = 1, 6 do
		local zOff = -2.2 - (finIdx - 1) * 1.25
		_makePart(
			turretVisual,
			"CoolingFin_" .. tostring(finIdx),
			Vector3.new(3.7, 1.85, 0.28),
			aimCf * CFrame.new(0, 0.95, zOff),
			Color3.fromRGB(78, 86, 98),
			Enum.Material.Metal,
			false,
			nil
		)
	end

	-- 4 leuchtende Cyan-Neon-Kondensator-Ringe entlang des Doppellaufs (Ready/Cooldown-Anzeige)
	local capacitorRings: { BasePart } = {}
	for ringIdx = 1, 4 do
		local zOff = -2.8 - (ringIdx - 1) * 1.85
		local ring = _makePart(
			turretVisual,
			"CapacitorRing_" .. tostring(ringIdx),
			Vector3.new(3.95, 2.05, 0.36),
			aimCf * CFrame.new(0, 0.95, zOff),
			RAILGUN_COLOR,
			Enum.Material.Neon,
			false,
			nil
		)
		table.insert(capacitorRings, ring)
	end

	-- Lade-Indikatorleuchte auf dem Gehäuse
	local indicatorPart = _makePart(
		turretVisual,
		"ChargeIndicator",
		Vector3.new(1.25, 1.25, 1.25),
		aimCf * CFrame.new(0, 2.65, 0.7),
		RAILGUN_COLOR,
		Enum.Material.Neon,
		false,
		Enum.PartType.Ball
	)
	local indicatorLight = Instance.new("PointLight")
	indicatorLight.Name = "ChargeLight"
	indicatorLight.Color = RAILGUN_COLOR
	indicatorLight.Brightness = 3.0
	indicatorLight.Range = 22
	indicatorLight.Parent = indicatorPart

	-- Diegetisches SurfaceGui (LightInfluence = 0) am Heck des Geschützes
	local consolePlate = _makePart(
		model,
		"TurretConsolePlate",
		Vector3.new(2.8, 1.1, 0.22),
		aimCf * CFrame.new(0, 1.25, 4.0),
		Color3.fromRGB(18, 22, 28),
		Enum.Material.SmoothPlastic,
		false,
		nil
	)
	local consoleGui = Instance.new("SurfaceGui")
	consoleGui.Name = "TurretSurfaceGui"
	consoleGui.Face = Enum.NormalId.Back
	consoleGui.LightInfluence = 0
	consoleGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	consoleGui.PixelsPerStud = 36
	consoleGui.Parent = consolePlate

	local surfaceLabel = Instance.new("TextLabel")
	surfaceLabel.Size = UDim2.fromScale(1, 1)
	surfaceLabel.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	surfaceLabel.BackgroundTransparency = 0.08
	surfaceLabel.Text = "HEAVY RAILGUN\nBEREIT [E]"
	surfaceLabel.TextColor3 = RAILGUN_COLOR
	surfaceLabel.TextScaled = true
	surfaceLabel.Font = Enum.Font.GothamBold
	surfaceLabel.Parent = consoleGui

	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.PitRailgunTurret, flatAimCF, model) then
		base.Transparency = 1
		_hideModelParts(turretVisual)
	end
	AssetRegistry.cloneVisual(
		AssetRegistry.NAMES.RailgunOverchargeCoil,
		aimCf * CFrame.new(0, 1.35, -3.2),
		model
	)

	-- BillboardGui (MaxDistance = 32, AlwaysOnTop = false)
	local bb = Instance.new("BillboardGui")
	bb.Name = "RailgunBillboard"
	bb.Size = UDim2.fromOffset(148, 30)
	bb.StudsOffset = Vector3.new(0, 3.4, 0)
	bb.MaxDistance = 32
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.Parent = breech

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	bg.BackgroundTransparency = 0.18
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
	stroke.Color = RAILGUN_COLOR
	stroke.Parent = bg

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -8, 1, -4)
	statusLabel.Position = UDim2.fromOffset(4, 2)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = "PIT RAILGUN [E]"
	statusLabel.TextColor3 = RAILGUN_COLOR
	statusLabel.TextScaled = true
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Parent = bg

	-- ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "FireRailgunPrompt"
	prompt.ActionText = "Railgun abfeuern"
	prompt.ObjectText = "Gruben-Kanone"
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = base

	local muzzlePos = (aimCf * CFrame.new(0, 0.95, -9.8)).Position
	model.PrimaryPart = base

	local turret: RailgunTurret = {
		name = name,
		side = if name == "PitRailgun_West" then "West" else "East",
		base = base,
		muzzlePos = muzzlePos,
		indicatorPart = indicatorPart,
		indicatorLight = indicatorLight,
		capacitorRings = capacitorRings,
		statusLabel = statusLabel,
		surfaceLabel = surfaceLabel,
		prompt = prompt,
		cooldownUntil = 0,
	}

	prompt.Triggered:Connect(function(player: Player)
		_handleFire(player, turret)
	end)

	return turret
end

function PitRailgunService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	table.clear(_turrets)
	local folder = _getFolder()
	for _, spec in ipairs(TURRET_SPECS) do
		table.insert(_turrets, _buildTurret(folder, spec.name, spec.pos))
	end
	WorldBuilderService.setRailgunCapacitorState(
		if SalvageService.isStaggerActive() then "Overcharged" else "Ready"
	)
	WorldBuilderService.updateTelemetryConsoleDisplay({
		railgunWestReady = true,
		railgunEastReady = true,
	})

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return PitRailgunService
