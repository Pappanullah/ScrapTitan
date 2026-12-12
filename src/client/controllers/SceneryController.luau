--!strict
-- O76 Paket B2: bewegt die Deko (Wolken wiegen, Kran und Zahnrad drehen).
-- Nur auf dem eigenen Geraet, der Server rechnet nichts.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local SceneryController = {}

local _localPlayer = Players.LocalPlayer
local _spinning: { [PVInstance]: CFrame } = {}
local _bobbing: { [PVInstance]: CFrame } = {}
local _swinging: { [PVInstance]: CFrame } = {}
local _riding: { [PVInstance]: CFrame } = {}
local _initialized = false

local function _track(tag: string, list: { [PVInstance]: CFrame }): ()
	local function add(instance: Instance)
		if instance:IsA("PVInstance") then
			list[instance] = instance:GetPivot()
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(instance: Instance)
		list[instance :: any] = nil
	end)
	for _, instance in CollectionService:GetTagged(tag) do
		add(instance)
	end
end

local function _step(): ()
	if _localPlayer:GetAttribute("LowVfxMode") == true then
		return
	end
	local now = os.clock()
	for target, base in _spinning do
		local axis = target:GetAttribute("SpinAxis")
		if typeof(axis) == "Vector3" then
			local turn = axis * math.rad(1) * now
			target:PivotTo(base * CFrame.Angles(turn.X, turn.Y, turn.Z))
		end
	end
	for target, base in _bobbing do
		local height = target:GetAttribute("BobHeight")
		local seconds = target:GetAttribute("BobSeconds")
		if type(height) == "number" and type(seconds) == "number" then
			local lift = math.sin(now / seconds * math.pi * 2) * height
			target:PivotTo(base + Vector3.new(0, lift, 0))
		end
	end
	for target, base in _swinging do
		local degrees = target:GetAttribute("SwingDegrees")
		local seconds = target:GetAttribute("SwingSeconds")
		local phase = target:GetAttribute("SwingPhase")
		if
			typeof(degrees) == "Vector3"
			and type(seconds) == "number"
			and type(phase) == "number"
		then
			local wave = math.sin((now / seconds + phase) * math.pi * 2)
			local turn = degrees * math.rad(1) * wave
			target:PivotTo(base * CFrame.Angles(turn.X, turn.Y, turn.Z))
		end
	end
	for target, base in _riding do
		local offset = target:GetAttribute("RideOffset")
		local seconds = target:GetAttribute("RideSeconds")
		local phase = target:GetAttribute("RidePhase")
		if
			typeof(offset) == "Vector3"
			and type(seconds) == "number"
			and type(phase) == "number"
		then
			target:PivotTo(base + offset * ((now / seconds + phase) % 1))
		end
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
	RunService.RenderStepped:Connect(_step)
end

return SceneryController
