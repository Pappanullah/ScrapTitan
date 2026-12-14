--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkillTreeConfig = require(Shared:WaitForChild("config"):WaitForChild("SkillTreeConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local SkillTreeService = {}
local _unlockLimiter = SecurityAudit.createLimiter("UnlockSkill", 5, 2)
local _respecLimiter = SecurityAudit.createLimiter("RespecSkills", 2, 0.5)
local _onBonusSocketChanged: ((Player) -> ())? = nil

function SkillTreeService.setBonusSocketCallback(fn: (Player) -> ()): ()
	_onBonusSocketChanged = fn
end

function SkillTreeService.init(): ()
	Remotes.get("UnlockSkill").OnServerEvent:Connect(function(player: Player, skillId: unknown)
		if not _unlockLimiter.consume(player) then
			return
		end
		if type(skillId) ~= "string" or not SkillTreeConfig.isValidSkillId(skillId) then
			SecurityAudit.logViolation(player, "UnlockSkill", "Ungueltige Skill-ID")
			return
		end

		local node = SkillTreeConfig.getNode(skillId)
		if not node then
			return
		end

		local session = PlayerDataService.ensureSession(player)
		if session.profile.unlockedSkills[skillId] then
			PlayerDataService.sendToast(
				player,
				"Skill bereits freigeschaltet.",
				Color3.fromRGB(255, 200, 90)
			)
			return
		end

		if node.prereq and not session.profile.unlockedSkills[node.prereq] then
			PlayerDataService.sendToast(
				player,
				"Vorheriger Skill im Pfad benoetigt!",
				Color3.fromRGB(255, 110, 110)
			)
			return
		end

		local sp = session.profile.skillPoints or 0
		if sp < node.cost then
			PlayerDataService.sendToast(
				player,
				"Keine Talent-Punkte. Besiege einen Titan!",
				Color3.fromRGB(255, 110, 110)
			)
			return
		end

		session.profile.skillPoints = sp - node.cost
		session.profile.unlockedSkills[skillId] = true

		if skillId == "Tyc_BonusSocket" and _onBonusSocketChanged then
			_onBonusSocketChanged(player)
		end

		PlayerDataService.sync(player)
		DataService.savePlayer(player)
		PlayerDataService.sendToast(
			player,
			"Skill freigeschaltet: " .. node.name,
			Color3.fromRGB(110, 240, 150)
		)
	end)

	Remotes.get("RespecSkills").OnServerEvent:Connect(function(player: Player)
		if not _respecLimiter.consume(player) then
			return
		end

		local session = PlayerDataService.ensureSession(player)
		if session.socketCores[TitanConfig.SOCKET_COUNT + 1] then
			PlayerDataService.sendToast(
				player,
				"Erst den Kern aus Sockel 4 nehmen.",
				Color3.fromRGB(255, 200, 90)
			)
			return
		end
		local refund = 0
		for skillId, unlocked in pairs(session.profile.unlockedSkills) do
			if unlocked then
				local node = SkillTreeConfig.getNode(skillId)
				refund += if node then node.cost else 1
			end
		end

		if refund <= 0 then
			PlayerDataService.sendToast(
				player,
				"Keine Skills zum Zurücksetzen vorhanden.",
				Color3.fromRGB(255, 200, 90)
			)
			return
		end

		if not PlayerDataService.spendCash(player, SkillTreeConfig.RESPEC_COST) then
			PlayerDataService.sendToast(
				player,
				string.format("Respec kostet $%d!", SkillTreeConfig.RESPEC_COST),
				Color3.fromRGB(255, 110, 110)
			)
			return
		end

		session.profile.unlockedSkills = {}
		session.profile.skillPoints = (session.profile.skillPoints or 0) + refund

		if _onBonusSocketChanged then
			_onBonusSocketChanged(player)
		end

		PlayerDataService.sync(player)
		DataService.savePlayer(player)
		PlayerDataService.sendToast(
			player,
			string.format("Talente zurückgesetzt! +%d Talent-Punkte erstattet.", refund),
			Color3.fromRGB(100, 220, 255)
		)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_unlockLimiter.clear(player)
		_respecLimiter.clear(player)
	end)
end

return SkillTreeService
