--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local AuctionService = require(script.Parent:WaitForChild("AuctionService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local DockService = require(script.Parent:WaitForChild("DockService"))
local DockTrophyService = require(script.Parent:WaitForChild("DockTrophyService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local RebirthService = require(script.Parent:WaitForChild("RebirthService"))
local TitanSpawnerService = require(script.Parent:WaitForChild("TitanSpawnerService"))
local ToolVisualService = require(script.Parent:WaitForChild("ToolVisualService"))
local WorldEventService = require(script.Parent:WaitForChild("WorldEventService"))

local AdminTestService = {}

-- Optional explizite Tester-UserIds für Live-Server QA ergänzen:
local CREATOR_USER_IDS: { [number]: boolean } = {}

local function _isAuthorized(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	if game.CreatorId > 0 and player.UserId == game.CreatorId then
		return true
	end
	return CREATOR_USER_IDS[player.UserId] == true
end

local function _handleCommand(player: Player, rawMsg: string): ()
	if not _isAuthorized(player) then
		return
	end
	if string.sub(rawMsg, 1, 1) ~= "/" then
		return
	end

	local parts = string.split(string.lower(rawMsg), " ")
	local cmd = parts[1]
	local arg = parts[2]

	if cmd == "/spawntitan" then
		local classId: any = if arg == "mk1"
			then "MK1_RostKrake"
			elseif arg == "mk2" then "MK2_UhrwerkEngel"
			elseif arg == "mk3" then "MK3_AbyssalColossus"
			else nil
		TitanSpawnerService.spawnTitan(classId)
		PlayerDataService.sendToast(player, "QA: Titan gespawnt (" .. (arg or "random") .. ")", Color3.fromRGB(0, 235, 255))
	elseif cmd == "/startevent" then
		local evId: any = if arg == "blackout"
			then "BlackoutFog"
			elseif arg == "meteor" then "OrbitalRain"
			elseif arg == "acid" then "GoldenAcid"
			elseif arg == "overload" then "ReactorOverload"
			else nil
		WorldEventService.startEvent(evId)
		PlayerDataService.sendToast(player, "QA: World-Event gestartet (" .. (arg or "random") .. ")", Color3.fromRGB(255, 200, 70))
	elseif cmd == "/startauction" then
		AuctionService.startAuction()
		PlayerDataService.sendToast(player, "QA: Schwarzmarkt-Auktion gestartet!", Color3.fromRGB(205, 110, 255))
	elseif cmd == "/givecash" then
		local amount = math.clamp(math.floor(tonumber(arg) or 5000), 1, 10000000)
		PlayerDataService.addCash(player, amount)
		PlayerDataService.sync(player)
		DataService.savePlayer(player)
		PlayerDataService.sendToast(player, string.format("QA: +$%d Cash hinzugefügt!", amount), Color3.fromRGB(110, 255, 145))
	elseif cmd == "/givecore" then
		local session = PlayerDataService.ensureSession(player)
		local coreType = arg or "abyssal"
		local name = "[ABYSSAL] QA-Kern"
		local passive = 28
		local mutId = "Abyssal"
		local col = Color3.fromRGB(190, 60, 255)

		if coreType == "radioactive" then
			name = "[RADIOAKTIV] QA-Kern"
			passive = 16
			mutId = "Radioaktiv"
			col = Color3.fromRGB(80, 255, 120)
		elseif coreType == "overcharged" then
			name = "[ÜBERLADEN] QA-Kern"
			passive = 12
			mutId = "Ueberladen"
			col = Color3.fromRGB(0, 235, 255)
		elseif coreType == "normal" then
			name = "[STANDARD] QA-Kern"
			passive = 8
			mutId = "Normal"
			col = Color3.fromRGB(215, 155, 65)
		end

		table.insert(session.carriedItems, {
			id = HttpService:GenerateGUID(false),
			name = name,
			value = passive * 30,
			weight = 16,
			isCore = true,
			passiveCashPerSec = passive,
			mutationId = mutId,
			mutationColor = col,
		})
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(player, string.format("QA: %s (+$%d/s) erhalten!", name, passive), col)
	elseif cmd == "/resetprofile" then
		local session = PlayerDataService.ensureSession(player)
		session.cash = 0
		session.profile.cash = 0
		PlayerDataService.setUpgradeLevel(player, "CutterPower", 1)
		PlayerDataService.setUpgradeLevel(player, "CarryCapacity", 1)
		PlayerDataService.setUpgradeLevel(player, "WalkSpeed", 1)
		PlayerDataService.setUpgradeLevel(player, "DockShieldDuration", 1)

		session.profile.rebirths = 0
		session.profile.skillPoints = 0
		session.profile.unlockedSkills = {}
		session.profile.dailyStreak = 0
		session.profile.lastDailyClaimDay = 0
		session.profile.freeSpins = 0
		session.profile.onboardingStep = 0
		session.profile.tutorialRewardClaimed = false
		session.carriedItems = {}
		for idx = 1, 4 do
			PlayerDataService.persistSocketCore(player, idx, nil)
		end

		DockService.refreshBonusSocket(player)
		DockService.refreshDockShieldVisual(player)
		DockTrophyService.refreshTrophy(player)
		RebirthService.applyRankTag(player, player.Character)
		ToolVisualService.refreshTool(player)
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(player, "Profil für QA-Test zurückgesetzt!", Color3.fromRGB(255, 140, 90))
	end
end

local function _bindPlayer(player: Player): ()
	if not _isAuthorized(player) then
		return
	end
	player.Chatted:Connect(function(msg: string)
		_handleCommand(player, msg)
	end)
end

function AdminTestService.init(): ()
	for _, player in ipairs(Players:GetPlayers()) do
		_bindPlayer(player)
	end
	Players.PlayerAdded:Connect(_bindPlayer)
end

return AdminTestService
