--!strict

-- Overhaul 72/74: Katapulte (Hub -> Pit/Rust Canyon, Rueckkehr-Pad Pit -> Hub).
-- Keine Gameplay-Service-Requires (Zyklus-Gesetz); nur Shared + PlayerDataService + SecurityAudit.
-- O74: 3 Whitelist-Ziele (Server haelt den Index, nie Positionen vom Client), Telegraph,
-- Bogen-Verifikation per Raycast, Perfect Landing (XP, Cooldown, kein Cash), Rueckkehr-Pad.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Overhaul74Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul74Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local Unlocks = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("Unlocks")
)

local CatapultService = {}

local _lockedHintAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local ACCENT = Color3.fromRGB(255, 165, 48)
local RETURN_ACCENT = Color3.fromRGB(0, 235, 255)

local _cooldowns: { [Player]: number } = {}
local _promptLimiter = SecurityAudit.createLimiter("CatapultLaunch", 2, 0.5)
local _cycleLimiter = SecurityAudit.createLimiter("CatapultCycle", 3, 1)
local _dwelling: { [Player]: boolean } = {}
local _targetIndex: { [Player]: number } = {}
local _lastPerfectAt: { [Player]: number } = {}
local _roots: { Model } = {}

local function _makePart(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	parent: Instance,
	canCollide: boolean
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = canCollide
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Prueft, ob der Wurfbogen frei von kollidierenden Hindernissen ist (letzte Sekundenbruchteile = Landung).
local function _arcClear(
	origin: Vector3,
	target: Vector3,
	flight: number,
	character: Model?
): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = {}
	for _, root in ipairs(_roots) do
		table.insert(ignore, root)
	end
	if character then
		table.insert(ignore, character)
	end
	params.FilterDescendantsInstances = ignore

	local gravity = Workspace.Gravity
	local chest = Vector3.new(0, 3, 0)
	local prev = origin + chest
	local samples = Overhaul74Config.ARC_SAMPLES
	for i = 1, samples do
		local t = flight * i / samples
		if t > flight - Overhaul74Config.ARC_SKIP_TAIL_SEC then
			break
		end
		local point = Overhaul74Config.arcPoint(origin, target, flight, gravity, t) + chest
		local hit = Workspace:Raycast(prev, point - prev, params)
		if hit and hit.Instance.CanCollide then
			return false
		end
		prev = point
	end
	return true
end

local function _evaluateLanding(player: Player, target: Vector3): ()
	local alive, hrp = SecurityAudit.isAlive(player)
	if not player.Parent or not alive or not hrp then
		return
	end
	local landPayload: Remotes.CatapultLaunchFxPayload = {
		origin = hrp.Position,
		target = hrp.Position,
		flightTime = 0,
	}
	Remotes.get("CatapultLandFx"):FireClient(player, landPayload)

	if
		math.abs(hrp.Position.Y - target.Y) <= 8
		and Overhaul74Config.isPerfectLanding(hrp.Position, target)
	then
		local now = os.clock()
		if
			now - (_lastPerfectAt[player] or -math.huge) >= Overhaul74Config.PERFECT_COOLDOWN_SEC
		then
			_lastPerfectAt[player] = now
			PlayerDataService.addSeasonXp(player, Overhaul74Config.PERFECT_XP)
			PlayerDataService.sendToast(
				player,
				string.format("★ PERFECT LANDING +%d XP", Overhaul74Config.PERFECT_XP),
				Color3.fromRGB(255, 215, 70)
			)
		end
	end
end

type PadSpec = {
	padPos: Vector3,
	isReturn: boolean,
	fixed: { pos: Vector3, flight: number, label: string }?,
}

-- Liefert Ziel und Flugzeit fuer diesen Pad (Hub: Spieler-Index; Rueckkehr: festes Ziel)
local function _resolveTarget(player: Player, spec: PadSpec): (Vector3, number, string)
	if spec.fixed then
		return spec.fixed.pos, spec.fixed.flight, spec.fixed.label
	end
	if spec.isReturn then
		return Overhaul74Config.RETURN_TARGET, Overhaul74Config.RETURN_FLIGHT, "HUB"
	end
	local def = Overhaul74Config.getTarget(_targetIndex[player] or 1)
	return def.pos, def.flight, def.label
end

local function _tryLaunch(player: Player, spec: PadSpec): boolean
	local alive, hrp = SecurityAudit.isAlive(player)
	if not alive or not hrp then
		return false
	end
	if
		not SecurityAudit.isWithinDistance(
			player,
			spec.padPos,
			Overhaul72Config.CATAPULT_MAX_DISTANCE,
			"CatapultLaunch"
		)
	then
		return false
	end
	local now = os.clock()
	local last = _cooldowns[player]
	if last and (now - last) < Overhaul72Config.CATAPULT_COOLDOWN_SEC then
		return false
	end
	if PlayerDataService.isCarryingCore(player) then
		PlayerDataService.sendToast(
			player,
			"■ Kern-Träger können nicht katapultiert werden!",
			Color3.fromRGB(255, 120, 90)
		)
		return false
	end
	if not _promptLimiter.consume(player, 1) then
		return false
	end

	local target, flight, label = _resolveTarget(player, spec)
	if not _arcClear(hrp.Position, target, flight, player.Character) then
		PlayerDataService.sendToast(
			player,
			string.format("■ Flugbahn zu %s blockiert!", label),
			Color3.fromRGB(255, 120, 90)
		)
		return false
	end
	_cooldowns[player] = now

	local telegraph = Overhaul74Config.TELEGRAPH_SEC
	local origin = hrp.Position
	local payload: Remotes.CatapultLaunchFxPayload = {
		origin = origin,
		target = target,
		flightTime = flight,
		telegraphSec = telegraph,
	}
	Remotes.get("CatapultLaunchFx"):FireClient(player, payload)

	task.delay(telegraph, function()
		-- Zustand nach dem Telegraph erneut pruefen (Tod/Leave/Wegbewegen)
		if not player.Parent then
			return
		end
		local stillAlive, launchHrp = SecurityAudit.isAlive(player)
		if not stillAlive or not launchHrp then
			return
		end
		if (launchHrp.Position - origin).Magnitude > Overhaul72Config.CATAPULT_MAX_DISTANCE then
			return
		end
		launchHrp.AssemblyLinearVelocity = Overhaul72Config.computeLaunchVelocity(
			launchHrp.Position,
			target,
			flight,
			Workspace.Gravity
		)
		player:SetAttribute(
			"CatapultLaunchUntil",
			os.clock() + Overhaul72Config.CATAPULT_LAUNCH_ATTR_SEC
		)
		task.delay(Overhaul72Config.CATAPULT_LAUNCH_ATTR_SEC, function()
			if player.Parent and (player:GetAttribute("CatapultLaunchUntil") :: number?) ~= nil then
				local untilT = player:GetAttribute("CatapultLaunchUntil") :: number
				if os.clock() >= untilT then
					player:SetAttribute("CatapultLaunchUntil", nil)
				end
			end
		end)
		task.delay(flight + Overhaul73Config.CATAPULT_LAND_FX_DELAY_SEC, function()
			_evaluateLanding(player, target)
		end)
	end)
	return true
end

-- O76: Katapult auf der Insel; gleiche Pruefungen wie die alten Katapulte
function CatapultService.launchFromIslandPad(hit: BasePart, padPos: Vector3, target: Vector3): ()
	local character = hit.Parent
	if not character or not character:IsA("Model") or hit.Name ~= "HumanoidRootPart" then
		return
	end
	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end
	local session = PlayerDataService.get(player)
	if not session or not Unlocks.compute(session.profile).Catapult then
		local now = os.clock()
		if now - (_lockedHintAt[player] or 0) > 4 then
			_lockedHintAt[player] = now
			PlayerDataService.sendToast(
				player,
				"Erst 1 Titan besiegen!",
				Color3.fromRGB(255, 190, 90)
			)
		end
		return
	end
	_tryLaunch(player, {
		padPos = padPos,
		isReturn = false,
		fixed = { pos = target, flight = 1.3, label = "TITAN" },
	})
end

local function _buildCatapult(
	modelName: string,
	spec: PadSpec,
	faceTarget: Vector3,
	accent: Color3,
	hint: string
): Part
	local existing = Workspace:FindFirstChild(modelName)
	if existing then
		existing:Destroy()
	end

	local model = Instance.new("Model")
	model.Name = modelName
	model.Parent = Workspace
	table.insert(_roots, model)

	local pos = spec.padPos
	local dir = Vector3.new(faceTarget.X - pos.X, 0, faceTarget.Z - pos.Z).Unit
	local baseCF = CFrame.lookAt(pos, pos + dir)

	_makePart(
		"CatapultBase",
		Vector3.new(14, 1.4, 14),
		baseCF * CFrame.new(0, -0.3, 0),
		Color3.fromRGB(62, 70, 84),
		Enum.Material.DiamondPlate,
		model,
		true
	)

	local pad = _makePart(
		"CatapultPad",
		Vector3.new(9, 0.5, 9),
		baseCF * CFrame.new(0, 0.65, 0),
		accent,
		Enum.Material.Neon,
		model,
		true
	)
	pad.Transparency = 0.15

	-- Arm: erhoeht, zeigt zum Ziel; wird clientseitig beim Launch geschwungen (CombatVfxController)
	_makePart(
		"CatapultArm",
		Vector3.new(2.4, 1.6, 16),
		baseCF * CFrame.new(0, 3.2, -1) * CFrame.Angles(math.rad(-28), 0, 0),
		Color3.fromRGB(215, 135, 40),
		Enum.Material.Metal,
		model,
		false
	)
	_makePart(
		"CatapultCounterweight",
		Vector3.new(4.6, 3.8, 4.6),
		baseCF * CFrame.new(0, 1.8, 6.4),
		Color3.fromRGB(80, 86, 96),
		Enum.Material.Metal,
		model,
		true
	)
	for i = 1, 3 do
		local chevron = _makePart(
			"CatapultChevron_" .. tostring(i),
			Vector3.new(5.4, 0.2, 1.1),
			baseCF * CFrame.new(0, 0.95, -4.2 - (i - 1) * 3.4),
			accent,
			Enum.Material.Neon,
			model,
			false
		)
		chevron.CanQuery = false
		chevron.CanTouch = false
	end

	local light = Instance.new("PointLight")
	light.Color = accent
	light.Brightness = 2
	light.Range = 26
	light.Shadows = false
	light.Parent = pad

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CatapultLaunchPrompt"
	prompt.ActionText = "LAUNCH"
	prompt.ObjectText = if spec.isReturn then "Rueckkehr-Katapult" else "Hub-Katapult"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = pad
	prompt.Triggered:Connect(function(player: Player)
		_tryLaunch(player, spec)
	end)

	if not spec.isReturn then
		-- Ziel-Wechsel: Server haelt den Index pro Spieler (Whitelist), Rate-Limiter + Distanz-Check
		local cyclePrompt = Instance.new("ProximityPrompt")
		cyclePrompt.Name = "CatapultCyclePrompt"
		cyclePrompt.ActionText = "ZIEL WECHSELN"
		cyclePrompt.ObjectText = "Hub-Katapult"
		cyclePrompt.KeyboardKeyCode = Enum.KeyCode.F
		cyclePrompt.HoldDuration = 0
		cyclePrompt.MaxActivationDistance = 10
		cyclePrompt.RequiresLineOfSight = false
		cyclePrompt.UIOffset = Vector2.new(0, 64)
		cyclePrompt.Parent = pad
		cyclePrompt.Triggered:Connect(function(player: Player)
			local alive = SecurityAudit.isAlive(player)
			if not alive then
				return
			end
			if not SecurityAudit.isWithinDistance(player, spec.padPos, 16, "CatapultCycle") then
				return
			end
			if not _cycleLimiter.consume(player, 1) then
				return
			end
			local nextIdx = Overhaul74Config.nextTargetIndex(_targetIndex[player] or 1)
			_targetIndex[player] = nextIdx
			local def = Overhaul74Config.getTarget(nextIdx)
			PlayerDataService.sendToast(
				player,
				string.format("⚡ Katapult-Ziel: %s", def.label),
				Color3.fromRGB(255, 165, 48)
			)
		end)
	end

	-- Touch-Pad: nur nach kurzer Stehzeit (kein Auto-Launch beim Vorbeilaufen)
	pad.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player or _dwelling[player] then
			return
		end
		_dwelling[player] = true
		task.delay(Overhaul73Config.CATAPULT_DWELL_SEC, function()
			_dwelling[player] = nil
			if not player.Parent then
				return
			end
			local alive, hrp = SecurityAudit.isAlive(player)
			if not alive or not hrp then
				return
			end
			local planar = Vector3.new(
				hrp.Position.X - spec.padPos.X,
				0,
				hrp.Position.Z - spec.padPos.Z
			).Magnitude
			if planar <= Overhaul73Config.CATAPULT_DWELL_RADIUS then
				_tryLaunch(player, spec)
			end
		end)
	end)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "CatapultBillboard"
	billboard.Size = UDim2.fromOffset(230, 44)
	billboard.StudsOffset = Vector3.new(0, 8, 0)
	billboard.AlwaysOnTop = false
	billboard.LightInfluence = 0
	billboard.MaxDistance = 90
	billboard.Adornee = pad
	billboard.Parent = pad

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 18
	label.TextColor3 = accent
	label.TextStrokeTransparency = 0.4
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = hint
	label.Parent = billboard
	return pad
