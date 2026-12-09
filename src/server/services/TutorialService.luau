--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local OnboardingConfig = require(Shared:WaitForChild("config"):WaitForChild("OnboardingConfig"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local TutorialService = {}
local _skipLimiter = SecurityAudit.createLimiter("SkipTutorial", 2, 0.5)

function TutorialService.syncStepAttributes(player: Player): ()
	local session = PlayerDataService.ensureSession(player)
	local spec = OnboardingConfig.getStepSpec(session.profile.onboardingStep or 1)
	player:SetAttribute("FtueStepIndex", spec.step)
	player:SetAttribute("FtueStepLabel", spec.label)
end

function TutorialService.simulateForTest(player: Player): boolean
	local prevIndex = player:GetAttribute("FtueStepIndex")
	local prevLabel = player:GetAttribute("FtueStepLabel")
	local ok = true
	for step = 1, #OnboardingConfig.FTUE_STEPS do
		local spec = OnboardingConfig.getStepSpec(step)
		if spec.step ~= step or spec.label == "" or spec.rewardCash <= 0 then
			ok = false
		end
		player:SetAttribute("FtueStepIndex", spec.step)
		player:SetAttribute("FtueStepLabel", spec.label)
		if player:GetAttribute("FtueStepIndex") ~= step then
			ok = false
		end
	end
	player:SetAttribute("FtueStepIndex", prevIndex)
	player:SetAttribute("FtueStepLabel", prevLabel)
	return ok
end

function TutorialService.checkCompletionReward(player: Player): ()
	local session = PlayerDataService.ensureSession(player)
	if session.profile.onboardingStep < 4 or session.profile.tutorialRewardClaimed then
		return
	end

	session.profile.tutorialRewardClaimed = true
	local bonus = OnboardingConfig.STARTER_COMPLETION_BONUS
	PlayerDataService.addCash(player, bonus)
	AnalyticsService.logEconomySource(player, bonus, "TutorialBonus", "StarterBonus")
	DataService.savePlayer(player)
	PlayerDataService.sync(player)
	player:SetAttribute("TutorialComplete", true)
	player:SetAttribute("FtueStepLabel", "✓ ONBOARDING ABGESCHLOSSEN")
	Remotes.get("TutorialComplete"):FireClient(player)
	PlayerDataService.sendToast(
		player,
		"✓ TUTORIAL ABGESCHLOSSEN! +$150 Starter-Bonus!",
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
		player:SetAttribute("TutorialSkipped", true)
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			"Tutorial übersprungen.",
			Color3.fromRGB(190, 200, 215)
		)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_skipLimiter.clear(player)
	end)
end

return TutorialService
