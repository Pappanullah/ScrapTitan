--!strict
-- O76 Paket C: eine einzige, klare Rueckmeldung beim Schneiden.
-- Strahl, Funken an der Oberflaeche, Risse in Stufen, Aufblitzen, Wucht beim Abbrechen.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local CutFeelController = {}

local MAX_CRACK_PARTS = 24
local BEAM_HOLD = 0.42
local HITSTOP = 0.07
local CRACK_COLOR = Color3.fromRGB(214, 62, 12)
local CRACK_STAGES = { 0.75, 0.5, 0.25 }
local SPARK_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE_TEXTURE = "rbxasset://textures/particles/smoke_main.dds"

type Rig = {
	anchor: Part,
	target: Attachment,
	outer: Beam,
	core: Beam,
	light: PointLight,
	flash: ParticleEmitter,
	sparks: ParticleEmitter,
	chips: ParticleEmitter,
	smoke: ParticleEmitter,
	ik: IKControl?,
	until_: number,
}

type Crack = {
	part: Part,
	owner: BasePart?,
	surface: BasePart?,
	offset: CFrame,
}

local _localPlayer = Players.LocalPlayer
local _rigs: { [Player]: Rig } = {}
local _cracks: { Crack } = {}
local _crackCursor = 0
local _stageByPart: { [BasePart]: number } = setmetatable({}, { __mode = "k" }) :: any
local _folder: Folder? = nil
local _rng = Random.new()
local _combo = 0
local _lastHit = 0

local function _lowVfx(): boolean
	return _localPlayer:GetAttribute("LowVfxMode") == true
end

local function _getFolder(): Folder
	local folder = _folder
	if folder and folder.Parent then
		return folder
	end
	local made = Instance.new("Folder")
	made.Name = "CutFeel"
	made.Parent = Workspace
	_folder = made
	return made
end

local function _emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 0
	for key, value in props do
		(emitter :: any)[key] = value
	end
	emitter.Parent = parent
	return emitter
end

local function _beam(parent: Instance, to: Attachment, width: number, transparency: number): Beam
	local beam = Instance.new("Beam")
	beam.Attachment1 = to
	beam.Width0 = width * 0.55
	beam.Width1 = width
	beam.LightEmission = 0.7
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Transparency = NumberSequence.new(transparency)
	beam.Enabled = false
	beam.Parent = parent
	return beam
end

local function _createRig(): Rig
	local anchor = Instance.new("Part")
	anchor.Name = "CutPoint"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Parent = _getFolder()

	local target = Instance.new("Attachment")
	target.Parent = anchor

	local light = Instance.new("PointLight")
	light.Range = 7
	light.Brightness = 1.1
	light.Enabled = false
	light.Parent = anchor

	return {
		anchor = anchor,
		target = target,
		outer = _beam(anchor, target, 0.62, 0.25),
		core = _beam(anchor, target, 0.24, 0),
		light = light,
		flash = _emitter(anchor, {
			Texture = SPARK_TEXTURE,
			Size = NumberSequence.new(1.9, 0.2),
			Lifetime = NumberRange.new(0.09),
			Speed = NumberRange.new(0),
			LightEmission = 0.9,
			Color = ColorSequence.new(Color3.fromRGB(255, 250, 225)),
			ZOffset = 1,
		}),
		sparks = _emitter(anchor, {
			Texture = SPARK_TEXTURE,
			Size = NumberSequence.new(0.42, 0.05),
			Lifetime = NumberRange.new(0.22, 0.45),
			Speed = NumberRange.new(14, 30),
			SpreadAngle = Vector2.new(70, 70),
			Acceleration = Vector3.new(0, -60, 0),
			Drag = 2,
			LightEmission = 0.9,
		}),
		chips = _emitter(anchor, {
			Size = NumberSequence.new(0.34, 0.2),
			Lifetime = NumberRange.new(0.45, 0.8),
			Speed = NumberRange.new(12, 24),
			SpreadAngle = Vector2.new(80, 80),
			Acceleration = Vector3.new(0, -80, 0),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-360, 360),
			LightEmission = 0,
			LightInfluence = 1,
			Color = ColorSequence.new(Color3.fromRGB(74, 82, 102)),
		}),
		smoke = _emitter(anchor, {
			Texture = SMOKE_TEXTURE,
			Size = NumberSequence.new(1.6, 5),
			Lifetime = NumberRange.new(0.45, 0.8),
			Speed = NumberRange.new(3, 9),
			SpreadAngle = Vector2.new(180, 180),
			Transparency = NumberSequence.new(0.45, 1),
			Color = ColorSequence.new(Color3.fromRGB(225, 220, 205)),
			LightInfluence = 1,
		}),
		ik = nil,
		until_ = 0,
	}
