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
local TITAN_MAX_ANIM_DIST = 160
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

type ParkourModule = {
	isSliding: () -> boolean,
}
local _parkourController: ParkourModule? = nil
local _parkourLoaded = false

type TitanEyeEntry = {
	part: BasePart,
	baseSize: Vector3,
	baseColor: Color3,
}
local _cachedTitan: Instance? = nil
local _cachedTitanHead: BasePart? = nil
local _lastTitanHeadOffset: CFrame = CFrame.identity
local _cachedTitanEyes: { TitanEyeEntry } = {}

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

local function _isParkourSliding(): boolean
	if not _parkourLoaded then
		local mod = script.Parent:FindFirstChild("ParkourController")
		if mod and mod:IsA("ModuleScript") then
			_parkourLoaded = true
			local ok, res = pcall(require, mod)
			if ok and type(res) == "table" and type((res :: any).isSliding) == "function" then
				_parkourController = res :: ParkourModule
			end
		end
	end
	if _parkourController then
		local ok, sliding = pcall(_parkourController.isSliding)
		return ok and sliding == true
	end
	return false
end

local function _animateLocalCharacter(dt: number): ()
	if _emoteOverride then
		return
	end
	local character = _localPlayer.Character
	if not character then
		return
	end

	local sliding = _isParkourSliding()
	local cutting = CutterController.isCutting()
	local carrying = _currentWeightRatio > 0.1

	local rightShoulder = _getJoint(character, "RightShoulder")
		or _getJoint(character, "Right Shoulder")
	local leftShoulder = _getJoint(character, "LeftShoulder")
		or _getJoint(character, "Left Shoulder")
	local waist = _getJoint(character, "Waist") or _getJoint(character, "RootJoint")

	if sliding then
		-- Power-Slide-Pose: Torso zurücklehnen, Arme kompakt anlegen
		local slideAlpha = math.clamp(dt * 16, 0, 1)
		if rightShoulder then
			local baseC0 = _baseC0Cache[rightShoulder]
			local targetC0 = baseC0 * CFrame.Angles(math.rad(-28), math.rad(12), math.rad(24))
			rightShoulder.C0 = rightShoulder.C0:Lerp(targetC0, slideAlpha)
		end
		if leftShoulder then
			local baseC0 = _baseC0Cache[leftShoulder]
			local targetC0 = baseC0 * CFrame.Angles(math.rad(-28), math.rad(-12), math.rad(-24))
			leftShoulder.C0 = leftShoulder.C0:Lerp(targetC0, slideAlpha)
		end
		if waist then
			local baseC0 = _baseC0Cache[waist]
			local targetC0 = baseC0 * CFrame.Angles(math.rad(34), 0, math.rad(-6))
			waist.C0 = waist.C0:Lerp(targetC0, slideAlpha)
		end
		return
	end

	-- 1. Rechter Arm: Schneiden / schweres Tragen / subtiles Idle-Atmen
	if rightShoulder then
		local baseC0 = _baseC0Cache[rightShoulder]
		local targetC0 = baseC0
		if cutting then
			local recoil = math.sin(_time * 28) * 0.11
			targetC0 = baseC0 * CFrame.Angles(math.rad(72) + recoil, 0, math.rad(-10))
		elseif carrying then
			targetC0 = baseC0
				* CFrame.Angles(
					math.rad(22 * _currentWeightRatio),
					0,
					math.rad(-14 * _currentWeightRatio)
				)
		else
			local breath = math.sin(_time * 2.2) * 0.025
			targetC0 = baseC0 * CFrame.Angles(breath, 0, math.rad(-2))
		end
		rightShoulder.C0 = rightShoulder.C0:Lerp(targetC0, math.clamp(dt * 14, 0, 1))
	end

	-- 2. Linker Arm: Trage-Haltung oder subtiles Idle-Atmen
	if leftShoulder then
		local baseC0 = _baseC0Cache[leftShoulder]
		local targetC0 = baseC0
		if carrying then
			targetC0 = baseC0
				* CFrame.Angles(
					math.rad(24 * _currentWeightRatio),
					0,
					math.rad(14 * _currentWeightRatio)
				)
		else
			local breath = math.sin(_time * 2.2) * 0.02
			targetC0 = baseC0 * CFrame.Angles(breath, 0, math.rad(2))
		end
		leftShoulder.C0 = leftShoulder.C0:Lerp(targetC0, math.clamp(dt * 10, 0, 1))
	end

	-- 3. Torso (Waist/RootJoint): Schneid-Twist+Recoil / Trage-Beugung / Idle-Atmen
	if waist then
		local baseC0 = _baseC0Cache[waist]
		local leanAngle = -math.rad(16 * _currentWeightRatio)
		local targetC0 = baseC0
		if cutting then
			local recoil = math.sin(_time * 28) * 0.06
			local yawTwist = math.rad(-14) + math.cos(_time * 14) * 0.04
			targetC0 = baseC0 * CFrame.Angles(leanAngle + recoil, yawTwist, 0)
		elseif carrying then
			local braceSway = math.sin(_time * 3.0) * 0.015 * _currentWeightRatio
			targetC0 = baseC0 * CFrame.Angles(leanAngle - math.rad(4), braceSway, 0)
		else
			local breath = math.sin(_time * 2.2) * 0.018
			targetC0 = baseC0 * CFrame.Angles(breath, 0, 0)
		end
		waist.C0 = waist.C0:Lerp(targetC0, math.clamp(dt * 8, 0, 1))
	end
