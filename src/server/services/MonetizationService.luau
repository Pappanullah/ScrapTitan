--!strict

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Overhaul73Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul73Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local BoostService = require(script.Parent:WaitForChild("BoostService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local MonetizationService = {}

local _rng = Random.new()
local _serverEventUntil = 0
local _pendingGiftTarget: { [Player]: number } = {}
local _codeLimiter = SecurityAudit.createLimiter("RedeemCode", 3, 0.5)
local _giftLimiter = SecurityAudit.createLimiter("SetGiftTarget", 4, 2)

local function _activateServerEvent(triggeredBy: string): ()
	_serverEventUntil = os.clock() + Monetization.SERVER_EVENT_DURATION_SEC
	Remotes.get("ServerEventBanner"):FireAllClients({
		active = true,
		triggeredBy = triggeredBy,
		remainingSeconds = Monetization.SERVER_EVENT_DURATION_SEC,
	})
	for _, p in ipairs(Players:GetPlayers()) do
		PlayerDataService.sendToast(
			p,
			string.format("★ %s startet Doppel-Glück! (15 Min)", triggeredBy),
			Color3.fromRGB(255, 215, 65)
		)
		PlayerDataService.sync(p)
	end
end

local function _loadPlayerPoliciesAndPasses(player: Player): ()
	local session = PlayerDataService.ensureSession(player)

	-- Pflicht-Check gemäß Roblox ToS für Paid Random Items
	local okPolicy, policyInfo = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if okPolicy and type(policyInfo) == "table" then
		session.arePaidRandomItemsRestricted = policyInfo.ArePaidRandomItemsRestricted == true
	else
		session.arePaidRandomItemsRestricted = true
	end

	-- Gamepasses abgleichen (IDs > 0)
	for passKey, def in pairs(Monetization.GAMEPASSES) do
		if def.id > 0 and not session.profile.ownedPasses[passKey] then
			local okPass, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, def.id)
			end)
			if okPass and owns then
				session.profile.ownedPasses[passKey] = true
			end
		end
	end

	PlayerDataService.sync(player)

	-- Starter-Pack Angebot nach 5 Minuten. Ohne Artikel-Nummer nur als Vorschau in Studio:
	-- echte Spieler bekommen nie einen Kaufknopf, der nichts tut.
	local offerable = Monetization.DEV_PRODUCTS.StarterPack.id > 0 or RunService:IsStudio()
	if offerable and not session.profile.starterPackClaimed then
		task.delay(Monetization.STARTER_PACK_DELAY_SEC, function()
			if player.Parent == Players and not session.profile.starterPackClaimed then
				Remotes.get("StarterPackOffer"):FireClient(player)
			end
		end)
	end
end

