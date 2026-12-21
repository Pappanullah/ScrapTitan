--!strict

-- Punktestand fuer die Roblox-Spielerliste (Reiter Here / Friends / Global).
-- Zahl: besiegte Titanen (profile.titanCount), nur steigend, keine neuen Spielstand-Felder.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local STORE_NAME = "ScrapTitan_TitanRank_v1"
local STAT_NAME = "Titans"
local WRITE_INTERVAL = 60
local MAX_SCORE = 2 ^ 53 - 1

local RankStatService = {}
local _initialized = false
local _store: OrderedDataStore? = nil
local _apiUnavailable = false
local _lastWriteAt: { [Player]: number } = {}
local _lastWritten: { [Player]: number } = {}

local function _isApiUnavailableError(err: unknown): boolean
	local msg = tostring(err)
	return string.find(msg, "StudioAccessToApisNotAllowed", 1, true) ~= nil
		or string.find(msg, "403", 1, true) ~= nil
end

local function _getScore(player: Player): number
	local session = PlayerDataService.get(player)
	if not session then
		return 0
	end
	local raw = session.profile.titanCount
	if type(raw) ~= "number" or raw ~= raw then
		return 0
	end
	return math.floor(math.clamp(raw, 0, MAX_SCORE))
end

local function _getStore(): OrderedDataStore?
	if _store then
		return _store
	end
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore(STORE_NAME)
	end)
	if ok then
		_store = store
	end
	return _store
end

local function _ensureStat(player: Player): IntValue
	local folder = player:FindFirstChild("leaderstats")
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "leaderstats"
		created.Parent = player
		folder = created
	end
	local stat = (folder :: Instance):FindFirstChild(STAT_NAME)
	if stat and stat:IsA("IntValue") then
		return stat
	end
	local value = Instance.new("IntValue")
	value.Name = STAT_NAME
	value.Value = 0
	value.Parent = folder
	return value
end

-- Schreibt hoechstens alle WRITE_INTERVAL Sekunden je Spieler; force nur beim Verlassen.
local function _write(player: Player, force: boolean): ()
	if RunService:IsStudio() or _apiUnavailable then
		return
	end
	local score = _getScore(player)
	if _lastWritten[player] == score then
		return
	end
	local now = os.clock()
	local last = _lastWriteAt[player]
	if last and now - last < WRITE_INTERVAL and not force then
		return
	end
	if force and last and now - last < 6 then
		return
	end
	local store = _getStore()
	if not store then
		return
	end
	_lastWriteAt[player] = now
	local ok, err = pcall(function()
		store:SetAsync(tostring(player.UserId), score)
	end)
	if ok then
		_lastWritten[player] = score
	elseif _isApiUnavailableError(err) then
		_apiUnavailable = true
	end
end

local function _onPlayerAdded(player: Player): ()
	local stat = _ensureStat(player)
	stat.Value = _getScore(player)
	-- Standardwert beim Beitritt: erst nach dem Laden des Spielstands, nie vor dem Laden ueberschreiben
	task.spawn(function()
		local waited = 0
		while player.Parent == Players and not PlayerDataService.get(player) and waited < 60 do
			task.wait(1)
			waited += 1
		end
		if player.Parent ~= Players then
			return
		end
		stat.Value = _getScore(player)
		_write(player, false)
	end)
end

function RankStatService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	Players.PlayerAdded:Connect(_onPlayerAdded)
	for _, player in ipairs(Players:GetPlayers()) do
		_onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		_write(player, true)
		_lastWriteAt[player] = nil
		_lastWritten[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(10)
			for _, player in ipairs(Players:GetPlayers()) do
				local folder = player:FindFirstChild("leaderstats")
				local stat = if folder then folder:FindFirstChild(STAT_NAME) else nil
				if stat and stat:IsA("IntValue") then
					stat.Value = _getScore(player)
				end
				_write(player, false)
			end
		end
	end)
end

return RankStatService
