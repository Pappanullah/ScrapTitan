--!strict

-- Overhaul 73: Kontext-Offer-Engine (fair monetarisieren).
-- Regeln: max. 1 Offer pro 90 s und Spieler, nie in den ersten 60 s nach Join,
-- nie waehrend eines Boss-Telegraphs. Trigger: K.O.-Verlust (ExtractionRiskService),
-- Carry >= 95 % (-> 2x Carry Pass), Upgrade fast bezahlbar (reiner Hinweis).

local Players = game:GetService("Players")
local RobloxAnalytics = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local ContextOfferService = {}

local SCAN_INTERVAL_SEC = 3.0

local _initialized = false
local _joinedAt: { [Player]: number } = {}
local _lastOfferAt: { [Player]: number } = {}
local _lastNudgeKey: { [Player]: string } = {}

local function _isBossTelegraphActive(): boolean
	local now = os.clock()
	for _, attr in ipairs({ "EndgameAttackUntil", "BossCounterWindowUntil" }) do
		local untilAt = Workspace:GetAttribute(attr)
		if type(untilAt) == "number" and untilAt > now then
			return true
		end
	end
	return false
end

-- Prueft die globalen Fairness-Regeln und reserviert bei Erfolg den Offer-Slot.
function ContextOfferService.tryReserve(player: Player): boolean
	if not player.Parent then
		return false
	end
	local now = os.clock()
	local joined = _joinedAt[player] or now
	if now - joined < Overhaul73Config.OFFER_JOIN_GRACE_SEC then
		return false
	end
	if now - (_lastOfferAt[player] or -math.huge) < Overhaul73Config.OFFER_GLOBAL_COOLDOWN_SEC then
		return false
	end
	if _isBossTelegraphActive() then
		return false
	end
	_lastOfferAt[player] = now
	return true
end

local function _send(player: Player, payload: Remotes.ContextOfferPayload): ()
	Remotes.get("ContextOffer"):FireClient(player, payload)
	-- O74: Telemetrie (nur Analytics, keine Persistenz) fuer spaeteres Live-Tuning der Schwellen
	pcall(function()
		RobloxAnalytics:LogCustomEvent(player, "OfferShown_" .. payload.kind, 1)
	end)
end

local function _scanPlayer(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end

	-- 1) Carry fast voll -> 2x-Carry-Pass (nur wenn nicht bereits im Besitz)
	local maxWeight = PlayerDataService.getMaxWeight(player)
	if
		maxWeight > 0
		and not PlayerDataService.ownsPass(player, "DoubleCarrySpeed")
		and PlayerDataService.getCarriedWeight(player) / maxWeight
			>= Overhaul73Config.CARRY_FULL_RATIO
	then
		if ContextOfferService.tryReserve(player) then
			_send(player, {
				kind = "CarryFull",
				title = "◆ TASCHEN VOLL",
				sub = "2x Carry & +20% Speed: mehr pro Run",
				productKind = "pass",
				productKey = "DoubleCarrySpeed",
				expiresIn = Overhaul73Config.OFFER_EXPIRE_SEC,
			})
		end
		return
	end

	-- 2) Upgrade fast bezahlbar -> Hinweis (kein Kauf, nur Nudge; pro Upgrade+Level einmalig)
	for upgradeId, level in pairs(session.upgrades) do
		local cost = Upgrades.getNextCost(upgradeId, level)
		if cost and cost > 0 and session.cash < cost then
			if session.cash >= cost * Overhaul73Config.UPGRADE_NUDGE_RATIO then
				local key = string.format("%s_%d", upgradeId, level)
				-- der Spieler sieht den Anzeigenamen, nicht den internen
				local definition = (Upgrades.DEFINITIONS :: any)[upgradeId]
				local shown = if definition then definition.displayName else upgradeId
				if _lastNudgeKey[player] ~= key and ContextOfferService.tryReserve(player) then
					_lastNudgeKey[player] = key
					_send(player, {
						kind = "UpgradeNudge",
						title = "⚡ UPGRADE NAH",
						sub = string.format("Noch $%d bis %s", cost - session.cash, shown),
						productKind = nil,
						productKey = nil,
						expiresIn = Overhaul73Config.OFFER_EXPIRE_SEC,
					})
				end
				return
			end
		end
	end
end

-- O74: Hangar-Tier-Up als Hinweis-Offer (unterliegt denselben Fairness-Regeln)
function ContextOfferService.offerTierUp(player: Player, newTier: number): boolean
	if not ContextOfferService.tryReserve(player) then
		return false
	end
	_send(player, {
		kind = "TierUp",
		title = "★ HANGAR TIER " .. tostring(newTier),
		sub = "Dein Hangar leuchtet jetzt für alle Spieler",
		productKind = nil,
		productKey = nil,
		expiresIn = Overhaul73Config.OFFER_EXPIRE_SEC,
	})
	return true
end

-- Liefert die Produkt-Definition fuer Smoke-Tests (Pass muss in der Config existieren).
function ContextOfferService.hasPassDef(key: string): boolean
	return (Monetization.GAMEPASSES :: any)[key] ~= nil
end

function ContextOfferService.getDebugCounts(): { [string]: number }
	local function count(t: { [any]: any }): number
		local n = 0
		for _ in pairs(t) do
			n += 1
		end
		return n
	end
	return {
		joinedAt = count(_joinedAt),
		lastOfferAt = count(_lastOfferAt),
		lastNudgeKey = count(_lastNudgeKey),
	}
end

function ContextOfferService.resetForTest(player: Player): ()
	_lastOfferAt[player] = nil
	_joinedAt[player] = os.clock() - Overhaul73Config.OFFER_JOIN_GRACE_SEC - 1
end

function ContextOfferService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	for _, player in ipairs(Players:GetPlayers()) do
		_joinedAt[player] = os.clock()
	end
	Players.PlayerAdded:Connect(function(player: Player)
		_joinedAt[player] = os.clock()
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		_joinedAt[player] = nil
		_lastOfferAt[player] = nil
		_lastNudgeKey[player] = nil
	end)

	task.spawn(function()
		while _initialized do
			task.wait(SCAN_INTERVAL_SEC)
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, err = pcall(_scanPlayer, player)
				if not ok then
					warn("[ContextOfferService] scan failed: " .. tostring(err))
				end
			end
		end
	end)
end

return ContextOfferService
