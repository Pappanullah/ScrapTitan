--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local QuestRotation = require(script.Parent:WaitForChild("QuestRotation"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local QuestService = {}
local _claimLimiter = SecurityAudit.createLimiter("ClaimQuest", 4, 2)

function QuestService.recordProgress(
	player: Player,
	questId: GadgetConfig.QuestId,
	delta: number
): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	QuestRotation.refresh(session.profile)
	local def = GadgetConfig.QUESTS[questId]
	local prev = session.profile.questProgress[questId] or 0
	if prev >= def.target then
		return
	end

	local nextVal = math.min(def.target, prev + delta)
	session.profile.questProgress[questId] = nextVal
	if nextVal >= def.target then
		PlayerDataService.sendToast(
			player,
			string.format("QUEST FERTIG: %s (+$%d abholen!)", def.displayName, def.rewardCash),
			Color3.fromRGB(110, 255, 145)
		)
	end
	PlayerDataService.sync(player)
end

function QuestService.recordAlarmSurvivedAll(): ()
	for _, player in ipairs(Players:GetPlayers()) do
		local alive = SecurityAudit.isAlive(player)
		if alive then
			QuestService.recordProgress(player, "SurviveAlarm1", 1)
		end
	end
end

function QuestService.init(): ()
	Remotes.get("ClaimQuest").OnServerEvent:Connect(function(player: Player, questId: unknown)
		if not _claimLimiter.consume(player) then
			return
		end
		if typeof(questId) ~= "string" or not GadgetConfig.isValidQuestId(questId) then
			SecurityAudit.logViolation(player, "ClaimQuest", "InvalidQuestId")
			return
		end

		local typedId = questId :: GadgetConfig.QuestId
		local session = PlayerDataService.get(player)
		if not session then
			return
		end

		QuestRotation.refresh(session.profile)
		if session.profile.questClaimed[typedId] then
			return
		end

		local def = GadgetConfig.QUESTS[typedId]
		local progress = session.profile.questProgress[typedId] or 0
		if progress < def.target then
			PlayerDataService.sendToast(
				player,
				"Quest noch nicht abgeschlossen!",
				Color3.fromRGB(255, 195, 85)
			)
			return
		end

		session.profile.questClaimed[typedId] = true
		PlayerDataService.addCash(player, def.rewardCash)
		local points = def.skillPoints or 1
		PlayerDataService.addSkillPoints(player, points)
		PlayerDataService.addSeasonXp(player, 45)
		AnalyticsService.logEconomySource(player, def.rewardCash, "QuestReward", typedId)
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("Quest-Belohnung: +$%d & +%d Skill-Punkt!", def.rewardCash, points),
			Color3.fromRGB(100, 255, 145)
		)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_claimLimiter.clear(player)
	end)
end

return QuestService
