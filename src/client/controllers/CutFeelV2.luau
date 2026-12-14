--!strict
-- CUT_V2: alles, was man beim Zerlegen zusaetzlich sieht. Schwachlinie mit Punkten, Hitze,
-- Kombo, goldene Krit-Zahl, Zeitlupen-Stoss und Beuteflug. Entscheidet nichts: alle Werte
-- kommen vom Server (Remote CutV2State, Attribut CutSpot).

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))

local CutFeelV2 = {}

local RULES = TitanConfig.CUT_V2
local COLORS = UiTheme.COLORS

local MAX_SPOTS = 4
local MAX_SHARDS = 24
local MAX_NUMBERS = 4
local MAX_SLASHES = 4
local SHARDS_PER_BREAK = 8
local SHARD_HOVER = 0.45 -- so lange schweben die Stuecke (Zeitlupe)
local SHARD_FLY = 0.45
local LOCK_SECONDS = 2.5
local DEFAULT_FOV = 70
local SLOWMO_FOV = 63

type Marker = {
	attachment: Attachment,
	gui: BillboardGui,
	button: TextButton,
	dot: Frame,
	stroke: UIStroke,
}

type Shard = {
	part: Part,
	active: boolean,
	born: number,
	from: Vector3,
	apex: Vector3,
	spin: Vector3,
	index: number,
}

type NumberPop = {
	attachment: Attachment,
	gui: BillboardGui,
	label: TextLabel,
	token: number,
}

local _localPlayer = Players.LocalPlayer
local _rng = Random.new()

local _target: BasePart? = nil
local _surface: BasePart? = nil
local _face = Vector3.zero -- Normale der gewaehlten Flaeche, im Raum des Teils
local _count = 0
local _active = 0
local _aim: number? = nil
local _lockPart: BasePart? = nil
local _lockSpot = 0
local _lockUntil = 0
local _pressInput: InputObject? = nil
local _onHold: ((boolean) -> ())? = nil

local _heat = 0
local _heatAt = 0
local _jamUntil = 0
local _combo = 0
local _comboUntil = 0

local _markers: { Marker } = {}
local _lines: { Beam } = {}
local _shards: { Shard } = {}
local _shardCursor = 0
local _numbers: { NumberPop } = {}
local _numberCursor = 0

local _folder: Folder
local _heatPanel: Frame
local _heatFill: Frame
local _heatText: TextLabel
local _heatStroke: UIStroke
local _comboPanel: Frame
local _comboText: TextLabel
local _comboTime: Frame
local _comboCaption: TextLabel
local _comboPop: UIScale
local _flash: ColorCorrectionEffect? = nil

local function _lowVfx(): boolean
	return _localPlayer:GetAttribute("LowVfxMode") == true
end

local function _round(parent: GuiObject, radius: UDim): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius
	corner.Parent = parent
end

