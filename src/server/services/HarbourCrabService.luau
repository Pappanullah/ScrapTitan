--!strict

-- Schrott-Krabbe: eigener Gegner in der Hafen-Arena. Erst Beine und Scheren abschneiden,
-- dann den Panzer knacken. Sie laeuft auf Spieler zu und schlaegt mit angekuendigten Hieben.
-- Aufbau: ein verankerter Root, alles andere per Weld daran (nur der Root wird bewegt).

local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local HarbourCrabService = {}

local HOME = Vector3.new(0, 0.75, -540)
local ROAM_RADIUS = 26
local WAKE_RADIUS = 140
local WALK_SPEED = 7
local STAND_HEIGHT = 5.4
local SLAM_EVERY = 4.5
local SLAM_WINDUP = 1.1
local SLAM_RADIUS = 9
local SLAM_DAMAGE = 14
local RESPAWN_SECONDS = 90
local LIMB_HP = 90
local SHELL_HP = 320
local KILL_REWARD = 600
local STEP = 1 / 30

local RED = Color3.fromRGB(226, 76, 52)
local RED_DARK = Color3.fromRGB(150, 46, 46)
local ORANGE = Color3.fromRGB(242, 130, 38)
local YELLOW = Color3.fromRGB(255, 205, 45)
local NAVY = Color3.fromRGB(34, 40, 70)
local STEEL = Color3.fromRGB(178, 188, 204)
local WHITE = Color3.fromRGB(246, 246, 240)
local BLUE = Color3.fromRGB(48, 132, 224)
local GOLD = Color3.fromRGB(255, 208, 40)

type Limb = {
	id: string,
	name: string,
	part: BasePart,
	joint: Weld,
	rest: CFrame,
	side: number,
	isClaw: boolean,
	hp: number,
	alive: boolean,
}

type Crab = {
	model: Model,
	root: BasePart,
	shell: BasePart,
	limbs: { Limb },
	shellHp: number,
	position: Vector3,
	yaw: number,
	walkPhase: number,
	nextSlamAt: number,
	slamAt: number?,
	slamPos: Vector3,
	slamMark: BasePart?,
	slamClaw: Limb?,
	barFill: Frame,
	barText: TextLabel,
	helpers: { [number]: boolean },
	golden: boolean,
	shellMax: number,
	limbMax: number,
}

local _crab: Crab? = nil
local _folder: Folder? = nil
local _accumulator = 0
local _spawnCount = 0

-- jede dritte Krabbe ist golden: zaeher, dafuer dreifache Praemie
local GOLD_EVERY = 3
local GOLD_SKIN: { [string]: Color3 } = {
	[RED:ToHex()] = Color3.fromRGB(255, 200, 40),
	[RED_DARK:ToHex()] = Color3.fromRGB(190, 130, 20),
	[ORANGE:ToHex()] = Color3.fromRGB(255, 226, 90),
	[YELLOW:ToHex()] = Color3.fromRGB(255, 250, 210),
}

local function _part(
	parent: Instance,
	name: string,
	size: Vector3,
	color: Color3,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Anchored = false
	p.Parent = parent
	return p
end

local function _weld(base: BasePart, part: BasePart, c0: CFrame): Weld
	local w = Instance.new("Weld")
	w.Part0 = base
	w.Part1 = part
	w.C0 = c0
	part.CFrame = base.CFrame * c0
	w.Parent = part
	return w
end

local function _ellipsoid(
	parent: Instance,
	name: string,
	base: BasePart,
	size: Vector3,
	offset: CFrame,
	color: Color3
): Part
	local p = _part(parent, name, size, color, nil)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	_weld(base, p, offset)
	return p
end

local function _deco(
	parent: Instance,
	name: string,
	base: BasePart,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	shape: Enum.PartType?
): Part
	local p = _part(parent, name, size, color, shape)
	_weld(base, p, offset)
	return p
end

-- Zylinder liegen entlang X; diese Drehung stellt sie entlang Y oder Z
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))
local ALONG_Z = CFrame.Angles(0, math.rad(90), 0)

