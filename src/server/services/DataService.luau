--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

export type PityData = {
	epic: number,
	mythic: number,
}

export type ProfileData = {
	schemaVersion: number,
	cash: number,
	upgrades: { [string]: number },
	coreInventory: { Remotes.CarriedItem },
	socketCores: { [string]: Remotes.CarriedItem? },
	discoveredIndex: { [string]: boolean },
	pity: PityData,
	redeemedCodes: { [string]: boolean },
	ownedPasses: { [string]: boolean },
	starterPackClaimed: boolean,
	processedReceipts: { [string]: boolean },
	onboardingStep: number,
	ownedGadgets: { [string]: boolean },
	ownedDefenses: { [string]: boolean },
	questProgress: { [string]: number },
	questClaimed: { [string]: boolean },
	rebirths: number,
	skillPoints: number,
	unlockedSkills: { [string]: boolean },
	dailyStreak: number,
	lastDailyClaimDay: number,
	freeSpins: number,
	-- O76: gekaufte Drohnenstufe (optional, altes Schema bleibt lesbar)
	droneTier: number?,
	tutorialRewardClaimed: boolean,
	seasonXp: number,
	claimedPassTiers: { [string]: boolean },
	ownedRelics: { Remotes.OwnedRelic },
	equippedRelics: { string },
	unlockedAchievements: { [string]: boolean },
	equippedTitle: string,
	-- erspielte Trophaeen-Titel (optional, altes Schema bleibt lesbar)
	unlockedTitles: { [string]: boolean },
	ownedDockSkins: { [string]: boolean },
	equippedDockSkin: string,
	salesCount: number,
	titanCount: number,
	visitCount: number,
	lastVisitDay: number,
	settings: { [string]: boolean | number | string },
}

type SessionWrapper = {
	data: ProfileData,
	-- false = der alte Stand wurde nie gelesen: dann wird auch nie geschrieben
	persistent: boolean,
	save: () -> boolean,
	release: () -> (),
}

-- Studio schreibt nie in die echten Spielstaende, auch nicht mit "API Services" an
local STORE_NAME = if RunService:IsStudio()
	then "ScrapTitan_StudioTest_v1"
	else "ScrapTitan_Prod_v1"
local SCHEMA_VERSION = 6
local SAVE_MIN_INTERVAL = 6
local AUTOSAVE_INTERVAL = 60 -- kleiner als die Sperrzeit, haelt die Sperre frisch
local LOCK_STALE_AFTER = 90
local LOAD_ATTEMPTS = 4
local LOAD_RETRY_WAIT = 7

local DataService = {}
local _sessions: { [Player]: SessionWrapper } = {}
local _loadingPlayers: { [Player]: boolean } = {}
local _lastSaveAt: { [Player]: number } = {}
local _pendingSave: { [Player]: boolean } = {}
local _useProfileStore = false
local _profileStoreObj: any = nil
local _fallbackStore: DataStore? = nil
local _apiUnavailable = false
local _pendingReleases = 0

local function _isApiUnavailableError(err: unknown): boolean
	local msg = tostring(err)
	return string.find(msg, "StudioAccessToApisNotAllowed", 1, true) ~= nil
		or string.find(msg, "403", 1, true) ~= nil
end

local function _markApiUnavailable(): ()
	if not _apiUnavailable then
		_apiUnavailable = true
		print("[DataService] Studio-Memory-Modus aktiv (DataStore APIs deaktiviert).")
	end
end

local function _createTemplate(): ProfileData
	return {
		schemaVersion = SCHEMA_VERSION,
		cash = 0,
		upgrades = {
			CutterPower = 1,
			CarryCapacity = 1,
			WalkSpeed = 1,
			DockShieldDuration = 1,
			MagnetRadius = 1,
		},
		coreInventory = {},
		socketCores = {},
		discoveredIndex = {},
		pity = {
			epic = 0,
			mythic = 0,
		},
		redeemedCodes = {},
		ownedPasses = {},
		starterPackClaimed = false,
		processedReceipts = {},
		onboardingStep = 0,
		ownedGadgets = {},
		ownedDefenses = {},
		questProgress = {},
		questClaimed = {},
		rebirths = 0,
		skillPoints = 0,
		unlockedSkills = {},
		dailyStreak = 0,
		lastDailyClaimDay = 0,
		freeSpins = 0,
		droneTier = 1,
		tutorialRewardClaimed = false,
		seasonXp = 0,
		claimedPassTiers = {},
		ownedRelics = {},
		equippedRelics = {},
		unlockedAchievements = {},
		equippedTitle = "",
		unlockedTitles = {},
		ownedDockSkins = { IndustrialDefault = true },
		equippedDockSkin = "IndustrialDefault",
		salesCount = 0,
		titanCount = 0,
		visitCount = 0,
		lastVisitDay = 0,
		settings = {},
	}