end

local function _nozzle(character: Model): Attachment?
	local rig = character:FindFirstChild("ExoCutterRig")
	local found = if rig then rig:FindFirstChild("CutterNozzleAttachment", true) else nil
	return if found and found:IsA("Attachment") then found else nil
end

-- Der Arm zielt auf den Schnittpunkt (R15, ueber IKControl: keine Gelenke anfassen).
local function _ensureArmAim(rig: Rig, character: Model): ()
	local current = rig.ik
	if current and current:IsDescendantOf(character) then
		current.Enabled = true
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local upper = character:FindFirstChild("RightUpperArm")
	local hand = character:FindFirstChild("RightHand")
	if not humanoid or not upper or not hand then
		return
	end
	local ik = Instance.new("IKControl")
	ik.Name = "CutAim"
	ik.Type = Enum.IKControlType.Position
	ik.ChainRoot = upper
	ik.EndEffector = hand
	ik.Target = rig.target
	ik.SmoothTime = 0.06
	ik.Parent = humanoid
	rig.ik = ik
end

-- Kurzes Einfrieren der eigenen Animationen: die "Trefferpause".
local function _hitstop(character: Model): ()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	if not animator then
		return
	end
	local speeds: { [AnimationTrack]: number } = {}
	for _, track in animator:GetPlayingAnimationTracks() do
		speeds[track] = track.Speed
		track:AdjustSpeed(0)
	end
	task.delay(HITSTOP, function()
		for track, speed in speeds do
			if track.IsPlaying then
				track:AdjustSpeed(speed)
			end
		end
	end)
end

local function _surfaces(target: BasePart): { BasePart }
	local list: { BasePart } = {}
	local visual = target:FindFirstChild("BreakGroupVisual")
	if visual then
		for _, child in visual:GetChildren() do
			if child:IsA("BasePart") then
				table.insert(list, child)
			end
		end
	end
	if #list == 0 then
		table.insert(list, target)
	end
	return list
end

