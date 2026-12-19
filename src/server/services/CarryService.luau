--!strict

local HttpService = game:GetService("HttpService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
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
-- erst fallen sehen, dann zieht der Magnet; selbst verlorene Teile bleiben laenger liegen
local MAGNET_DELAY = 0.9
local MAGNET_DELAY_LOST = 4
local BAG_COLORS = {
	Color3.fromRGB(255, 138, 31),
	Color3.fromRGB(30, 167, 255),
	Color3.fromRGB(237, 234, 224),
}

local CarryService = {}
local _drops: { [string]: DropRecord } = {}
local _pickupLimiter = RateLimiter.new(6, 4)
local _dropLimiter = RateLimiter.new(3, 2)
local _onCoreCarrierChanged: (() -> ())? = nil
local _onPlayerDied: ((Player) -> ())? = nil
local _wasCarryingCore: { [Player]: boolean } = {}
local _lastCarriedCore: { [Player]: CarriedItem } = {}
local _suppressDelivery: { [Player]: boolean } = {}

local function _resolveCoreVisualStyle(coreItem: CarriedItem): (Color3, string)
	local lowerName = string.lower(coreItem.name)
	local lowerMut = if coreItem.mutationId then string.lower(coreItem.mutationId) else ""
	if string.find(lowerName, "abyssal", 1, true) or string.find(lowerMut, "abyssal", 1, true) then
		return coreItem.mutationColor or Color3.fromRGB(185, 65, 255), "ABYSSAL"
	elseif
		string.find(lowerName, "radioaktiv", 1, true)
		or string.find(lowerMut, "radioaktiv", 1, true)
	then
		return coreItem.mutationColor or Color3.fromRGB(115, 255, 85), "RADIOAKTIV"
	elseif string.find(lowerName, "solar", 1, true) or string.find(lowerMut, "solar", 1, true) then
		return coreItem.mutationColor or Color3.fromRGB(255, 206, 78), "SOLAR"
	end
	return coreItem.mutationColor or Color3.fromRGB(0, 235, 255), "TITAN KERN"
end

local function _weldAttachmentPart(part: BasePart, target: BasePart): ()
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.Anchored = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = target
	weld.Part1 = part
	weld.Parent = part
end

local function _attachCarriedCoreVisual(
	character: Model,
	attachTarget: BasePart,
	coreItem: CarriedItem
): ()
	local coreColor, _ = _resolveCoreVisualStyle(coreItem)
	local model = Instance.new("Model")
	model.Name = "CarriedCoreVisual"
	model.Parent = character

	local baseCFrame = attachTarget.CFrame * CFrame.new(0, 0.35, 1.45)

	local sphere = Instance.new("Part")
	sphere.Name = "CoreSphere"
	sphere.Shape = Enum.PartType.Ball
	sphere.Size = Vector3.new(1.75, 1.75, 1.75)
	sphere.Material = Enum.Material.Neon
	sphere.Color = coreColor
	sphere.CFrame = baseCFrame
	sphere.Parent = model
	_weldAttachmentPart(sphere, attachTarget)

	for ringIdx = 1, 2 do
		local ring = Instance.new("Part")
		ring.Name = "EnergyRing_" .. tostring(ringIdx)
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(0.14, 2.55, 2.55)
		ring.Material = Enum.Material.Neon
		ring.Transparency = 0.22
		ring.Color = coreColor
		local tilt = if ringIdx == 1
			then CFrame.Angles(math.rad(35), 0, math.rad(25))
			else CFrame.Angles(math.rad(-35), 0, math.rad(-25))
		ring.CFrame = baseCFrame * tilt
		ring.Parent = model
		_weldAttachmentPart(ring, attachTarget)
	end

	local light = Instance.new("PointLight")
	light.Name = "CoreGlow"
	light.Color = coreColor
	light.Brightness = 0.8
	light.Range = 8
	light.Parent = sphere

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "CoreRarityParticles"
	emitter.Color = ColorSequence.new(coreColor)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.28),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Lifetime = NumberRange.new(0.45, 0.85)
	emitter.Rate = 14
	emitter.Speed = NumberRange.new(1.5, 3.5)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.LightEmission = 0.9
	emitter.Parent = sphere
end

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

-- Herumliegende Beute darf keine Figur schieben (sonst landet sie unter der Insel)
local LOOT_GROUP = "Beute"
local CHARACTER_GROUP = "Figuren"

local function _setCharacterGroup(instance: Instance): ()
	if instance:IsA("BasePart") then
		instance.CollisionGroup = CHARACTER_GROUP
	end
end

