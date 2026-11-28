--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local RateLimiter = require(Shared:WaitForChild("utils"):WaitForChild("RateLimiter"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

export type CarriedItem = Remotes.CarriedItem

type DropRecord = {
	id: string,
	part: BasePart,
	item: CarriedItem,
}

local MAX_PICKUP_REACH = 14
local DROP_LIFETIME = 120

local CarryService = {}
local _drops: { [string]: DropRecord } = {}
local _pickupLimiter = RateLimiter.new(6, 4)
local _dropLimiter = RateLimiter.new(3, 2)
local _onCoreCarrierChanged: (() -> ())? = nil
local _onPlayerDied: ((Player) -> ())? = nil

function CarryService.setOnCoreCarrierChanged(fn: () -> ()): ()
	_onCoreCarrierChanged = fn
end

function CarryService.setOnPlayerDied(fn: (Player) -> ()): ()
	_onPlayerDied = fn
end

local function _notifyCoreCarrierChanged(): ()
	if _onCoreCarrierChanged then
		_onCoreCarrierChanged()
	end
end

local function _getDropsFolder(): Folder
	local existing = Workspace:FindFirstChild("WorldDrops")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "WorldDrops"
	folder.Parent = Workspace
	return folder
end

function CarryService.recalculateWalkSpeed(player: Player): ()
	local character = player.Character
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local speedLevel = PlayerDataService.getUpgradeLevel(player, "WalkSpeed")
	local baseSpeed = Upgrades.getValue("WalkSpeed", speedLevel) + PlayerDataService.getRelicBonus(player, "walkSpeedBonus")
	if PlayerDataService.ownsPass(player, "DoubleCarrySpeed") then
		baseSpeed *= Monetization.PASS_SPEED_MULTIPLIER
	end

	local isCarryingCore = PlayerDataService.isCarryingCore(player)
	if isCarryingCore and player:GetAttribute("HoverboardActive") == true then
		player:SetAttribute("HoverboardActive", false)
		local board = character:FindFirstChild("CyberHoverboard")
		if board then
			board:Destroy()
		end
		Remotes.get("HoverboardState"):FireClient(player, false)
	elseif player:GetAttribute("HoverboardActive") == true then
		baseSpeed += 10
	end

	local currentWeight = PlayerDataService.getCarriedWeight(player)
	local maxWeight = math.max(1, PlayerDataService.getMaxWeight(player))
	local ratio = math.clamp(currentWeight / maxWeight, 0, 1)
	local coreMult = if isCarryingCore
		then (if PlayerDataService.hasSkill(player, "Phan_CoreSpeed") then 0.90 else TitanConfig.CORE_CARRY_SLOW_MULTIPLIER)
		else 1

	humanoid.WalkSpeed = math.max(6, baseSpeed * (1 - 0.45 * ratio) * coreMult)
end

function CarryService.updateCarryVisuals(player: Player): ()
	local character = player.Character
	if not character then
		return
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	local existing = character:FindFirstChild("CarriedVisuals")
	if existing then
		existing:Destroy()
	end

	local session = PlayerDataService.get(player)
	if not session or #session.carriedItems == 0 then
		return
	end

	local folder = Instance.new("Folder")
	folder.Name = "CarriedVisuals"
	folder.Parent = character

	local maxVisible = math.min(6, #session.carriedItems)
	for i = 1, maxVisible do
		local item = session.carriedItems[i]
		local block = Instance.new("Part")
		block.Name = "CarryBlock_" .. tostring(i)
		block.Size = if item.isCore then Vector3.new(1.5, 1.5, 1.5) else Vector3.new(1.3, 0.7, 1.3)
		block.Color = item.mutationColor
			or (if item.isCore then Color3.fromRGB(0, 235, 255) else Color3.fromRGB(205, 135, 65))
		block.Material = if item.isCore or item.mutationColor then Enum.Material.Neon else Enum.Material.Metal
		block.CanCollide = false
		block.Massless = true
		block.CFrame = hrp.CFrame * CFrame.new(0, -0.4 + (i - 1) * 0.85, 1.4)
		block.Parent = folder

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hrp
		weld.Part1 = block
		weld.Parent = block
	end
end

function CarryService.registerDrop(part: BasePart, item: CarriedItem): string
	local dropId = HttpService:GenerateGUID(false)
	part.Name = "Drop_" .. dropId
	part.Anchored = false
	part.CanCollide = true
	part:SetAttribute("DropId", dropId)
	part.Parent = _getDropsFolder()

	local oldGui = part:FindFirstChildOfClass("BillboardGui")
	if oldGui then
		oldGui:Destroy()
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PickupPrompt"
	prompt.ActionText = "Aufheben"
	prompt.ObjectText = string.format("%s (%dkg | $%d)", item.name, item.weight, item.value)
	prompt.MaxActivationDistance = 10
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.Parent = part

	_drops[dropId] = {
		id = dropId,
		part = part,
		item = item,
	}

	prompt.Triggered:Connect(function(player: Player)
		CarryService.tryPickup(player, dropId)
	end)

	task.delay(DROP_LIFETIME, function()
		local record = _drops[dropId]
		if record then
			_drops[dropId] = nil
			if record.part.Parent then
				record.part:Destroy()
			end
		end
	end)

	return dropId
end

function CarryService.tryPickup(player: Player, dropId: string): boolean
	if not _pickupLimiter:consume(player.UserId) then
		return false
	end

	local record = _drops[dropId]
	if not record or not record.part.Parent then
		_drops[dropId] = nil
		return false
	end

	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false
	end

	if (hrp.Position - record.part.Position).Magnitude > MAX_PICKUP_REACH then
		return false
	end

	local currentWeight = PlayerDataService.getCarriedWeight(player)
	local maxWeight = PlayerDataService.getMaxWeight(player)
	if currentWeight + record.item.weight > maxWeight then
		PlayerDataService.sendToast(
			player,
			string.format("Zu schwer! (%d/%dkg) — Upgrade Carry!", currentWeight, maxWeight),
			Color3.fromRGB(255, 95, 95)
		)
		return false
	end

	local session = PlayerDataService.ensureSession(player)
	table.insert(session.carriedItems, record.item)
	session.profile.discoveredIndex[record.item.id] = true
	if record.item.mutationId then
		session.profile.discoveredIndex["Mut_" .. record.item.mutationId] = true
	end

	_drops[dropId] = nil
	record.part:Destroy()

	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	_notifyCoreCarrierChanged()
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		string.format("+%s (%dkg)", record.item.name, record.item.weight),
		Color3.fromRGB(140, 230, 255)
	)

	return true
end

function CarryService.spawnDropAtPosition(item: CarriedItem, position: Vector3): ()
	local part = Instance.new("Part")
	part.Size = if item.isCore then Vector3.new(2.6, 2.6, 2.6) else Vector3.new(2.2, 1.5, 2.2)
	part.Color = item.mutationColor
		or (if item.isCore then Color3.fromRGB(0, 235, 255) else Color3.fromRGB(205, 135, 65))
	part.Material = if item.isCore then Enum.Material.Neon else Enum.Material.Metal
	part.Position = position
	if item.mutationId then
		MutationConfig.applyVisuals(part, MutationConfig.get(item.mutationId))
	end
	CarryService.registerDrop(part, item)
end

function CarryService.dropLastItem(player: Player): ()
	if not _dropLimiter:consume(player.UserId) then
		return
	end

	local session = PlayerDataService.get(player)
	if not session or #session.carriedItems == 0 then
		return
	end

	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	local item = table.remove(session.carriedItems)
	if not item then
		return
	end

	local dropPos = hrp.Position + hrp.CFrame.LookVector * 4 + Vector3.new(0, 1.5, 0)
	CarryService.spawnDropAtPosition(item, dropPos)

	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	_notifyCoreCarrierChanged()
	PlayerDataService.sync(player)
end

function CarryService.transferCoreAtomic(victim: Player, thief: Player): CarriedItem?
	local victimSession = PlayerDataService.get(victim)
	local thiefSession = PlayerDataService.get(thief)
	if not victimSession or not thiefSession then
		return nil
	end

	local coreIndex: number? = nil
	for i, item in ipairs(victimSession.carriedItems) do
		if item.isCore then
			coreIndex = i
			break
		end
	end

	if not coreIndex then
		return nil
	end

	local coreItem = table.remove(victimSession.carriedItems, coreIndex :: number)
	if not coreItem then
		return nil
	end

	local thiefWeight = PlayerDataService.getCarriedWeight(thief)
	local thiefMax = PlayerDataService.getMaxWeight(thief)
	if thiefWeight + coreItem.weight <= thiefMax then
		table.insert(thiefSession.carriedItems, coreItem)
	else
		local char = thief.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local pos = if hrp and hrp:IsA("BasePart")
			then hrp.Position + hrp.CFrame.LookVector * 3 + Vector3.new(0, 1.5, 0)
			else Vector3.new(0, 5, 0)
		CarryService.spawnDropAtPosition(coreItem, pos)
		PlayerDataService.sendToast(thief, "Zu schwer! Kern vor dir fallen gelassen!", Color3.fromRGB(255, 195, 80))
	end

	CarryService.updateCarryVisuals(victim)
	CarryService.recalculateWalkSpeed(victim)
	CarryService.updateCarryVisuals(thief)
	CarryService.recalculateWalkSpeed(thief)
	_notifyCoreCarrierChanged()
	PlayerDataService.sync(victim)
	PlayerDataService.sync(thief)

	return coreItem
end

function CarryService.knockDropCarriedItems(player: Player, impulseDir: Vector3): ()
	local session = PlayerDataService.get(player)
	if not session or #session.carriedItems == 0 then
		return
	end

	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local basePos = if hrp and hrp:IsA("BasePart") then hrp.Position else Vector3.new(0, 5, 0)

	for i, item in ipairs(session.carriedItems) do
		local spread = Vector3.new(math.cos(i * 1.4) * 2.5, 2.5, math.sin(i * 1.4) * 2.5)
		local part = Instance.new("Part")
		part.Size = if item.isCore then Vector3.new(2.6, 2.6, 2.6) else Vector3.new(2.2, 1.5, 2.2)
		part.Color = if item.isCore then Color3.fromRGB(0, 235, 255) else Color3.fromRGB(205, 135, 65)
		part.Material = if item.isCore then Enum.Material.Neon else Enum.Material.Metal
		part.Position = basePos + spread
		CarryService.registerDrop(part, item)
		part.AssemblyLinearVelocity = impulseDir * 24 + Vector3.new(0, 14, 0)
	end

	table.clear(session.carriedItems)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	_notifyCoreCarrierChanged()
	PlayerDataService.sync(player)
end

function CarryService.clearAllCarriedOnDeath(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session or #session.carriedItems == 0 then
		return
	end

	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local basePos = if hrp and hrp:IsA("BasePart") then hrp.Position else Vector3.new(0, 5, 0)

	for i, item in ipairs(session.carriedItems) do
		local offset = Vector3.new(math.cos(i) * 3, 2, math.sin(i) * 3)
		CarryService.spawnDropAtPosition(item, basePos + offset)
	end

	table.clear(session.carriedItems)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	_notifyCoreCarrierChanged()
	PlayerDataService.sync(player)
end

local function _bindCharacter(player: Player, character: Model): ()
	task.defer(function()
		CarryService.recalculateWalkSpeed(player)
		CarryService.updateCarryVisuals(player)
	end)

	local humanoid = character:WaitForChild("Humanoid", 5)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.Died:Connect(function()
			CarryService.clearAllCarriedOnDeath(player)
			if _onPlayerDied then
				_onPlayerDied(player)
			end
		end)
	end
end

function CarryService.init(): ()
	Remotes.get("PickupScrap").OnServerEvent:Connect(function(player: Player, dropId: unknown)
		if typeof(dropId) ~= "string" then
			return
		end
		CarryService.tryPickup(player, dropId)
	end)

	Remotes.get("DropScrap").OnServerEvent:Connect(function(player: Player)
		CarryService.dropLastItem(player)
	end)

	Players.PlayerAdded:Connect(function(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			_bindCharacter(player, character)
		end)
		if player.Character then
			_bindCharacter(player, player.Character)
		end
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		player.CharacterAdded:Connect(function(character: Model)
			_bindCharacter(player, character)
		end)
		if player.Character then
			_bindCharacter(player, player.Character)
		end
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_pickupLimiter:clear(player.UserId)
		_dropLimiter:clear(player.UserId)
	end)
end

return CarryService