local function _buildBody(model: Model, root: BasePart): BasePart
	local shell = _ellipsoid(model, "Shell", root, Vector3.new(15, 7.5, 12), CFrame.new(), RED)
	shell.CanQuery = true
	shell.CanCollide = true
	_ellipsoid(model, "Belly", root, Vector3.new(13, 4.5, 10.5), CFrame.new(0, -1.7, 0), RED_DARK)
	_ellipsoid(model, "Rim", root, Vector3.new(15.6, 1.2, 12.6), CFrame.new(0, -0.5, 0), YELLOW)
	-- Flicken und Nieten auf dem Panzer
	_ellipsoid(model, "Patch", root, Vector3.new(5, 1.2, 4), CFrame.new(-2.5, 3.3, 1.5), ORANGE)
	_ellipsoid(model, "Patch", root, Vector3.new(3.5, 1, 3), CFrame.new(3.6, 3, 0.2), BLUE)
	for i = -3, 3 do
		local x = i * 2.1
		local z = -math.sqrt(math.max(0, 1 - (x / 7.8) ^ 2)) * 6.2
		_deco(
			model,
			"Rivet",
			root,
			Vector3.new(0.9, 0.9, 0.9),
			CFrame.new(x, 0.1, z),
			STEEL,
			Enum.PartType.Ball
		)
	end
	-- Schrott auf dem Ruecken: Fass, Schornstein und Fahne
	_deco(
		model,
		"Barrel",
		root,
		Vector3.new(3, 2.6, 2.6),
		CFrame.new(2.2, 4.3, 2.4) * UPRIGHT,
		BLUE,
		Enum.PartType.Cylinder
	)
	_deco(
		model,
		"BarrelBand",
		root,
		Vector3.new(0.4, 2.8, 2.8),
		CFrame.new(2.2, 4.4, 2.4) * UPRIGHT,
		YELLOW,
		Enum.PartType.Cylinder
	)
	_deco(
		model,
		"Chimney",
		root,
		Vector3.new(3.4, 1.3, 1.3),
		CFrame.new(-2.8, 4.6, 2.8) * UPRIGHT,
		NAVY,
		Enum.PartType.Cylinder
	)
	_deco(
		model,
		"ChimneyCap",
		root,
		Vector3.new(0.5, 1.8, 1.8),
		CFrame.new(-2.8, 6.4, 2.8) * UPRIGHT,
		ORANGE,
		Enum.PartType.Cylinder
	)
	_deco(model, "Pole", root, Vector3.new(0.3, 4.5, 0.3), CFrame.new(0, 5.5, 3.2), NAVY, nil)
	_deco(model, "Flag", root, Vector3.new(2.6, 1.6, 0.2), CFrame.new(1.4, 6.9, 3.2), RED, nil)
	-- Stielaugen mit Lampen, vorne ist -Z
	for _, side in { -1, 1 } do
		_deco(
			model,
			"Stalk",
			root,
			Vector3.new(3.2, 0.8, 0.8),
			CFrame.new(side * 2.4, 3.6, -4.4) * UPRIGHT,
			STEEL,
			Enum.PartType.Cylinder
		)
		_deco(
			model,
			"Eye",
			root,
			Vector3.new(2.3, 2.3, 2.3),
			CFrame.new(side * 2.4, 5.6, -4.4),
			WHITE,
			Enum.PartType.Ball
		)
		_deco(
			model,
			"Pupil",
			root,
			Vector3.new(1.1, 1.1, 1.1),
			CFrame.new(side * 2.3, 5.6, -5.35),
			NAVY,
			Enum.PartType.Ball
		)
		_deco(
			model,
			"Brow",
			root,
			Vector3.new(2.6, 0.5, 1),
			CFrame.new(side * 2.4, 6.9, -4.7) * CFrame.Angles(0, 0, side * math.rad(18)),
			NAVY,
			nil
		)
		_deco(
			model,
			"Tooth",
			root,
			Vector3.new(1, 1.2, 0.5),
			CFrame.new(side * 1.1, -1.5, -5.9),
			WHITE,
			nil
		)
	end
	_deco(model, "Mouth", root, Vector3.new(5, 1.1, 0.6), CFrame.new(0, -1, -5.8), NAVY, nil)
	return shell
end

local function _makeLimbPart(
	model: Model,
	id: string,
	size: Vector3,
	color: Color3,
	name: string
): Part
	local p = _part(model, id, size, color, Enum.PartType.Cylinder)
	p.CanQuery = true
	p:SetAttribute("IsHarbourBoss", true)
	p:SetAttribute("LimbId", id)
	p:SetAttribute("DisplayName", name)
	return p
end

