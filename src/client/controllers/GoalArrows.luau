--!strict

-- Dicke Pfeile am Boden, die zum naechsten Ziel laufen: verstaendlich ohne Lesen.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local GoalArrows = {}

local MAX_ARROWS = 10
local SPACING = 6
local START = 5
local STOP_BEFORE = 6
local FLOW = 9

type Arrow = { left: Part, right: Part }

local _folder: Folder? = nil
local _arrows: { Arrow } = {}
local _floor = 0

local function _part(parent: Instance): Part
	local p = Instance.new("Part")
	p.Size = Vector3.new(1.1, 0.2, 3.6)
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function _ensure(): Folder
	local folder = _folder
	if folder then
		return folder
	end
	local made = Instance.new("Folder")
	made.Name = "GoalArrows"
	for _ = 1, MAX_ARROWS do
		table.insert(_arrows, { left = _part(made), right = _part(made) })
	end
	_folder = made
	return made
end

-- Boden unter der Figur; in der Luft bleibt der letzte Wert
local function _floorUnder(position: Vector3): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { _ensure() }
	local character = Players.LocalPlayer.Character
	if character then
		table.insert(ignore, character)
	end
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(position, Vector3.new(0, -8, 0), params)
	if hit then
		_floor = hit.Position.Y
	end
	return _floor
end

function GoalArrows.hide(): ()
	local folder = _folder
	if folder then
		folder.Parent = nil
	end
end

function GoalArrows.show(from: Vector3, to: Vector3, _color: Color3, now: number): ()
	local folder = _ensure()
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local distance = flat.Magnitude
	if distance < START + STOP_BEFORE then
		folder.Parent = nil
		return
	end
	folder.Parent = Workspace
	local direction = flat.Unit
	local y = _floorUnder(from) + 0.25
	local offset = (now * FLOW) % SPACING
	for index, arrow in _arrows do
		local along = START + offset + (index - 1) * SPACING
		local visible = along <= distance - STOP_BEFORE
		local at = Vector3.new(from.X, y, from.Z) + direction * along
		local frame = CFrame.lookAt(at, at + direction)
		arrow.left.CFrame = frame * CFrame.new(-1.05, 0, 0) * CFrame.Angles(0, math.rad(-42), 0)
		arrow.right.CFrame = frame * CFrame.new(1.05, 0, 0) * CFrame.Angles(0, math.rad(42), 0)
		for _, part in { arrow.left, arrow.right } do
			-- immer dasselbe kraeftige Blau: gemischte Zielfarben wirkten lila wie Deko
			part.Color = Color3.fromRGB(20, 110, 255)
			part.Transparency = if visible then 0 else 1
		end
	end
end

return GoalArrows
