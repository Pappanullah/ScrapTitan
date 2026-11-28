--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local TutorialService = {}
local _skipLimiter = SecurityAudit.createLimiter("SkipTutorial", 2, 0.5)

function TutorialService.checkCompletionReward(player: Player): ()
	local session = PlayerDataService.ensureSession(player)
	if session.profile.onboardingStep < 4 or session.profile.tutorialRewardClaimed then
		return
	end

	session.profile.tutorialRewardClaimed = true
	PlayerDataService.addCash(player, 100)
	AnalyticsService.logEconomySource(player, 100, "TutorialBonus", "StarterBonus")
	DataService.savePlayer(player)
	PlayerDataService.sync(player)
	Remotes.get("TutorialComplete"):FireClient(player)
	PlayerDataService.sendToast(
		player,
		"TUTORIAL ABGESCHLOSSEN! +$100 Starter-Bonus!",
		Color3.fromRGB(110, 255, 145)
	)
end

function TutorialService.init(): ()
	Remotes.get("SkipTutorial").OnServerEvent:Connect(function(player: Player)
		if not _skipLimiter.consume(player) then
			return
		end

		local session = PlayerDataService.ensureSession(player)
		if session.profile.onboardingStep >= 4 then
			return
		end

		session.profile.onboardingStep = 4
		session.profile.tutorialRewardClaimed = true
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(player, "Tutorial übersprungen.", Color3.fromRGB(190, 200, 215))
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_skipLimiter.clear(player)
	end)
end

return TutorialService
