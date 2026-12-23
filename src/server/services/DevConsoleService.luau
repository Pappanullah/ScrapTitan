--!strict
-- Entwickler-Konsole (nur Besitzer): ein einziger Server-Eingang mit Aktionsliste.
-- Jede Aktion: Besitzer-Pruefung, eigener Rate-Limiter, Typ- und Wertegrenzen, Rueckmeldung, Zurücknehmen.
-- Gilt nur fuer das EIGENE Profil des Besitzers. Nichts hier greift andere Spieler an.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GoldScrews = require(Shared:WaitForChild("config"):WaitForChild("GoldScrews"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local TitanBossAttackService = require(script.Parent:WaitForChild("TitanBossAttackService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local WorldEventConfig = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("WorldEventConfig")
)
local WorldEventService = require(script.Parent:WaitForChild("WorldEventService"))
local ZoneTravelService = require(script.Parent:WaitForChild("ZoneTravelService"))
local EnemyService = require(script.Parent:WaitForChild("EnemyService"))
local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local BossService = require(script.Parent:WaitForChild("BossService"))
local EnemyConfig = require(Shared:WaitForChild("config"):WaitForChild("EnemyConfig"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local DevConsoleService = {}

-- Eigene UserIds fuer den Live-Server hier eintragen (nur Besitzer, sonst leer lassen):
local CREATOR_USER_IDS: { [number]: boolean } = {}

local MAX_UNDO = 20
local MAX_LOG = 200
local ARM_MIN_WAIT = 3 -- Sekunden zwischen den zwei Bestaetigungen fuer LIVE
local ARM_MAX_WAIT = 30
local ARM_VALID_FOR = 120

type Params = { [string]: any }
type ActionDef = {
	mutating: boolean,
	undoable: boolean,
	run: (player: Player, params: Params) -> (boolean, string),
}
type Snapshot = { profile: { [string]: any }, cash: number }

local _actions: { [string]: ActionDef } = {}
local _limiters: { [string]: { consume: (Player, number?) -> boolean, clear: (Player) -> () } } = {}
local _undo: { [Player]: { Snapshot } } = {}
local _saved: { [Player]: Snapshot } = {}
local _armStart: { [Player]: number } = {}
local _armedUntil: { [Player]: number } = {}
local _log: { { time: string, player: string, action: string, ok: boolean, text: string } } = {}

-- Nur fuer den eingebauten Selbsttest (Studio): Besitzer, Modus und Uhr kuenstlich verstellen
local _clock: () -> number = os.clock
local _forceNonOwner = false
local _quiet = false -- Selbsttest: keine Antworten an den Client
local _forceMode: string? = nil

local function _isOwner(player: Player): boolean
	if _forceNonOwner then
		return false
	end
	if RunService:IsStudio() then
		return true
	end
	if
		game.CreatorType == Enum.CreatorType.User
		and game.CreatorId > 0
		and player.UserId == game.CreatorId
	then
		return true
	end
	return CREATOR_USER_IDS[player.UserId] == true
end

function DevConsoleService.isOwner(player: Player): boolean
	return _isOwner(player)
end

local function _mode(): string
	if _forceMode then
		return _forceMode
	end
	return if RunService:IsStudio() then "TEST" else "LIVE"
end

local function _deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value :: { [any]: any } do
		copy[k] = _deepCopy(v)
	end
	return copy
end

local function _capture(player: Player): Snapshot
	local session = PlayerDataService.ensureSession(player)
	return { profile = _deepCopy(session.profile), cash = session.cash }
end

local function _restore(player: Player, snap: Snapshot): ()
	local session = PlayerDataService.ensureSession(player)
	local profile = session.profile :: any
	for key in profile do
		profile[key] = nil
	end
	for key, value in _deepCopy(snap.profile) do
		profile[key] = value
	end
	session.cash = snap.cash
	profile.cash = snap.cash
	for id, level in session.profile.upgrades do
		(session.upgrades :: any)[id] = level
	end
	local mask = if session.profile.settings then session.profile.settings["_screws"] else nil
	player:SetAttribute("Screws", if type(mask) == "number" then mask else 0)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
end

local function _fire(player: Player, payload: { [string]: any }): ()
	Remotes.get("DevConsoleState"):FireClient(player, payload)
end

local function _addLog(player: Player, action: string, ok: boolean, text: string): ()
	table.insert(_log, {
		time = os.date("%H:%M:%S"),
		player = player.Name,
		action = action,
		ok = ok,
		text = text,
	})
	if #_log > MAX_LOG then
		table.remove(_log, 1)
	end
end

local function _num(params: Params, key: string, minV: number, maxV: number): number?
	local v = params[key]
	if SecurityAudit.isValidFiniteNumber(v, minV, maxV) then
		return v :: number
	end
	return nil
end

local function _screwMask(session: PlayerDataService.PlayerSession): number
	local mask = session.profile.settings["_screws"]
	return if type(mask) == "number" then mask else 0
end

local function _setScrews(player: Player, mask: number): ()
	local session = PlayerDataService.ensureSession(player)
	session.profile.settings["_screws"] = mask
	player:SetAttribute("Screws", mask)
end

local function _def(
	name: string,
	mutating: boolean,
	undoable: boolean,
	run: (Player, Params) -> (boolean, string)
): ()
	_actions[name] = { mutating = mutating, undoable = undoable, run = run }
end

-- ============ PROFIL ============
_def("season_xp", true, true, function(player, params)
	local amount = _num(params, "amount", 1, 100000)
	if not amount then
		return false, "Zahl fehlt oder ist zu gross"
	end
	PlayerDataService.addSeasonXp(player, math.floor(amount))
	return true, string.format("Saison-XP +%d", math.floor(amount))
end)

-- Test: Saison-XP auf einen Wert setzen (0 = Neuling), z. B. um die ersten Stufen in der Zeremonie zu pruefen
_def("season_set", true, true, function(player, params)
	local amount = _num(params, "amount", 0, 1000000)
	if not amount then
		return false, "Zahl fehlt oder ist zu gross"
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.seasonXp = math.floor(amount)
	PlayerDataService.sync(player)
	return true, string.format("Saison-XP gesetzt: %d", math.floor(amount))
end)

_def("cash_add", true, true, function(player, params)
	local amount = _num(params, "amount", -1e12, 1e12)
	if not amount then
		return false, "Zahl fehlt oder ist zu gross"
	end
	amount = math.floor(amount)
	local session = PlayerDataService.ensureSession(player)
	if amount >= 0 then
		PlayerDataService.addCash(player, amount)
	else
		PlayerDataService.spendCash(player, math.min(-amount, session.cash))
	end
	PlayerDataService.sync(player)
	return true,
		string.format("Geld %s%d, jetzt $%d", if amount >= 0 then "+" else "", amount, session.cash)
end)

_def("cash_set", true, true, function(player, params)
	local amount = _num(params, "amount", 0, 1e12)
	if not amount then
		return false, "Zahl fehlt oder ist zu gross"
	end
	local session = PlayerDataService.ensureSession(player)
	session.cash = math.floor(amount)
	session.profile.cash = session.cash
	PlayerDataService.sync(player)
	return true, string.format("Geld steht auf $%d", session.cash)
end)

_def("points_add", true, true, function(player, params)
	local amount = _num(params, "amount", -50, 50)
	if not amount then
		return false, "Zahl von -50 bis 50"
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.skillPoints = math.max(0, session.profile.skillPoints + math.floor(amount))
	PlayerDataService.sync(player)
	return true, string.format("Talentpunkte: %d", session.profile.skillPoints)
end)

_def("rebirth_set", true, true, function(player, params)
	local n = _num(params, "n", 0, SkillTreeConfig.MAX_REBIRTH)
	if not n then
		return false, "Zahl von 0 bis 10"
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.rebirths = math.floor(n)
	PlayerDataService.sync(player)
	return true, string.format("Neustarts: %d", session.profile.rebirths)
end)

_def("skills_all", true, true, function(player)
	local session = PlayerDataService.ensureSession(player)
	for _, node in ipairs(SkillTreeConfig.NODES) do
		session.profile.unlockedSkills[node.id] = true
	end
	PlayerDataService.sync(player)
	return true, "Alle Talente freigeschaltet"
end)

_def("skills_none", true, true, function(player)
	local session = PlayerDataService.ensureSession(player)
	table.clear(session.profile.unlockedSkills)
	PlayerDataService.sync(player)
	return true, "Alle Talente gesperrt"
end)

_def("skill_toggle", true, true, function(player, params)
	local id = params.id
	if not SecurityAudit.isValidString(id, 40) then
		return false, "Talent fehlt"
	end
	local found = false
	for _, node in ipairs(SkillTreeConfig.NODES) do
		if node.id == id then
			found = true
		end
	end
	if not found then
		return false, "Unbekanntes Talent"
	end
	local session = PlayerDataService.ensureSession(player)
	local nowOn = not (session.profile.unlockedSkills[id :: string] == true)
	session.profile.unlockedSkills[id :: string] = if nowOn then true else nil
	PlayerDataService.sync(player)
	return true, string.format("%s: %s", id :: string, if nowOn then "an" else "aus")
end)

_def("upgrade_set", true, true, function(player, params)
	local id = params.id
	if not SecurityAudit.isValidString(id, 40) or not Upgrades.isValidUpgradeId(id :: string) then
		return false, "Unbekannter Ausbau"
	end
	local def = (Upgrades.DEFINITIONS :: any)[id :: string]
	local level = _num(params, "level", 1, #def.values)
	if not level then
		return false, string.format("Stufe von 1 bis %d", #def.values)
	end
	PlayerDataService.setUpgradeLevel(player, id :: any, math.floor(level))
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	return true, string.format("%s auf Stufe %d", id :: string, math.floor(level))
end)

_def("onboarding_set", true, true, function(player, params)
	local step = _num(params, "step", 0, 20)
	if not step then
		return false, "Schritt von 0 bis 20"
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.onboardingStep = math.floor(step)
	PlayerDataService.sync(player)
	return true, string.format("Tutorial-Schritt %d", session.profile.onboardingStep)
end)

_def("daily_reset", true, true, function(player)
	local session = PlayerDataService.ensureSession(player)
	session.profile.dailyStreak = 0
	session.profile.lastDailyClaimDay = 0
	PlayerDataService.sync(player)
	return true, "Tagesgeschenk wieder abholbar, Serie 0"
end)

_def("streak_set", true, true, function(player, params)
	local n = _num(params, "n", 0, 365)
	if not n then
		return false, "Zahl von 0 bis 365"
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.dailyStreak = math.floor(n)
	PlayerDataService.sync(player)
	return true, string.format("Tagesserie %d", session.profile.dailyStreak)
end)

_def("spins_set", true, true, function(player, params)
	local n = _num(params, "n", 0, 99)
	if not n then
		return false, "Zahl von 0 bis 99"
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.freeSpins = math.floor(n)
	PlayerDataService.sync(player)
	return true, string.format("Freie Drehungen %d", session.profile.freeSpins)
end)

_def("screws_set", true, true, function(player, params)
	local mask = _num(params, "mask", 0, bit32.lshift(1, #GoldScrews.POSITIONS) - 1)
	if not mask then
		return false, "Maske ausserhalb des Bereichs"
	end
	_setScrews(player, math.floor(mask))
	PlayerDataService.sync(player)
	return true,
		string.format(
			"Schrauben: %d von %d",
			GoldScrews.countMask(math.floor(mask)),
			#GoldScrews.POSITIONS
		)
end)

_def("screw_toggle", true, true, function(player, params)
	local index = _num(params, "index", 1, #GoldScrews.POSITIONS)
	if not index then
		return false, "Nummer von 1 bis 10"
	end
	local session = PlayerDataService.ensureSession(player)
	local bit = bit32.lshift(1, math.floor(index) - 1)
	local mask = _screwMask(session)
	mask = if bit32.btest(mask, bit)
		then bit32.band(mask, bit32.bnot(bit))
		else bit32.bor(mask, bit)
	_setScrews(player, mask)
	PlayerDataService.sync(player)
	return true,
		string.format(
			"Schraube %d umgeschaltet (%d von %d)",
			math.floor(index),
			GoldScrews.countMask(mask),
			#GoldScrews.POSITIONS
		)
end)

_def("fresh_profile", true, true, function(player)
	local session = PlayerDataService.ensureSession(player)
	local profile = session.profile
	session.cash = 0
	profile.cash = 0
	for _, id in ipairs(Upgrades.UPGRADE_ORDER) do
		PlayerDataService.setUpgradeLevel(player, id :: any, 1)
	end
	profile.rebirths = 0
	profile.skillPoints = 0
	table.clear(profile.unlockedSkills)
	profile.dailyStreak = 0
	profile.lastDailyClaimDay = 0
	profile.freeSpins = 0
	profile.onboardingStep = 0
	profile.tutorialRewardClaimed = false
	table.clear(profile.questProgress)
	table.clear(profile.questClaimed)
	_setScrews(player, 0)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	return true, "Frisches Profil (Neuling), Aufgaben und Schrauben leer"
end)

_def("snapshot_save", false, false, function(player)
	_saved[player] = _capture(player)
	return true, "Stand gesichert (nur im Speicher)"
end)

_def("snapshot_restore", true, true, function(player)
	local snap = _saved[player]
	if not snap then
		return false, "Es gibt noch keinen gesicherten Stand"
	end
	_restore(player, snap)
	return true, "Gesicherter Stand zurueckgeholt"
end)

-- ============ WELT ============
local TITAN_CLASSES: { [string]: string } = {
	mk1 = "MK1_RostKrake",
	mk2 = "MK2_UhrwerkEngel",
	mk3 = "MK3_AbyssalColossus",
	mk4 = "MK4_AbyssalJuggernaut",
	mk5 = "MK5_SolarBehemoth",
}
local EVENTS: { [string]: string } = {
	blackout = "BlackoutFog",
	meteor = "OrbitalRain",
	acid = "GoldenAcid",
	overload = "ReactorOverload",
}
for _, id in WorldEventConfig.ORDER do
	EVENTS[id] = id
end
local TELEPORTS: { [string]: Vector3 } = {
	dock = Vector3.new(0, 6, 100),
	pit = Vector3.new(0, 10, 40),
	catapult = Vector3.new(-30, 38, -150),
	forge = Vector3.new(-18, 36, -178),
	smithy = Vector3.new(-43, 6, 67),
}
local TELEGRAPHS: { [string]: boolean } = {
	MoltenSlagSlam = true,
	OrbitalArcBarrage = true,
	AbyssalCorePulse = true,
}

local function _humanoid(player: Player): Humanoid?
	local character = player.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

_def("titan_spawn", true, false, function(_player, params)
	local key = params.cls
	local classId = if type(key) == "string" then TITAN_CLASSES[key] else nil
	if not classId then
		return false, "Titan mk1 bis mk5"
	end
	TitanSpawnerService.spawnTitan(classId :: any)
	return true, string.format("Titan %s gespawnt", classId)
end)

_def("core_expose", true, false, function()
	if TitanSpawnerService.exposeCoreForTest() then
		return true, "Kern freigelegt"
	end
	return false, "Kein aktiver Titan"
end)

-- Beutel: Kern plus Fuellmaterial bis zum Hoechstgewicht, damit "Tasche voll" mit Kern ausloesbar ist
_def("bag_core_full", true, false, function(player)
	local session = PlayerDataService.ensureSession(player)
	local free = PlayerDataService.getMaxWeight(player) - PlayerDataService.getCarriedWeight(player)
	local coreWeight = math.min(16, math.max(1, free))
	table.insert(session.carriedItems, {
		id = HttpService:GenerateGUID(false),
		name = "[STANDARD] Dev-Kern",
		value = 240,
		weight = coreWeight,
		isCore = true,
		passiveCashPerSec = 8,
		mutationId = "Normal",
		mutationColor = Color3.fromRGB(215, 155, 65),
	})
	local rest = PlayerDataService.getMaxWeight(player) - PlayerDataService.getCarriedWeight(player)
	if rest > 0 then
		table.insert(session.carriedItems, {
			id = HttpService:GenerateGUID(false),
			name = "Dev-Schrott",
			value = 10,
			weight = rest,
			isCore = false,
			passiveCashPerSec = 0,
		})
	end
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	return true, "Beutel voll mit Kern"
end)

_def("bag_clear", true, false, function(player)
	local session = PlayerDataService.ensureSession(player)
	table.clear(session.carriedItems)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	return true, "Beutel leer"
end)

_def("event_start", true, false, function(_player, params)
	local key = params.id
	local eventId = if type(key) == "string" then EVENTS[key] else nil
	if not eventId then
		return false, "Unbekanntes Ereignis"
	end
	WorldEventService.startEvent(eventId :: any)
	return true, string.format("Ereignis %s gestartet", eventId)
end)

_def("boss_telegraph", true, false, function(_player, params)
	local kind = params.kind
	if type(kind) ~= "string" or not TELEGRAPHS[kind] then
		return false, "Unbekannter Angriff"
	end
	TitanBossAttackService.triggerAttackForTest(kind :: any)
	return true, string.format("Angriffs-Zeichen %s ausgeloest (ohne Schaden)", kind)
end)

_def("teleport", true, false, function(player, params)
	local key = params.to
	local character = player.Character
	if not character or type(key) ~= "string" then
		return false, "Keine Figur oder kein Ort"
	end
	local position = TELEPORTS[key]
	if not position then
		local index = string.match(key, "^screw(%d+)$")
		local spot = if index then GoldScrews.POSITIONS[tonumber(index) :: number] else nil
		if spot then
			position = spot + Vector3.new(0, 3, 0)
		end
	end
	if not position then
		local zone = if key == "wueste"
			then "GearDesert"
			elseif key == "suempfe" then "AcidSwamp"
			elseif key == "eis" then "IceFactory"
			elseif key == "lava" then "LavaForge"
			elseif key == "himmel" then "SkyArchipelago"
			elseif key == "tiefsee" then "AbyssWreck"
			elseif key == "neon" then "NeonRuins"
			elseif key == "reaktor" then "ReactorCore"
			else nil
		local layout = if zone then ZoneTravelService.getLayout(zone) else nil
		if layout then
			position = layout.areaArrival
		end
	end
	if not position then
		return false, "Unbekannter Ort"
	end
	character:PivotTo(CFrame.new(position))
	return true, "Teleport nach " .. key
end)

_def("titans_set", true, true, function(player, params)
	local n = _num(params, "n", 0, 1000)
	if not n then
		return false, "Zahl von 0 bis 1000"
	end
	local session = PlayerDataService.ensureSession(player)
	session.profile.titanCount = math.floor(n)
	PlayerDataService.sync(player)
	return true, string.format("Besiegte Titanen: %d", session.profile.titanCount)
end)

_def("enemy_spawn", true, false, function(player, params)
	local id = params.id
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		type(id) ~= "string"
		or not EnemyConfig.BY_ID[id]
		or not root
		or not root:IsA("BasePart")
	then
		return false, "Unbekannte Art oder keine Figur"
	end
	local ahead = root.CFrame.LookVector * 14
	EnemyService.spawnTest(
		id,
		Vector3.new(root.Position.X + ahead.X, 0.75, root.Position.Z + ahead.Z)
	)
	return true, "Gegner erschienen: " .. id
end)

_def("enemy_clear", true, false, function()
	return true, string.format("%d Test-Gegner entfernt", EnemyService.clearTest())
end)

_def("boss_go", true, false, function(player, params)
	local id = params.id
	local at = if type(id) == "string" then BossService.arrival(id) else nil
	local character = player.Character
	if not at or not character then
		return false, "Unbekannter Boss oder keine Figur"
	end
	character:PivotTo(CFrame.new(at))
	return true, "Arena: " .. tostring(id)
end)

_def("boss_hit", true, false, function(player, params)
	local fraction = params.fraction
	if type(fraction) ~= "number" or fraction ~= fraction or fraction <= 0 or fraction > 2 then
		return false, "Anteil ungueltig"
	end
	return BossService.devHit(player, fraction)
end)

_def("mats_add", true, false, function(player)
	for _, material in { "gear", "sand", "moor", "boss" } do
		PlayerDataService.addMaterial(player, material, 100)
	end
	PlayerDataService.sync(player)
	return true, "Je 100 Material dazu"
end)

_def("income_report", false, false, function(player)
	return true, AnalyticsService.incomeReport(player)
end)

_def("income_reset", true, false, function(player)
	AnalyticsService.resetIncome(player)
	return true, "Einnahmen-Zaehler auf null"
end)

_def("god", true, false, function(player, params)
	local character = player.Character
	if not character then
		return false, "Keine Figur"
	end
	local existing = character:FindFirstChild("DevGodShield")
	if params.on == false then
		if existing then
			existing:Destroy()
		end
		return true, "Unverwundbar aus"
	end
	if not existing then
		local shield = Instance.new("ForceField")
		shield.Name = "DevGodShield"
		shield.Visible = false
		shield.Parent = character
	end
	return true, "Unverwundbar an (bis zum Tod oder Aus)"
end)

_def("heal", true, false, function(player)
	local humanoid = _humanoid(player)
	if not humanoid then
		return false, "Keine Figur"
	end
	humanoid.Health = humanoid.MaxHealth
	return true, "Leben voll"
end)

_def("speed", true, false, function(player, params)
	local value = _num(params, "value", 8, 100)
	local humanoid = _humanoid(player)
	if not value or not humanoid then
		return false, "Tempo von 8 bis 100"
	end
	humanoid.WalkSpeed = value
	return true, string.format("Lauftempo %d", math.floor(value))
end)

_def("speed_reset", true, false, function(player)
	CarryService.recalculateWalkSpeed(player)
	return true, "Lauftempo normal"
end)

-- ============ PRUEFEN (nur Studio, nur Test-Speicher) ============
local _smokeRunner: ((Player) -> boolean)? = nil
local _smokeRunning = false

-- AdminTestService traegt hier seinen Rauchtest ein (so entsteht kein require-Kreis)
function DevConsoleService.setSmokeRunner(runner: (Player) -> boolean): ()
	_smokeRunner = runner
end

local function _countLog(): (number, number)
	local passes, fails = 0, 0
	for _, entry in ipairs(LogService:GetLogHistory()) do
		if string.find(entry.message, "SMOKE_PASS", 1, true) then
			passes += 1
		elseif string.find(entry.message, "SMOKE_FAIL", 1, true) then
			fails += 1
		end
	end
	return passes, fails
end

_def("smoke_run", true, false, function(player)
	if not RunService:IsStudio() or _mode() ~= "TEST" then
		return false, "Rauchtest nur im Studio (Test-Speicher)"
	end
	if _smokeRunning or not _smokeRunner then
		return false, "Rauchtest laeuft schon oder ist nicht eingetragen"
	end
	_smokeRunning = true
	local beforePass, beforeFail = _countLog()
	local ok, result = pcall(_smokeRunner, player)
	_smokeRunning = false
	task.wait(1)
	local afterPass, afterFail = _countLog()
	local passes, fails = afterPass - beforePass, afterFail - beforeFail
	local good = ok and result == true and fails == 0
	return good,
		string.format(
			"Rauchtest: %d PASS, %d FAIL%s",
			passes,
			fails,
			if ok then "" else " (Fehler: " .. tostring(result) .. ")"
		)
end)

_def("self_test", false, false, function(player)
	local ok, note = DevConsoleService.selfTest(player)
	return ok,
		if ok then "Sicherheits-Selbsttest bestanden: " .. note else "Selbsttest FEHLER: " .. note
end)

_def("server_errors", false, false, function()
	local counts: { [string]: number } = {}
	local total = 0
	for _, entry in ipairs(LogService:GetLogHistory()) do
		if entry.messageType == Enum.MessageType.MessageError then
			total += 1
			local key = string.sub(entry.message, 1, 60)
			counts[key] = (counts[key] or 0) + 1
		end
	end
	if total == 0 then
		return true, "Server: 0 Fehlermeldungen"
	end
	local worstKey, worstCount = "", 0
	for key, count in counts do
		if count > worstCount then
			worstKey, worstCount = key, count
		end
	end
	return false,
		string.format("Server: %d Fehlermeldungen, haeufigste %dx: %s", total, worstCount, worstKey)
end)

-- ============ EINGANG ============
local function _limiterFor(name: string)
	local existing = _limiters[name]
	if existing then
		return existing
	end
	local created = SecurityAudit.createLimiter("DevConsole:" .. name, 12, 4)
	_limiters[name] = created
	return created
end

local function _validParams(raw: unknown): Params?
	if raw == nil then
		return {}
	end
	if type(raw) ~= "table" then
		return nil
	end
	local count = 0
	local clean: Params = {}
	for key, value in raw :: { [any]: any } do
		count += 1
		if count > 12 or type(key) ~= "string" or #key > 24 then
			return nil
		end
		local kind = type(value)
		if kind == "string" then
			if #value > 64 then
				return nil
			end
		elseif kind == "number" then
			if value ~= value or value == math.huge or value == -math.huge then
				return nil
			end
		elseif kind ~= "boolean" then
			return nil
		end
		clean[key] = value
	end
	return clean
end

local function _sendInit(player: Player): ()
	local undo = _undo[player]
	_fire(player, {
		kind = "init",
		mode = _mode(),
		armed = (_armedUntil[player] or 0) > _clock(),
		undoDepth = if undo then #undo else 0,
		hasSnapshot = _saved[player] ~= nil,
	})
end

function DevConsoleService.requestOpen(player: Player): ()
	if _isOwner(player) then
		_sendInit(player)
		_fire(player, { kind = "open" })
	end
end

local function _handle(player: Player, actionRaw: unknown, paramsRaw: unknown): ()
	if actionRaw == "hello" then
		if _isOwner(player) then
			_sendInit(player)
		end
		return
	end
	if not _isOwner(player) then
		SecurityAudit.logViolation(player, "DevConsoleAction", "NotOwner")
		return
	end
	if not SecurityAudit.isValidString(actionRaw, 32) then
		SecurityAudit.logViolation(player, "DevConsoleAction", "InvalidActionName")
		return
	end
	local name = actionRaw :: string
	local params = _validParams(paramsRaw)
	if not params then
		SecurityAudit.logViolation(player, "DevConsoleAction", "InvalidParams")
		return
	end
	if not _limiterFor(name).consume(player) then
		return
	end

	-- reine Lesung fuer den Messen-Reiter: kein Log, keine Aenderung, auch in LIVE erlaubt
	if name == "cash_probe" then
		_fire(player, { kind = "probe", cash = PlayerDataService.ensureSession(player).cash })
		return
	end

	local function reply(ok: boolean, text: string): ()
		if _quiet then
			return
		end
		_addLog(player, name, ok, text)
		local undo = _undo[player]
		_fire(player, {
			kind = "result",
			action = name,
			ok = ok,
			text = text,
			time = os.date("%H:%M:%S"),
			undoDepth = if undo then #undo else 0,
			hasSnapshot = _saved[player] ~= nil,
			armed = (_armedUntil[player] or 0) > _clock(),
		})
	end

	-- LIVE: zwei Bestaetigungen im Abstand von mindestens 3 Sekunden
	if name == "live_arm" then
		if _mode() ~= "LIVE" then
			reply(true, "Im Studio ist Test-Speicher: keine Bestaetigung noetig")
			return
		end
		local now = _clock()
		local started = _armStart[player]
		if params.confirm ~= true or not started then
			_armStart[player] = now
			reply(true, "Erste Bestaetigung. In 3 Sekunden nochmal tippen.")
		elseif now - started < ARM_MIN_WAIT then
			reply(false, "Zu frueh. Warte 3 Sekunden.")
		elseif now - started > ARM_MAX_WAIT then
			_armStart[player] = nil
			reply(false, "Zu spaet. Fang von vorn an.")
		else
			_armStart[player] = nil
			_armedUntil[player] = now + ARM_VALID_FOR
			reply(true, "LIVE freigegeben fuer 2 Minuten")
		end
		return
	end
	if name == "live_disarm" then
		_armedUntil[player] = nil
		_armStart[player] = nil
		reply(true, "LIVE wieder gesperrt")
		return
	end

	if name == "undo" then
		local stack = _undo[player]
		if not stack or #stack == 0 then
			reply(false, "Nichts zum Zuruecknehmen")
			return
		end
		if _mode() == "LIVE" and (_armedUntil[player] or 0) <= _clock() then
			reply(false, "LIVE ist gesperrt")
			return
		end
		local snap = table.remove(stack) :: Snapshot
		_restore(player, snap)
		reply(true, "Letzte Aenderung zurueckgenommen")
		return
	end

	local def = _actions[name]
	if not def then
		SecurityAudit.logViolation(player, "DevConsoleAction", "UnknownAction")
		reply(false, "Unbekannte Aktion")
		return
	end
	if def.mutating and _mode() == "LIVE" and (_armedUntil[player] or 0) <= _clock() then
		reply(false, "LIVE ist gesperrt. Erst in den Einstellungen freigeben.")
		return
	end
	if def.undoable then
		local stack = _undo[player]
		if not stack then
			stack = {}
			_undo[player] = stack
		end
		table.insert(stack, _capture(player))
		if #stack > MAX_UNDO then
			table.remove(stack, 1)
		end
	end
	local ok, text = def.run(player, params)
	if not ok and def.undoable then
		-- nichts geaendert: den Schnappschuss gleich wieder wegwerfen
		local stack = _undo[player]
		if stack then
			table.remove(stack)
		end
	end
	reply(ok, text)
end

-- Selbsttest (nur Studio): beweist Besitzer-Pruefung, Wertegrenzen, LIVE-Sperre, Rate-Limiter, Zuruecknehmen
function DevConsoleService.selfTest(player: Player): (boolean, string)
	if not RunService:IsStudio() then
		return false, "nur im Studio"
	end
	local snap = _capture(player)
	local session = PlayerDataService.ensureSession(player)
	local function reset(): ()
		_forceNonOwner = false
		_forceMode = nil
		_clock = os.clock
		_undo[player] = nil
		_armStart[player] = nil
		_armedUntil[player] = nil
		_restore(player, snap)
	end
	_quiet = true
	local ok, err = pcall(function()
		local base = session.cash
		-- 1. Nicht-Besitzer: nichts geschieht
		_forceNonOwner = true
		_handle(player, "cash_add", { amount = 777 })
		_handle(player, "fresh_profile", {})
		assert(session.cash == base, "Nicht-Besitzer konnte Geld aendern")
		_forceNonOwner = false
		-- 2. kaputte Eingaben
		_handle(player, "cash_add", { amount = 0 / 0 })
		_handle(player, "cash_add", { amount = 1e30 })
		_handle(player, "cash_add", { amount = "viel" })
		_handle(player, "cash_add", { amount = math.huge })
		_handle(player, string.rep("x", 200), {})
		_handle(player, "gibtsnicht", {})
		_handle(player, "cash_add", 5)
		_handle(player, "upgrade_set", { id = "Quatsch", level = 3 })
		_handle(player, "screws_set", { mask = 99999 })
		assert(session.cash == base, "Kaputte Eingabe hat Geld veraendert")
		-- 3. Besitzer im Test-Speicher + Zuruecknehmen
		_handle(player, "cash_add", { amount = 500 })
		assert(session.cash == base + 500, "cash_add wirkt nicht")
		_handle(player, "undo")
		assert(session.cash == base, "Zuruecknehmen wirkt nicht")
		-- 4. LIVE: gesperrt, dann zwei Bestaetigungen mit Wartezeit
		_forceMode = "LIVE"
		local now = 1000
		_clock = function()
			return now
		end
		_handle(player, "cash_add", { amount = 500 })
		assert(session.cash == base, "LIVE war nicht gesperrt")
		_handle(player, "live_arm", { confirm = true })
		_handle(player, "live_arm", { confirm = true })
		_handle(player, "cash_add", { amount = 500 })
		assert(session.cash == base, "LIVE ohne 3 Sekunden Wartezeit freigegeben")
		now += 4
		_handle(player, "live_arm", { confirm = true })
		_handle(player, "cash_add", { amount = 500 })
		assert(session.cash == base + 500, "LIVE nach Bestaetigung nicht frei")
		_handle(player, "live_disarm")
		_handle(player, "cash_add", { amount = 500 })
		assert(session.cash == base + 500, "LIVE nach Sperren nicht gesperrt")
		_forceMode = nil
		_clock = os.clock
		-- 5. Rate-Limiter: 40 Schnellschuesse gehen nicht alle durch
		local before = session.cash
		for _ = 1, 40 do
			_handle(player, "cash_add", { amount = 1 })
		end
		local applied = session.cash - before
		assert(
			applied >= 1 and applied <= 20,
			"Rate-Limiter: " .. tostring(applied) .. " von 40 durchgelassen"
		)
	end)
	_quiet = false
	reset()
	if not ok then
		return false, tostring(err)
	end
	return true, "Besitzer-Pruefung, Wertegrenzen, LIVE-Sperre, Rate-Limiter, Zuruecknehmen"
end

function DevConsoleService.getLog(): {
	{
		time: string,
		player: string,
		action: string,
		ok: boolean,
		text: string,
	}
}
	return _log
end

function DevConsoleService.init(): ()
	Remotes.get("DevConsoleAction").OnServerEvent:Connect(_handle)
	Players.PlayerRemoving:Connect(function(player: Player)
		for _, limiter in _limiters do
			limiter.clear(player)
		end
		_undo[player] = nil
		_saved[player] = nil
		_armStart[player] = nil
		_armedUntil[player] = nil
	end)
end

return DevConsoleService
