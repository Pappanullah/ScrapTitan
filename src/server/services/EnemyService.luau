--!strict
-- Weltausbau W2: Gegner der Zonen. Daten in EnemyConfig, Verhalten hier.
-- Jede Art hat ein rotes Warnzeichen am Boden vor dem Treffer, nie mehr als EnemyConfig.MAX_DAMAGE Schaden
-- und nach einem Treffer eine kurze Schonzeit. Weit entfernte Gegner schlafen (kein Rechnen).
-- Schaden an Gegnern kommt ueber SalvageService (Attribut IsZoneEnemy) -> EnemyService.damage.

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local EnemyConfig = require(Shared:WaitForChild("config"):WaitForChild("EnemyConfig"))
local WorldConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local EnemyAnimRig = require(Shared:WaitForChild("utils"):WaitForChild("EnemyAnimRig"))

local world = script.Parent.Parent:WaitForChild("world")
local ZoneIsland = require(world:WaitForChild("areas"):WaitForChild("ZoneIsland"))
local Scenery = require(world:WaitForChild("SceneryKit"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local AttackFx = require(script.Parent:WaitForChild("AttackFx"))

local EnemyService = {}

type Def = EnemyConfig.EnemyDef

type Enemy = {
	def: Def,
	model: Model,
	root: BasePart,
	parts: { BasePart },
	home: Vector3,
	center: Vector3,
	pos: Vector3,
	yaw: number,
	hp: number,
	maxHp: number,
	state: string,
	stateUntil: number,
	nextAttackAt: number,
	target: Player?,
	targetSince: number,
	helpers: { [number]: boolean },
	fill: Frame,
	flashUntil: number,
	dead: boolean,
	test: boolean,
	respawns: boolean,
	mark: Vector3?,
	dir: Vector3?,
	ring: BasePart?,
	leapFrom: Vector3?,
	leapStart: number,
	stolen: CarriedItemLike?,
	fleeUntil: number,
	idleSince: number,
	nextHealAt: number,
	owner: string?,
	moveCount: number,
	hitRadius: number,
	dmgMult: number,
	marks: { Vector3 }?,
	fx: string?,
	combo: number?,
	castKind: string?,
	nextWaveAt: number?,
	nextRallyAt: number?,
	animState: string?,
}

type CarriedItemLike = {
	id: string,
	name: string,
	value: number,
	weight: number,
	isCore: boolean,
	passiveCashPerSec: number,
	mutationId: string?,
	mutationColor: Color3?,
	fused: boolean?,
}

local ROOT_LIFT = 2.2
local GROUND_Y = 0.75
local STEP = 1 / 20
local SLEEP_DISTANCE = 130
local HURT_GRACE = 1.0
local RING_COLOR = Color3.fromRGB(255, 70, 60)
local MAX_DAMAGE = EnemyConfig.MAX_DAMAGE

local _enemies: { Enemy } = {}
local _byPart: { [BasePart]: Enemy } = {}
local _folder: Folder? = nil
local _accumulator = 0
local _initialized = false
local _rng = Random.new()

local function _folderOf(): Folder
	if _folder and _folder.Parent then
		return _folder
	end
	local folder = Instance.new("Folder")
	folder.Name = "ZoneEnemies"
	folder.Parent = Workspace
	_folder = folder
	return folder
end

local function _flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- ---------------------------------------------------------------------------
-- Bauen
-- ---------------------------------------------------------------------------

local function _colorFor(def: Def, key: string): Color3
	if key == "body" then
		return def.body
	elseif key == "accent" then
		return def.accent
	elseif key == "glow" then
		return def.accent
	end
	return def.body:Lerp(Color3.new(0, 0, 0), 0.55)
end

-- Bilderbuch: fertiges Blender-Modell (ReplicatedStorage.Assets.BB_<Id>). Fehlt es, bleibt die alte Klotz-Form.
-- Teilnamen im Modell: <Modell>__<Gruppe>__<FARBE-HEX>; die Farbe kommt aus dem Namen.
local MESH_GLOW: { [string]: boolean } = {
	FFF0A0 = true,
	["3CC8FF"] = true,
	FFB3B8 = true,
	F7F0C0 = true,
	["9CFF3C"] = true,
	FF4FD8 = true,
	FF7A1A = true,
	["7FE8FF"] = true,
	FF3B4E = true,
	B26BFF = true,
	["5CFFB0"] = true,
}

local function _meshTemplate(def: Def): Instance?
	if not FeatureFlags.ENEMY_MODELS then
		return nil
	end
	local folder = ReplicatedStorage:FindFirstChild("Assets")
	if not folder then
		return nil
	end
	return folder:FindFirstChild("BB_" .. def.id)
end

local function _buildMeshParts(
	def: Def,
	template: Instance,
	model: Model,
	root: BasePart
): ({ BasePart }, number)
	local clone = template:Clone()
	local base = root.CFrame * CFrame.new(0, -ROOT_LIFT, 0)
	local parts: { BasePart } = {}
	local top = 0
	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") then
			local hex = string.match(d.Name, "__(%x%x%x%x%x%x)%.?%d*$")
			if hex then
				d.Color = Color3.fromHex(hex)
			end
			-- Neon: Hex aus MESH_GLOW oder Attribut Glow (Teile mit Vertexfarben behalten ihre Farben)
			d.Material = if (hex and MESH_GLOW[string.upper(hex)])
					or d:GetAttribute("Glow") == true
				then Enum.Material.Neon
				else Enum.Material.SmoothPlastic
			d.Anchored = false
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = true
			d.Massless = true
			d.CastShadow = false
			d:SetAttribute("KeepColor", true)
			if d:IsA("MeshPart") and d.TextureID ~= "" then
				d:SetAttribute("KeepTexture", true)
				if not hex then
					d.Color = Color3.new(1, 1, 1)
				end
			end
			d:SetAttribute("IsZoneEnemy", true)
			d:SetAttribute("EnemyId", def.id)
			local height = d.Position.Y + d.Size.Y / 2
			d.CFrame = base * d.CFrame
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = d
			weld.Parent = d
			d.Parent = model
			table.insert(parts, d)
			top = math.max(top, height - ROOT_LIFT)
		end
	end
	clone:Destroy()
	-- Animationen (Schalter): Schweissnaehte werden zu einer Motor6D-Kette, der Client spielt die Clips ab
	if FeatureFlags.ENEMY_ANIMATIONS then
		local data = EnemyAnimRig.load(def.id)
		if data and EnemyAnimRig.attach(root, parts, data) > 0 then
			model:SetAttribute("AnimId", def.id)
			CollectionService:AddTag(model, "EnemyAnim")
		end
	end
	return parts, top
end

local function _build(def: Def, position: Vector3): (Model, BasePart, { BasePart }, Frame)
	local model = Instance.new("Model")
	model.Name = "Enemy_" .. def.id
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.new(position)
	root.Parent = model
	model.PrimaryPart = root

	local parts: { BasePart } = {}
	local top = 0
	local template = _meshTemplate(def)
	if template then
		parts, top = _buildMeshParts(def, template, model, root)
	end
	for _, spec in (if template then {} else def.parts) do
		local p = Instance.new("Part")
		p.Name = "Part"
		p.Size = spec.size
		p.Color = _colorFor(def, spec.color)
		p.Material = if spec.color == "glow"
			then Enum.Material.Neon
			else Enum.Material.SmoothPlastic
		if spec.kind == "ball" then
			p.Shape = Enum.PartType.Ball
		elseif spec.kind == "cyl" then
			p.Shape = Enum.PartType.Cylinder
		end
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = true
		p.Massless = true
		p.Anchored = false
		p.CastShadow = false
		p:SetAttribute("KeepColor", true)
		p:SetAttribute("IsZoneEnemy", true)
		p:SetAttribute("EnemyId", def.id)
		p.CFrame = root.CFrame * CFrame.new(spec.offset)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = p
		weld.Parent = p
		p.Parent = model
		table.insert(parts, p)
		top = math.max(top, spec.offset.Y + spec.size.Y / 2)
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "EnemyBar"
	gui.Size = UDim2.fromOffset(96, 24)
	gui.StudsOffsetWorldSpace = Vector3.new(0, top + 2, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 70
	gui.AlwaysOnTop = false
	gui.Adornee = root
	gui.Parent = root
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 0.42)
	back.Position = UDim2.fromScale(0, 0.58)
	back.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	back.BorderSizePixel = 0
	back.Parent = gui
	Instance.new("UICorner", back).CornerRadius = UDim.new(0.5, 0)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = def.accent
	fill.BorderSizePixel = 0
	fill.Parent = back
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0.5, 0)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 0.55)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.Text = def.name
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(20, 24, 36)
	label.Parent = gui

	model.Parent = _folderOf()
	return model, root, parts, fill
