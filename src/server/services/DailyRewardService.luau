--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewardConfig = require(Shared:WaitForChild("config"):WaitForChild("DailyRewardConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local DockService = require(script.Parent:WaitForChild("DockService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local DailyRewardService = {}
local _claimLimiter = SecurityAudit.createLimiter("ClaimDailyReward", 3, 0.5)

function DailyRewardService.init(): ()
	Remotes.get("ClaimDailyReward").OnServerEvent:Connect(function(player: Player)
		if not _claimLimiter.consume(player) then
			return
		end

		local session = PlayerDataService.ensureSession(player)
		local today = math.floor(os.time() / 86400)
		local lastDay = session.profile.lastDailyClaimDay or 0

		if lastDay >= today then
			PlayerDataService.sendToast(player, "Heute schon geholt!", Color3.fromRGB(255, 200, 90))
			return
		end

		local streak = session.profile.dailyStreak or 0
		local nextDay = if lastDay == today - 1 then ((streak % 7) + 1) else 1
		local def = DailyRewardConfig.DAYS[nextDay]
		if not def then
			return
		end

		session.profile.lastDailyClaimDay = today
		session.profile.dailyStreak = nextDay

		local paidCash = 0
		if def.kind == "Cash" then
			-- mit Serien-Bonus (ab Tag 3 +15 %, ab 5 +30 %, Tag 7 +50 %)
			paidCash = DailyRewardConfig.getEffectiveCashReward(nextDay, nextDay)
			PlayerDataService.addCash(player, paidCash)
			PlayerDataService.sendToast(
				player,
				string.format("★ Geschenk! +$%d", paidCash),
				Color3.fromRGB(120, 230, 120)
			)
			AnalyticsService.logEconomySource(
				player,
				paidCash,
				"DailyReward",
				"Day" .. tostring(nextDay)
			)
		elseif def.kind == "FreeSpins" then
			session.profile.freeSpins = (session.profile.freeSpins or 0) + def.amount
		elseif def.kind == "Core" then
			local streakCore: Remotes.CarriedItem = {
				id = HttpService:GenerateGUID(false),
				name = "[ÜBERLADEN] Streak-Kern",
				value = 540,
				weight = 16,
				isCore = true,
				passiveCashPerSec = 18,
				mutationId = "Overcharged",
				mutationColor = Color3.fromRGB(0, 240, 255),
			}
			-- direkt ins Dock (wird gespeichert); nur wenn alles voll ist, auf den Ruecken
			if not DockService.storeCore(player, streakCore) then
				table.insert(session.carriedItems, streakCore)
				CarryService.updateCarryVisuals(player)
				CarryService.recalculateWalkSpeed(player)
			end
			session.profile.discoveredIndex["StreakCore_Day7"] = true
		end

		PlayerDataService.sync(player)
		DataService.savePlayer(player)
		PlayerDataService.sendToast(
			player,
			if paidCash > def.amount
				then string.format("Tag %d: +$%d (Serien-Bonus!)", nextDay, paidCash)
				else string.format("Tag %d: %s erhalten!", nextDay, def.title),
			def.color
		)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_claimLimiter.clear(player)
	end)
end

return DailyRewardService
