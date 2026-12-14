--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local ContractService = require(script.Parent:WaitForChild("ContractService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

type GeyserStage = "Idle" | "Telegraph" | "Active" | "Cooldown"
type MagneticSurgeStage = "Idle" | "Charging" | "Surge" | "Cooldown"

local OVERLOAD_INTEGRITY_THRESHOLD = 40
local TICK_INTERVAL = 0.15

local MAGNETIC_SURGE_CHARGE_DURATION = 2.5
local MAGNETIC_SURGE_ACTIVE_DURATION = 4.0
local MAGNETIC_SURGE_COOLDOWN_DURATION = 5.0
local MAGNETIC_SURGE_IMPULSE_COOLDOWN = 1.6
local MAGNETIC_SURGE_PIT_MAX_Y = TitanConfig.DOCK_HEIGHT - 2

local GEYSER_RADIUS = 46
local GEYSER_Y = 1.2
local GEYSER_LAUNCH_RADIUS = 7.5
local GEYSER_MAX_Y = 16
local GEYSER_LAUNCH_COOLDOWN = 1.4
local GEYSER_TELEGRAPH_DURATION = 2.0
local GEYSER_ACTIVE_DURATION = 3.2
local GEYSER_COOLDOWN_DURATION = 5.0

local VENT_OPEN_DURATION = 10.0
local VENT_CLOSED_DURATION = 12.0
local VENT_MAX_HP = 180
local VENT_VALUE = 160
local VENT_WEIGHT = 6
local VENT_OFFSET = Vector3.new(0, 12.2, 4.4)
local VENT_SIZE = Vector3.new(4.4, 3.0, 2.2)

local GEYSER_ANGLES: { number } = {
	math.pi / 4,
	3 * math.pi / 4,
	5 * math.pi / 4,
	7 * math.pi / 4,
}

local GEYSER_POSITIONS: { Vector3 } = {}
for _, angle in ipairs(GEYSER_ANGLES) do
	table.insert(
		GEYSER_POSITIONS,
		Vector3.new(math.cos(angle) * GEYSER_RADIUS, GEYSER_Y, math.sin(angle) * GEYSER_RADIUS)
	)
end

local ALL_GEYSER_INDICES: { number } = { 1, 2, 3, 4 }

local OverloadPhaseService = {}

local _active = false
local _forcedOverload = false
local _trackedTitan: Model? = nil

local _ventOpen = false
local _ventPart: BasePart? = nil
local _ventFillBar: Frame? = nil
local _ventHpConn: RBXScriptConnection? = nil
local _ventBreakConn: RBXScriptConnection? = nil
local _ventLastPos = TitanConfig.PIT_CENTER + VENT_OFFSET
local _ventStageEndsAt = 0
local _ventLastBroadcastSec = -1

local _geyserStage: GeyserStage = "Idle"
local _geyserActive = false
local _geyserTelegraph = false
local _geyserStageEndsAt = 0
local _geyserLaunchCooldown: { [Player]: number } = {}
local _magneticSurgeStage: MagneticSurgeStage = "Idle"
local _magneticSurgeStageEndsAt = 0
local _magneticImpulseCooldown: { [Player]: number } = {}
local _lastSirenMode: "Idle" | "Overload" | "Critical" = "Idle"

local function _getActiveTitan(): Model?
	local found = Workspace:FindFirstChild("ActiveTitan")
	if found and found:IsA("Model") and found.Parent == Workspace then
		return found
	end
	return nil
end

local function _shouldBeActive(titan: Model?): boolean
	if not titan or not titan.Parent then
		return false
	end
	if titan:GetAttribute("CoreHarvested") == true then
		return false
	end
	if _forcedOverload or Workspace:GetAttribute("ForceOverloadPhase") == true then
		return true
	end
	local integrity = titan:GetAttribute("IntegrityPercent")
	local mutatorId = titan:GetAttribute("TitanMutatorId")
	local threshold = if mutatorId == "UEBERLADEN" then 55 else OVERLOAD_INTEGRITY_THRESHOLD
	if typeof(integrity) == "number" and integrity <= threshold then
		return true
	end
	return false
end

local function _buildPayload(): Remotes.OverloadPhasePayload
	local ventHp = 0
	local ventRemaining = 0
	if
		_ventOpen
		and _ventPart
		and _ventPart.Parent
		and _ventPart:GetAttribute("IsBreakGroup") == true
	then
		ventHp = math.max(0, math.round((_ventPart:GetAttribute("Hp") :: number?) or 0))
		ventRemaining = math.max(0, math.ceil(_ventStageEndsAt - os.clock()))
	end

	local indices: { number } = if _active and (_geyserActive or _geyserTelegraph)
		then table.clone(ALL_GEYSER_INDICES)
		else {}

	return {
		active = _active,
		ventOpen = _ventOpen,
		ventHp = ventHp,
		ventMaxHp = VENT_MAX_HP,
		ventRemaining = ventRemaining,
		geyserActive = _geyserActive,
		geyserTelegraph = _geyserTelegraph,
		geyserIndices = indices,
	}
end

local function _broadcastState(): ()
	Remotes.get("OverloadPhaseState"):FireAllClients(_buildPayload())
	WorldBuilderService.updateTelemetryConsoleDisplay({
		overloadActive = _active,
		geyserStage = _geyserStage,
	})
end

local function _disconnectVentSignals(): ()
	if _ventHpConn then
		_ventHpConn:Disconnect()
		_ventHpConn = nil
	end
	if _ventBreakConn then
		_ventBreakConn:Disconnect()
		_ventBreakConn = nil
	end
	_ventFillBar = nil
end

local function _destroyActiveVentIfIntact(): ()
	_disconnectVentSignals()
	local vent = _ventPart
	_ventPart = nil
	if vent and vent.Parent and vent:GetAttribute("IsBreakGroup") == true then
		vent:Destroy()
	end
end

local function _attachVentBillboard(vent: BasePart): Frame
	local bb = Instance.new("BillboardGui")
	bb.Name = "OverloadVentBillboard"
	bb.Size = UDim2.fromOffset(172, 38)
	bb.StudsOffset = Vector3.new(0, vent.Size.Y * 0.5 + 1.6, 0)
	bb.MaxDistance = 52
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.Parent = vent

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(36, 16, 8)
	bg.BackgroundTransparency = 0.18
	bg.BorderSizePixel = 0
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 148, 36)
	stroke.Thickness = 1.5
	stroke.Parent = bg

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -8, 0.55, 0)
	title.Position = UDim2.fromOffset(4, 1)
	title.BackgroundTransparency = 1
	title.Text = "⚡ OVERLOAD HITZEVENT [3×]"
	title.TextColor3 = Color3.fromRGB(255, 224, 130)
	title.TextScaled = true
	title.Font = Enum.Font.GothamBold
	title.Parent = bg

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -10, 0.28, 0)
	barBg.Position = UDim2.new(0, 5, 0.64, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(54, 28, 16)
	barBg.BorderSizePixel = 0
	barBg.Parent = bg

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(255, 128, 32)
	fill.BorderSizePixel = 0
	fill.Parent = barBg

	return fill
end

local _onHeatVentDestroyed: (number) -> ()

local function _openHeatVent(titan: Model, now: number): ()
	_destroyActiveVentIfIntact()

	local existing = titan:FindFirstChild("OverloadHeatVent")
	if existing then
		existing:Destroy()
	end

	local ventPos = TitanConfig.PIT_CENTER + VENT_OFFSET
	_ventLastPos = ventPos

	local vent = Instance.new("Part")
	vent.Name = "OverloadHeatVent"
	vent.Size = VENT_SIZE
	vent.CFrame = CFrame.new(ventPos)
	vent.Anchored = true
	vent.CanCollide = true
	vent.Material = Enum.Material.Neon
	vent.Color = Color3.fromRGB(255, 118, 24)
	vent:SetAttribute("IsBreakGroup", true)
	vent:SetAttribute("IsOverloadVent", true)
	vent:SetAttribute("BreakGroupId", "OverloadHeatVent")
	vent:SetAttribute("DisplayName", "⚡ OVERLOAD HITZEVENT [3×]")
	vent:SetAttribute("Hp", VENT_MAX_HP)
	vent:SetAttribute("MaxHp", VENT_MAX_HP)
	vent:SetAttribute("Value", VENT_VALUE)
	vent:SetAttribute("Weight", VENT_WEIGHT)
	vent.Parent = titan

	local ventVis = AssetRegistry.cloneVisual(
		AssetRegistry.NAMES.OverloadHeatVent,
		vent.CFrame,
		vent,
		{ anchored = true, canCollide = false, color = Color3.fromRGB(255, 122, 28) }
	)
	if ventVis then
		ventVis.Name = "BreakGroupVisual"
		vent.Transparency = 0.85
	end

	local light = Instance.new("PointLight")
	light.Name = "OverloadVentFX"
	light.Color = Color3.fromRGB(255, 130, 35)
	light.Brightness = 2.4
	light.Range = 20
	light.Parent = vent

	local hl = Instance.new("Highlight")
	hl.Name = "OverloadVentFX"
	hl.FillColor = Color3.fromRGB(255, 120, 20)
	hl.FillTransparency = 0.42
	hl.OutlineColor = Color3.fromRGB(255, 235, 140)
	hl.Parent = vent

	local fill = _attachVentBillboard(vent)
	_ventPart = vent
	_ventFillBar = fill
	_ventOpen = true
	_ventStageEndsAt = now + VENT_OPEN_DURATION
	_ventLastBroadcastSec = math.ceil(VENT_OPEN_DURATION)

	_ventHpConn = vent:GetAttributeChangedSignal("Hp"):Connect(function()
		if _ventPart ~= vent then
			return
		end
		local curHp = math.max(0, (vent:GetAttribute("Hp") :: number?) or 0)
		local ratio = math.clamp(curHp / VENT_MAX_HP, 0, 1)
		if _ventFillBar and _ventFillBar.Parent then
			_ventFillBar.Size = UDim2.fromScale(ratio, 1)
		end
		if _ventOpen and curHp > 0 then
			_broadcastState()
		end
	end)

	_ventBreakConn = vent:GetAttributeChangedSignal("IsBreakGroup"):Connect(function()
		if _ventPart ~= vent or not _ventOpen then
			return
		end
		if vent:GetAttribute("IsBreakGroup") ~= true then
			_onHeatVentDestroyed(os.clock())
		end
	end)
end

_onHeatVentDestroyed = function(now: number): ()
	if not _ventOpen then
		return
	end
	local burstPos = _ventLastPos
	if _ventPart and _ventPart.Parent then
		burstPos = _ventPart.Position
	end

	_disconnectVentSignals()
	_ventPart = nil
	_ventOpen = false
	_ventStageEndsAt = now + VENT_CLOSED_DURATION
	_ventLastBroadcastSec = -1

	local pulsePayload: Remotes.WorldEventPulsePayload = {
		kind = "OverloadVentBurst",
		position = burstPos,
		radius = 36,
		color = Color3.fromRGB(255, 132, 32),
	}
	Remotes.get("WorldEventPulse"):FireAllClients(pulsePayload)

	local animPayload: Remotes.TitanAnimEventPayload = {
		animKind = "HitFlinch",
		duration = 0.55,
		intensity = 1.0,
		side = nil,
	}
	Remotes.get("TitanAnimEvent"):FireAllClients(animPayload)

	local feedPayload: Remotes.ActionFeedPayload = {
		text = "⚡ OVERLOAD-HITZEVENT ZERSTÖRT — 3× BONUS-LOOT!",
		color = Color3.fromRGB(255, 155, 45),
	}
	Remotes.get("ActionFeed"):FireAllClients(feedPayload)

	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if not character then
			continue
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
			if (hrp.Position - burstPos).Magnitude <= 75 then
				ContractService.recordOverloadVentDestroyed(player)
			end
		end
	end

	local ueberladen = MutationConfig.get("Ueberladen")
	for i = 1, 2 do
		local xOffset = if i == 1 then -3.0 else 3.0
		local dropPos = burstPos + Vector3.new(xOffset, 1.8, 3.2)
		CarryService.spawnDropAtPosition({
			id = HttpService:GenerateGUID(false),
			name = ueberladen.prefix .. "Overload-Schrottbarren",
			value = math.round(120 * ueberladen.multiplier),
			weight = 7,
			isCore = false,
			passiveCashPerSec = 0,
			mutationId = ueberladen.id,
			mutationColor = ueberladen.color,
		}, dropPos)
	end

	_broadcastState()
end

local function _setPitGratesOverheated(active: boolean): ()
	if type((WorldBuilderService :: any).setPitGratesOverheated) == "function" then
		(WorldBuilderService :: any).setPitGratesOverheated(active)
	end
end

local function _setArenaFloodlightMode(mode: string): ()
	if type((WorldBuilderService :: any).setArenaFloodlightMode) == "function" then
		(WorldBuilderService :: any).setArenaFloodlightMode(mode)
	end
end

local function _setHazardSirensActive(mode: "Idle" | "Overload" | "Critical"): ()
	if _lastSirenMode == mode then
		return
	end
	_lastSirenMode = mode
	if type((WorldBuilderService :: any).setHazardSirensActive) == "function" then
		(WorldBuilderService :: any).setHazardSirensActive(mode)
	end
end

local function _resolveActiveSirenMode(titan: Model): "Overload" | "Critical"
	local integrity = titan:GetAttribute("IntegrityPercent")
	if (typeof(integrity) == "number" and integrity <= 20) or _geyserStage == "Active" then
		return "Critical"
	end
	return "Overload"
end

local function _updateArenaStatusPylons(title: string, subtitle: string, color: Color3): ()
	if type((WorldBuilderService :: any).updateArenaStatusPylons) == "function" then
		(WorldBuilderService :: any).updateArenaStatusPylons(title, subtitle, color)
	end
end

local function _setMagneticSurgeState(state: "Idle" | "Charging" | "Surge"): ()
	Workspace:SetAttribute("MagneticSurgeState", state)
	if type((WorldBuilderService :: any).setMagneticArcCoilsState) == "function" then
		(WorldBuilderService :: any).setMagneticArcCoilsState(state)
	end
	if state == "Charging" then
		local feedPayload: Remotes.ActionFeedPayload = {
			text = "⚡ MAGNETIC SURGE — SPULEN LADEN AUF (2.5s)! Ab in die Luft!",
			color = Color3.fromRGB(255, 185, 55),
		}
		Remotes.get("ActionFeed"):FireAllClients(feedPayload)
	elseif state == "Surge" then
		local feedPayload: Remotes.ActionFeedPayload = {
			text = "⚡ MAGNETIC SURGE AKTIV (4.0s) — +20% MAGNET-OVERCHARGE IN DER LUFT!",
			color = Color3.fromRGB(95, 235, 255),
		}
		Remotes.get("ActionFeed"):FireAllClients(feedPayload)
	end
end

local function _processMagneticSurgeGroundImpulses(now: number): ()
	for _, player in ipairs(Players:GetPlayers()) do
		local lastImpulse = _magneticImpulseCooldown[player]
		if lastImpulse and now - lastImpulse < MAGNETIC_SURGE_IMPULSE_COOLDOWN then
			continue
		end

		local character = player.Character
		if not character then
			continue
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local hum = character:FindFirstChildOfClass("Humanoid")
		if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 then
			continue
		end
		if hum.FloorMaterial == Enum.Material.Air then
			continue
		end

		local pos = hrp.Position
		if pos.Y >= MAGNETIC_SURGE_PIT_MAX_Y then
			continue
		end
		local dx = pos.X - TitanConfig.PIT_CENTER.X
		local dz = pos.Z - TitanConfig.PIT_CENTER.Z
		if (dx * dx + dz * dz) > (TitanConfig.PIT_RADIUS * TitanConfig.PIT_RADIUS) then
			continue
		end

		_magneticImpulseCooldown[player] = now
		local outward = Vector3.new(dx, 0, dz)
		local outDir = if outward.Magnitude > 0.01 then outward.Unit else Vector3.new(0, 0, 1)
		hum.Jump = true
		hrp.AssemblyLinearVelocity = Vector3.new(outDir.X * 22, 34, outDir.Z * 22)
		PlayerDataService.sendToast(
			player,
			"⚡ MAGNET-IMPULS! Geh in die Luft für +20% Schaden!",
			Color3.fromRGB(95, 235, 255)
		)
	end
end

local function _activate(titan: Model, now: number): ()
	_active = true
	_trackedTitan = titan

	_geyserStage = "Telegraph"
	_geyserTelegraph = true
	_geyserActive = false
	_geyserStageEndsAt = now + GEYSER_TELEGRAPH_DURATION

	_magneticSurgeStage = "Charging"
	_magneticSurgeStageEndsAt = now + MAGNETIC_SURGE_CHARGE_DURATION
	_setMagneticSurgeState("Charging")

	_setPitGratesOverheated(true)
	_setArenaFloodlightMode("Overload")
	_setHazardSirensActive(_resolveActiveSirenMode(titan))
	_updateArenaStatusPylons(
		"⚡ OVERLOAD-PHASE",
		"REAKTOR-HITZE +25% · GEYSIRE AKTIV",
		Color3.fromRGB(255, 105, 32)
	)
	_openHeatVent(titan, now)
	_broadcastState()
end

local function _deactivate(): ()
	if not _active and not _ventPart then
		return
	end
	_active = false
	_destroyActiveVentIfIntact()
	_ventOpen = false
	_ventStageEndsAt = 0
	_ventLastBroadcastSec = -1
	_geyserStage = "Idle"
	_geyserActive = false
	_geyserTelegraph = false
	_geyserStageEndsAt = 0
	_magneticSurgeStage = "Idle"
	_magneticSurgeStageEndsAt = 0
	_setMagneticSurgeState("Idle")
	_setPitGratesOverheated(false)
	_setArenaFloodlightMode("Idle")
	_setHazardSirensActive("Idle")
	_updateArenaStatusPylons("TITAN AKTIV", "ARENA NOMINAL · BEREIT", Color3.fromRGB(70, 230, 255))
	_broadcastState()
end

local function _processGeyserLaunches(now: number): ()
	for _, player in ipairs(Players:GetPlayers()) do
		local lastLaunch = _geyserLaunchCooldown[player]
		if lastLaunch and now - lastLaunch < GEYSER_LAUNCH_COOLDOWN then
			continue
		end

		local character = player.Character
		if not character then
			continue
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local hum = character:FindFirstChildOfClass("Humanoid")
		if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 then
			continue
		end

		local pos = hrp.Position
		if pos.Y >= GEYSER_MAX_Y then
			continue
		end

		for _, gPos in ipairs(GEYSER_POSITIONS) do
			local dx = pos.X - gPos.X
			local dz = pos.Z - gPos.Z
			if (dx * dx + dz * dz) <= (GEYSER_LAUNCH_RADIUS * GEYSER_LAUNCH_RADIUS) then
				_geyserLaunchCooldown[player] = now
				local inward = Vector3.new(
					TitanConfig.PIT_CENTER.X - gPos.X,
					0,
					TitanConfig.PIT_CENTER.Z - gPos.Z
				)
				local inwardDir = if inward.Magnitude > 0.01
					then inward.Unit
					else Vector3.new(0, 0, -1)
				hum.Jump = true
				hrp.AssemblyLinearVelocity = Vector3.new(inwardDir.X * 16, 68, inwardDir.Z * 16)
				local expiresAt = os.clock() + 4.5
				player:SetAttribute("AirborneBoostUntil", expiresAt)
				local boostPayload: Remotes.AerialBoostPayload = {
					active = true,
					expiresAt = expiresAt,
					source = "SteamGeyser",
				}
				Remotes.get("AerialBoostState"):FireClient(player, boostPayload)
				PlayerDataService.sendToast(
					player,
					"◆ DAMPFGEYSIR-BOOST! High-Ground-Cut aktiv!",
					Color3.fromRGB(95, 240, 255)
				)
				break
			end
		end
	end
end

local function _step(now: number): ()
	local titan = _getActiveTitan()
	if titan ~= _trackedTitan then
		if _active then
			_deactivate()
		end
		_trackedTitan = titan
	end

	-- O76: Ueberlast-Phase (grelles Licht, vier Banner) ist aus; Tests erzwingen sie weiterhin
	local shouldActive = _shouldBeActive(titan)
		and (
			FeatureFlags.OVERLOAD_PHASE
			or _forcedOverload
			or Workspace:GetAttribute("ForceOverloadPhase") == true
		)
	if shouldActive and not _active and titan then
		_activate(titan, now)
		return
	elseif not shouldActive and _active then
		_deactivate()
		return
	end

	if not _active or not _trackedTitan then
		return
	end

	local stateDirty = false

	-- 3× Overload Heat Vent cycle
	if _ventOpen then
		local vent = _ventPart
		if
			not vent
			or vent.Parent ~= _trackedTitan
			or vent:GetAttribute("IsBreakGroup") ~= true
		then
			_onHeatVentDestroyed(now)
			-- _onHeatVentDestroyed already broadcasts
		elseif now >= _ventStageEndsAt then
			_destroyActiveVentIfIntact()
			_ventOpen = false
			_ventStageEndsAt = now + VENT_CLOSED_DURATION
			_ventLastBroadcastSec = -1
			stateDirty = true
		else
			local remSec = math.max(0, math.ceil(_ventStageEndsAt - now))
			if remSec ~= _ventLastBroadcastSec then
				_ventLastBroadcastSec = remSec
				stateDirty = true
			end
		end
	else
		if now >= _ventStageEndsAt then
			_openHeatVent(_trackedTitan, now)
			stateDirty = true
		end
	end

	-- High-Pressure Steam Geyser cycle
	if _geyserStage == "Telegraph" and now >= _geyserStageEndsAt then
		_geyserStage = "Active"
		_geyserTelegraph = false
		_geyserActive = true
		_geyserStageEndsAt = now + GEYSER_ACTIVE_DURATION
		stateDirty = true
	elseif _geyserStage == "Active" and now >= _geyserStageEndsAt then
		_geyserStage = "Cooldown"
		_geyserTelegraph = false
		_geyserActive = false
		local mutatorId = _trackedTitan:GetAttribute("TitanMutatorId")
		local geyserCooldown = if mutatorId == "HOCHDRUCK" then 3.0 else GEYSER_COOLDOWN_DURATION
		_geyserStageEndsAt = now + geyserCooldown
		stateDirty = true
	elseif _geyserStage == "Cooldown" and now >= _geyserStageEndsAt then
		_geyserStage = "Telegraph"
		_geyserTelegraph = true
		_geyserActive = false
		_geyserStageEndsAt = now + GEYSER_TELEGRAPH_DURATION
		stateDirty = true
	end

	if stateDirty then
		_broadcastState()
	end

	_setHazardSirensActive(_resolveActiveSirenMode(_trackedTitan))

	if _geyserActive then
		_processGeyserLaunches(now)
	end

	-- Magnetic Surge cycle (2.5s Charging -> 4.0s Surge -> 5.0s Cooldown)
	if _magneticSurgeStage == "Charging" and now >= _magneticSurgeStageEndsAt then
		_magneticSurgeStage = "Surge"
		_magneticSurgeStageEndsAt = now + MAGNETIC_SURGE_ACTIVE_DURATION
		_setMagneticSurgeState("Surge")
	elseif _magneticSurgeStage == "Surge" and now >= _magneticSurgeStageEndsAt then
		_magneticSurgeStage = "Cooldown"
		_magneticSurgeStageEndsAt = now + MAGNETIC_SURGE_COOLDOWN_DURATION
		_setMagneticSurgeState("Idle")
	elseif _magneticSurgeStage == "Cooldown" and now >= _magneticSurgeStageEndsAt then
		_magneticSurgeStage = "Charging"
		_magneticSurgeStageEndsAt = now + MAGNETIC_SURGE_CHARGE_DURATION
		_setMagneticSurgeState("Charging")
	end

	if _magneticSurgeStage == "Surge" then
		_processMagneticSurgeGroundImpulses(now)
	end
end

function OverloadPhaseService.setForcedOverload(enabled: boolean): ()
	_forcedOverload = enabled
	_step(os.clock())
end

function OverloadPhaseService.isActive(): boolean
	return _active
end

function OverloadPhaseService.init(): ()
	Players.PlayerAdded:Connect(function(player: Player)
		task.defer(function()
			if player.Parent then
				Remotes.get("OverloadPhaseState"):FireClient(player, _buildPayload())
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_geyserLaunchCooldown[player] = nil
		_magneticImpulseCooldown[player] = nil
	end)

	Workspace:SetAttribute("MagneticSurgeState", "Idle")

	Workspace:GetAttributeChangedSignal("ForceOverloadPhase"):Connect(function()
		_step(os.clock())
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("OverloadPhaseService", function()
				_step(os.clock())
				task.wait(TICK_INTERVAL)
			end)
		end
	end)
end

return OverloadPhaseService