-- Schnitt eines Strahls mit den Huell-Quadern der sichtbaren Teile (die Meshes sind nicht abfragbar).
local function _surfacePoint(from: Vector3, target: BasePart): (Vector3, Vector3, BasePart)
	local surfaces = _surfaces(target)
	local pick = surfaces[_rng:NextInteger(1, #surfaces)]
	local jitter = pick.Size
		* Vector3.new(
			_rng:NextNumber(-0.3, 0.3),
			_rng:NextNumber(-0.3, 0.3),
			_rng:NextNumber(-0.3, 0.3)
		)
	local aim = pick.CFrame:PointToWorldSpace(jitter)
	local origin = pick.CFrame:PointToObjectSpace(from)
	local dir = pick.CFrame:PointToObjectSpace(aim) - origin
	local half = pick.Size * 0.5

	local entry = 0
	local normal = Vector3.zAxis
	local axes = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
	for _, axis in axes do
		local o, d, h = origin:Dot(axis), dir:Dot(axis), half:Dot(axis)
		if math.abs(d) > 1e-4 then
			local side = if d > 0 then -1 else 1
			local t = (side * h - o) / d
			if t > entry then
				entry = t
				normal = axis * side
			end
		end
	end
	local point = from:Lerp(aim, math.clamp(entry, 0, 1))
	return point, pick.CFrame:VectorToWorldSpace(normal), pick
end

local function _crackPart(): Crack
	_crackCursor = _crackCursor % MAX_CRACK_PARTS + 1
	local existing = _cracks[_crackCursor]
	if existing and existing.part.Parent then
		return existing
	end
	local part = Instance.new("Part")
	part.Name = "CutCrack"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = CRACK_COLOR
	local crack: Crack = { part = part, owner = nil, surface = nil, offset = CFrame.identity }
	_cracks[_crackCursor] = crack
	return crack
end

local function _releaseCracks(owner: BasePart): ()
	for _, crack in _cracks do
		if crack.owner == owner then
			crack.owner = nil
			crack.surface = nil
			crack.part.Parent = nil
		end
	end
end

local function _segment(
	owner: BasePart,
	surface: BasePart,
	a: Vector3,
	b: Vector3,
	up: Vector3,
	width: number
): ()
	local length = (b - a).Magnitude
	if length < 0.05 then
		return
	end
	local crack = _crackPart()
	crack.owner = owner
	crack.surface = surface
	crack.part.Size = Vector3.new(width * 0.8, 0.05, length)
	crack.part.CFrame = CFrame.lookAt((a + b) * 0.5, b, up)
	crack.offset = surface.CFrame:ToObjectSpace(crack.part.CFrame)
	crack.part.Parent = _getFolder()
end

-- Eine Rissstufe: zwei gezackte Linien auf der getroffenen Flaeche.
local function _addCrack(
	owner: BasePart,
	surface: BasePart,
	point: Vector3,
	normal: Vector3,
	stage: number
): ()
	local side =
		normal:Cross(if math.abs(normal.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
	local up = normal:Cross(side).Unit
	local lift = point + normal * 0.06
	local reach = 0.9 + stage * 0.45
	local baseAngle = _rng:NextNumber(0, math.pi * 2)
	for i = 0, 1 do
		local angle = baseAngle + i * _rng:NextNumber(2.2, 3.6)
		local dir = side * math.cos(angle) + up * math.sin(angle)
		local bend = side * math.cos(angle + 0.9) + up * math.sin(angle + 0.9)
		local mid = lift + dir * reach
		_segment(owner, surface, lift, mid, normal, 0.24 + stage * 0.05)
		_segment(owner, surface, mid, mid + bend * reach * 0.8, normal, 0.15)
	end
end

local function _flashTarget(target: BasePart): ()
	for _, surface in _surfaces(target) do
		if surface.Transparency < 1 and surface:GetAttribute("CutFlashColor") == nil then
			local original = surface.Color
			surface:SetAttribute("CutFlashColor", original)
			surface.Color = original:Lerp(Color3.fromRGB(255, 214, 90), 0.75)
			task.delay(0.07, function()
				surface.Color = original
				surface:SetAttribute("CutFlashColor", nil)
			end)
		end
	end
end

local function _detachBurst(rig: Rig, color: Color3): ()
	rig.flash:Emit(3)
	rig.sparks:Emit(34)
	if not _lowVfx() then
		rig.chips:Emit(22)
		rig.smoke:Emit(9)
	end
	local ring = Instance.new("Part")
	ring.Name = "CutRing"
	ring.Shape = Enum.PartType.Ball
	ring.Size = Vector3.one * 1.5
	ring.Position = rig.anchor.Position
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.35
	ring.Parent = _getFolder()
	TweenService
		:Create(ring, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.one * 8,
			Transparency = 1,
		})
		:Play()
	task.delay(0.24, function()
		ring:Destroy()
	end)
end

local function _onCut(payload: Remotes.CutVfxPayload): ()
	local player = payload.cutterPlayer
	local character = if player then player.Character else nil
	if not character then
		return
	end
	local rig = _rigs[player]
	if not rig or not rig.anchor.Parent then
		rig = _createRig()
		_rigs[player] = rig
	end
	local active = rig :: Rig

	local nozzle = _nozzle(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	local from = if nozzle
		then nozzle.WorldPosition
		elseif root and root:IsA("BasePart") then root.Position
		else payload.hitPos

	local target = payload.targetPart
	local point = payload.hitPos
	local normal = (from - point)
	normal = if normal.Magnitude > 0.1 then normal.Unit else Vector3.yAxis
	local surface: BasePart? = nil
	if target and target.Parent and not payload.detached then
		-- von der Kamera aus gerechnet: Funken und Risse liegen auf der sichtbaren Seite
		local camera = Workspace.CurrentCamera
		local viewer = if camera then camera.CFrame.Position else from
		point, normal, surface = _surfacePoint(viewer, target)
	end

	local color = payload.beamColor
	active.anchor.CFrame = CFrame.lookAt(point, point + normal)
	active.outer.Color = ColorSequence.new(color)
	active.core.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.75))
	active.sparks.Color = ColorSequence.new(Color3.fromRGB(255, 240, 190), color)
	active.light.Color = color
	active.outer.Attachment0 = nozzle
	active.core.Attachment0 = nozzle
	active.outer.Enabled = nozzle ~= nil
	active.core.Enabled = nozzle ~= nil
	active.light.Enabled = true
	active.until_ = os.clock() + BEAM_HOLD
	_ensureArmAim(active, character)

	-- Funken fliegen von der Flaeche weg
	active.sparks.EmissionDirection = Enum.NormalId.Front
	active.chips.EmissionDirection = Enum.NormalId.Front

	if payload.detached then
		if target then
			_releaseCracks(target)
		end
		_detachBurst(active, color)
	else
		active.flash:Emit(1)
		active.sparks:Emit(if payload.isCrit then 20 else 11)
		if not _lowVfx() then
			active.chips:Emit(2)
		end
		if target and surface then
			_flashTarget(target)
			local stage = 0
			for index, threshold in CRACK_STAGES do
				if payload.hpRatio <= threshold then
					stage = index
				end
			end
			local shown = _stageByPart[target] or 0
			if stage > shown and not _lowVfx() then
				_stageByPart[target] = stage
				_addCrack(target, surface, point, normal, stage)
			end
		end
	end

	if player == _localPlayer then
		local now = os.clock()
		_combo = if now - _lastHit > 1.4 then 1 else _combo + 1
		_lastHit = now
		if payload.detached then
			FeedbackController.playSfx("PART_DETACH")
			FeedbackController.impactPunch(1.4)
			FeedbackController.shake(0.55, 0.26)
			_hitstop(character)
		else
			FeedbackController.playComboHitSfx(_combo)
			FeedbackController.impactPunch(if payload.isCrit then 0.45 else 0.2)
			if payload.isCrit then
				FeedbackController.playSfx("CRIT_HIT")
			end
		end
	end
end

local function _step(): ()
	local now = os.clock()
	for _, rig in _rigs do
		if rig.until_ > 0 and now > rig.until_ then
			rig.until_ = 0
			rig.outer.Enabled = false
			rig.core.Enabled = false
			rig.light.Enabled = false
			local ik = rig.ik
			if ik then
				ik.Enabled = false
			end
		end
	end
	for _, crack in _cracks do
		local surface = crack.surface
		local owner = crack.owner
		if owner and surface then
			if not owner.Parent or not surface.Parent or owner:GetAttribute("Detached") == true then
				_releaseCracks(owner)
			else
				crack.part.CFrame = surface.CFrame * crack.offset
			end
		end
	end
end

-- Beute leuchtet in ihrer Seltenheitsfarbe: eine duenne Lichtsaeule je Teil.
local MAX_PILLARS = 12
local _pillars = 0

local function _decorateDrop(drop: Instance): ()
	if not drop:IsA("BasePart") or _pillars >= MAX_PILLARS or _lowVfx() then
		return
	end
	local color = drop:GetAttribute("LootColor")
	if typeof(color) ~= "Color3" then
		return
	end
	_pillars += 1
	local foot = Instance.new("Attachment")
	foot.Name = "LootFoot"
	foot.Parent = drop
	local top = Instance.new("Attachment")
	top.Name = "LootTop"
	top.Parent = drop
	local beam = Instance.new("Beam")
	beam.Attachment0 = foot
	beam.Attachment1 = top
	beam.Color = ColorSequence.new(color)
	beam.Width0 = 1.5
	beam.Width1 = 0.2
	beam.LightEmission = 0.8
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Transparency = NumberSequence.new(0.25, 1)
	beam.Parent = drop
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		-- Saeule steht immer senkrecht, auch wenn das Teil rollt
		foot.WorldPosition = drop.Position
		top.WorldPosition = drop.Position + Vector3.new(0, 7, 0)
	end)
	drop.Destroying:Once(function()
		connection:Disconnect()
		_pillars -= 1
	end)
end

local function _watchDrops(folder: Instance): ()
	for _, child in folder:GetChildren() do
		_decorateDrop(child)
	end
	folder.ChildAdded:Connect(function(child: Instance)
		task.defer(_decorateDrop, child)
	end)
end

function CutFeelController.init(): ()
	if not FeatureFlags.NEW_CUT then
		return
	end
	Remotes.get("CutVfx").OnClientEvent:Connect(_onCut)
	RunService.RenderStepped:Connect(_step)
	local drops = Workspace:FindFirstChild("WorldDrops")
	if drops then
		_watchDrops(drops)
	else
		local waiting: RBXScriptConnection
		waiting = Workspace.ChildAdded:Connect(function(child: Instance)
			if child.Name == "WorldDrops" then
				waiting:Disconnect()
				_watchDrops(child)
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		local rig = _rigs[player]
		if rig then
			rig.anchor:Destroy()
			_rigs[player] = nil
		end
	end)
end

return CutFeelController
