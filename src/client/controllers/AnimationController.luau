--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CutterController = require(script.Parent:WaitForChild("CutterController"))

local AnimationController = {}

local _localPlayer = Players.LocalPlayer
local _currentWeightRatio = 0
local _baseC0Cache: { [Motor6D]: CFrame } = {}
local _time = 0
local _emoteOverride = false
local MAX_ANIM_DIST = 140
local ANIMATED_NAMES: { [string]: boolean } = {
	SocketedCore = true,
	Booth_FusionReactor = true,
	WarningBeacon = true,
	SpinningFanBlade = true,
	PitHologramRing = true,
	CraneHook = true,
}
local _animatedParts: { [BasePart]: string } = {}
local _boundArena: Instance? = nil
local _arenaAddedConn: RBXScriptConnection? = nil
local _arenaRemovingConn: RBXScriptConnection? = nil

local function _trackPart(inst: Instance): ()
	if inst:IsA("BasePart") and ANIMATED_NAMES[inst.Name] then
		_animatedParts[inst] = inst.Name
	end
end

local function _bindArena(arena: Instance): ()
	if _boundArena == arena then
		return
	end
	if _arenaAddedConn then
		_arenaAddedConn:Disconnect()
		_arenaAddedConn = nil
	end
	if _arenaRemovingConn then
		_arenaRemovingConn:Disconnect()
		_arenaRemovingConn = nil
	end
	table.clear(_animatedParts)
	_boundArena = arena

	for _, desc in ipairs(arena:GetDescendants()) do
		_trackPart(desc)
	end
	_arenaAddedConn = arena.DescendantAdded:Connect(_trackPart)
	_arenaRemovingConn = arena.DescendantRemoving:Connect(function(desc: Instance)
		if desc:IsA("BasePart") then
			_animatedParts[desc] = nil
		end
	end)
end

function AnimationController.setEmoteOverride(active: boolean): ()
	_emoteOverride = active
end

local function _getJoint(character: Model, jointName: string): Motor6D?
	local found = character:FindFirstChild(jointName, true)
	if found and found:IsA("Motor6D") then
		if not _baseC0Cache[found] then
			_baseC0Cache[found] = found.C0
		end
		return found
	end
	return nil
end

local function _animateLocalCharacter(dt: number): ()
	if _emoteOverride then
		return
	end
	local character = _localPlayer.Character
	if not character then
		return
	end

	-- 1. Schneide-Haltung (rechter Arm zielt nach vorne/leicht oszillierend)
	local rightShoulder = _getJoint(character, "RightShoulder") or _getJoint(character, "Right Shoulder")
	if rightShoulder then
		local baseC0 = _baseC0Cache[rightShoulder]
		local targetC0 = baseC0
		if CutterController.isCutting() then
			local recoil = math.sin(_time * 28) * 0.08
			targetC0 = baseC0 * CFrame.Angles(math.rad(72) + recoil, 0, math.rad(-10))
		end
		rightShoulder.C0 = rightShoulder.C0:Lerp(targetC0, math.clamp(dt * 14, 0, 1))
	end

	-- 2. Schweres Tragen (leicht vorgebeugte Haltung proportional zum Gewicht)
	local waist = _getJoint(character, "Waist") or _getJoint(character, "RootJoint")
	if waist then
		local baseC0 = _baseC0Cache[waist]
		local leanAngle = -math.rad(16 * _currentWeightRatio)
		local targetC0 = baseC0 * CFrame.Angles(leanAngle, 0, 0)
		waist.C0 = waist.C0:Lerp(targetC0, math.clamp(dt * 8, 0, 1))
	end
end

local function _animateWorldObjects(): ()
	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if not arena then
		return
	end
	if _boundArena ~= arena then
		_bindArena(arena)
	end

	local refPos: Vector3? = nil
	local cam = Workspace.CurrentCamera
	if cam then
		refPos = cam.CFrame.Position
	else
		local char = _localPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			refPos = hrp.Position
		end
	end

	-- Gecachte Parts animieren + 140-Stud Distance-Culling (kein GetDescendants pro Frame)
	for part, kind in pairs(_animatedParts) do
		if not part.Parent then
			_animatedParts[part] = nil
			continue
		end
		if refPos and (part.Position - refPos).Magnitude > MAX_ANIM_DIST then
			continue
		end
		if kind == "SocketedCore" and part.Parent and part.Parent:IsA("BasePart") then
			local ped = part.Parent :: BasePart
			local bob = math.sin(_time * 2.5 + ped.Position.X) * 0.35
			part.CFrame = ped.CFrame * CFrame.new(0, 2.3 + bob, 0) * CFrame.Angles(0, _time * 1.4, math.rad(15))
		elseif kind == "Booth_FusionReactor" then
			local pos = part.Position
			part.CFrame = CFrame.new(pos) * CFrame.Angles(0, _time * 0.9, 0)
		elseif kind == "WarningBeacon" and part.Transparency < 0.5 then
			part.Size = Vector3.new(1.8, 1.8, 1.8) * (1 + math.sin(_time * 8) * 0.12)
		elseif kind == "SpinningFanBlade" then
			part.CFrame = part.CFrame * CFrame.Angles(0, 0, 0.08)
		elseif kind == "PitHologramRing" then
			local pos = part.Position
			part.CFrame = CFrame.new(pos) * CFrame.Angles(0, _time * 0.45, 0)
		elseif kind == "CraneHook" then
			local pos = part.Position
			part.CFrame = CFrame.new(pos) * CFrame.Angles(math.sin(_time * 1.8 + pos.X) * 0.08, _time * 0.6, 0)
		end
	end
end

function AnimationController.init(): ()
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		local maxW = math.max(1, payload.maxWeight)
		_currentWeightRatio = math.clamp(payload.currentWeight / maxW, 0, 1)
	end)

	_localPlayer.CharacterRemoving:Connect(function()
		table.clear(_baseC0Cache)
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		_time += dt
		_animateLocalCharacter(dt)
		_animateWorldObjects()
	end)
end

return AnimationController