local function _initCollisionGroups(): ()
	PhysicsService:RegisterCollisionGroup(LOOT_GROUP)
	PhysicsService:RegisterCollisionGroup(CHARACTER_GROUP)
	PhysicsService:CollisionGroupSetCollidable(LOOT_GROUP, CHARACTER_GROUP, false)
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
	local baseSpeed = Upgrades.getValue("WalkSpeed", speedLevel)
		+ PlayerDataService.getRelicBonus(player, "walkSpeedBonus")
		+ PlayerDataService.gearBonus(player, "speed")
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
		then (if PlayerDataService.hasSkill(player, "Phan_CoreSpeed")
			then 0.90
			else TitanConfig.CORE_CARRY_SLOW_MULTIPLIER)
		else 1

	humanoid.WalkSpeed = math.max(6, baseSpeed * (1 - 0.45 * ratio) * coreMult)
end

-- Bilderbuch: Rucksack aus Blender (BB_AUSR_rucksack) mit vier Fuellstufen am Ruecken.
-- Gibt false zurueck, wenn das Modell fehlt; dann bleiben die alten Bloecke.
local BACKPACK_SCALE = 0.52
local BACKPACK_STAGE_GAP = 4.2

local function _backpackStage(count: number): number
	if count >= 8 then
		return 4
	elseif count >= 5 then
		return 3
	elseif count >= 3 then
		return 2
	end
	return 1
end

local function _buildMeshBackpack(folder: Folder, hrp: BasePart, count: number): boolean
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local template = if assets then assets:FindFirstChild("BB_AUSR_rucksack") else nil
	if not template then
		return false
	end
	local stage = _backpackStage(count)
	local tag = "__stufe" .. tostring(stage) .. "__"
	local origin = Vector3.new(-(stage - 1) * BACKPACK_STAGE_GAP, 1.3, 0)
	-- sitzt im Gestell der Schrottsammler-Kluft (ScrapOutfitService: Rails bei +-0.72, Tablett unten)
	local anchor = hrp.CFrame * CFrame.new(0, -0.2, 1.5)
	local built = 0
	for _, desc in ipairs(template:GetDescendants()) do
		if desc:IsA("MeshPart") and string.find(desc.Name, tag, 1, true) then
			local part = desc:Clone()
			local hex = string.match(desc.Name, "__(%x%x%x%x%x%x)")
			part.Size = desc.Size * BACKPACK_SCALE
			part.CFrame = anchor
				* (CFrame.new((desc.Position - origin) * BACKPACK_SCALE) * desc.CFrame.Rotation)
			part.Material = Enum.Material.SmoothPlastic
			if hex then
				part.Color = Color3.fromHex(hex)
			end
			part.CastShadow = false
			part.CanTouch = false
			part.Parent = folder
			_weldAttachmentPart(part, hrp)
			built += 1
		end
	end
	return built > 0
end