end

local function _ring(at: Vector3, radius: number, seconds: number): BasePart
	local ring = Instance.new("Part")
	ring.Name = "Warning"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.25, radius * 2, radius * 2)
	ring.CFrame = CFrame.new(at.X, GROUND_Y + 0.25, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Color = RING_COLOR
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.45
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring:SetAttribute("KeepColor", true)
	ring.Parent = Workspace
	Debris:AddItem(ring, seconds + 0.6)
	return ring
end

local function _line(
	from: Vector3,
	dir: Vector3,
	length: number,
	width: number,
	seconds: number
): BasePart
	local bar = Instance.new("Part")
	bar.Name = "Warning"
	bar.Size = Vector3.new(width, 0.25, length)
	bar.CFrame = CFrame.lookAt(
		from + dir * (length / 2) + Vector3.new(0, GROUND_Y + 0.25 - from.Y, 0),
		from + dir * length + Vector3.new(0, GROUND_Y + 0.25 - from.Y, 0)
	)
	bar.Color = RING_COLOR
	bar.Material = Enum.Material.Neon
	bar.Transparency = 0.45
	bar.Anchored = true
	bar.CanCollide = false
	bar.CanQuery = false
	bar.CanTouch = false
	bar.CastShadow = false
	bar:SetAttribute("KeepColor", true)
	bar.Parent = Workspace
	Debris:AddItem(bar, seconds + 0.6)
	return bar
end

local function _clearRing(e: Enemy): ()
	if e.ring then
		e.ring:Destroy()
		e.ring = nil
	end
end

-- ---------------------------------------------------------------------------
-- Spieler und Schaden
-- ---------------------------------------------------------------------------

type Near = { player: Player, root: BasePart, humanoid: Humanoid }

local function _livePlayers(): { Near }
	local list: { Near } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
			table.insert(list, { player = player, root = root, humanoid = humanoid })
		end
	end
	return list
end

local function _hurt(near: Near, amount: number, now: number): boolean
	local until_ = (near.player:GetAttribute("EnemyHurtUntil") :: number?) or 0
	if now < until_ then
		return false
	end
	near.player:SetAttribute("EnemyHurtUntil", now + HURT_GRACE)
	local guard = 1 - PlayerDataService.gearBonus(near.player, "guard")
	near.humanoid:TakeDamage(math.min(amount, MAX_DAMAGE) * guard)
	return true
end

local function _nearest(list: { Near }, from: Vector3, maxDistance: number): (Near?, number)
	local best: Near? = nil
	local bestDistance = maxDistance
	for _, near in list do
		local distance = (_flat(near.root.Position) - _flat(from)).Magnitude
		if distance < bestDistance then
			best, bestDistance = near, distance
		end
	end
	return best, bestDistance
end

-- ---------------------------------------------------------------------------
-- Beute und Tod
-- ---------------------------------------------------------------------------

local function _drop(position: Vector3, item: CarriedItemLike, color: Color3): ()
	local part = Instance.new("Part")
	part.Name = "EnemyLoot"
	part.Size = Vector3.new(2, 1.6, 2)
	part.Color = color
	part.Material = Enum.Material.Neon
	part:SetAttribute("KeepColor", true)
	part.CFrame = CFrame.new(position + Vector3.new(0, 1.4, 0))
		* CFrame.Angles(0.4, _rng:NextNumber(0, 6), 0.3)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 8
	light.Brightness = 1
	light.Parent = part
	CarryService.registerDrop(part, item, 0.6)
end

local function _remove(e: Enemy, delay: number?): ()
	e.dead = true
	_clearRing(e)
	for _, p in e.parts do
		_byPart[p] = nil
	end
	local index = table.find(_enemies, e)
	if index then
		table.remove(_enemies, index)
	end
	local model = e.model
	if delay and delay > 0 then
		-- Der Client zerlegt das Modell in Teile, bevor es verschwindet
		model:SetAttribute("Dying", true)
		task.delay(delay, function()
			model:Destroy()
		end)
	else
		model:Destroy()
	end
end

local _spawn: (def: Def, position: Vector3, center: Vector3, test: boolean) -> Enemy

local function _scheduleRespawn(e: Enemy): ()
	if not e.respawns then
		return
	end
	local def, home, center = e.def, e.home, e.center
	task.delay(def.respawn, function()
		if _initialized then
			_spawn(def, home, center, false)
		end
	end)
end

local function _die(e: Enemy): ()
	local def = e.def
	local at = e.pos
	for i = 1, def.lootCount do
		local angle = (i / math.max(1, def.lootCount)) * math.pi * 2
		_drop(at + Vector3.new(math.cos(angle) * 2.5, 0, math.sin(angle) * 2.5), {
			id = HttpService:GenerateGUID(false),
			name = def.lootName,
			value = def.lootValue,
			weight = 4,
			isCore = false,
			passiveCashPerSec = 0,
			mutationId = "Normal",
			mutationColor = def.accent,
		}, def.accent)
	end
	if e.stolen then
		_drop(at + Vector3.new(0, 0, 3), e.stolen, Color3.fromRGB(255, 205, 60))
		e.stolen = nil
	end
	local feed = Remotes.get("ActionFeed")
	for userId in e.helpers do
		local helper = Players:GetPlayerByUserId(userId)
		if helper then
			local boost = Workspace:GetAttribute("EventBounty")
			local reward = math.floor(
				def.reward
					* (1 + PlayerDataService.gearBonus(helper, "bounty"))
					* (if type(boost) == "number" then boost else 1)
			)
			PlayerDataService.addCash(helper, reward)
			if not e.owner then
				PlayerDataService.count(helper, "kill_" .. def.id)
				PlayerDataService.count(helper, "kills")
				-- Material fuer die Werkstatt
				PlayerDataService.addMaterial(helper, "gear", 1)
				local material = if def.zone == "AcidSwamp"
						or def.zone == "IceFactory"
						or def.zone == "AbyssWreck"
					then "moor"
					else "sand"
				PlayerDataService.addMaterial(helper, material, 1)
			end
			helper:SetAttribute(
				"EnemyKills",
				((helper:GetAttribute("EnemyKills") :: number?) or 0) + 1
			)
			feed:FireClient(helper, {
				text = string.format("%s besiegt! +$%d", def.name, reward),
				color = def.accent,
			})
			PlayerDataService.sync(helper)
		end
	end
	-- mit Animation bleibt das Modell kurz stehen, damit der Zusammenbruch (Clip death, Zusammenbruch in ca. 1,2 s) zu sehen ist
	_remove(e, if e.model:GetAttribute("AnimId") ~= nil then 1.6 else 0.4)
	_scheduleRespawn(e)
end

function EnemyService.damage(
	player: Player,
	part: BasePart,
	damage: number
): (boolean, boolean, number)
	local e = _byPart[part]
	if not e or e.dead then
		return false, false, 1
	end
	e.helpers[player.UserId] = true
	e.hp -= damage
	e.target = player
	e.targetSince = os.clock()
	if e.hp <= 0 then
		e.fill.Size = UDim2.fromScale(0, 1)
		_die(e)
		return true, false, 0
	end
	local ratio = math.clamp(e.hp / e.maxHp, 0, 1)
	e.fill.Size = UDim2.fromScale(ratio, 1)
	e.flashUntil = os.clock() + 0.12
	e.model:SetAttribute("HitSeq", ((e.model:GetAttribute("HitSeq") :: number?) or 0) + 1)
	for _, p in e.parts do
		p.Transparency = 0.35
	end
	task.delay(0.12, function()
		if not e.dead then
			for _, p in e.parts do
				p.Transparency = 0
			end
		end
	end)
	return true, false, ratio
end

-- ---------------------------------------------------------------------------
-- Bewegung
-- ---------------------------------------------------------------------------

local function _place(e: Enemy, pos: Vector3, lookAt: Vector3?): ()
	e.pos = pos
	local face = lookAt or (pos + Vector3.new(math.sin(e.yaw), 0, math.cos(e.yaw)))
	local flatFace = Vector3.new(face.X, pos.Y, face.Z)
	if (flatFace - pos).Magnitude > 0.05 then
		e.root.CFrame = CFrame.lookAt(pos, flatFace)
	else
		e.root.CFrame = CFrame.new(pos)
	end
end

-- Koerper-Auftakt: duckt sich, lehnt zurueck, zittert; Staerke waechst bis zum Schlag
local function _pose(e: Enemy, now: number): ()
	local total = math.max(0.1, e.def.windup)
	local progress = 1 - math.max(0, e.stateUntil - now) / total
	e.root.CFrame = e.root.CFrame * AttackFx.windupOffset(progress, now, e.def.behavior)
end

local function _impact(e: Enemy, at: Vector3, radius: number): ()
	AttackFx.burst(at, radius, e.def.accent, GROUND_Y)
end

local function _clampToIsland(e: Enemy, pos: Vector3): Vector3
	local offset = _flat(pos - e.center)
	local limit = ZoneIsland.RADIUS - 6
	if offset.Magnitude > limit then
		local clipped = offset.Unit * limit
		return Vector3.new(e.center.X + clipped.X, pos.Y, e.center.Z + clipped.Z)
	end
	return pos
end

local function _moveToward(e: Enemy, goal: Vector3, speed: number, dt: number): ()
	local delta = _flat(goal - e.pos)
	if delta.Magnitude < 0.2 then
		return
	end
	local step = math.min(delta.Magnitude, speed * dt)
	local pos = _clampToIsland(e, e.pos + delta.Unit * step)
	_place(e, pos, e.pos + delta.Unit * 4)
end

local function _groundPos(def: Def, p: Vector3): Vector3
	-- fertige Modelle haben ihren Boden bei root - ROOT_LIFT; 0.8 passt nur zur flachen Klotz-Form
	local lift = if def.behavior == "bloom" and not _meshTemplate(def) then 0.8 else ROOT_LIFT
	return Vector3.new(p.X, GROUND_Y + lift, p.Z)
end

-- ---------------------------------------------------------------------------
-- Verhalten
-- ---------------------------------------------------------------------------

-- Gegner mit drei Nahkampf-Angriffen (Hieb, Bodenschlag, Ausfallschritt)
local function _heavy(def: Def): boolean
	local b = def.behavior
	return b == "chaser" or b == "tank" or b == "lurker" or b == "thief" or b == "swarm"
end

-- Kleine Gegner schlagen einen kleineren Kreis; Warnkreis und Trefferflaeche nutzen denselben Wert
local function _slamRadius(def: Def): number
	if def.behavior == "swarm" or def.behavior == "thief" then
		return 6.5
	end
	return 8
end

-- Flaechenangriff (alle Spieler im Kreis werden getroffen): ein oder mehrere Kreise, Auftakt am Koerper,
-- danach Einschlag (Ring) oder Geschoss im Bogen. Warnkreis = Trefferflaeche.
local function _startArea(
	e: Enemy,
	centers: { Vector3 },
	radius: number,
	windup: number,
	mult: number,
	projectile: boolean,
	now: number
): ()
	e.mark = centers[1]
	e.marks = centers
	e.hitRadius = radius
	e.dmgMult = mult
	e.fx = if projectile then "proj" else "burst"
	e.state = "area"
	e.stateUntil = now + windup
	e.ring = _ring(centers[1], radius, windup)
	for i = 2, #centers do
		_ring(centers[i], radius, windup)
	end
	if projectile then
		local fire = windup * 0.5
		local color = e.def.accent
		task.delay(fire, function()
			if e.dead or e.state ~= "area" then
				return
			end
			for _, spot in centers do
				AttackFx.projectile(
					e.pos + Vector3.new(0, 2.6, 0),
					spot,
					windup - fire,
					color,
					radius,
					GROUND_Y
				)
			end
		end)
	end
end

local function _areaStep(e: Enemy, near: Near, now: number): ()
	_place(e, e.pos, near.root.Position)
	_pose(e, now)
	if now < e.stateUntil then
		return
	end
	_clearRing(e)
	local spots = e.marks or { e.mark or e.pos }
	if e.fx ~= "proj" then
		for _, spot in spots do
			_impact(e, spot, e.hitRadius)
		end
	end
	for _, other in _livePlayers() do
		for _, spot in spots do
			if (_flat(other.root.Position) - _flat(spot)).Magnitude <= e.hitRadius then
				_hurt(other, e.def.damage * e.dmgMult, now)
				break
			end
		end
	end
	e.marks = nil
	e.state = "recover"
	e.stateUntil = now + 1.0
end

local function _meleeStep(e: Enemy, near: Near, distance: number, now: number, dt: number): ()
	local def = e.def
	if e.state == "slam" then
		_place(e, e.pos, near.root.Position)
		_pose(e, now)
		if now >= e.stateUntil then
			_clearRing(e)
			_place(e, e.pos, near.root.Position)
			_impact(e, e.pos, _slamRadius(def))
			for _, other in _livePlayers() do
				if (_flat(other.root.Position) - _flat(e.pos)).Magnitude <= _slamRadius(def) then
					_hurt(other, def.damage * 1.2, now)
				end
			end
			e.state = "recover"
			e.stateUntil = now + 0.9
		end
		return
	end
	if e.state == "lungeup" then
		_place(e, e.pos, e.pos + (e.dir or Vector3.zAxis))
		_pose(e, now)
		if now >= e.stateUntil then
			_clearRing(e)
			e.state = "lunge"
			e.stateUntil = now + 0.45
		end
		return
	end
	if e.state == "lunge" then
		local dir = e.dir or Vector3.zAxis
		_place(e, _clampToIsland(e, e.pos + dir * 30 * dt), e.pos + dir * 4)
		if (_flat(near.root.Position) - _flat(e.pos)).Magnitude < 4.2 then
			_hurt(near, def.damage, now)
		end
		if now >= e.stateUntil then
			_impact(e, e.pos, 5)
			_place(e, e.pos, near.root.Position)
			e.state = "recover"
			e.stateUntil = now + 1.1
		end
		return
	end
	if e.state == "swing" then
		_place(e, e.pos, near.root.Position)
		_pose(e, now)
		if now >= e.stateUntil then
			_clearRing(e)
			_place(e, e.pos, near.root.Position)
			_impact(e, e.pos, def.range + 1.5)
			local after = (_flat(near.root.Position) - _flat(e.pos)).Magnitude
			if after <= def.range + 1.5 and _hurt(near, def.damage, now) then
				if def.behavior == "thief" and not e.stolen then
					local session = PlayerDataService.get(near.player)
					if session then
						local pick, bestW = 0, -1
						for index, item in session.carriedItems do
							if not item.isCore and item.weight > bestW then
								pick, bestW = index, item.weight
							end
						end
						if pick > 0 then
							e.stolen = table.remove(session.carriedItems, pick)
							CarryService.updateCarryVisuals(near.player)
							CarryService.recalculateWalkSpeed(near.player)
							PlayerDataService.sync(near.player)
							PlayerDataService.sendToast(
								near.player,
								"Dieb! Er hat ein Beutestueck geklaut. Hol es dir zurueck!",
								Color3.fromRGB(255, 195, 85)
							)
							e.state = "flee"
							e.fleeUntil = now + 12
							return
						end
					end
				end
			end
			e.state = "recover"
			e.stateUntil = now + 0.6
		end
		return
	end
	if e.state == "recover" then
		if now >= e.stateUntil then
			e.state = "chase"
		end
		return
	end
	local pick = e.moveCount % 3
	if _heavy(def) and pick == 2 and distance <= 18 then
		-- Ausfallschritt: Anlauf nach dem Auftakt, Warnlinie ist so breit wie die Trefferflaeche
		e.moveCount += 1
		local dir = _flat(near.root.Position - e.pos).Unit
		e.dir = dir
		e.state = "lungeup"
		e.stateUntil = now + math.max(0.8, def.windup)
		e.ring = _line(e.pos, dir, 16, 9, math.max(0.8, def.windup))
	elseif distance <= def.range and _heavy(def) and pick == 1 then
		-- Bodenschlag: Kreis um den Gegner, trifft jeden Spieler darin
		e.moveCount += 1
		e.state = "slam"
		e.stateUntil = now + math.max(0.9, def.windup)
		e.ring = _ring(e.pos, _slamRadius(def), math.max(0.9, def.windup))
	elseif distance <= def.range then
		e.moveCount += 1
		e.state = "swing"
		e.stateUntil = now + def.windup
		e.ring = _ring(e.pos, def.range + 1.5, def.windup)
	else
		_moveToward(e, near.root.Position, def.speed, dt)
	end
end

local function _chargerStep(e: Enemy, near: Near, distance: number, now: number, dt: number): ()
	local def = e.def
	if e.state == "area" then
		_areaStep(e, near, now)
		return
	end
	if e.state == "windup" then
		_place(e, e.pos, e.pos + (e.dir or Vector3.zAxis))
		_pose(e, now)
		if now >= e.stateUntil then
			_clearRing(e)
			e.state = "dash"
			e.stateUntil = now + 0.6
		end
		return
	end
	if e.state == "dash" then
		local dir = e.dir or Vector3.zAxis
		_place(e, _clampToIsland(e, e.pos + dir * 34 * dt), e.pos + dir * 4)
		if (_flat(near.root.Position) - _flat(e.pos)).Magnitude < 4.2 then
			_hurt(near, def.damage, now)
		end
		if now >= e.stateUntil then
			_impact(e, e.pos, 5)
			local left = (e.combo or 0) - 1
			if left > 0 and distance < 34 and distance > 0.5 then
				-- Doppelansturm: zweiter Anlauf, neu auf den Spieler gezielt, kuerzerer Auftakt
				e.combo = left
				local dir2 = _flat(near.root.Position - e.pos).Unit
				e.dir = dir2
				e.state = "windup"
				e.stateUntil = now + def.windup * 0.7
				e.ring = _line(e.pos, dir2, 28, 9, def.windup * 0.7)
			else
				e.combo = nil
				e.state = "recover"
				e.stateUntil = now + 1.6
			end
		end
		return
	end
	if e.state == "recover" then
		if now >= e.stateUntil then
			e.state = "chase"
		end
		return
	end
	if distance < 34 and distance > 0.5 and now >= e.nextAttackAt then
		local pick = e.moveCount % 3
		e.moveCount += 1
		if pick == 2 and distance <= 14 then
			-- Kreisel: dreht sich um die eigene Achse, trifft jeden im Kreis
			_startArea(e, { e.pos }, 7, def.windup, 1.1, false, now)
			e.nextAttackAt = now + 3.4
			return
		end
		local dir = _flat(near.root.Position - e.pos).Unit
		e.dir = dir
		e.combo = if pick == 1 then 2 else nil
		e.state = "windup"
		e.stateUntil = now + def.windup
		e.nextAttackAt = now + 3.2
		e.ring = _line(e.pos, dir, 28, 9, def.windup)
	elseif distance > 12 then
		_moveToward(e, near.root.Position, def.speed, dt)
	end
end

local function _jumperStep(e: Enemy, near: Near, distance: number, now: number, dt: number): ()
	local def = e.def
	if e.state == "windup" then
		_place(e, e.pos, e.mark)
		_pose(e, now)
		if now >= e.stateUntil then
			_clearRing(e)
			e.state = "leap"
			e.leapFrom = e.pos
			e.leapStart = now
		end
		return
	end
	if e.state == "leap" then
		local t = math.clamp((now - e.leapStart) / 0.7, 0, 1)
		local from = e.leapFrom or e.pos
		local to = e.mark or from
		local flat = from:Lerp(to, t)
		local pos = Vector3.new(flat.X, GROUND_Y + ROOT_LIFT + math.sin(t * math.pi) * 9, flat.Z)
		_place(e, pos, to)
		if t >= 1 then
			_impact(e, to, e.hitRadius)
			for _, other in _livePlayers() do
				if (_flat(other.root.Position) - _flat(to)).Magnitude <= e.hitRadius then
					_hurt(other, def.damage * e.dmgMult, now)
				end
			end
			e.state = "recover"
			e.stateUntil = now + 1.4
		end
		return
	end
	if e.state == "recover" then
		if now >= e.stateUntil then
			e.state = "chase"
		end
		return
	end
	if distance > 6 and distance < 32 and now >= e.nextAttackAt then
		-- jeder zweite Sprung ist eine Wuchtlandung: groesserer Kreis, mehr Schaden, laengerer Auftakt
		local big = e.moveCount % 2 == 1
		e.moveCount += 1
		local windup = if big then def.windup + 0.4 else def.windup
		e.hitRadius = if big then def.range * 1.7 else def.range
		e.dmgMult = if big then 1.3 else 1
		e.mark = _clampToIsland(e, _groundPos(def, near.root.Position))
		e.state = "windup"
		e.stateUntil = now + windup
		e.nextAttackAt = now + 3
		e.ring = _ring(e.mark, e.hitRadius, windup)
	elseif distance <= 6 then
		_meleeStep(e, near, distance, now, dt)
	else
		_moveToward(e, near.root.Position, def.speed, dt)
	end
end

local function _spitterStep(e: Enemy, near: Near, distance: number, now: number, dt: number): ()
	local def = e.def
	if e.state == "windup" then
		_place(e, e.pos, e.mark)
		_pose(e, now)
		if now >= e.stateUntil then
			_clearRing(e)
			for _, spot in e.marks or { e.mark or e.pos } do
				if (_flat(near.root.Position) - _flat(spot)).Magnitude <= e.hitRadius then
					_hurt(near, def.damage * e.dmgMult, now)
					break
				end
			end
			e.state = "recover"
			e.stateUntil = now + 1
		end
		return
	end
	if e.state == "recover" then
		if now >= e.stateUntil then
			e.state = "chase"
		end
		return
	end
	if distance <= def.range and now >= e.nextAttackAt then
		local center = Vector3.new(near.root.Position.X, e.pos.Y, near.root.Position.Z)
		local pick = e.moveCount % 3
		e.moveCount += 1
		e.mark = center
		e.marks = nil
		e.hitRadius = 6.5
		e.dmgMult = 1
		local windup = def.windup
		local fire = windup * 0.5
		local flight = windup * 0.5
		_place(e, e.pos, near.root.Position)
		if pick == 1 and AttackFx.canSpend(3) then
			-- Dreifach-Salve: drei Einschlaege nebeneinander, eng genug, dass man wegrennen muss
			local side = _flat(near.root.Position - e.pos).Unit:Cross(Vector3.yAxis)
			e.marks = { center, center + side * 7, center - side * 7 }
			e.hitRadius = 4.5
			e.ring = _ring(center, 4.5, windup)
			_ring(center + side * 7, 4.5, windup)
			_ring(center - side * 7, 4.5, windup)
		elseif pick == 2 then
			-- grosser Wurf: laengerer Auftakt, grosser Kreis, mehr Schaden
			windup = windup + 0.5
			fire = windup * 0.5
			flight = windup * 0.5
			e.hitRadius = 9
			e.dmgMult = 1.3
			e.ring = _ring(center, 9, windup)
		else
			e.ring = _ring(center, 6.5, windup)
		end
		e.state = "windup"
		e.stateUntil = now + windup
		e.nextAttackAt = now + windup + 2.2
		local targets = e.marks or { center }
		local color = def.accent
		local radius = e.hitRadius
		task.delay(fire, function()
			if e.dead or e.state ~= "windup" then
				return
			end
			for _, spot in targets do
				AttackFx.projectile(
					e.pos + Vector3.new(0, 2.6, 0),
					spot,
					flight,
					color,
					radius,
					GROUND_Y
				)
			end
		end)
	elseif distance > def.range - 6 then
		_moveToward(e, near.root.Position, def.speed, dt)
	elseif distance < 14 then
		_moveToward(e, e.pos - _flat(near.root.Position - e.pos), def.speed, dt)
	end
end

local function _bloomStep(e: Enemy, near: Near, _distance: number, now: number, _dt: number): ()
	local def = e.def
	if e.state == "area" then
		_areaStep(e, near, now)
		return
	end
	if e.state == "recover" then
		if now >= e.stateUntil then
			e.state = "chase"
		end
		return
	end
	if now >= e.nextAttackAt then
		local pick = e.moveCount % 3
		e.moveCount += 1
		e.nextAttackAt = now + 4.2
		local ground = Vector3.new(near.root.Position.X, e.pos.Y, near.root.Position.Z)
		if pick == 1 and AttackFx.canSpend(3) then
			-- Sporensalve: drei Kugeln fliegen im Bogen zum Spieler, eng gestreut
			local away = _flat(near.root.Position - e.pos)
			local side = if away.Magnitude > 0.1
				then away.Unit:Cross(Vector3.yAxis)
				else Vector3.xAxis
			_startArea(
				e,
				{ ground, ground + side * 6.5, ground - side * 6.5 },
				4.2,
				def.windup + 0.2,
				1,
				true,
				now
			)
		elseif pick == 2 then
			-- Riesenblute: laengerer Auftakt, grosser Kreis, mehr Schaden
			_startArea(e, { e.pos }, def.range * 1.6, def.windup + 0.5, 1.3, false, now)
		else
			_startArea(e, { e.pos }, def.range, def.windup, 1, false, now)
		end
	end
end

local function _lurkerStep(e: Enemy, near: Near, distance: number, now: number, dt: number): ()
	local def = e.def
	if e.state == "buried" then
		e.root.CFrame = CFrame.new(Vector3.new(e.pos.X, GROUND_Y - 3.2, e.pos.Z))
		if distance <= def.aggro then
			e.state = "rise"
			e.stateUntil = now + 0.5
		end
		return
	end
	if e.state == "rise" then
		local t = 1 - math.clamp((e.stateUntil - now) / 0.5, 0, 1)
		e.root.CFrame = CFrame.lookAt(
			Vector3.new(e.pos.X, GROUND_Y - 3.2 + (ROOT_LIFT + 3.2) * t, e.pos.Z),
			Vector3.new(near.root.Position.X, GROUND_Y + ROOT_LIFT, near.root.Position.Z)
		)
		if now >= e.stateUntil then
			e.state = "chase"
			e.idleSince = now
		end
		return
	end
	if distance > def.aggro + 14 and now - e.idleSince > 4 then
		e.state = "buried"
		return
	end
	if distance <= def.aggro + 14 then
		e.idleSince = now
	end
	_meleeStep(e, near, distance, now, dt)
end

local function _fleeStep(e: Enemy, near: Near?, now: number, dt: number): ()
	local away = if near then _flat(e.pos - near.root.Position) else _flat(e.pos - e.center)
	if away.Magnitude < 0.1 then
		away = Vector3.xAxis
	end
	_moveToward(e, e.pos + away.Unit * 20, e.def.speed * 1.3, dt)
	if now >= e.fleeUntil then
		-- entwischt: das Beutestueck bleibt am Boden liegen
		if e.stolen then
			_drop(e.pos + Vector3.new(0, 0, 2), e.stolen, Color3.fromRGB(255, 205, 60))
			e.stolen = nil
		end
		_remove(e)
		_scheduleRespawn(e)
	end
end

local function _healBeam(e: Enemy, target: Enemy): ()
	local mid = (e.pos + target.pos) / 2
	local beam = Instance.new("Part")
	beam.Name = "HealBeam"
	beam.Size = Vector3.new(0.6, 0.6, (target.pos - e.pos).Magnitude)
	beam.CFrame = CFrame.lookAt(mid, target.pos)
	beam.Color = e.def.accent
	beam.Material = Enum.Material.Neon
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.CanTouch = false
	beam.CastShadow = false
	beam:SetAttribute("KeepColor", true)
	beam.Parent = Workspace
	Debris:AddItem(beam, 0.4)
end

local function _heal(target: Enemy, fraction: number): ()
	target.hp = math.min(target.maxHp, target.hp + target.maxHp * fraction)
	target.fill.Size = UDim2.fromScale(target.hp / target.maxHp, 1)
end

local function _isAlly(e: Enemy, other: Enemy): boolean
	return other ~= e and not other.dead and other.center == e.center
end

-- Heiler haben keinen Schaden, aber drei eigene Zuege, alle mit Auftakt am Koerper (Zustand "cast"):
-- Heilstrahl auf den am staerksten verletzten Nachbarn, Reparaturwelle fuer alle in der Naehe,
-- Aufputsch-Ruf (Verbuendete greifen sofort an). So lohnt es sich, den Heiler zuerst zu schneiden.
local function _menderCast(e: Enemy, now: number): ()
	local kind = e.castKind
	e.castKind = nil
	e.state = "chase"
	if kind == "wave" then
		AttackFx.burst(e.pos, 22, e.def.accent, GROUND_Y)
		for _, other in _enemies do
			if _isAlly(e, other) and (_flat(other.pos) - _flat(e.pos)).Magnitude <= 22 then
				_heal(other, 0.2)
			end
		end
	elseif kind == "rally" then
		AttackFx.burst(e.pos, 16, Color3.fromRGB(255, 200, 70), GROUND_Y)
		for _, other in _enemies do
			if _isAlly(e, other) and (_flat(other.pos) - _flat(e.pos)).Magnitude <= 30 then
				other.nextAttackAt = math.min(other.nextAttackAt, now + 0.3)
			end
		end
	else
		local wounded: Enemy? = nil
		local worst = 1.0
		for _, other in _enemies do
			if _isAlly(e, other) and (_flat(other.pos) - _flat(e.pos)).Magnitude <= e.def.range then
				local ratio = other.hp / other.maxHp
				if ratio < worst then
					wounded, worst = other, ratio
				end
			end
		end
		if wounded then
			_heal(wounded, 0.3)
			_healBeam(e, wounded)
		end
	end
end

local function _menderStep(e: Enemy, list: { Near }, now: number, dt: number): ()
	local near = _nearest(list, e.pos, 14)
	if e.state == "cast" then
		_place(e, e.pos)
		_pose(e, now)
		if now >= e.stateUntil then
			_menderCast(e, now)
		end
		return
	end
	if near then
		_moveToward(e, e.pos - _flat(near.root.Position - e.pos), e.def.speed, dt)
	end
	local woundedCount = 0
	local anyWounded = false
	local nearestAlly: Enemy? = nil
	local allyDistance = math.huge
	local allyCount = 0
	for _, other in _enemies do
		if _isAlly(e, other) then
			local d = (_flat(other.pos) - _flat(e.pos)).Magnitude
			if d < allyDistance then
				nearestAlly, allyDistance = other, d
			end
			if d <= 30 then
				allyCount += 1
			end
			if other.hp < other.maxHp and d <= e.def.range then
				anyWounded = true
				if d <= 22 then
					woundedCount += 1
				end
			end
		end
	end
	if not near and nearestAlly and allyDistance > 9 then
		_moveToward(e, nearestAlly.pos, e.def.speed, dt)
	end
	local kind: string? = nil
	if woundedCount >= 2 and now >= (e.nextWaveAt or 0) then
		kind = "wave"
		e.nextWaveAt = now + 9
	elseif near and allyCount >= 2 and now >= (e.nextRallyAt or 0) then
		kind = "rally"
		e.nextRallyAt = now + 11
	elseif anyWounded and now >= e.nextHealAt then
		kind = "beam"
	end
	if kind then
		e.nextHealAt = now + 3
		e.castKind = kind
		e.state = "cast"
		e.stateUntil = now + math.max(0.6, e.def.windup * 0.7)
	end
end

-- Zustaende mit Koerper-Auftakt (rufen _pose auf): hier startet der Angriffs-Clip
local _WINDUP_STATES: { [string]: boolean } = {
	windup = true,
	slam = true,
	lungeup = true,
	swing = true,
	cast = true,
}

local function _stepEnemy(e: Enemy, list: { Near }, now: number, dt: number): ()
	local def = e.def
	if e.state ~= e.animState then
		e.animState = e.state
		-- Angriffs-Clip startet mit dem Auftakt (Serverzeit, damit der Client den Abstand ausgleichen kann)
		if _WINDUP_STATES[e.state] and e.model:GetAttribute("AnimId") ~= nil then
			e.model:SetAttribute("AnimAtk", Workspace:GetServerTimeNow())
		end
	end
	if def.behavior == "mender" then
		local anyone = _nearest(list, e.pos, SLEEP_DISTANCE)
		if anyone then
			_menderStep(e, list, now, dt)
		end
		return
	end
	-- Ziel waehlen: wer zuletzt geschnitten hat, sonst der Naechste
	local near, distance = _nearest(list, e.pos, SLEEP_DISTANCE)
	local aggroRange = if e.state == "buried" then def.aggro else def.aggro * 0.6 + 14
	if not near then
		return
	end
	if e.state == "flee" then
		_fleeStep(e, near, now, dt)
		return
	end
	local inAggro = distance <= aggroRange or (e.target ~= nil and now - e.targetSince < 6)
	if not inAggro then
		-- zurueck nach Hause und erholen
		if
			e.state == "windup"
			or e.state == "swing"
			or e.state == "dash"
			or e.state == "leap"
			or e.state == "slam"
			or e.state == "lungeup"
			or e.state == "lunge"
			or e.state == "area"
		then
			_clearRing(e)
			e.state = "chase"
			_place(e, _groundPos(def, e.pos))
		end
		if e.state ~= "buried" then
			_moveToward(e, _groundPos(def, e.home), def.speed * 0.7, dt)
			if (_flat(e.pos) - _flat(e.home)).Magnitude < 2 and e.hp < e.maxHp then
				e.hp = math.min(e.maxHp, e.hp + e.maxHp * 0.1 * dt * 4)
				e.fill.Size = UDim2.fromScale(e.hp / e.maxHp, 1)
			end
		end
		if def.behavior == "lurker" and e.state ~= "buried" then
			e.state = "buried"
			e.root.CFrame = CFrame.new(Vector3.new(e.pos.X, GROUND_Y - 3.2, e.pos.Z))
		end
		return
	end
	local behavior = def.behavior
	if behavior == "charger" then
		_chargerStep(e, near, distance, now, dt)
	elseif behavior == "jumper" then
		_jumperStep(e, near, distance, now, dt)
	elseif behavior == "spitter" then
		_spitterStep(e, near, distance, now, dt)
	elseif behavior == "bloom" then
		_bloomStep(e, near, distance, now, dt)
	elseif behavior == "lurker" then
		_lurkerStep(e, near, distance, now, dt)
	else
		_meleeStep(e, near, distance, now, dt)
	end
end

local function _onHeartbeat(dt: number): ()
	_accumulator += dt
	if _accumulator < STEP then
		return
	end
	local step = math.min(_accumulator, 0.1)
	_accumulator = 0
	if #_enemies == 0 then
		return
	end
	local list = _livePlayers()
	if #list == 0 then
		return
	end
	local now = os.clock()
	for _, e in table.clone(_enemies) do
		if not e.dead then
			_stepEnemy(e, list, now, step)
		end
	end
end

-- ---------------------------------------------------------------------------
-- Erscheinen
-- ---------------------------------------------------------------------------

_spawn = function(def: Def, position: Vector3, center: Vector3, test: boolean): Enemy
	local start = if def.behavior == "lurker"
		then Vector3.new(position.X, GROUND_Y - 3.2, position.Z)
		else _groundPos(def, position)
	local model, root, parts, fill = _build(def, start)
	local e: Enemy = {
		def = def,
		model = model,
		root = root,
		parts = parts,
		home = Vector3.new(position.X, GROUND_Y, position.Z),
		center = center,
		pos = _groundPos(def, position),
		yaw = _rng:NextNumber(0, math.pi * 2),
		hp = def.hp,
		maxHp = def.hp,
		state = if def.behavior == "lurker" then "buried" else "chase",
		stateUntil = 0,
		nextAttackAt = os.clock() + _rng:NextNumber(0.5, 2),
		target = nil,
		targetSince = 0,
		helpers = {},
		fill = fill,
		flashUntil = 0,
		dead = false,
		test = test,
		respawns = not test,
		mark = nil,
		dir = nil,
		ring = nil,
		leapFrom = nil,
		leapStart = 0,
		stolen = nil,
		fleeUntil = 0,
		idleSince = 0,
		moveCount = 0,
		hitRadius = 6.5,
		dmgMult = 1,
		nextHealAt = 0,
		owner = nil,
	}
	for _, p in parts do
		_byPart[p] = e
	end
	if def.behavior == "lurker" then
		-- Blasen im Moor verraten ihn
		local bubble = Instance.new("Part")
		bubble.Name = "LurkerBubble"
		bubble.Shape = Enum.PartType.Ball
		bubble.Size = Vector3.one * 1.4
		bubble.Color = def.accent
		bubble.Material = Enum.Material.Neon
		bubble.Anchored = true
		bubble.CanCollide = false
		bubble.CanQuery = false
		bubble.CanTouch = false
		bubble.CastShadow = false
		bubble:SetAttribute("KeepColor", true)
		bubble.Position = Vector3.new(position.X, GROUND_Y + 0.9, position.Z)
		bubble.Parent = model
		Scenery.bob(bubble, 0.5, 1.4)
	end
	table.insert(_enemies, e)
	return e
end

local function _randomSpot(center: Vector3, padPos: Vector3, rng: Random): Vector3
	for _ = 1, 20 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local reach = rng:NextNumber(26, 72)
		local pos = Vector3.new(
			center.X + math.cos(angle) * reach,
			GROUND_Y,
			center.Z + math.sin(angle) * reach
		)
		if (_flat(pos) - _flat(padPos)).Magnitude > 60 then
			return pos
		end
	end
	return Vector3.new(center.X + 40, GROUND_Y, center.Z + 40)
end

function EnemyService.spawnTest(defId: string, position: Vector3): boolean
	local def = EnemyConfig.BY_ID[defId]
	if not def then
		return false
	end
	-- auf einer Zonen-Insel gilt deren Rand, sonst koennte ein Test-Gegner ins Leere laufen
	local center = position
	for _, zone in WorldConfig.ZONE_LIST do
		local middle = zone.center
		if middle and (_flat(position) - _flat(middle)).Magnitude < ZoneIsland.RADIUS then
			center = middle
		end
	end
	_spawn(def, position, center, true)
	return true
end

function EnemyService.clearTest(): number
	local n = 0
	for _, e in table.clone(_enemies) do
		if e.test then
			_remove(e)
			n += 1
		end
	end
	return n
end

-- Helfer eines Bosses: kommen nicht wieder und verschwinden mit ihm
function EnemyService.spawnMinion(
	defId: string,
	position: Vector3,
	center: Vector3,
	owner: string
): ()
	local def = EnemyConfig.BY_ID[defId]
	if def then
		local e = _spawn(def, position, center, true)
		e.owner = owner
		e.target = nil
	end
end

function EnemyService.clearMinions(owner: string): ()
	for _, e in table.clone(_enemies) do
		if e.owner == owner then
			_remove(e)
		end
	end
end

function EnemyService.count(): number
	return #_enemies
end

-- Rauchtest: ein Gegner entsteht, nimmt Schaden bis zum Tod, hinterlaesst Beute und verschwindet.
function EnemyService.selfTest(player: Player): (boolean, string)
	local before = #_enemies
	if not EnemyService.spawnTest("SandSkitter", Vector3.new(0, GROUND_Y, -900)) then
		return false, "Gegner konnte nicht entstehen"
	end
	local made: Enemy? = nil
	for _, e in _enemies do
		if e.test and e.def.id == "SandSkitter" then
			made = e
		end
	end
	if not made or #_enemies ~= before + 1 then
		return false, "Gegner fehlt in der Liste"
	end
	local part = made.parts[1]
	if part:GetAttribute("IsZoneEnemy") ~= true then
		_remove(made)
		return false, "Teil traegt IsZoneEnemy nicht"
	end
	local ok, _, ratio = EnemyService.damage(player, part, 10)
	if not ok or ratio >= 1 then
		_remove(made)
		return false, "Schaden kommt nicht an"
	end
	EnemyService.damage(player, part, 10000)
	if not made.dead or #_enemies ~= before then
		return false, "Gegner wurde nicht entfernt"
	end
	return true, string.format("%d Arten, Schaden und Tod geprueft", #EnemyConfig.LIST)
end

function EnemyService.init(): ()
	if _initialized or not FeatureFlags.NEW_ISLAND then
		return
	end
	_initialized = true
	local rng = Random.new(77)
	for _, zoneId in
		{
			"GearDesert",
			"AcidSwamp",
			"IceFactory",
			"LavaForge",
			"SkyArchipelago",
			"AbyssWreck",
			"NeonRuins",
			"ReactorCore",
		}
	do
		local zoneDef = WorldConfig.get(zoneId :: WorldConfig.ZoneId)
		local center = zoneDef.center :: Vector3
		local pad = ZoneIsland.layout(zoneId :: WorldConfig.ZoneId).areaPad
		for _, def in EnemyConfig.forZone(zoneId) do
			for _ = 1, def.count do
				local spot = _randomSpot(center, pad, rng)
				if def.group > 1 then
					for member = 1, def.group do
						local offset =
							Vector3.new(math.cos(member * 2.1) * 4, 0, math.sin(member * 2.1) * 4)
						_spawn(def, spot + offset, center, false)
					end
				else
					_spawn(def, spot, center, false)
				end
			end
		end
	end
	RunService.Heartbeat:Connect(_onHeartbeat)
	Players.PlayerRemoving:Connect(function(player: Player)
		for _, e in _enemies do
			if e.target == player then
				e.target = nil
			end
		end
	end)
end

return EnemyService
