--!strict
-- Weltausbau W4: Werkstatt. Der Server prueft Geld und Material, der Client zeigt nur an.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GearConfig = require(Shared:WaitForChild("config"):WaitForChild("GearConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local GearService = {}

local BASE_HEALTH = 100
local _limiter = SecurityAudit.createLimiter("Gear", 8, 2)

local function _applyHealth(player: Player): ()
	local session = PlayerDataService.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not session or not humanoid then
		return
	end
	local target = BASE_HEALTH + GearConfig.bonus(session.profile.questProgress, "health")
	if humanoid.MaxHealth ~= target then
		local full = humanoid.Health >= humanoid.MaxHealth
		humanoid.MaxHealth = target
		if full then
			humanoid.Health = target
		end
	end
end

function GearService.send(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	local progress = session.profile.questProgress
	local pieces = {}
	for _, piece in GearConfig.PIECES do
		local level = GearConfig.level(progress, piece.id)
		local cost = GearConfig.cost(piece.id, level)
		table.insert(pieces, {
			id = piece.id,
			level = level,
			cash = if cost then cost.cash else nil,
			gear = if cost then cost.gear else nil,
			amount = if cost then cost.amount else nil,
		})
	end
	local materials = {}
	for _, material in GearConfig.MATERIALS do
		materials[material.id] = GearConfig.material(progress, material.id)
	end
	Remotes.get("GearState"):FireClient(player, {
		pieces = pieces,
		materials = materials,
		cash = session.cash,
		setBonus = GearConfig.setBonus(progress),
	})
end

local function _upgrade(player: Player, pieceId: string): ()
	local session = PlayerDataService.get(player)
	local piece = GearConfig.BY_ID[pieceId]
	if not session or not piece then
		return
	end
	local progress = session.profile.questProgress
	local level = GearConfig.level(progress, pieceId)
	local cost = GearConfig.cost(pieceId, level)
	if not cost then
		return
	end
	local gears = GearConfig.material(progress, "gear")
	local extra = GearConfig.material(progress, cost.material)
	if gears < cost.gear or extra < cost.amount then
		PlayerDataService.sendToast(
			player,
			"Dir fehlt Material. Besiege Gegner und Bosse!",
			Color3.fromRGB(255, 195, 85)
		)
		return
	end
	if not PlayerDataService.spendCash(player, cost.cash) then
		PlayerDataService.sendToast(
			player,
			string.format("Du brauchst $%d. Verkauf mehr Schrott!", cost.cash),
			Color3.fromRGB(255, 95, 95)
		)
		return
	end
	progress["mat_gear"] = gears - cost.gear
	progress["mat_" .. cost.material] = extra - cost.amount
	progress["gear_" .. pieceId] = level + 1
	_applyHealth(player)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	DataService.savePlayer(player)
	Remotes.get("ActionFeed"):FireClient(player, {
		text = string.format("★ %s ist jetzt %s!", piece.name, GearConfig.RARITY[level + 1]),
		color = GearConfig.RARITY_COLOR[level + 1],
	})
end

local function _watch(player: Player): ()
	player.CharacterAdded:Connect(function(character: Model)
		character:WaitForChild("Humanoid", 10)
		-- der Stand laedt erst kurz nach dem Beitritt
		for _ = 1, 20 do
			if PlayerDataService.get(player) then
				break
			end
			task.wait(0.5)
		end
		_applyHealth(player)
	end)
	task.spawn(function()
		task.wait(2)
		_applyHealth(player)
	end)
end

function GearService.init(): ()
	Remotes.get("GearAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, id: unknown)
			if not _limiter.consume(player) then
				return
			end
			if action == "upgrade" and SecurityAudit.isValidString(id, 20) then
				_upgrade(player, id :: string)
			elseif action ~= "state" then
				SecurityAudit.logViolation(player, "GearAction", "InvalidAction")
				return
			end
			GearService.send(player)
		end)
	for _, player in Players:GetPlayers() do
		_watch(player)
	end
	Players.PlayerAdded:Connect(_watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		_limiter.clear(player)
	end)
end

return GearService