function CarryService.updateCarryVisuals(player: Player): ()
	local suppressed = _suppressDelivery[player] == true
	_suppressDelivery[player] = nil

	local session = PlayerDataService.get(player)
	local carriedCore: CarriedItem? = nil
	if session then
		for _, item in ipairs(session.carriedItems) do
			if item.isCore then
				if not carriedCore or item.value > carriedCore.value then
					carriedCore = item
				end
			end
		end
	end

	local wasCarrying = _wasCarryingCore[player] == true
	local prevCore = _lastCarriedCore[player]

	if carriedCore then
		_wasCarryingCore[player] = true
		_lastCarriedCore[player] = carriedCore
		player:SetAttribute("CarryingCore", true)
		player:SetAttribute("CarriedCoreValue", carriedCore.value)
		player:SetAttribute("CarriedCoreName", carriedCore.name)
	else
		_wasCarryingCore[player] = nil
		_lastCarriedCore[player] = nil
		player:SetAttribute("CarryingCore", false)
		player:SetAttribute("CarriedCoreValue", 0)
		player:SetAttribute("CarriedCoreName", "")

		if wasCarrying and not suppressed and prevCore then
			local accentColor, rarityLabel = _resolveCoreVisualStyle(prevCore)
			local char = player.Character
			local charHrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			local pos = if charHrp and charHrp:IsA("BasePart")
				then charHrp.Position
				else Vector3.new(0, 10, 0)
			local celebPayload: Remotes.CoreExtractionCelebrationPayload = {
				playerName = player.DisplayName,
				coreName = prevCore.name,
				coreValue = prevCore.value,
				rarityLabel = rarityLabel,
				accentColor = accentColor,
				position = pos,
			}
			Remotes.get("CoreExtractionCelebration"):FireAllClients(celebPayload)

			if rarityLabel == "RADIOAKTIV" or rarityLabel == "ABYSSAL" then
				local bannerPayload: Remotes.RareDropBannerPayload = {
					title = "KERN EXTRAHIERT: " .. prevCore.name,
					subtitle = string.format(
						"+$%d/s Passiv | Wert $%d",
						prevCore.passiveCashPerSec,
						prevCore.value
					),
					accentColor = accentColor,
					rarityLabel = rarityLabel,
				}
				Remotes.get("RareDropBanner"):FireClient(player, bannerPayload)
			end
		end
	end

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
	local existingCore = character:FindFirstChild("CarriedCoreVisual")
	if existingCore then
		existingCore:Destroy()
	end

	if not session or #session.carriedItems == 0 then
		return
	end

	local attachTarget: BasePart = hrp
	local upperTorso = character:FindFirstChild("UpperTorso")
	local torso = character:FindFirstChild("Torso")
	if upperTorso and upperTorso:IsA("BasePart") then
		attachTarget = upperTorso
	elseif torso and torso:IsA("BasePart") then
		attachTarget = torso
	end

	if carriedCore then
		_attachCarriedCoreVisual(character, attachTarget, carriedCore)
	end

	local folder = Instance.new("Folder")
	folder.Name = "CarriedVisuals"
	folder.Parent = character

	local plainCount = 0
	for _, item in ipairs(session.carriedItems) do
		if not item.isCore then
			plainCount += 1
		end
	end
	if plainCount > 0 and _buildMeshBackpack(folder, hrp, plainCount) then
		return
	end

	local blockIdx = 0
	for _, item in ipairs(session.carriedItems) do
		if item.isCore then
			continue
		end
		blockIdx += 1
		if blockIdx > 8 then
			break
		end
		local block = Instance.new("Part")
		block.Name = "CarryBlock_" .. tostring(blockIdx)
		block.Size = Vector3.new(1.9, 0.75, 1.2)
		block.Color = item.mutationColor or BAG_COLORS[(blockIdx - 1) % #BAG_COLORS + 1]
		block.Material = Enum.Material.SmoothPlastic
		block.CanCollide = false
		block.CanQuery = false
		block.Anchored = false
		block.Massless = true
		if FeatureFlags.NEW_CUT then
			-- O76: kompakter Rucksack in zwei Spalten, hoechstens bis zur Schulter
			local column = (blockIdx - 1) % 2
			local row = (blockIdx - 1) // 2
			block.Size = Vector3.new(0.58, 0.5, 0.6)
			block.CFrame = hrp.CFrame * CFrame.new(column * 0.62 - 0.31, -0.15 + row * 0.54, 1.45)
		else
			block.CFrame = hrp.CFrame * CFrame.new(0, -0.6 + (blockIdx - 1) * 0.8, 1.3)
		end
		block.Parent = folder

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hrp
		weld.Part1 = block
		weld.Parent = block
	end
end

function CarryService.registerDrop(part: BasePart, item: CarriedItem, magnetDelay: number?): string
	local dropId = HttpService:GenerateGUID(false)
	part.Name = "Drop_" .. dropId
	part.Anchored = false
	part.CanCollide = true
	part.CollisionGroup = LOOT_GROUP
	part:SetAttribute("DropId", dropId)
	part:SetAttribute("DropWeight", item.weight)
	part:SetAttribute("LootColor", item.mutationColor or Color3.fromRGB(255, 196, 46))
	part:SetAttribute("MagnetAt", os.clock() + (magnetDelay or MAGNET_DELAY))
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
	-- Magnet sammelt selbst ein; der Prompt laege sonst auf der Schneide-Taste E
	prompt.Enabled = not FeatureFlags.NEW_ISLAND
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
			-- fast volle Tasche: verkaufen. Sonst ist das eine Teil zu dick fuer die Tasche.
			if PlayerDataService.isCarryingCore(player)
				then "Tasche voll! Bring den Kern zum Dock"
				elseif currentWeight >= 0.85 * maxWeight then "Tasche voll! Erst verkaufen."
				else string.format(
					"Zu schwer! (%d/%dkg) — größere Tasche im Shop!",
					currentWeight,
					maxWeight
				),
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
		"+" .. (string.gsub(record.item.name, "%[.-%]%s*", "")),
		Color3.fromRGB(140, 230, 255)
	)

	return true
end

-- Bilderbuch: Beute aus Blender (BB_BEUTE_start). Der Quader bleibt als unsichtbarer Koerper
-- (Groesse, Physik, Aufheben unveraendert); die Teile sind nur aufgeschweisst.
local LOOT_SCRAP_GROUPS = { "beinteil", "kaeferrad", "feder", "uhr", "muenze" }
local LOOT_KEYWORDS: { { string } } = {
	{ "bein", "beinteil" },
	{ "leg", "beinteil" },
	{ "zahn", "kaeferrad" },
	{ "gear", "kaeferrad" },
	{ "rad", "kaeferrad" },
	{ "feder", "feder" },
	{ "spring", "feder" },
	{ "uhr", "uhr" },
	{ "clock", "uhr" },
	{ "muenz", "muenze" },
	{ "coin", "muenze" },
}