end

-- DataStores koennen keine Color3 speichern (Kern-Farbe, Relikt-Farbe). Ohne diese Umwandlung
-- schlug nach dem ersten farbigen Kern jedes weitere Speichern fehl.
local function _encode(value: any): any
	if typeof(value) == "Color3" then
		return { __c3 = { value.R, value.G, value.B } }
	end
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = _encode(v)
	end
	return copy
end

local function _decode(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local c = value.__c3
	if
		type(c) == "table"
		and type(c[1]) == "number"
		and type(c[2]) == "number"
		and type(c[3]) == "number"
	then
		return Color3.new(c[1], c[2], c[3])
	end
	local copy = {}
	for k, v in value do
		copy[k] = _decode(v)
	end
	return copy
end

local function _migrateProfile(stored: { [string]: any }?): ProfileData
	local template = _createTemplate()
	if type(stored) ~= "table" then
		return template
	end
	local raw = _decode(stored)

	local data = template
	-- Phase 10: NaN und unendlich werden wie "fehlt" behandelt, riesige Zahlen gekappt
	if type(raw.cash) == "number" and raw.cash == raw.cash and raw.cash ~= math.huge then
		data.cash = math.clamp(math.floor(raw.cash), 0, 1e15)
	end
	if type(raw.upgrades) == "table" then
		for k, v in pairs(raw.upgrades) do
			if
				type(k) == "string"
				and type(v) == "number"
				and v == v
				and math.abs(v) ~= math.huge
			then
				data.upgrades[k] = math.clamp(math.floor(v), 1, 1000)
			end
		end
	end
	if type(raw.coreInventory) == "table" then
		data.coreInventory = raw.coreInventory
	end
	if type(raw.socketCores) == "table" then
		data.socketCores = raw.socketCores
	end
	if type(raw.discoveredIndex) == "table" then
		data.discoveredIndex = raw.discoveredIndex
	end
	if type(raw.pity) == "table" then
		if type(raw.pity.epic) == "number" then
			data.pity.epic = math.max(0, math.floor(raw.pity.epic))
		end
		if type(raw.pity.mythic) == "number" then
			data.pity.mythic = math.max(0, math.floor(raw.pity.mythic))
		end
	end
	if type(raw.redeemedCodes) == "table" then
		data.redeemedCodes = raw.redeemedCodes
	end
	if type(raw.ownedPasses) == "table" then
		data.ownedPasses = raw.ownedPasses
	end
	if type(raw.starterPackClaimed) == "boolean" then
		data.starterPackClaimed = raw.starterPackClaimed
	end
	if type(raw.processedReceipts) == "table" then
		data.processedReceipts = raw.processedReceipts
	end
	if type(raw.onboardingStep) == "number" then
		data.onboardingStep = math.max(0, math.floor(raw.onboardingStep))
	end
	if type(raw.ownedGadgets) == "table" then
		data.ownedGadgets = raw.ownedGadgets
	end
	if type(raw.ownedDefenses) == "table" then
		data.ownedDefenses = raw.ownedDefenses
	end
	if type(raw.questProgress) == "table" then
		data.questProgress = raw.questProgress
	end
	if type(raw.questClaimed) == "table" then
		data.questClaimed = raw.questClaimed
	end
	if type(raw.rebirths) == "number" and raw.rebirths == raw.rebirths then
		data.rebirths = math.clamp(math.floor(raw.rebirths), 0, 10)
	end
	if type(raw.skillPoints) == "number" and raw.skillPoints == raw.skillPoints then
		data.skillPoints = math.max(0, math.floor(raw.skillPoints))
	end
	if type(raw.unlockedSkills) == "table" then
		for k, v in pairs(raw.unlockedSkills) do
			if type(k) == "string" and v == true then
				data.unlockedSkills[k] = true
			end
		end
	end
	if type(raw.dailyStreak) == "number" and raw.dailyStreak == raw.dailyStreak then
		data.dailyStreak = math.clamp(math.floor(raw.dailyStreak), 0, 7)
	end
	if
		type(raw.lastDailyClaimDay) == "number"
		and raw.lastDailyClaimDay == raw.lastDailyClaimDay
	then
		data.lastDailyClaimDay = math.max(0, math.floor(raw.lastDailyClaimDay))
	end
	if type(raw.freeSpins) == "number" and raw.freeSpins == raw.freeSpins then
		data.freeSpins = math.max(0, math.floor(raw.freeSpins))
	end
	if type(raw.droneTier) == "number" and raw.droneTier == raw.droneTier then
		data.droneTier = math.clamp(math.floor(raw.droneTier), 1, 4)
	end
	if type(raw.tutorialRewardClaimed) == "boolean" then
		data.tutorialRewardClaimed = raw.tutorialRewardClaimed
	end
	if type(raw.seasonXp) == "number" and raw.seasonXp == raw.seasonXp then
		data.seasonXp = math.max(0, math.floor(raw.seasonXp))
	end
	if type(raw.claimedPassTiers) == "table" then
		for k, v in pairs(raw.claimedPassTiers) do
			if type(k) == "string" and v == true then
				data.claimedPassTiers[k] = true
			end
		end
	end
	if type(raw.ownedRelics) == "table" then
		data.ownedRelics = raw.ownedRelics
	end
	if type(raw.equippedRelics) == "table" then
		data.equippedRelics = raw.equippedRelics
	end
	if type(raw.unlockedAchievements) == "table" then
		for k, v in pairs(raw.unlockedAchievements) do
			if type(k) == "string" and v == true then
				data.unlockedAchievements[k] = true
			end
		end
	end
	if type(raw.equippedTitle) == "string" then
		data.equippedTitle = raw.equippedTitle
	end
	if type(raw.ownedDockSkins) == "table" then
		for k, v in pairs(raw.ownedDockSkins) do
			if type(k) == "string" and v == true then
				data.ownedDockSkins[k] = true
			end
		end
	end
	-- wurde bisher gespeichert, aber beim Laden vergessen: Titel waren nach dem Neustart weg
	if type(raw.unlockedTitles) == "table" then
		for k, v in pairs(raw.unlockedTitles) do
			if type(k) == "string" and v == true then
				data.unlockedTitles[k] = true
			end
		end
	end
	if type(raw.equippedDockSkin) == "string" then
		data.equippedDockSkin = raw.equippedDockSkin
	end

	for _, key in { "salesCount", "titanCount", "visitCount", "lastVisitDay" } do
		local value = raw[key]
		if type(value) == "number" and value == value then
			(data :: any)[key] = math.max(0, math.floor(value))
		end
	end
	if type(raw.settings) == "table" then
		for k, v in pairs(raw.settings) do
			if
				type(k) == "string"
				and (type(v) == "boolean" or type(v) == "number" or type(v) == "string")
			then
				data.settings[k] = v
			end
		end
	end
	-- Spielstaende von vor den Freischaltungen: wer schon weit ist, bekommt nichts weggesperrt
	if
		raw.salesCount == nil
		and (data.rebirths > 0 or data.onboardingStep >= 4 or data.cash >= 500)
	then
		data.salesCount = 8
		data.titanCount = 1
		data.visitCount = math.max(data.visitCount, 1)
	end

	data.schemaVersion = SCHEMA_VERSION
	return data
end

local function _loadViaProfileStore(player: Player): SessionWrapper?
	local key = "Player_" .. tostring(player.UserId)
	local profile = _profileStoreObj:StartSessionAsync(key, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if not profile then
		return nil
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.Data = _migrateProfile(profile.Data)

	profile.OnSessionEnd:Connect(function()
		_sessions[player] = nil
		if player.Parent == Players then
			player:Kick("Sitzung auf anderem Server aktiv (Session-Lock). Bitte neu beitreten.")
		end
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return nil
	end

	return {
		data = profile.Data :: ProfileData,
		persistent = true,
		save = function()
			profile:Save()
			return true
		end,
		release = function()
			profile:EndSession()
		end,
	}
end

local function _isForeignLock(old: any, jobId: string): boolean
	if type(old) ~= "table" or not old._lockJobId or old._lockJobId == jobId then
		return false
	end
	return os.time() - (tonumber(old._lockTime) or 0) < LOCK_STALE_AFTER
end

local function _loadViaFallbackDataStore(player: Player): SessionWrapper
	local key = "Player_" .. tostring(player.UserId)
	local loadedData = _createTemplate()
	local jobId = if game.JobId ~= "" then game.JobId else "StudioSession"
	local read = false

	for attempt = 1, LOAD_ATTEMPTS do
		if not _fallbackStore or _apiUnavailable then
			break
		end
		local store = _fallbackStore :: DataStore
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old: any)
				read = false
				if _isForeignLock(old, jobId) then
					return nil
				end
				-- etwas Unlesbares liegt dort: nicht ueberschreiben (bleibt zum Retten liegen)
				if old ~= nil and type(old) ~= "table" then
					return nil
				end
				local migrated = _migrateProfile(old)
				loadedData = migrated
				read = true
				local record = _encode(migrated)
				record._lockJobId = jobId
				record._lockTime = os.time()
				return record
			end)
		end)
		if not ok then
			if _isApiUnavailableError(err) then
				_markApiUnavailable()
				break
			end
			warn(string.format("[DataService] Laden fehlgeschlagen (%s)", tostring(err)))
		end
		if read or attempt == LOAD_ATTEMPTS or player.Parent ~= Players then
			break
		end
		task.wait(LOAD_RETRY_WAIT)
	end

	local released = false
	local function _flush(unlock: boolean): boolean
		-- Ohne gelesenen Stand nie schreiben: sonst ueberschreibt ein leeres Profil den echten
		if not read or released or not _fallbackStore or _apiUnavailable then
			return false
		end
		if unlock then
			released = true
		end
		local store = _fallbackStore :: DataStore
		local written = false
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old: any)
				written = false
				if _isForeignLock(old, jobId) then
					return nil
				end
				local record = _encode(loadedData)
				if not unlock then
					record._lockJobId = jobId
					record._lockTime = os.time()
				end
				written = true
				return record
			end)
		end)
		if not ok then
			if _isApiUnavailableError(err) then
				_markApiUnavailable()
			else
				warn(string.format("[DataService] Speichern fehlgeschlagen (%s)", tostring(err)))
			end
		end
		return ok and written
	end

	return {
		data = loadedData,
		persistent = read,
		save = function()
			return _flush(false)
		end,
		release = function()
			_flush(true)
		end,
	}
