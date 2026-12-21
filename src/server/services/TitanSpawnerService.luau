--!strict

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TitanVisuals = require(script.Parent:WaitForChild("TitanVisuals"))
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local CoopEventConfig = require(Shared:WaitForChild("config"):WaitForChild("CoopEventConfig"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local QuestService = require(script.Parent:WaitForChild("QuestService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local TeamGoalService = require(script.Parent:WaitForChild("TeamGoalService"))
local CoopExtractionService = require(script.Parent:WaitForChild("CoopExtractionService"))
local RaidRewardService = require(script.Parent:WaitForChild("RaidRewardService"))
local TitanCannonService = require(script.Parent:WaitForChild("TitanCannonService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

type PartHealthUI = {
	fill: Frame,
	text: TextLabel,
}

type TitanMutatorDef = {
	id: string,
	displayName: string,
	badgeText: string,
	accentColor: Color3,
	cashBonusPct: number,
	luckBonusPct: number,
}

local TITAN_MUTATORS: { TitanMutatorDef } = {
	{
		id = "HOCHDRUCK",
		displayName = "HOCHDRUCK",
		badgeText = "HOCHDRUCK (+25% Geld, schnelle Geysire)",
		accentColor = Color3.fromRGB(70, 235, 255),
		cashBonusPct = 25,
		luckBonusPct = 10,
	},
	{
		id = "GEPANZERT",
		displayName = "GEPANZERT",
		badgeText = "GEPANZERT (+20% Kanonen-HP, +35% Luck)",
		accentColor = Color3.fromRGB(255, 165, 55),
		cashBonusPct = 15,
		luckBonusPct = 35,
	},
	{
		id = "UEBERLADEN",
		displayName = "ÜBERLADEN",
		badgeText = "ÜBERLADEN (Overload ab 55%, +30% Geld)",
		accentColor = Color3.fromRGB(255, 95, 45),
		cashBonusPct = 30,
		luckBonusPct = 20,
	},
	{
		id = "GOLDRAUSCH",
		displayName = "GOLDRAUSCH",
		badgeText = "GOLDRAUSCH (+40% Geld, +25% Luck)",
		accentColor = Color3.fromRGB(255, 215, 65),
		cashBonusPct = 40,
		luckBonusPct = 25,
	},
}

local TitanSpawnerService = {}

local _activeTitanModel: Model? = nil
local _currentClass: TitanConfig.TitanClassDef = TitanConfig.TITAN_CLASSES.MK1_RostKrake
-- O76: ohne Mutatoren traegt jeder Titan diesen neutralen Eintrag
local NEUTRAL_MUTATOR: TitanMutatorDef = {
	id = "KEINER",
	displayName = "",
	badgeText = "",
	accentColor = Color3.fromRGB(255, 255, 255),
	cashBonusPct = 0,
	luckBonusPct = 0,
}
local _currentMutator: TitanMutatorDef = NEUTRAL_MUTATOR
local _partUIs: { [BasePart]: PartHealthUI } = {}
local _titanActive = false
local _totalBreakGroups = 14
local _detachedCount = 0
local _coreExposed = false
local _coreHarvested = false
local _spawnTimestamp = 0
local _nextSpawnAt = 0
local _corePart: BasePart? = nil
local _eyeParts: { BasePart } = {}
local _legsCollapsed = false
local _detachedLegs: { [string]: boolean } = {}
local _cannonParts: { L: BasePart?, R: BasePart? } = { L = nil, R = nil }
local _cannonMaxHp: { L: number, R: number } = { L = 95, R = 95 }
local _lastHitFlinchAt = 0
local _rng = Random.new()
local _onTitanRespawnHandler: (() -> ())? = nil
local _lastPylonThresholdKey: string? = nil
local _lastRareAnnounceAt = 0

export type TitanTelemetrySnapshot = {
	active: boolean,
	tier: number,
	titanName: string,
	rarityLabel: string,
	integrityPercent: number,
	remainingBreakGroups: number,
	totalBreakGroups: number,
	coreExposed: boolean,
	coreHarvested: boolean,
	nextSpawnIn: number,
}

function TitanSpawnerService.setOnTitanRespawnHandler(handler: (() -> ())?): ()
	_onTitanRespawnHandler = handler
end

-- Schild nur kurz nach einem Treffer, sonst haengen die Namen ueber der ganzen Insel
local function _showPartBar(billboard: BillboardGui): ()
	billboard.Enabled = true
	local stamp = os.clock()
	billboard:SetAttribute("HitAt", stamp)
	task.delay(4, function()
		if billboard:GetAttribute("HitAt") == stamp then
			billboard.Enabled = false
		end
	end)
end

local function _attachPartGui(
	part: BasePart,
	title: string,
	hp: number,
	maxHp: number
): PartHealthUI
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(150, 32)
	-- erst beim ersten Treffer zeigen, sonst verdecken die Schilder den ganzen Titan
	bb.Enabled = false
	-- StudsOffset dreht sich mit der Kamera: Z holt das Schild vor das Bauteil.
	bb.StudsOffset = Vector3.new(0, 0, math.max(part.Size.X, part.Size.Z) * 0.5 + 3)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = 75
	bb.Parent = part

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
	bg.BackgroundTransparency = 0.25
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -6, 0.55, 0)
	label.Position = UDim2.fromOffset(3, 1)
	label.BackgroundTransparency = 1
	label.Text = title
	label.TextColor3 = Color3.fromRGB(240, 240, 245)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = bg

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -8, 0.3, 0)
	barBg.Position = UDim2.new(0, 4, 0.62, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(45, 48, 54)
	barBg.BorderSizePixel = 0
	barBg.Parent = bg

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(math.clamp(hp / maxHp, 0, 1), 1)
	fill.BackgroundColor3 = Color3.fromRGB(255, 165, 50)
	fill.BorderSizePixel = 0
	fill.Parent = barBg

	return {
		fill = fill,
		text = label,
	}
end

local function _syncArenaStatusPylonsForState(
	integrity: number,
	remaining: number,
	nextSpawnIn: number,
	force: boolean?
): ()
	if type((WorldBuilderService :: any).updateArenaStatusPylons) ~= "function" then
		return
	end
	if
		type((WorldBuilderService :: any).isArenaStatusPylonPriorityActive) == "function"
		and (WorldBuilderService :: any).isArenaStatusPylonPriorityActive()
	then
		return
	end

	local thresholdKey: string
	local title: string
	local detail: string
	local color: Color3

	local tierPrefix = if _currentClass.tier >= TitanConfig.ENDGAME_MIN_TIER
		then string.format("STUFE %d · ", _currentClass.tier)
		else ""

	if not _titanActive then
		thresholdKey = "RESPAWN"
		title = "RESPAWN"
		detail = string.format("NEUER TITAN IN %ds", nextSpawnIn)
		color = Color3.fromRGB(130, 160, 195)
	elseif integrity <= 15 then
		thresholdKey = "CRITICAL_15"
		title = string.format("KRITISCH · %d%% HP", integrity)
		detail = string.format(
			"%s%s · %d/%d TEILE · KERN-FINALE",
			tierPrefix,
			_currentClass.displayName,
			remaining,
			_totalBreakGroups
		)
		color = Color3.fromRGB(255, 55, 55)
	elseif integrity < 40 then
		thresholdKey = "OVERLOAD_40"
		title = string.format("OVERLOAD · %d%% HP", integrity)
		detail = string.format(
			"%s%s · %d/%d TEILE · REAKTOR KRITISCH",
			tierPrefix,
			_currentClass.displayName,
			remaining,
			_totalBreakGroups
		)
		color = Color3.fromRGB(255, 105, 32)
	elseif integrity <= 50 then
		thresholdKey = "PHASE_50"
		title = string.format("PHASE 50%% · %d%% HP", integrity)
		detail = string.format(
			"%s%s · %d/%d TEILE",
			tierPrefix,
			_currentClass.displayName,
			remaining,
			_totalBreakGroups
		)
		color = Color3.fromRGB(255, 195, 55)
	elseif integrity <= 75 then
		thresholdKey = "PHASE_75"
		title = string.format("TITAN · %d%% HP", integrity)
		detail = string.format(
			"%s%s · %d/%d TEILE",
			tierPrefix,
			_currentClass.displayName,
			remaining,
			_totalBreakGroups
		)
		color = Color3.fromRGB(120, 235, 165)
	else
		thresholdKey = "PHASE_100"
		title = string.format("%sTITAN AKTIV · %d%%", tierPrefix, integrity)
		detail = string.format(
			"%s (%s) · %d%% HP",
			_currentClass.displayName,
			_currentClass.rarityLabel,
			integrity
		)
		color = if _currentClass.tier >= TitanConfig.ENDGAME_MIN_TIER
			then _currentClass.accentColor
			else Color3.fromRGB(70, 230, 255)
	end

	if force or _lastPylonThresholdKey ~= thresholdKey then
		_lastPylonThresholdKey = thresholdKey
		WorldBuilderService.updateArenaStatusPylons(title, detail, color)
	end
end

function TitanSpawnerService.getTelemetrySnapshot(): TitanTelemetrySnapshot
	local remaining = math.max(0, _totalBreakGroups - _detachedCount)
	local integrity = if _totalBreakGroups > 0
		then math.round((remaining / _totalBreakGroups) * 100)
		else 0
	local nextSpawnIn = if not _titanActive and _nextSpawnAt > 0
		then math.max(0, math.ceil(_nextSpawnAt - os.clock()))
		else 0

	return {
		active = _titanActive,
		tier = _currentClass.tier,
		titanName = _currentClass.displayName,
		rarityLabel = _currentClass.rarityLabel,
		integrityPercent = integrity,
		remainingBreakGroups = remaining,
		totalBreakGroups = _totalBreakGroups,
		coreExposed = _coreExposed,
		coreHarvested = _coreHarvested,
		nextSpawnIn = nextSpawnIn,
	}
end

function TitanSpawnerService.refreshStatusPylons(): ()
	local remaining = math.max(0, _totalBreakGroups - _detachedCount)
	local integrity = if _totalBreakGroups > 0
		then math.round((remaining / _totalBreakGroups) * 100)
		else 0
	local nextSpawnIn = if not _titanActive and _nextSpawnAt > 0
		then math.max(0, math.ceil(_nextSpawnAt - os.clock()))
		else 0
	_syncArenaStatusPylonsForState(integrity, remaining, nextSpawnIn, true)
end

local function _broadcastTitanState(): ()
	local remaining = math.max(0, _totalBreakGroups - _detachedCount)
	local integrity = if _totalBreakGroups > 0
		then math.round((remaining / _totalBreakGroups) * 100)
		else 0

	local nextSpawnIn = if not _titanActive and _nextSpawnAt > 0
		then math.max(0, math.ceil(_nextSpawnAt - os.clock()))
		else 0

	local collapseCountdown = 0
	if _titanActive then
		local remainingLife = TitanConfig.MAX_TITAN_LIFETIME - (os.clock() - _spawnTimestamp)
		if remainingLife <= TitanConfig.COLLAPSE_WARNING_SECONDS then
			collapseCountdown = math.max(0, math.ceil(remainingLife))
		end
	end

	local acidLevel, acidRising = WorldBuilderService.getAcidState()

	local payload: Remotes.TitanStatePayload = {
		active = _titanActive,
		classId = _currentClass.id,
		titanName = _currentClass.displayName,
		rarityLabel = _currentClass.rarityLabel,
		cashMultiplier = _currentClass.cashMultiplier,
		integrityPercent = integrity,
		remainingBreakGroups = remaining,
		totalBreakGroups = _totalBreakGroups,
		coreExposed = _coreExposed,
		coreHarvested = _coreHarvested,
		nextSpawnIn = nextSpawnIn,
		collapseCountdown = collapseCountdown,
		timeLeft = if _titanActive
			then math.max(
				0,
				math.ceil(TitanConfig.MAX_TITAN_LIFETIME - (os.clock() - _spawnTimestamp))
			)
			else 0,
		acidLevel = acidLevel,
		acidRising = acidRising,
	}

	if _activeTitanModel and _activeTitanModel.Parent then
		_activeTitanModel:SetAttribute("IntegrityPercent", integrity)
	end
	Workspace:SetAttribute("TitanEnrageActive", _titanActive and integrity < 40)

	Remotes.get("TitanStateSync"):FireAllClients(payload)

	local holoTitle = if _titanActive then _currentClass.displayName else "RESPAWN"
	local holoSub = if not _titanActive
		then string.format("Neuer Titan in %ds", nextSpawnIn)
		elseif _coreExposed then string.format("CORE EXPOSED! (%d%%)", integrity)
		else string.format("%s — %d%%", _currentClass.rarityLabel, integrity)
	local holoCol = if _coreExposed then Color3.fromRGB(255, 65, 65) else _currentClass.accentColor
	WorldBuilderService.updatePitHologram(holoTitle, holoSub, holoCol)
	_syncArenaStatusPylonsForState(integrity, remaining, nextSpawnIn, false)

	local coopCount = 0
	local coopMult = 1.0
	for _, player in ipairs(Players:GetPlayers()) do
		local mult = CoopExtractionService.getSynergyMultiplier(player)
		if mult > 1.0 then
			coopCount += 1
			if mult > coopMult then
				coopMult = mult
			end
		end
	end

	WorldBuilderService.updateTelemetryConsoleDisplay({
		active = _titanActive,
		titanName = _currentClass.displayName,
		rarityLabel = _currentClass.rarityLabel,
		integrityPercent = integrity,
		remainingBreakGroups = remaining,
		totalBreakGroups = _totalBreakGroups,
		coreExposed = _coreExposed,
		coreHarvested = _coreHarvested,
		nextSpawnIn = nextSpawnIn,
		mutatorBadge = _currentMutator.badgeText,
		mutatorColor = _currentMutator.accentColor,
		coopSynergyActive = coopCount >= 2,
		coopPlayerCount = coopCount,
		coopMultiplier = coopMult,
	})
end

local function _fireTitanAnimEvent(
	animKind: string,
	duration: number,
	intensity: number,
	side: string?
): ()
	local payload: Remotes.TitanAnimEventPayload = {
		animKind = animKind,
		duration = duration,
		intensity = intensity,
		side = side,
	}
	Remotes.get("TitanAnimEvent"):FireAllClients(payload)
end

local function _isCannonAlive(part: BasePart?): boolean
	if not _titanActive or not _activeTitanModel or not _activeTitanModel.Parent then
		return false
	end
	if not part or not part.Parent or not part:IsDescendantOf(_activeTitanModel) then
		return false
	end
	if part:GetAttribute("IsBreakGroup") ~= true then
		return false
	end
	local hp = (part:GetAttribute("Hp") :: number?) or 0
	return hp > 0
end

local function _broadcastCannonState(): ()
	local leftPart = _cannonParts.L
	local rightPart = _cannonParts.R
	local leftAlive = _isCannonAlive(leftPart)
	local rightAlive = _isCannonAlive(rightPart)
	local leftHp = if leftAlive and leftPart
		then math.max(0, (leftPart:GetAttribute("Hp") :: number?) or 0)
		else 0
	local rightHp = if rightAlive and rightPart
		then math.max(0, (rightPart:GetAttribute("Hp") :: number?) or 0)
		else 0

	local payload: Remotes.CannonStatePayload = {
		leftHp = leftHp,
		leftMaxHp = _cannonMaxHp.L,
		leftAlive = leftAlive,
		rightHp = rightHp,
		rightMaxHp = _cannonMaxHp.R,
		rightAlive = rightAlive,
		mortarDisabled = (not leftAlive) and not rightAlive,
	}
	Remotes.get("CannonStateSync"):FireAllClients(payload)
end

local function _broadcastMutatorState(targetPlayer: Player?): ()
	local payload: Remotes.TitanMutatorPayload = {
		id = _currentMutator.id,
		displayName = _currentMutator.displayName,
		badgeText = _currentMutator.badgeText,
		accentColor = _currentMutator.accentColor,
		cashBonusPct = _currentMutator.cashBonusPct,
		luckBonusPct = _currentMutator.luckBonusPct,
	}
	if targetPlayer then
		if targetPlayer.Parent then
			Remotes.get("TitanMutatorSync"):FireClient(targetPlayer, payload)
		end
	else
		Remotes.get("TitanMutatorSync"):FireAllClients(payload)
	end
end

function TitanSpawnerService.getAliveCannonCount(): number
	local count = 0
	if _isCannonAlive(_cannonParts.L) then
		count += 1
	end
	if _isCannonAlive(_cannonParts.R) then
		count += 1
	end
	return count
end

function TitanSpawnerService.getCannonPositions(): { Vector3 }
	local positions: { Vector3 } = {}
	local leftPart = _cannonParts.L
	if _isCannonAlive(leftPart) and leftPart then
		local muzzle = leftPart:FindFirstChild("CannonMuzzleTip")
		table.insert(
			positions,
			if muzzle and muzzle:IsA("BasePart") then muzzle.Position else leftPart.Position
		)
	end
	local rightPart = _cannonParts.R
	if _isCannonAlive(rightPart) and rightPart then
		local muzzle = rightPart:FindFirstChild("CannonMuzzleTip")
		table.insert(
			positions,
			if muzzle and muzzle:IsA("BasePart") then muzzle.Position else rightPart.Position
		)
	end
	return positions
end

local function _exposeCore(): ()
	if _coreExposed then
		return
	end
	_coreExposed = true

	if _corePart and _corePart.Parent then
		_corePart:SetAttribute("CoreLocked", false)
		Workspace:SetAttribute("TitanCoreExposed", true)
		_corePart.Color = Color3.fromRGB(0, 235, 255)
		_corePart.Material = Enum.Material.Neon
		local ui = _partUIs[_corePart]
		if ui then
			ui.text.Text = "KERN OFFEN!"
			local billboard = ui.text:FindFirstAncestorOfClass("BillboardGui")
			if billboard then
				billboard.Enabled = true
			end
			ui.text.TextColor3 = Color3.fromRGB(90, 255, 255)
			ui.fill.BackgroundColor3 = Color3.fromRGB(0, 235, 255)
		end
	end

	for _, eye in ipairs(_eyeParts) do
		if eye.Parent then
			eye.Color = Color3.fromRGB(255, 45, 45)
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		PlayerDataService.sendToast(
			player,
			-- Saeure und Geruest gibt es nur im alten Hafen
			if FeatureFlags.ACID_RISE
				then "KERN OFFEN! Säure steigt — hoch auf die Gerüste!"
				else "KERN OFFEN! Schneide ihn heraus!",
			Color3.fromRGB(255, 90, 90)
		)
	end

	_broadcastTitanState()
	_broadcastCannonState()
end

local function _assignCritWeakpoints(): ()
	if not _activeTitanModel then
		return
	end

	local activeCritCount = 0
	local priorityCandidates: { BasePart } = {}
	local candidates: { BasePart } = {}
	for _, desc in ipairs(_activeTitanModel:GetDescendants()) do
		if
			desc:IsA("BasePart")
			and desc:GetAttribute("IsBreakGroup") == true
			and desc:GetAttribute("IsOverloadVent") ~= true
		then
			if desc:GetAttribute("IsCritWeakpoint") == true then
				activeCritCount += 1
			else
				local bgId = (desc:GetAttribute("BreakGroupId") :: string?) or desc.Name
				if
					_currentClass.tier >= TitanConfig.ENDGAME_MIN_TIER
					and (
						string.find(bgId, "AbyssalFocus_") ~= nil
						or string.find(bgId, "SolarReactor_") ~= nil
					)
				then
					table.insert(priorityCandidates, desc)
				else
					table.insert(candidates, desc)
				end
			end
		end
	end

	while activeCritCount < 2 and (#priorityCandidates > 0 or #candidates > 0) do
		local chosen: BasePart
		if #priorityCandidates > 0 then
			local pickIdx = _rng:NextInteger(1, #priorityCandidates)
			chosen = table.remove(priorityCandidates, pickIdx) :: BasePart
		else
			local pickIdx = _rng:NextInteger(1, #candidates)
			chosen = table.remove(candidates, pickIdx) :: BasePart
		end
		chosen:SetAttribute("IsCritWeakpoint", true)
		local hl = Instance.new("Highlight")
		hl.Name = "CritWeakpointFX"
		hl.FillColor = Color3.fromRGB(255, 215, 65)
		-- nur ein Hauch Farbe mit Rand, und nicht durch den Titan hindurch
		hl.FillTransparency = 0.82
		hl.OutlineColor = Color3.fromRGB(255, 196, 40)
		hl.OutlineTransparency = 1
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Parent = chosen
		local ui = _partUIs[chosen]
		if ui then
			ui.text.Text = "SUPER! "
				.. ((chosen:GetAttribute("DisplayName") :: string?) or chosen.Name)
			ui.text.TextColor3 = Color3.fromRGB(255, 225, 85)
		end
		activeCritCount += 1
	end
end

local KRAKE_SINK = 1.5 -- derselbe Wert steht im TitanRigAnimator

-- Titan sackt ein, danach 3 Bonus-Drops
local function _collapseTitan(toast: string, dropName: string, dropRadius: number): ()
	_legsCollapsed = true
	Remotes.get("WorldEventPulse"):FireAllClients({
		kind = "TitanCollapse",
		position = TitanConfig.PIT_CENTER,
		radius = 55,
		color = Color3.fromRGB(245, 195, 70),
	})
	_fireTitanAnimEvent("Collapse", 1.2, 1.0, nil)

	for _, p in ipairs(Players:GetPlayers()) do
		PlayerDataService.sendToast(p, toast, Color3.fromRGB(255, 215, 70))
	end

	for i = 1, 3 do
		local mut = MutationConfig.roll(1.8, "Ueberladen")
		local dropPos = TitanConfig.PIT_CENTER
			+ Vector3.new(math.cos(i * 2.1) * dropRadius, 4, math.sin(i * 2.1) * dropRadius)
		CarryService.spawnDropAtPosition({
			id = HttpService:GenerateGUID(false),
			name = mut.prefix .. dropName,
			value = math.round(95 * mut.multiplier),
			weight = 9,
			isCore = false,
			passiveCashPerSec = 0,
			mutationId = mut.id,
			mutationColor = mut.color,
		}, dropPos)
	end
end

-- Krake: sind alle 8 Spitzen ab, sackt sie gerade nach unten (kein Kippen, sonst steckt sie im Boden)
local function _checkKrakeCollapse(detachedId: string): ()
	local model = _activeTitanModel
	if not model or not string.match(detachedId, "^KrakeArm%dB$") then
		return
	end
	_detachedLegs[detachedId] = true
	for arm = 1, 8 do
		if not _detachedLegs[string.format("KrakeArm%dB", arm)] then
			return
		end
	end
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Anchored then
			desc.CFrame -= Vector3.new(0, KRAKE_SINK, 0)
		end
	end
	_collapseTitan("ALLE ARME AB! 3× Extra-Beute!", "Bauch-Tresor-Barren", 21)
end

local function _checkFourLegCollapse(detachedId: string): ()
	if _legsCollapsed or not _activeTitanModel then
		return
	end
	if _currentClass.rig == "Krake" then
		_checkKrakeCollapse(detachedId)
		return
	end
	if
		detachedId == "LegArmor_L"
		or detachedId == "LegArmor_R"
		or detachedId == "KneeCoil_L"
		or detachedId == "KneeCoil_R"
	then
		_detachedLegs[detachedId] = true
	else
		return
	end

	if
		_detachedLegs.LegArmor_L
		and _detachedLegs.LegArmor_R
		and _detachedLegs.KneeCoil_L
		and _detachedLegs.KneeCoil_R
	then
		local curPivot = _activeTitanModel:GetPivot()
		_activeTitanModel:PivotTo(
			curPivot * CFrame.new(0, -3.2, 0) * CFrame.Angles(math.rad(10), 0, math.rad(5))
		)
		_collapseTitan("BEINE KAPUTT! 3× Extra-Beute!", "Bauch-Tresor-Barren", 10)
	end
end

local function _getPlayerLuck(player: Player): number
	local luck = 1.0
	if PlayerDataService.ownsPass(player, "DoubleLuck") then
		luck *= 2.0
	end
	if PlayerDataService.hasSkill(player, "Scav_MutationLuck") then
		luck += 0.25
	end
	luck += CoopExtractionService.getSynergyLuckBonus(player)
	luck += _currentMutator.luckBonusPct / 100
	return luck
end

local _serverKills = 0
-- Freigeschaltete Titan-Stufen: ein Sieg eine mehr, eine Flucht eine weniger. So waechst
-- die Schwere nur, wenn die Spieler sie schaffen.
local STAGE_COUNT = 5
local _stage = 1

local TITAN_SCALE = 1.6
-- Phase 10: je hoeher die Stufe, desto groesser; die Krake bleibt bei TITAN_SCALE
local ROBOT_SCALE_BY_TIER: { [number]: number } = { 1.4, 1.4, 1.6, 1.8, 2.0 }
-- jeder dritte Titan ist golden: doppeltes Geld, etwas zaeher
local GOLDEN_EVERY = 3
local GOLD = Color3.fromRGB(222, 164, 34)
local GOLD_DARK = Color3.fromRGB(170, 104, 26)
local GOLD_SHADOW = Color3.fromRGB(78, 44, 110)
local _spawnNumber = 0

-- Drei Toene entlang der Farbflaechen des Originals, sonst verschwimmt alles zu einem Gelb
local function _gild(model: Model): ()
	local parts: { BasePart } = {}
	local shades: { [BasePart]: number } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") and item.Material ~= Enum.Material.Neon then
			table.insert(parts, item)
			shades[item] = item.Color.R * 0.3 + item.Color.G * 0.6 + item.Color.B * 0.1
		elseif item:IsA("SpecialMesh") then
			item.TextureId = ""
		end
	end
	-- die groessten Teile bleiben immer golden, die Toene liegen auf den Details
	local function volume(part: BasePart): number
		return part.Size.X * part.Size.Y * part.Size.Z
	end
	table.sort(parts, function(a: BasePart, b: BasePart): boolean
		return volume(a) > volume(b)
	end)
	local details: { BasePart } = {}
	for index, part in parts do
		part.Color = GOLD
		if index > #parts * 0.3 then
			table.insert(details, part)
		end
	end
	table.sort(details, function(a: BasePart, b: BasePart): boolean
		return shades[a] < shades[b]
	end)
	for index, part in details do
		local rank = index / #details
		if rank <= 0.3 then
			part.Color = GOLD_SHADOW
		elseif rank <= 0.55 then
			part.Color = GOLD_DARK
		end
	end
	for _, part in parts do
		part.Material = Enum.Material.Metal
		part:SetAttribute("KeepColor", true)
		if part:IsA("MeshPart") then
			part.TextureID = ""
		end
		local skin = part:FindFirstChildOfClass("SurfaceAppearance")
		if skin then
			skin:Destroy()
		end
	end
end

-- Wer beim Einschlag unter oder im neuen Titan steht, wird nach aussen gesetzt.
-- Sonst steckt die Figur im festen Titan und kommt erst mit dem Neustart wieder raus.
local function _ejectFromTitan(model: Model, onlyInside: boolean): ()
	local center, size = model:GetBoundingBox()
	local reach = math.max(size.X, size.Z) / 2 + 6
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Include
	overlap.FilterDescendantsInstances = { model }
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local flat = Vector3.new(
				root.Position.X - center.Position.X,
				0,
				root.Position.Z - center.Position.Z
			)
			local stuck = false
			if onlyInside then
				stuck = #Workspace:GetPartBoundsInRadius(root.Position, 2.5, overlap) > 0
			else
				stuck = flat.Magnitude < reach and root.Position.Y < center.Position.Y + size.Y / 2
			end
			if stuck then
				local dir = if flat.Magnitude > 0.1 then flat.Unit else Vector3.new(0, 0, 1)
				local target = center.Position + dir * (reach + 4)
				filter.FilterDescendantsInstances = { model, character :: Instance }
				local hit = Workspace:Raycast(
					Vector3.new(target.X, TitanConfig.PIT_CENTER.Y + 60, target.Z),
					Vector3.new(0, -120, 0),
					filter
				)
				local y = if hit then hit.Position.Y + 4 else TitanConfig.PIT_CENTER.Y + 6
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = CFrame.new(target.X, y, target.Z)
			end
		end
	end
end

function TitanSpawnerService.spawnTitan(
	forcedClassId: TitanConfig.TitanClassId?,
	forcedGolden: boolean?
): ()
	RaidRewardService.payoutAndReset()
	if _activeTitanModel then
		_activeTitanModel:Destroy()
		_activeTitanModel = nil
	end

	local classDef = if forcedClassId and TitanConfig.TITAN_CLASSES[forcedClassId]
		then TitanConfig.TITAN_CLASSES[forcedClassId]
		else TitanConfig.pickRandomClass(_stage)
	_spawnNumber += 1
	local golden = forcedGolden == true
		or (forcedClassId == nil and _spawnNumber % GOLDEN_EVERY == 0)
	if golden then
		local gilded = table.clone(classDef)
		local renamed, hits = string.gsub(classDef.displayName, "Rost%-", "Gold-")
		gilded.displayName = if hits > 0 then renamed else "Gold-" .. classDef.displayName
		gilded.cashMultiplier = classDef.cashMultiplier * 2
		gilded.accentColor = GOLD
		gilded.frameColor = GOLD_DARK
		classDef = gilded :: any
	end
	_currentClass = classDef
	_currentMutator = if FeatureFlags.TITAN_MUTATORS
		then TITAN_MUTATORS[_rng:NextInteger(1, #TITAN_MUTATORS)]
		else NEUTRAL_MUTATOR
	_totalBreakGroups = #classDef.breakGroups

	table.clear(_partUIs)
	table.clear(_eyeParts)
	table.clear(_detachedLegs)
	_cannonParts.L = nil
	_cannonParts.R = nil
	_cannonMaxHp.L = 0
	_cannonMaxHp.R = 0
	_legsCollapsed = false
	_corePart = nil
	_detachedCount = 0
	_coreExposed = false
	_coreHarvested = false
	_titanActive = true
	_lastPylonThresholdKey = nil
	_spawnTimestamp = os.clock()
	_nextSpawnAt = 0
	if
		classDef.cashMultiplier >= 1.5
		and os.clock() - _lastRareAnnounceAt >= CoopEventConfig.RARE_TITAN_ANNOUNCE_COOLDOWN_SEC
	then
		_lastRareAnnounceAt = os.clock()
		Remotes.get("ActionFeed"):FireAllClients({
			text = CoopEventConfig.formatRareTitanBanner(classDef.cashMultiplier),
			color = Color3.fromRGB(255, 210, 60),
		})
		Workspace:SetAttribute("LastRareTitanAnnounced", classDef.displayName)
	end
	if _onTitanRespawnHandler then
		_onTitanRespawnHandler()
	end

	local model = Instance.new("Model")
	model.Name = "ActiveTitan"
	model:SetAttribute("GewollteWand", true) -- unsichtbare Trefferkoerper unter den Meshes
	model:SetAttribute("TitanClassId", classDef.id)
	model:SetAttribute("TitanTier", classDef.tier)
	model:SetAttribute("TitanEndgameTier", classDef.tier)
	model:SetAttribute("TitanMutatorId", _currentMutator.id)
	model:SetAttribute("TotalBreakGroups", _totalBreakGroups)
	model:SetAttribute("IntegrityPercent", 100)
	model:SetAttribute("AccentColor", classDef.accentColor)
	model:SetAttribute("CoreHarvested", false)
	model:SetAttribute("Golden", golden)
	-- immer komplett beim Spieler, sonst richtet er die Animation mit halbem Titan ein
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	Workspace:SetAttribute("TitanCoreExposed", false)
	model.Parent = Workspace
	Workspace:SetAttribute("TitanEndgameTier", classDef.tier)

	local origin = TitanConfig.PIT_CENTER
	local dropOffset = Vector3.new(0, 140, 0)
	local newLook = FeatureFlags.NEW_TITAN and TitanVisuals.isAvailable(classDef)
	local isKrake = classDef.rig == "Krake"

	-- Krake: nur Saeule und Kopf als unsichtbare Koerper, sie bewegen sich nicht mit
	local frameSpecs = if isKrake
		then {
			{ name = "Pelvis", pos = Vector3.new(0, 6.6, 0), size = Vector3.new(17, 13, 17) },
			{ name = "Head", pos = Vector3.new(0, 22, -0.6), size = Vector3.new(17, 18, 16) },
		}
		else {
			{
				name = "LeftLegCore",
				pos = Vector3.new(-6, 3.5, 0),
				size = Vector3.new(3.2, 7, 3.2),
			},
			{
				name = "RightLegCore",
				pos = Vector3.new(6, 3.5, 0),
				size = Vector3.new(3.2, 7, 3.2),
			},
			{ name = "Pelvis", pos = Vector3.new(0, 6.2, 0), size = Vector3.new(14, 2.4, 7) },
			{
				name = "BackSpine",
				pos = Vector3.new(0, 10.5, -2.8),
				size = Vector3.new(6, 7.5, 2.4),
			},
			{ name = "TopBridge", pos = Vector3.new(0, 14, 0), size = Vector3.new(12, 2.2, 6.5) },
			{ name = "Head", pos = Vector3.new(0, 17, 0.5), size = Vector3.new(5.5, 4.5, 5.5) },
		}

	local backSpinePart: BasePart? = nil
	for idx, spec in ipairs(frameSpecs) do
		local framePart = Instance.new("Part")
		framePart.Name = spec.name
		framePart.Size = spec.size
		framePart.Position = origin + spec.pos + dropOffset
		framePart.Anchored = true
		framePart.Material = Enum.Material.Concrete
		framePart.Color = classDef.frameColor
		if isKrake then
			framePart:SetAttribute("RigGroup", "Static")
		end
		framePart.Parent = model
		if idx == 1 then
			model.PrimaryPart = framePart
		end
		if spec.name == "BackSpine" then
			backSpinePart = framePart
			if
				not newLook
				and AssetRegistry.cloneVisual(
					AssetRegistry.NAMES.TitanTorsoArmor,
					framePart.CFrame,
					model,
					{ anchored = true, canCollide = false }
				)
			then
				framePart.Transparency = 1
			end
		elseif spec.name == "LeftLegCore" or spec.name == "RightLegCore" then
			if
				not newLook
				and AssetRegistry.cloneVisual(
					AssetRegistry.NAMES.TitanLegArmor,
					framePart.CFrame,
					model,
					{ anchored = true, canCollide = false }
				)
			then
				framePart.Transparency = 1
			end
		elseif spec.name == "Head" and isKrake then
			backSpinePart = framePart -- Abgas
		elseif spec.name == "Head" then
			local headAsset = if classDef.id == "MK1_RostKrake"
				then AssetRegistry.NAMES.TitanHead_MK1_Krake
				elseif
					classDef.id == "MK2_UhrwerkEngel" or classDef.id == "MK5_SolarBehemoth"
				then AssetRegistry.NAMES.TitanHead_MK2_Engel
				else AssetRegistry.NAMES.TitanHead_MK3_Abyssal
			local chosenHead = if AssetRegistry.has(headAsset)
				then headAsset
				else AssetRegistry.NAMES.TitanHeadChest
			if
				not newLook
				and AssetRegistry.cloneVisual(
					chosenHead,
					framePart.CFrame,
					model,
					{ anchored = true, canCollide = false }
				)
			then
				framePart.Transparency = 1
			end
		end
	end

	-- Prozedurale mechanische Details: Panzer-Trimmplatten, Energie-Leitungen & Hydraulik-Kniezylinder
	local function _makeTitanDecor(
		decorName: string,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		material: Enum.Material,
		shape: Enum.PartType?
	): Part
		local p = Instance.new("Part")
		p.Name = decorName
		p.Size = size
		p.CFrame = cf
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.Color = color
		p.Material = material
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end

	if newLook then
		TitanVisuals.dressFrame(model, origin + dropOffset, classDef)
	elseif not isKrake then
		local trimDark = Color3.fromRGB(40, 44, 52)
		local pistonChrome = Color3.fromRGB(185, 195, 208)

		-- Gestaffelte Panzer-Trimmplatten (Pelvis, TopBridge, Schultern, BackSpine)
		_makeTitanDecor(
			"ArmorTrim_PelvisFront",
			Vector3.new(12.6, 1.4, 0.8),
			CFrame.new(origin + Vector3.new(0, 6.4, 3.65) + dropOffset),
			trimDark,
			Enum.Material.DiamondPlate,
			nil
		)
		_makeTitanDecor(
			"ArmorTrim_ChestCrest",
			Vector3.new(10.8, 1.2, 1.1),
			CFrame.new(origin + Vector3.new(0, 14.2, 3.35) + dropOffset),
			classDef.accentColor,
			Enum.Material.Metal,
			nil
		)
		for _, sx in ipairs({ -5.6, 5.6 }) do
			_makeTitanDecor(
				"ArmorTrim_ShoulderPlate",
				Vector3.new(3.4, 1.3, 6.8),
				CFrame.new(origin + Vector3.new(sx, 15.1, 0) + dropOffset)
					* CFrame.Angles(0, 0, math.rad(if sx < 0 then 12 else -12)),
				trimDark,
				Enum.Material.DiamondPlate,
				nil
			)
		end
		for ribIdx = 0, 2 do
			_makeTitanDecor(
				"ArmorTrim_SpineRib_" .. tostring(ribIdx + 1),
				Vector3.new(7.2, 0.85, 2.8),
				CFrame.new(origin + Vector3.new(0, 8.2 + ribIdx * 2.1, -2.9) + dropOffset),
				trimDark,
				Enum.Material.Metal,
				nil
			)
		end

		-- Leuchtende Energie-Leitungen entlang Spine & Beinen
		for _, sx in ipairs({ -1.7, 1.7 }) do
			_makeTitanDecor(
				"SpineEnergyConduit",
				Vector3.new(0.45, 7.2, 0.45),
				CFrame.new(origin + Vector3.new(sx, 10.5, -4.15) + dropOffset),
				classDef.accentColor,
				Enum.Material.Neon,
				nil
			)
		end
		for _, legX in ipairs({ -6, 6 }) do
			_makeTitanDecor(
				"LegEnergyConduit",
				Vector3.new(0.4, 6.4, 0.4),
				CFrame.new(
					origin
						+ Vector3.new(legX + (if legX < 0 then -1.65 else 1.65), 3.5, 0)
						+ dropOffset
				),
				classDef.accentColor,
				Enum.Material.Neon,
				nil
			)

			-- Hydraulische Knie-Zylinder (Gehäuse + Chrom-Kolbenstange)
			_makeTitanDecor(
				"HydraulicKneeHousing",
				Vector3.new(2.8, 1.35, 1.35),
				CFrame.new(origin + Vector3.new(legX, 4.4, 1.85) + dropOffset)
					* CFrame.Angles(0, 0, math.rad(90)),
				trimDark,
				Enum.Material.Metal,
				Enum.PartType.Cylinder
			)
			_makeTitanDecor(
				"HydraulicKneePiston",
				Vector3.new(3.6, 0.72, 0.72),
				CFrame.new(origin + Vector3.new(legX, 2.7, 1.85) + dropOffset)
					* CFrame.Angles(0, 0, math.rad(90)),
				pistonChrome,
				Enum.Material.Metal,
				Enum.PartType.Cylinder
			)
		end
	end

	-- Abgas-Rauch-Emitter am BackSpine
	if backSpinePart then
		local exhaustSmoke = Instance.new("ParticleEmitter")
		exhaustSmoke.Name = "TitanExhaustSmoke"
		exhaustSmoke.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(68, 72, 80)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 30, 35)),
		})
		exhaustSmoke.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.1),
			NumberSequenceKeypoint.new(1, 3.6),
		})
		exhaustSmoke.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.42),
			NumberSequenceKeypoint.new(1, 1),
		})
		exhaustSmoke.Lifetime = NumberRange.new(2.2, 3.8)
		exhaustSmoke.Rate = 16
		exhaustSmoke.Speed = NumberRange.new(3.5, 7)
		exhaustSmoke.EmissionDirection = Enum.NormalId.Top
		exhaustSmoke.SpreadAngle = Vector2.new(22, 22)
		exhaustSmoke.Acceleration = Vector3.new(0, 2.5, -3)
		exhaustSmoke.Parent = backSpinePart
	end

	-- Klassen-spezifische Silhouette-Akzente (nur ohne Meshes; sonst machen das die abschneidbaren Teile)
	if not newLook and classDef.id == "MK2_UhrwerkEngel" then
		for _, sx in ipairs({ -12, 12 }) do
			local strut = Instance.new("Part")
			strut.Name = "WingStrut"
			strut.Size = Vector3.new(9, 1.4, 1.4)
			strut.CFrame = CFrame.new(origin + Vector3.new(sx, 14, -2.5) + dropOffset)
				* CFrame.Angles(0, 0, math.rad(if sx < 0 then -18 else 18))
			strut.Anchored = true
			strut.Material = Enum.Material.Metal
			strut.Color = classDef.accentColor
			strut.Parent = model
		end
	elseif not newLook and classDef.id == "MK3_AbyssalColossus" then
		local spire = Instance.new("Part")
		spire.Name = "AbyssalSpire"
		spire.Size = Vector3.new(3.5, 7, 3.5)
		spire.Position = origin + Vector3.new(0, 22, -1) + dropOffset
		spire.Anchored = true
		spire.Material = Enum.Material.Neon
		spire.Color = classDef.accentColor
		spire.Parent = model
	elseif not newLook and classDef.id == "MK4_AbyssalJuggernaut" then
		local spire = Instance.new("Part")
		spire.Name = "AbyssalJuggernautSpire"
		spire.Size = Vector3.new(4, 8, 4)
		spire.Position = origin + Vector3.new(0, 22.5, -1) + dropOffset
		spire.Anchored = true
		spire.Material = Enum.Material.Neon
		spire.Color = classDef.accentColor
		spire.Parent = model
		for _, sx in ipairs({ -4.5, 4.5 }) do
			local horn = Instance.new("Part")
			horn.Name = "PlasmaHorn"
			horn.Size = Vector3.new(1.4, 5.2, 1.4)
			horn.CFrame = CFrame.new(origin + Vector3.new(sx, 20.5, 0.5) + dropOffset)
				* CFrame.Angles(0, 0, math.rad(if sx < 0 then 20 else -20))
			horn.Anchored = true
			horn.Material = Enum.Material.Neon
			horn.Color = classDef.accentColor
			horn.Parent = model
		end
	elseif not newLook and classDef.id == "MK5_SolarBehemoth" then
		local halo = Instance.new("Part")
		halo.Name = "SolarHaloRing"
		halo.Size = Vector3.new(10.5, 1.4, 1.4)
		halo.Position = origin + Vector3.new(0, 23, -1.5) + dropOffset
		halo.Anchored = true
		halo.Material = Enum.Material.Neon
		halo.Color = classDef.accentColor
		halo.Parent = model
		for _, sx in ipairs({ -13, 13 }) do
			local solarStrut = Instance.new("Part")
			solarStrut.Name = "SolarWingStrut"
			solarStrut.Size = Vector3.new(10.5, 1.6, 1.6)
			solarStrut.CFrame = CFrame.new(origin + Vector3.new(sx, 15.5, -3) + dropOffset)
				* CFrame.Angles(0, 0, math.rad(if sx < 0 then -22 else 22))
			solarStrut.Anchored = true
			solarStrut.Material = Enum.Material.Neon
			solarStrut.Color = classDef.accentColor
			solarStrut.Parent = model
		end
	end

	-- die Krake traegt ihre Augen im Mesh
	local eyeOffsets: { number } = if isKrake then {} else { -1.3, 1.3 }
	for _, xEye in ipairs(eyeOffsets) do
		local eye = Instance.new("Part")
		eye.Name = "TitanEye"
		eye.Size = Vector3.new(1.1, 0.8, 0.5)
		eye.Position = origin + Vector3.new(xEye, 17.3, 3.35) + dropOffset
		if newLook then
			eye.Size = Vector3.new(1.6, 0.62, 0.25)
			eye.CFrame = CFrame.new(origin + Vector3.new(xEye, 17.66, 3.9) + dropOffset)
				* CFrame.Angles(0, 0, math.rad(if xEye < 0 then -16 else 16))
		end
		eye.Anchored = true
		eye.Material = Enum.Material.Neon
		eye.Color = if classDef.instantHorrorAlarm
			then Color3.fromRGB(255, 45, 45)
			else Color3.fromRGB(255, 185, 65)
		eye.Parent = model
		table.insert(_eyeParts, eye)
	end

	local mutCashMult = 1 + _currentMutator.cashBonusPct / 100
	for _, cfg in ipairs(classDef.breakGroups) do
		local isCannonCfg = cfg.id == "ShoulderPod_L" or cfg.id == "ShoulderPod_R"
		local partMaxHp = if isCannonCfg and _currentMutator.id == "GEPANZERT"
			then math.round(cfg.maxHp * 1.2)
			else cfg.maxHp
		-- der erste Titan soll nicht nach einer halben Minute tot sein
		if FeatureFlags.NEW_CUT and classDef.tier == 1 then
			partMaxHp *= 3
		end
		-- mehr Spieler, zaeherer Titan (gedaempft, die Beute wird geteilt)
		local helpers = math.max(0, #game:GetService("Players"):GetPlayers() - 1)
		partMaxHp = math.round(partMaxHp * (1 + 0.35 * helpers) * (if golden then 1.3 else 1))

		local part = Instance.new("Part")
		part.Name = cfg.id
		part.Size = cfg.size
		part.Position = origin + cfg.offset + dropOffset
		part.Anchored = true
		part.Material = Enum.Material.Metal
		part.Color = cfg.color
		part:SetAttribute("IsBreakGroup", true)
		part:SetAttribute("BreakGroupId", cfg.id)
		part:SetAttribute("DisplayName", cfg.name)
		part:SetAttribute("Hp", partMaxHp)
		part:SetAttribute("MaxHp", partMaxHp)
		part:SetAttribute("Value", math.round(cfg.value * classDef.cashMultiplier * mutCashMult))
		part:SetAttribute("Weight", cfg.weight)
		part.Parent = model

		local dressed = newLook
			and TitanVisuals.dressBreakGroup(part, cfg.id, origin + dropOffset, classDef)

		-- Die Brustluke haengt an zwei Scharnieren an der Brust, sonst schwebt sie,
		-- sobald die Rippenplatten ab sind
		if cfg.id == "ChestHatch_F" and dressed then
			for _, x in { -1.8, 1.8 } do
				local hinge = Instance.new("Part")
				hinge.Name = "HatchHinge"
				hinge.Size = Vector3.new(0.7, 0.7, 2.4)
				hinge.CFrame = part.CFrame * CFrame.new(x, 0, -1.6)
				hinge.Material = Enum.Material.Metal
				hinge.Color = Color3.fromRGB(48, 54, 64)
				hinge.CanCollide = false
				hinge.CanQuery = false
				hinge.CanTouch = false
				hinge.Massless = true
				hinge.Parent = part
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = part
				weld.Part1 = hinge
				weld.Parent = hinge
			end
		end

		if isCannonCfg then
			local side = if cfg.id == "ShoulderPod_L" then "L" else "R"
			part:SetAttribute("IsShoulderCannon", true)
			part:SetAttribute("CannonSide", side)
			if side == "L" then
				_cannonParts.L = part
				_cannonMaxHp.L = partMaxHp
			else
				_cannonParts.R = part
				_cannonMaxHp.R = partMaxHp
			end

			local cannonVis = if dressed
				then nil
				else AssetRegistry.cloneVisual(
					AssetRegistry.NAMES.TitanShoulderCannon,
					part.CFrame,
					part,
					{ anchored = true, canCollide = false }
				)
			if cannonVis then
				cannonVis.Name = "BreakGroupVisual"
				part.Transparency = 1
			end

			local barrel = Instance.new("Part")
			barrel.Name = "CannonMuzzleTip"
			barrel.Shape = Enum.PartType.Cylinder
			barrel.Size = Vector3.new(4.2, 1.85, 1.85)
			barrel.CFrame = part.CFrame
				* CFrame.new(0, 0.35, part.Size.Z * 0.5 + 1.85)
				* CFrame.Angles(0, math.rad(90), 0)
			barrel.Anchored = true
			barrel.CanCollide = false
			barrel.CanQuery = false
			barrel.Material = Enum.Material.Metal
			barrel.Color = Color3.fromRGB(36, 40, 48)
			barrel.Parent = part

			local muzzleRing = Instance.new("Part")
			muzzleRing.Name = "CannonMuzzleRing"
			muzzleRing.Shape = Enum.PartType.Cylinder
			muzzleRing.Size = Vector3.new(0.65, 2.15, 2.15)
			muzzleRing.CFrame = part.CFrame
				* CFrame.new(0, 0.35, part.Size.Z * 0.5 + 3.85)
				* CFrame.Angles(0, math.rad(90), 0)
			muzzleRing.Anchored = true
			muzzleRing.CanCollide = false
			muzzleRing.CanQuery = false
			muzzleRing.Material = Enum.Material.Neon
			muzzleRing.Color = Color3.fromRGB(255, 95, 30)
			muzzleRing.Parent = barrel

			if dressed then
				-- Rohr steckt im Mesh; die alten Teile bleiben nur als Muendungspunkt
				local sideX = if side == "L" then -8 else 8
				barrel.CFrame = CFrame.new(origin + Vector3.new(sideX, 16.1, 1.4) + dropOffset)
					* CFrame.Angles(0, math.rad(90), 0)
				barrel.Transparency = 1
				muzzleRing.CFrame = CFrame.new(origin + Vector3.new(sideX, 16.1, 3.5) + dropOffset)
					* CFrame.Angles(0, math.rad(90), 0)
			end
		end

		_partUIs[part] = _attachPartGui(part, cfg.name, partMaxHp, partMaxHp)
	end

	local coreCfg = TitanConfig.CORE_CONFIG
	local core = Instance.new("Part")
	core.Name = "TitanCore"
	core.Size = coreCfg.size
	core.Position = origin + (classDef.coreOffset or coreCfg.offset) + dropOffset
	core.Anchored = true
	core.Material = Enum.Material.ForceField
	core.Color = classDef.accentColor
	core:SetAttribute("IsTitanCore", true)
	core:SetAttribute("CoreLocked", true)
	core:SetAttribute("Hp", coreCfg.maxHp)
	core:SetAttribute("MaxHp", coreCfg.maxHp)
	core:SetAttribute("Value", math.round(coreCfg.value * classDef.cashMultiplier))
	core:SetAttribute("Weight", coreCfg.weight)
	core:SetAttribute(
		"PassiveCash",
		math.round(coreCfg.passiveCashPerSec * classDef.cashMultiplier)
	)
	core.Parent = model

	local coreAsset = if classDef.tier >= 3
		then AssetRegistry.NAMES.CoreAbyssal
		else AssetRegistry.NAMES.CoreStandard
	local coreDressed = newLook and TitanVisuals.dressCore(core, classDef)
	local coreVis = if coreDressed
		then nil
		else AssetRegistry.cloneVisual(
			coreAsset,
			core.CFrame,
			core,
			{ anchored = false, canCollide = false }
		)
	if coreVis then
		core.Transparency = 1
		if coreVis:IsA("BasePart") then
			coreVis.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0 = core
			w.Part1 = coreVis
			w.Parent = coreVis
		elseif coreVis:IsA("Model") then
			for _, d in ipairs(coreVis:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Massless = true
					local w = Instance.new("WeldConstraint")
					w.Part0 = core
					w.Part1 = d
					w.Parent = d
				end
			end
		end
	end

	local needed = math.ceil(_totalBreakGroups * TitanConfig.CORE_EXPOSE_RATIO)
	_partUIs[core] = _attachPartGui(
		core,
		if needed == 1 then "ERST NOCH 1 TEIL!" else string.format("ERST NOCH %d TEILE!", needed),
		coreCfg.maxHp,
		coreCfg.maxHp
	)
	_corePart = core
	_activeTitanModel = model
	_assignCritWeakpoints()

	if golden then
		_gild(model)
		Remotes.get("ActionFeed"):FireAllClients({
			text = "GOLD-TITAN! Doppeltes Geld!",
			color = GOLD,
		})
	end

	-- groesser, damit er schon vom Start aus staunen laesst; Drehpunkt am Boden
	local primary = model.PrimaryPart
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new(origin + dropOffset)
	model:ScaleTo(if isKrake then TITAN_SCALE else (ROBOT_SCALE_BY_TIER[classDef.tier] or 1.4))
	model.PrimaryPart = primary

	-- Dramatische Abwurf-/Einschlag-Sequenz (1.0s)
	task.spawn(function()
		local startPivot = model:GetPivot()
		local endPivot = startPivot - dropOffset
		local elapsed = 0
		local duration = 0.95
		while elapsed < duration and model.Parent do
			local dt = RunService.Heartbeat:Wait()
			elapsed += dt
			local t = math.clamp(elapsed / duration, 0, 1)
			local eased = t * t * t -- Beschleunigter Fall
			model:PivotTo(startPivot:Lerp(endPivot, eased))
		end
		if model.Parent then
			model:PivotTo(endPivot)
			_ejectFromTitan(model, false)
			-- Nachzuegler: wer jetzt noch in einem Titan-Teil steckt
			task.delay(0.6, function()
				if model.Parent then
					_ejectFromTitan(model, true)
				end
			end)
			task.delay(1.8, function()
				if model.Parent then
					_ejectFromTitan(model, true)
				end
			end)
			Remotes.get("TitanImpact"):FireAllClients({
				position = origin,
				titanName = classDef.displayName,
				rarityLabel = classDef.rarityLabel,
				accentColor = classDef.accentColor,
			})
			if classDef.tier >= 2 then
				local introPayload = {
					titanName = classDef.displayName,
					rarityLabel = classDef.rarityLabel,
					accentColor = classDef.accentColor,
					position = origin,
					tier = classDef.tier,
				}
				Remotes.get("BossIntroEvent"):FireAllClients(introPayload :: any)
			end
		end
	end)

	local wbAny = WorldBuilderService :: any
	if type(wbAny.updateMutatorBeacons) == "function" then
		wbAny.updateMutatorBeacons(_currentMutator.accentColor)
	end

	_broadcastTitanState()
	_broadcastCannonState()
	_broadcastMutatorState(nil)
end

function TitanSpawnerService.getAnyActiveTargetPart(): BasePart?
	if not _titanActive or not _activeTitanModel or not _activeTitanModel.Parent then
		return nil
	end

	local fallbackBreakPart: BasePart? = nil
	for _, desc in ipairs(_activeTitanModel:GetDescendants()) do
		if desc:IsA("BasePart") and desc:GetAttribute("IsBreakGroup") == true then
			if desc:GetAttribute("IsCritWeakpoint") == true then
				return desc
			end
			if not fallbackBreakPart then
				fallbackBreakPart = desc
			end
		end
	end
	if fallbackBreakPart then
		return fallbackBreakPart
	end

	if
		_corePart
		and _corePart.Parent
		and _corePart:GetAttribute("IsTitanCore") == true
		and _corePart:GetAttribute("CoreLocked") ~= true
	then
		return _corePart
	end

	return nil
end

-- Nur fuer die Dev-Konsole: Kern sofort freilegen, wenn ein Titan aktiv ist
function TitanSpawnerService.exposeCoreForTest(): boolean
	if not _titanActive or not _activeTitanModel then
		return false
	end
	_exposeCore()
	return true
end

function TitanSpawnerService.damagePart(
	player: Player,
	part: BasePart,
	damage: number
): (boolean, boolean, number, boolean)
	if not _titanActive or not _activeTitanModel or not part:IsDescendantOf(_activeTitanModel) then
		return false, false, 1, false
	end

	if Workspace:GetAttribute("TitanShieldActive") == true then
		damage *= 0.5
	end

	if part:GetAttribute("IsBreakGroup") == true then
		local isOverloadVent = part:GetAttribute("IsOverloadVent") == true
		local isCrit = isOverloadVent or part:GetAttribute("IsCritWeakpoint") == true
		local isShoulderCannon = part:GetAttribute("IsShoulderCannon") == true
		local cannonSide = part:GetAttribute("CannonSide") :: string?
		local effectiveDamage = if isOverloadVent
			then damage * 3.0
			elseif isCrit then damage * 2.5
			else damage
		local hp = (part:GetAttribute("Hp") :: number?) or 0
		local maxHp = (part:GetAttribute("MaxHp") :: number?) or 1
		local newHp = math.max(0, hp - effectiveDamage)
		part:SetAttribute("Hp", newHp)
		local hpRatio = math.clamp(newHp / maxHp, 0, 1)

		local ui = _partUIs[part]
		if ui then
			-- erst beim Treffer rechnen: beim Bauen haengt der Titan noch hoch in der Luft.
			-- Hohe Teile bekommen ihr Schild auf Augenhoehe, sonst liegt es hinter der Titan-Leiste.
			local board = ui.text:FindFirstAncestorOfClass("BillboardGui")
			if board then
				board.StudsOffsetWorldSpace = Vector3.new(0, math.min(0, 7 - part.Position.Y), 0)
			end
			ui.fill.Size = UDim2.fromScale(hpRatio, 1)
			local billboard = ui.fill:FindFirstAncestorOfClass("BillboardGui")
			if billboard then
				_showPartBar(billboard :: BillboardGui)
			end
		end

		local detached = newHp <= 0
		if detached then
			local partWorldPos = part.Position
			part:SetAttribute("IsBreakGroup", nil)
			part:SetAttribute("IsCritWeakpoint", nil)
			part:SetAttribute("IsShoulderCannon", nil)
			part:SetAttribute("IsOverloadVent", nil)
			local critFx = part:FindFirstChild("CritWeakpointFX")
			if critFx then
				critFx:Destroy()
			end
			for _, child in ipairs(part:GetChildren()) do
				if child.Name == "OverloadVentFX" then
					child:Destroy()
				end
			end
			local bgVis = part:FindFirstChild("BreakGroupVisual")
			local keepMesh = bgVis ~= nil and bgVis:GetAttribute("TitanMesh") == true
			if bgVis and not keepMesh then
				bgVis:Destroy()
				part.Transparency = 0
			end
			local muzzleTip = part:FindFirstChild("CannonMuzzleTip")
			if muzzleTip then
				muzzleTip:Destroy()
			end
			_partUIs[part] = nil
			if not isOverloadVent then
				_detachedCount += 1
			end

			local bgId = (part:GetAttribute("BreakGroupId") :: string?) or part.Name
			local isCannonBreak = bgId == "ShoulderPod_L" or bgId == "ShoulderPod_R"
			if isCannonBreak then
				local side = cannonSide or (if bgId == "ShoulderPod_L" then "L" else "R")
				if side == "L" then
					_cannonParts.L = nil
				else
					_cannonParts.R = nil
				end
				_broadcastCannonState()

				_fireTitanAnimEvent("CannonDestroyed", 1.1, 1.0, side)
				Remotes.get("WorldEventPulse"):FireAllClients({
					kind = "CannonExplosion",
					position = partWorldPos,
					radius = 26,
					color = Color3.fromRGB(255, 115, 45),
				})

				local modMut = MutationConfig.roll(_getPlayerLuck(player) + 0.5, "Ueberladen")
				local weaponModule: CarryService.CarriedItem = {
					id = "CannonWeaponModule_" .. side .. "_" .. _currentClass.id,
					name = modMut.prefix .. "Titan-Kanonenmodul",
					value = math.round(110 * _currentClass.cashMultiplier * modMut.multiplier),
					weight = 11,
					isCore = false,
					passiveCashPerSec = 0,
					mutationId = modMut.id,
					mutationColor = modMut.color,
				}
				local modulePos = partWorldPos
					+ Vector3.new(if side == "L" then -2.5 else 2.5, 2.5, 2.5)
				CarryService.spawnDropAtPosition(weaponModule, modulePos)
				TitanCannonService.spawnDrop(side, partWorldPos)

				local sideLabel = if side == "L" then "Linke" else "Rechte"
				PlayerDataService.sendToast(
					player,
					string.format("%s Kanone ab! Heb sie auf!", sideLabel),
					Color3.fromRGB(255, 145, 55)
				)
				Remotes.get("ActionFeed"):FireAllClients({
					text = string.format(
						"%s hat die %s Schulterkanone zerstört!",
						player.DisplayName,
						sideLabel
					),
					color = Color3.fromRGB(255, 130, 50),
				})

				if TitanSpawnerService.getAliveCannonCount() == 0 then
					Remotes.get("ActionFeed"):FireAllClients({
						text = "BEIDE SCHULTERKANONEN ZERSTÖRT — MÖRSER DEAKTIVIERT!",
						color = Color3.fromRGB(190, 245, 95),
					})
					for _, p in ipairs(Players:GetPlayers()) do
						PlayerDataService.sendToast(
							p,
							"BEIDE SCHULTERKANONEN ZERSTÖRT — MÖRSER DEAKTIVIERT!",
							Color3.fromRGB(190, 245, 95)
						)
					end
				end
			elseif not isOverloadVent then
				local now = os.clock()
				if now - _lastHitFlinchAt >= 0.15 then
					_lastHitFlinchAt = now
					_fireTitanAnimEvent("HitFlinch", 0.25, 0.85, nil)
				end
			end

			_assignCritWeakpoints()
			_checkFourLegCollapse(bgId)

			local mut = MutationConfig.roll(_getPlayerLuck(player), nil)
			local baseName = (part:GetAttribute("DisplayName") :: string?) or part.Name
			local baseVal = (part:GetAttribute("Value") :: number?) or 20
			local dropItem: CarryService.CarriedItem = {
				id = (part:GetAttribute("BreakGroupId") :: string?) or part.Name,
				name = mut.prefix .. baseName,
				value = math.round(baseVal * mut.multiplier),
				weight = (part:GetAttribute("Weight") :: number?) or 8,
				isCore = false,
				passiveCashPerSec = 0,
				mutationId = mut.id,
				mutationColor = if mut.id ~= "Normal" then mut.color else nil,
			}

			part.Size = Vector3.new(
				math.min(part.Size.X, 3.2),
				math.min(part.Size.Y, 2.5),
				math.min(part.Size.Z, 3.2)
			)
			MutationConfig.applyVisuals(part, mut)
			local assetName = if isCannonBreak
				then AssetRegistry.NAMES.CannonWeaponModule
				elseif
					string.find(bgId, "Coil") or string.find(bgId, "Vent")
				then AssetRegistry.NAMES.ScrapCoil
				elseif
					string.find(bgId, "Fuel") or string.find(bgId, "Shoulder")
				then AssetRegistry.NAMES.ScrapFuelPod
				else AssetRegistry.NAMES.ScrapPlate
			if not (keepMesh and TitanVisuals.detach(part)) then
				AssetRegistry.attachVisualToPart(assetName, part, { color = mut.color })
			end
			CarryService.registerDrop(part, dropItem)
			TeamGoalService.record()
			Remotes.get("PartBurst"):FireAllClients({
				position = partWorldPos,
				color = _currentClass.accentColor,
				value = dropItem.value,
			})
			-- Teil springt auf den Schneidenden zu, damit man es fallen sieht und es nicht wegrollt
			local character = player.Character
			local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
			local toward = if hrp and hrp:IsA("BasePart")
				then Vector3.new(
					hrp.Position.X - partWorldPos.X,
					0,
					hrp.Position.Z - partWorldPos.Z
				)
				else Vector3.zero
			local distance = toward.Magnitude
			local direction = if distance > 0.5 then toward.Unit else Vector3.zAxis
			-- etwas aus dem Titan heraus, sonst prallt es an den Nachbarteilen ab
			part.CFrame += direction * math.min(distance, 4) + Vector3.new(0, 2, 0)
			part:SetAttribute("CutterId", player.UserId)
			part:SetNetworkOwner(nil)
			task.defer(function()
				if part.Parent and not part.Anchored then
					part.AssemblyLinearVelocity = direction * math.clamp(distance, 6, 14)
						+ Vector3.new(0, 48, 0)
					part.AssemblyAngularVelocity = Vector3.new(2, 1, 2)
				end
			end)

			if PlayerDataService.hasSkill(player, "Scav_DoubleDrop") and math.random() < 0.10 then
				local bonusPart = part:Clone()
				bonusPart.CFrame = part.CFrame * CFrame.new(1.5, 1.0, 0)
				bonusPart.Parent = part.Parent
				CarryService.registerDrop(bonusPart, table.clone(dropItem))
				PlayerDataService.sendToast(
					player,
					"Doppel-Bergung! +1 Bonus-Schrott!",
					Color3.fromRGB(115, 245, 165)
				)
			end

			local outward = part.Position - TitanConfig.PIT_CENTER
			if outward.Magnitude > 0.1 then
				part.AssemblyLinearVelocity = outward.Unit * 16 + Vector3.new(0, 14, 0)
			end

			local needed = math.ceil(_totalBreakGroups * TitanConfig.CORE_EXPOSE_RATIO)
			if not _coreExposed and _corePart and _partUIs[_corePart] then
				_partUIs[_corePart].text.Text = if needed - _detachedCount <= 1
					then "ERST NOCH 1 TEIL!"
					else string.format("ERST NOCH %d TEILE!", needed - _detachedCount)
			end

			if _detachedCount >= needed then
				_exposeCore()
			else
				_broadcastTitanState()
			end
		else
			if isShoulderCannon then
				_broadcastCannonState()
			end
			if isCrit then
				local now = os.clock()
				if now - _lastHitFlinchAt >= 0.25 then
					_lastHitFlinchAt = now
					_fireTitanAnimEvent("HitFlinch", 0.25, 0.4, nil)
				end
			end
		end

		-- Krake: ohne Wurzel haengt die Spitze in der Luft, also faellt sie mit (normal gutgeschrieben)
		local arm = if detached
			then string.match(
				(part:GetAttribute("BreakGroupId") :: string?) or "",
				"^KrakeArm(%d)A$"
			)
			else nil
		if arm and _activeTitanModel then
			local tip = _activeTitanModel:FindFirstChild("KrakeArm" .. arm .. "B")
			if tip and tip:IsA("BasePart") and tip:GetAttribute("IsBreakGroup") == true then
				TitanSpawnerService.damagePart(player, tip, math.huge)
			end
		end

		return true, detached, hpRatio, isCrit
	end

	if part:GetAttribute("IsTitanCore") == true then
		if part:GetAttribute("CoreLocked") == true then
			PlayerDataService.sendToast(
				player,
				"Kern noch versiegelt! Zuerst mehr Panzerung abtrennen.",
				Color3.fromRGB(255, 195, 80)
			)
			return false, false, 1, false
		end

		local hp = (part:GetAttribute("Hp") :: number?) or 0
		local maxHp = (part:GetAttribute("MaxHp") :: number?) or 1
		local newHp = math.max(0, hp - damage)
		part:SetAttribute("Hp", newHp)
		local hpRatio = math.clamp(newHp / maxHp, 0, 1)

		local ui = _partUIs[part]
		if ui then
			ui.fill.Size = UDim2.fromScale(hpRatio, 1)
			local billboard = ui.fill:FindFirstAncestorOfClass("BillboardGui")
			if billboard then
				billboard.Enabled = true
			end
		end

		local detached = newHp <= 0
		if detached then
			local oldModel = _activeTitanModel
			local finisherDuration = 2.4

			part:SetAttribute("IsTitanCore", nil)
			_partUIs[part] = nil
			_coreHarvested = true
			_titanActive = false
			if oldModel and oldModel.Parent then
				oldModel:SetAttribute("CoreHarvested", true)
			end
			_nextSpawnAt = os.clock() + TitanConfig.COLLAPSE_RESPAWN_DELAY

			local finisherPayload: Remotes.TitanCollapseFinisherPayload = {
				titanName = _currentClass.displayName,
				classId = _currentClass.id,
				position = TitanConfig.PIT_CENTER,
				accentColor = _currentClass.accentColor,
				duration = finisherDuration,
				harvesterName = player.DisplayName,
			}
			Remotes.get("TitanCollapseFinisher"):FireAllClients(finisherPayload)
			local collapseFxPayload: Remotes.TitanCollapseFxPayload = {
				position = TitanConfig.PIT_CENTER,
				titanName = _currentClass.displayName,
				tier = _currentClass.tier,
				accentColor = _currentClass.accentColor,
			}
			Remotes.get("TitanCollapseFx"):FireAllClients(collapseFxPayload)
			_fireTitanAnimEvent("CollapseFinisher", finisherDuration, 1.0, nil)

			local mut = MutationConfig.roll(_getPlayerLuck(player), _currentClass.minCoreMutation)
			local baseVal = (part:GetAttribute("Value") :: number?) or TitanConfig.CORE_CONFIG.value
			local basePassive = (part:GetAttribute("PassiveCash") :: number?)
				or TitanConfig.CORE_CONFIG.passiveCashPerSec

			local coreDrop: CarryService.CarriedItem = {
				id = "TitanCore_" .. _currentClass.id,
				name = mut.prefix .. _currentClass.displayName .. " Kern",
				value = math.round(baseVal * mut.multiplier),
				weight = TitanConfig.CORE_CONFIG.weight,
				isCore = true,
				passiveCashPerSec = math.max(1, math.round(basePassive * mut.multiplier)),
				mutationId = mut.id,
				mutationColor = mut.color,
			}

			part.Size = Vector3.new(2.8, 2.8, 2.8)
			MutationConfig.applyVisuals(part, mut)
			CarryService.registerDrop(part, coreDrop)
			part.AssemblyLinearVelocity = Vector3.new(0, 18, 12)

			-- Loot Fountain: 5 Bonus-Schrott-Drops rund um den geernteten Kern
			for i = 1, 5 do
				local ang = ((i - 1) / 5) * math.pi * 2 + math.random() * 0.4
				local bonusMut = MutationConfig.roll(_getPlayerLuck(player), nil)
				local bonusItem: CarryService.CarriedItem = {
					id = "CoreSplinter_" .. _currentClass.id,
					name = bonusMut.prefix .. "Kern-Splitter",
					value = math.round(35 * _currentClass.cashMultiplier * bonusMut.multiplier),
					weight = 4,
					isCore = false,
					passiveCashPerSec = 0,
					mutationId = bonusMut.id,
					mutationColor = if bonusMut.id ~= "Normal" then bonusMut.color else nil,
				}
				local offset =
					Vector3.new(math.cos(ang) * 4.5, 2.5 + math.random() * 2, math.sin(ang) * 4.5)
				CarryService.spawnDropAtPosition(bonusItem, part.Position + offset)
			end

			Remotes.get("ActionFeed"):FireAllClients({
				text = string.format(
					"%s hat %s Kern erbeutet!",
					player.DisplayName,
					_currentClass.displayName
				),
				color = mut.color,
			})

			PlayerDataService.addSkillPoints(player, 1)
			PlayerDataService.sync(player)
			PlayerDataService.sendToast(
				player,
				"+1 Talent-Punkt (Titan-Kern geerntet)!",
				Color3.fromRGB(255, 215, 70)
			)

			for _, p in ipairs(Players:GetPlayers()) do
				-- nur Helfer: Zuschauer und AFK-Spieler zaehlen nicht
				local cutAt = p:GetAttribute("LastTitanCutAt")
				if p ~= player and not (type(cutAt) == "number" and os.clock() - cutAt < 600) then
					continue
				end
				PlayerDataService.addProgress(p, "titanCount")
				QuestService.recordProgress(p, "DefeatTitan1", 1)
				QuestService.recordProgress(p, "WeeklyTitan", 1)
				PlayerDataService.sync(p)
				-- O76: erst nach dem Fall, sonst verdeckt der Kasten den Titanen
				task.delay(finisherDuration, function()
					PlayerDataService.sendToast(
						p,
						string.format(
							"%s ABGETRENNT (+$%d/s)! Schnapp ihn dir!",
							coreDrop.name,
							coreDrop.passiveCashPerSec
						),
						mut.color
					)
				end)
			end

			_broadcastTitanState()
			_broadcastCannonState()

			task.delay(finisherDuration, function()
				if oldModel and oldModel.Parent then
					oldModel:Destroy()
				end
				if _activeTitanModel == oldModel then
					_activeTitanModel = nil
				end
			end)

			task.delay(TitanConfig.COLLAPSE_RESPAWN_DELAY, function()
				_serverKills += 1
				_stage = math.min(STAGE_COUNT, _stage + 1)
				TitanSpawnerService.spawnTitan(
					if _serverKills == 1 then "MK2_UhrwerkEngel" else nil
				)
			end)
		end

		return true, detached, hpRatio, false
	end

	return false, false, 1, false
end

function TitanSpawnerService.init(): ()
	-- O76: ein frischer Server beginnt mit dem kleinsten Titan, nicht per Zufall
	TitanSpawnerService.spawnTitan("MK1_RostKrake")

	Players.PlayerAdded:Connect(function(player: Player)
		task.defer(function()
			_broadcastTitanState()
			_broadcastCannonState()
			_broadcastMutatorState(player)
		end)
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("TitanSpawnerService", function()
				task.wait(1)
				if
					_titanActive
					and os.clock() - _spawnTimestamp >= TitanConfig.MAX_TITAN_LIFETIME
				then
					_stage = math.max(1, _stage - 1)
					TitanSpawnerService.spawnTitan()
				else
					_broadcastTitanState()
				end
			end)
		end
	end)
end

return TitanSpawnerService
