--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RobloxAnalytics = game:GetService("AnalyticsService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local AnalyticsService = {}

local _friendCounts: { [Player]: number } = {}
-- Overhaul 72: Freundschafts-Cache pro Paar (IsFriendsWith nur 1x je Paar/Session) + Join-Ankuendigung 1x je Paar
local _pairCache: { [string]: boolean } = {}
local _announcedPairs: { [string]: boolean } = {}

local function _pairKey(a: Player, b: Player): string
	local lo = math.min(a.UserId, b.UserId)
	local hi = math.max(a.UserId, b.UserId)
	return tostring(lo) .. ":" .. tostring(hi)
end

local function _areFriends(a: Player, b: Player): boolean
	local key = _pairKey(a, b)
	local cached = _pairCache[key]
	if cached ~= nil then
		return cached
	end
	local ok, isFriend = pcall(function()
		return a:IsFriendsWith(b.UserId)
	end)
	local result = ok and isFriend == true
	if ok then
		_pairCache[key] = result
	end
	return result
end

local function _sendFriendSync(player: Player, friendNames: { string }, isJoinEvent: boolean): ()
	local payload: Remotes.FriendCoopBonusPayload = {
		bonusPct = Overhaul72Config.computeFriendBonusPercent(#friendNames),
		friendNames = friendNames,
		isJoinEvent = isJoinEvent,
	}
	Remotes.get("FriendCoopBonusSync"):FireClient(player, payload)
end

function AnalyticsService.logFriendCoopJoin(player: Player, friendCount: number): ()
	pcall(function()
		RobloxAnalytics:LogCustomEvent(player, "FriendCoopJoin", friendCount)
	end)
end

local function _recalculateAllFriends(): ()
	local allPlayers = Players:GetPlayers()
	for _, p in ipairs(allPlayers) do
		local names: { string } = {}
		local newlyAnnounced = false
		for _, other in ipairs(allPlayers) do
			if other ~= p and _areFriends(p, other) then
				table.insert(names, other.DisplayName)
				local key = _pairKey(p, other)
				-- Pro Paar nur ein Banner; beide Seiten erhalten es bei erster Erkennung
				if not _announcedPairs[key] then
					newlyAnnounced = true
				end
			end
		end
		local previous = _friendCounts[p]
		_friendCounts[p] = #names
		if previous ~= #names or newlyAnnounced then
			_sendFriendSync(p, names, newlyAnnounced)
			if newlyAnnounced and #names > 0 then
				AnalyticsService.logFriendCoopJoin(p, #names)
				Remotes.get("ActionFeed"):FireClient(p, {
					text = string.format(
						"◆ TEAM-BONUS +%d%% — %s ist auf deinem Server!",
						Overhaul72Config.computeFriendBonusPercent(#names),
						names[#names]
					),
					color = Color3.fromRGB(110, 235, 150),
				})
			end
		end
	end
	-- Announce-Markierung erst nach beiden Seiten setzen
	for _, p in ipairs(allPlayers) do
		for _, other in ipairs(allPlayers) do
			if other ~= p and _areFriends(p, other) then
				_announcedPairs[_pairKey(p, other)] = true
			end
		end
	end
end

function AnalyticsService.getFriendBonusPercent(player: Player): number
	return Overhaul72Config.computeFriendBonusPercent(_friendCounts[player] or 0)
end

function AnalyticsService.getFriendMultiplier(player: Player): number
	return 1 + (AnalyticsService.getFriendBonusPercent(player) / 100)
end

function AnalyticsService.logOnboardingStep(
	player: Player,
	stepNumber: number,
	stepName: string
): ()
	local profile = DataService.getData(player)
	if not profile or profile.onboardingStep >= stepNumber then
		return
	end
	profile.onboardingStep = stepNumber

	pcall(function()
		RobloxAnalytics:LogOnboardingFunnelStepEvent(player, stepNumber, stepName)
	end)
end

type CashEvent = {
	flow: Enum.AnalyticsEconomyFlowType,
	amount: number,
	balance: number,
	kind: string,
	sku: string,
	labelled: boolean,
}

-- Roblox verwirft zu viele Einzelmeldungen still, deshalb wird gesammelt
local FLUSH_SECONDS = if RunService:IsStudio() then 15 else 60
local _events: { [Player]: { CashEvent } } = {}

local function _flush(player: Player): ()
	local events = _events[player]
	if not events then
		return
	end
	_events[player] = nil
	local sums: { [string]: CashEvent } = {}
	for _, event in events do
		local key = event.flow.Name .. "|" .. event.kind .. "|" .. event.sku
		local sum = sums[key]
		if sum then
			sum.amount += event.amount
			sum.balance = event.balance
		else
			sums[key] = event
		end
	end
	for _, sum in sums do
		if RunService:IsStudio() then
			-- Studio-Tests zaehlt Roblox nicht mit; die Zeile zeigt, was live gemeldet wuerde
			print(
				string.format(
					"[Analytics] %s %s/%s %d",
					sum.flow.Name,
					sum.kind,
					sum.sku,
					sum.amount
				)
			)
		end
		pcall(function()
			RobloxAnalytics:LogEconomyEvent(
				player,
				sum.flow,
				"Cash",
				math.floor(sum.amount),
				sum.balance,
				sum.kind,
				sum.sku
			)
		end)
	end
end

-- Einnahmen je Quelle seit dem letzten Zuruecksetzen (Dev-Konsole: Balance messen)
local _income: { [Player]: { since: number, sources: { [string]: number } } } = {}

function AnalyticsService.tallyIncome(player: Player, source: string, amount: number): ()
	local entry = _income[player]
	if not entry then
		entry = { since = os.clock(), sources = {} }
		_income[player] = entry
	end
	entry.sources[source] = (entry.sources[source] or 0) + amount
end

function AnalyticsService.resetIncome(player: Player?): ()
	if player then
		_income[player] = nil
	else
		table.clear(_income)
	end
end

local NOT_EARNED: { [string]: boolean } = {
	BoostService = true,
	MonetizationService = true,
	DevConsoleService = true,
}

-- Geld je Minute seit dem Beitritt (oder Zuruecksetzen); nil, wenn noch nichts verdient
function AnalyticsService.incomePerMinute(player: Player): number?
	local entry = _income[player]
	if not entry then
		return nil
	end
	local total = 0
	for source, amount in entry.sources do
		-- Gekauftes und Test-Geld sind kein Sammeln
		if not NOT_EARNED[source] then
			total += amount
		end
	end
	if total <= 0 then
		return nil
	end
	return math.floor(total / (math.max(60, os.clock() - entry.since) / 60))
end

function AnalyticsService.incomeReport(player: Player): string
	local entry = _income[player]
	if not entry then
		return "Noch keine Einnahmen seit dem Zuruecksetzen."
	end
	local minutes = math.max(1, os.clock() - entry.since) / 60
	local list = {}
	local total = 0
	for source, amount in entry.sources do
		table.insert(list, { source = source, amount = amount })
		total += amount
	end
	table.sort(list, function(a, b)
		return a.amount > b.amount
	end)
	local lines = {
		string.format("Gesamt $%d in %.1f min = $%d je Minute", total, minutes, total / minutes),
	}
	for i = 1, math.min(#list, 6) do
		table.insert(
			lines,
			string.format("%s: $%d je Minute", list[i].source, list[i].amount / minutes)
		)
	end
	return table.concat(lines, " | ")
end

-- jede Geldbewegung landet hier, damit keine Quelle vergessen werden kann
function AnalyticsService.recordCash(
	player: Player,
	flow: Enum.AnalyticsEconomyFlowType,
	amount: number,
	balance: number,
	source: string
): ()
	if amount <= 0 then
		return
	end
	if flow == Enum.AnalyticsEconomyFlowType.Source then
		AnalyticsService.tallyIncome(player, source, amount)
	end
	local events = _events[player] or {}
	_events[player] = events
	table.insert(events, {
		flow = flow,
		amount = amount,
		balance = balance,
		kind = "Gameplay",
		sku = source,
		labelled = false,
	})
end

-- benennt die zuletzt gebuchte Bewegung genauer (z. B. welcher Ausbau gekauft wurde)
local function _label(
	player: Player,
	flow: Enum.AnalyticsEconomyFlowType,
	kind: string,
	sku: string
): ()
	local events = _events[player]
	if not events then
		return
	end
	for index = #events, 1, -1 do
		local event = events[index]
		if event.flow == flow and not event.labelled then
			event.kind, event.sku, event.labelled = kind, sku, true
			return
		end
	end
end

function AnalyticsService.logEconomySource(
	player: Player,
	_amount: number,
	transactionType: string,
	itemSku: string
): ()
	_label(player, Enum.AnalyticsEconomyFlowType.Source, transactionType, itemSku)
end

function AnalyticsService.logEconomySink(
	player: Player,
	_amount: number,
	transactionType: string,
	itemSku: string
): ()
	_label(player, Enum.AnalyticsEconomyFlowType.Sink, transactionType, itemSku)
end

function AnalyticsService.init(): ()
	Players.PlayerAdded:Connect(function(player: Player)
		task.defer(function()
			_recalculateAllFriends()
			AnalyticsService.logOnboardingStep(player, 1, "JoinedGame")
		end)
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("AnalyticsService", function()
				task.wait(FLUSH_SECONDS)
				for player in _events do
					_flush(player)
				end
			end)
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_flush(player)
		_friendCounts[player] = nil
		_income[player] = nil
		local idStr = tostring(player.UserId)
		for key in pairs(_pairCache) do
			local lo, hi = string.match(key, "^(%d+):(%d+)$")
			if lo == idStr or hi == idStr then
				_pairCache[key] = nil
				_announcedPairs[key] = nil
			end
		end
		task.defer(_recalculateAllFriends)
	end)

	task.defer(_recalculateAllFriends)
end

return AnalyticsService
