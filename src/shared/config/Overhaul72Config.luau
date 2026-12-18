--!strict

-- Overhaul 72: Single Source of Truth fuer Catapult, Titan-Kanone, Friend-Co-op,
-- Drohnen-Haul, Pitch-Randomisierung und Perf-Audit-Whitelist.

local Overhaul72Config = {}

-- Pillar 1: Hub-to-Pit Launch Catapult (Hub-Rand Y=31, Ziel Pit-Boden)
Overhaul72Config.CATAPULT_PAD_POS = Vector3.new(-30, 31, -152)
Overhaul72Config.CATAPULT_TARGET_POS = Vector3.new(-20, 3, -45)
Overhaul72Config.CATAPULT_COOLDOWN_SEC = 3.0
Overhaul72Config.CATAPULT_FLIGHT_TIME_SEC = 1.5
Overhaul72Config.CATAPULT_LAUNCH_ATTR_SEC = 2.5
Overhaul72Config.CATAPULT_MAX_DISTANCE = 16
Overhaul72Config.CATAPULT_FOV_KICK = 12

-- Pillar 2: Dropped Titan-Cannon
Overhaul72Config.CANNON_BUFF_SEC = 15
Overhaul72Config.CANNON_DROP_LIFETIME_SEC = 25
Overhaul72Config.CANNON_DAMAGE_MULT = 1.75
Overhaul72Config.CANNON_PICKUP_DISTANCE = 16

-- Pillar 3: Companion-Haul & Friend-Co-op
Overhaul72Config.FRIEND_FIRST_BONUS_PCT = 15
Overhaul72Config.FRIEND_EXTRA_BONUS_PCT = 5
Overhaul72Config.FRIEND_BONUS_CAP_PCT = 40
Overhaul72Config.DRONE_CARRY_BONUS_PER_TIER = 0.10
Overhaul72Config.DRONE_CARRY_BONUS_CAP = 0.40
Overhaul72Config.DRONE_AUTO_BANK_PCT = 0.10
Overhaul72Config.DRONE_AUTO_BANK_COOLDOWN_SEC = 20

-- Pillar 4: K.O.-Offer
Overhaul72Config.KO_OFFER_COOLDOWN_SEC = 60
Overhaul72Config.KO_OFFER_TTL_SEC = 90

-- Pillar 5: Pitch-Randomisierung
Overhaul72Config.PITCH_MIN = 0.92
Overhaul72Config.PITCH_MAX = 1.08

-- Pillar 6: Perf-Audit (nur reine Deko-Praefixe; interaktive Teile sind ausgeschlossen)
Overhaul72Config.AUDIT_DECO_PREFIXES = table.freeze({
	"ArenaSkyCraneBoom_",
	"TitanCoolingTower_",
	"BazaarNeonSignBanner_",
	"DockScrapConveyorChute_",
	"PitAerialRingPylon_",
	"ArenaStatusPylon_",
	"BazaarCanopy_",
	-- Weltausbau / Schrotthafen Deko-Modelle
	"Schrotthafen",
	"ScrapIsland",
	"Giesserei",
	"Hafen",
	"ScrapDecor",
	"IslandDecor",
	"Tree",
	"Rock",
	"Crane",
	"Barrel",
	"Crate",
})
Overhaul72Config.AUDIT_TOP_N = 10

local _lastPitchFactor = 1.0

-- Anti-Repeat (O73): neuer Faktor weicht mindestens 0.015 vom letzten ab.
function Overhaul72Config.randomPitch(base: number?): number
	local range = Overhaul72Config.PITCH_MAX - Overhaul72Config.PITCH_MIN
	local factor = Overhaul72Config.PITCH_MIN + math.random() * range
	for _ = 1, 4 do
		if math.abs(factor - _lastPitchFactor) >= 0.015 then
			break
		end
		factor = Overhaul72Config.PITCH_MIN + math.random() * range
	end
	_lastPitchFactor = factor
	return (base or 1.0) * factor
end

function Overhaul72Config.computeFriendBonusPercent(friendCount: number): number
	if friendCount <= 0 then
		return 0
	end
	local pct = Overhaul72Config.FRIEND_FIRST_BONUS_PCT
		+ (friendCount - 1) * Overhaul72Config.FRIEND_EXTRA_BONUS_PCT
	return math.min(Overhaul72Config.FRIEND_BONUS_CAP_PCT, pct)
end

function Overhaul72Config.computeDroneCarryMult(tier: number): number
	local bonus = math.clamp(
		math.max(1, tier) * Overhaul72Config.DRONE_CARRY_BONUS_PER_TIER,
		0,
		Overhaul72Config.DRONE_CARRY_BONUS_CAP
	)
	return 1 + bonus
end

-- Ballistische Startgeschwindigkeit: trifft target nach flightTime Sekunden.
function Overhaul72Config.computeLaunchVelocity(
	origin: Vector3,
	target: Vector3,
	flightTime: number,
	gravity: number
): Vector3
	local t = math.max(0.2, flightTime)
	local delta = target - origin
	return Vector3.new(delta.X / t, (delta.Y + 0.5 * gravity * t * t) / t, delta.Z / t)
end

return Overhaul72Config
