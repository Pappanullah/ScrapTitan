--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local WorldEventConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldEventConfig"))
local WorldConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local WorldEventService = {}

local _rng = Random.new()
local _activeEvent: WorldEventConfig.WorldEventDef? = nil
local _eventEndAt = 0
local _headlamps: { [Player]: SpotLight } = {}

local function _broadcastState(): ()
	local ev = _activeEvent
	local remaining = if ev then math.max(0, math.ceil(_eventEndAt - os.clock())) else 0
	local payload: Remotes.WorldEventStatePayload = {
		active = ev ~= nil and remaining > 0,
		eventId = if ev then ev.id else nil,
		displayName = if ev then ev.displayName else "",
		subtitle = if ev then ev.subtitle else "",
		accentColor = if ev then ev.accentColor else Color3.fromRGB(255, 255, 255),
		remainingSeconds = remaining,
	}
	Remotes.get("WorldEventState"):FireAllClients(payload)
end

local function _attachHeadlamp(player: Player): ()
	if _headlamps[player] and _headlamps[player].Parent then
		return
	end
	local char = player.Character
	local head = if char then char:FindFirstChild("Head") else nil
	if not head or not head:IsA("BasePart") then
		return
	end
	local light = Instance.new("SpotLight")
	light.Name = "BlackoutHeadlamp"
	light.Color = Color3.fromRGB(255, 242, 210)
	light.Range = 46
	light.Brightness = 3.2
	light.Angle = 62
	light.Face = Enum.NormalId.Front
	light.Parent = head
	_headlamps[player] = light
end

local function _clearAllHeadlamps(): ()
	for player, light in pairs(_headlamps) do
		if light.Parent then
			light:Destroy()
		end
		_headlamps[player] = nil
	end
end

local _baseGravity = Workspace.Gravity

-- Gegner, Bosse und Material lesen diese Werte (kein require im Kreis noetig)
local function _applyModifiers(def: WorldEventConfig.WorldEventDef?): ()
	Workspace:SetAttribute("EventBounty", def and def.bounty or 1)
	Workspace:SetAttribute("EventMaterial", def and def.materials or 1)
	Workspace.Gravity = def and def.gravity or _baseGravity
end

local function _rainDrop(rain: WorldEventConfig.RainDef): ()
	local center = Vector3.zero
	if rain.zone then
		local zone = WorldConfig.get(rain.zone :: any)
		center = zone and zone.center or center
	end
	local angle = _rng:NextNumber(0, math.pi * 2)
	local dist = _rng:NextNumber(20, 66)
	CarryService.spawnDropAtPosition({
		id = HttpService:GenerateGUID(false),
		name = rain.name,
		value = rain.value,
		weight = rain.weight,
		isCore = false,
		passiveCashPerSec = 0,
		mutationColor = rain.color,
	}, center + Vector3.new(math.cos(angle) * dist, 36, math.sin(angle) * dist))
end

local function _endCurrentEvent(): ()
	if not _activeEvent then
		return
	end
	local endedId = _activeEvent.id
	_activeEvent = nil
	_eventEndAt = 0
	_applyModifiers(nil)
	if endedId == "BlackoutFog" then
		_clearAllHeadlamps()
	elseif endedId == "GoldenAcid" then
		WorldBuilderService.setAcidOverride(nil, nil)
	end
	_broadcastState()
end

function WorldEventService.getActiveCashMultiplier(): number
	if _activeEvent and os.clock() < _eventEndAt then
		return _activeEvent.cashMultiplier
	end
	return 1.0
end

function WorldEventService.getActiveCutDamageMultiplier(): number
	if _activeEvent and os.clock() < _eventEndAt then
		return _activeEvent.cutDamageMultiplier
	end
	return 1.0
end