local function _outline(parent: GuiObject, color: Color3, thickness: number): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function _text(parent: Instance, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextSize = size
	label.TextColor3 = color
	label.TextStrokeColor3 = COLORS.OUTLINE
	label.TextStrokeTransparency = 0
	label.Text = ""
	label.Parent = parent
	return label
end

local function _frame(parent: Instance, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

-- Schwachpunkte -------------------------------------------------------------

local function _createMarker(playerGui: Instance, index: number): Marker
	local attachment = Instance.new("Attachment")
	attachment.Name = "CutSpot" .. tostring(index)
	attachment.Parent = Workspace.Terrain

	local gui = Instance.new("BillboardGui")
	gui.Name = "CutSpotGui" .. tostring(index)
	gui.Adornee = attachment
	gui.Size = UDim2.fromOffset(64, 64) -- daumengross, sichtbar ist nur der Punkt
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	gui.Active = true
	gui.Enabled = false
	gui.Parent = playerGui

	local button = Instance.new("TextButton")
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundTransparency = 1
	button.Text = ""
	button.AutoButtonColor = false
	button.Parent = gui

	local dot = _frame(button, COLORS.ACCENT_GOLD)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(14, 14)
	_round(dot, UDim.new(1, 0))
	local stroke = _outline(dot, COLORS.OUTLINE, 2)

	button.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType ~= Enum.UserInputType.Touch
			and input.UserInputType ~= Enum.UserInputType.MouseButton1
		then
			return
		end
		if index ~= _active or not _target then
			return
		end
		_pressInput = input
		_lockPart = _target
		_lockSpot = index
		_lockUntil = os.clock() + LOCK_SECONDS
		if _onHold then
			_onHold(true)
		end
	end)

	return { attachment = attachment, gui = gui, button = button, dot = dot, stroke = stroke }
end

local function _createSpots(playerGui: Instance): ()
	for index = 1, MAX_SPOTS do
		_markers[index] = _createMarker(playerGui, index)
	end
	for index = 1, MAX_SPOTS - 1 do
		local beam = Instance.new("Beam")
		beam.Name = "CutLine"
		beam.Attachment0 = _markers[index].attachment
		beam.Attachment1 = _markers[index + 1].attachment
		beam.Color = ColorSequence.new(COLORS.ACCENT_GOLD)
		beam.Width0 = 0.22
		beam.Width1 = 0.22
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.ZOffset = 1
		beam.Transparency = NumberSequence.new(0.2)
		beam.Enabled = false
		beam.Parent = Workspace.Terrain
		_lines[index] = beam
	end
end

local function _hideSpots(): ()
	for _, marker in _markers do
		marker.gui.Enabled = false
	end
	for _, beam in _lines do
		beam.Enabled = false
	end
	_count = 0
	_active = 0
	_aim = nil
end

local function _largestSurface(target: BasePart): BasePart
	local best = target
	local bestSize = 0
	local visual = target:FindFirstChild("BreakGroupVisual")
	if visual then
		for _, child in visual:GetChildren() do
			if child:IsA("BasePart") and child.Transparency < 1 then
				local size = child.Size.Magnitude
				if size > bestSize then
					best = child
					bestSize = size
				end
			end
		end
	end
	return best
end

local AXES = {
	Vector3.xAxis,
	-Vector3.xAxis,
	Vector3.yAxis,
	-Vector3.yAxis,
	Vector3.zAxis,
	-Vector3.zAxis,
}

-- Die Punkte liegen auf der Flaeche, die zur Kamera zeigt, als Zickzack-Linie.
local function _placeSpots(surface: BasePart, camera: Camera): ()
	local cf = surface.CFrame
	local size = surface.Size
	local toCamera = cf:PointToObjectSpace(camera.CFrame.Position)
	toCamera = if toCamera.Magnitude > 0.1 then toCamera.Unit else Vector3.zAxis

	if _face == Vector3.zero or _face:Dot(toCamera) < 0.3 then
		local bestScore = -math.huge
		for _, axis in AXES do
			-- Oberseite und Unterseite nur, wenn man wirklich drauf schaut
			local score = axis:Dot(toCamera) * (if axis.Y ~= 0 then 0.7 else 1)
			if score > bestScore then
				bestScore = score
				_face = axis
			end
		end
	end

	local u = if _face.X ~= 0 then Vector3.zAxis else Vector3.xAxis
	local v = if _face.Y ~= 0 then Vector3.zAxis else Vector3.yAxis
	local lengthU = math.abs(size:Dot(u))
	local lengthV = math.abs(size:Dot(v))
	if lengthV > lengthU then
		u, v = v, u
		lengthU, lengthV = lengthV, lengthU
	end
	local lift = _face * (math.abs(size:Dot(_face)) * 0.5 + 0.2)

	for index = 1, _count do
		local along = (index - 1) / (_count - 1) - 0.5
		local zig = if index % 2 == 0 then 0.22 else -0.22
		local localPos = lift + u * (along * lengthU * 0.8) + v * (zig * lengthV)
		_markers[index].attachment.WorldPosition = cf:PointToWorldSpace(localPos)
	end
end

local function _spotSwitched(marker: Marker): ()
	local ring = _frame(marker.button, COLORS.TEXT_MAIN)
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromOffset(20, 20)
	ring.BackgroundTransparency = 1
	_round(ring, UDim.new(1, 0))
	local stroke = _outline(ring, COLORS.TEXT_MAIN, 4)
	local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ring, info, { Size = UDim2.fromOffset(64, 64) }):Play()
	TweenService:Create(stroke, info, { Transparency = 1 }):Play()
	task.delay(0.32, function()
		ring:Destroy()
	end)
