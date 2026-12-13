--!strict
-- O76 Paket B2: bewegt die Deko (Wolken wiegen, Kran und Zahnrad drehen).
-- Nur auf dem eigenen Geraet, der Server rechnet nichts.
-- Alle Teile werden in einem Aufruf bewegt, Fernes seltener, Ungesehenes gar nicht:
-- einzelnes PivotTo je Modell war am Handy der groesste Zeitfresser.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local SceneryController = {}

local _localPlayer = Players.LocalPlayer
local _initialized = false
local _frame = 0

-- ab diesen Abstaenden (Studs) reicht jedes 3. bzw. 8. Bild
local MID_DISTANCE = 130
local FAR_DISTANCE = 320

type Entry = {
	target: PVInstance,
	base: CFrame,
	parts: { [BasePart]: CFrame },
	slot: number,
}

type List = { [Instance]: Entry }

local _spinning: List = {}
local _bobbing: List = {}
local _swinging: List = {}
local _riding: List = {}
local _orbiting: List = {}
local _lowVfx = false
local _links: { [Instance]: { RBXScriptConnection } } = {}
local _count = 0

local TAGS = { "ScenerySpin", "SceneryBob", "ScenerySwing", "SceneryRide", "SceneryOrbit" }

-- Teile eines eigens bewegten Kindes (Rauch am Schiff) gehoeren nur diesem Kind
local function _ownedBy(part: Instance, owner: Instance): boolean
	local node: Instance? = part
	while node and node ~= owner do
		for _, tag in TAGS do
			if node:HasTag(tag) then
				return false
			end
		end
		node = node.Parent
	end
	return true
end

local _moveParts: { BasePart } = {}
local _moveFrames: { CFrame } = {}

local function _track(tag: string, list: List): ()
	local function add(instance: Instance)
		if not instance:IsA("PVInstance") then
			return
		end
		_count += 1
		local entry: Entry = {
			target = instance,
			base = instance:GetPivot(),
			parts = {},
			slot = _count,
		}
		local function addPart(part: Instance)
			if part:IsA("BasePart") and _ownedBy(part, instance) then
				entry.parts[part] = entry.base:ToObjectSpace(part.CFrame)
			end
		end
		addPart(instance)
		for _, part in instance:GetDescendants() do
			addPart(part)
		end
		-- beim Streaming kommen Teile nach und gehen wieder
		_links[instance] = {
			instance.DescendantAdded:Connect(addPart),
			instance.DescendantRemoving:Connect(function(part)
				entry.parts[part :: any] = nil
			end),
		}
		list[instance] = entry
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(instance: Instance)
		list[instance] = nil
		for _, link in _links[instance] or {} do
			link:Disconnect()
		end
		_links[instance] = nil
	end)
	for _, instance in CollectionService:GetTagged(tag) do
		add(instance)
	end
end

local function _due(entry: Entry, eye: CFrame, slow: number): boolean
	-- grosse Kreisfahrten: die Mitte sagt nichts darueber, ob man das Teil sieht
	if entry.target:GetAttribute("AlwaysMove") == true then
		return (_frame + entry.slot) % slow == 0
	end
	if _lowVfx then
		return false
	end
	local offset = entry.base.Position - eye.Position
	local distance = offset.Magnitude
	-- ausserhalb des Bildes und nicht direkt nebenan: nicht zu sehen. 0.3 sind gut
	-- 70 Grad zu jeder Seite, breiter als jeder Handy-Bildschirm
	if distance > 60 and offset:Dot(eye.LookVector) < distance * 0.3 then
		return false
	end
	local every = if distance > FAR_DISTANCE then 8 elseif distance > MID_DISTANCE then 3 else 1
	return (_frame + entry.slot) % (every * slow) == 0
end

local function _push(entry: Entry, pivot: CFrame): ()
	for part, offset in entry.parts do
		table.insert(_moveParts, part)
		table.insert(_moveFrames, pivot * offset)
	end
end

local function _step(): ()
	-- im Sparmodus laeuft nur, womit man mitfahren kann oder was weit kreist
	_lowVfx = _localPlayer:GetAttribute("LowVfxMode") == true
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	_frame += 1
	local eye = camera.CFrame
	-- am Handy halb so oft, man sieht es kaum
	local slow = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 2 else 1
	local now = os.clock()
	-- Serverzeit: alle sehen Rad und Gondeln an derselben Stelle
	local shared = Workspace:GetServerTimeNow()
	table.clear(_moveParts)
	table.clear(_moveFrames)

	for instance, entry in _spinning do
		if not _due(entry, eye, slow) then
			continue
		end
		local axis = instance:GetAttribute("SpinAxis")
		if typeof(axis) == "Vector3" then
			local turn = axis * math.rad(1) * shared
			_push(entry, entry.base * CFrame.Angles(turn.X, turn.Y, turn.Z))
		end
	end
	for instance, entry in _bobbing do
		if not _due(entry, eye, slow) then
			continue
		end
		local height = instance:GetAttribute("BobHeight")
		local seconds = instance:GetAttribute("BobSeconds")
		if type(height) == "number" and type(seconds) == "number" then
			local lift = math.sin(now / seconds * math.pi * 2) * height
			_push(entry, entry.base + Vector3.new(0, lift, 0))
		end
	end
	for instance, entry in _swinging do
		if not _due(entry, eye, slow) then
			continue
		end
		local degrees = instance:GetAttribute("SwingDegrees")
		local seconds = instance:GetAttribute("SwingSeconds")
		local phase = instance:GetAttribute("SwingPhase")
		if
			typeof(degrees) == "Vector3"
			and type(seconds) == "number"
			and type(phase) == "number"
		then
			local wave = math.sin((now / seconds + phase) * math.pi * 2)
			local turn = degrees * math.rad(1) * wave
			_push(entry, entry.base * CFrame.Angles(turn.X, turn.Y, turn.Z))
		end
	end
	for instance, entry in _riding do
		if not _due(entry, eye, slow) then
			continue
		end
		local offset = instance:GetAttribute("RideOffset")
		local seconds = instance:GetAttribute("RideSeconds")
		local phase = instance:GetAttribute("RidePhase")
		if
			typeof(offset) == "Vector3"
			and type(seconds) == "number"
			and type(phase) == "number"
		then
			_push(entry, entry.base + offset * ((now / seconds + phase) % 1))
		end
	end

	for instance, entry in _orbiting do
		if not _due(entry, eye, slow) then
			continue
		end
		local hub = instance:GetAttribute("OrbitHub")
		local right = instance:GetAttribute("OrbitRight")
		local radius = instance:GetAttribute("OrbitRadius")
		local speed = instance:GetAttribute("OrbitSpeed")
		local phase = instance:GetAttribute("OrbitPhase")
		if
			typeof(hub) == "Vector3"
			and typeof(right) == "Vector3"
			and type(radius) == "number"
			and type(speed) == "number"
			and type(phase) == "number"
		then
			local angle = math.rad((phase + speed * shared) % 360)
			local at = hub
				+ right * (math.sin(angle) * radius)
				+ Vector3.new(0, math.cos(angle) * radius, 0)
			_push(entry, entry.base.Rotation + at)
		end
	end

	if #_moveParts > 0 then
		Workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function SceneryController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_track("ScenerySpin", _spinning)
	_track("SceneryBob", _bobbing)
	_track("ScenerySwing", _swinging)
	_track("SceneryRide", _riding)
	_track("SceneryOrbit", _orbiting)
	RunService.RenderStepped:Connect(_step)
end

return SceneryController
