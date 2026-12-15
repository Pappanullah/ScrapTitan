--!strict
-- Weltausbau W5: kleine Tiere auf den Zonen-Inseln (nur auf diesem Geraet, ohne Kollision).
-- Gezeigt werden nur die Tiere der Insel, auf der man gerade ist.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local WorldConfig = require(
	ReplicatedStorage:WaitForChild("Shared"):WaitForChild("config"):WaitForChild("WorldConfig")
)

local WildlifeController = {}

local MAX_CREATURES = 12
local SHOW_RANGE = 170
local ROAM_RADIUS = 66

type Kind = "walker" | "flyer" | "hopper"
type Creature = {
	parts: { BasePart },
	offsets: { CFrame },
	kind: Kind,
	position: Vector3,
	target: Vector3,
	speed: number,
	phase: number,
}

local FLYER_HINTS = { "Drone", "Gull", "Moth", "Firefly", "Fly", "Fish", "Whale", "Wisp" }
local HOPPER_HINTS = { "Frog", "Hare", "Mouse", "Hopper", "Imp", "Sprite", "Spark" }
local PALETTE = {
	Color3.fromRGB(255, 120, 90),
	Color3.fromRGB(255, 200, 60),
	Color3.fromRGB(90, 200, 255),
	Color3.fromRGB(190, 120, 255),
	Color3.fromRGB(110, 225, 130),
	Color3.fromRGB(255, 140, 200),
	Color3.fromRGB(250, 250, 250),
}

local _creatures: { Creature } = {}
local _folder: Folder? = nil
local _zoneId: string? = nil
local _rng = Random.new()

local function _kindOf(species: string): Kind
	for _, hint in FLYER_HINTS do
		if string.find(species, hint) then
			return "flyer"
		end
	end
	for _, hint in HOPPER_HINTS do
		if string.find(species, hint) then
			return "hopper"
		end
	end
	return "walker"
end

local function _part(parent: Instance, shape: Enum.PartType, size: Vector3, color: Color3): BasePart
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function _randomSpot(center: Vector3, kind: Kind): Vector3
	local angle = _rng:NextNumber(0, math.pi * 2)
	local reach = math.sqrt(_rng:NextNumber()) * ROAM_RADIUS
	local height = if kind == "flyer" then _rng:NextNumber(7, 14) else 0.9
	return center + Vector3.new(math.cos(angle) * reach, height, math.sin(angle) * reach)
end

local function _build(folder: Instance, species: string, index: number, center: Vector3): Creature
	local kind = _kindOf(species)
	local color = PALETTE[(string.len(species) + index) % #PALETTE + 1]
	local dark = Color3.fromRGB(50, 46, 70)
	local size = 1.7 + (string.len(species) % 4) * 0.35
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	local function add(shape: Enum.PartType, partSize: Vector3, offset: Vector3, tint: Color3)
		table.insert(parts, _part(folder, shape, partSize * size, tint))
		table.insert(offsets, CFrame.new(offset * size))
	end
	local ball, block = Enum.PartType.Ball, Enum.PartType.Block
	add(ball, Vector3.one * 1.3, Vector3.zero, color)
	add(ball, Vector3.one * 0.8, Vector3.new(0, 0.55, -0.7), color)
	add(ball, Vector3.one * 0.22, Vector3.new(0.2, 0.7, -1.05), dark)
	add(ball, Vector3.one * 0.22, Vector3.new(-0.2, 0.7, -1.05), dark)
	if kind == "flyer" then
		add(block, Vector3.new(1.3, 0.14, 0.7), Vector3.new(1.1, 0.2, 0), dark)
		add(block, Vector3.new(1.3, 0.14, 0.7), Vector3.new(-1.1, 0.2, 0), dark)
	else
		add(block, Vector3.new(0.25, 0.6, 0.25), Vector3.new(0.4, -0.75, 0), dark)
		add(block, Vector3.new(0.25, 0.6, 0.25), Vector3.new(-0.4, -0.75, 0), dark)
	end
	local start = _randomSpot(center, kind)
	return {
		parts = parts,
		offsets = offsets,
		kind = kind,
		position = start,
		target = _randomSpot(center, kind),
		speed = _rng:NextNumber(3, 7),
		phase = _rng:NextNumber(0, math.pi * 2),
	}
end

local function _clear(): ()
	if _folder then
		_folder:Destroy()
		_folder = nil
	end
	table.clear(_creatures)
	_zoneId = nil
end

local function _show(zone: WorldConfig.ZoneDef, center: Vector3): ()
	_clear()
	local folder = Instance.new("Folder")
	folder.Name = "Wildlife_" .. zone.id
	folder.Parent = Workspace
	_folder = folder
	_zoneId = zone.id
	for i = 1, MAX_CREATURES do
		local species = zone.wildlife[(i - 1) % #zone.wildlife + 1]
		table.insert(_creatures, _build(folder, species, i, center))
	end
end

local function _nearestZone(position: Vector3): (WorldConfig.ZoneDef?, Vector3?)
	for _, zone in WorldConfig.ZONE_LIST do
		local center = zone.center
		if center and (position - center).Magnitude < SHOW_RANGE then
			return zone, center
		end
	end
	return nil, nil
end

function WildlifeController.init(): ()
	local player = Players.LocalPlayer
	local center = Vector3.zero

	task.spawn(function()
		while true do
			local character = player.Character
			local zone, at = nil, nil
			if character then
				zone, at = _nearestZone(character:GetPivot().Position)
			end
			if zone and at then
				if zone.id ~= _zoneId then
					center = at
					_show(zone, at)
				end
			elseif _zoneId then
				_clear()
			end
			task.wait(1)
		end
	end)

	local moved: { BasePart } = {}
	local frames: { CFrame } = {}
	RunService.Heartbeat:Connect(function(dt: number)
		if #_creatures == 0 then
			return
		end
		table.clear(moved)
		table.clear(frames)
		local now = os.clock()
		for _, creature in _creatures do
			local delta = creature.target - creature.position
			if delta.Magnitude < 1 then
				creature.target = _randomSpot(center, creature.kind)
				delta = creature.target - creature.position
			end
			creature.position += delta.Unit * math.min(delta.Magnitude, creature.speed * dt)
			local lift = 0
			if creature.kind == "hopper" then
				lift = math.abs(math.sin(now * 5 + creature.phase)) * 1.8
			elseif creature.kind == "flyer" then
				lift = math.sin(now * 2 + creature.phase) * 0.8
			else
				lift = math.abs(math.sin(now * 9 + creature.phase)) * 0.25
			end
			local at = creature.position + Vector3.new(0, lift, 0)
			local look = Vector3.new(delta.X, 0, delta.Z)
			local base = if look.Magnitude > 0.1
				then CFrame.lookAt(at, at + look)
				else CFrame.new(at)
			for i, part in creature.parts do
				local frame = base * creature.offsets[i]
				-- Fluegelschlag
				if creature.kind == "flyer" and i >= 5 then
					local side = if i == 5 then 1 else -1
					frame *= CFrame.Angles(0, 0, math.sin(now * 14 + creature.phase) * 0.6 * side)
				end
				table.insert(moved, part)
				table.insert(frames, frame)
			end
		end
		Workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return WildlifeController
