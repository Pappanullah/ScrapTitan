--!strict
-- Spielt die Animationen der Gegner-Modelle (Claude Design) am Client ab. Nur aktiv, wenn FeatureFlags.ENEMY_ANIMATIONS an ist.
-- Der Server haengt die Teile per Motor6D (Name AnimJoint) an eine Kette und markiert das Modell mit dem Tag EnemyAnim und
-- dem Attribut AnimId. Hier wird nur Motor6D.Transform gesetzt (wie bei normalen Animationen; nichts wird repliziert).
-- Zustaende: Tod (Attribut Dying) > Angriff (Attribut AnimAtk = Serverzeit des Auftakts) > Treffer (Attribut HitSeq) > Gehen/Stehen.
-- Kosten begrenzt: nur die naechsten MAX_ACTIVE Gegner im Umkreis, bei LowVfxMode, LowGfx und ReducedMotion weniger und seltener.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local EnemyAnimRig = require(Shared:WaitForChild("utils"):WaitForChild("EnemyAnimRig"))

local EnemyAnimController = {}

local TAG = "EnemyAnim"
local MAX_ACTIVE = 14
local MAX_ACTIVE_LOW = 5
local RANGE = 140
local RANGE_LOW = 80
local BLEND_SECONDS = 0.12
local WALK_SPEED = 1.2
local WALK_HOLD = 0.3
local RANK_INTERVAL = 0.3

type Actor = {
	model: Model,
	root: BasePart,
	joints: { Motor6D },
	runtime: EnemyAnimRig.Runtime,
	clip: string,
	clipStart: number,
	current: { CFrame },
	from: { CFrame },
	blendStart: number,
	lastPos: Vector3,
	lastTime: number,
	moving: boolean,
	movedAt: number,
	hitSeq: number,
	atkStamp: number,
	dead: boolean,
	active: boolean,
	conns: { RBXScriptConnection },
}

local _player = Players.LocalPlayer
local _actors: { [Model]: Actor } = {}
local _list: { Actor } = {}
local _loaded: { [string]: EnemyAnimRig.Data | boolean } = {}
local _nextRank = 0
local _nextLow = 0
local _started = false

local function _isLow(): boolean
	return _player:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
		or _player:GetAttribute("LowGfx") == true
		or _player:GetAttribute("ReducedMotion") == true
end

local function _startClip(actor: Actor, name: string, now: number, start: number?): ()
	if actor.runtime.clips[name] == nil then
		return
	end
	actor.from = table.clone(actor.current)
	actor.blendStart = now
	actor.clip = name
	actor.clipStart = start or now
	-- nur lokal am Client (nicht repliziert): zeigt den laufenden Clip fuer Messungen und Fehlersuche
	actor.model:SetAttribute("AnimClip", name)
end

local function _clipOver(actor: Actor, now: number): boolean
	local clip = actor.runtime.clips[actor.clip]
	return clip ~= nil and not clip.loop and now - actor.clipStart >= clip.duration
end

local function _wanted(actor: Actor, now: number): string
	if actor.dead then
		return "death"
	end
	local playing = actor.clip
	if (playing == "attack" or playing == "hit") and not _clipOver(actor, now) then
		return playing
	end
	return if actor.moving then "walk" else "idle"
end

