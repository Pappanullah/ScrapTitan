--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local BoostConfig = require(Shared:WaitForChild("config"):WaitForChild("BoostConfig"))
local PetConfig = require(Shared:WaitForChild("config"):WaitForChild("PetConfig"))
local GearConfig = require(Shared:WaitForChild("config"):WaitForChild("GearConfig"))
local QuestRotation = require(script.Parent:WaitForChild("QuestRotation"))
local Unlocks = require(Shared:WaitForChild("config"):WaitForChild("Unlocks"))
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local SeasonPassConfig = require(Shared:WaitForChild("config"):WaitForChild("SeasonPassConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))

export type CarriedItem = Remotes.CarriedItem
export type UpgradeId = Upgrades.UpgradeId

export type PlayerSession = {
	profile: DataService.ProfileData,
	cash: number,
	carriedItems: { CarriedItem },
	upgrades: { [UpgradeId]: number },
	dockIndex: number,
	socketCores: { [number]: CarriedItem? },
	shieldVoluntaryOff: boolean,
	shieldOutageUntil: number,
	snatchImmuneUntil: number,
	snatchCooldownUntil: number,
	arePaidRandomItemsRestricted: boolean,
	comboCount: number,
	comboExpiresAt: number,
}

local PlayerDataService = {}
local _sessions: { [Player]: PlayerSession } = {}
local _loadingSessions: { [Player]: boolean } = {}
local _getServerEventUntil: (() -> number)? = nil

function PlayerDataService.setServerEventProvider(fn: () -> number): ()
	_getServerEventUntil = fn
end

local function _hydrateSession(player: Player): PlayerSession
	local profile = DataService.loadForPlayer(player)

	local socketCores: { [number]: CarriedItem? } = {}
	for k, v in pairs(profile.socketCores) do
		local idx = tonumber(k)
		if idx and v then
			socketCores[idx] = v
		end
	end

	local upgrades: { [UpgradeId]: number } = {
		CutterPower = profile.upgrades.CutterPower or 1,
		CarryCapacity = profile.upgrades.CarryCapacity or 1,
		WalkSpeed = profile.upgrades.WalkSpeed or 1,
		DockShieldDuration = profile.upgrades.DockShieldDuration or 1,
		MagnetRadius = profile.upgrades.MagnetRadius or 1,
	}

	return {
		profile = profile,
		cash = profile.cash,
		carriedItems = {},
		upgrades = upgrades,
		dockIndex = 0,
		socketCores = socketCores,
		shieldVoluntaryOff = false,
		shieldOutageUntil = 0,
		snatchImmuneUntil = 0,
		snatchCooldownUntil = 0,
		arePaidRandomItemsRestricted = true, -- Sicherer Default bis PolicyService antwortet
		comboCount = 0,
		comboExpiresAt = 0,
	}
end

function PlayerDataService.init(): ()
	Players.PlayerAdded:Connect(function(player: Player)
		PlayerDataService.ensureSession(player)
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			PlayerDataService.ensureSession(player)
		end)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_sessions[player] = nil
		_loadingSessions[player] = nil
	end)
end

function PlayerDataService.ensureSession(player: Player): PlayerSession
	local existing = _sessions[player]
	if existing then
		return existing
	end
	if _loadingSessions[player] then
		while _loadingSessions[player] and player.Parent ~= nil do
			task.wait(0.05)
		end
		local loaded = _sessions[player]
		if loaded then
			return loaded
		end
	end
	_loadingSessions[player] = true
	local session = _hydrateSession(player)
	local today = os.time() // 86400
	if session.profile.lastVisitDay ~= today then
		session.profile.lastVisitDay = today
		session.profile.visitCount += 1
	end
	-- wer waehrend des Ladens gegangen ist, bekommt keine Sitzung mehr
	if not _sessions[player] and player.Parent == Players then
		_sessions[player] = session
	end
	_loadingSessions[player] = nil
	return _sessions[player] or session
end

function PlayerDataService.get(player: Player): PlayerSession?
	return _sessions[player]
end

function PlayerDataService.ownsPass(player: Player, passKey: Monetization.PassId): boolean
	local session = _sessions[player]
	if not session then
		return false
	end
	return session.profile.ownedPasses[passKey] == true
end

function PlayerDataService.ownsGadget(player: Player, gadgetId: string): boolean
	local session = _sessions[player]
	return session ~= nil and session.profile.ownedGadgets[gadgetId] == true
end

function PlayerDataService.grantGadget(player: Player, gadgetId: string): ()
	local session = PlayerDataService.ensureSession(player)
	session.profile.ownedGadgets[gadgetId] = true
end

function PlayerDataService.ownsDefense(player: Player, defenseId: string): boolean
	local session = _sessions[player]
	return session ~= nil and session.profile.ownedDefenses[defenseId] == true
end

function PlayerDataService.grantDefense(player: Player, defenseId: string): ()
	local session = PlayerDataService.ensureSession(player)
	session.profile.ownedDefenses[defenseId] = true
end

function PlayerDataService.addCombo(player: Player): ()
	local session = PlayerDataService.ensureSession(player)
	local now = os.clock()
	if now > session.comboExpiresAt then
		session.comboCount = 1
	else
		session.comboCount = math.min(10, session.comboCount + 1)
	end
	session.comboExpiresAt = now + 18
end

function PlayerDataService.getComboMultiplier(player: Player): (number, number)
	local session = _sessions[player]
	if not session or os.clock() > session.comboExpiresAt or session.comboCount <= 0 then
		return 0, 1.0
	end
	return session.comboCount, 1 + session.comboCount * 0.1
end

function PlayerDataService.getIndexBonusPercent(player: Player): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	local count = 0
	for _, discovered in pairs(session.profile.discoveredIndex) do
		if discovered then
			count += 1
		end
	end
	local pct = math.min(1, count / 16)
	if pct >= 1.0 then
		return 50
	elseif pct >= 0.5 then
		return 25
	elseif pct >= 0.25 then
		return 10
	end
	return 0
end

function PlayerDataService.hasSkill(player: Player, skillId: string): boolean
	local session = _sessions[player]
	if not session then
		return false
	end
	return session.profile.unlockedSkills[skillId] == true
end

function PlayerDataService.getRebirths(player: Player): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	return session.profile.rebirths or 0
end

function PlayerDataService.getSkillPoints(player: Player): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	return session.profile.skillPoints or 0
end

-- Zaehlt Verkaeufe und Titanen und meldet, was dadurch neu aufgeht.
function PlayerDataService.addProgress(player: Player, key: "salesCount" | "titanCount"): ()
	local session = _sessions[player]
	if not session then
		return
	end
	local before = Unlocks.compute(session.profile)
	session.profile[key] += 1
	local after = Unlocks.compute(session.profile)
	local fresh = {}
	for _, id in Unlocks.ORDER do
		if after[id] and not before[id] and id ~= "More" then
			table.insert(fresh, Unlocks.NAMES[id])
		end
	end
	if #fresh > 0 then
		PlayerDataService.sendToast(
			player,
			"Neu: " .. table.concat(fresh, ", ") .. "!",
			Color3.fromRGB(255, 215, 70)
		)
	end
end

function PlayerDataService.addSkillPoints(player: Player, amount: number): ()
	if amount <= 0 or amount ~= amount or amount == math.huge then
		return
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.skillPoints = (session.profile.skillPoints or 0) + math.floor(amount)
end

function PlayerDataService.getDailyStatus(player: Player): (number, boolean, number)
	local session = _sessions[player]
	if not session then
		return 0, false, 1
	end
	local today = math.floor(os.time() / 86400)
	local lastDay = session.profile.lastDailyClaimDay or 0
	local streak = session.profile.dailyStreak or 0
	local canClaim = lastDay < today
	local nextDay: number
	if canClaim then
		nextDay = if lastDay == today - 1 then ((streak % 7) + 1) else 1
	else
		nextDay = math.clamp(streak, 1, 7)
	end
	return streak, canClaim, nextDay
end

function PlayerDataService.addSeasonXp(player: Player, amount: number): ()
	if amount <= 0 or amount ~= amount or amount == math.huge then
		return
	end
	local session = PlayerDataService.ensureSession(player)
	local before = SeasonPassConfig.getTierFromXp(session.profile.seasonXp or 0)
	session.profile.seasonXp = (session.profile.seasonXp or 0) + math.floor(amount)
	local after, into, need = SeasonPassConfig.getTierFromXp(session.profile.seasonXp)
	-- Stufenaufstieg: der Client zeigt Banner und Konfetti (nur Anzeige, die Belohnung wird im Pass geholt)
	if after > before then
		local reward = SeasonPassConfig.REWARDS[after]
		Remotes.get("SeasonLevelUp"):FireClient(player, {
			tier = after,
			reward = if reward then reward.title else "",
			-- Fortschritt zur naechsten Stufe (0..1), nur Anzeige
			progress = math.clamp(into / math.max(1, need), 0, 1),
		})
	end
end

function PlayerDataService.getRelicBonus(player: Player, perkType: string): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	local equippedMap: { [string]: boolean } = {}
	for _, uid in ipairs(session.profile.equippedRelics or {}) do
		equippedMap[uid] = true
	end
	local total = 0
	for _, relic in ipairs(session.profile.ownedRelics or {}) do
		if equippedMap[relic.uid] and relic.perkType == perkType then
			total += relic.perkValue
		end
	end
	return total
end

-- Werkstatt-Ausruestung (Stufen liegen als Zahlen in questProgress)
function PlayerDataService.gearBonus(player: Player, stat: string): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	-- Werkstatt plus Begleiter
	return GearConfig.bonus(session.profile.questProgress, stat)
		+ PetConfig.bonus(session.profile.questProgress, stat)
end

function PlayerDataService.addMaterial(player: Player, materialId: string, amount: number): ()
	local session = _sessions[player]
	if session then
		local boost = workspace:GetAttribute("EventMaterial")
		local total = if type(boost) == "number" then math.floor(amount * boost) else amount
		GearConfig.addMaterial(session.profile.questProgress, materialId, total)
	end
end

-- Zaehler fuer Sammel-Buch und Erfolge
function PlayerDataService.count(player: Player, key: string): ()
	local session = _sessions[player]
	if session then
		local value = session.profile.questProgress[key]
		session.profile.questProgress[key] = (if type(value) == "number" then value else 0) + 1
	end
end

function PlayerDataService.boostMultiplier(player: Player, kind: "cash" | "cut"): number
	local session = _sessions[player]
	return if session
		then BoostConfig.multiplier(session.profile.questProgress, kind, os.time())
		else 1
end

function PlayerDataService.getCashMultiplier(player: Player): number
	local _, comboMult = PlayerDataService.getComboMultiplier(player)
	local indexMult = 1 + (PlayerDataService.getIndexBonusPercent(player) / 100)
	local rebirthMult = 1 + (PlayerDataService.getRebirths(player) * 0.35)
	local relicMult = 1 + PlayerDataService.getRelicBonus(player, "cashMult")
	local mult = AnalyticsService.getFriendMultiplier(player)
		* comboMult
		* indexMult
		* rebirthMult
		* relicMult
	local session = _sessions[player]
	if session then
		mult *= 1 + GearConfig.setBonus(session.profile.questProgress)
		mult *= BoostConfig.multiplier(session.profile.questProgress, "cash", os.time())
		mult *= 1 + PetConfig.bonus(session.profile.questProgress, "cash")
	end
	if PlayerDataService.ownsPass(player, "VIP") then
		mult *= Monetization.VIP_CASH_MULTIPLIER
	end
	return mult
end

-- Name des Dienstes, der gebucht hat ("...services.GoldScrewService" -> "GoldScrewService")
local function _callerName(source: string?): string
	return (source and string.match(source, "([%w_]+)$")) or "Unbekannt"
end

function PlayerDataService.addCash(player: Player, amount: number): ()
	if amount <= 0 or amount ~= amount or amount == math.huge then
		return
	end
	local session = PlayerDataService.ensureSession(player)
	local rounded = math.floor(amount)
	session.cash += rounded
	session.profile.cash = session.cash
	AnalyticsService.recordCash(
		player,
		Enum.AnalyticsEconomyFlowType.Source,
		rounded,
		session.cash,
		_callerName(debug.info(2, "s"))
	)
end

function PlayerDataService.spendCash(player: Player, amount: number): boolean
	if amount < 0 or amount ~= amount or amount == math.huge then
		return false
	end
	local session = PlayerDataService.ensureSession(player)
	local rounded = math.floor(amount)
	if session.cash < rounded then
		return false
	end
	session.cash -= rounded
	session.profile.cash = session.cash
	AnalyticsService.recordCash(
		player,
		Enum.AnalyticsEconomyFlowType.Sink,
		rounded,
		session.cash,
		_callerName(debug.info(2, "s"))
	)
	return true
end

function PlayerDataService.getUpgradeLevel(player: Player, id: UpgradeId): number
	local session = PlayerDataService.ensureSession(player)
	return session.upgrades[id] or 1
end

function PlayerDataService.setUpgradeLevel(player: Player, id: UpgradeId, level: number): ()
	local session = PlayerDataService.ensureSession(player)
	session.upgrades[id] = level
	session.profile.upgrades[id] = level
end

function PlayerDataService.persistSocketCore(
	player: Player,
	socketIndex: number,
	coreItem: CarriedItem?
): ()
	local session = PlayerDataService.ensureSession(player)
	session.socketCores[socketIndex] = coreItem
	session.profile.socketCores[tostring(socketIndex)] = coreItem
	if coreItem then
		session.profile.discoveredIndex[coreItem.id] = true
	end
end

function PlayerDataService.getCarriedWeight(player: Player): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	local total = 0
	for _, item in ipairs(session.carriedItems) do
		total += item.weight
	end
	return total
end

function PlayerDataService.getCarriedValue(player: Player): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	local total = 0
	for _, item in ipairs(session.carriedItems) do
		total += item.value
	end
	return total
end

function PlayerDataService.getMaxWeight(player: Player): number
	local level = PlayerDataService.getUpgradeLevel(player, "CarryCapacity")
	local base = Upgrades.getValue("CarryCapacity", level)
	if PlayerDataService.ownsPass(player, "DoubleCarrySpeed") then
		base *= Monetization.PASS_CARRY_MULTIPLIER
	end
	-- Overhaul 72: aktive Companion Drone (Attribut = Fusion-Tier) erhoeht Tragekapazitaet
	local droneTier = player:GetAttribute("CompanionDroneActive")
	if type(droneTier) == "number" and droneTier > 0 then
		base *= Overhaul72Config.computeDroneCarryMult(droneTier)
	end
	return base + PlayerDataService.gearBonus(player, "carry")
end

function PlayerDataService.isCarryingCore(player: Player): boolean
	local session = _sessions[player]
	if not session then
		return false
	end
	for _, item in ipairs(session.carriedItems) do
		if item.isCore then
			return true
		end
	end
	return false
end

function PlayerDataService.isDockShieldActive(player: Player): boolean
	local session = _sessions[player]
	if not session then
		return true
	end
	if os.clock() < session.shieldOutageUntil then
		return false
	end
	return not session.shieldVoluntaryOff
end

function PlayerDataService.isOverchargeActive(player: Player): boolean
	local session = _sessions[player]
	if not session then
		return false
	end
	if os.clock() < session.shieldOutageUntil then
		return false
	end
	return session.shieldVoluntaryOff
end

function PlayerDataService.getPassiveIncome(player: Player): number
	local session = _sessions[player]
	if not session then
		return 0
	end
	local total = 0
	for _, coreItem in pairs(session.socketCores) do
		if coreItem then
			total += coreItem.passiveCashPerSec
		end
	end
	if total > 0 and PlayerDataService.hasSkill(player, "Tyc_Passive") then
		total *= 1.15
	end
	if total > 0 then
		total *= (1 + PlayerDataService.getRelicBonus(player, "passiveMult"))
	end
	if total > 0 and PlayerDataService.isOverchargeActive(player) then
		local overMult = if PlayerDataService.hasSkill(player, "Tyc_Overcharge")
			then 2.5
			else TitanConfig.DOCK_OVERCHARGE_MULTIPLIER
		total *= overMult
	end
	if total > 0 and _getServerEventUntil and os.clock() < _getServerEventUntil() then
		total *= 2
	end
	return total
end

function PlayerDataService.sync(player: Player): ()
	local session = _sessions[player]
	if not session then
		return
	end
	-- der Client braucht das fuer den zweiten Sprung
	player:SetAttribute("SkillDoubleJump", session.profile.unlockedSkills.Phan_Cooldown == true)

	-- selene: allow(manual_table_clone)
	local upgradesPayload: { [string]: number } = {}
	for upgradeId, level in pairs(session.upgrades) do
		upgradesPayload[upgradeId] = level
	end

	local now = os.clock()
	local eventUntil = if _getServerEventUntil then _getServerEventUntil() else 0
	local comboCount, comboMult = PlayerDataService.getComboMultiplier(player)

	local questsPayload: { [string]: Remotes.QuestStatus } = {}
	local questOrder = table.clone(GadgetConfig.QUEST_ORDER)
	table.insert(questOrder, "WeeklyTitan")
	QuestRotation.refresh(session.profile)
	for questIdx = 1, #questOrder do
		local qId: GadgetConfig.QuestId = questOrder[questIdx]
		local qDef = GadgetConfig.QUESTS[qId]
		questsPayload[qId] = {
			progress = session.profile.questProgress[qId] or 0,
			target = qDef.target,
			claimed = session.profile.questClaimed[qId] == true,
		}
	end

	local payload: Remotes.PlayerStatePayload = {
		cash = session.cash,
		carriedItems = table.clone(session.carriedItems),
		currentWeight = PlayerDataService.getCarriedWeight(player),
		maxWeight = PlayerDataService.getMaxWeight(player),
		upgrades = upgradesPayload,
		dockIndex = session.dockIndex,
		socketCores = table.clone(session.socketCores),
		passiveIncomePerSec = PlayerDataService.getPassiveIncome(player),
		shieldActive = PlayerDataService.isDockShieldActive(player),
		overchargeActive = PlayerDataService.isOverchargeActive(player),
		shieldOutageRemaining = math.max(0, math.ceil(session.shieldOutageUntil - now)),
		snatchCooldownRemaining = math.max(0, math.ceil(session.snatchCooldownUntil - now)),
		friendBonusPercent = AnalyticsService.getFriendBonusPercent(player),
		arePaidRandomItemsRestricted = session.arePaidRandomItemsRestricted,
		pityEpic = session.profile.pity.epic,
		pityMythic = session.profile.pity.mythic,
		serverEventRemaining = math.max(0, math.ceil(eventUntil - now)),
		ownedGadgets = table.clone(session.profile.ownedGadgets),
		ownedDefenses = table.clone(session.profile.ownedDefenses),
		comboCount = comboCount,
		comboMultiplier = comboMult,
		quests = questsPayload,
		discoveredIndex = table.clone(session.profile.discoveredIndex),
		indexBonusPercent = PlayerDataService.getIndexBonusPercent(player),
		rebirths = session.profile.rebirths or 0,
		skillPoints = session.profile.skillPoints or 0,
		unlockedSkills = table.clone(session.profile.unlockedSkills),
		onboardingStep = session.profile.onboardingStep or 0,
		unlocks = Unlocks.compute(session.profile),
		salesCount = session.profile.salesCount,
		tutorialRewardClaimed = session.profile.tutorialRewardClaimed == true,
		dailyStreak = 0,
		dailyCanClaim = false,
		dailyNextDay = 1,
		seasonXp = session.profile.seasonXp or 0,
		seasonTier = (SeasonPassConfig.getTierFromXp(session.profile.seasonXp or 0)),
		claimedPassTiers = table.clone(session.profile.claimedPassTiers or {}),
		ownedRelics = table.clone(session.profile.ownedRelics or {}),
		equippedRelics = table.clone(session.profile.equippedRelics or {}),
		unlockedAchievements = table.clone(session.profile.unlockedAchievements or {}),
		equippedTitle = session.profile.equippedTitle or "",
		ownedDockSkins = table.clone(
			session.profile.ownedDockSkins or { IndustrialDefault = true }
		),
		equippedDockSkin = session.profile.equippedDockSkin or "IndustrialDefault",
	}
	local dailyStreak, dailyCanClaim, dailyNextDay = PlayerDataService.getDailyStatus(player)
	payload.dailyStreak = dailyStreak
	payload.dailyCanClaim = dailyCanClaim
	payload.dailyNextDay = dailyNextDay

	Remotes.get("StateSync"):FireClient(player, payload)
end

function PlayerDataService.sendToast(player: Player, text: string, color: Color3?): ()
	local payload: Remotes.ToastPayload = {
		text = text,
		color = color,
	}
	Remotes.get("Toast"):FireClient(player, payload)
end

return PlayerDataService