local function _lootGroup(item: CarriedItem): string
	if item.isCore then
		return "kern"
	end
	local lowerName = string.lower(item.name)
	for _, pair in ipairs(LOOT_KEYWORDS) do
		if string.find(lowerName, pair[1], 1, true) then
			return pair[2]
		end
	end
	local sum = 0
	for i = 1, #item.id do
		sum += string.byte(item.id, i)
	end
	return LOOT_SCRAP_GROUPS[sum % #LOOT_SCRAP_GROUPS + 1]
end

local function _attachMeshLoot(part: Part, item: CarriedItem): boolean
	if item.mutationId or item.mutationColor then
		return false
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local template = if assets then assets:FindFirstChild("BB_BEUTE_start") else nil
	if not template then
		return false
	end
	local tag = "__" .. _lootGroup(item) .. "__"
	local picked: { MeshPart } = {}
	local lo = Vector3.one * math.huge
	local hi = Vector3.one * -math.huge
	for _, desc in ipairs(template:GetDescendants()) do
		if desc:IsA("MeshPart") and string.find(desc.Name, tag, 1, true) then
			table.insert(picked, desc)
			lo = lo:Min(desc.Position - desc.Size / 2)
			hi = hi:Max(desc.Position + desc.Size / 2)
		end
	end
	if #picked == 0 then
		return false
	end
	local extent = math.max(hi.X - lo.X, hi.Y - lo.Y, hi.Z - lo.Z)
	local scale = (if item.isCore then 2.4 else 1.9) / math.max(extent, 0.1)
	local center = (lo + hi) / 2
	for _, src in ipairs(picked) do
		local mesh = src:Clone()
		local hex = string.match(src.Name, "__(%x%x%x%x%x%x)")
		mesh.Size = src.Size * scale
		mesh.CFrame = part.CFrame
			* (CFrame.new((src.Position - center) * scale) * src.CFrame.Rotation)
		mesh.Material = Enum.Material.SmoothPlastic
		if hex then
			mesh.Color = Color3.fromHex(hex)
		end
		mesh.CastShadow = false
		mesh.CanTouch = false
		mesh.CanQuery = false
		mesh.Parent = part
		_weldAttachmentPart(mesh, part)
	end
	part.Transparency = 1
	return true
end

function CarryService.spawnDropAtPosition(
	item: CarriedItem,
	position: Vector3,
	magnetDelay: number?
): ()
	local part = Instance.new("Part")
	part.Size = if item.isCore then Vector3.new(2.6, 2.6, 2.6) else Vector3.new(2.2, 1.5, 2.2)
	part.Color = item.mutationColor
		or (if item.isCore then Color3.fromRGB(0, 235, 255) else Color3.fromRGB(205, 135, 65))
	part.Material = if item.isCore then Enum.Material.Neon else Enum.Material.Metal
	part.Position = position
	if item.mutationId then
		MutationConfig.applyVisuals(part, MutationConfig.get(item.mutationId))
	end
	_attachMeshLoot(part, item)
	CarryService.registerDrop(part, item, magnetDelay)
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
	CarryService.spawnDropAtPosition(item, dropPos, MAGNET_DELAY_LOST)

	_suppressDelivery[player] = true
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
		PlayerDataService.sendToast(
			thief,
			"Zu schwer! Kern vor dir fallen gelassen!",
			Color3.fromRGB(255, 195, 80)
		)
	end

	_suppressDelivery[victim] = true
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
		part.Color = if item.isCore
			then Color3.fromRGB(0, 235, 255)
			else Color3.fromRGB(205, 135, 65)
		part.Material = if item.isCore then Enum.Material.Neon else Enum.Material.Metal
		part.Position = basePos + spread
		CarryService.registerDrop(part, item, MAGNET_DELAY_LOST)
		part.AssemblyLinearVelocity = impulseDir * 24 + Vector3.new(0, 14, 0)
	end

	table.clear(session.carriedItems)
	_suppressDelivery[player] = true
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
	_suppressDelivery[player] = true
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	_notifyCoreCarrierChanged()
	PlayerDataService.sync(player)

	-- sonst wirkt die Beute verloren: nach dem Wiedereinstieg sagen, wo sie ist
	player.CharacterAdded:Once(function()
		task.wait(1)
		if player.Parent then
			PlayerDataService.sendToast(
				player,
				"Deine Teile liegen noch dort! Hol sie dir!",
				Color3.fromRGB(255, 208, 56)
			)
		end
	end)
end

local function _bindCharacter(player: Player, character: Model): ()
	for _, child in character:GetDescendants() do
		_setCharacterGroup(child)
	end
	character.DescendantAdded:Connect(_setCharacterGroup)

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
	_initCollisionGroups()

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
		_wasCarryingCore[player] = nil
		_lastCarriedCore[player] = nil
		_suppressDelivery[player] = nil
	end)
end

return CarryService