end

-- Zielhilfe: Fadenkreuz (Bildmitte) oder Mauszeiger nahe am Punkt genuegt.
local function _findAim(camera: Camera, now: number): number?
	local viewport = camera.ViewportSize
	local radius = math.max(26, viewport.Y * 0.065)
	local cursors = { viewport * 0.5 }
	if UserInputService.MouseEnabled then
		local mouse = UserInputService:GetMouseLocation()
		table.insert(cursors, mouse)
	end

	local function distance(index: number): number
		local point = camera:WorldToViewportPoint(_markers[index].attachment.WorldPosition)
		if point.Z <= 0 then
			return math.huge
		end
		local best = math.huge
		for _, cursor in cursors do
			best = math.min(best, (Vector2.new(point.X, point.Y) - cursor).Magnitude)
		end
		return best
	end

	if
		_lockPart == _target
		and (now < _lockUntil or _pressInput ~= nil)
		and _lockSpot <= _count
	then
		return _lockSpot
	end
	if _active > 0 and distance(_active) <= radius * 1.3 then
		return _active
	end
	for index = 1, _count do
		if distance(index) <= radius then
			return index
		end
	end
	return nil
end

local function _updateSpots(now: number): ()
	local camera = Workspace.CurrentCamera
	local target = _target
	if not camera or not target or not target.Parent then
		if _count > 0 then
			_hideSpots()
		end
		return
	end
	local isPart = target:GetAttribute("IsBreakGroup") == true
		or (
			target:GetAttribute("IsTitanCore") == true
			and target:GetAttribute("CoreLocked") ~= true
		)
	if not isPart then
		if _count > 0 then
			_hideSpots()
		end
		return
	end

	local surface = _surface
	if not surface or not surface.Parent then
		surface = _largestSurface(target)
		_surface = surface
	end
	local count = TitanConfig.getWeakSpotCount(target.Size)
	if count ~= _count then
		_hideSpots()
		_count = count
	end
	_placeSpots(surface :: BasePart, camera)

	local attr = target:GetAttribute("CutSpot")
	local active = if type(attr) == "number" then math.clamp(attr, 1, _count) else 1
	if active ~= _active then
		if _active ~= 0 then
			_spotSwitched(_markers[active])
		end
		_active = active
	end
	_aim = _findAim(camera, now)

	local pulse = 1 + 0.14 * math.sin(now * 9)
	for index, marker in _markers do
		marker.gui.Enabled = index <= _count
		local isActive = index == _active
		local onIt = isActive and _aim == index
		local size = if isActive then 26 * pulse else 11
		marker.dot.Size = UDim2.fromOffset(size, size)
		marker.dot.BackgroundColor3 = if onIt
			then COLORS.TEXT_MAIN
			elseif isActive then COLORS.ACCENT_GOLD
			else COLORS.ACCENT_AMBER
		marker.dot.BackgroundTransparency = if isActive then 0 else 0.35
		marker.stroke.Color = if onIt then COLORS.ACCENT_GOLD else COLORS.OUTLINE
		marker.stroke.Thickness = if isActive then 4 else 2
		marker.button.Interactable = isActive
	end
	for index, beam in _lines do
		beam.Enabled = index < _count
	end
end

-- Hitze und Kombo -----------------------------------------------------------

-- Die ersten Male steht in der Leiste, wozu der goldene Bereich gut ist
local HEAT_HINT_SHOWS = 4
local _heatShows = 0

