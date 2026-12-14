--!strict

-- Overhaul 74: Katapult 2.0, Titan-Fenster, Offer-/Streak-Regeln (Single Source of Truth).
-- Alle Positionen live im Studio-Playtest gemessen (Raycast auf Boden, Bogen kollisionsfrei).

local Overhaul74Config = {}

export type CatapultTarget = {
	id: string,
	label: string,
	pos: Vector3,
	flight: number,
}

-- Hub-Pad (-30,31,-152) -> Ziele. Server waehlt NUR per Index (nie Positionen vom Client).
Overhaul74Config.CATAPULT_TARGETS = table.freeze({
	table.freeze({ id = "PitCenter", label = "PIT", pos = Vector3.new(-20, 3, -45), flight = 1.5 }),
	table.freeze({ id = "PitEast", label = "PIT OST", pos = Vector3.new(50, 3, -30), flight = 1.6 }),
	table.freeze({
		id = "RustCanyon",
		label = "ROST-SCHLUCHT",
		pos = Vector3.new(-200, 19.5, 0),
		flight = 1.9,
	}),
})

-- Rueckkehr-Pad im Pit (Anti-Softlock): Pit-Boden y=0.8 gemessen -> Hub-Boden y=31
Overhaul74Config.RETURN_PAD_POS = Vector3.new(60, 1.4, -30)
Overhaul74Config.RETURN_TARGET = Vector3.new(-10, 32, -152)
Overhaul74Config.RETURN_FLIGHT = 2.0

Overhaul74Config.TELEGRAPH_SEC = 0.35
Overhaul74Config.ARC_SAMPLES = 48
Overhaul74Config.ARC_SKIP_TAIL_SEC = 0.2 -- letzte Sekundenbruchteile = Landung, kein Hindernis
Overhaul74Config.TRAIL_MAX = 12 -- Ghost-Trail-Parts (<= 24)

-- Perfect Landing: kein Cash (Farm-Schutz), nur wenig Season-XP mit Cooldown
Overhaul74Config.PERFECT_RADIUS = 6
Overhaul74Config.PERFECT_COOLDOWN_SEC = 60
Overhaul74Config.PERFECT_XP = 3

-- Titan-Fenster (Saeule 6.3): serverweit, rein per Attribut, 0 Persistenz
Overhaul74Config.TITAN_WINDOW_MIN_GAP_SEC = 720
Overhaul74Config.TITAN_WINDOW_DURATION_SEC = 60
Overhaul74Config.TITAN_WINDOW_CUT_MULT = 1.3
Overhaul74Config.TITAN_WINDOW_MIN_PLAYERS = 2

-- Assist-Bonus (Saeule 6.1)
Overhaul74Config.ASSIST_WINDOW_SEC = 8
Overhaul74Config.ASSIST_MAX_DISTANCE = 40
Overhaul74Config.ASSIST_CASH = 60
Overhaul74Config.ASSIST_COOLDOWN_SEC = 30

-- Einladungs-Boost (Saeule 6.5): Cash-Bonus einmalig je Session und Paar
Overhaul74Config.INVITE_BONUS_CASH = 150

-- Offer-Telemetrie / Tier-Up
Overhaul74Config.TIER_UP_OFFER_KIND = "TierUp"

function Overhaul74Config.getTarget(index: number): CatapultTarget
	local count = #Overhaul74Config.CATAPULT_TARGETS
	local idx = math.clamp(math.floor(index), 1, count)
	return Overhaul74Config.CATAPULT_TARGETS[idx]
end

function Overhaul74Config.nextTargetIndex(index: number): number
	local count = #Overhaul74Config.CATAPULT_TARGETS
	return (math.floor(index) % count) + 1
end

-- Reine Geometrie (testbar): Position auf dem Wurfbogen zum Zeitpunkt t
function Overhaul74Config.arcPoint(
	origin: Vector3,
	target: Vector3,
	flight: number,
	gravity: number,
	t: number
): Vector3
	local vx = (target.X - origin.X) / flight
	local vz = (target.Z - origin.Z) / flight
	local vy = ((target.Y - origin.Y) + 0.5 * gravity * flight * flight) / flight
	return Vector3.new(
		origin.X + vx * t,
		origin.Y + vy * t - 0.5 * gravity * t * t,
		origin.Z + vz * t
	)
end

function Overhaul74Config.isPerfectLanding(landPos: Vector3, target: Vector3): boolean
	local dx = landPos.X - target.X
	local dz = landPos.Z - target.Z
	return math.sqrt(dx * dx + dz * dz) <= Overhaul74Config.PERFECT_RADIUS
end

-- Titan-Fenster: darf starten? (Abstand, Spielerzahl, nicht bereits aktiv)
function Overhaul74Config.canStartTitanWindow(
	now: number,
	lastEndAt: number,
	playerCount: number,
	active: boolean
): boolean
	if active or playerCount < Overhaul74Config.TITAN_WINDOW_MIN_PLAYERS then
		return false
	end
	return (now - lastEndAt) >= Overhaul74Config.TITAN_WINDOW_MIN_GAP_SEC
end

-- Assist: Mate K.O., Helfer schneidet innerhalb Fenster/Distanz
function Overhaul74Config.isValidAssist(secondsSinceKo: number, distance: number): boolean
	return secondsSinceKo >= 0
		and secondsSinceKo <= Overhaul74Config.ASSIST_WINDOW_SEC
		and distance <= Overhaul74Config.ASSIST_MAX_DISTANCE
end

return Overhaul74Config