function WorldEventService.startEvent(forcedId: WorldEventConfig.WorldEventId?): ()
	_endCurrentEvent()

	local def = if forcedId and WorldEventConfig.DEFINITIONS[forcedId]
		then WorldEventConfig.DEFINITIONS[forcedId]
		else WorldEventConfig.pickRandom()

	_activeEvent = def
	_eventEndAt = os.clock() + WorldEventConfig.EVENT_DURATION
	_applyModifiers(def)

	for _, p in ipairs(Players:GetPlayers()) do
		PlayerDataService.sendToast(
			p,
			string.format("WELT-EVENT: %s", def.displayName), -- Untertitel steht schon im Streifen oben
			def.accentColor
		)
	end

	if def.id == "BlackoutFog" then
		for _, p in ipairs(Players:GetPlayers()) do
			_attachHeadlamp(p)
		end
	elseif def.id == "GoldenAcid" then
		WorldBuilderService.setAcidOverride(Color3.fromRGB(245, 195, 55), 4.5)
	end

	_broadcastState()

	-- Event-Tick-Loop
	task.spawn(function()
		local elapsed = 0
		while _activeEvent == def and os.clock() < _eventEndAt do
			task.wait(1)
			elapsed += 1
			_broadcastState()

			local rain = def.rain
			if rain and elapsed % rain.every == 0 then
				_rainDrop(rain)
			end

			if def.id == "OrbitalRain" and elapsed % 5 == 0 then
				local angle = _rng:NextNumber(0, math.pi * 2)
				local dist = _rng:NextNumber(22, 62)
				local pos = Vector3.new(math.cos(angle) * dist, 1.0, math.sin(angle) * dist)
				Remotes.get("WorldEventPulse"):FireAllClients({
					kind = "MeteorWarn",
					position = pos,
					radius = 11,
					color = Color3.fromRGB(255, 65, 65),
				})
				task.delay(2.2, function()
					Remotes.get("WorldEventPulse"):FireAllClients({
						kind = "MeteorImpact",
						position = pos,
						radius = 11,
						color = Color3.fromRGB(255, 145, 45),
					})
					for _, p in ipairs(Players:GetPlayers()) do
						local char = p.Character
						local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
						local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
						if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
							if (hrp.Position - pos).Magnitude <= 11 then
								hum:TakeDamage(22)
								hrp.AssemblyLinearVelocity = Vector3.new(0, 32, 0)
							end
						end
					end
					local mut = MutationConfig.roll(1.5, "Ueberladen")
					CarryService.spawnDropAtPosition({
						id = HttpService:GenerateGUID(false),
						name = mut.prefix .. "Orbital-Kapsel",
						value = math.round(45 * mut.multiplier),
						weight = 8,
						isCore = false,
						passiveCashPerSec = 0,
						mutationId = mut.id,
						mutationColor = mut.color,
					}, pos + Vector3.new(0, 2, 0))
				end)
			elseif def.id == "GoldenAcid" and elapsed % 5 == 0 then
				local scaffIdx = _rng:NextInteger(1, 4)
				local diag = ((scaffIdx - 1) * 0.5 + 0.25) * math.pi
				local pos = Vector3.new(math.cos(diag) * 54, 17.5, math.sin(diag) * 54)
				CarryService.spawnDropAtPosition({
					id = HttpService:GenerateGUID(false),
					name = "[GOLD-BARREN] Säure-Fund",
					value = 110,
					weight = 7,
					isCore = false,
					passiveCashPerSec = 0,
					mutationId = "Ueberladen",
					mutationColor = Color3.fromRGB(255, 215, 65),
				}, pos)
			elseif def.id == "ReactorOverload" and elapsed % 8 == 0 then
				Remotes.get("WorldEventPulse"):FireAllClients({
					kind = "ReactorShockwave",
					position = TitanConfig.PIT_CENTER,
					radius = 75,
					color = Color3.fromRGB(0, 235, 255),
				})
				for _, p in ipairs(Players:GetPlayers()) do
					local char = p.Character
					local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
					if hrp and hrp:IsA("BasePart") and hrp.Position.Magnitude <= 75 then
						if hrp.Position.Y < 5.5 and hrp.AssemblyLinearVelocity.Y < 8 then
							local away = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
							local dir = if away.Magnitude > 0.1
								then away.Unit
								else Vector3.new(1, 0, 0)
							hrp.AssemblyLinearVelocity = dir * 38 + Vector3.new(0, 22, 0)
							PlayerDataService.sendToast(
								p,
								"REAKTOR-SCHOCKWELLE! Spring rechtzeitig!",
								Color3.fromRGB(0, 235, 255)
							)
						end
					end
				end
			end
		end

		if _activeEvent == def then
			_endCurrentEvent()
		end
	end)
end

function WorldEventService.init(): ()
	_applyModifiers(nil)
	Players.PlayerAdded:Connect(function(player: Player)
		player.CharacterAdded:Connect(function()
			if _activeEvent and _activeEvent.id == "BlackoutFog" then
				task.defer(function()
					_attachHeadlamp(player)
				end)
			end
		end)
		task.defer(function()
			if _activeEvent then
				_broadcastState()
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_headlamps[player] = nil
	end)

	-- Automatischer Event-Scheduler (erstes Event nach 90s, dann alle 3,5-4,5 Min)
	if not FeatureFlags.WORLD_EVENTS then
		return
	end

	task.spawn(function()
		task.wait(WorldEventConfig.FIRST_EVENT_DELAY)
		while true do
			SafeLoop.step("WorldEventService", function()
				WorldEventService.startEvent(nil)
				local waitSec =
					_rng:NextInteger(WorldEventConfig.MIN_INTERVAL, WorldEventConfig.MAX_INTERVAL)
				task.wait(waitSec)
			end)
		end
	end)
end

return WorldEventService