end

local function _refreshTitanCache(titan: Instance?): ()
	if _cachedTitan == titan then
		return
	end
	_cachedTitan = titan
	_cachedTitanHead = nil
	_lastTitanHeadOffset = CFrame.identity
	table.clear(_cachedTitanEyes)
	if not titan then
		return
	end
	for _, child in ipairs(titan:GetChildren()) do
		if child:IsA("BasePart") then
			if child.Name == "Head" then
				_cachedTitanHead = child
			elseif child.Name == "TitanEye" then
				table.insert(_cachedTitanEyes, {
					part = child,
					baseSize = child.Size,
					baseColor = child.Color,
				})
			end
		end
	end
end

local function _animateActiveTitan(refPos: Vector3?): ()
	local activeTitan = Workspace:FindFirstChild("ActiveTitan")
	_refreshTitanCache(activeTitan)
	if not activeTitan then
		return
	end

	local anchorPart = _cachedTitanHead
		or (if #_cachedTitanEyes > 0 then _cachedTitanEyes[1].part else nil)
	if anchorPart and refPos and (anchorPart.Position - refPos).Magnitude > TITAN_MAX_ANIM_DIST then
		return
	end

	local head = _cachedTitanHead
	if head and head.Parent then
		local bob = math.sin(_time * 1.4) * 0.22
		local scanYaw = math.sin(_time * 0.75) * 0.09
		local breathPitch = math.cos(_time * 1.4) * 0.03
		local rawCF = head.CFrame * _lastTitanHeadOffset:Inverse()
		local nextOffset = CFrame.new(0, bob, 0) * CFrame.Angles(breathPitch, scanYaw, 0)
		head.CFrame = rawCF * nextOffset
		_lastTitanHeadOffset = nextOffset
	end

	local pulse = math.sin(_time * 4.5)
	local sizeScale = 1 + pulse * 0.14
	local glow = 0.8 + 0.2 * pulse
	for _, entry in ipairs(_cachedTitanEyes) do
		local eye = entry.part
		if eye.Parent then
			eye.Size = entry.baseSize * sizeScale
			eye.Color = Color3.new(
				math.clamp(entry.baseColor.R * glow * 1.15, 0, 1),
				math.clamp(entry.baseColor.G * glow * 1.15, 0, 1),
				math.clamp(entry.baseColor.B * glow * 1.15, 0, 1)
			)
		end
	end
end

local function _animateWorldObjects(): ()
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

	_animateActiveTitan(refPos)

	local arena = Workspace:FindFirstChild("ScrapTitanArena")
	if not arena then
		return
	end
	if _boundArena ~= arena then
		_bindArena(arena)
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
			part.CFrame = ped.CFrame
				* CFrame.new(0, 2.3 + bob, 0)
				* CFrame.Angles(0, _time * 1.4, math.rad(15))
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
			part.CFrame = CFrame.new(pos)
				* CFrame.Angles(math.sin(_time * 1.8 + pos.X) * 0.08, _time * 0.6, 0)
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
