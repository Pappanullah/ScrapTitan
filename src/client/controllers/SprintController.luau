--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))

local SprintController = {}

local _localPlayer = Players.LocalPlayer
local _stamina = 100
local _lastBoostAt = 0
local _boostActiveUntil = 0
local _isShiftHeld = false
local _exoTrailsLit = false
local BOOST_COOLDOWN = 2.2
local BOOST_COST = 35
local BOOST_TRAIL_DURATION = 0.65

type CachedExoTrail = {
	trail: Trail,
	baseLifetime: number,
	baseLightEmission: number,
}

local _cachedExoTrails: { CachedExoTrail } = {}
local _charConns: { RBXScriptConnection } = {}
local _playerConns: { RBXScriptConnection } = {}

local function _isExoTrail(trail: Trail, character: Model): boolean
	if string.find(trail.Name, "Exo", 1, true) ~= nil then
		return true
	end
	local current: Instance? = trail.Parent
	while current and current ~= character do
		if
			string.find(current.Name, "Exo", 1, true) ~= nil
			or current:GetAttribute("ExoTier") ~= nil
		then
			return true
		end
		current = current.Parent
	end
	return false
end

local function _applyTrailState(entry: CachedExoTrail, lit: boolean): ()
	if not entry.trail.Parent then
		return
	end
	if lit then
		entry.trail.Enabled = true
		entry.trail.LightEmission = 1
		entry.trail.Lifetime = math.max(entry.baseLifetime, 0.42)
	else
		entry.trail.Enabled = false
		entry.trail.LightEmission = entry.baseLightEmission
		entry.trail.Lifetime = entry.baseLifetime
	end
end

local function _cacheTrail(trail: Trail, character: Model): ()
	if not _isExoTrail(trail, character) then
		return
	end
	for _, existing in ipairs(_cachedExoTrails) do
		if existing.trail == trail then
			return
		end
	end
	local entry: CachedExoTrail = {
		trail = trail,
		baseLifetime = trail.Lifetime,
		baseLightEmission = trail.LightEmission,
	}
	table.insert(_cachedExoTrails, entry)
	_applyTrailState(entry, _exoTrailsLit)
end

local function _uncacheTrail(trail: Trail): ()
	for i = #_cachedExoTrails, 1, -1 do
		if _cachedExoTrails[i].trail == trail then
			table.remove(_cachedExoTrails, i)
		end
	end
end

local function _clearCharacterCache(): ()
	for i = #_charConns, 1, -1 do
		local conn = _charConns[i]
		if conn.Connected then
			conn:Disconnect()
		end
		_charConns[i] = nil
	end
	table.clear(_cachedExoTrails)
	_exoTrailsLit = false
end

local function _onCharacterAdded(character: Model): ()
	_clearCharacterCache()

	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("Trail") then
			_cacheTrail(desc, character)
		end
	end

	table.insert(
		_charConns,
		character.ChildAdded:Connect(function(child: Instance)
			if child:IsA("Trail") then
				_cacheTrail(child, character)
			elseif
				string.find(child.Name, "Exo", 1, true) ~= nil
				or child:GetAttribute("ExoTier") ~= nil
			then
				for _, desc in ipairs(child:GetDescendants()) do
					if desc:IsA("Trail") then
						_cacheTrail(desc, character)
					end
				end
			end
		end)
	)

	table.insert(
		_charConns,
		character.DescendantAdded:Connect(function(desc: Instance)
			if desc:IsA("Trail") then
				_cacheTrail(desc, character)
			end
		end)
	)

	table.insert(
		_charConns,
		character.DescendantRemoving:Connect(function(desc: Instance)
			if desc:IsA("Trail") then
				_uncacheTrail(desc)
			end
		end)
	)
end

local function _setExoTrailsLit(lit: boolean): ()
	if _exoTrailsLit == lit then
		return
	end
	_exoTrailsLit = lit
	for _, entry in ipairs(_cachedExoTrails) do
		_applyTrailState(entry, lit)
	end
end

local function _spawnJetpackBurst(hrp: BasePart): ()
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Color3.fromRGB(255, 175, 60), Color3.fromRGB(255, 70, 35))
	emitter.Size = NumberSequence.new(0.7, 0.1)
	emitter.Lifetime = NumberRange.new(0.2, 0.35)
	emitter.Speed = NumberRange.new(6, 12)
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.Rate = 80
	emitter.Parent = hrp

	task.delay(0.28, function()
		emitter.Enabled = false
		task.delay(0.4, function()
			if emitter.Parent then
				emitter:Destroy()
			end
		end)
	end)
end

function SprintController.triggerBoost(): ()
	local now = os.clock()
	if now - _lastBoostAt < BOOST_COOLDOWN or _stamina < BOOST_COST then
		return
	end

	local character = _localPlayer.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return
	end

	_lastBoostAt = now
	_boostActiveUntil = now + BOOST_TRAIL_DURATION
	_stamina = math.max(0, _stamina - BOOST_COST)

	-- Kleiner Jetpack-Hop + FOV-Kick (respektiert Server-WalkSpeed)
	humanoid.Jump = true
	hrp.AssemblyLinearVelocity = Vector3.new(
		hrp.AssemblyLinearVelocity.X,
		42,
		hrp.AssemblyLinearVelocity.Z
	) + hrp.CFrame.LookVector * 22

	_spawnJetpackBurst(hrp)
	FeedbackController.playSfx("JETPACK_BOOST")

	local camera = Workspace.CurrentCamera
	if camera then
		TweenService:Create(
			camera,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ FieldOfView = 78 }
		):Play()
		task.delay(0.25, function()
			if camera then
				TweenService:Create(
					camera,
					TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ FieldOfView = 70 }
				):Play()
			end
		end)
	end
end

function SprintController.getStamina(): number
	return _stamina
end

function SprintController.init(): ()
	if _localPlayer.Character then
		_onCharacterAdded(_localPlayer.Character)
	end
	table.insert(_playerConns, _localPlayer.CharacterAdded:Connect(_onCharacterAdded))

	table.insert(
		_playerConns,
		UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
			if gameProcessed then
				return
			end
			if input.KeyCode == Enum.KeyCode.LeftShift then
				_isShiftHeld = true
				SprintController.triggerBoost()
			end
		end)
	)

	table.insert(
		_playerConns,
		UserInputService.InputEnded:Connect(function(input: InputObject)
			if input.KeyCode == Enum.KeyCode.LeftShift then
				_isShiftHeld = false
			end
		end)
	)

	table.insert(
		_playerConns,
		RunService.Heartbeat:Connect(function(dt: number)
			_stamina = math.min(100, _stamina + dt * 16)
			local exoTierAttr = _localPlayer:GetAttribute("ActiveExoTier")
			local exoTier = if type(exoTierAttr) == "number" then exoTierAttr else 0
			local lowVfx = _localPlayer:GetAttribute("LowVfxMode") == true
			local shouldLight = not lowVfx
				and exoTier >= 3
				and (_isShiftHeld or os.clock() < _boostActiveUntil)
			_setExoTrailsLit(shouldLight)
		end)
	)

	Players.PlayerRemoving:Connect(function(player: Player)
		if player ~= _localPlayer then
			return
		end
		_clearCharacterCache()
		for i = #_playerConns, 1, -1 do
			local conn = _playerConns[i]
			if conn.Connected then
				conn:Disconnect()
			end
			_playerConns[i] = nil
		end
	end)
end

return SprintController
