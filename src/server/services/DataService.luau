--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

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
	tutorialRewardClaimed: boolean,
	seasonXp: number,
	claimedPassTiers: { [string]: boolean },
	ownedRelics: { Remotes.OwnedRelic },
	equippedRelics: { string },
	unlockedAchievements: { [string]: boolean },
	equippedTitle: string,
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
	save: () -> (),
	release: () -> (),
}

local STORE_NAME = "ScrapTitan_Prod_v1"
local SCHEMA_VERSION = 6
local SAVE_MIN_INTERVAL = 6

local DataService = {}
local _sessions: { [Player]: SessionWrapper } = {}
local _loadingPlayers: { [Player]: boolean } = {}
local _lastSaveAt: { [Player]: number } = {}
local _pendingSave: { [Player]: boolean } = {}
local _useProfileStore = false
local _profileStoreObj: any = nil
local _fallbackStore: DataStore? = nil
local _apiUnavailable = false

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
		tutorialRewardClaimed = false,
		seasonXp = 0,
		claimedPassTiers = {},
		ownedRelics = {},
		equippedRelics = {},
		unlockedAchievements = {},
		equippedTitle = "",
		ownedDockSkins = { IndustrialDefault = true },
		equippedDockSkin = "IndustrialDefault",
		salesCount = 0,
		titanCount = 0,
		visitCount = 0,
		lastVisitDay = 0,
		settings = {},
	}
end

local function _migrateProfile(raw: { [string]: any }?): ProfileData
	local template = _createTemplate()
	if type(raw) ~= "table" then
		return template
	end

	local data = template
	if type(raw.cash) == "number" and raw.cash == raw.cash then
		data.cash = math.max(0, math.floor(raw.cash))
	end
	if type(raw.upgrades) == "table" then
		for k, v in pairs(raw.upgrades) do
			if type(k) == "string" and type(v) == "number" then
				data.upgrades[k] = math.max(1, math.floor(v))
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
			if type(k) == "string" and (type(v) == "boolean" or type(v) == "number" or type(v) == "string") then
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
		save = function()
			profile:Save()
		end,
		release = function()
			profile:EndSession()
		end,
	}
end

local function _loadViaFallbackDataStore(player: Player): SessionWrapper
	local key = "Player_" .. tostring(player.UserId)
	local loadedData = _createTemplate()
	local jobId = if game.JobId ~= "" then game.JobId else "StudioSession"

	if _fallbackStore and not _apiUnavailable then
		local store = _fallbackStore :: DataStore
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old: any)
				if type(old) == "table" and old._lockJobId and old._lockJobId ~= jobId then
					local lockAge = os.time() - (tonumber(old._lockTime) or 0)
					if lockAge < 90 then
						-- Session-Lock noch aktiv
						return nil
					end
				end
				local migrated = _migrateProfile(old)
				loadedData = migrated
				local record = table.clone(migrated :: any)
				record._lockJobId = jobId
				record._lockTime = os.time()
				return record
			end)
		end)
		if not ok then
			if _isApiUnavailableError(err) then
				_markApiUnavailable()
			else
				warn(
					string.format(
						"[DataService/WARN] DataStore unavailable (%s), nutze Memory-Fallback.",
						tostring(err)
					)
				)
			end
		end
	end

	local function _flush(unlock: boolean): ()
		if not _fallbackStore or _apiUnavailable then
			return
		end
		local store = _fallbackStore :: DataStore
		local ok, err = pcall(function()
			store:UpdateAsync(key, function()
				local record = table.clone(loadedData :: any)
				if unlock then
					record._lockJobId = nil
					record._lockTime = nil
				else
					record._lockJobId = jobId
					record._lockTime = os.time()
				end
				return record
			end)
		end)
		if not ok and _isApiUnavailableError(err) then
			_markApiUnavailable()
		end
	end

	return {
		data = loadedData,
		save = function()
			_flush(false)
		end,
		release = function()
			_flush(true)
		end,
	}
end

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

	_sessions[player] = wrapper :: SessionWrapper
	_loadingPlayers[player] = nil
	return (wrapper :: SessionWrapper).data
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

function DataService.releasePlayer(player: Player): ()
	_pendingSave[player] = nil
	_lastSaveAt[player] = nil
	local wrapper = _sessions[player]
	if wrapper then
		_sessions[player] = nil
		wrapper.release()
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
			DataService.releasePlayer(player)
		end
	end)
end

return DataService
