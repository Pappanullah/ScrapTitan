--!strict

local Players = game:GetService("Players")
local RobloxAnalytics = game:GetService("AnalyticsService")

local DataService = require(script.Parent:WaitForChild("DataService"))

local AnalyticsService = {}

local _friendCounts: { [Player]: number } = {}
local MAX_FRIEND_BONUS_COUNT = 4 -- max +40%

local function _recalculateAllFriends(): ()
	local allPlayers = Players:GetPlayers()
	for _, p in ipairs(allPlayers) do
		local count = 0
		for _, other in ipairs(allPlayers) do
			if other ~= p then
				local ok, isFriend = pcall(function()
					return p:IsFriendsWith(other.UserId)
				end)
				if ok and isFriend then
					count += 1
				end
			end
		end
		_friendCounts[p] = math.min(MAX_FRIEND_BONUS_COUNT, count)
	end
end

function AnalyticsService.getFriendBonusPercent(player: Player): number
	return (_friendCounts[player] or 0) * 10
end

function AnalyticsService.getFriendMultiplier(player: Player): number
	return 1 + (AnalyticsService.getFriendBonusPercent(player) / 100)
end

function AnalyticsService.logOnboardingStep(player: Player, stepNumber: number, stepName: string): ()
	local profile = DataService.getData(player)
	if not profile or profile.onboardingStep >= stepNumber then
		return
	end
	profile.onboardingStep = stepNumber

	pcall(function()
		RobloxAnalytics:LogOnboardingFunnelStepEvent(player, stepNumber, stepName)
	end)
end

function AnalyticsService.logEconomySource(player: Player, amount: number, transactionType: string, itemSku: string): ()
	if amount <= 0 then
		return
	end
	local profile = DataService.getData(player)
	local endingBalance = if profile then profile.cash else 0
	pcall(function()
		RobloxAnalytics:LogEconomyEvent(
			player,
			Enum.AnalyticsEconomyFlowType.Source,
			"Cash",
			math.floor(amount),
			endingBalance,
			transactionType,
			itemSku
		)
	end)
end

function AnalyticsService.logEconomySink(player: Player, amount: number, transactionType: string, itemSku: string): ()
	if amount <= 0 then
		return
	end
	local profile = DataService.getData(player)
	local endingBalance = if profile then profile.cash else 0
	pcall(function()
		RobloxAnalytics:LogEconomyEvent(
			player,
			Enum.AnalyticsEconomyFlowType.Sink,
			"Cash",
			math.floor(amount),
			endingBalance,
			transactionType,
			itemSku
		)
	end)
end

function AnalyticsService.init(): ()
	Players.PlayerAdded:Connect(function(player: Player)
		task.defer(function()
			_recalculateAllFriends()
			AnalyticsService.logOnboardingStep(player, 1, "JoinedGame")
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_friendCounts[player] = nil
		task.defer(_recalculateAllFriends)
	end)

	task.defer(_recalculateAllFriends)
end

return AnalyticsService