end

-- Fuer AdminTestService: berechnet Startgeschwindigkeit/Landepunkt ohne Spieler zu bewegen.
function CatapultService.simulateLaunchForTest(): (Vector3, Vector3)
	local def = Overhaul74Config.getTarget(1)
	local origin = Overhaul72Config.CATAPULT_PAD_POS
	local velocity =
		Overhaul72Config.computeLaunchVelocity(origin, def.pos, def.flight, Workspace.Gravity)
	local landing = origin
		+ velocity * def.flight
		- Vector3.new(0, 0.5 * Workspace.Gravity * def.flight * def.flight, 0)
	return velocity, landing
end

-- Fuer Smoke: prueft alle Whitelist-Ziele + Rueckkehr auf freie Boegen (Welt muss gebaut sein).
function CatapultService.verifyAllArcs(): (boolean, string)
	local origin = Overhaul72Config.CATAPULT_PAD_POS
	for _, def in ipairs(Overhaul74Config.CATAPULT_TARGETS) do
		if not _arcClear(origin, def.pos, def.flight, nil) then
			return false, def.id
		end
	end
	if
		not _arcClear(
			Overhaul74Config.RETURN_PAD_POS,
			Overhaul74Config.RETURN_TARGET,
			Overhaul74Config.RETURN_FLIGHT,
			nil
		)
	then
		return false, "Return"
	end
	return true, ""
