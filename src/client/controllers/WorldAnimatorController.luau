--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local WorldAnimatorController = {}

type LightEntry = {
	light: Light,
	baseBrightness: number,
}

type AnimatedEntry = {
	instance: Instance,
	tag: string,
	part: BasePart?,
	model: Model?,
	restCF: CFrame,
	phase: number,
	baseColor: Color3?,
	lights: { LightEntry },
}

local TAG_TURBINE_RING = "AnimTurbineRing"
local TAG_MAGMA_CASCADE = "AnimMagmaCascade"
local TAG_ABYSSAL_CRYSTAL = "AnimAbyssalCrystal"
local TAG_WARNING_BEACON = "AnimWarningBeacon"
local TAG_CANNON_DROP = "AnimTitanCannonDrop"

local ALL_TAGS = {
	TAG_TURBINE_RING,
	TAG_MAGMA_CASCADE,
	TAG_ABYSSAL_CRYSTAL,
	TAG_WARNING_BEACON,
	TAG_CANNON_DROP,
}

local _entriesByTag: { [string]: { [Instance]: AnimatedEntry } } = {
	[TAG_TURBINE_RING] = {},
	[TAG_MAGMA_CASCADE] = {},
	[TAG_ABYSSAL_CRYSTAL] = {},
	[TAG_WARNING_BEACON] = {},
	[TAG_CANNON_DROP] = {},
}

local _initialized = false
local _elapsed = 0
local _heartbeatConn: RBXScriptConnection? = nil
local _connections: { RBXScriptConnection } = {}
local _lowVfx = false

local function _refreshLowVfx(): ()
	local player = Players.LocalPlayer
	_lowVfx = if player then player:GetAttribute("LowVfxMode") == true else false
end

local function _collectLightsOnce(root: Instance): { LightEntry }
	local lights: { LightEntry } = {}
	if root:IsA("Light") then
		table.insert(lights, {
			light = root,
			baseBrightness = root.Brightness,
		})
	end
	for _, desc in ipairs(root:GetDescendants()) do
		if desc:IsA("Light") then
			table.insert(lights, {
				light = desc,
				baseBrightness = desc.Brightness,
			})
		end
	end
	return lights
end

local function _registerInstance(tag: string, inst: Instance): ()
	local bucket = _entriesByTag[tag]
	if not bucket or bucket[inst] then
		return
	end

	local part: BasePart? = if inst:IsA("BasePart") then inst else nil
	local model: Model? = if inst:IsA("Model") then inst else nil
	if not part and not model then
		return
	end

	local restCF = if part then part.CFrame else (model :: Model):GetPivot()
	local pos = restCF.Position
	local phase = (pos.X * 0.17 + pos.Y * 0.11 + pos.Z * 0.23) % (math.pi * 2)

	local lights: { LightEntry } = {}
	if tag == TAG_MAGMA_CASCADE or tag == TAG_WARNING_BEACON then
		lights = _collectLightsOnce(inst)
	end

	bucket[inst] = {
		instance = inst,
		tag = tag,
		part = part,
		model = model,
		restCF = restCF,
		phase = phase,
		baseColor = if part then part.Color else nil,
		lights = lights,
	}
end

local function _unregisterInstance(tag: string, inst: Instance): ()
	local bucket = _entriesByTag[tag]
	if bucket then
		bucket[inst] = nil
	end
end

local function _applyTransform(entry: AnimatedEntry, targetCF: CFrame): ()
	if entry.part then
		entry.part.CFrame = targetCF
	elseif entry.model then
		entry.model:PivotTo(targetCF)
	end
end

local function _stepAnimation(dt: number): ()
	if _lowVfx then
		return
	end
	_elapsed += dt

	for _, entry in pairs(_entriesByTag[TAG_TURBINE_RING]) do
		if entry.instance.Parent then
			local angle = _elapsed * 1.65 + entry.phase
			_applyTransform(entry, entry.restCF * CFrame.Angles(0, angle, 0))
		end
	end

	for _, entry in pairs(_entriesByTag[TAG_MAGMA_CASCADE]) do
		if entry.instance.Parent then
			local wave = 0.5 + 0.5 * math.sin(_elapsed * 2.4 + entry.phase)
			for _, lightEntry in ipairs(entry.lights) do
				if lightEntry.light.Parent then
					lightEntry.light.Brightness = lightEntry.baseBrightness * (0.72 + 0.48 * wave)
				end
			end
			if entry.part and entry.baseColor and entry.part.Material == Enum.Material.Neon then
				entry.part.Color = entry.baseColor:Lerp(Color3.fromRGB(255, 195, 90), wave * 0.32)
			end
		end
	end

	for _, entry in pairs(_entriesByTag[TAG_ABYSSAL_CRYSTAL]) do
		if entry.instance.Parent then
			local bobY = math.sin(_elapsed * 1.75 + entry.phase) * 0.45
			local spin = _elapsed * 0.85 + entry.phase
			local targetCF = CFrame.new(0, bobY, 0) * entry.restCF * CFrame.Angles(0, spin, 0)
			_applyTransform(entry, targetCF)
		end
	end

	-- O73: Titan-Cannon-Drop schwebt und rotiert (Bob/Spin, nur Client)
	for _, entry in pairs(_entriesByTag[TAG_CANNON_DROP]) do
		if entry.instance.Parent then
			local bobY = math.sin(_elapsed * 2.6 + entry.phase) * 0.5
			local spin = _elapsed * 1.4 + entry.phase
			_applyTransform(
				entry,
				CFrame.new(0, bobY, 0) * entry.restCF * CFrame.Angles(0, spin, 0)
			)
		end
	end

	for _, entry in pairs(_entriesByTag[TAG_WARNING_BEACON]) do
		if entry.instance.Parent then
			local angle = _elapsed * 3.1 + entry.phase
			_applyTransform(entry, entry.restCF * CFrame.Angles(0, angle, 0))
			local pulse = 0.5 + 0.5 * math.sin(_elapsed * 5.2 + entry.phase)
			for _, lightEntry in ipairs(entry.lights) do
				if lightEntry.light.Parent then
					lightEntry.light.Brightness = lightEntry.baseBrightness * (0.35 + 0.75 * pulse)
				end
			end
		end
	end
end

function WorldAnimatorController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_refreshLowVfx()

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		table.insert(
			_connections,
			localPlayer:GetAttributeChangedSignal("LowVfxMode"):Connect(function()
				_refreshLowVfx()
			end)
		)
	end

	for _, tag in ipairs(ALL_TAGS) do
		for _, inst in ipairs(CollectionService:GetTagged(tag)) do
			_registerInstance(tag, inst)
		end
		table.insert(
			_connections,
			CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst: Instance)
				_registerInstance(tag, inst)
			end)
		)
		table.insert(
			_connections,
			CollectionService:GetInstanceRemovedSignal(tag):Connect(function(inst: Instance)
				_unregisterInstance(tag, inst)
			end)
		)
	end

	_heartbeatConn = RunService.Heartbeat:Connect(_stepAnimation)

	table.insert(
		_connections,
		Players.PlayerRemoving:Connect(function(player: Player)
			if player == Players.LocalPlayer then
				if _heartbeatConn then
					_heartbeatConn:Disconnect()
					_heartbeatConn = nil
				end
				for _, conn in ipairs(_connections) do
					if conn.Connected then
						conn:Disconnect()
					end
				end
				table.clear(_connections)
				for _, bucket in pairs(_entriesByTag) do
					table.clear(bucket)
				end
				_initialized = false
			end
		end)
	)
end

return WorldAnimatorController