local function _buildLeg(model: Model, root: BasePart, side: number, index: number): Limb
	local z = (index - 2) * 3.6 + 0.6
	local id = string.format("Leg%s%d", if side < 0 then "L" else "R", index)
	-- Oberschenkel zeigt nach aussen, leicht nach oben
	local rest = CFrame.new(side * 6, -0.8, z)
		* CFrame.Angles(0, 0, side * math.rad(16))
		* CFrame.new(side * 2.4, 0, 0)
	local thigh = _makeLimbPart(model, id, Vector3.new(4.8, 1.7, 1.7), ORANGE, "Krabbenbein")
	local joint = _weld(root, thigh, rest)
	local knee = CFrame.new(side * 2.4, 0, 0)
	_deco(model, "Knee", thigh, Vector3.new(2.2, 2.2, 2.2), knee, NAVY, Enum.PartType.Ball)
	local shin = knee * CFrame.Angles(0, 0, side * math.rad(-86)) * CFrame.new(side * 2.6, 0, 0)
	_deco(model, "Shin", thigh, Vector3.new(5.2, 1.2, 1.2), shin, RED, Enum.PartType.Cylinder)
	_deco(
		model,
		"Foot",
		thigh,
		Vector3.new(1.7, 1.7, 1.7),
		shin * CFrame.new(side * 2.5, 0, 0),
		YELLOW,
		Enum.PartType.Ball
	)
	return {
		id = id,
		name = "Krabbenbein",
		part = thigh,
		joint = joint,
		rest = rest,
		side = side,
		isClaw = false,
		hp = LIMB_HP,
		alive = true,
	}
end

local function _buildClaw(model: Model, root: BasePart, side: number): Limb
	local id = if side < 0 then "ClawL" else "ClawR"
	local rest = CFrame.new(side * 6.2, 0.2, -3.6)
		* CFrame.Angles(0, side * math.rad(-28), 0)
		* ALONG_Z
		* CFrame.new(2.2, 0, 0)
	local arm = _makeLimbPart(model, id, Vector3.new(4.4, 2, 2), ORANGE, "Krabbenschere")
	local joint = _weld(root, arm, rest)
	-- im Arm-System zeigt +X nach vorne
	local hand = CFrame.new(3.8, 0, 0)
	_ellipsoid(model, "Fist", arm, Vector3.new(4.4, 3.6, 4), hand, RED)
	_ellipsoid(
		model,
		"JawTop",
		arm,
		Vector3.new(4.6, 1.5, 2.2),
		hand * CFrame.new(3, 1.2, 0) * CFrame.Angles(0, 0, math.rad(12)),
		RED
	)
	_ellipsoid(
		model,
		"JawBottom",
		arm,
		Vector3.new(3.8, 1.1, 1.8),
		hand * CFrame.new(2.8, -1.2, 0) * CFrame.Angles(0, 0, math.rad(-14)),
		RED_DARK
	)
	for i = 0, 2 do
		_deco(
			model,
			"Fang",
			arm,
			Vector3.new(0.6, 0.8, 0.6),
			hand * CFrame.new(2.2 + i * 1.1, 0.35, 0),
			WHITE,
			nil
		)
	end
	_deco(
		model,
		"Cuff",
		arm,
		Vector3.new(0.9, 2.8, 2.8),
		CFrame.new(1.8, 0, 0),
		YELLOW,
		Enum.PartType.Cylinder
	)
	return {
		id = id,
		name = "Krabbenschere",
		part = arm,
		joint = joint,
		rest = rest,
		side = side,
		isClaw = true,
		hp = LIMB_HP,
		alive = true,
	}
end

local function _buildBar(root: BasePart): (Frame, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Name = "CrabBar"
	gui.Size = UDim2.fromOffset(190, 34)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 10, 0)
	gui.MaxDistance = 170
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Parent = root

	local back = Instance.new("Frame")
	back.Size = UDim2.new(1, 0, 0, 10)
	back.Position = UDim2.new(0, 0, 1, -10)
	back.BackgroundColor3 = NAVY
	back.BorderSizePixel = 0
	back.Parent = gui
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = ORANGE
	fill.BorderSizePixel = 0
	fill.Parent = back

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, 0, 0, 22)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.GothamBlack
	text.TextScaled = true
	text.TextColor3 = WHITE
	text.TextStrokeTransparency = 0.2
	text.Text = "SCHROTT-KRABBE"
	text.Parent = gui
	return fill, text
end

local function _getFolder(): Folder
	local folder = _folder
	if folder and folder.Parent then
		return folder
	end
	local made = Instance.new("Folder")
	made.Name = "HarbourBoss"
	made.Parent = Workspace
	_folder = made
	return made
end