local function _createHud(playerGui: Instance): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "ScrapTitanCutV2Gui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 4

	local heat = _frame(gui, COLORS.BG_DARK)
	heat.Name = "Heat"
	heat.AnchorPoint = Vector2.new(1, 1)
	-- direkt ueber dem Schneide-Knopf, damit die Beute-Meldung in der Mitte frei bleibt
	-- am Handy sitzt der Knopf hoeher (ueber dem Sprungknopf)
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	heat.Size = UDim2.fromOffset(172, 24)
	-- der Schneide-Knopf waechst mit dem HUD und sitzt je nach Geraet anders hoch: mitziehen
	local heatScale = Instance.new("UIScale")
	heatScale.Parent = heat
	local camera = workspace.CurrentCamera
	local function place(): ()
		local view = camera.ViewportSize
		local grow = math.clamp(view.Y / 720, 1, 1.5)
		local up = if not touch then 96 elseif math.min(view.X, view.Y) > 500 then 298 else 178
		heatScale.Scale = grow
		heat.Position = UDim2.new(1, -12 * grow, 1, -up * grow)
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
	place()
	heat.Visible = false
	_round(heat, UDim.new(0, 8))
	local heatStroke = _outline(heat, COLORS.OUTLINE, 2)

	local gold = _frame(heat, COLORS.ACCENT_GOLD)
	gold.Position = UDim2.fromScale(RULES.GOLD_MIN / 100, 0)
	gold.Size = UDim2.fromScale((RULES.GOLD_MAX - RULES.GOLD_MIN) / 100, 1)
	gold.BackgroundTransparency = 0.45

	local fill = _frame(heat, COLORS.ACCENT_AMBER)
	fill.Size = UDim2.fromScale(0, 1)
	fill.ZIndex = 2
	fill.BackgroundTransparency = 0.1
	_round(fill, UDim.new(0, 8))

	local heatText = _text(heat, 15, COLORS.TEXT_MAIN)
	heatText.ZIndex = 3

	local combo = _frame(gui, COLORS.BG_DARK)
	combo.Name = "Combo"
	combo.AnchorPoint = Vector2.new(1, 0.5)
	-- am Handy ganz an den Rand unter das Bonus-Feld: links davon lag sie auf den Kampf-Bannern
	combo.Position = UDim2.new(1, if touch then -4 else -20, if touch then 0.25 else 0.4, 0)
	combo.Size = UDim2.fromOffset(130, 82)
	combo.BackgroundTransparency = 1
	combo.Visible = false
	local pop = Instance.new("UIScale")
	pop.Parent = combo

	local comboText = _text(combo, 58, COLORS.ACCENT_GOLD)
	comboText.Size = UDim2.new(1, 0, 0, 56)
	local caption = _text(combo, 18, COLORS.TEXT_MAIN)
	caption.Position = UDim2.fromOffset(0, 52)
	caption.Size = UDim2.new(1, 0, 0, 20)
	caption.Text = "KOMBO"
	_comboCaption = caption
	local time = _frame(combo, COLORS.ACCENT_GOLD)
	time.AnchorPoint = Vector2.new(0.5, 0)
	time.Position = UDim2.new(0.5, 0, 0, 76)
	time.Size = UDim2.fromOffset(100, 6)
	_round(time, UDim.new(1, 0))

	gui.Parent = playerGui
	_heatPanel = heat
	_heatFill = fill
	_heatText = heatText
	_heatStroke = heatStroke
	_comboPanel = combo
	_comboText = comboText
	_comboTime = time
	_comboPop = pop
end

local function _updateHud(now: number): ()
	local jammed = now < _jamUntil
	local heat = if jammed
		then 100
		else math.max(0, _heat - RULES.HEAT_COOL_PER_SEC * math.max(0, now - _heatAt))
	local showHeat = heat > 0.5
	if showHeat and not _heatPanel.Visible then
		_heatShows += 1
	end
	_heatPanel.Visible = showHeat and not UiTheme.isWindowOpen()
	_heatFill.Size = UDim2.fromScale(math.clamp(heat / 100, 0, 1), 1)
	local gold = not jammed and heat >= RULES.GOLD_MIN and heat <= RULES.GOLD_MAX
	if jammed then
		_heatFill.BackgroundColor3 = COLORS.ACCENT_DANGER
		_heatStroke.Color = COLORS.ACCENT_DANGER
		_heatText.Text = "ZU HEISS!"
	elseif gold then
		_heatFill.BackgroundColor3 = COLORS.ACCENT_GOLD
		_heatStroke.Color = COLORS.TEXT_MAIN
		_heatText.Text = "SUPER! +30%"
	else
		_heatFill.BackgroundColor3 = if heat > RULES.GOLD_MAX
			then COLORS.ACCENT_DANGER
			else COLORS.ACCENT_AMBER
		_heatStroke.Color = COLORS.OUTLINE
		-- zu heiss: sagen, was zu tun ist, statt nur die Farbe zu wechseln
		_heatText.Text = if heat > RULES.GOLD_MAX
			then "LOSLASSEN!"
			elseif _heatShows <= HEAT_HINT_SHOWS then "TRIFF DAS GOLD!"
			else "HITZE"
	end

	local left = _comboUntil - now
	_comboPanel.Visible = left > 0 and _combo >= 2 and not UiTheme.isWindowOpen()
	if _comboPanel.Visible then
		_comboTime.Size = UDim2.fromOffset(100 * math.clamp(left / RULES.COMBO_WINDOW, 0, 1), 6)
	end
