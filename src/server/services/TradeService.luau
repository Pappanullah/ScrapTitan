--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

type TradeOffer = {
	cash: number,
	coreIds: { [string]: boolean },
	locked: boolean,
}

type TradeSession = {
	p1: Player,
	p2: Player,
	offers: { [Player]: TradeOffer },
	countdown: number,
	token: number,
}

local TradeService = {}

local _activeTrades: { [Player]: TradeSession } = {}
local _pendingRequests: { [Player]: Player } = {} -- target -> requester
local _limiter = SecurityAudit.createLimiter("TradeAction", 6, 3)

local function _sendUpdateFor(player: Player, trade: TradeSession?): ()
	if not trade then
		Remotes.get("TradeUpdate"):FireClient(player, {
			active = false,
			partnerName = "",
			myCash = 0,
			myCoreIds = {},
			myLocked = false,
			theirCash = 0,
			theirCoreNames = {},
			theirLocked = false,
			countdown = 0,
			pendingFromUserId = if _pendingRequests[player]
				then _pendingRequests[player].UserId
				else nil,
			pendingFromName = if _pendingRequests[player]
				then _pendingRequests[player].DisplayName
				else nil,
		})
		return
	end

	local partner = if trade.p1 == player then trade.p2 else trade.p1
	local myOffer = trade.offers[player]
	local theirOffer = trade.offers[partner]

	local myIds: { string } = {}
	for cid, on in pairs(myOffer.coreIds) do
		if on then
			table.insert(myIds, cid)
		end
	end

	local theirNames: { string } = {}
	local partnerSession = PlayerDataService.get(partner)
	if partnerSession then
		for _, item in ipairs(partnerSession.carriedItems) do
			if item.isCore and theirOffer.coreIds[item.id] then
				table.insert(theirNames, item.name)
			end
		end
	end

	Remotes.get("TradeUpdate"):FireClient(player, {
		active = true,
		partnerName = partner.DisplayName,
		myCash = myOffer.cash,
		myCoreIds = myIds,
		myLocked = myOffer.locked,
		theirCash = theirOffer.cash,
		theirCoreNames = theirNames,
		theirLocked = theirOffer.locked,
		countdown = trade.countdown,
		pendingFromUserId = nil,
		pendingFromName = nil,
	})
end

local function _closeTrade(trade: TradeSession, reasonToast: string?): ()
	_activeTrades[trade.p1] = nil
	_activeTrades[trade.p2] = nil
	trade.token += 1
	_sendUpdateFor(trade.p1, nil)
	_sendUpdateFor(trade.p2, nil)
	if reasonToast then
		PlayerDataService.sendToast(trade.p1, reasonToast, Color3.fromRGB(255, 195, 85))
		PlayerDataService.sendToast(trade.p2, reasonToast, Color3.fromRGB(255, 195, 85))
	end
end

local function _executeAtomicSwap(trade: TradeSession): ()
	local p1, p2 = trade.p1, trade.p2
	if p1.Parent ~= Players or p2.Parent ~= Players then
		_closeTrade(trade, "Trade abgebrochen (Spieler hat verlassen).")
		return
	end

	local first, second = p1, p2
	if p2.UserId < p1.UserId then
		first, second = p2, p1
	end

	local swapped = false
	SecurityAudit.withTransferLock(first, function()
		SecurityAudit.withTransferLock(second, function()
			local s1 = PlayerDataService.get(p1)
			local s2 = PlayerDataService.get(p2)
			if not s1 or not s2 then
				return false
			end
			local o1 = trade.offers[p1]
			local o2 = trade.offers[p2]
			if s1.cash < o1.cash or s2.cash < o2.cash then
				return false
			end

			local cores1: { PlayerDataService.CarriedItem } = {}
			local cores2: { PlayerDataService.CarriedItem } = {}

			for i = #s1.carriedItems, 1, -1 do
				local item = s1.carriedItems[i]
				if item.isCore and o1.coreIds[item.id] then
					table.insert(cores1, item)
					table.remove(s1.carriedItems, i)
				end
			end
			for i = #s2.carriedItems, 1, -1 do
				local item = s2.carriedItems[i]
				if item.isCore and o2.coreIds[item.id] then
					table.insert(cores2, item)
					table.remove(s2.carriedItems, i)
				end
			end

			if o1.cash > 0 then
				PlayerDataService.spendCash(p1, o1.cash)
				PlayerDataService.addCash(p2, o1.cash)
			end
			if o2.cash > 0 then
				PlayerDataService.spendCash(p2, o2.cash)
				PlayerDataService.addCash(p1, o2.cash)
			end

			for _, c in ipairs(cores1) do
				table.insert(s2.carriedItems, c)
			end
			for _, c in ipairs(cores2) do
				table.insert(s1.carriedItems, c)
			end

			swapped = true
			return true
		end)
		return true
	end)

	_closeTrade(trade, nil)
	if swapped then
		CarryService.updateCarryVisuals(p1)
		CarryService.updateCarryVisuals(p2)
		CarryService.recalculateWalkSpeed(p1)
		CarryService.recalculateWalkSpeed(p2)
		DataService.savePlayer(p1)
		DataService.savePlayer(p2)
		PlayerDataService.sync(p1)
		PlayerDataService.sync(p2)
		PlayerDataService.sendToast(
			p1,
			"Trade erfolgreich abgeschlossen!",
			Color3.fromRGB(110, 255, 145)
		)
		PlayerDataService.sendToast(
			p2,
			"Trade erfolgreich abgeschlossen!",
			Color3.fromRGB(110, 255, 145)
		)
	else
		PlayerDataService.sendToast(
			p1,
			"Trade fehlgeschlagen (Cash/Items geändert).",
			Color3.fromRGB(255, 95, 95)
		)
		PlayerDataService.sendToast(
			p2,
			"Trade fehlgeschlagen (Cash/Items geändert).",
			Color3.fromRGB(255, 95, 95)
		)
	end