local function _rootFrame(crab: Crab): CFrame
	local lost = 0
	for _, limb in crab.limbs do
		if not limb.alive and not limb.isClaw then
			lost += 1
		end
	end
	local height = STAND_HEIGHT - lost * 0.4
	return CFrame.new(crab.position + Vector3.new(0, height, 0)) * CFrame.Angles(0, crab.yaw, 0)
end

local function _spawn(): ()
	_spawnCount += 1
	local golden = _spawnCount % GOLD_EVERY == 0
	local toughness = if golden then 1.6 else 1
	local model = Instance.new("Model")
	model.Name = "SchrottKrabbe"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local root = _part(model, "Root", Vector3.new(1, 1, 1), NAVY, nil)
	root.Transparency = 1
	root.Anchored = true
	root.CFrame = CFrame.new(HOME + Vector3.new(0, STAND_HEIGHT, 0))
	model.PrimaryPart = root

	local shell = _buildBody(model, root)
	local limbs: { Limb } = {}
	for _, side in { -1, 1 } do
		for index = 1, 3 do
			table.insert(limbs, _buildLeg(model, root, side, index))
		end
		table.insert(limbs, _buildClaw(model, root, side))
	end
	local fill, text = _buildBar(root)
	if golden then
		for _, desc in model:GetDescendants() do
			if desc:IsA("BasePart") then
				desc.Color = GOLD_SKIN[desc.Color:ToHex()] or desc.Color
			end
		end
		text.TextColor3 = GOLD
		text.Text = "★ GOLDENE KRABBE ★"
	end
	for _, limb in limbs do
		limb.hp = LIMB_HP * toughness
	end
	model.Parent = _getFolder()
	if _spawnCount > 1 then
		local payload: Remotes.ActionFeedPayload = {
			text = if golden
				then "★ GOLDENE KRABBE im Schrotthafen!"
				else "Die Krabbe ist zurück im Hafen!",
			color = if golden then GOLD else ORANGE,
		}
		Remotes.get("ActionFeed"):FireAllClients(payload)
	end

	_crab = {
		model = model,
		root = root,
		shell = shell,
		limbs = limbs,
		shellHp = SHELL_HP * toughness,
		golden = golden,
		shellMax = SHELL_HP * toughness,
		limbMax = LIMB_HP * toughness,
		position = HOME,
		yaw = math.pi,
		walkPhase = 0,
		nextSlamAt = os.clock() + SLAM_EVERY,
		slamAt = nil,
		slamPos = HOME,
		slamMark = nil,
		slamClaw = nil,
		barFill = fill,
		barText = text,
		helpers = {},
	}
end

local function _limbsAlive(crab: Crab): number
	local count = 0
	for _, limb in crab.limbs do
		if limb.alive then
			count += 1
		end
	end
	return count
end

local function _updateBar(crab: Crab): ()
	local total = crab.shellMax + #crab.limbs * crab.limbMax
	local left = math.max(0, crab.shellHp)
	for _, limb in crab.limbs do
		left += if limb.alive then limb.hp else 0
	end
	crab.barFill.Size = UDim2.fromScale(math.clamp(left / total, 0, 1), 1)
	local alive = _limbsAlive(crab)
	crab.barText.Text = if alive > 0
		then string.format(
			"%s  (%d Teile)",
			if crab.golden then "★ GOLD-KRABBE" else "SCHROTT-KRABBE",
			alive
		)
		else "PANZER KNACKEN!"
end

local function _dropLoot(name: string, value: number, weight: number, at: Vector3): ()
	CarryService.spawnDropAtPosition({
		id = HttpService:GenerateGUID(false),
		name = name,
		value = value,
		weight = weight,
		isCore = false,
		passiveCashPerSec = 0,
		mutationId = "Normal",
		mutationColor = nil,
	}, at)
end

local function _detachLimb(crab: Crab, limb: Limb, player: Player): ()
	limb.alive = false
	local part = limb.part
	local away = part.Position - crab.root.Position
	part:SetAttribute("IsHarbourBoss", nil)
	part.CanQuery = false
	_dropLoot(limb.name, if limb.isClaw then 70 else 35, 6, part.Position)
	-- das Teil fliegt als lose Baugruppe davon
	limb.joint:Destroy()
	part.Massless = false
	part.CanCollide = true
	part.AssemblyLinearVelocity = Vector3.new(away.X, 0, away.Z).Unit * 26 + Vector3.new(0, 34, 0)
	part.AssemblyAngularVelocity = Vector3.new(4, 3, 5)
	local debris = Instance.new("Model")
	debris.Name = "CrabDebris"
	for _, child in crab.model:GetChildren() do
		if child:IsA("BasePart") then
			local weld = child:FindFirstChildOfClass("Weld")
			if weld and weld.Part0 == part then
				child.Parent = debris
			end
		end
	end
	part.Parent = debris
	debris.Parent = _getFolder()
	Debris:AddItem(debris, 4)

	if _limbsAlive(crab) == 0 then
		crab.shell:SetAttribute("IsHarbourBoss", true)
		crab.shell:SetAttribute("DisplayName", "Krabbenpanzer")
		PlayerDataService.sendToast(player, "Jetzt den Panzer knacken!", GOLD)
	end