end

-- nur fuer Tests: dieselbe Umwandlung, die beim Laden benutzt wird
DataService.migrateProfile = _migrateProfile

function DataService.loadForPlayer(player: Player): ProfileData
	if _sessions[player] then
		return _sessions[player].data
	end

	-- Verhindert doppelte gleichzeitige DataStore-Requests beim Joinen
	while _loadingPlayers[player] do
		task.wait(0.05)
		if _sessions[player] then
			return _sessions[player].data
		end
		if player.Parent ~= Players then
			return _createTemplate()
		end
	end

	if player.Parent ~= Players then
		return _createTemplate()
	end

	_loadingPlayers[player] = true
	local wrapper: SessionWrapper? = nil
	if _useProfileStore then
		wrapper = _loadViaProfileStore(player)
		if not wrapper then
			_loadingPlayers[player] = nil
			if player.Parent == Players then
				player:Kick("Profil konnte nicht geladen werden. Bitte erneut beitreten.")
			end
			return _createTemplate()
		end
	else
		wrapper = _loadViaFallbackDataStore(player)
	end

	local loaded = wrapper :: SessionWrapper
	_loadingPlayers[player] = nil
	if player.Parent ~= Players then
		-- waehrend des Ladens gegangen: Sperre gleich wieder freigeben
		loaded.release()
		return loaded.data
	end
	if
		not loaded.persistent
		and not _apiUnavailable
		and _fallbackStore
		and not RunService:IsStudio()
	then
		player:Kick(
			"Dein Spielstand ist gerade nicht erreichbar. Bitte in einer Minute neu beitreten."
		)
	end
	_sessions[player] = loaded
	return loaded.data
