--!strict
-- Weltausbau W7: Begleiter kaufen, fuettern, waehlen und das Sammel-Buch fuettern.
-- Der Server prueft alles; der Client zeigt nur an.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local PetConfig = require(Shared:WaitForChild("config"):WaitForChild("PetConfig"))
local GearConfig = require(Shared:WaitForChild("config"):WaitForChild("GearConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local PetService = {}

-- so viele offene Erfolge zeigt das Buch (die naechsten zuerst)
local SHOWN = 30

local _limiter = SecurityAudit.createLimiter("Pet", 8, 2)

-- Aussehen fuer alle sichtbar: der Client baut das Tier aus diesem Zeichen
local function _show(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	local def = PetConfig.active(session.profile.questProgress)
	player:SetAttribute("PetId", if def then def.id else nil)
end

local function _achievements(profile: any): ({ { id: string, value: number } }, number)
	local open = {}
	local done = 0
	local unlocked = profile.unlockedAchievements or {}
	for _, def in AchievementConfig.LIST do
		if unlocked[def.id] then
			done += 1
		elseif def.counter and def.need then
			local value = AchievementConfig.value(profile, def.counter)
			table.insert(open, { id = def.id, value = value, part = value / def.need })
		end
	end
	table.sort(open, function(a, b)
		if a.part ~= b.part then
			return a.part > b.part
		end
		return a.id < b.id
	end)
	local shown = {}
	for i = 1, math.min(SHOWN, #open) do
		shown[i] = { id = open[i].id, value = math.floor(open[i].value) }
	end
	return shown, done
end

function PetService.send(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	local progress = session.profile.questProgress
	local pets = {}
	for _, def in PetConfig.LIST do
		pets[def.id] = PetConfig.level(progress, def.id)
	end
	local materials = {}
	for _, material in GearConfig.MATERIALS do
		materials[material.id] = GearConfig.material(progress, material.id)
	end
	local counts = {}
	for key, value in progress do
		if string.sub(key, 1, 5) == "kill_" or string.sub(key, 1, 8) == "bosswin_" then
			counts[key] = value
		end
	end
	local open, done = _achievements(session.profile)
	local active = PetConfig.active(progress)
	Remotes.get("PetState"):FireClient(player, {
		pets = pets,
		active = if active then active.id else nil,
		titans = session.profile.titanCount or 0,
		cash = session.cash,
		materials = materials,
		counts = counts,
		open = open,
		done = done,
		total = #AchievementConfig.LIST,
	})
end

local function _changed(player: Player): ()
	_show(player)
	CarryService.recalculateWalkSpeed(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local target = 100 + PlayerDataService.gearBonus(player, "health")
		humanoid.MaxHealth = target
		humanoid.Health = math.min(humanoid.Health, target)
	end
	PlayerDataService.sync(player)
	DataService.savePlayer(player)
end

local function _feed(player: Player, id: string): ()
	local session = PlayerDataService.get(player)
	local def = PetConfig.BY_ID[id]
	if not session or not def then
		return
	end
	local progress = session.profile.questProgress
	local level = PetConfig.level(progress, id)
	if level == 0 and (session.profile.titanCount or 0) < def.needTitans then
		return
	end
	local price, material, amount = PetConfig.cost(def, level)
	if not price then
		return
	end
	local stock = GearConfig.material(progress, material)
	if stock < amount then
		PlayerDataService.sendToast(
			player,
			"Dir fehlt Material. Besiege Gegner und Bosse!",
			Color3.fromRGB(255, 195, 85)
		)
		return
	end
	if not PlayerDataService.spendCash(player, price) then
		PlayerDataService.sendToast(
			player,
			string.format("Du brauchst $%d. Verkauf mehr Schrott!", price),
			Color3.fromRGB(255, 95, 95)
		)
		return
	end
	progress["mat_" .. material] = stock - amount
	progress["pet_" .. id] = level + 1
	-- der erste Begleiter kommt gleich mit
	if level == 0 and not PetConfig.active(progress) then
		progress.pet_active = table.find(PetConfig.LIST, def) :: number
	end
	_changed(player)
	Remotes.get("ActionFeed"):FireClient(player, {
		text = string.format("★ %s ist jetzt Stufe %d!", def.name, level + 1),
		color = def.color,
	})
end

local function _equip(player: Player, id: string): ()
	local session = PlayerDataService.get(player)
	local def = PetConfig.BY_ID[id]
	if not session or not def then
		return
	end
	local progress = session.profile.questProgress
	if PetConfig.level(progress, id) == 0 then
		return
	end
	local index = table.find(PetConfig.LIST, def) :: number
	progress.pet_active = if progress.pet_active == index then 0 else index
	_changed(player)
end

local function _watch(player: Player): ()
	task.spawn(function()
		-- der Stand laedt erst kurz nach dem Beitritt
		for _ = 1, 40 do
			if PlayerDataService.get(player) then
				_show(player)
				return
			end
			task.wait(0.5)
		end
	end)
end

function PetService.init(): ()
	Remotes.get("PetAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, id: unknown)
			if not _limiter.consume(player) then
				return
			end
			if action == "feed" and SecurityAudit.isValidString(id, 20) then
				_feed(player, id :: string)
			elseif action == "equip" and SecurityAudit.isValidString(id, 20) then
				_equip(player, id :: string)
			elseif action ~= "state" then
				SecurityAudit.logViolation(player, "PetAction", "InvalidAction")
				return
			end
			PetService.send(player)
		end)
	for _, player in Players:GetPlayers() do
		_watch(player)
	end
	Players.PlayerAdded:Connect(_watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return PetService
