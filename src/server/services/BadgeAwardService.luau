--!strict
-- Vergibt die Abzeichen. Erster Schnitt und erster Ausbau werden am Spielstand abgelesen,
-- so bekommen sie auch Spieler, die das schon frueher geschafft haben.

local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Badges = require(Shared:WaitForChild("config"):WaitForChild("Badges"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local BadgeAwardService = {}

local CHECK_SECONDS = 5
local TRAMPOLINE_COINS = { "Sprung1", "Sprung2", "Sprung3" }

local _initialized = false
local _done: { [Player]: { [string]: boolean } } = {}

local function _award(player: Player, key: string): ()
	local done = _done[player]
	if not done or done[key] then
		return
	end
	done[key] = true
	local badgeId = (Badges :: { [string]: number })[key] or 0
	if RunService:IsStudio() then
		-- beim Testen wird nichts auf dem echten Konto verliehen
		print("[Abzeichen] " .. key .. " fuer " .. player.Name)
		return
	end
	if badgeId <= 0 then
		return
	end
	task.spawn(function()
		local ok, problem = pcall(function()
			if not BadgeService:UserHasBadgeAsync(player.UserId, badgeId) then
				BadgeService:AwardBadgeAsync(player.UserId, badgeId)
			end
		end)
		if not ok then
			-- beim naechsten Durchlauf noch einmal versuchen
			done[key] = nil
			warn("[Abzeichen] " .. key .. ": " .. tostring(problem))
		end
	end)
end

local function _checkProgress(player: Player): ()
	local session = PlayerDataService.get(player)
	local profile = DataService.getData(player)
	if not session or not profile then
		return
	end
	if profile.onboardingStep >= 2 then
		_award(player, "FIRST_CUT")
	end
	for _, level in session.upgrades do
		if level > 1 then
			_award(player, "FIRST_UPGRADE")
			break
		end
	end
end

local function _checkCoins(player: Player): ()
	if player:GetAttribute("Coin_Riesenrad") then
		_award(player, "FERRIS_COIN")
	end
	local done = _done[player]
	if not done then
		return
	end
	for _, id in TRAMPOLINE_COINS do
		if player:GetAttribute("Coin_" .. id) then
			done["seen_" .. id] = true
		end
	end
	for _, id in TRAMPOLINE_COINS do
		if not done["seen_" .. id] then
			return
		end
	end
	_award(player, "TRAMPOLINE_MASTER")
end

function BadgeAwardService.titanDefeated(player: Player): ()
	_award(player, "TITAN_DOWN")
end

local function _track(player: Player): ()
	if _done[player] then
		return
	end
	_done[player] = {}
	player.AttributeChanged:Connect(function()
		_checkCoins(player)
	end)
end

function BadgeAwardService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	Players.PlayerAdded:Connect(_track)
	for _, player in Players:GetPlayers() do
		_track(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		_done[player] = nil
	end)
	task.spawn(function()
		while true do
			SafeLoop.step("BadgeAwardService", function()
				task.wait(CHECK_SECONDS)
				for _, player in Players:GetPlayers() do
					_checkProgress(player)
				end
			end)
		end
	end)
end

return BadgeAwardService