local function _processReceipt(receiptInfo: { [string]: any }): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local session = PlayerDataService.ensureSession(player)
	local purchaseId = tostring(receiptInfo.PurchaseId)
	if session.profile.processedReceipts[purchaseId] then
		-- schon gutgeschrieben: erst bestaetigen, wenn es auch gespeichert ist
		return if DataService.savePlayerNow(player)
			then Enum.ProductPurchaseDecision.PurchaseGranted
			else Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- Ohne gelesenen Spielstand waere der Kauf nach dem Verlassen weg: spaeter erneut
	if not DataService.canPersist(player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local productDef = Monetization.findProductById(receiptInfo.ProductId)
	if not productDef then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local key = productDef.key
	if key == "StarterPack" then
		session.profile.starterPackClaimed = true
		-- fester Inhalt: Zufallsartikel sind in manchen Laendern gesperrt
		PlayerDataService.addCash(player, Monetization.STARTER_PACK_CASH)
		PlayerDataService.sendToast(
			player,
			string.format("★ Starterpaket: +$%d", Monetization.STARTER_PACK_CASH),
			Color3.fromRGB(255, 215, 70)
		)
	elseif string.sub(key, 1, 5) == "Boost" or string.sub(key, 1, 6) == "Growth" then
		if not BoostService.grant(player, key) then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
	elseif key == "ServerWideEvent" then
		_activateServerEvent(player.DisplayName)
	elseif key == "EmergencySaveLoot" then
		local lostAttr = player:GetAttribute("KoLastLossCash")
		local lostAt = player:GetAttribute("KoLastLossAt")
		local refund = 150
		if
			type(lostAttr) == "number"
			and type(lostAt) == "number"
			and (os.time() - lostAt) <= Overhaul73Config.REFUND_TTL_SEC
		then
			refund = math.max(refund, Overhaul73Config.computeRefund(lostAttr))
			player:SetAttribute("KoLastLossCash", nil)
			player:SetAttribute("KoLastLossAt", nil)
		end
		PlayerDataService.addCash(player, refund)
		PlayerDataService.sendToast(
			player,
			string.format("Rettungs-Beute erhalten (+$%d)!", refund),
			Color3.fromRGB(110, 255, 145)
		)
	elseif productDef.grantsPass then
		-- nur Geschenk-Produkte gehen an andere; ein altes Ziel lenkt normale Kaeufe nicht um
		local isGift = string.sub(key, 1, 5) == "Gift_"
		local targetUserId = if isGift then _pendingGiftTarget[player] else nil
		local recipient = player
		if targetUserId then
			local target = Players:GetPlayerByUserId(targetUserId)
			if not target or not DataService.canPersist(target) then
				PlayerDataService.sendToast(
					player,
					"Empfänger ist nicht mehr da. Wähle jemand anderen.",
					Color3.fromRGB(255, 190, 90)
				)
				return Enum.ProductPurchaseDecision.NotProcessedYet
			end
			recipient = target
		end
		local recipientSession = PlayerDataService.ensureSession(recipient)
		recipientSession.profile.ownedPasses[productDef.grantsPass] = true
		if isGift then
			_pendingGiftTarget[player] = nil
		end
		PlayerDataService.sync(recipient)
		if recipient ~= player and not DataService.savePlayerNow(recipient) then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		for _, p in ipairs(if isGift then Players:GetPlayers() else {}) do
			PlayerDataService.sendToast(
				p,
				string.format(
					"GIFT! %s hat %s an %s verschenkt!",
					player.DisplayName,
					productDef.grantsPass,
					recipient.DisplayName
				),
				Color3.fromRGB(255, 215, 70)
			)
		end
	end

	session.profile.processedReceipts[purchaseId] = true
	PlayerDataService.sync(player)
	if not DataService.savePlayerNow(player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function MonetizationService.init(): ()
	PlayerDataService.setServerEventProvider(function(): number
		return _serverEventUntil
	end)

	MarketplaceService.ProcessReceipt = _processReceipt

	-- Gamepass sofort freischalten; das Signal ist faelschbar, darum Besitz nachpruefen
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(
		function(player: Player, passId: number, purchased: boolean)
			if not purchased then
				return
			end
			for passKey, def in pairs(Monetization.GAMEPASSES) do
				if def.id > 0 and def.id == passId then
					local ok, owns = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
					end)
					if ok and owns and player.Parent == Players then
						local session = PlayerDataService.ensureSession(player)
						session.profile.ownedPasses[passKey] = true
						PlayerDataService.sync(player)
					end
				end
			end
		end
	)

	Remotes.get("RedeemCode").OnServerEvent:Connect(function(player: Player, rawCode: unknown)
		if not _codeLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isValidString(rawCode, 32) then
			SecurityAudit.logViolation(player, "RedeemCode", "InvalidCodeString")
			return
		end

		local code = string.upper(string.gsub(rawCode :: string, "%s+", ""))
		local rewardCash = Monetization.PROMO_CODES[code]
		if not rewardCash then
			PlayerDataService.sendToast(player, "Ungültiger Code!", Color3.fromRGB(255, 100, 100))
			return
		end

		local session = PlayerDataService.ensureSession(player)
		if session.profile.redeemedCodes[code] then
			PlayerDataService.sendToast(
				player,
				"Code bereits eingelöst!",
				Color3.fromRGB(255, 195, 85)
			)
			return
		end

		session.profile.redeemedCodes[code] = true
		PlayerDataService.addCash(player, rewardCash)
		AnalyticsService.logEconomySource(player, rewardCash, "PromoCode", code)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("Code %s eingelöst: +$%d!", code, rewardCash),
			Color3.fromRGB(100, 255, 140)
		)
	end)

	Remotes.get("SetGiftTarget").OnServerEvent
		:Connect(function(player: Player, targetUserId: unknown)
			if not _giftLimiter.consume(player) then
				return
			end
			if not SecurityAudit.isValidFiniteNumber(targetUserId, 1, nil) then
				SecurityAudit.logViolation(player, "SetGiftTarget", "InvalidUserId")
				return
			end
			local target = Players:GetPlayerByUserId(math.floor(targetUserId :: number))
			if target then
				_pendingGiftTarget[player] = target.UserId
			end
		end)

	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(_loadPlayerPoliciesAndPasses, player)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(_loadPlayerPoliciesAndPasses, player)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_pendingGiftTarget[player] = nil
		_codeLimiter.clear(player)
		_giftLimiter.clear(player)
	end)
end

return MonetizationService
