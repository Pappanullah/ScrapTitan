--!strict

-- Overhaul 73: Single Source of Truth fuer Live-Haertung (Cut-Cap, Refund, Catapult-Dwell/Landing).

local Overhaul73Config = {}

-- Obergrenze fuer die gesamte Cut-Multiplikatorkette (Cannon x Combo x Overdrive x Synergy ...)
Overhaul73Config.CUT_MULT_CAP = 14.0

-- EmergencySaveLoot erstattet einen Teil des zuletzt verlorenen Volatile-Cargo
Overhaul73Config.REFUND_PCT = 0.5
Overhaul73Config.REFUND_MAX = 400
Overhaul73Config.REFUND_MIN = 50
Overhaul73Config.REFUND_TTL_SEC = 90

-- Katapult: Touch-Pad verlangt kurze Stehzeit (kein Auto-Launch beim Vorbeilaufen)
Overhaul73Config.CATAPULT_DWELL_SEC = 0.6
Overhaul73Config.CATAPULT_DWELL_RADIUS = 6
Overhaul73Config.CATAPULT_LAND_FX_DELAY_SEC = 0.15

-- Saeule 8: Audio-Mix. Lautstaerke-Hierarchie (relativ, 1.0 = lautestes Element) + Ducking
Overhaul73Config.AUDIO_MIX = table.freeze({
	Boss = 1.0,
	Hit = 0.85,
	Pickup = 0.7,
	UI = 0.55,
	Ambient = 0.35,
})
Overhaul73Config.AUDIO_DUCK_MULT = 0.45

-- Saeule 9: Perf-Budgets (Audit-Report, kein Laufzeit-Zwang)
Overhaul73Config.PERF_PART_BUDGET_PER_MODEL = 400
Overhaul73Config.PERF_TOTAL_PART_WARN = 60000

-- Saeule 4: Drohnen-Auto-Haul (echtes Abliefern auf dem Landing-Pad)
Overhaul73Config.AUTOHAUL_PCT = 0.25
Overhaul73Config.AUTOHAUL_COOLDOWN_SEC = 20
Overhaul73Config.AUTOHAUL_PAD_RADIUS = 14

-- Saeule 5: Kontext-Offers (fair: selten, nie direkt nach Join)
Overhaul73Config.OFFER_GLOBAL_COOLDOWN_SEC = 90
Overhaul73Config.OFFER_JOIN_GRACE_SEC = 60
Overhaul73Config.OFFER_EXPIRE_SEC = 10
Overhaul73Config.CARRY_FULL_RATIO = 0.95
Overhaul73Config.UPGRADE_NUDGE_RATIO = 0.9

-- Saeule 6: Duo-Challenge (0 Persistenz)
Overhaul73Config.DUO_WINDOW_SEC = 10
Overhaul73Config.DUO_TARGET = 3
Overhaul73Config.DUO_DECAY_SEC = 45
Overhaul73Config.DUO_REWARD_CASH = 250
Overhaul73Config.DUO_REWARD_XP = 15
Overhaul73Config.DUO_COOLDOWN_SEC = 120

type HaulItem = { value: number, isCore: boolean }

-- Waehlt die guenstigsten Nicht-Core-Items, deren Summe <= pct des Nicht-Core-Gesamtwerts ist.
-- Gibt absteigend sortierte Indizes (sicher zum table.remove) und den Gesamtwert zurueck.
function Overhaul73Config.selectHaulItems(items: { HaulItem }, pct: number): ({ number }, number)
	local candidates: { number } = {}
	local totalValue = 0
	for i, item in ipairs(items) do
		if not item.isCore and item.value > 0 then
			table.insert(candidates, i)
			totalValue += item.value
		end
	end
	table.sort(candidates, function(a: number, b: number): boolean
		return items[a].value < items[b].value
	end)
	local budget = math.floor(totalValue * pct)
	local picked: { number } = {}
	local sum = 0
	for _, idx in ipairs(candidates) do
		local v = items[idx].value
		if sum + v > budget then
			break
		end
		sum += v
		table.insert(picked, idx)
	end
	table.sort(picked, function(a: number, b: number): boolean
		return a > b
	end)
	return picked, sum
end

-- Gleiche, nicht-leere PartyId = Party-Mates (Player.PartyId, nur serverseitig lesbar)
function Overhaul73Config.isSameParty(partyA: unknown, partyB: unknown): boolean
	return type(partyA) == "string" and partyA ~= "" and partyA == partyB
end

function Overhaul73Config.computeCutDamageCap(baseDamage: number): number
	return math.max(1, baseDamage) * Overhaul73Config.CUT_MULT_CAP
end

function Overhaul73Config.computeRefund(lostCash: number): number
	if lostCash <= 0 then
		return 0
	end
	local raw = math.floor(lostCash * Overhaul73Config.REFUND_PCT)
	return math.clamp(raw, Overhaul73Config.REFUND_MIN, Overhaul73Config.REFUND_MAX)
end

return Overhaul73Config