end

local function _resetLocksAndCountdown(trade: TradeSession): ()
	trade.offers[trade.p1].locked = false
	trade.offers[trade.p2].locked = false
	trade.countdown = 0
	trade.token += 1
end

local function _maybeStartCountdown(trade: TradeSession): ()
	if not trade.offers[trade.p1].locked or not trade.offers[trade.p2].locked then
		return
	end
	trade.token += 1
	local myToken = trade.token
	task.spawn(function()
		for sec = 3, 1, -1 do
			if trade.token ~= myToken or not _activeTrades[trade.p1] then
				return
			end
			trade.countdown = sec
			_sendUpdateFor(trade.p1, trade)
			_sendUpdateFor(trade.p2, trade)
			task.wait(1)
		end
		if trade.token == myToken and _activeTrades[trade.p1] then
			_executeAtomicSwap(trade)
		end
	end)
end

function TradeService.init(): ()
	Remotes.get("TradeAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, arg: unknown)
			if not FeatureFlags.TRADE then
				return
			end
			if not _limiter.consume(player) then
				return
			end
			if typeof(action) ~= "string" then
				SecurityAudit.logViolation(player, "TradeAction", "InvalidAction")
				return
			end

			if action == "Request" then
				if not SecurityAudit.isValidFiniteNumber(arg, 1, nil) then
					return
				end
				local target = Players:GetPlayerByUserId(math.floor(arg :: number))
				if
					not target
					or target == player
					or _activeTrades[target]
					or _activeTrades[player]
				then
					PlayerDataService.sendToast(
						player,
						"Spieler ist gerade beschäftigt!",
						Color3.fromRGB(255, 195, 85)
					)
					return
				end
				_pendingRequests[target] = player
				_sendUpdateFor(target, nil)
				PlayerDataService.sendToast(
					player,
					string.format("Trade-Anfrage an %s gesendet.", target.DisplayName),
					Color3.fromRGB(140, 225, 255)
				)
				PlayerDataService.sendToast(
					target,
					string.format("%s möchte mit dir traden!", player.DisplayName),
					Color3.fromRGB(140, 225, 255)
				)
			elseif action == "Accept" then
				local requester = _pendingRequests[player]
				_pendingRequests[player] = nil
				if
					not requester
					or requester.Parent ~= Players
					or _activeTrades[requester]
					or _activeTrades[player]
				then
					_sendUpdateFor(player, nil)
					return
				end
				local trade: TradeSession = {
					p1 = requester,
					p2 = player,
					offers = {
						[requester] = { cash = 0, coreIds = {}, locked = false },
						[player] = { cash = 0, coreIds = {}, locked = false },
					},
					countdown = 0,
					token = 1,
				}
				_activeTrades[requester] = trade
				_activeTrades[player] = trade
				_sendUpdateFor(requester, trade)
				_sendUpdateFor(player, trade)
			elseif action == "Decline" then
				_pendingRequests[player] = nil
				_sendUpdateFor(player, nil)
			elseif action == "Cancel" then
				local trade = _activeTrades[player]
				if trade then
					_closeTrade(trade, "Trade abgebrochen.")
				end
			elseif action == "SetCash" then
				local trade = _activeTrades[player]
				if not trade or not SecurityAudit.isValidFiniteNumber(arg, 0, nil) then
					return
				end
				local session = PlayerDataService.get(player)
				if not session then
					return
				end
				local amount = math.clamp(math.floor(arg :: number), 0, session.cash)
				_resetLocksAndCountdown(trade)
				trade.offers[player].cash = amount
				_sendUpdateFor(trade.p1, trade)
				_sendUpdateFor(trade.p2, trade)
			elseif action == "ToggleCore" then
				local trade = _activeTrades[player]
				if not trade or not SecurityAudit.isValidString(arg, 64) then
					return
				end
				local coreId = arg :: string
				local session = PlayerDataService.get(player)
				if not session then
					return
				end
				local ownsCore = false
				for _, item in ipairs(session.carriedItems) do
					if item.isCore and item.id == coreId then
						ownsCore = true
						break
					end
				end
				if not ownsCore then
					return
				end
				_resetLocksAndCountdown(trade)
				trade.offers[player].coreIds[coreId] = not trade.offers[player].coreIds[coreId]
				_sendUpdateFor(trade.p1, trade)
				_sendUpdateFor(trade.p2, trade)
			elseif action == "ToggleLock" then
				local trade = _activeTrades[player]
				if not trade then
					return
				end
				trade.offers[player].locked = not trade.offers[player].locked
				if not trade.offers[player].locked then
					trade.countdown = 0
					trade.token += 1
				end
				_sendUpdateFor(trade.p1, trade)
				_sendUpdateFor(trade.p2, trade)
				_maybeStartCountdown(trade)
			end
		end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
		_pendingRequests[player] = nil
		local trade = _activeTrades[player]
		if trade then
			_closeTrade(trade, "Trade abgebrochen (Spieler hat verlassen).")
		end
	end)
end

return TradeService