end

-- Darf ein Kauf als gespeichert gelten?
function DataService.canPersist(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	local wrapper = _sessions[player]
	return wrapper ~= nil and wrapper.persistent and not _apiUnavailable
end

function DataService.getData(player: Player): ProfileData?
	local wrapper = _sessions[player]
	return if wrapper then wrapper.data else nil
end

function DataService.savePlayer(player: Player): ()
	local wrapper = _sessions[player]
	if not wrapper then
		return
	end
	local now = os.clock()
	local last = _lastSaveAt[player] or 0
	if now - last < SAVE_MIN_INTERVAL then
		if not _pendingSave[player] then
			_pendingSave[player] = true
			task.delay(SAVE_MIN_INTERVAL - (now - last) + 0.05, function()
				if not _pendingSave[player] then
					return
				end
				_pendingSave[player] = nil
				local w = _sessions[player]
				if w then
					_lastSaveAt[player] = os.clock()
					w.save()
				end
			end)
		end
		return
	end
	_pendingSave[player] = nil
	_lastSaveAt[player] = now
	wrapper.save()
end

--- Speichert sofort und sagt, ob es wirklich geschrieben wurde (fuer Kaeufe).
function DataService.savePlayerNow(player: Player): boolean
	local wrapper = _sessions[player]
	if not wrapper then
		return false
	end
	_pendingSave[player] = nil
	_lastSaveAt[player] = os.clock()
	local written = wrapper.save()
	-- im Studio ist der Datenspeicher oft aus: wie canPersist behandeln
	return written or RunService:IsStudio()
end

function DataService.releasePlayer(player: Player): ()
	_pendingSave[player] = nil
	_lastSaveAt[player] = nil
	local wrapper = _sessions[player]
	if wrapper then
		_sessions[player] = nil
		-- BindToClose wartet, bis alle laufenden Schreibvorgaenge fertig sind
		_pendingReleases += 1
		local ok, err = pcall(wrapper.release)
		_pendingReleases -= 1
		if not ok then
			warn(string.format("[DataService] Freigeben fehlgeschlagen (%s)", tostring(err)))
		end
	end
end

function DataService.init(): ()
	-- Offizielles LM-loleris/ProfileStore Modul nutzen, falls unter src/server/lib/ProfileStore vorhanden
	local serverRoot = script.Parent.Parent
	local libFolder = serverRoot:FindFirstChild("lib")
	local profileStoreModule = if libFolder then libFolder:FindFirstChild("ProfileStore") else nil

	if profileStoreModule and profileStoreModule:IsA("ModuleScript") then
		local ok, mod = pcall(require, profileStoreModule)
		if ok and type(mod) == "table" and type(mod.New) == "function" then
			_profileStoreObj = mod.New(STORE_NAME, _createTemplate())
			_useProfileStore = true
			print("[DataService] ProfileStore aktiv (LM-loleris/ProfileStore).")
		end
	end

	if not _useProfileStore then
		local ok, store = pcall(function()
			return DataStoreService:GetDataStore(STORE_NAME)
		end)
		if ok then
			_fallbackStore = store
		elseif _isApiUnavailableError(store) then
			_markApiUnavailable()
		end
		if not _apiUnavailable then
			print("[DataService] Session-Locked DataStore-Fallback aktiv (Studio-kompatibel).")
		end
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		DataService.releasePlayer(player)
	end)

	game:BindToClose(function()
		for player, _ in pairs(_sessions) do
			task.spawn(DataService.releasePlayer, player)
		end
		local deadline = os.clock() + 25
		while _pendingReleases > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("DataService", function()
				task.wait(AUTOSAVE_INTERVAL)
				for _, player in Players:GetPlayers() do
					DataService.savePlayer(player)
					task.wait(0.5)
				end
			end)
		end
	end)
end

return DataService
