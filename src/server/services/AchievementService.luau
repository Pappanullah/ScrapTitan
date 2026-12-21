--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local SeasonPassConfig = require(Shared:WaitForChild("config"):WaitForChild("SeasonPassConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local AchievementService = {}

local _equipLimiter = SecurityAudit.createLimiter("EquipTitle", 4, 1)

local function countTrueEntries(map: { [string]: boolean }?): number
	if not map then
		return 0
	end
	local count = 0
	for _, flag in pairs(map) do
		if flag then
			count += 1
		end
	end
	return count
end

local function findColorForTitle(title: string): Color3
	for _, def in ipairs(AchievementConfig.LIST) do
		if def.titleReward == title then
			return def.color
		end
	end
	return Color3.fromRGB(255, 215, 90)
end

local function isTitleUnlocked(unlockedAchievements: { [string]: boolean }?, title: string): boolean
	if not unlockedAchievements then
		return false
	end
	for id, unlocked in pairs(unlockedAchievements) do
		if unlocked then
			local def = AchievementConfig.get(id)
			if def and def.titleReward == title then
				return true
			end
		end
	end
	return false
end

local function checkMilestone(session: PlayerDataService.PlayerSession, id: string): boolean
	local profile = session.profile
	local def = AchievementConfig.get(id)
	if def and def.counter and def.need then
		return AchievementConfig.value(profile, def.counter) >= def.need
	end
	if id == "Cash10k" then
		return (profile.cash or 0) >= 10000
	elseif id == "Cash100k" then
		return (profile.cash or 0) >= 100000
	elseif id == "Rebirth1" then
		return (profile.rebirths or 0) >= 1
	elseif id == "Rebirth5" then
		return (profile.rebirths or 0) >= 5
	elseif id == "SkillMaster" then
		return countTrueEntries(profile.unlockedSkills) >= 6
	elseif id == "RelicCollector" then
		return #(profile.ownedRelics or {}) >= 5
	elseif id == "SeasonTier10" then
		return SeasonPassConfig.getTierFromXp(profile.seasonXp or 0) >= 10
	elseif id == "IndexHalf" then
		-- nur echte Teile zaehlen, Farbvarianten ("Mut_") kommen sonst in Sekunden zusammen
		local parts = 0
		for key, found in pairs(profile.discoveredIndex) do
			if found and string.sub(key, 1, 4) ~= "Mut_" then
				parts += 1
			end
		end
		return parts >= 14
	end
	return false
end

function AchievementService.applyTitleTag(player: Player, character: Model?): ()
	if not character then
		return
	end

	local head = character:FindFirstChild("Head") or character:WaitForChild("Head", 5)
	if not head or not head:IsA("BasePart") then
		return
	end

	local existing = head:FindFirstChild("PrestigeTitleTag")
	if existing then
		existing:Destroy()
	end

	local session = PlayerDataService.get(player)
	if not session then
		return
	end

	local title = session.profile.equippedTitle or ""
	if title == "" then
		return
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "PrestigeTitleTag"
	billboard.Adornee = head
	billboard.Size = UDim2.fromOffset(180, 32)
	billboard.StudsOffset = Vector3.new(0, 3.8, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 80
	billboard.LightInfluence = 0

	local label = Instance.new("TextLabel")
	label.Name = "TitleLabel"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = title
	label.TextColor3 = findColorForTitle(title)
	label.TextStrokeTransparency = 0.25
	label.TextStrokeColor3 = Color3.fromRGB(10, 12, 18)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = billboard

	billboard.Parent = head
end

local function bindPlayerCharacter(player: Player): ()
	player.CharacterAdded:Connect(function(character: Model)
		AchievementService.applyTitleTag(player, character)
	end)
	if player.Character then
		AchievementService.applyTitleTag(player, player.Character)
	end
end

local function evaluatePlayer(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end

	if not session.profile.unlockedAchievements then
		session.profile.unlockedAchievements = {}
	end

	local earnedAny = false
	local news = 0
	for _, def in ipairs(AchievementConfig.LIST) do
		-- hoechstens zwei je Durchlauf: alte Staende bekaemen sonst Dutzende Meldungen auf einmal
		if news >= 2 then
			break
		end
		if not session.profile.unlockedAchievements[def.id] and checkMilestone(session, def.id) then
			news += 1
			session.profile.unlockedAchievements[def.id] = true
			earnedAny = true

			if def.cashReward > 0 then
				PlayerDataService.addCash(player, def.cashReward)
			end
			if def.spReward > 0 then
				PlayerDataService.addSkillPoints(player, def.spReward)
			end

			local feedPayload: Remotes.ActionFeedPayload = {
				text = string.format(
					"%s hat [%s] freigeschaltet! (%s)",
					player.Name,
					def.name,
					def.titleReward
				),
				color = def.color,
			}
			if def.titleReward == "" then
				PlayerDataService.sendToast(
					player,
					string.format("Erfolg: %s! +$%d", def.name, def.cashReward),
					def.color
				)
				continue
			end
			Remotes.get("ActionFeed"):FireAllClients(feedPayload)

			PlayerDataService.sendToast(
				player,
				string.format(
					"Erfolg: %s! +$%d, +%d Punkte, Titel %s",
					def.name,
					def.cashReward,
					def.spReward,
					(string.gsub(def.titleReward, "[<>]", ""))
				),
				def.color
			)
		end
	end

	if earnedAny then
		PlayerDataService.sync(player)
		DataService.savePlayer(player)
	end
end

function AchievementService.init(): ()
	Remotes.get("EquipTitle").OnServerEvent:Connect(function(player: Player, title: unknown)
		if not _equipLimiter.consume(player) then
			return
		end

		if type(title) ~= "string" then
			SecurityAudit.logViolation(player, "EquipTitle", "InvalidTitleType")
			return
		end

		if #title > 48 then
			SecurityAudit.logViolation(player, "EquipTitle", "TitleTooLong")
			return
		end

		local session = PlayerDataService.get(player)
		if not session then
			return
		end

		if title ~= "" and not isTitleUnlocked(session.profile.unlockedAchievements, title) then
			SecurityAudit.logViolation(player, "EquipTitle", "TitleNotUnlocked")
			PlayerDataService.sendToast(
				player,
				"Titel noch nicht freigeschaltet!",
				Color3.fromRGB(255, 110, 110)
			)
			return
		end

		session.profile.equippedTitle = title
		AchievementService.applyTitleTag(player, player.Character)
		PlayerDataService.sync(player)
		DataService.savePlayer(player)

		if title == "" then
			PlayerDataService.sendToast(player, "Titel abgelegt.", Color3.fromRGB(200, 210, 225))
		else
			PlayerDataService.sendToast(
				player,
				"Titel ausgerüstet: " .. title,
				findColorForTitle(title)
			)
		end
	end)

	Players.PlayerAdded:Connect(bindPlayerCharacter)
	for _, player in ipairs(Players:GetPlayers()) do
		bindPlayerCharacter(player)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_equipLimiter.clear(player)
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("AchievementService", function()
				task.wait(5)
				for _, player in ipairs(Players:GetPlayers()) do
					evaluatePlayer(player)
				end
			end)
		end
	end)
end

return AchievementService
