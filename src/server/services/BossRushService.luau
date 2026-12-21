--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local LeaderboardService = require(script.Parent:WaitForChild("LeaderboardService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))

export type BossRushState = "Idle" | "Active" | "Victory"

local RUSH_INTERVAL_SEC = 3600
local RUSH_DURATION_SEC = 300
local VICTORY_DISPLAY_SEC = 20
local RUSH_CASH_BONUS_MULT = 1.35
local RUSH_SALVAGE_SPEED_MULT = 1.25
local RUSH_VICTORY_SEASON_XP = 150

local STAGE_CLASSES: { TitanConfig.TitanClassId } = {
	"MK3_AbyssalColossus",
	"MK4_AbyssalJuggernaut",
	"MK5_SolarBehemoth",
}

local STAGE_WORLD_MODES: { WorldBuilderService.BossRushWorldMode } = {
	"Stage1",
	"Stage2",
	"Stage3",
}

local BossRushService = {}

local _initialized = false
local _state: BossRushState = "Idle"
local _stage = 0
local _until = 0
local _nextAt = 0
local _runToken = 0

local function _syncWorkspaceAttributes(): ()
	Workspace:SetAttribute("BossRushState", _state)
	Workspace:SetAttribute("BossRushStage", _stage)
	Workspace:SetAttribute("BossRushUntil", _until)
	Workspace:SetAttribute(
		"BossRushBonusMult",
		if _state == "Active" then RUSH_CASH_BONUS_MULT else 1.0
	)
	Workspace:SetAttribute("BossRushNextAt", _nextAt)
end

local function _pushWorldState(mode: WorldBuilderService.BossRushWorldMode): ()
	if type((WorldBuilderService :: any).setBossRushWorldState) == "function" then
		WorldBuilderService.setBossRushWorldState(mode)
	end
end

local function _formatCountdown(seconds: number): string
	local clamped = math.max(0, math.floor(seconds))
	local mins = math.floor(clamped / 60)
	local secs = clamped % 60
	return string.format("%02d:%02d", mins, secs)
end

local function _broadcastActionFeed(text: string, color: Color3): ()
	Remotes.get("ActionFeed"):FireAllClients({
		text = text,
		color = color,
	})
end

function BossRushService.isActive(): boolean
	return _state == "Active"
end

function BossRushService.getCashBonusMultiplier(): number
	return if _state == "Active" then RUSH_CASH_BONUS_MULT else 1.0
end

function BossRushService.getSalvageSpeedMultiplier(): number
	return if _state == "Active" then RUSH_SALVAGE_SPEED_MULT else 1.0
end

function BossRushService.resetBossRushState(): ()
	_runToken += 1
	_state = "Idle"
	_stage = 0
	_until = 0
	if _nextAt <= 0 then
		_nextAt = os.clock() + RUSH_INTERVAL_SEC
	end
	_syncWorkspaceAttributes()
	_pushWorldState("Idle")
end

local function _completeBossRush(completer: Player?, grantRewards: boolean): ()
	_runToken += 1
	local token = _runToken
	_state = "Victory"
	_stage = 3
	_until = 0
	_nextAt = os.clock() + RUSH_INTERVAL_SEC
	-- die Sieg-Tafel im Client nennt die Zahl (nur bei echter Belohnung)
	Workspace:SetAttribute("BossRushVictoryXp", if grantRewards then RUSH_VICTORY_SEASON_XP else 0)
	_syncWorkspaceAttributes()
	_pushWorldState("Victory")

	local finisherName = if completer
		then (if completer.DisplayName ~= "" then completer.DisplayName else completer.Name)
		else "Server-Crew"

	if grantRewards then
		for _, p in ipairs(Players:GetPlayers()) do
			PlayerDataService.addSeasonXp(p, RUSH_VICTORY_SEASON_XP)
			PlayerDataService.sync(p)
		end
	end

	_broadcastActionFeed(
		string.format(
			"BOSS RUSH ABGESCHLOSSEN! %s — +%d PRESTIGE SEASON XP!",
			finisherName,
			RUSH_VICTORY_SEASON_XP
		),
		Color3.fromRGB(68, 245, 185)
	)

	if grantRewards then
		task.delay(VICTORY_DISPLAY_SEC, function()
			if _runToken == token and _state == "Victory" then
				BossRushService.resetBossRushState()
			end
		end)
	end
end

function BossRushService.startBossRush(): ()
	_runToken += 1
	local token = _runToken
	local now = os.clock()
	_state = "Active"
	_stage = 1
	_until = now + RUSH_DURATION_SEC
	_nextAt = now + RUSH_INTERVAL_SEC
	_syncWorkspaceAttributes()
	_pushWorldState("Stage1")

	TitanSpawnerService.spawnTitan(STAGE_CLASSES[1])
	_broadcastActionFeed(
		string.format("BOSS-SERIE 1/3! Mehr Geld und Tempo (%ds)", RUSH_DURATION_SEC),
		Color3.fromRGB(255, 204, 64)
	)

	task.spawn(function()
		local stageStartedAt = os.clock()
		while _runToken == token and _state == "Active" do
			task.wait(1.0)
			if _runToken ~= token or _state ~= "Active" then
				break
			end

			local curNow = os.clock()
			if curNow >= _until then
				_broadcastActionFeed(
					"BOSS-SERIE vorbei! Neue in 60 Minuten.",
					Color3.fromRGB(165, 200, 230)
				)
				BossRushService.resetBossRushState()
				break
			end

			if curNow - stageStartedAt >= 3.0 then
				local snap = TitanSpawnerService.getTelemetrySnapshot()
				if not snap.active or snap.coreHarvested then
					if _stage < 3 then
						_stage += 1
						stageStartedAt = curNow
						_syncWorkspaceAttributes()
						_pushWorldState(STAGE_WORLD_MODES[_stage] or "Stage3")
						local nextClass = STAGE_CLASSES[_stage] or "MK5_SolarBehemoth"
						TitanSpawnerService.spawnTitan(nextClass)
						_broadcastActionFeed(
							string.format("BOSS-SERIE %d/3! +35%% Geld, +25%% Tempo", _stage),
							if _stage == 2
								then Color3.fromRGB(205, 78, 255)
								else Color3.fromRGB(255, 216, 82)
						)
					else
						_completeBossRush(nil, true)
						break
					end
				end
			end
		end
	end)
end

-- Deterministische Studio-Test-APIs (0 DataStore-Writes)
function BossRushService.triggerBossRushForTest(): ()
	_runToken += 1
	local now = os.clock()
	_state = "Active"
	_stage = 1
	_until = now + RUSH_DURATION_SEC
	_nextAt = now + RUSH_INTERVAL_SEC
	_syncWorkspaceAttributes()
	_pushWorldState("Stage1")
end

function BossRushService.advanceBossRushStageForTest(): ()
	if _state ~= "Active" then
		BossRushService.triggerBossRushForTest()
		return
	end
	if _stage < 3 then
		_stage += 1
	end
	_syncWorkspaceAttributes()
	_pushWorldState(STAGE_WORLD_MODES[_stage] or "Stage3")
end

function BossRushService.completeBossRushForTest(player: Player?): ()
	_completeBossRush(player, false)
end

local function _handlePrestigeTerminalInteract(player: Player): ()
	local now = os.clock()
	local statusMsg: string
	local toastColor: Color3

	if _state == "Active" then
		local rem = math.max(0, _until - now)
		statusMsg = string.format(
			"BOSS RUSH %d/3 AKTIV — +35%% CASH & +25%% SPEED (%s)",
			_stage,
			_formatCountdown(rem)
		)
		toastColor = Color3.fromRGB(255, 210, 70)
	elseif _state == "Victory" then
		statusMsg = "BOSS RUSH SIEG — PRESTIGE BONUS AKTIV!"
		toastColor = Color3.fromRGB(68, 245, 185)
	else
		local nextIn = math.max(0, _nextAt - now)
		statusMsg = string.format("NÄCHSTER BOSS RUSH IN %s", _formatCountdown(nextIn))
		toastColor = Color3.fromRGB(100, 225, 255)
	end

	local rankText = "Rang: --"
	if type((LeaderboardService :: any).getPrestigeSeasonSnapshot) == "function" then
		local okSnap, snapshot = pcall(LeaderboardService.getPrestigeSeasonSnapshot)
		if okSnap and type(snapshot) == "table" then
			local displayName = if player.DisplayName ~= "" then player.DisplayName else player.Name
			for idx, entry in ipairs(snapshot) do
				if entry.name == displayName or entry.name == player.Name then
					rankText = string.format(
						"Dein Prestige-Rang: #%d (%d PTS)",
						idx,
						math.floor(entry.score)
					)
					break
				end
			end
		end
	end

	PlayerDataService.sendToast(player, string.format("%s | %s", statusMsg, rankText), toastColor)
end

function BossRushService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_state = "Idle"
	_stage = 0
	_until = 0
	_nextAt = os.clock() + RUSH_INTERVAL_SEC
	_syncWorkspaceAttributes()
	_pushWorldState("Idle")

	if type((WorldBuilderService :: any).setPrestigeSeasonCallback) == "function" then
		WorldBuilderService.setPrestigeSeasonCallback(_handlePrestigeTerminalInteract)
	end

	-- Stündlicher Boss-Rush Scheduler (3600s Intervall)
	task.spawn(function()
		while _initialized do
			local waitTime = math.max(1, _nextAt - os.clock())
			task.wait(math.min(15, waitTime))
			if _initialized and _state == "Idle" and os.clock() >= _nextAt then
				if #Players:GetPlayers() > 0 then
					BossRushService.startBossRush()
				else
					_nextAt = os.clock() + RUSH_INTERVAL_SEC
					_syncWorkspaceAttributes()
				end
			end
		end
	end)
end

return BossRushService
