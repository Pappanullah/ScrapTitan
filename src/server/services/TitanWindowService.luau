--!strict

-- Overhaul 74: "Titan-Fenster" - alle ~12 Min ein 60-s-Serverevent ("TITAN WANKT"):
-- Schnitte x1.3 (innerhalb des Cut-Caps) und doppelte Duo-Challenge-Belohnung.
-- Rein per Workspace-Attribut, 0 Persistenz. Requirt nur Shared (Zyklus-Gesetz).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul74Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul74Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local TitanWindowService = {}

local CHECK_INTERVAL_SEC = 15
local FIRST_WINDOW_DELAY_SEC = 180

local _initialized = false
local _active = false
local _lastEndAt = 0

function TitanWindowService.isActive(): boolean
	return _active
end

function TitanWindowService.getCutMult(): number
	return if _active then Overhaul74Config.TITAN_WINDOW_CUT_MULT else 1.0
end

-- Duo-Challenge-Belohnung verdoppelt sich waehrend des Fensters
function TitanWindowService.getDuoRewardMult(): number
	return if _active then 2 else 1
end

local function _announce(text: string, color: Color3): ()
	local feed: Remotes.ActionFeedPayload = { text = text, color = color }
	Remotes.get("ActionFeed"):FireAllClients(feed)
end

local function _startWindow(): ()
	_active = true
	Workspace:SetAttribute(
		"TitanWindowUntil",
		Workspace:GetServerTimeNow() + Overhaul74Config.TITAN_WINDOW_DURATION_SEC
	)
	_announce(
		string.format(
			"⚡ TITAN WANKT! %ds lang Schnitte x%.1f + doppelte Duo-Belohnung!",
			Overhaul74Config.TITAN_WINDOW_DURATION_SEC,
			Overhaul74Config.TITAN_WINDOW_CUT_MULT
		),
		Color3.fromRGB(255, 205, 70)
	)
	task.delay(Overhaul74Config.TITAN_WINDOW_DURATION_SEC, function()
		_active = false
		_lastEndAt = os.clock()
		Workspace:SetAttribute("TitanWindowUntil", nil)
		_announce("◆ Titan-Fenster geschlossen.", Color3.fromRGB(170, 180, 200))
	end)
end

-- Testhook: erzwingt Start/Ende ohne Wartezeit (nur Studio-Smoke)
function TitanWindowService.forceStartForTest(): ()
	if not _active then
		_startWindow()
	end
end

function TitanWindowService.forceEndForTest(): ()
	_active = false
	_lastEndAt = os.clock()
	Workspace:SetAttribute("TitanWindowUntil", nil)
end

function TitanWindowService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_lastEndAt = os.clock() - Overhaul74Config.TITAN_WINDOW_MIN_GAP_SEC + FIRST_WINDOW_DELAY_SEC
	task.spawn(function()
		while _initialized do
			task.wait(CHECK_INTERVAL_SEC)
			if
				Overhaul74Config.canStartTitanWindow(
					os.clock(),
					_lastEndAt,
					#Players:GetPlayers(),
					_active
				)
			then
				_startWindow()
			end
		end
	end)
end

return TitanWindowService