end

-- Zahlen am Treffer ---------------------------------------------------------

local function _createNumbers(playerGui: Instance): ()
	for index = 1, MAX_NUMBERS do
		local attachment = Instance.new("Attachment")
		attachment.Name = "CutNumber"
		attachment.Parent = Workspace.Terrain
		local gui = Instance.new("BillboardGui")
		gui.Name = "CutNumberGui"
		gui.Adornee = attachment
		gui.AlwaysOnTop = true
		gui.LightInfluence = 0
		gui.ResetOnSpawn = false
		gui.Enabled = false
		gui.Parent = playerGui
		local label = _text(gui, 30, COLORS.ACCENT_GOLD)
		label.TextScaled = true
		_numbers[index] = { attachment = attachment, gui = gui, label = label, token = 0 }
	end
end

local function _popNumber(position: Vector3, text: string, width: number, color: Color3): ()
	if _localPlayer:GetAttribute("HideDamageNumbers") == true then
		return
	end
	_numberCursor = _numberCursor % MAX_NUMBERS + 1
	local entry = _numbers[_numberCursor]
	entry.token += 1
	local token = entry.token
	entry.attachment.WorldPosition = position + Vector3.new(_rng:NextNumber(-1, 1), 1.5, 0)
	entry.label.Text = text
	entry.label.TextColor3 = color
	entry.gui.StudsOffset = Vector3.zero
	entry.gui.Size = UDim2.fromOffset(width * 0.4, width * 0.14)
	entry.gui.Enabled = true
	TweenService:Create(
		entry.gui,
		TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Size = UDim2.fromOffset(width, width * 0.35) }
	):Play()
	TweenService:Create(
		entry.gui,
		TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ StudsOffset = Vector3.new(0, 3.5, 0) }
	):Play()
	task.delay(0.85, function()
		if entry.token == token then
			entry.gui.Enabled = false
		end
	end)
end

-- Beutestuecke ---------------------------------------------------------------

local function _createShard(): Shard
	local part = Instance.new("Part")
	part.Name = "CutShard"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Metal
	return {
		part = part,
		active = false,
		born = 0,
		from = Vector3.zero,
		apex = Vector3.zero,
		spin = Vector3.zero,
		index = 0,
	}
end

local _slashes: { { anchor: Attachment, bar: Frame } } = {}
local _slashCursor = 0

-- Heller Schnitt-Strich genau an der Trefferstelle, damit jeder Schlag sichtbar ist
local function _slash(position: Vector3, crit: boolean): ()
	local playerGui = _localPlayer:FindFirstChildOfClass("PlayerGui")
	if _lowVfx() or not playerGui then
		return
	end
	_slashCursor = _slashCursor % MAX_SLASHES + 1
	local slash = _slashes[_slashCursor]
	if not slash or not slash.bar:IsDescendantOf(playerGui) then
		local anchor = Instance.new("Attachment")
		anchor.Name = "CutSlashAnchor"
		anchor.Parent = Workspace.Terrain
		local gui = Instance.new("BillboardGui")
		gui.Name = "CutSlash"
		gui.Adornee = anchor
		gui.Size = UDim2.fromScale(9, 9)
		gui.AlwaysOnTop = true
		gui.LightInfluence = 0
		gui.ResetOnSpawn = false
		gui.Parent = playerGui
		local bar = _frame(gui, Color3.new(1, 1, 1))
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		_round(bar, UDim.new(1, 0))
		_outline(bar, COLORS.ACCENT_GOLD, 3)
		slash = { anchor = anchor, bar = bar }
		_slashes[_slashCursor] = slash
	end
	slash.anchor.WorldPosition = position
	local bar = slash.bar
	local stroke = bar:FindFirstChildOfClass("UIStroke")
	bar.Rotation = (if _slashCursor % 2 == 0 then 35 else -35) + _rng:NextNumber(-12, 12)
	bar.Size = UDim2.fromScale(0.2, 0.09)
	bar.BackgroundTransparency = 0
	local out = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(bar, out, {
		Size = UDim2.fromScale(if crit then 1 else 0.75, 0.01),
		BackgroundTransparency = 1,
	}):Play()
	if stroke then
		stroke.Transparency = 0
		TweenService:Create(stroke, out, { Transparency = 1 }):Play()
	end
