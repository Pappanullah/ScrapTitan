--!strict
-- CUT_V2: die Regeln des Zerlegens. Alles entscheidet der Server: Schwachstelle, Hitze,
-- Kombo und kritische Treffer. Der Client meldet nur, worauf er zielt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local RULES = TitanConfig.CUT_V2

local CutRulesService = {}

type PlayerCut = {
	heat: number,
	heatAt: number,
	jamUntil: number,
	combo: number,
	comboUntil: number,
}

type Spot = {
	active: number,
	previous: number,
	switchedAt: number,
	hits: number,
	weakHits: number,
}

export type Roll = {
	part: BasePart,
	mult: number,
	weakHit: boolean,
	crit: boolean,
	gold: boolean,
	combo: number,
}

export type Outcome = {
	heat: number,
	jamRemaining: number,
}

local _players: { [Player]: PlayerCut } = {}
local _spots: { [BasePart]: Spot } = setmetatable({}, { __mode = "k" }) :: any
local _rng = Random.new()

local function _state(player: Player): PlayerCut
	local state = _players[player]
	if not state then
		state = { heat = 0, heatAt = 0, jamUntil = 0, combo = 0, comboUntil = 0 }
		_players[player] = state
	end
	return state :: PlayerCut
end

-- Hitze kuehlt linear ab; gerechnet wird erst, wenn jemand fragt.
local function _heatNow(state: PlayerCut, now: number): number
	return math.max(0, state.heat - RULES.HEAT_COOL_PER_SEC * math.max(0, now - state.heatAt))
end

local function _hasSpots(part: BasePart): boolean
	return part:GetAttribute("IsBreakGroup") == true
		or (part:GetAttribute("IsTitanCore") == true and part:GetAttribute("CoreLocked") ~= true)
end

local function _spot(part: BasePart): Spot
	local spot = _spots[part]
	if not spot then
		spot = { active = 1, previous = 1, switchedAt = 0, hits = 0, weakHits = 0 }
		_spots[part] = spot
		part:SetAttribute("CutSpot", 1)
	end
	return spot :: Spot
end

function CutRulesService.isJammed(player: Player): boolean
	local state = _players[player]
	return state ~= nil and os.clock() < state.jamUntil
end

-- aimSpot kommt ungeprueft vom Client.
function CutRulesService.roll(
	player: Player,
	part: BasePart,
	aimSpot: unknown,
	critBonus: number
): Roll
	local now = os.clock()
	local state = _state(player)

	local weakHit = false
	if _hasSpots(part) then
		local spot = _spot(part)
		if type(aimSpot) == "number" then
			weakHit = aimSpot == spot.active
				or (aimSpot == spot.previous and now - spot.switchedAt <= RULES.SPOT_GRACE)
		end
	end

	local combo = if now <= state.comboUntil then math.min(RULES.COMBO_MAX, state.combo + 1) else 1
	local heat = _heatNow(state, now)
	local gold = heat >= RULES.GOLD_MIN and heat <= RULES.GOLD_MAX
	local crit = _rng:NextNumber() < RULES.CRIT_CHANCE + critBonus

	local mult = 1 + (combo - 1) * RULES.COMBO_DAMAGE_STEP
	if weakHit then
		mult *= RULES.WEAKSPOT_MULT
	end
	if gold then
		mult *= RULES.GOLD_MULT
	end
	if crit then
		mult *= RULES.CRIT_MULT
	end

	return {
		part = part,
		mult = mult,
		weakHit = weakHit,
		crit = crit,
		gold = gold,
		combo = combo,
	}
end

local function _advanceSpot(part: BasePart, weakHit: boolean, now: number): ()
	local spot = _spot(part)
	spot.hits += 1
	if weakHit then
		spot.weakHits += 1
	end
	if spot.weakHits < RULES.SPOT_WEAK_HITS and spot.hits < RULES.SPOT_MAX_HITS then
		return
	end
	local count = TitanConfig.getWeakSpotCount(part.Size)
	spot.previous = spot.active
	-- immer ein anderer Punkt als bisher
	spot.active = (spot.active - 1 + _rng:NextInteger(1, count - 1)) % count + 1
	spot.switchedAt = now
	spot.hits = 0
	spot.weakHits = 0
	part:SetAttribute("CutSpot", spot.active)
end

-- Nur fuer angenommene Treffer aufrufen.
function CutRulesService.commit(player: Player, roll: Roll, detached: boolean): Outcome
	local now = os.clock()
	local state = _state(player)
	state.combo = roll.combo
	state.comboUntil = now + RULES.COMBO_WINDOW

	local heat = math.min(100, _heatNow(state, now) + RULES.HEAT_PER_HIT)
	local jamRemaining = 0
	if heat >= 100 then
		jamRemaining = RULES.JAM_SECONDS
		state.jamUntil = now + jamRemaining
		state.heat = RULES.HEAT_AFTER_JAM
		state.heatAt = state.jamUntil
	else
		state.heat = heat
		state.heatAt = now
	end

	if not detached and _hasSpots(roll.part) then
		_advanceSpot(roll.part, roll.weakHit, now)
	end

	return { heat = heat, jamRemaining = jamRemaining }
end

function CutRulesService.clear(player: Player): ()
	_players[player] = nil
end

-- sonst bleibt fuer jeden gegangenen Spieler ein Eintrag liegen
game:GetService("Players").PlayerRemoving:Connect(CutRulesService.clear)

return CutRulesService
