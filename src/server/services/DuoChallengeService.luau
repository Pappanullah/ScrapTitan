--!strict

-- Overhaul 73: Duo-Challenge ("Schneidet zusammen").
-- Zwei Mates (Crew oder gleiche PartyId) treffen den Titan innerhalb von 10 s nacheinander
-- = 1 Schritt. 3 Schritte = Belohnung fuer beide. 0 Persistenz (nur Session-Tabellen).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Overhaul74Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul74Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CrewService = require(script.Parent:WaitForChild("CrewService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local TitanWindowService = require(script.Parent:WaitForChild("TitanWindowService"))

local DuoChallengeService = {}

local STEP_MIN_GAP_SEC = 2.0

type PairState = {
	progress: number,
	lastStepAt: number,
	cooldownUntil: number,
}

local _initialized = false
local _lastCutAt: { [Player]: number } = {}
local _koAt: { [Player]: number } = {}
local _lastAssistAt: { [Player]: number } = {}
local _pairs: { [string]: PairState } = {}

local function _pairKey(a: Player, b: Player): string
	if a.UserId < b.UserId then
		return string.format("%d_%d", a.UserId, b.UserId)
	end
	return string.format("%d_%d", b.UserId, a.UserId)
end

local function _getPartyId(player: Player): unknown
	local ok, value = pcall(function(): unknown
		return (player :: any).PartyId
	end)
	if ok then
		return value
	end
	return nil
end

local function _areMates(a: Player, b: Player): boolean
	if CrewService.areCrewmates(a, b) then
		return true
	end
	return Overhaul73Config.isSameParty(_getPartyId(a), _getPartyId(b))
end

local function _sync(player: Player, partner: Player, state: PairState, now: number): ()
	local remaining = math.max(0, Overhaul73Config.DUO_DECAY_SEC - (now - state.lastStepAt))
	local payload: Remotes.DuoChallengeSyncPayload = {
		active = state.progress > 0,
		progress = state.progress,
		target = Overhaul73Config.DUO_TARGET,
		partnerName = partner.DisplayName,
		remaining = remaining,
	}
	Remotes.get("DuoChallengeSync"):FireClient(player, payload)
end

local function _reward(a: Player, b: Player): ()
	local rewardMult = TitanWindowService.getDuoRewardMult()
	local cash = Overhaul73Config.DUO_REWARD_CASH * rewardMult
	for _, p in ipairs({ a, b }) do
		PlayerDataService.addCash(p, cash)
		PlayerDataService.addSeasonXp(p, Overhaul73Config.DUO_REWARD_XP * rewardMult)
		PlayerDataService.sendToast(
			p,
			string.format("◆ DUO-CHALLENGE geschafft! +$%d", cash),
			Color3.fromRGB(255, 205, 70)
		)
		PlayerDataService.sync(p)
	end
end

-- O74: K.O. eines Spielers merken (Assist-Fenster fuer Crew-/Party-Mates)
function DuoChallengeService.recordKo(player: Player): ()
	_koAt[player] = os.clock()
end

-- O74: Mate war kuerzlich K.O. und dieser Spieler schneidet in der Naehe -> kleiner Assist-Bonus
local function _tryAssist(helper: Player, now: number): ()
	if now - (_lastAssistAt[helper] or -math.huge) < Overhaul74Config.ASSIST_COOLDOWN_SEC then
		return
	end
	local alive, helperHrp = SecurityAudit.isAlive(helper)
	if not alive or not helperHrp then
		return
	end
	for _, mate in ipairs(Players:GetPlayers()) do
		local koAt = _koAt[mate]
		if mate ~= helper and koAt and _areMates(helper, mate) then
			local mateRoot = if mate.Character
				then mate.Character:FindFirstChild("HumanoidRootPart")
				else nil
			local distance = if mateRoot and mateRoot:IsA("BasePart")
				then (mateRoot.Position - helperHrp.Position).Magnitude
				else math.huge
			if Overhaul74Config.isValidAssist(now - koAt, distance) then
				_lastAssistAt[helper] = now
				_koAt[mate] = nil
				PlayerDataService.addCash(helper, Overhaul74Config.ASSIST_CASH)
				local feed: Remotes.ActionFeedPayload = {
					text = string.format("◆ %s raecht %s!", helper.DisplayName, mate.DisplayName),
					color = Color3.fromRGB(0, 235, 255),
				}
				Remotes.get("ActionFeed"):FireClient(helper, feed)
				Remotes.get("ActionFeed"):FireClient(mate, feed)
				PlayerDataService.sync(helper)
				return
			end
		end
	end
end

-- Wird von SalvageService nach jedem akzeptierten Titan-Schnitt aufgerufen.
-- Gibt true zurueck, wenn dieser Schnitt einen Duo-Schritt ausgeloest hat.
function DuoChallengeService.recordCut(player: Player): boolean
	local now = os.clock()
	_lastCutAt[player] = now
	_tryAssist(player, now)
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Parent == Players then
			local otherAt = _lastCutAt[other]
			if
				otherAt
				and (now - otherAt) <= Overhaul73Config.DUO_WINDOW_SEC
				and _areMates(player, other)
			then
				local key = _pairKey(player, other)
				local state = _pairs[key]
				if not state then
					state = { progress = 0, lastStepAt = -math.huge, cooldownUntil = 0 }
					_pairs[key] = state
				end
				if now < state.cooldownUntil or (now - state.lastStepAt) < STEP_MIN_GAP_SEC then
					return false
				end
				if (now - state.lastStepAt) > Overhaul73Config.DUO_DECAY_SEC then
					state.progress = 0
				end
				state.progress += 1
				state.lastStepAt = now
				if state.progress >= Overhaul73Config.DUO_TARGET then
					state.progress = 0
					state.cooldownUntil = now + Overhaul73Config.DUO_COOLDOWN_SEC
					_reward(player, other)
					local done: Remotes.DuoChallengeSyncPayload = {
						active = false,
						progress = Overhaul73Config.DUO_TARGET,
						target = Overhaul73Config.DUO_TARGET,
						partnerName = other.DisplayName,
						remaining = 0,
					}
					Remotes.get("DuoChallengeSync"):FireClient(player, done)
					done.partnerName = player.DisplayName
					Remotes.get("DuoChallengeSync"):FireClient(other, done)
				else
					_sync(player, other, state, now)
					_sync(other, player, state, now)
				end
				return true
			end
		end
	end
	return false
end

-- Testhook: 2 Mates, 3 Schritte -> Reward (0 Remote-Spam, nutzt echte Logik ohne Spieler-Abhaengigkeit)
function DuoChallengeService.getPairProgress(a: Player, b: Player): number
	local state = _pairs[_pairKey(a, b)]
	return if state then state.progress else 0
end

function DuoChallengeService.getDebugCounts(): { [string]: number }
	local function count(t: { [any]: any }): number
		local n = 0
		for _ in pairs(t) do
			n += 1
		end
		return n
	end
	return {
		lastCutAt = count(_lastCutAt),
		koAt = count(_koAt),
		lastAssistAt = count(_lastAssistAt),
		pairs = count(_pairs),
	}
end

function DuoChallengeService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	Players.PlayerRemoving:Connect(function(player: Player)
		_lastCutAt[player] = nil
		_koAt[player] = nil
		_lastAssistAt[player] = nil
		local prefix = string.format("%d", player.UserId)
		for key in pairs(_pairs) do
			local first, second = string.match(key, "^(%d+)_(%d+)$")
			if first == prefix or second == prefix then
				_pairs[key] = nil
			end
		end
	end)
end

return DuoChallengeService