end

local function _burst(position: Vector3, color: Color3, now: number, amount: number): ()
	local count = if _lowVfx() then math.min(amount, 4) else amount
	for index = 1, count do
		_shardCursor = _shardCursor % MAX_SHARDS + 1
		local shard = _shards[_shardCursor]
		if not shard then
			shard = _createShard()
			_shards[_shardCursor] = shard
		end
		local angle = index / count * math.pi * 2
		shard.active = true
		shard.born = now + (index - 1) * 0.03
		shard.from = position
		shard.apex = position
			+ Vector3.new(
				math.cos(angle) * _rng:NextNumber(2.5, 5),
				_rng:NextNumber(1.5, 5),
				math.sin(angle) * _rng:NextNumber(2.5, 5)
			)
		shard.spin =
			Vector3.new(_rng:NextNumber(-4, 4), _rng:NextNumber(-4, 4), _rng:NextNumber(-4, 4))
		shard.index = index
		local gold = index % 3 == 0
		shard.part.Size = Vector3.new(
			_rng:NextNumber(0.6, 1.1),
			_rng:NextNumber(0.35, 0.6),
			_rng:NextNumber(0.6, 1.1)
		)
		shard.part.Color = if gold then COLORS.ACCENT_GOLD else color
		shard.part.Material = if gold then Enum.Material.Neon else Enum.Material.Metal
		shard.part.CFrame = CFrame.new(position)
		shard.part.Parent = _folder
	end
end

local function _updateShards(now: number): ()
	local character = _localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local goal = if root and root:IsA("BasePart") then root.Position else nil
	for _, shard in _shards do
		if not shard.active then
			continue
		end
		local age = now - shard.born
		if age >= SHARD_HOVER + SHARD_FLY or not goal then
			shard.active = false
			shard.part.Parent = nil
			FeedbackController.playOrbPickupChime(shard.index)
			continue
		end
		local position: Vector3
		if age < SHARD_HOVER then
			local t = math.clamp(age / SHARD_HOVER, 0, 1)
			position = shard.from:Lerp(shard.apex, 1 - (1 - t) ^ 3)
		else
			local t = (age - SHARD_HOVER) / SHARD_FLY
			position = shard.apex:Lerp(goal, t * t)
		end
		local spin = shard.spin * math.max(0, age)
		shard.part.CFrame = CFrame.new(position) * CFrame.Angles(spin.X, spin.Y, spin.Z)
	end
end

-- Abtrennen ------------------------------------------------------------------

-- Zeitlupen-Anmutung: nach dem Schlag (CutFeelController) zieht das Bild langsam heran.
local function _slowMotion(): ()
	local effect = _flash
	if effect and not _lowVfx() then
		effect.Enabled = true
		effect.Brightness = 0.12
		effect.Contrast = 0.2
		effect.Saturation = -0.45
		local back = TweenService:Create(
			effect,
			TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Brightness = 0, Contrast = 0, Saturation = 0 }
		)
		back.Completed:Once(function(state: Enum.PlaybackState)
			if state == Enum.PlaybackState.Completed then
				effect.Enabled = false
			end
		end)
		back:Play()
	end

	if _localPlayer:GetAttribute("DisableCameraShake") == true then
		return
	end
	FeedbackController.shake(0.8, 0.3)
	task.delay(0.24, function()
		local camera = Workspace.CurrentCamera
		if not camera or _localPlayer:GetAttribute("DisableCameraShake") == true then
			return
		end
		TweenService:Create(
			camera,
			TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ FieldOfView = SLOWMO_FOV }
		):Play()
		task.delay(0.3, function()
			TweenService:Create(
				camera,
				TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ FieldOfView = DEFAULT_FOV }
			):Play()
		end)
	end)