end

-- Nur Studio: Ziel fuer Flugtests setzen (im Live-Spiel ohne Wirkung)
function CatapultService.setTargetForTest(player: Player, index: number): ()
	if RunService:IsStudio() then
		_targetIndex[player] = math.clamp(math.floor(index), 1, #Overhaul74Config.CATAPULT_TARGETS)
	end
end

function CatapultService.getDebugCounts(): { [string]: number }
	local function count(t: { [Player]: any }): number
		local n = 0
		for _ in pairs(t) do
			n += 1
		end
		return n
	end
	return {
		cooldowns = count(_cooldowns),
		dwelling = count(_dwelling),
		targetIndex = count(_targetIndex),
		lastPerfectAt = count(_lastPerfectAt),
	}
end

function CatapultService.isBuilt(): boolean
	local model = Workspace:FindFirstChild("HubCatapult")
	if not model then
		return false
	end
	local pad = model:FindFirstChild("CatapultPad")
	return pad ~= nil and pad:FindFirstChildOfClass("ProximityPrompt") ~= nil
end

function CatapultService.init(): ()
	table.clear(_roots)
	_buildCatapult(
		"HubCatapult",
		{ padPos = Overhaul72Config.CATAPULT_PAD_POS, isReturn = false },
		Overhaul72Config.CATAPULT_TARGET_POS,
		ACCENT,
		"⚡ [E] LAUNCH  ·  [F] ZIEL"
	)
	_buildCatapult(
		"PitReturnCatapult",
		{ padPos = Overhaul74Config.RETURN_PAD_POS, isReturn = true },
		Overhaul74Config.RETURN_TARGET,
		RETURN_ACCENT,
		"⚡ [E] ZURUECK ZUM HUB"
	)
	Players.PlayerRemoving:Connect(function(player: Player)
		_cooldowns[player] = nil
		_dwelling[player] = nil
		_targetIndex[player] = nil
		_lastPerfectAt[player] = nil
		_promptLimiter.clear(player)
		_cycleLimiter.clear(player)
	end)
end

return CatapultService