end

local function _clearSlam(crab: Crab): ()
	if crab.slamMark then
		crab.slamMark:Destroy()
		crab.slamMark = nil
	end
	crab.slamAt = nil
	crab.slamClaw = nil
end

local function _defeat(crab: Crab): ()
	_crab = nil
	_clearSlam(crab)
	local center = crab.root.Position
	for i = 1, 5 do
		local angle = i / 5 * math.pi * 2
		local at = center + Vector3.new(math.cos(angle) * 6, 2, math.sin(angle) * 6)
		_dropLoot("Krabbenkern", 120, 5, at)
	end
	for _, desc in crab.model:GetDescendants() do
		if desc:IsA("Weld") or desc:IsA("BillboardGui") then
			desc:Destroy()
		elseif desc:IsA("BasePart") and desc ~= crab.root then
			desc.CanQuery = false
			desc:SetAttribute("IsHarbourBoss", nil)
			local out = desc.Position - center + Vector3.new(0, 4, 0)
			desc.AssemblyLinearVelocity = out.Unit * 45 + Vector3.new(0, 25, 0)
		end
	end
	Debris:AddItem(crab.model, 4)
	local reward = if crab.golden then KILL_REWARD * 3 else KILL_REWARD
	for userId in crab.helpers do
		local player = Players:GetPlayerByUserId(userId)
		if player then
			local paid = if PlayerDataService.hasSkill(player, "Tyc_Overcharge")
				then math.floor(reward * 1.5)
				else reward
			PlayerDataService.addCash(player, paid)
			PlayerDataService.sync(player)
		end
	end
	local payload: Remotes.ActionFeedPayload = {
		text = string.format("★ KRABBE ZERLEGT! +$%d für alle Helfer", reward),
		color = GOLD,
	}
	Remotes.get("ActionFeed"):FireAllClients(payload)
	task.delay(RESPAWN_SECONDS, _spawn)
end

function HarbourCrabService.damage(
	player: Player,
	part: BasePart,
	damage: number
): (boolean, boolean, number)
	local crab = _crab
	if not crab or not part:IsDescendantOf(crab.model) then
		return false, false, 1
	end
	if part:GetAttribute("IsHarbourBoss") ~= true then
		return false, false, 1
	end
	crab.helpers[player.UserId] = true

	if part == crab.shell then
		crab.shellHp -= damage
		if crab.shellHp <= 0 then
			_defeat(crab)
			return true, true, 0
		end
		_updateBar(crab)
		return true, false, math.clamp(crab.shellHp / crab.shellMax, 0, 1)
	end

	for _, limb in crab.limbs do
		if limb.part == part and limb.alive then
			limb.hp -= damage
			local detached = limb.hp <= 0
			if detached then
				_detachLimb(crab, limb, player)
			end
			_updateBar(crab)
			return true, detached, math.clamp(limb.hp / crab.limbMax, 0, 1)
		end
	end
	return false, false, 1
end

local function _nearestPlayer(): (BasePart?, Humanoid?, number)
	local best: BasePart? = nil
	local bestHumanoid: Humanoid? = nil
	local bestDistance = math.huge
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
			local offset = root.Position - HOME
			local distance = Vector2.new(offset.X, offset.Z).Magnitude
			if distance < bestDistance then
				best, bestHumanoid, bestDistance = root, humanoid, distance
			end
		end
	end
	return best, bestHumanoid, bestDistance
end