local function _build(model: Model): ()
	if _actors[model] or not FeatureFlags.ENEMY_ANIMATIONS then
		return
	end
	local id = model:GetAttribute("AnimId")
	local root = model.PrimaryPart
	if typeof(id) ~= "string" or not root then
		return
	end
	if _loaded[id] == nil then
		_loaded[id] = EnemyAnimRig.load(id) or false
	end
	local data = _loaded[id]
	if typeof(data) ~= "table" then
		return
	end
	local joints: { Motor6D } = {}
	local names: { string } = {}
	for _, child in model:GetChildren() do
		if child:IsA("BasePart") then
			local joint = child:FindFirstChild(EnemyAnimRig.jointName())
			if joint and joint:IsA("Motor6D") then
				table.insert(joints, joint)
				table.insert(names, child.Name)
			end
		end
	end
	if #joints == 0 then
		return
	end
	local current: { CFrame } = table.create(#joints, CFrame.identity)
	local now = os.clock()
	local actor: Actor = {
		model = model,
		root = root,
		joints = joints,
		runtime = EnemyAnimRig.prepare(data, names),
		clip = "idle",
		clipStart = now,
		current = current,
		from = table.clone(current),
		blendStart = now - 10,
		lastPos = root.Position,
		lastTime = now,
		moving = false,
		movedAt = now - 10,
		hitSeq = (model:GetAttribute("HitSeq") :: number?) or 0,
		atkStamp = (model:GetAttribute("AnimAtk") :: number?) or 0,
		dead = model:GetAttribute("Dying") == true,
		active = false,
		conns = {},
	}
	table.insert(
		actor.conns,
		model:GetAttributeChangedSignal("HitSeq"):Connect(function()
			local seq = (model:GetAttribute("HitSeq") :: number?) or 0
			if seq ~= actor.hitSeq then
				actor.hitSeq = seq
				if not actor.dead and actor.clip ~= "attack" then
					_startClip(actor, "hit", os.clock(), nil)
				end
			end
		end)
	)
	table.insert(
		actor.conns,
		model:GetAttributeChangedSignal("AnimAtk"):Connect(function()
			local stamp = (model:GetAttribute("AnimAtk") :: number?) or 0
			if stamp ~= actor.atkStamp then
				actor.atkStamp = stamp
				local clip = actor.runtime.clips.attack
				if clip and not actor.dead then
					local age = math.max(0, Workspace:GetServerTimeNow() - stamp)
					if age < clip.duration then
						_startClip(actor, "attack", os.clock(), os.clock() - age)
					end
				end
			end
		end)
	)
	table.insert(
		actor.conns,
		model:GetAttributeChangedSignal("Dying"):Connect(function()
			if model:GetAttribute("Dying") == true and not actor.dead then
				actor.dead = true
				_startClip(actor, "death", os.clock(), nil)
			end
		end)
	)
	_actors[model] = actor
	table.insert(_list, actor)
end

local function _drop(model: Model): ()
	local actor = _actors[model]
	if not actor then
		return
	end
	for _, conn in actor.conns do
		conn:Disconnect()
	end
	_actors[model] = nil
	local index = table.find(_list, actor)
	if index then
		table.remove(_list, index)
	end
end

local function _rank(): ()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local low = _isLow()
	local range = if low then RANGE_LOW else RANGE
	local limit = if low then MAX_ACTIVE_LOW else MAX_ACTIVE
	local origin = camera.CFrame.Position
	local scored: { { actor: Actor, d: number } } = {}
	for _, actor in _list do
		actor.active = false
		local d = (actor.root.Position - origin).Magnitude
		if d <= range then
			table.insert(scored, { actor = actor, d = d })
		end
	end
	table.sort(scored, function(a, b)
		return a.d < b.d
	end)
	for i = 1, math.min(limit, #scored) do
		scored[i].actor.active = true
	end
end

local function _update(actor: Actor, now: number): ()
	local dt = now - actor.lastTime
	-- Der Server setzt die Gegner nur 20 mal je Sekunde: ueber mindestens 0,15 s messen und das Gehen 0,3 s halten (sonst flackert es)
	if dt >= 0.15 then
		local pos = actor.root.Position
		local flat = Vector3.new(pos.X - actor.lastPos.X, 0, pos.Z - actor.lastPos.Z)
		if flat.Magnitude / dt > WALK_SPEED then
			actor.movedAt = now
		end
		actor.lastPos = pos
		actor.lastTime = now
	end
	actor.moving = now - actor.movedAt < WALK_HOLD
	local wanted = _wanted(actor, now)
	if wanted ~= actor.clip then
		_startClip(actor, wanted, now, nil)
	end
	local clip = actor.runtime.clips[actor.clip]
	if not clip then
		return
	end
	local t = now - actor.clipStart
	local blend = (now - actor.blendStart) / BLEND_SECONDS
	for i, joint in actor.joints do
		local target = EnemyAnimRig.pose(clip, i, t)
		if blend < 1 then
			target = actor.from[i]:Lerp(target, math.max(0, blend))
		end
		actor.current[i] = target
		joint.Transform = target
	end
end

function EnemyAnimController.init(): ()
	if _started or not FeatureFlags.ENEMY_ANIMATIONS then
		return
	end
	_started = true
	CollectionService:GetInstanceAddedSignal(TAG):Connect(function(instance: Instance)
		if instance:IsA("Model") then
			_build(instance)
		end
	end)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(instance: Instance)
		if instance:IsA("Model") then
			_drop(instance)
		end
	end)
	for _, instance in CollectionService:GetTagged(TAG) do
		if instance:IsA("Model") then
			_build(instance)
		end
	end
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		if now >= _nextRank then
			_nextRank = now + RANK_INTERVAL
			_rank()
		end
		if _isLow() and now < _nextLow then
			return
		end
		_nextLow = now + 1 / 20
		for _, actor in _list do
			if actor.active and actor.model.Parent then
				_update(actor, now)
			end
		end
	end)
end

return EnemyAnimController
