--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local TitanShieldService = require(script.Parent:WaitForChild("TitanShieldService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))

type RailgunTurret = {
	name: string,
	base: BasePart,
	muzzlePos: Vector3,
	indicatorPart: BasePart,
	indicatorLight: PointLight,
	statusLabel: TextLabel,
	prompt: ProximityPrompt,
	cooldownUntil: number,
}

local PitRailgunService = {}

local RAILGUN_DAMAGE = 320
local RAILGUN_COOLDOWN = 10
local RAILGUN_XP_REWARD = 30
local RAILGUN_COLOR = Color3.fromRGB(0, 235, 255)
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

local function _setTurretReadyVisual(turret: RailgunTurret, ready: boolean): ()
	if ready then
		turret.indicatorPart.Color = RAILGUN_COLOR
		turret.indicatorLight.Color = RAILGUN_COLOR
		turret.indicatorLight.Brightness = 3.0
		turret.statusLabel.Text = "PIT RAILGUN [E]"
		turret.statusLabel.TextColor3 = RAILGUN_COLOR
		turret.prompt.Enabled = true
	else
		turret.indicatorPart.Color = RECHARGE_COLOR
		turret.indicatorLight.Color = RECHARGE_COLOR
		turret.indicatorLight.Brightness = 1.6
		turret.statusLabel.Text = "LÄDT NACH..."
		turret.statusLabel.TextColor3 = RECHARGE_COLOR
		turret.prompt.Enabled = false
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
	if isPylon then
		TitanShieldService.damagePylon(player, targetPart, RAILGUN_DAMAGE)
	else
		TitanSpawnerService.damagePart(player, targetPart, RAILGUN_DAMAGE)
	end

	local vfxPayload: Remotes.RailgunFirePayload = {
		origin = turret.muzzlePos,
		target = targetPos,
		color = RAILGUN_COLOR,
		shooterName = player.DisplayName,
	}
	Remotes.get("RailgunFireVfx"):FireAllClients(vfxPayload)

	Remotes.get("DamageNumber"):FireClient(player, {
		position = targetPos,
		amount = RAILGUN_DAMAGE,
		isCrit = true,
		isOverdrive = false,
	})

	PlayerDataService.addSeasonXp(player, RAILGUN_XP_REWARD)
	PlayerDataService.sync(player)

	Remotes.get("ActionFeed"):FireAllClients({
		text = string.format("%s feuert die Pit Railgun! (%d DMG)", player.DisplayName, RAILGUN_DAMAGE),
		color = RAILGUN_COLOR,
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

	-- Schwerer Metall-Sockel (Turntable)
	local base = _makePart(
		model,
		"MetalBase",
		Vector3.new(2.0, 5.4, 5.4),
		CFrame.new(turretPos.X, turretPos.Y - 0.5, turretPos.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(46, 50, 58),
		Enum.Material.Metal,
		true,
		Enum.PartType.Cylinder
	)

	-- Dreh-Gehäuse (Breech)
	local breech = _makePart(
		model,
		"TurretBreech",
		Vector3.new(3.8, 2.4, 4.4),
		aimCf * CFrame.new(0, 0.75, 0.2),
		Color3.fromRGB(64, 70, 82),
		Enum.Material.Metal,
		true,
		nil
	)

	-- Duale leuchtende Cyan-Beschleunigungsschienen + seitliche Metall-Fassungen
	for _, railX in ipairs({ -0.95, 0.95 }) do
		_makePart(
			model,
			if railX < 0 then "AcceleratorRail_L" else "AcceleratorRail_R",
			Vector3.new(0.45, 0.65, 8.6),
			aimCf * CFrame.new(railX, 0.85, -4.5),
			RAILGUN_COLOR,
			Enum.Material.Neon,
			false,
			nil
		)
		_makePart(
			model,
			if railX < 0 then "RailCasing_L" else "RailCasing_R",
			Vector3.new(0.55, 1.05, 7.6),
			aimCf * CFrame.new(railX * 1.55, 0.85, -4.1),
			Color3.fromRGB(44, 48, 56),
			Enum.Material.DiamondPlate,
			false,
			nil
		)
	end

	-- 3 Magnetspulen-Brücken entlang des Laufs
	for coilIdx = 1, 3 do
		local zOff = -2.2 - (coilIdx - 1) * 2.2
		_makePart(
			model,
			"CoilBrace_" .. tostring(coilIdx),
			Vector3.new(3.1, 0.4, 0.65),
			aimCf * CFrame.new(0, 0.1, zOff),
			Color3.fromRGB(82, 90, 104),
			Enum.Material.Metal,
			false,
			nil
		)
	end

	-- Lade-Indikatorleuchte auf dem Gehäuse
	local indicatorPart = _makePart(
		model,
		"ChargeIndicator",
		Vector3.new(1.2, 1.2, 1.2),
		aimCf * CFrame.new(0, 2.4, 0.6),
		RAILGUN_COLOR,
		Enum.Material.Neon,
		false,
		Enum.PartType.Ball
	)
	local indicatorLight = Instance.new("PointLight")
	indicatorLight.Name = "ChargeLight"
	indicatorLight.Color = RAILGUN_COLOR
	indicatorLight.Brightness = 3.0
	indicatorLight.Range = 20
	indicatorLight.Parent = indicatorPart

	-- BillboardGui (MaxDistance = 48, AlwaysOnTop = false)
	local bb = Instance.new("BillboardGui")
	bb.Name = "RailgunBillboard"
	bb.Size = UDim2.fromOffset(172, 36)
	bb.StudsOffset = Vector3.new(0, 3.6, 0)
	bb.MaxDistance = 48
	bb.AlwaysOnTop = false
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
	prompt.ObjectText = "Pit Railgun"
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = base

	local muzzlePos = (aimCf * CFrame.new(0, 0.85, -8.9)).Position
	model.PrimaryPart = base

	local turret: RailgunTurret = {
		name = name,
		base = base,
		muzzlePos = muzzlePos,
		indicatorPart = indicatorPart,
		indicatorLight = indicatorLight,
		statusLabel = statusLabel,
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

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return PitRailgunService