local function _startSlam(crab: Crab, target: Vector3, now: number): ()
	for _, limb in crab.limbs do
		if limb.isClaw and limb.alive then
			-- abwechselnd, falls beide Scheren noch dran sind
			if not crab.slamClaw or math.random() < 0.5 then
				crab.slamClaw = limb
			end
		end
	end
	if not crab.slamClaw then
		return
	end
	crab.slamAt = now + SLAM_WINDUP
	crab.slamPos = Vector3.new(target.X, HOME.Y + 0.3, target.Z)
	local mark = Instance.new("Part")
	mark.Name = "CrabSlamMark"
	mark.Shape = Enum.PartType.Cylinder
	mark.Size = Vector3.new(0.2, SLAM_RADIUS * 2, SLAM_RADIUS * 2)
	mark.CFrame = CFrame.new(crab.slamPos) * UPRIGHT
	mark.Color = Color3.fromRGB(255, 0, 60)
	mark.Material = Enum.Material.Neon
	mark.Transparency = 0.3
	mark.Anchored = true
	mark.CanCollide = false
	mark.CanQuery = false
	mark.CanTouch = false
	mark.CastShadow = false
	mark.Parent = _getFolder()
	crab.slamMark = mark
end

local function _landSlam(crab: Crab): ()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and humanoid then
			local offset = root.Position - crab.slamPos
			-- wer rechtzeitig springt oder wegläuft, bleibt heil
			if Vector2.new(offset.X, offset.Z).Magnitude <= SLAM_RADIUS and offset.Y < 6 then
				humanoid:TakeDamage(SLAM_DAMAGE)
			end
		end
	end
	_clearSlam(crab)
end

local function _step(dt: number): ()
	local crab = _crab
	if not crab then
		return
	end
	local target, _, distance = _nearestPlayer()
	if not target or distance > WAKE_RADIUS then
		return
	end
	local now = os.clock()
	local toTarget = target.Position - crab.position
	local flat = Vector3.new(toTarget.X, 0, toTarget.Z)
	local walking = false

	if flat.Magnitude > 0.5 and distance < ROAM_RADIUS + 30 then
		-- vorne ist -Z
		local wanted = math.atan2(-flat.X, -flat.Z)
		local turn = (wanted - crab.yaw + math.pi) % (math.pi * 2) - math.pi
		crab.yaw += math.clamp(turn, -1.8 * dt, 1.8 * dt)
		if flat.Magnitude > 14 and not crab.slamAt then
			local legs = 0
			for _, limb in crab.limbs do
				if limb.alive and not limb.isClaw then
					legs += 1
				end
			end
			local speed = WALK_SPEED * (0.25 + 0.75 * legs / 6)
			local nextPos = crab.position + flat.Unit * speed * dt
			local fromHome = nextPos - HOME
			if fromHome.Magnitude <= ROAM_RADIUS then
				crab.position = nextPos
				walking = true
			end
		end
	end

	if crab.slamAt then
		if now >= crab.slamAt then
			_landSlam(crab)
			crab.nextSlamAt = now + SLAM_EVERY
		end
	elseif now >= crab.nextSlamAt and flat.Magnitude < 22 then
		_startSlam(crab, target.Position, now)
	end

	if walking then
		crab.walkPhase += dt * 9
	end
	local bob = if walking then math.abs(math.sin(crab.walkPhase)) * 0.35 else 0
	crab.root.CFrame = _rootFrame(crab) + Vector3.new(0, bob + math.sin(now * 2) * 0.12, 0)

	for index, limb in crab.limbs do
		if not limb.alive then
			continue
		end
		local lift = 0
		if limb.isClaw then
			lift = math.sin(now * 2.4 + limb.side) * 0.12
			if limb == crab.slamClaw and crab.slamAt then
				lift = 1.1 * math.clamp(1 - (crab.slamAt - now - 0.15) / SLAM_WINDUP, 0, 1)
			end
			-- im Arm-System hebt eine Drehung um Z die Schere nach oben
			limb.joint.C0 = limb.rest
				* CFrame.new(-2.2, 0, 0)
				* CFrame.Angles(0, 0, lift)
				* CFrame.new(2.2, 0, 0)
		elseif walking then
			lift = math.sin(crab.walkPhase + index * 2.1) * 0.22
			limb.joint.C0 = limb.rest * CFrame.Angles(0, lift * 0.6, lift)
		end
	end
end

function HarbourCrabService.init(): ()
	if not Workspace:FindFirstChild("Schrotthafen") then
		return
	end
	_spawn()
	RunService.Heartbeat:Connect(function(dt: number)
		_accumulator += dt
		if _accumulator >= STEP then
			_step(math.min(_accumulator, 0.1))
			_accumulator = 0
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		local crab = _crab
		if crab then
			crab.helpers[player.UserId] = nil
		end
	end)
end

return HarbourCrabService
