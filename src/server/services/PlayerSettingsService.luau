--!strict

-- O76 D: laedt und speichert die Optionen eines Spielers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local SettingsConfig = require(Shared:WaitForChild("config"):WaitForChild("SettingsConfig"))

-- hoechstens so viele Aenderungen je Sekunde
local MAX_PER_SECOND = 8

local PlayerSettingsService = {}

local _windows: { [Player]: { start: number, count: number } } = {}

local function _allow(player: Player): boolean
	local now = os.clock()
	local window = _windows[player]
	if not window or now - window.start >= 1 then
		_windows[player] = { start = now, count = 1 }
		return true
	end
	window.count += 1
	return window.count <= MAX_PER_SECOND
end

local function _apply(player: Player): ()
	local session = PlayerDataService.ensureSession(player)
	if player.Parent ~= Players then
		return
	end
	for key, default in pairs(SettingsConfig.DEFAULTS) do
		local saved = SettingsConfig.clean(key, session.profile.settings[key])
		player:SetAttribute(key, if saved == nil then default else saved)
	end
end

function PlayerSettingsService.init(): ()
	Remotes.get("UpdateSetting").OnServerEvent
		:Connect(function(player: Player, key: unknown, value: unknown)
			if not _allow(player) then
				return
			end
			local clean = SettingsConfig.clean(key, value)
			local session = PlayerDataService.get(player)
			if clean == nil or not session then
				return
			end
			session.profile.settings[key :: string] = clean
			player:SetAttribute(key :: string, clean)
			DataService.savePlayer(player)
		end)

	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(_apply, player)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(_apply, player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		_windows[player] = nil
	end)
end

return PlayerSettingsService
