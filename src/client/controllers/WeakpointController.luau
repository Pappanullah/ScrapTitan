--!strict
-- Schwachstellen des Titans sichtbar machen (Referenz REF_BOSS_092 "hier schneiden"):
-- pulsierende Kugel, Ring und Pfeil (3D-Teile, Schweissnaht am Teil) ueber jedem Teil mit IsCritWeakpoint (gold) oder IsTitanCore (tuerkis),
-- auch durch den Koerper hindurch. Hoechstens 4 Markierungen; mit LowVfxMode ohne Pulsieren.
-- Gezeichnet aus Teilen, keine Glyphen (BillboardGui zeichnet im Spiel nicht zuverlaessig). Suche nur alle 1,0 s, nie im Heartbeat.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))

local WeakpointController = {}

local MAX_MARKS = 4
local SCAN_SECONDS = 1.0

type Mark = {
	folder: Model,
	tweens: { Tween },
	highlight: Highlight?,
	core: boolean,
}

local _player = Players.LocalPlayer
local _marks: { [BasePart]: Mark } = {}
local _count = 0
local _running = false

local function _isLowVfx(): boolean
	return _player:GetAttribute("LowVfxMode") == true
		or Workspace:GetAttribute("LowVfxMode") == true
end

local function _drop(part: BasePart): ()
	local mark = _marks[part]
	if not mark then
		return
	end
	for _, tween in mark.tweens do
		tween:Cancel()
	end
	if mark.highlight and mark.highlight.Parent then
		mark.highlight.FillTransparency = 0.82
		mark.highlight.OutlineTransparency = 1
	end
	mark.folder:Destroy()
	_marks[part] = nil
	_count -= 1
end

local function _pulse(
	target: Instance,
	info: TweenInfo,
	goal: { [string]: any },
	tweens: { Tween }
): ()
	local tween = TweenService:Create(target, info, goal)
	tween:Play()
	table.insert(tweens, tween)
end

-- Teil des Markers: unverankert, masselos, ohne Kollision, per Schweissnaht am Titan-Teil (Gesetz Anhaenge)
local function _piece(
	parent: Instance,
	anchorPart: BasePart,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3
): Part
	local piece = Instance.new("Part")
	piece.Name = name
	piece.Size = size
	piece.Color = color
	piece.Material = Enum.Material.Neon
	piece.Massless = true
	piece.CanCollide = false
	piece.CanQuery = false
	piece.CanTouch = false
	piece.CastShadow = false
	piece.Anchored = false
	piece:SetAttribute("KeepColor", true)
	piece.CFrame = anchorPart.CFrame * offset
	piece.Parent = parent
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = anchorPart
	weld.Part1 = piece
	weld.Parent = piece
	return piece
end

local function _make(part: BasePart, core: boolean): ()
	local color = if core then UiTheme.COLORS.ACCENT_CYAN else UiTheme.COLORS.ACCENT_GOLD
	local model = Instance.new("Model")
	model.Name = "WeakpointMark"
	model.Parent = part
	local span = math.clamp(math.max(part.Size.X, part.Size.Y, part.Size.Z), 3, 10)

	-- leuchtende Kugel um das Teil
	local glow = _piece(model, part, "Glow", Vector3.one * span * 1.5, CFrame.new(), color)
	glow.Shape = Enum.PartType.Ball
	glow.Transparency = 0.62
	-- Scheibe (Halo) waagerecht um die Mitte
	local ring = _piece(
		model,
		part,
		"Ring",
		Vector3.new(0.5, span * 2.2, span * 2.2),
		CFrame.Angles(0, 0, math.rad(90)),
		color
	)
	ring.Shape = Enum.PartType.Cylinder
	ring.Transparency = 0.45
	-- Pfeil: Schaft und Spitze (gedrehter Wuerfel) ueber dem Teil, Spitze nach unten
	local up = span * 0.9 + 3
	local shaft =
		_piece(model, part, "Shaft", Vector3.new(0.9, 3.2, 0.9), CFrame.new(0, up + 2.8, 0), color)
	local head = _piece(
		model,
		part,
		"Head",
		Vector3.new(2.6, 2.6, 2.6),
		CFrame.new(0, up, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45)),
		color
	)

	local tweens: { Tween } = {}
	local highlight = part:FindFirstChildOfClass("Highlight")
	if highlight then
		highlight.FillColor = color
		highlight.OutlineColor = color
		highlight.FillTransparency = 0.45
		highlight.OutlineTransparency = 0.15
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	end
	if not _isLowVfx() then
		local info =
			TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
		_pulse(glow, info, { Size = Vector3.one * span * 2.0, Transparency = 0.85 }, tweens)
		_pulse(ring, info, { Size = Vector3.new(0.5, span * 2.8, span * 2.8) }, tweens)
		_pulse(head, info, { Transparency = 0.5 }, tweens)
		_pulse(shaft, info, { Transparency = 0.5 }, tweens)
		if highlight then
			_pulse(highlight, info, { FillTransparency = 0.8 }, tweens)
		end
	end
	_marks[part] = { folder = model, tweens = tweens, highlight = highlight, core = core }
	_count += 1
end

local function _scan(): ()
	local titan = Workspace:FindFirstChild("ActiveTitan")
	local wanted: { [BasePart]: boolean } = {}
	if titan and titan:IsA("Model") then
		for _, desc in titan:GetDescendants() do
			if desc:IsA("BasePart") then
				local core = desc:GetAttribute("IsTitanCore") == true
				if core or desc:GetAttribute("IsCritWeakpoint") == true then
					wanted[desc] = core
				end
			end
		end
	end
	for part in _marks do
		if wanted[part] == nil or not part:IsDescendantOf(Workspace) then
			_drop(part)
		end
	end
	for part, core in wanted do
		if _count >= MAX_MARKS then
			break
		end
		if not _marks[part] then
			_make(part, core)
		end
	end
end

function WeakpointController.init(): ()
	if _running then
		return
	end
	_running = true
	task.spawn(function()
		while _running do
			_scan()
			task.wait(SCAN_SECONDS)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		if player == _player then
			_running = false
			for part in table.clone(_marks) do
				_drop(part)
			end
		end
	end)
end

return WeakpointController
