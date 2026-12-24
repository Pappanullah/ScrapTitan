--!strict
-- Weltausbau W3: Bosse in eigenen Arenen. Daten in BossConfig.
-- Ablauf: Spieler betritt die Arena -> Boss steigt auf (unverwundbar) -> drei Phasen mit
-- roten Warnzeichen -> Beute und Geld -> Pause -> naechstes Mal eine Stufe schwerer.
-- Verlaesst alles die Arena, zieht er sich zurueck und ist wieder voll.
-- Schaden kommt ueber SalvageService (Attribut IsZoneBoss) -> BossService.damage.
-- Der Client zeigt die Leiste aus den Attributen der Modelle in Workspace.ZoneBosses.

local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local BossConfig = require(Shared:WaitForChild("config"):WaitForChild("BossConfig"))
local WorldConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local world = script.Parent.Parent:WaitForChild("world")
local areas = world:WaitForChild("areas")
local ZoneIsland = require(areas:WaitForChild("ZoneIsland"))
local HafenKit = require(areas:WaitForChild("HafenKit"))
local Kit = require(world:WaitForChild("StationKit"))
local Scenery = require(world:WaitForChild("SceneryKit"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local EnemyService = require(script.Parent:WaitForChild("EnemyService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local BossService = {}

type Def = BossConfig.BossDef

type Arena = {
	def: Def,
	center: Vector3,
	model: Model?,
	parts: { BasePart },
	sign: TextLabel?,
	hp: number,
	maxHp: number,
	phase: number,
	level: number,
	state: string,
	stateUntil: number,
	nextAttackAt: number,
	attackIndex: number,
	pending: (() -> ())?,
	helpers: { [number]: boolean },
	emptySince: number,
	readyAt: number,
}

local TOP = 0.75
local RADIUS = 30
local STEP = 1 / 10
local RISE_SECONDS = 2.5
local KILL_FLAG_KEY = "_bosses"
local GRACE = 1.0
local RED = Color3.fromRGB(255, 70, 60)
local MAX_LEVEL = 5

local _arenas: { Arena } = {}
local _byPart: { [BasePart]: Arena } = {}
local _folder: Folder? = nil
local _props: Folder? = nil
local _accumulator = 0
local _initialized = false
local _rng = Random.new()
local _lastTouch: { [Player]: number } = {}

local function _flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function _inside(arena: Arena, extra: number): { Player }
	local list: { Player } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if
			root
			and root:IsA("BasePart")
			and humanoid
			and humanoid.Health > 0
			and (_flat(root.Position) - _flat(arena.center)).Magnitude <= RADIUS + extra
			and math.abs(root.Position.Y - arena.center.Y) < 40
		then
			table.insert(list, player)
		end
	end
	return list
end

local function _rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function _announce(arena: Arena, text: string, color: Color3): ()
	local feed = Remotes.get("ActionFeed")
	for _, player in _inside(arena, 20) do
		feed:FireClient(player, { text = text, color = color })
	end
end

-- ---------------------------------------------------------------------------
-- Figur
-- ---------------------------------------------------------------------------

local function _piece(
	model: Model,
	parts: { BasePart },
	shape: Enum.PartType,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	neon: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = "Part"
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p:SetAttribute("KeepColor", true)
	p:SetAttribute("IsZoneBoss", true)
	p.Parent = model
	table.insert(parts, p)
	return p
end

local BALL = Enum.PartType.Ball
local BLOCK = Enum.PartType.Block
local CYL = Enum.PartType.Cylinder

-- Bilderbuch: Blender-Modell (ReplicatedStorage.Assets.BB_<id>) als Aussehen. Die alten Formen
-- bleiben als unsichtbare Treffer-Koerper (Trefferflaeche, Leben, Balance unveraendert) und als
-- Ersatz, falls das Modell fehlt.
local MESH_SCALE: { [string]: number } = {
	Boss_RustKraken = 1.7,
	Boss_ClockworkSphinx = 1.5,
	Boss_BogMother = 1.9,
	Boss_FrostForeman = 2.3,
	Boss_GoldColossus = 2.3,
	Boss_MagmaSmith = 2.2,
	Boss_GridWarden = 2.2,
	Boss_StormAdmiral = 2.0,
	Boss_LeviathanBell = 1.7,
	Boss_CoreSovereign = 2.1,
	Boss_SkyWhale = 2.0,
	Boss_SlagHeart = 1.9,
}

local function _dressMesh(model: Model, parts: { BasePart }, id: string, base: CFrame): ()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local template = if assets then assets:FindFirstChild("BB_" .. id) else nil
	if not template then
		return
	end
	local meshes: { MeshPart } = {}
	for _, desc in ipairs(template:GetDescendants()) do
		if desc:IsA("MeshPart") then
			table.insert(meshes, desc)
		end
	end
	if template:IsA("MeshPart") then
		table.insert(meshes, template)
	end
	if #meshes == 0 then
		return
	end
	local bboxCF: CFrame
	local bboxSize: Vector3
	if template:IsA("Model") then
		bboxCF, bboxSize = template:GetBoundingBox()
	else
		local single = template :: BasePart
		bboxCF, bboxSize = single.CFrame, single.Size
	end
	-- Claude-Design-Vorlagen bringen Groesse und Ursprung (Fussmitte bei 0,0,0) als Attribute mit;
	-- alte Vorlagen behalten Tabelle und Kasten-Mitte.
	local own = template:GetAttribute("MeshScale")
	local scale = if type(own) == "number" then own else MESH_SCALE[id] or 2
	local origin = if template:GetAttribute("FootOrigin") == true
		then Vector3.zero
		else Vector3.new(
			bboxCF.Position.X,
			bboxCF.Position.Y - bboxSize.Y * 0.5,
			bboxCF.Position.Z
		)
	local oldParts = table.clone(parts)
	for _, mp in meshes do
		local part = mp:Clone()
		part.Size = mp.Size * scale
		part.CFrame = base * CFrame.new((mp.Position - origin) * scale) * mp.CFrame.Rotation
		local hex = string.match(mp.Name, "__(%x%x%x%x%x%x)%f[^%x]")
		if hex then
			part.Color = Color3.fromHex(hex)
		end
		part.Material = if mp:GetAttribute("Glow") == true
			then Enum.Material.Neon
			else Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = true
		part.CastShadow = true
		part:SetAttribute("KeepColor", true)
		part:SetAttribute("IsZoneBoss", true)
		-- Teile wie Lava-Pfuetzen erscheinen erst ab ihrer Phase und sind nie treffbar
		local fromPhase = mp:GetAttribute("FromPhase")
		if type(fromPhase) == "number" then
			part:SetAttribute("FromPhase", fromPhase)
			part.Transparency = 1
			part.CanQuery = false
			part:SetAttribute("Grounded", mp:GetAttribute("Grounded"))
		end
		part.Parent = model
		table.insert(parts, part)
	end
	-- MeshHitbox: nur das Modell selbst ist treffbar, die alten (breiteren) Koerper fallen weg
	local meshHitbox = template:GetAttribute("MeshHitbox") == true
	for _, old in oldParts do
		if meshHitbox then
			table.remove(parts, table.find(parts, old) :: number)
			old:Destroy()
		else
			old.Transparency = 1
		end
	end
end

local function _figure(def: Def, base: CFrame): (Model, { BasePart })
	local model = Instance.new("Model")
	model.Name = def.id
	local parts: { BasePart } = {}
	local function add(
		shape: Enum.PartType,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		neon: boolean?
	): ()
		_piece(model, parts, shape, size, base * offset, color, neon)
	end
	local dark = def.body:Lerp(Color3.new(0, 0, 0), 0.4)
	local white = Color3.fromRGB(250, 250, 240)
	if def.shape == "kraken" then
		add(BALL, Vector3.new(13, 13, 13), CFrame.new(0, 8, 0), def.body)
		for _, x in { -3, 3 } do
			add(BALL, Vector3.new(3.4, 3.4, 3.4), CFrame.new(x, 10, -5.6), white)
			add(BALL, Vector3.new(1.6, 1.6, 1.6), CFrame.new(x, 10, -7.2), def.accent, true)
		end
		for i = 1, 8 do
			local turn = CFrame.Angles(0, i / 8 * math.pi * 2, 0)
			add(CYL, Vector3.new(8, 2.6, 2.6), turn * CFrame.new(8, 2.4, 0), dark)
			add(BALL, Vector3.new(3, 3, 3), turn * CFrame.new(12.5, 1.6, 0), def.accent)
		end
	elseif def.shape == "sphinx" then
		add(BLOCK, Vector3.new(10, 7, 14), CFrame.new(0, 5, 2), def.body)
		for _, x in { -4, 4 } do
			add(BLOCK, Vector3.new(3, 2.6, 9), CFrame.new(x, 1.3, -7), dark)
		end
		add(BLOCK, Vector3.new(7, 7, 6), CFrame.new(0, 11.5, -4), def.body)
		add(BLOCK, Vector3.new(10, 2, 7), CFrame.new(0, 15.5, -4), dark)
		for _, x in { -1.8, 1.8 } do
			add(BALL, Vector3.new(1.8, 1.8, 1.8), CFrame.new(x, 12, -7.2), def.accent, true)
		end
		for _, x in { -5.6, 5.6 } do
			add(CYL, Vector3.new(1.4, 9, 9), CFrame.new(x, 8, 3), Color3.fromRGB(200, 98, 56))
		end
	elseif def.shape == "golem" then
		add(BLOCK, Vector3.new(11, 12, 8), CFrame.new(0, 9, 0), def.body)
		add(BALL, Vector3.new(7, 7, 7), CFrame.new(0, 18, 0), def.body)
		add(BLOCK, Vector3.new(8, 2, 8), CFrame.new(0, 21.5, 0), def.accent, true)
		for _, x in { -1.6, 1.6 } do
			add(BALL, Vector3.new(1.6, 1.6, 1.6), CFrame.new(x, 18.4, -3.4), def.accent, true)
		end
		for _, x in { -8, 8 } do
			add(BALL, Vector3.new(6, 6, 6), CFrame.new(x, 8, -2), dark)
			add(BLOCK, Vector3.new(4, 3, 4), CFrame.new(x * 0.5, 1.6, 0), dark)
		end
	elseif def.shape == "smith" then
		add(BLOCK, Vector3.new(10, 9, 8), CFrame.new(0, 8, 0), def.body)
		add(BALL, Vector3.new(6, 6, 6), CFrame.new(0, 15.5, 0), dark)
		for _, x in { -1.4, 1.4 } do
			add(BALL, Vector3.new(1.4, 1.4, 1.4), CFrame.new(x, 16, -2.9), def.accent, true)
			add(BLOCK, Vector3.new(3.6, 4, 4), CFrame.new(x * 2, 2, 0), dark)
		end
		add(BLOCK, Vector3.new(7, 2, 1), CFrame.new(0, 8, -4.3), def.accent, true)
		add(
			CYL,
			Vector3.new(11, 1.4, 1.4),
			CFrame.new(8, 12, 0) * CFrame.Angles(0, 0, math.pi / 2),
			dark
		)
		add(BLOCK, Vector3.new(7, 5, 5), CFrame.new(8, 18, 0), def.accent, true)
	elseif def.shape == "ship" then
		add(BALL, Vector3.new(12, 12, 12), CFrame.new(0, 16, 0), def.body)
		for _, x in { -7, 7 } do
			add(BALL, Vector3.new(9, 9, 9), CFrame.new(x, 16, 0), def.body)
		end
		add(BLOCK, Vector3.new(12, 4, 7), CFrame.new(0, 7, 0), dark)
		add(BLOCK, Vector3.new(14, 1.2, 8), CFrame.new(0, 9.6, 0), def.accent)
		for _, x in { -4, 0, 4 } do
			add(
				CYL,
				Vector3.new(4, 2, 2),
				CFrame.new(x, 7, -5) * CFrame.Angles(0, math.pi / 2, 0),
				def.body
			)
			add(BALL, Vector3.new(1.4, 1.4, 1.4), CFrame.new(x, 7, -7), def.accent, true)
		end
	elseif def.shape == "core" then
		add(BALL, Vector3.new(12, 12, 12), CFrame.new(0, 14, 0), def.accent, true)
		for i = 1, 3 do
			local turn = CFrame.new(0, 14, 0) * CFrame.Angles(i * 1.05, i * 2.1, 0)
			for j = 1, 10 do
				local around = turn * CFrame.Angles(0, j / 10 * math.pi * 2, 0)
				add(BLOCK, Vector3.new(4, 1.4, 1.4), around * CFrame.new(0, 0, -11), def.body)
			end
		end
		add(BLOCK, Vector3.new(10, 3, 10), CFrame.new(0, 2, 0), dark)
		for _, x in { -2.4, 2.4 } do
			add(BALL, Vector3.new(2, 2, 2), CFrame.new(x, 15, -6), dark)
		end
	elseif def.shape == "whale" then
		add(BALL, Vector3.new(15, 15, 15), CFrame.new(0, 14, -2), def.body)
		add(BALL, Vector3.new(12, 12, 12), CFrame.new(0, 14, 6), def.body)
		add(BALL, Vector3.new(7, 7, 7), CFrame.new(0, 15, 13), def.body)
		add(BLOCK, Vector3.new(14, 1.4, 5), CFrame.new(0, 17, 18), dark)
		for _, x in { -10, 10 } do
			add(BLOCK, Vector3.new(8, 1.2, 5), CFrame.new(x, 11, 0), dark)
		end
		add(BALL, Vector3.new(11, 11, 11), CFrame.new(0, 10.5, -3), def.accent)
		for _, x in { -4.6, 4.6 } do
			add(BALL, Vector3.new(2.4, 2.4, 2.4), CFrame.new(x, 16.5, -8), dark)
		end
	else
		add(BALL, Vector3.new(14, 14, 14), CFrame.new(0, 5, 0), def.body)
		add(BALL, Vector3.new(9, 9, 9), CFrame.new(0, 13, -1), def.body)
		for _, x in { -2.2, 2.2 } do
			add(BALL, Vector3.new(2.4, 2.4, 2.4), CFrame.new(x, 14, -5), def.accent, true)
		end
		add(BLOCK, Vector3.new(5, 0.8, 1), CFrame.new(0, 11.4, -5.2), dark)
		for i = 1, 7 do
			local turn = CFrame.Angles(0, i / 7 * math.pi * 2, 0)
			local petal = turn * CFrame.new(4.6, 17, 0) * CFrame.Angles(0, 0, math.rad(35))
			add(BLOCK, Vector3.new(6, 1, 3.4), petal, def.accent, true)
			add(BALL, Vector3.new(4, 4, 4), turn * CFrame.new(7.5, 7, 0), dark)
		end
	end
	_dressMesh(model, parts, def.id, base)
	model.Parent = _folder
	return model, parts
end

local function _setAttributes(arena: Arena): ()
	local model = arena.model
	if not model then
		return
	end
	model:SetAttribute("BossName", arena.def.name)
	model:SetAttribute("Hp", math.max(0, math.floor(arena.hp)))
	model:SetAttribute("MaxHp", math.floor(arena.maxHp))
	model:SetAttribute("Phase", arena.phase)
	model:SetAttribute("PhaseName", arena.def.phases[arena.phase].name)
	model:SetAttribute("Level", arena.level)
	model:SetAttribute("Arena", arena.center)
end

local function _revealPhaseParts(arena: Arena): ()
	for _, p in arena.parts do
		local fromPhase = p:GetAttribute("FromPhase")
		if type(fromPhase) == "number" and arena.phase >= fromPhase then
			local model = arena.model
			if model and p:GetAttribute("Grounded") then
				-- Kopie neben dem Boss: die Client-Animation bewegt nur das Modell, die Pfuetze bleibt liegen
				local flat = p:Clone()
				flat.Transparency = 0
				flat.Parent = model.Parent
				model.Destroying:Once(function()
					flat:Destroy()
				end)
				p:SetAttribute("FromPhase", nil)
			else
				p.Transparency = 0
			end
		end
	end
end

local function _clear(arena: Arena): ()
	for _, p in arena.parts do
		_byPart[p] = nil
	end
	arena.parts = {}
	if arena.model then
		arena.model:Destroy()
		arena.model = nil
	end
	arena.pending = nil
	arena.helpers = {}
	EnemyService.clearMinions(arena.def.id)
end

local function _awaken(arena: Arena, players: number): ()
	local def = arena.def
	-- er schaut zu dem, der ihn geweckt hat
	local first = _inside(arena, 0)[1]
	local root = first and _rootOf(first)
	local look = if root
		then Vector3.new(root.Position.X, arena.center.Y, root.Position.Z)
		else arena.center + Vector3.zAxis
	local base = if (look - arena.center).Magnitude > 1
		then CFrame.lookAt(arena.center, look)
		else CFrame.new(arena.center)
	local model, parts = _figure(def, base * CFrame.new(0, -18, 0))
	arena.model = model
	arena.parts = parts
	for _, p in parts do
		_byPart[p] = arena
		local goal = p.CFrame + Vector3.new(0, 18, 0)
		TweenService:Create(p, TweenInfo.new(RISE_SECONDS, Enum.EasingStyle.Back), {
			CFrame = goal,
		}):Play()
	end
	local scale = (1 + 0.25 * (arena.level - 1)) * (1 + 0.6 * math.max(0, players - 1))
	arena.maxHp = def.hp * scale
	arena.hp = arena.maxHp
	arena.phase = 1
	arena.attackIndex = 0
	arena.helpers = {}
	arena.state = "rise"
	arena.stateUntil = os.clock() + RISE_SECONDS
	_setAttributes(arena)
	_announce(
		arena,
		string.format("BOSS: %s erwacht! (Stufe %d)", def.name, arena.level),
		def.accent
	)
end

-- ---------------------------------------------------------------------------
-- Angriffe
-- ---------------------------------------------------------------------------

local function _mark(shape: string, size: Vector3, cf: CFrame, seconds: number): ()
	local p = Instance.new("Part")
	p.Name = "Warning"
	if shape == "disc" then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Size = size
	p.CFrame = cf
	p.Color = RED
	p.Material = Enum.Material.Neon
	p.Transparency = 0.5
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p:SetAttribute("KeepColor", true)
	p.Parent = Workspace
	Debris:AddItem(p, seconds + 0.2)
end

local function _circle(at: Vector3, radius: number, seconds: number): ()
	_mark(
		"disc",
		Vector3.new(0.3, radius * 2, radius * 2),
		CFrame.new(at.X, TOP + 0.3, at.Z) * CFrame.Angles(0, 0, math.pi / 2),
		seconds
	)
end

-- echter Wurf: ein Geschoss fliegt vom Boss in einem Bogen genau zum Warnkreis und schlaegt dort ein.
-- Physik statt Tween: ungebundenes Teil mit berechneter Startgeschwindigkeit, laeuft fluessig bei jedem Spieler.
local function _impactBurst(at: Vector3, radius: number, color: Color3): ()
	local ring = Instance.new("Part")
	ring.Name = "ImpactRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.6, 2, 2)
	ring.CFrame = CFrame.new(at.X, TOP + 0.5, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Color = color
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.2
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring:SetAttribute("KeepColor", true)
	ring.Parent = Workspace
	TweenService
		:Create(ring, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.6, radius * 2, radius * 2),
			Transparency = 1,
		})
		:Play()
	Debris:AddItem(ring, 0.5)

	local anchor = Instance.new("Part")
	anchor.Name = "ImpactSparks"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = Vector3.new(at.X, TOP + 1, at.Z)
	anchor.Parent = Workspace
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(color)
	sparks.Size = NumberSequence.new(2, 0)
	sparks.Lifetime = NumberRange.new(0.4, 0.8)
	sparks.Speed = NumberRange.new(18, 34)
	sparks.SpreadAngle = Vector2.new(80, 80)
	sparks.Acceleration = Vector3.new(0, -50, 0)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Rate = 0
	sparks.Parent = anchor
	sparks:Emit(24)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(Color3.fromRGB(160, 150, 140))
	dust.Size = NumberSequence.new(3, 9)
	dust.Transparency = NumberSequence.new(0.3, 1)
	dust.Lifetime = NumberRange.new(0.7, 1.2)
	dust.Speed = NumberRange.new(6, 14)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.LightInfluence = 0
	dust.Rate = 0
	dust.Parent = anchor
	dust:Emit(10)
	Debris:AddItem(anchor, 1.5)
end

local function _projectile(
	from: Vector3,
	to: Vector3,
	seconds: number,
	color: Color3,
	radius: number
): ()
	local orb = Instance.new("Part")
	orb.Name = "BossProjectile"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * math.clamp(radius * 0.6, 2.5, 6)
	orb.Color = color
	orb.Material = Enum.Material.Neon
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	orb.Massless = true
	orb:SetAttribute("KeepColor", true)
	orb.CFrame = CFrame.new(from)
	orb.Parent = Workspace
	local gravity = Workspace.Gravity
	local velocity = (to - from - Vector3.new(0, -gravity, 0) * 0.5 * seconds * seconds) / seconds
	orb.AssemblyLinearVelocity = velocity

	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, orb.Size.Y * 0.4, 0)
	a0.Parent = orb
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -orb.Size.Y * 0.4, 0)
	a1.Parent = orb
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(color, Color3.fromRGB(255, 220, 120))
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.Lifetime = 0.5
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Parent = orb
	local glow = Instance.new("PointLight")
	glow.Color = color
	glow.Range = 14
	glow.Brightness = 2
	glow.Parent = orb

	task.delay(seconds, function()
		if orb.Parent then
			orb:Destroy()
		end
		_impactBurst(to, radius, color)
	end)
end

local function _hurt(player: Player, amount: number): ()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local now = os.clock()
	if now < ((player:GetAttribute("EnemyHurtUntil") :: number?) or 0) then
		return
	end
	player:SetAttribute("EnemyHurtUntil", now + GRACE)
	local guard = 1 - PlayerDataService.gearBonus(player, "guard")
	humanoid:TakeDamage(math.min(amount, BossConfig.MAX_DAMAGE) * guard)
end

local function _randomPlayer(arena: Arena): BasePart?
	local list = _inside(arena, 0)
	if #list == 0 then
		return nil
	end
	return _rootOf(list[_rng:NextInteger(1, #list)])
end

-- legt das Warnzeichen hin und gibt zurueck, was nach der Warnzeit passiert
local function _prepare(arena: Arena, attack: BossConfig.Attack): (() -> ())?
	local target = _randomPlayer(arena)
	if not target then
		return nil
	end
	local model = arena.model
	if model then
		model:SetAttribute(
			"Callout",
			if attack.kind == "wave"
				then "SPRING!"
				elseif attack.kind == "summon" then "HELFER!"
				else "WEG DA!"
		)
		model:SetAttribute("CalloutAt", Workspace:GetServerTimeNow())
		model:SetAttribute("CalloutFor", attack.windup)
	end
	local center = arena.center
	if attack.kind == "slam" or attack.kind == "rain" then
		local spots: { Vector3 } = { target.Position }
		for _ = 2, attack.count do
			local angle = _rng:NextNumber(0, math.pi * 2)
			local reach = _rng:NextNumber(6, RADIUS - 4)
			table.insert(spots, center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * reach)
		end
		local model0 = arena.model
		local origin = if model0
			then model0:GetPivot().Position + Vector3.new(0, model0:GetExtentsSize().Y * 0.6, 0)
			else center + Vector3.new(0, 20, 0)
		for _, spot in spots do
			_circle(spot, attack.radius, attack.windup)
			-- das Geschoss landet genau am Ende der Warnzeit
			_projectile(
				origin,
				Vector3.new(spot.X, TOP + 0.5, spot.Z),
				math.max(0.4, attack.windup),
				arena.def.accent,
				attack.radius
			)
		end
		return function()
			for _, player in _inside(arena, 4) do
				local root = _rootOf(player)
				for _, spot in spots do
					if root and (_flat(root.Position) - _flat(spot)).Magnitude <= attack.radius then
						_hurt(player, attack.damage)
					end
				end
			end
		end
	elseif attack.kind == "line" then
		local dir = _flat(target.Position - center)
		if dir.Magnitude < 1 then
			dir = Vector3.zAxis
		end
		dir = dir.Unit
		local from = Vector3.new(center.X, TOP + 0.3, center.Z)
		local length = RADIUS + 2
		_mark(
			"bar",
			Vector3.new(attack.radius, 0.3, length),
			CFrame.lookAt(from + dir * (length / 2), from + dir * length),
			attack.windup
		)
		return function()
			for _, player in _inside(arena, 4) do
				local root = _rootOf(player)
				if root then
					local offset = _flat(root.Position - center)
					local along = offset:Dot(dir)
					local side = (offset - dir * along).Magnitude
					if along > 0 and side <= attack.radius / 2 + 1 then
						_hurt(player, attack.damage)
					end
				end
			end
		end
	elseif attack.kind == "wave" then
		_circle(center, attack.radius, attack.windup)
		return function()
			local ring = Instance.new("Part")
			ring.Name = "Wave"
			ring.Shape = Enum.PartType.Cylinder
			ring.Size = Vector3.new(1.6, 4, 4)
			ring.CFrame = CFrame.new(center.X, TOP + 0.9, center.Z)
				* CFrame.Angles(0, 0, math.pi / 2)
			ring.Color = arena.def.accent
			ring.Material = Enum.Material.Neon
			ring.Transparency = 0.35
			ring.Anchored = true
			ring.CanCollide = false
			ring.CanQuery = false
			ring.CanTouch = false
			ring:SetAttribute("KeepColor", true)
			ring.Parent = Workspace
			TweenService:Create(ring, TweenInfo.new(0.35), {
				Size = Vector3.new(1.6, attack.radius * 2, attack.radius * 2),
				Transparency = 0.9,
			}):Play()
			Debris:AddItem(ring, 0.4)
			-- wer in der Luft ist, bleibt heil
			for _, player in _inside(arena, 0) do
				local root = _rootOf(player)
				local character = player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if
					root
					and humanoid
					and humanoid.FloorMaterial ~= Enum.Material.Air
					and root.Position.Y - TOP < 5
				then
					_hurt(player, attack.damage)
				end
			end
		end
	elseif attack.kind == "summon" then
		return function()
			local enemyId = attack.enemyId
			if not enemyId then
				return
			end
			for i = 1, attack.count do
				local angle = i / attack.count * math.pi * 2
				local spot = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 16
				EnemyService.spawnMinion(enemyId, spot, center, arena.def.id)
			end
		end
	end
	return nil
end

-- ---------------------------------------------------------------------------
-- Schaden am Boss und Sieg
-- ---------------------------------------------------------------------------

local function _loot(arena: Arena): ()
	local def = arena.def
	for i = 1, def.lootCount do
		local angle = i / def.lootCount * math.pi * 2
		local part = Instance.new("Part")
		part.Name = "BossLoot"
		part.Size = Vector3.new(2.8, 2.4, 2.8)
		part.Color = def.accent
		part.Material = Enum.Material.Neon
		part:SetAttribute("KeepColor", true)
		part.CFrame = CFrame.new(
			arena.center + Vector3.new(math.cos(angle) * 9, 2, math.sin(angle) * 9)
		) * CFrame.Angles(0.5, angle, 0.3)
		local light = Instance.new("PointLight")
		light.Color = def.accent
		light.Range = 12
		light.Parent = part
		CarryService.registerDrop(part, {
			id = HttpService:GenerateGUID(false),
			name = def.lootName,
			value = def.lootValue,
			weight = 6,
			isCore = false,
			passiveCashPerSec = 0,
			mutationId = "Normal",
			mutationColor = def.accent,
		}, 1)
	end
end

local function _defeat(arena: Arena): ()
	local def = arena.def
	local index = table.find(BossConfig.LIST, def) or 1
	local flag = bit32.lshift(1, index - 1)
	local feed = Remotes.get("ActionFeed")
	local reward = math.floor(def.reward * (1 + 0.2 * (arena.level - 1)))
	for userId in arena.helpers do
		local player = Players:GetPlayerByUserId(userId)
		local session = player and PlayerDataService.get(player)
		if player and session then
			local value = session.profile.questProgress[KILL_FLAG_KEY]
			local mask = if type(value) == "number" then value else 0
			local boost = workspace:GetAttribute("EventBounty")
			local own = math.floor(
				reward
					* (1 + PlayerDataService.gearBonus(player, "bounty"))
					* (if type(boost) == "number" then boost else 1)
			)
			PlayerDataService.count(player, "bosswin_" .. def.id)
			local total = own
			local shards = 3
			if not bit32.btest(mask, flag) then
				session.profile.questProgress[KILL_FLAG_KEY] = bit32.bor(mask, flag)
				total += def.firstBonus
				shards += 2
				feed:FireClient(player, {
					text = string.format(
						"Erster Sieg ueber %s! Bonus +$%d",
						def.name,
						def.firstBonus
					),
					color = def.accent,
				})
			end
			PlayerDataService.addCash(player, total)
			PlayerDataService.addMaterial(player, "boss", shards)
			PlayerDataService.addMaterial(player, "gear", 8)
			local material = if def.zone == "AcidSwamp"
					or def.zone == "IceFactory"
					or def.zone == "AbyssWreck"
				then "moor"
				else "sand"
			PlayerDataService.addMaterial(player, material, 4)
			player:SetAttribute(
				"BossKills",
				((player:GetAttribute("BossKills") :: number?) or 0) + 1
			)
			feed:FireClient(player, {
				text = string.format("%s besiegt! +$%d", def.name, own),
				color = def.accent,
			})
			PlayerDataService.sync(player)
		end
	end
	_loot(arena)
	_clear(arena)
	arena.level = math.min(MAX_LEVEL, arena.level + 1)
	arena.state = "idle"
	arena.readyAt = os.clock() + def.respawn
end

function BossService.damage(
	player: Player,
	part: BasePart,
	damage: number
): (boolean, boolean, number)
	local arena = _byPart[part]
	if not arena or arena.hp <= 0 then
		return false, false, 1
	end
	if arena.state ~= "fight" or not table.find(_inside(arena, 6), player) then
		return false, false, math.clamp(arena.hp / arena.maxHp, 0, 1)
	end
	arena.helpers[player.UserId] = true
	arena.hp -= damage
	if arena.hp <= 0 then
		arena.hp = 0
		_setAttributes(arena)
		_defeat(arena)
		return true, false, 0
	end
	local ratio = arena.hp / arena.maxHp
	local nextPhase = arena.def.phases[arena.phase + 1]
	if nextPhase and ratio <= nextPhase.threshold then
		arena.phase += 1
		arena.attackIndex = 0
		arena.pending = nil
		_revealPhaseParts(arena)
		-- kurze Verschnaufpause mit Ansage
		arena.state = "roar"
		arena.stateUntil = os.clock() + 1.5
		_announce(arena, string.format("%s: %s!", arena.def.name, nextPhase.name), arena.def.accent)
	end
	_setAttributes(arena)
	return true, false, ratio
end

-- ---------------------------------------------------------------------------
-- Takt
-- ---------------------------------------------------------------------------

local function _signText(arena: Arena, text: string): ()
	if arena.sign and arena.sign.Text ~= text then
		arena.sign.Text = text
	end
end

local function _stepArena(arena: Arena, now: number): ()
	if arena.state == "idle" then
		local left = math.ceil(arena.readyAt - now)
		if left > 0 then
			_signText(arena, string.format("%s kommt in %d s", arena.def.name, left))
			return
		end
		_signText(arena, "BOSS: " .. arena.def.name)
		-- erst wenn jemand wirklich mitten in der Arena steht
		local players = _inside(arena, -5)
		if #players > 0 then
			arena.emptySince = 0
			_awaken(arena, #players)
		end
		return
	end
	if #_inside(arena, 8) == 0 then
		if arena.emptySince == 0 then
			arena.emptySince = now
		elseif now - arena.emptySince > 8 then
			_clear(arena)
			arena.state = "idle"
			arena.readyAt = now + 5
		end
		return
	end
	arena.emptySince = 0
	if arena.state == "rise" or arena.state == "roar" then
		if now >= arena.stateUntil then
			arena.state = "fight"
			arena.nextAttackAt = now + 1
		end
		return
	end
	if arena.pending then
		if now >= arena.stateUntil then
			local hit = arena.pending
			arena.pending = nil
			hit()
		end
		return
	end
	if now >= arena.nextAttackAt then
		local phase = arena.def.phases[arena.phase]
		arena.attackIndex = arena.attackIndex % #phase.attacks + 1
		local attack = phase.attacks[arena.attackIndex]
		arena.pending = _prepare(arena, attack)
		arena.stateUntil = now + attack.windup
		arena.nextAttackAt = now + attack.windup + phase.cooldown
	end
end

-- ---------------------------------------------------------------------------
-- Bauen
-- ---------------------------------------------------------------------------

local function _buildArena(def: Def, center: Vector3): Arena
	local folder = Instance.new("Folder")
	folder.Name = "Arena_" .. def.id
	folder.Parent = _props
	local floor = def.body:Lerp(Color3.fromRGB(70, 70, 90), 0.6)
	Scenery.disc(folder, "ArenaRock", RADIUS + 6, 6, Vector3.new(center.X, 0, center.Z), TOP, floor)
	Scenery.disc(
		folder,
		"ArenaRockLow",
		RADIUS * 0.6,
		14,
		Vector3.new(center.X, 0, center.Z),
		TOP - 6,
		Scenery.ROCK_DARK
	)
	-- unsichtbarer Rand, damit niemand ins Meer faellt
	for i = 1, 24 do
		local angle = i / 24 * math.pi * 2
		local pos = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (RADIUS + 5)
		local wall = Kit.part(
			folder,
			"Wall",
			Vector3.new(2 * math.pi * (RADIUS + 5) / 24 + 1, 30, 1),
			CFrame.lookAt(pos, center) * CFrame.new(0, 15, 0),
			def.accent
		)
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
		wall:SetAttribute("GewollteWand", true)
	end
	Scenery.disc(
		folder,
		"ArenaFloor",
		RADIUS,
		0.3,
		Vector3.new(center.X, 0, center.Z),
		TOP + 0.2,
		floor
	).CanCollide =
		false
	for i = 1, 20 do
		local angle = i / 20 * math.pi * 2
		local pos = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * RADIUS
		local post = Scenery.deco(
			folder,
			"ArenaPost",
			Vector3.new(1.2, 3.4, 1.2),
			CFrame.new(pos + Vector3.new(0, 1.7, 0)),
			def.accent
		)
		post.Material = Enum.Material.Neon
	end
	local holder = Kit.part(
		folder,
		"BossSign",
		Vector3.new(1, 1, 1),
		CFrame.new(center + Vector3.new(0, 24, 0)),
		def.accent
	)
	holder.Transparency = 1
	holder.CanCollide = false
	holder.CanQuery = false
	Kit.sign(holder, "BOSS: " .. def.name, def.accent, 0, 55, nil)
	local billboard = holder:FindFirstChildOfClass("BillboardGui") :: BillboardGui
	-- das Arenaschild soll man von der Insel aus sehen
	billboard.MaxDistance = 170
	local arena: Arena = {
		def = def,
		center = center,
		model = nil,
		parts = {},
		sign = billboard:FindFirstChildOfClass("TextLabel"),
		hp = def.hp,
		maxHp = def.hp,
		phase = 1,
		level = 1,
		state = "idle",
		stateUntil = 0,
		nextAttackAt = 0,
		attackIndex = 0,
		pending = nil,
		helpers = {},
		emptySince = 0,
		readyAt = 0,
	}
	table.insert(_arenas, arena)
	return arena
end

local function _pad(at: Vector3, text: string, color: Color3, to: Vector3, lookAt: Vector3): ()
	local parent = _props :: Folder
	Scenery.disc(parent, "BossPad", 6, 0.4, at, at.Y + 0.4, color).CanCollide = false
	local pad = Kit.part(
		parent,
		"BossPadTouch",
		Vector3.new(9, 5, 9),
		CFrame.new(at + Vector3.new(0, 2.8, 0)),
		color
	)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	Kit.sign(pad, text, color, 11, 55, nil)
	pad.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not player or not character or not humanoid or humanoid.Health <= 0 then
			return
		end
		local now = os.clock()
		if now - (_lastTouch[player] or 0) < 2 then
			return
		end
		_lastTouch[player] = now
		local model = character :: Model
		model:PivotTo(CFrame.lookAt(to, Vector3.new(lookAt.X, to.Y, lookAt.Z)))
	end)
end

-- Ankunft in der Arena (auch fuer die Dev-Konsole)
function BossService.arrival(bossId: string): Vector3?
	for _, arena in _arenas do
		if arena.def.id == bossId then
			return arena.center + Vector3.new(0, 3.5, RADIUS - 9)
		end
	end
	return nil
end

-- Dev-Konsole: in die naechste Phase zwingen oder besiegen
function BossService.devHit(player: Player, fraction: number): (boolean, string)
	for _, arena in _arenas do
		if arena.model and table.find(_inside(arena, 6), player) then
			if arena.state == "rise" then
				return false, "Boss steigt noch auf"
			end
			arena.state = "fight"
			BossService.damage(player, arena.parts[1], arena.maxHp * fraction)
			return true, arena.def.name
		end
	end
	return false, "Kein wacher Boss in deiner Arena"
end

-- Rauchtest: Daten und Arenen da
function BossService.selfTest(): (boolean, string)
	if #_arenas ~= #BossConfig.LIST then
		return false, "Arenen fehlen"
	end
	for _, arena in _arenas do
		if #arena.def.phases ~= 3 then
			return false, arena.def.id .. " hat keine 3 Phasen"
		end
		local model, parts = _figure(arena.def, CFrame.new(0, -200, -900))
		local n = #parts
		model:Destroy()
		if n < 5 then
			return false, arena.def.id .. " ohne Figur"
		end
	end
	return true, string.format("%d Bosse mit Arena und 3 Phasen", #_arenas)
end

function BossService.init(): ()
	if _initialized or not FeatureFlags.NEW_ISLAND then
		return
	end
	_initialized = true
	local folder = Instance.new("Folder")
	folder.Name = "ZoneBosses"
	folder.Parent = Workspace
	_folder = folder
	local props = Instance.new("Folder")
	props.Name = "BossArenas"
	props.Parent = Workspace
	_props = props

	-- jede Arena ist eine eigene Plattform hinter ihrer Insel, erreichbar ueber zwei Plaetze
	for _, def in BossConfig.LIST do
		local islandCenter: Vector3
		local out: Vector3
		local home: Vector3
		local backText: string
		if def.center and def.home then
			-- Welt-Boss: eigene Plattform, Zugang von einem festen Platz
			local at = Vector3.new(def.center.X, TOP, def.center.Z)
			local from = Vector3.new(def.home.X, TOP, def.home.Z)
			_buildArena(def, at)
			_pad(from, "WELT-BOSS", def.accent, BossService.arrival(def.id) :: Vector3, at)
			local toward = _flat(at - from).Unit
			_pad(
				at + Vector3.new(0, 0, RADIUS + 1),
				"ZURUECK",
				def.accent,
				from - toward * 10 + Vector3.new(0, 4, 0),
				at
			)
			continue
		end
		if def.zone == "Harbor" then
			islandCenter = HafenKit.CENTER
			out = Vector3.new(0, 0, -1)
			home = HafenKit.CENTER + Vector3.new(-30, 0, -40)
			backText = "ZURUECK ZUM HAFEN"
		else
			local zone = WorldConfig.get(def.zone :: WorldConfig.ZoneId)
			local layout = ZoneIsland.layout(def.zone :: WorldConfig.ZoneId)
			islandCenter = zone.center :: Vector3
			out = layout.out
			home = islandCenter + out * 78
			backText = "ZURUECK ZUR INSEL"
		end
		local distance = if def.zone == "Harbor" then 290 else ZoneIsland.RADIUS + RADIUS + 16
		local center = islandCenter + out * distance
		center = Vector3.new(center.X, TOP, center.Z)
		_buildArena(def, center)
		home = Vector3.new(home.X, TOP, home.Z)
		_pad(home, "ZUM BOSS", def.accent, BossService.arrival(def.id) :: Vector3, center)
		-- Rueckweg am Arenarand, die Ankunft liegt daneben
		_pad(
			center + Vector3.new(0, 0, RADIUS + 1),
			backText,
			def.accent,
			home - out * 10 + Vector3.new(0, 4, 0),
			islandCenter
		)
	end

	RunService.Heartbeat:Connect(function(dt: number)
		_accumulator += dt
		if _accumulator < STEP then
			return
		end
		_accumulator = 0
		local now = os.clock()
		for _, arena in _arenas do
			_stepArena(arena, now)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		_lastTouch[player] = nil
		for _, arena in _arenas do
			arena.helpers[player.UserId] = nil
		end
	end)
end

return BossService
