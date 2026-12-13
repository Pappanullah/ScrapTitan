--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local ToolTiers = require(Shared:WaitForChild("config"):WaitForChild("ToolTiers"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local BossPhaseConfig = require(Shared:WaitForChild("config"):WaitForChild("BossPhaseConfig"))
local CutRules = require(script.Parent:WaitForChild("CutRulesService"))
local DuoChallengeService = require(script.Parent:WaitForChild("DuoChallengeService"))
local TitanWindowService = require(script.Parent:WaitForChild("TitanWindowService"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local ContractService = require(script.Parent:WaitForChild("ContractService"))
local CoopExtractionService = require(script.Parent:WaitForChild("CoopExtractionService"))
local CrawlerAiService = require(script.Parent:WaitForChild("CrawlerAiService"))
local HarbourCrabService = require(script.Parent:WaitForChild("HarbourCrabService"))
local ScrapSprinterService = require(script.Parent:WaitForChild("ScrapSprinterService"))
local CrewService = require(script.Parent:WaitForChild("CrewService"))
local FinisherChainService = require(script.Parent:WaitForChild("FinisherChainService"))
local OverloadPhaseService = require(script.Parent:WaitForChild("OverloadPhaseService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local QuestService = require(script.Parent:WaitForChild("QuestService"))
local RaidRewardService = require(script.Parent:WaitForChild("RaidRewardService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local TitanCannonService = require(script.Parent:WaitForChild("TitanCannonService"))
local TitanShieldService = require(script.Parent:WaitForChild("TitanShieldService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local WorldEventService = require(script.Parent:WaitForChild("WorldEventService"))
local ZoneGameplayService = require(script.Parent:WaitForChild("ZoneGameplayService"))

local SalvageService = {}
local _limiter = SecurityAudit.createLimiter("CutBreakGroup", 4, 3.5)
local _overdriveLimiter = SecurityAudit.createLimiter("CutterOverdrive", 3, 0.5)
local _lastCutAt: { [Player]: number } = {}
local _lastBeamFxAt: { [Player]: number } = {}
local _overdriveCooldownUntil: { [Player]: number } = {}

local EXO_CUTTER_COLORS: { [number]: Color3 } = {
	[1] = Color3.fromRGB(0, 225, 255),
	[2] = Color3.fromRGB(90, 255, 165),
	[3] = Color3.fromRGB(255, 185, 55),
	[4] = Color3.fromRGB(210, 95, 255),
}
local _overdriveUntil: { [Player]: number } = {}
local _airborneBoostUntil: { [Player]: number } = {}
local _aerialChainCount: { [Player]: number } = {}
local _aerialChainExpiresAt: { [Player]: number } = {}
local _breachCooldown: { [Player]: number } = {}
local _lastBreachPlayer: Player? = nil
local _lastBreachName: string? = nil
local _lastBreachAt = 0
local _staggerActiveUntil = 0
local _staggerCooldownUntil = 0
local _staggerToken = 0
local _staggerExtendedOnce = false
local _executionActiveUntil = 0
local _executionToken = 0

local SYNERGY_OVERDRIVE_DURATION = 12.0
local SYNERGY_OVERDRIVE_COOLDOWN = 20.0
local SYNERGY_CUT_WINDOW = 4.0
local _synergyOverdriveUntil = 0
local _synergyOverdriveCooldownUntil = 0
local _synergyOverdriveToken = 0
local _recentCutPlayers: { [Player]: number } = {}
local _weakpointCombo: { [Player]: { stacks: number, expiresAt: number } } = {}
local _endgameWeakpointsDestroyed = 0
local _endgameCoreBonusPct = 0

local MONUMENT_BUFF_DURATION = 45.0
local MONUMENT_KILL_MILESTONE = 3
local _monumentBuffUntil = 0
local _monumentBuffToken = 0
local _serverTitanKills = 0
local _lastTitanCutPlayer: Player? = nil
local _lastTitanCutAt = 0
local _squadLinkLastFxAt: { [string]: number } = {}
local _onVolatileCargo: ((player: Player, baseAmount: number, zoneId: string?) -> ())? = nil
local _onBountyProgress: ((kind: string, amount: number, contributor: Player?) -> ())? = nil

function SalvageService.setOnVolatileCargoCallback(fn: (
	player: Player,
	baseAmount: number,
	zoneId: string?
) -> ()): ()
	_onVolatileCargo = fn
end

function SalvageService.setOnBountyProgressCallback(fn: (
	kind: string,
	amount: number,
	contributor: Player?
) -> ()): ()
	_onBountyProgress = fn
end

local function _setSteamManifoldState(mode: "Idle" | "Overdrive"): ()
	if type((WorldBuilderService :: any).setSteamManifoldState) == "function" then
		(WorldBuilderService :: any).setSteamManifoldState(mode)
	end
end

local function _pushTelemetryConsoleState(): ()
	local now = os.clock()
	local coopCount = 0
	local coopMult = 1.0
	for _, p in ipairs(Players:GetPlayers()) do
		local mult = CoopExtractionService.getSynergyMultiplier(p)
		if mult > 1.0 then
			coopCount += 1
			if mult > coopMult then
				coopMult = mult
			end
		end
	end

	WorldBuilderService.updateTelemetryConsoleDisplay({
		overloadActive = OverloadPhaseService.isActive(),
		staggerActive = now < _staggerActiveUntil,
		executionActive = now < _executionActiveUntil,
		coopSynergyActive = coopCount >= 2,
		coopPlayerCount = coopCount,
		coopMultiplier = coopMult,
		synergyOverdriveActive = now < _synergyOverdriveUntil,
	})
end

local function _setResonanceNodesActive(active: boolean): ()
	if type((WorldBuilderService :: any).setResonanceNodesActive) == "function" then
		(WorldBuilderService :: any).setResonanceNodesActive(active)
	end
end

local function _syncRailgunCapacitorsForStagger(staggerActive: boolean): ()
	if type((WorldBuilderService :: any).setRailgunCapacitorState) ~= "function" then
		return
	end
	local railgunsFolder = workspace:FindFirstChild("PitRailguns")
	for _, entry in ipairs({
		{ side = "West", modelName = "PitRailgun_West" },
		{ side = "East", modelName = "PitRailgun_East" },
	}) do
		local ready = true
		if railgunsFolder then
			local model = railgunsFolder:FindFirstChild(entry.modelName)
			local prompt = if model then model:FindFirstChild("FireRailgunPrompt", true) else nil
			if prompt and prompt:IsA("ProximityPrompt") then
				ready = prompt.Enabled
			end
		end
		local state = if not ready
			then "Charging"
			elseif staggerActive then "Overcharged"
			else "Ready"
		(WorldBuilderService :: any).setRailgunCapacitorState(state, entry.side)
	end
end

local function _setArenaFloodlightMode(mode: string): ()
	if type((WorldBuilderService :: any).setArenaFloodlightMode) == "function" then
		(WorldBuilderService :: any).setArenaFloodlightMode(mode)
	end
end

local function _restoreFloodlightMode(): ()
	_setArenaFloodlightMode(if OverloadPhaseService.isActive() then "Overload" else "Idle")
end

local function _setArenaStatusPylonPriority(
	mode: "Stagger" | "Execution",
	title: string,
	subtitle: string,
	color: Color3,
	durationSec: number
): ()
	if type((WorldBuilderService :: any).setArenaStatusPylonPriority) == "function" then
		(WorldBuilderService :: any).setArenaStatusPylonPriority(
			mode,
			title,
			subtitle,
			color,
			durationSec
		)
	elseif type((WorldBuilderService :: any).updateArenaStatusPylons) == "function" then
		(WorldBuilderService :: any).updateArenaStatusPylons(title, subtitle, color)
	end
end

local function _restoreArenaStatusPylons(clearAll: boolean?): ()
	if type((WorldBuilderService :: any).clearArenaStatusPylonPriority) == "function" then
		(WorldBuilderService :: any).clearArenaStatusPylonPriority(
			if clearAll then nil else "Stagger"
		)
	end
	if type((TitanSpawnerService :: any).refreshStatusPylons) == "function" then
		(TitanSpawnerService :: any).refreshStatusPylons()
	end
end

local function _scheduleStaggerEnd(duration: number): ()
	_staggerToken += 1
	local token = _staggerToken
	task.delay(duration, function()
		if _staggerToken == token then
			_setResonanceNodesActive(false)
			_syncRailgunCapacitorsForStagger(false)
			_restoreFloodlightMode()
			_restoreArenaStatusPylons(false)
			local endPayload: Remotes.TitanStaggerPayload = {
				active = false,
				duration = 0,
				triggeredBy = "",
				isCoop = false,
				multiplier = 1.5,
			}
			Remotes.get("TitanStaggerState"):FireAllClients(endPayload)
			_pushTelemetryConsoleState()
		end
	end)
end

local function _resetStaggerState(): ()
	local wasActive = os.clock() < _staggerActiveUntil or _lastBreachAt > 0
	_lastBreachPlayer = nil
	_lastBreachName = nil
	_lastBreachAt = 0
	_staggerActiveUntil = 0
	_staggerCooldownUntil = 0
	_staggerExtendedOnce = false
	_executionActiveUntil = 0
	_staggerToken += 1
	_executionToken += 1
	_setResonanceNodesActive(false)
	_syncRailgunCapacitorsForStagger(false)
	_restoreFloodlightMode()
	_restoreArenaStatusPylons(true)
	if wasActive then
		local payload: Remotes.TitanStaggerPayload = {
			active = false,
			duration = 0,
			triggeredBy = "",
			isCoop = false,
			multiplier = 1.0,
		}
		Remotes.get("TitanStaggerState"):FireAllClients(payload)
	end
	SalvageService.resetSynergyOverdrive()
	SalvageService.resetEndgameCoreBonus()
	_pushTelemetryConsoleState()
end

function SalvageService.getEndgameCoreBonusPercent(): number
	return math.round(_endgameCoreBonusPct * 100)
end

function SalvageService.getEndgameCoreBonusMultiplier(): number
	return 1 + _endgameCoreBonusPct
end

function SalvageService.resetEndgameCoreBonus(): ()
	_endgameWeakpointsDestroyed = 0
	_endgameCoreBonusPct = 0
	Workspace:SetAttribute("TitanEndgameCoreBonusPct", 0)
end

function SalvageService.getWeakpointComboStacks(player: Player): number
	local entry = _weakpointCombo[player]
	if entry == nil or os.clock() > entry.expiresAt then
		return 0
	end
	return entry.stacks
end

function SalvageService.recordEndgameWeakpointDestroyed(tier: number): number
	if tier < TitanConfig.ENDGAME_MIN_TIER then
		return SalvageService.getEndgameCoreBonusPercent()
	end
	_endgameWeakpointsDestroyed += 1
	_endgameCoreBonusPct = math.min(
		TitanConfig.ENDGAME_WEAKPOINT_CORE_BONUS_CAP,
		_endgameWeakpointsDestroyed * TitanConfig.ENDGAME_WEAKPOINT_CORE_BONUS_STEP
	)
	local pct = SalvageService.getEndgameCoreBonusPercent()
	Workspace:SetAttribute("TitanEndgameCoreBonusPct", pct)
	return pct
end

function SalvageService.isSynergyOverdriveActive(): boolean
	return os.clock() < _synergyOverdriveUntil
end

function SalvageService.isMonumentBuffActive(): boolean
	return os.clock() < _monumentBuffUntil
end

function SalvageService.getServerTitanKills(): number
	return _serverTitanKills
end

function SalvageService.resetMonumentPrestigeBuff(): ()
	_monumentBuffToken += 1
	_monumentBuffUntil = 0
	Workspace:SetAttribute("MonumentBuffUntil", 0)
	if type((WorldBuilderService :: any).updateMonumentPrestigeDisplay) == "function" then
		WorldBuilderService.updateMonumentPrestigeDisplay(_serverTitanKills, false, 0)
	end
	if type((WorldBuilderService :: any).setMonumentPrestigeHandler) == "function" then
		WorldBuilderService.setMonumentPrestigeHandler(function(player: Player)
			local kills = SalvageService.getServerTitanKills()
			if SalvageService.isMonumentBuffActive() then
				PlayerDataService.sendToast(
					player,
					"★ Monument-Prestige-Segen bereits aktiv (+15% Cash & +10% Salvage-Speed)!",
					Color3.fromRGB(255, 215, 75)
				)
				return
			end
			if kills > 0 and kills % 3 == 0 then
				SalvageService.triggerMonumentPrestigeBuff(
					"Monument-Segen durch " .. player.DisplayName
				)
			else
				PlayerDataService.sendToast(
					player,
					string.format(
						"Monument-Meilenstein: %d/3 Titan-Kills bis zum Server-Segen!",
						kills % 3
					),
					Color3.fromRGB(255, 205, 95)
				)
			end
		end)
	end
end

function SalvageService.triggerMonumentPrestigeBuff(reason: string?): boolean
	local now = os.clock()
	_monumentBuffToken += 1
	local token = _monumentBuffToken
	_monumentBuffUntil = now + MONUMENT_BUFF_DURATION
	Workspace:SetAttribute("MonumentBuffUntil", _monumentBuffUntil)

	if type((WorldBuilderService :: any).updateMonumentPrestigeDisplay) == "function" then
		WorldBuilderService.updateMonumentPrestigeDisplay(
			_serverTitanKills,
			true,
			MONUMENT_BUFF_DURATION
		)
	end

	Remotes.get("ActionFeed"):FireAllClients({
		text = string.format(
			"★ MONUMENT PRESTIGE! %s — +15%% CASH & +10%% SALVAGE-SPEED (%.0fs)!",
			reason or "Server-Meilenstein",
			MONUMENT_BUFF_DURATION
		),
		color = Color3.fromRGB(255, 210, 75),
	})

	task.spawn(function()
		while _monumentBuffToken == token do
			local remaining = _monumentBuffUntil - os.clock()
			if remaining <= 0 then
				break
			end
			if type((WorldBuilderService :: any).updateMonumentPrestigeDisplay) == "function" then
				WorldBuilderService.updateMonumentPrestigeDisplay(
					_serverTitanKills,
					true,
					remaining
				)
			end
			task.wait(math.min(1.0, remaining))
		end
		if _monumentBuffToken == token then
			_monumentBuffUntil = 0
			Workspace:SetAttribute("MonumentBuffUntil", 0)
			if type((WorldBuilderService :: any).updateMonumentPrestigeDisplay) == "function" then
				WorldBuilderService.updateMonumentPrestigeDisplay(_serverTitanKills, false, 0)
			end
		end
	end)

	return true
end

function SalvageService.recordServerTitanKill(harvesterName: string?): number
	_serverTitanKills += 1
	Workspace:SetAttribute("ServerTitanKills", _serverTitanKills)
	if _serverTitanKills % MONUMENT_KILL_MILESTONE == 0 then
		local reason = string.format(
			"%d. Titan besiegt%s",
			_serverTitanKills,
			if harvesterName and harvesterName ~= "" then " (" .. harvesterName .. ")" else ""
		)
		SalvageService.triggerMonumentPrestigeBuff(reason)
	else
		local remaining = math.max(0, _monumentBuffUntil - os.clock())
		if type((WorldBuilderService :: any).updateMonumentPrestigeDisplay) == "function" then
			WorldBuilderService.updateMonumentPrestigeDisplay(
				_serverTitanKills,
				SalvageService.isMonumentBuffActive(),
				remaining
			)
		end
	end
	return _serverTitanKills
end

function SalvageService.resetSynergyOverdrive(): ()
	local wasActive = os.clock() < _synergyOverdriveUntil
	_synergyOverdriveToken += 1
	_synergyOverdriveUntil = 0
	_synergyOverdriveCooldownUntil = 0
	table.clear(_recentCutPlayers)
	Workspace:SetAttribute("SynergyOverdriveUntil", 0)
	_setSteamManifoldState("Idle")
	if wasActive then
		_pushTelemetryConsoleState()
	end
end

function SalvageService.triggerSynergyOverdrive(reason: string): boolean
	local now = os.clock()
	if now < _synergyOverdriveUntil or now < _synergyOverdriveCooldownUntil then
		return false
	end

	_synergyOverdriveToken += 1
	local token = _synergyOverdriveToken
	_synergyOverdriveUntil = now + SYNERGY_OVERDRIVE_DURATION
	_synergyOverdriveCooldownUntil = now + SYNERGY_OVERDRIVE_COOLDOWN
	Workspace:SetAttribute("SynergyOverdriveUntil", _synergyOverdriveUntil)
	_setSteamManifoldState("Overdrive")
	_pushTelemetryConsoleState()

	Remotes.get("ActionFeed"):FireAllClients({
		text = string.format(
			"⚡ SALVAGE LINK 2.0! SYNERGY OVERDRIVE (%s) — +25%% SCHADEN & +15%% CASH (%.0fs)!",
			reason,
			SYNERGY_OVERDRIVE_DURATION
		),
		color = Color3.fromRGB(255, 210, 75),
	})

	task.delay(SYNERGY_OVERDRIVE_DURATION, function()
		if _synergyOverdriveToken == token then
			_synergyOverdriveUntil = 0
			Workspace:SetAttribute("SynergyOverdriveUntil", 0)
			_setSteamManifoldState("Idle")
			_pushTelemetryConsoleState()
		end
	end)

	return true
end

function SalvageService.isStaggerActive(): boolean
	return os.clock() < _staggerActiveUntil
end

function SalvageService.damageTitanPartWithExecution(
	player: Player,
	targetPart: BasePart,
	damage: number
): (boolean, boolean, number, boolean)
	local isCoreTarget = targetPart:GetAttribute("IsTitanCore") == true
	local wasWeakpoint = targetPart:GetAttribute("IsBreakGroup") == true
		and (
			targetPart:GetAttribute("IsCritWeakpoint") == true
			or targetPart:GetAttribute("IsWeakpoint") == true
			or targetPart.Name == "OverloadHeatVent"
			or targetPart:GetAttribute("PartType") == "HeatVent"
		)
	local staggerExecEligible = isCoreTarget
		and SalvageService.isStaggerActive()
		and targetPart:GetAttribute("CoreLocked") ~= true
	local origCoreVal = (targetPart:GetAttribute("Value") :: number?)
		or TitanConfig.CORE_CONFIG.value
	if staggerExecEligible then
		targetPart:SetAttribute("Value", math.round(origCoreVal * 1.35))
	end

	local effectiveDamage = damage
	if
		isCoreTarget
		and targetPart:GetAttribute("CoreLocked") ~= true
		and _endgameCoreBonusPct > 0
	then
		effectiveDamage *= (1 + _endgameCoreBonusPct)
	end

	local hitAccepted, detached, hpRatio, isCrit =
		TitanSpawnerService.damagePart(player, targetPart, effectiveDamage)
	if hitAccepted then
		RaidRewardService.recordDamage(player, effectiveDamage)
	end
	if hitAccepted and detached then
		FinisherChainService.recordWeakpointBreak(player)
	end
	if hitAccepted and detached and isCoreTarget then
		SalvageService.recordServerTitanKill(player.DisplayName)
		RaidRewardService.payoutAndReset()
	end
	if hitAccepted and detached and wasWeakpoint then
		local tierAttr = Workspace:GetAttribute("TitanEndgameTier")
		local activeTier = if type(tierAttr) == "number" then tierAttr else 1
		if activeTier >= TitanConfig.ENDGAME_MIN_TIER then
			local prevPct = SalvageService.getEndgameCoreBonusPercent()
			local newPct = SalvageService.recordEndgameWeakpointDestroyed(activeTier)
			if newPct > prevPct then
				Remotes.get("ActionFeed"):FireAllClients({
					text = string.format(
						"⚡ ENDGAME WEAKPOINT! %s erhöht Core-Expose-Bonus auf +%d%% (Max +45%%)!",
						player.DisplayName,
						newPct
					),
					color = Color3.fromRGB(255, 206, 78),
				})
			end
		end
	end
	if staggerExecEligible then
		if detached then
			local cashBonus = math.max(10, math.round(origCoreVal * 0.35))
			if SalvageService.isMonumentBuffActive() then
				cashBonus = math.round(cashBonus * 1.15)
			end
			local chainCashMult = FinisherChainService.getCashMultiplier()
			if chainCashMult > 1.0 then
				cashBonus = math.round(cashBonus * chainCashMult)
			end
			local weatherCashMultAttr = Workspace:GetAttribute("WeatherCashMult")
			if type(weatherCashMultAttr) == "number" and weatherCashMultAttr > 1.0 then
				cashBonus = math.round(cashBonus * weatherCashMultAttr)
			end
			PlayerDataService.addCash(player, cashBonus)
			PlayerDataService.sync(player)

			local activeTitan = Workspace:FindFirstChild("ActiveTitan")
			local classIdAttr = if activeTitan
				then activeTitan:GetAttribute("TitanClassId")
				else nil
			local classDef = if type(classIdAttr) == "string"
					and TitanConfig.TITAN_CLASSES[classIdAttr]
				then TitanConfig.TITAN_CLASSES[classIdAttr]
				else TitanConfig.TITAN_CLASSES.MK1_RostKrake

			local finisherPayload: Remotes.TitanCollapseFinisherPayload = {
				titanName = classDef.displayName,
				classId = classDef.id,
				position = TitanConfig.PIT_CENTER,
				accentColor = classDef.accentColor,
				duration = 2.4,
				harvesterName = player.DisplayName,
				isStaggerExecution = true,
				bonusPercent = 35,
			}
			Remotes.get("TitanCollapseFinisher"):FireAllClients(finisherPayload)
			_setArenaFloodlightMode("Execution")
			_setArenaStatusPylonPriority(
				"Execution",
				"⚡ STAGGER EXECUTION",
				"+35% BONUS-LOOT GESICHERT",
				Color3.fromRGB(255, 215, 75),
				2.4
			)
			Remotes.get("ActionFeed"):FireAllClients({
				text = string.format(
					"⚡ STAGGER EXECUTION! %s sichert %s Kern (+35%% Schrottwert & +$%d)!",
					player.DisplayName,
					classDef.displayName,
					cashBonus
				),
				color = Color3.fromRGB(255, 215, 75),
			})
			_executionActiveUntil = os.clock() + 2.4
			_executionToken += 1
			local execToken = _executionToken
			_pushTelemetryConsoleState()
			task.delay(2.4, function()
				if _executionToken == execToken then
					_executionActiveUntil = 0
					_pushTelemetryConsoleState()
				end
			end)
		else
			targetPart:SetAttribute("Value", origCoreVal)
		end
	end

	return hitAccepted, detached, hpRatio, isCrit
end

function SalvageService.triggerRailgunOvercharge(player: Player, targetPos: Vector3): boolean
	if not SalvageService.isStaggerActive() then
		return false
	end

	local activeTitan = Workspace:FindFirstChild("ActiveTitan")
	if activeTitan then
		local weakpoints: { BasePart } = {}
		local regulars: { BasePart } = {}
		local unlockedCore: BasePart? = nil

		for _, desc in ipairs(activeTitan:GetDescendants()) do
			if desc:IsA("BasePart") then
				if desc:GetAttribute("IsBreakGroup") == true then
					local isWeak = desc:GetAttribute("IsCritWeakpoint") == true
						or desc:GetAttribute("IsWeakpoint") == true
						or desc.Name == "OverloadHeatVent"
						or desc:GetAttribute("PartType") == "HeatVent"
					if isWeak then
						table.insert(weakpoints, desc)
					else
						table.insert(regulars, desc)
					end
				elseif
					desc:GetAttribute("IsTitanCore") == true
					and desc:GetAttribute("CoreLocked") ~= true
				then
					unlockedCore = desc
				end
			end
		end

		local function _sortByDistance(a: BasePart, b: BasePart): boolean
			return (a.Position - targetPos).Magnitude < (b.Position - targetPos).Magnitude
		end
		table.sort(weakpoints, _sortByDistance)
		table.sort(regulars, _sortByDistance)

		local targets: { BasePart } = {}
		for _, wp in ipairs(weakpoints) do
			if #targets >= 2 then
				break
			end
			table.insert(targets, wp)
		end
		for _, reg in ipairs(regulars) do
			if #targets >= 2 then
				break
			end
			table.insert(targets, reg)
		end
		if #targets < 2 and unlockedCore then
			table.insert(targets, unlockedCore)
		end

		local chainDamage = 180
		local sparkColor = Color3.fromRGB(255, 210, 75)
		for _, part in ipairs(targets) do
			if part.Parent then
				local hitAccepted, detached, hpRatio, isCrit =
					SalvageService.damageTitanPartWithExecution(player, part, chainDamage)
				if hitAccepted then
					if detached then
						PlayerDataService.addCombo(player)
						PlayerDataService.addSeasonXp(player, 12)
						QuestService.recordProgress(player, "CutParts8", 1)
						PlayerDataService.sync(player)
					end
					Remotes.get("DamageNumber"):FireClient(player, {
						position = part.Position,
						amount = chainDamage,
						isCrit = true or isCrit,
						isOverdrive = false,
						isBreach = true,
					})
					Remotes.get("CutVfx"):FireAllClients({
						cutterPlayer = player,
						targetPart = part,
						hitPos = part.Position,
						hpRatio = hpRatio,
						detached = detached,
						beamColor = sparkColor,
						isCrit = true,
						isBreach = true,
					})
				end
			end
		end
	end

	if not _staggerExtendedOnce then
		_staggerExtendedOnce = true
		_staggerActiveUntil += 1.5
		local remaining = math.max(0.1, _staggerActiveUntil - os.clock())
		_scheduleStaggerEnd(remaining)
		_setArenaStatusPylonPriority(
			"Stagger",
			"⚡ RESONANCE STAGGER",
			"1.5× SCHADEN · RAILGUN OVERCHARGE",
			Color3.fromRGB(90, 245, 255),
			remaining
		)

		local updatePayload: Remotes.TitanStaggerPayload = {
			active = true,
			duration = remaining,
			triggeredBy = player.DisplayName,
			isCoop = false,
			multiplier = 1.5,
		}
		Remotes.get("TitanStaggerState"):FireAllClients(updatePayload)
		Remotes.get("ActionFeed"):FireAllClients({
			text = "⚡ " .. player.DisplayName .. " überlädt die PIT RAILGUN — +1.5s STAGGER!",
			color = Color3.fromRGB(255, 210, 75),
		})
		if type((WorldBuilderService :: any).updatePitHologram) == "function" then
			WorldBuilderService.updatePitHologram(
				"⚡ RAILGUN OVERCHARGE +1.5s",
				player.DisplayName .. " — STAGGER VERLÄNGERT!",
				Color3.fromRGB(255, 210, 75)
			)
		end
		_pushTelemetryConsoleState()
	end

	return true
end

function SalvageService.grantAerialBoost(player: Player, duration: number, source: string): ()
	local expiresAt = os.clock() + duration
	_airborneBoostUntil[player] = expiresAt
	player:SetAttribute("AirborneBoostUntil", expiresAt)
	local payload: Remotes.AerialBoostPayload = {
		active = true,
		expiresAt = expiresAt,
		source = source,
	}
	Remotes.get("AerialBoostState"):FireClient(player, payload)
end

function SalvageService.extendAerialWindow(player: Player, bonusSec: number, source: string?): ()
	local now = os.clock()
	local boostUntilAttr = (player:GetAttribute("AirborneBoostUntil") :: number?) or 0
	local boostUntilMem = _airborneBoostUntil[player] or 0
	local currentBoostUntil = math.max(boostUntilAttr, boostUntilMem)
	local chainExpires = _aerialChainExpiresAt[player] or 0
	local hasActiveWindow = currentBoostUntil > now or chainExpires > now

	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	local isFloorAir = hum ~= nil and hum.FloorMaterial == Enum.Material.Air

	if not hasActiveWindow and not isFloorAir then
		return
	end

	local newExpiry: number
	if hasActiveWindow then
		local newBoostUntil = math.min(now + 6.0, math.max(now, currentBoostUntil) + bonusSec)
		local newChainExpires = math.min(now + 6.0, math.max(now, chainExpires) + bonusSec)
		newExpiry = math.max(newBoostUntil, newChainExpires)
		_airborneBoostUntil[player] = newBoostUntil
		player:SetAttribute("AirborneBoostUntil", newBoostUntil)
		_aerialChainExpiresAt[player] = newChainExpires
	else
		newExpiry = now + math.min(6.0, bonusSec)
		_airborneBoostUntil[player] = newExpiry
		player:SetAttribute("AirborneBoostUntil", newExpiry)
		_aerialChainExpiresAt[player] = newExpiry
	end

	local chain = math.max(1, _aerialChainCount[player] or 1)
	_aerialChainCount[player] = chain
	local mult = if chain >= 3 then 2.2 elseif chain == 2 then 1.9 else 1.6

	local payload: Remotes.AerialBoostPayload = {
		active = true,
		expiresAt = newExpiry,
		source = source or "BoosterRing",
		chainCount = chain,
		multiplier = mult,
	}
	Remotes.get("AerialBoostState"):FireClient(player, payload)
end

function SalvageService.init(): ()
	Workspace:SetAttribute("SynergyOverdriveUntil", 0)
	Workspace:SetAttribute("MonumentBuffUntil", 0)
	Workspace:SetAttribute("TitanEndgameCoreBonusPct", 0)
	if type((WorldBuilderService :: any).updateMonumentPrestigeDisplay) == "function" then
		WorldBuilderService.updateMonumentPrestigeDisplay(_serverTitanKills, false, 0)
	end
	if type((WorldBuilderService :: any).setMonumentPrestigeHandler) == "function" then
		WorldBuilderService.setMonumentPrestigeHandler(function(player: Player)
			local kills = SalvageService.getServerTitanKills()
			if SalvageService.isMonumentBuffActive() then
				PlayerDataService.sendToast(
					player,
					"★ Monument-Prestige-Segen bereits aktiv (+15% Cash & +10% Salvage-Speed)!",
					Color3.fromRGB(255, 215, 75)
				)
				return
			end
			if kills > 0 and kills % 3 == 0 then
				SalvageService.triggerMonumentPrestigeBuff(
					"Monument-Segen durch " .. player.DisplayName
				)
			else
				PlayerDataService.sendToast(
					player,
					string.format(
						"Monument-Meilenstein: %d/3 Titan-Kills bis zum Server-Segen!",
						kills % 3
					),
					Color3.fromRGB(255, 205, 95)
				)
			end
		end)
	end
	TitanSpawnerService.setOnTitanRespawnHandler(_resetStaggerState)
	CoopExtractionService.setOnSynergyActiveHandler(function(playerCount: number)
		SalvageService.triggerSynergyOverdrive(string.format("%d Spieler Co-op", playerCount))
	end)
	if type((WorldBuilderService :: any).setAerialBoosterRingHandler) == "function" then
		(WorldBuilderService :: any).setAerialBoosterRingHandler(
			function(player: Player, _ringPart: BasePart)
				SalvageService.extendAerialWindow(player, 2.2, "BoosterRing")
			end
		)
	end
	if type((WorldBuilderService :: any).setTelemetryConsoleHandler) == "function" then
		WorldBuilderService.setTelemetryConsoleHandler(function(player: Player)
			_pushTelemetryConsoleState()
			local snap = TitanSpawnerService.getTelemetrySnapshot()
			if not snap.active then
				PlayerDataService.sendToast(
					player,
					string.format(
						"◆ TELEMETRIE: Kein Titan aktiv · Respawn in %ds",
						snap.nextSpawnIn
					),
					Color3.fromRGB(130, 185, 225)
				)
				return
			end

			local phaseLabel = if SalvageService.isStaggerActive()
				then "⚡ STAGGER (1.5×)"
				elseif OverloadPhaseService.isActive() then "⚡ OVERLOAD"
				elseif snap.integrityPercent <= 15 then "⚡ KRITISCH"
				else "NOMINAL"

			local coreLabel = if snap.coreHarvested
				then "GEERNTET"
				elseif snap.coreExposed then "KERN OFFEN"
				else "KERN VERSIEGELT"

			local msg = string.format(
				"◆ %s (%s) · %d%% HP · %s · Teile %d/%d · %s",
				snap.titanName,
				snap.rarityLabel,
				snap.integrityPercent,
				phaseLabel,
				snap.remainingBreakGroups,
				snap.totalBreakGroups,
				coreLabel
			)
			local toastColor = if SalvageService.isStaggerActive()
				then Color3.fromRGB(90, 245, 255)
				elseif
					OverloadPhaseService.isActive() or snap.integrityPercent < 40
				then Color3.fromRGB(255, 115, 45)
				else Color3.fromRGB(70, 230, 255)
			PlayerDataService.sendToast(player, msg, toastColor)
		end)
	end
	Remotes.get("CutterOverdrive").OnServerEvent:Connect(function(player: Player)
		if not _overdriveLimiter.consume(player) then
			return
		end
		-- CUT_V2: die Hitze gehoert dem Server, der alte 3x-Knopf (nur client-geprueft) entfaellt
		if FeatureFlags.CUT_V2 then
			return
		end
		if not SecurityAudit.isAlive(player) then
			return
		end
		local now = os.clock()
		if now < (_overdriveCooldownUntil[player] or 0) then
			return
		end
		_overdriveCooldownUntil[player] = now + 6.0
		_overdriveUntil[player] = now + 3.0
	end)

	local cut = Remotes.get("CutBreakGroup")
	cut.OnServerEvent:Connect(function(player: Player, targetPart: unknown, aim: unknown)
		if not _limiter.consume(player) then
			return
		end
		if FeatureFlags.CUT_V2 and CutRules.isJammed(player) then
			return
		end

		local now = os.clock()
		local bossRushActive = Workspace:GetAttribute("BossRushState") == "Active"
		local droneFusionAttr = player:GetAttribute("DroneFusionTier")
		local droneFusionTier = if type(droneFusionAttr) == "number" then droneFusionAttr else 0
		local speedDiv = 1.0
		if SalvageService.isMonumentBuffActive() then
			speedDiv *= 1.10
		end
		if bossRushActive then
			speedDiv *= 1.25
		end
		if droneFusionTier >= 1 then
			speedDiv *= (1 + math.min(droneFusionTier, 5) * 0.06)
		end
		local effectiveCooldown = (TitanConfig.CUT_COOLDOWN / speedDiv) - 0.05
		if _lastCutAt[player] and now - _lastCutAt[player] < effectiveCooldown then
			return
		end
		_lastCutAt[player] = now

		if typeof(targetPart) ~= "Instance" or not targetPart:IsA("BasePart") then
			SecurityAudit.logViolation(player, "CutBreakGroup", "InvalidTargetPart")
			return
		end

		local surfaceReach = TitanConfig.MAX_CUT_REACH + 5 + targetPart.Size.Magnitude * 0.45
		if
			not SecurityAudit.isWithinDistance(
				player,
				targetPart.Position,
				surfaceReach,
				"CutBreakGroup"
			)
		then
			return
		end

		local cutterLevel = PlayerDataService.getUpgradeLevel(player, "CutterPower")
		CrewService.recordTitanCut(player)
		local damage = Upgrades.getValue("CutterPower", cutterLevel)
			* WorldEventService.getActiveCutDamageMultiplier()
			* CrewService.getCoopCutMultiplier(player)
			* CoopExtractionService.getSynergyMultiplier(player)
			* (1 + PlayerDataService.getRelicBonus(player, "cutDamageMult"))
			* TitanCannonService.getCutDamageMult(player)
			* TitanWindowService.getCutMult()
		if PlayerDataService.hasSkill(player, "Scav_CutSpeed") then
			damage *= 1.15
		end
		if
			PlayerDataService.hasSkill(player, "Phan_VaultBreak")
			and (
				targetPart:GetAttribute("IsHarbourBoss") == true
				or targetPart:GetAttribute("IsCrawler") == true
			)
		then
			damage *= 1.3
		end
		local skillCrit = false
		if
			not FeatureFlags.CUT_V2
			and PlayerDataService.hasSkill(player, "Scav_CritChance")
			and math.random() < 0.20
		then
			damage *= 2.0
			skillCrit = true
		end
		local isOverdrive = now < (_overdriveUntil[player] or 0)
		if isOverdrive then
			damage *= 3.0
		end
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local isFloorAir = hum ~= nil and hum.FloorMaterial == Enum.Material.Air
		local boostUntil = math.max(
			_airborneBoostUntil[player] or 0,
			(player:GetAttribute("AirborneBoostUntil") :: number?) or 0
		)
		local isAerial = isFloorAir or now < boostUntil
		local aerialChain: number? = nil
		local aerialMult = 1.0
		local detachBonusPct = 0.15
		if isAerial then
			local chain = if now <= (_aerialChainExpiresAt[player] or 0)
				then math.min(3, (_aerialChainCount[player] or 0) + 1)
				else 1
			_aerialChainCount[player] = chain
			_aerialChainExpiresAt[player] = now + 5.5
			aerialChain = chain
			aerialMult = if chain >= 3 then 2.2 elseif chain == 2 then 1.9 else 1.6
			detachBonusPct = if chain >= 3 then 0.30 elseif chain == 2 then 0.20 else 0.15
			damage *= aerialMult
			local boostPayload: Remotes.AerialBoostPayload = {
				active = true,
				expiresAt = math.max(boostUntil, now + 4.0),
				source = "AerialChain",
				chainCount = chain,
				multiplier = aerialMult,
			}
			Remotes.get("AerialBoostState"):FireClient(player, boostPayload)
		else
			_aerialChainCount[player] = nil
			_aerialChainExpiresAt[player] = nil
		end

		local isWeakpoint = targetPart:GetAttribute("IsWeakpoint") == true
			or targetPart.Name == "OverloadHeatVent"
			or targetPart:GetAttribute("PartType") == "HeatVent"
		local isBreach = false
		if
			isAerial
			and (aerialChain or 0) >= 3
			and isWeakpoint
			and now >= (_breachCooldown[player] or 0)
		then
			isBreach = true
			damage *= 1.25
			detachBonusPct += 0.25
		end

		local tierDef = ToolTiers.getForLevel(cutterLevel)

		local hitAccepted, detached, hpRatio, isCrit = false, false, 1, false
		local isOverheatZone = false
		-- vor dem Treffer merken: ein abgetrenntes Teil springt sofort weg
		local cutPosition = targetPart.Position
		local cutColor = targetPart.Color
		local roll: CutRules.Roll? = nil
		if FeatureFlags.CUT_V2 then
			local critBonus = if PlayerDataService.hasSkill(player, "Scav_CritChance")
				then 0.2
				else 0
			local made = CutRules.roll(player, targetPart, aim, critBonus)
			roll = made
			skillCrit = made.crit
			-- Kriecher, Pylone und Wracks haben keine Schadensdeckelung
			if
				targetPart:GetAttribute("IsCrawler") == true
				or targetPart:GetAttribute("IsHarbourBoss") == true
				or targetPart:GetAttribute("IsSprinter") == true
				or targetPart:GetAttribute("IsShieldPylon") == true
				or targetPart:GetAttribute("IsZoneWreck") == true
			then
				damage *= made.mult
			end
		end
		if targetPart:GetAttribute("IsCrawler") == true then
			hitAccepted, detached, hpRatio =
				CrawlerAiService.damageCrawler(player, targetPart, damage)
		elseif targetPart:GetAttribute("IsHarbourBoss") == true then
			hitAccepted, detached, hpRatio =
				HarbourCrabService.damage(player, targetPart, damage)
		elseif targetPart:GetAttribute("IsSprinter") == true then
			hitAccepted, detached, hpRatio =
				ScrapSprinterService.damage(player, targetPart, damage)
		elseif targetPart:GetAttribute("IsShieldPylon") == true then
			hitAccepted, detached, hpRatio =
				TitanShieldService.damagePylon(player, targetPart, damage)
		elseif targetPart:GetAttribute("IsZoneWreck") == true then
			hitAccepted, detached, hpRatio =
				ZoneGameplayService.handleZoneWreckCut(player, targetPart, damage)
		else
			-- wer mitgeschnitten hat, bekommt beim Sieg den Titan angerechnet
			player:SetAttribute("LastTitanCutAt", os.clock())
			if now < _staggerActiveUntil then
				damage *= 1.5
			end
			if TitanShieldService.isShieldBreakActive() then
				damage *= 1.20
			end
			if SalvageService.isSynergyOverdriveActive() then
				damage *= 1.25
			end
			if SalvageService.isMonumentBuffActive() then
				damage *= 1.10
			end
			if bossRushActive then
				damage *= 1.25
			end
			if OverloadPhaseService.isActive() and hrp and hrp:IsA("BasePart") then
				local dx = hrp.Position.X - TitanConfig.PIT_CENTER.X
				local dz = hrp.Position.Z - TitanConfig.PIT_CENTER.Z
				if (dx * dx + dz * dz) <= (22 * 22) then
					isOverheatZone = true
					damage *= 1.25
				end
			end
			if
				Workspace:GetAttribute("MagneticSurgeState") == "Surge"
				and (
					isAerial
					or (
						hrp ~= nil
						and hrp:IsA("BasePart")
						and hrp.Position.Y >= (TitanConfig.DOCK_HEIGHT - 2)
					)
				)
			then
				damage *= 1.20
			end
			local counterUntilAttr = Workspace:GetAttribute("EndgameAttackCounterUntil")
			if type(counterUntilAttr) == "number" and counterUntilAttr > now then
				damage *= 1.25
			end
			local finisherChainMultAttr = Workspace:GetAttribute("FinisherChainMult")
			if type(finisherChainMultAttr) == "number" and finisherChainMultAttr > 1.0 then
				damage *= finisherChainMultAttr
			end
			local weatherDmgMultAttr = Workspace:GetAttribute("WeatherDamageMult")
			if type(weatherDmgMultAttr) == "number" and weatherDmgMultAttr > 1.0 then
				damage *= weatherDmgMultAttr
			end
			local bossCounterUntilAttr = Workspace:GetAttribute("BossCounterWindowUntil")
			if type(bossCounterUntilAttr) == "number" and bossCounterUntilAttr > now then
				damage *= 2.5
			end
			if
				_lastTitanCutPlayer ~= nil
				and _lastTitanCutPlayer ~= player
				and _lastTitanCutPlayer.Parent == Players
				and (now - _lastTitanCutAt) <= 4.0
			then
				damage *= 1.25
				local otherPlayer = _lastTitanCutPlayer :: Player
				local aId = player.UserId
				local bId = otherPlayer.UserId
				local pairKey = if aId < bId
					then string.format("%d_%d", aId, bId)
					else string.format("%d_%d", bId, aId)
				if (now - (_squadLinkLastFxAt[pairKey] or 0)) >= 2.0 then
					_squadLinkLastFxAt[pairKey] = now
					local squadPayload: Remotes.SquadLinkFxPayload = {
						playerA = player,
						playerB = otherPlayer,
						accentColor = Color3.fromRGB(0, 235, 255),
						duration = 2.2,
					}
					Remotes.get("SquadLinkFx"):FireAllClients(squadPayload)
				end
			end
			damage = math.min(
				damage,
				Overhaul73Config.computeCutDamageCap(Upgrades.getValue("CutterPower", cutterLevel))
			)
			if isWeakpoint or targetPart:GetAttribute("IsCritWeakpoint") == true then
				local prev = SalvageService.getWeakpointComboStacks(player)
				local stacks = math.min(prev + 1, BossPhaseConfig.WEAKPOINT_COMBO_MAX_STACKS)
				_weakpointCombo[player] = {
					stacks = stacks,
					expiresAt = now + BossPhaseConfig.WEAKPOINT_COMBO_WINDOW_SEC,
				}
				player:SetAttribute("WeakpointComboStacks", stacks)
				damage *= BossPhaseConfig.computeWeakpointComboMult(stacks)
			end
			-- nach dem Deckel, sonst waere "Schwachpunkt 2-fach" mit Boni wirkungslos
			if roll then
				damage *= roll.mult
			end
			hitAccepted, detached, hpRatio, isCrit =
				SalvageService.damageTitanPartWithExecution(player, targetPart, damage)
			if hitAccepted then
				_lastTitanCutPlayer = player
				_lastTitanCutAt = now
				DuoChallengeService.recordCut(player)
			end
		end
		isCrit = isCrit or skillCrit

		if hitAccepted then
			if roll then
				local outcome = CutRules.commit(player, roll, detached)
				local statePayload: Remotes.CutV2Payload = {
					heat = outcome.heat,
					jamRemaining = outcome.jamRemaining,
					combo = roll.combo,
					weakHit = roll.weakHit,
					crit = roll.crit,
					gold = roll.gold,
					amount = math.round(damage),
					position = cutPosition,
					detached = detached,
					color = cutColor,
				}
				Remotes.get("CutV2State"):FireClient(player, statePayload)
			end
			AnalyticsService.logOnboardingStep(player, 2, "FirstCut")
			_recentCutPlayers[player] = now
			local activeCutters = 0
			for cutter, cutAt in pairs(_recentCutPlayers) do
				if (now - cutAt) <= SYNERGY_CUT_WINDOW and cutter.Parent == Players then
					activeCutters += 1
				else
					_recentCutPlayers[cutter] = nil
				end
			end
			if activeCutters >= 2 then
				SalvageService.triggerSynergyOverdrive("Co-op Schnitt")
			elseif isAerial and (aerialChain or 0) >= 3 and OverloadPhaseService.isActive() then
				SalvageService.triggerSynergyOverdrive("Solo Overload Aerial ×3")
			end

			local serverOverdriveUntil = Workspace:GetAttribute("ServerOverdriveUntil")
			local serverOverdriveActive = type(serverOverdriveUntil) == "number"
				and serverOverdriveUntil > now
			local serverOverdriveMultAttr = Workspace:GetAttribute("ServerOverdriveMult")
			local _serverOverdriveMult = if serverOverdriveActive
					and type(serverOverdriveMultAttr) == "number"
				then serverOverdriveMultAttr
				else 1.0
			if serverOverdriveActive then
				player:SetAttribute("ServerOverdriveLuckBonus", 0.50)
			else
				player:SetAttribute("ServerOverdriveLuckBonus", 0)
			end
			if droneFusionTier >= 1 then
				player:SetAttribute("DroneFusionLuckBonus", math.min(droneFusionTier, 5) * 0.08)
			end
			if _onBountyProgress then
				_onBountyProgress("OverdriveRaider", math.max(1, math.round(damage)), player)
			end

			if detached then
				if targetPart:GetAttribute("IsZoneWreck") == true then
					if _onBountyProgress then
						_onBountyProgress("ZoneWreckSweeper", 1, player)
					end
				elseif
					targetPart:GetAttribute("IsCrawler") ~= true
					and targetPart:GetAttribute("IsShieldPylon") ~= true
				then
					local normal = Vector3.yAxis
					local activeTitan = Workspace:FindFirstChild("ActiveTitan")
					if activeTitan and activeTitan:IsA("Model") and activeTitan.PrimaryPart then
						local delta = targetPart.Position - activeTitan.PrimaryPart.Position
						if delta.Magnitude > 0.05 then
							normal = delta.Unit
						end
					end
					local isWp = isWeakpoint or targetPart:GetAttribute("IsCritWeakpoint") == true
					local shearColor = if isWp
						then Color3.fromRGB(255, 200, 60)
						else tierDef.beamColor
					local shearPayload: Remotes.ArmorShearFxPayload = {
						position = targetPart.Position,
						normal = normal,
						accentColor = shearColor,
						isWeakpoint = isWp,
						plateCount = if isWp then 5 else 3,
					}
					Remotes.get("ArmorShearFx"):FireAllClients(shearPayload)

					local partVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local volatileAmount =
						math.max(15, math.round(partVal * (if isWp then 0.65 else 0.35)))
					local zoneIdAttr = targetPart:GetAttribute("ZoneId")
					local playerZoneAttr = player:GetAttribute("CurrentZone")
					local zoneId: string? = if type(zoneIdAttr) == "string"
						then zoneIdAttr
						elseif type(playerZoneAttr) == "string" then playerZoneAttr
						else nil
					if _onVolatileCargo then
						_onVolatileCargo(player, volatileAmount, zoneId)
					end
					if isWp and _onBountyProgress then
						_onBountyProgress("WeakpointHunter", 1, player)
					end
					local orbColor = if isCrit
						then Color3.fromRGB(255, 195, 55)
						else Color3.fromRGB(0, 235, 255)
					local bossCounterUntilAttr = Workspace:GetAttribute("BossCounterWindowUntil")
					local bossCounterBonusOrbs = if type(bossCounterUntilAttr) == "number"
							and bossCounterUntilAttr > now
						then 6
						else 0
					local overdriveBonusOrbs = if serverOverdriveActive then 2 else 0
					local orbPayload: Remotes.LootOrbBurstPayload = {
						origin = targetPart.Position,
						count = (if isCrit then 8 else 5)
							+ bossCounterBonusOrbs
							+ overdriveBonusOrbs,
						color = orbColor,
						cashAmount = (targetPart:GetAttribute("Value") :: number?) or 20,
						rarityLabel = if isCrit then "KRITISCH" else "SCHROTT",
					}
					-- CUT_V2 zeigt stattdessen die zersprungenen Beutestuecke
					if not FeatureFlags.CUT_V2 then
						Remotes.get("LootOrbBurst"):FireClient(player, orbPayload)
					end
				end
				if serverOverdriveActive then
					local partVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local overdriveCashBonus = math.max(2, math.round(partVal * 0.25))
					PlayerDataService.addCash(player, overdriveCashBonus)
				end
				PlayerDataService.addCombo(player)
				PlayerDataService.addSeasonXp(player, 12)
				QuestService.recordProgress(player, "CutParts8", 1)
				local synergyActive = SalvageService.isSynergyOverdriveActive()
				local monumentActive = SalvageService.isMonumentBuffActive()
				local chainCashMult = FinisherChainService.getCashMultiplier()
				local weatherCashMultAttr = Workspace:GetAttribute("WeatherCashMult")
				local weatherCashMult = if type(weatherCashMultAttr) == "number"
						and weatherCashMultAttr > 1.0
					then weatherCashMultAttr
					else 1.0
				if synergyActive then
					local partVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local synergyCashBonus = math.max(2, math.round(partVal * 0.15))
					PlayerDataService.addCash(player, synergyCashBonus)
				end
				if monumentActive then
					local partVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local monumentCashBonus = math.max(2, math.round(partVal * 0.15))
					PlayerDataService.addCash(player, monumentCashBonus)
				end
				if bossRushActive then
					local partVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local rushCashBonus = math.max(3, math.round(partVal * 0.35))
					PlayerDataService.addCash(player, rushCashBonus)
				end
				if chainCashMult > 1.0 then
					local partVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local chainCashBonus = math.max(1, math.round(partVal * (chainCashMult - 1.0)))
					PlayerDataService.addCash(player, chainCashBonus)
				end
				if weatherCashMult > 1.0 then
					local partVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local weatherCashBonus =
						math.max(1, math.round(partVal * (weatherCashMult - 1.0)))
					PlayerDataService.addCash(player, weatherCashBonus)
				end
				if isAerial then
					local chain = aerialChain or 1
					local baseVal = (targetPart:GetAttribute("Value") :: number?) or 20
					local aerialBonus = math.max(5, math.round(baseVal * detachBonusPct))
					if synergyActive then
						aerialBonus = math.round(aerialBonus * 1.15)
					end
					if monumentActive then
						aerialBonus = math.round(aerialBonus * 1.15)
					end
					if bossRushActive then
						aerialBonus = math.round(aerialBonus * 1.35)
					end
					if chainCashMult > 1.0 then
						aerialBonus = math.round(aerialBonus * chainCashMult)
					end
					if weatherCashMult > 1.0 then
						aerialBonus = math.round(aerialBonus * weatherCashMult)
					end
					PlayerDataService.addCash(player, aerialBonus)
					if chain >= 3 then
						Remotes.get("ActionFeed"):FireAllClients({
							text = string.format(
								"⚡ %s erreicht MAX AERIAL CHAIN 2.2× (+$%d)!",
								player.DisplayName,
								aerialBonus
							),
							color = Color3.fromRGB(255, 85, 235),
						})
						WorldBuilderService.updatePitHologram(
							"MAX AERIAL ×3!",
							player.DisplayName .. " — 2.2× COMBO!",
							Color3.fromRGB(255, 195, 55)
						)
					else
						Remotes.get("ActionFeed"):FireAllClients({
							text = string.format(
								"◆ %s landet AERIAL CHAIN ×%d (%.1f× | +$%d)!",
								player.DisplayName,
								chain,
								aerialMult,
								aerialBonus
							),
							color = Color3.fromRGB(95, 240, 255),
						})
					end
					ContractService.recordAerialDetach(player)
				end
				PlayerDataService.sync(player)
			end
			if isBreach then
				_breachCooldown[player] = now + 4.0
				Remotes.get("ActionFeed"):FireAllClients({
					text = "⚡ " .. player.DisplayName .. " zündet OVERCHARGE BREACH!",
					color = Color3.fromRGB(255, 140, 230),
				})
				local staggerTriggered = false
				if now >= _staggerCooldownUntil then
					local isCoopMatch = _lastBreachAt > 0
						and _lastBreachPlayer ~= nil
						and _lastBreachPlayer ~= player
						and (now - _lastBreachAt) <= 3.5
					local isSoloMatch = _lastBreachAt > 0
						and _lastBreachPlayer == player
						and (now - _lastBreachAt) <= 8.0
					if isCoopMatch or isSoloMatch then
						staggerTriggered = true
						local isCoop = isCoopMatch
						local triggerNames = if isCoop and _lastBreachName
							then (_lastBreachName .. " + " .. player.DisplayName)
							else player.DisplayName
						_staggerActiveUntil = now + 3.0
						_staggerCooldownUntil = now + 14.0
						_staggerExtendedOnce = false
						_lastBreachPlayer = nil
						_lastBreachName = nil
						_lastBreachAt = 0
						_setResonanceNodesActive(true)
						_syncRailgunCapacitorsForStagger(true)
						_setArenaFloodlightMode("Stagger")
						_setArenaStatusPylonPriority(
							"Stagger",
							"⚡ RESONANCE STAGGER",
							"1.5× SCHADEN · RAILGUN OVERCHARGE",
							Color3.fromRGB(90, 245, 255),
							3.0
						)
						_scheduleStaggerEnd(3.0)
						local activePayload: Remotes.TitanStaggerPayload = {
							active = true,
							duration = 3.0,
							triggeredBy = triggerNames,
							isCoop = isCoop,
							multiplier = 1.5,
						}
						Remotes.get("TitanStaggerState"):FireAllClients(activePayload)
						Remotes.get("ActionFeed"):FireAllClients({
							text = string.format(
								"⚡ RESONANCE STAGGER! %s zwingt den Titan 3.0s in die Knie — 1.5× SCHADEN!",
								triggerNames
							),
							color = Color3.fromRGB(85, 245, 255),
						})
						if type((WorldBuilderService :: any).updatePitHologram) == "function" then
							WorldBuilderService.updatePitHologram(
								"⚡ RESONANCE STAGGER 1.5×",
								triggerNames .. " — 3.0s VULNERABLE!",
								Color3.fromRGB(85, 245, 255)
							)
						end
						_pushTelemetryConsoleState()
					else
						_lastBreachPlayer = player
						_lastBreachName = player.DisplayName
						_lastBreachAt = now
						local linkPayload: Remotes.TitanStaggerPayload = {
							active = false,
							duration = 3.5,
							triggeredBy = player.DisplayName,
							isCoop = false,
							multiplier = 1.5,
							linkCount = 1,
							linkExpiresAt = now + 3.5,
						}
						Remotes.get("TitanStaggerState"):FireAllClients(linkPayload)
					end
				end
				if
					not staggerTriggered
					and type((WorldBuilderService :: any).updatePitHologram) == "function"
				then
					WorldBuilderService.updatePitHologram(
						"OVERCHARGE BREACH!",
						player.DisplayName .. " — +25% WEAKPOINT DMG!",
						Color3.fromRGB(255, 140, 230)
					)
				end
				if type((ContractService :: any).recordAerialDetach) == "function" then
					ContractService.recordAerialDetach(player)
				end
			end
			Remotes.get("CutFeedback"):FireClient(player, targetPart)
			-- CUT_V2: kritische Treffer zeichnet der Client selbst gross und golden
			if not (roll and roll.crit) then
				Remotes.get("DamageNumber"):FireClient(player, {
					position = targetPart.Position,
					amount = math.round(damage),
					isCrit = isCrit,
					isOverdrive = isOverdrive,
					isAerial = isAerial,
					aerialChain = aerialChain,
					isBreach = isBreach,
					isOverheatZone = isOverheatZone,
				})
			end
			Remotes.get("CutVfx"):FireAllClients({
				cutterPlayer = player,
				targetPart = targetPart,
				hitPos = targetPart.Position,
				hpRatio = hpRatio,
				detached = detached,
				beamColor = tierDef.beamColor,
				isCrit = isCrit,
				isAerial = isAerial,
				aerialChain = aerialChain,
				isBreach = isBreach,
			})
			local lastBeamAt = _lastBeamFxAt[player] or 0
			if (now - lastBeamAt) >= 0.08 then
				_lastBeamFxAt[player] = now
				local exoTierAttr = player:GetAttribute("ExoCutterTier")
				local exoTier = if type(exoTierAttr) == "number" then exoTierAttr else 1
				local exoColor = EXO_CUTTER_COLORS[exoTier] or tierDef.beamColor
				local beamPayload: Remotes.CutterBeamFxPayload = {
					cutterPlayer = player,
					targetPos = targetPart.Position,
					beamColor = exoColor,
					tier = exoTier,
					isCrit = isCrit,
					golden = TitanCannonService.isActive(player),
				}
				Remotes.get("CutterBeamFx"):FireAllClients(beamPayload)
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
		CutRules.clear(player)
		_overdriveLimiter.clear(player)
		_lastCutAt[player] = nil
		_lastBeamFxAt[player] = nil
		_overdriveCooldownUntil[player] = nil
		_overdriveUntil[player] = nil
		_airborneBoostUntil[player] = nil
		_aerialChainCount[player] = nil
		_aerialChainExpiresAt[player] = nil
		_breachCooldown[player] = nil
		_recentCutPlayers[player] = nil
		_weakpointCombo[player] = nil
		if _lastBreachPlayer == player then
			_lastBreachPlayer = nil
			_lastBreachName = nil
			_lastBreachAt = 0
		end
		if _lastTitanCutPlayer == player then
			_lastTitanCutPlayer = nil
			_lastTitanCutAt = 0
		end
		local uidStr = tostring(player.UserId)
		for pairKey in pairs(_squadLinkLastFxAt) do
			if string.find(pairKey, uidStr, 1, true) ~= nil then
				_squadLinkLastFxAt[pairKey] = nil
			end
		end
	end)
end

return SalvageService