end

local function _onState(payload: Remotes.CutV2Payload): ()
	local now = os.clock()
	_combo = payload.combo
	_comboUntil = now + RULES.COMBO_WINDOW
	if payload.jamRemaining > 0 then
		_jamUntil = now + payload.jamRemaining
		_heat = RULES.HEAT_AFTER_JAM
		_heatAt = _jamUntil
		FeedbackController.playSfx("CRIT_HIT")
	else
		_heat = payload.heat
		_heatAt = now
	end

	_comboText.Text = "x" .. tostring(payload.combo)
	-- sagt, was die Kombo bringt
	local comboBonus = math.floor((payload.combo - 1) * RULES.COMBO_DAMAGE_STEP * 100 + 0.5)
	-- kleine Zahlen sagen nichts, erst ab 10% lohnt sich die Angabe
	_comboCaption.Text = if comboBonus >= 10
		then string.format("+%d%% STÄRKER", comboBonus)
		else "SERIE!"
	_comboText.TextColor3 = if payload.combo >= RULES.COMBO_MAX
		then COLORS.ACCENT_MAGENTA
		else COLORS.ACCENT_GOLD
	_comboPop.Scale = 1.3
	TweenService:Create(
		_comboPop,
		TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = 1 }
	):Play()

	if payload.crit then
		_popNumber(payload.position, "SUPER " .. tostring(payload.amount), 280, COLORS.ACCENT_GOLD)
	elseif payload.weakHit then
		_popNumber(payload.position + Vector3.yAxis * 2, "x2", 110, COLORS.ACCENT_CYAN)
	end

	if payload.jamRemaining <= 0 then
		_slash(payload.position, payload.crit)
		if not payload.detached then
			_burst(payload.position, payload.color, now, 2)
		end
	end

	if payload.detached then
		_lockPart = nil
		_burst(payload.position, payload.color, now, SHARDS_PER_BREAK)
		_slowMotion()
	end
end

-- Schnittstelle fuer den CutterController ------------------------------------

function CutFeelV2.setTarget(target: BasePart?): ()
	if target == _target then
		return
	end
	_target = target
	_surface = nil
	_face = Vector3.zero
	_hideSpots()
end

-- Punkt, auf den gerade gezielt wird (nil = daneben). Der Server prueft ihn.
function CutFeelV2.getAimSpot(): number?
	return _aim
end

function CutFeelV2.getLockedTarget(): BasePart?
	local part = _lockPart
	if part and part.Parent and (_pressInput ~= nil or os.clock() < _lockUntil) then
		return part
	end
	return nil
end

function CutFeelV2.isJammed(): boolean
	return os.clock() < _jamUntil
end

function CutFeelV2.init(onHold: (boolean) -> ()): ()
	-- Kamera etwas weiter weg: sonst fuellen Titan und Figur das ganze Bild
	_localPlayer.CameraMaxZoomDistance = 48
	_localPlayer.CameraMinZoomDistance = 17
	if not FeatureFlags.CUT_V2 then
		return
	end
	_onHold = onHold

	local folder = Instance.new("Folder")
	folder.Name = "CutFeelV2"
	folder.Parent = Workspace
	_folder = folder

	local flash = Instance.new("ColorCorrectionEffect")
	flash.Name = "CutSlowMotion"
	flash.Enabled = false
	flash.Parent = Lighting
	_flash = flash

	local playerGui = _localPlayer:WaitForChild("PlayerGui")
	_createSpots(playerGui)
	_createNumbers(playerGui)
	_createHud(playerGui)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		local press = _pressInput
		local mouse = Enum.UserInputType.MouseButton1
		if
			press
			and (input == press or (press.UserInputType == mouse and input.UserInputType == mouse))
		then
			_pressInput = nil
			if _onHold then
				_onHold(false)
			end
		end
	end)
	Remotes.get("CutV2State").OnClientEvent:Connect(_onState)
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		_updateSpots(now)
		_updateHud(now)
		_updateShards(now)
	end)
end

return CutFeelV2
