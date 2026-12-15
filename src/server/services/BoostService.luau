--!strict
-- Weltausbau W6: gibt Beschleuniger und Wachstumspakete aus. Derselbe Weg fuer echte Quittungen
-- (MonetizationService) und fuer den Gratis-Test in Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BoostConfig = require(Shared:WaitForChild("config"):WaitForChild("BoostConfig"))
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local BoostService = {}

local _limiter = SecurityAudit.createLimiter("Boost", 8, 2)

function BoostService.send(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	local progress = session.profile.questProgress
	local now = os.time()
	local owned = {}
	for _, def in BoostConfig.GROWTH do
		owned[def.key] = progress[def.flag] == 1
	end
	Remotes.get("BoostState"):FireClient(player, {
		cash = BoostConfig.remaining(progress, "cash", now),
		cut = BoostConfig.remaining(progress, "cut", now),
		owned = owned,
		titans = session.profile.titanCount,
		perMinute = AnalyticsService.incomePerMinute(player),
	})
end

-- true = ausgegeben. Wer bezahlt hat, bekommt den Inhalt auch dann, wenn er ihn schon hatte.
function BoostService.grant(player: Player, key: string): boolean
	local session = PlayerDataService.get(player)
	local boost, growth = BoostConfig.find(key)
	if not session or not (boost or growth) then
		return false
	end
	local progress = session.profile.questProgress
	if boost then
		BoostConfig.extend(progress, boost.kind, boost.seconds, os.time())
		PlayerDataService.sendToast(
			player,
			string.format("★ Beschleuniger an: %s", boost.name),
			Color3.fromRGB(255, 215, 70)
		)
	elseif growth then
		progress[growth.flag] = 1
		PlayerDataService.addCash(player, growth.cash)
		for materialId, amount in growth.materials do
			PlayerDataService.addMaterial(player, materialId, amount)
		end
		PlayerDataService.sendToast(
			player,
			string.format("★ %s: +$%d und Material", growth.name, growth.cash),
			Color3.fromRGB(255, 215, 70)
		)
	end
	PlayerDataService.sync(player)
	BoostService.send(player)
	return true
end

-- Gratis-Test: nur in Studio und nur, solange es noch keine Artikel-Nummer gibt
local function _testBuy(player: Player, key: string): ()
	local product = Monetization.DEV_PRODUCTS[key]
	local session = PlayerDataService.get(player)
	local boost, growth = BoostConfig.find(key)
	if not product or product.id ~= 0 or not RunService:IsStudio() or not session then
		SecurityAudit.logViolation(player, "BoostAction", "TestBuyNotAllowed")
		return
	end
	if not (boost or growth) then
		return
	end
	if growth then
		local progress = session.profile.questProgress
		if progress[growth.flag] == 1 or session.profile.titanCount < growth.needTitans then
			return
		end
	end
	BoostService.grant(player, key)
	DataService.savePlayer(player)
end

function BoostService.init(): ()
	Remotes.get("BoostAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, key: unknown)
			if not _limiter.consume(player) then
				return
			end
			if action == "test_buy" and SecurityAudit.isValidString(key, 32) then
				_testBuy(player, key :: string)
			elseif action == "state" then
				BoostService.send(player)
			else
				SecurityAudit.logViolation(player, "BoostAction", "InvalidAction")
			end
		end)
	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return BoostService
