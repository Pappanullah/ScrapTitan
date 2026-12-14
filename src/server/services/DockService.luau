--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local RateLimiter = require(Shared:WaitForChild("utils"):WaitForChild("RateLimiter"))
local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local CoreAlarmService = require(script.Parent:WaitForChild("CoreAlarmService"))
local DockTrophyService = require(script.Parent:WaitForChild("DockTrophyService"))
local DockVisualProgressionService =
	require(script.Parent:WaitForChild("DockVisualProgressionService"))
local CrewService = require(script.Parent:WaitForChild("CrewService"))
-- O76: Spielzeug-Docks auf der Insel (nur Optik)
local IslandDock = require(script.Parent.Parent:WaitForChild("world"):WaitForChild("IslandDock"))
local QuestService = require(script.Parent:WaitForChild("QuestService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local WorldEventService = require(script.Parent:WaitForChild("WorldEventService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

type SocketVisual = {
	pedestal: BasePart,
	prompt: ProximityPrompt,
	label: TextLabel,
	coreMesh: BasePart?,
}

type DockSlot = {
	index: number,
	owner: Player?,
	platform: BasePart,
	spawnPad: BasePart,
	ownerLabel: TextLabel,
	statusBoardLabel: TextLabel,
	sellZone: BasePart,
	sellFlashLabel: TextLabel?,
	sellSparkEmitter: ParticleEmitter?,
	sellGlowLight: PointLight?,
	sellFlashToken: number,
	shieldBarrier: BasePart,
	warningBeacon: BasePart,
	sockets: { SocketVisual },
}

local DockService = {}
local _docks: { DockSlot } = {}
local _sellDebounce: { [Player]: number } = {}

-- auf der Spielzeug-Insel ist das Dock ein flaches Feld statt einer Industrie-Schmelze
local SELL_TITLE = if FeatureFlags.NEW_ISLAND then "VERKAUF" else "SCHMELZE"
local SELL_IDLE = if FeatureFlags.NEW_ISLAND then "$\nVERKAUF" else "SCHMELZE\nBEREIT"
local _toggleShieldLimiter = RateLimiter.new(4, 2)
local _updateDockShieldVisual: (dock: DockSlot) -> ()

local function _createBillboard(
	parent: Instance,
	text: string,
	size: UDim2,
	offset: Vector3,
	textColor: Color3,
	maxDistance: number?
): TextLabel
	local bb = Instance.new("BillboardGui")
	bb.Size = size
	bb.StudsOffset = offset
	bb.AlwaysOnTop = false
	bb.MaxDistance = maxDistance or 42
	bb.LightInfluence = 0
	bb.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(16, 20, 26)
	label.BackgroundTransparency = 0.2
	label.Text = text
	label.TextColor3 = textColor
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = bb

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 5)
	pad.PaddingRight = UDim.new(0, 5)
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 2)
	pad.Parent = label

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label

	return label
end

local function _refreshSocketVisual(dock: DockSlot, socketIndex: number, player: Player?): ()
	local socket = dock.sockets[socketIndex]
	if not socket then
		return
	end

	if socket.coreMesh then
		socket.coreMesh:Destroy()
		socket.coreMesh = nil
	end

	local session = if player then PlayerDataService.get(player) else nil
	local coreItem = if session then session.socketCores[socketIndex] else nil

	if coreItem then
		local corePart = Instance.new("Part")
		corePart.Name = "SocketedCore"
		corePart.Size = Vector3.new(3, 3, 3)
		corePart.Material = Enum.Material.Neon
		-- der gewoehnliche Kern ist grau und leuchtete als weisser Fleck: die Trophaee ist orange
		local coreColor = if coreItem.mutationId == nil or coreItem.mutationId == "Normal"
			then Color3.fromRGB(255, 150, 30)
			else coreItem.mutationColor or Color3.fromRGB(0, 235, 255)
		corePart.Color = coreColor
		corePart.Anchored = true
		corePart.CanCollide = false
		corePart.CFrame = socket.pedestal.CFrame * CFrame.new(0, 2.2, 0)
		corePart.Parent = socket.pedestal
		if coreItem.mutationId then
			MutationConfig.applyVisuals(corePart, MutationConfig.get(coreItem.mutationId))
			corePart.Color = coreColor
		end
		local coreAsset = if coreItem.passiveCashPerSec >= 15
			then AssetRegistry.NAMES.CoreAbyssal
			else AssetRegistry.NAMES.CoreStandard
		AssetRegistry.attachVisualToPart(coreAsset, corePart, { color = coreColor })
		socket.coreMesh = corePart

		socket.prompt:SetAttribute("EmptySocket", false)
		socket.prompt.ActionText = "Kern aufnehmen"
		socket.prompt.ObjectText =
			string.format("%s (+$%d/s)", coreItem.name, coreItem.passiveCashPerSec)
		socket.label.Text = string.format("S%d · +$%d/s", socketIndex, coreItem.passiveCashPerSec)
		socket.label.TextColor3 = Color3.fromRGB(80, 255, 255)
		socket.label.Visible = true
	else
		socket.prompt:SetAttribute("EmptySocket", true)
		socket.prompt.ActionText = "Kern platzieren"
		socket.prompt.ObjectText = string.format("Sockel %d (Leer)", socketIndex)
		socket.label.Text = string.format("S%d · LEER", socketIndex)
		socket.label.TextColor3 = Color3.fromRGB(190, 210, 220)
		-- leere Sockel nicht beschriften: die drei Schilder lagen uebereinander
		socket.label.Visible = false
	end
end

local function _handleSellTouch(dock: DockSlot, hit: BasePart): ()
	local character = hit.Parent
	if not character or not character:IsA("Model") then
		return
	end
	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end

	local now = os.clock()
	if _sellDebounce[player] and now - _sellDebounce[player] < 0.5 then
		return
	end
	_sellDebounce[player] = now

	if dock.owner ~= player then
		return
	end

	local session = PlayerDataService.get(player)
	if not session or #session.carriedItems == 0 then
		return
	end

	local soldValue = 0
	local soldCount = 0
	local remainingCores: { PlayerDataService.CarriedItem } = {}

	for _, item in ipairs(session.carriedItems) do
		if item.isCore then
			table.insert(remainingCores, item)
		else
			soldValue += item.value
			soldCount += 1
		end
	end

	if soldCount == 0 then
		PlayerDataService.sendToast(
			player,
			"Kerne auf den blauen Sockeln platzieren!",
			Color3.fromRGB(100, 235, 255)
		)
		return
	end

	session.carriedItems = remainingCores
	local finalCash = math.floor(
		soldValue
			* PlayerDataService.getCashMultiplier(player)
			* WorldEventService.getActiveCashMultiplier()
			* (if PlayerDataService.hasSkill(player, "Tyc_TurretPower") then 1.1 else 1)
	)
	PlayerDataService.addCash(player, finalCash)
	AnalyticsService.logEconomySource(player, finalCash, "ScrapSale", "DockSell")
	AnalyticsService.logOnboardingStep(player, 3, "FirstScrapSold")
	PlayerDataService.addProgress(player, "salesCount")
	QuestService.recordProgress(player, "SellCargo3", 1)
	PlayerDataService.addSeasonXp(player, 8)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	DockVisualProgressionService.refreshPlayerHangar(player)
	PlayerDataService.sync(player)
	if dock.sellSparkEmitter and dock.sellSparkEmitter.Parent then
		dock.sellSparkEmitter:Emit(32)
	end
	dock.sellFlashToken += 1
	local token = dock.sellFlashToken
	if dock.sellGlowLight and dock.sellGlowLight.Parent then
		dock.sellGlowLight.Brightness = 4.5
		dock.sellGlowLight.Range = 20
		task.delay(0.45, function()
			if
				dock.sellFlashToken == token
				and dock.sellGlowLight
				and dock.sellGlowLight.Parent
			then
				dock.sellGlowLight.Brightness = 2.2
				dock.sellGlowLight.Range = 14
			end
		end)
	end
	if dock.sellFlashLabel and dock.sellFlashLabel.Parent then
		dock.sellFlashLabel.Text = string.format("%s\n+$%d", SELL_TITLE, finalCash)
		dock.sellFlashLabel.TextColor3 = Color3.fromRGB(130, 255, 145)
		task.delay(1.6, function()
			if
				dock.sellFlashToken == token
				and dock.sellFlashLabel
				and dock.sellFlashLabel.Parent
			then
				dock.sellFlashLabel.Text = SELL_IDLE
				dock.sellFlashLabel.TextColor3 = Color3.fromRGB(255, 195, 95)
			end
		end)
	end
	Remotes.get("WorldEventPulse"):FireClient(player, {
		kind = "SmelterPayout",
		position = dock.sellZone.Position,
		radius = 6,
		color = Color3.fromRGB(255, 165, 45),
	})
	-- O76: der Client zeigt selbst den Stempel "VERKAUFT!"
	if not FeatureFlags.NEW_CUT then
		PlayerDataService.sendToast(
			player,
			string.format("+$%d (%d× Schrott verkauft!)", finalCash, soldCount),
			Color3.fromRGB(100, 255, 130)
		)
	end
end

local _socketLimiter = SecurityAudit.createLimiter("DockSocket", 3, 2)

local function _handleSocketPrompt(dock: DockSlot, socketIndex: number, player: Player): ()
	-- gilt auch fuer den eigenen Sockel: lebendig, nah genug, nicht in Dauerschleife
	local pedestal = dock.sockets[socketIndex].pedestal
	if
		not _socketLimiter.consume(player)
		or not SecurityAudit.isWithinDistance(player, pedestal.Position, 16, "DockSocket")
	then
		return
	end
	if dock.owner ~= nil and dock.owner ~= player then
		local owner = dock.owner :: Player
		if CrewService.areCrewmates(owner, player) then
			PlayerDataService.sendToast(
				player,
				"Crew-Mitglieder können nicht bestohlen werden!",
				Color3.fromRGB(110, 255, 145)
			)
			return
		end
		if PlayerDataService.isDockShieldActive(owner) then
			PlayerDataService.sendToast(
				player,
				"Dock-Schild aktiv! Kein Diebstahl möglich.",
				Color3.fromRGB(255, 100, 100)
			)
			return
		end

		local ownerSession = PlayerDataService.get(owner)
		local thiefSession = PlayerDataService.get(player)
		if not ownerSession or not thiefSession then
			return
		end

		local targetCore = ownerSession.socketCores[socketIndex]
		if not targetCore then
			PlayerDataService.sendToast(
				player,
				"Dieser Sockel ist leer!",
				Color3.fromRGB(255, 195, 80)
			)
			return
		end

		local character = player.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if not hrp or not hrp:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
			return
		end

		if (hrp.Position - dock.sockets[socketIndex].pedestal.Position).Magnitude > 12 then
			return
		end

		-- Tresor-Sockel (+3s Vorwarnzeit bevor Diebstahl durchgeht; -50% mit Tresor-Knacker)
		if PlayerDataService.ownsDefense(owner, "VaultSocket") then
			local breachTime = if PlayerDataService.hasSkill(player, "Phan_VaultBreak")
				then 1.5
				else 3.0
			local breachAttr = "VaultBreach_" .. tostring(player.UserId)
			local breachAt = (
				dock.sockets[socketIndex].pedestal:GetAttribute(breachAttr) :: number?
			) or 0
			local nowTime = os.clock()
			if breachAt == 0 or nowTime - breachAt > 8 then
				dock.sockets[socketIndex].pedestal:SetAttribute(breachAttr, nowTime)
				PlayerDataService.sendToast(
					player,
					string.format(
						"Tresor-Sockel! Warte %.1fs und drücke erneut zum Klauen!",
						breachTime
					),
					Color3.fromRGB(245, 200, 65)
				)
				PlayerDataService.sendToast(
					owner,
					string.format(
						"TRESOR-ALARM! %s knackt Sockel %d!",
						player.DisplayName,
						socketIndex
					),
					Color3.fromRGB(255, 85, 85)
				)
				return
			elseif nowTime - breachAt < breachTime then
				PlayerDataService.sendToast(
					player,
					string.format(
						"Tresor wird geknackt... noch %.1fs!",
						breachTime - (nowTime - breachAt)
					),
					Color3.fromRGB(245, 200, 65)
				)
				return
			end
			dock.sockets[socketIndex].pedestal:SetAttribute(breachAttr, nil)
		end

		local thiefWeight = PlayerDataService.getCarriedWeight(player)
		local thiefMax = PlayerDataService.getMaxWeight(player)
		if thiefWeight + targetCore.weight > thiefMax then
			PlayerDataService.sendToast(
				player,
				string.format("Zu schwer für gestohlenen Kern (%dkg)!", targetCore.weight),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end

		local okLock = SecurityAudit.withTransferLock(owner, function()
			if not ownerSession.socketCores[socketIndex] then
				return false
			end
			PlayerDataService.persistSocketCore(owner, socketIndex, nil)
			table.insert(thiefSession.carriedItems, targetCore)
			thiefSession.snatchImmuneUntil = os.clock() + TitanConfig.SNATCH_IMMUNITY_DURATION
			return true
		end)
		if not okLock then
			return
		end

		_refreshSocketVisual(dock, socketIndex, owner)
		DockVisualProgressionService.refreshPlayerHangar(owner)
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		CoreAlarmService.refreshCoreCarriers()
		QuestService.recordProgress(player, "StealCore1", 1)
		PlayerDataService.sync(owner)
		PlayerDataService.sync(player)

		Remotes.get("SabotageFeedback"):FireClient(owner, {
			isDockAlarm = true,
			alarmText = string.format(
				"ALARM! %s hat deinen Kern von Sockel %d gestohlen!",
				player.DisplayName,
				socketIndex
			),
		})
		CrewService.notifyCrewDockAlarm(owner, player.DisplayName, socketIndex)
		PlayerDataService.sendToast(
			owner,
			string.format("DIEBSTAHL! %s klaut deinen Kern!", player.DisplayName),
			Color3.fromRGB(255, 55, 55)
		)
		PlayerDataService.sendToast(
			player,
			string.format("Kern von %s gestohlen! Lauf zu deinem Dock!", owner.DisplayName),
			Color3.fromRGB(0, 240, 255)
		)
		return
	end

	if dock.owner ~= player then
		PlayerDataService.sendToast(
			player,
			"Dieses Dock gehört niemandem!",
			Color3.fromRGB(255, 100, 100)
		)
		return
	end

	local session = PlayerDataService.get(player)
	if not session then
		return
	end

	local existingCore = session.socketCores[socketIndex]
	if existingCore then
		-- Kern zurück ins Inventar nehmen, wenn Gewicht passt
		local currentWeight = PlayerDataService.getCarriedWeight(player)
		local maxWeight = PlayerDataService.getMaxWeight(player)
		if currentWeight + existingCore.weight > maxWeight then
			PlayerDataService.sendToast(
				player,
				string.format("Zu schwer für Kern (%dkg)!", existingCore.weight),
				Color3.fromRGB(255, 95, 95)
			)
			return
		end

		SecurityAudit.withTransferLock(player, function()
			PlayerDataService.persistSocketCore(player, socketIndex, nil)
			table.insert(session.carriedItems, existingCore)
			return true
		end)
		_refreshSocketVisual(dock, socketIndex, player)
		DockVisualProgressionService.refreshPlayerHangar(player)
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		CoreAlarmService.refreshCoreCarriers()
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			"Kern vom Sockel genommen.",
			Color3.fromRGB(160, 235, 255)
		)
		return
	end

	-- Ersten getragenen Kern suchen & platzieren
	local coreIdx: number? = nil
	for i, item in ipairs(session.carriedItems) do
		if item.isCore then
			coreIdx = i
			break
		end
	end

	if not coreIdx then
		PlayerDataService.sendToast(
			player,
			"Du trägst keinen Titan-Kern!",
			Color3.fromRGB(255, 200, 90)
		)
		return
	end

	local coreItem = table.remove(session.carriedItems, coreIdx :: number)
	if not coreItem then
		return
	end

	SecurityAudit.withTransferLock(player, function()
		PlayerDataService.persistSocketCore(player, socketIndex, coreItem)
		return true
	end)
	AnalyticsService.logOnboardingStep(player, 5, "FirstCoreSocketed")
	WorldBuilderService.triggerCoreExtractionPodPulse(dock.index)
	_refreshSocketVisual(dock, socketIndex, player)
	_updateDockShieldVisual(dock)
	DockVisualProgressionService.refreshPlayerHangar(player)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	CoreAlarmService.refreshCoreCarriers()
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		string.format("Kern aktiv! +$%d/s passives Einkommen!", coreItem.passiveCashPerSec),
		Color3.fromRGB(80, 255, 255)
	)
end

local function _makeDockPart(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	parent: Instance,
	canCollide: boolean?
): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = if canCollide ~= nil then canCollide else true
	p.Material = material
	p.Color = color
	p.Parent = parent
	return p
end

local function _hideProceduralModel(model: Model): ()
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Transparency = 1
			desc.CanCollide = false
		elseif desc:IsA("Light") then
			desc.Enabled = false
		end
	end
end

local function _buildDockGantryCrane(dockModel: Model, dockCF: CFrame): ()
	local gantryModel = Instance.new("Model")
	gantryModel.Name = "DockCraneGantry"
	gantryModel.Parent = dockModel

	local proc = Instance.new("Model")
	proc.Name = "ProceduralGantry"
	proc.Parent = gantryModel

	local steelDark = Color3.fromRGB(48, 54, 64)
	local steelAmber = Color3.fromRGB(212, 152, 54)
	local centerZ = -4.5
	local topY = 12.6

	-- 2 Stahl-A-Frame-Beine (links außen & rechts vom Trichter)
	for sideIdx, xPos in ipairs({ -10.2, -2.0 }) do
		local sideTag = if sideIdx == 1 then "L" else "R"
		for strutIdx, zBase in ipairs({ centerZ - 3.6, centerZ + 3.6 }) do
			local basePos = Vector3.new(xPos, 0.8, zBase)
			local topPos = Vector3.new(xPos, topY, centerZ)
			local delta = topPos - basePos
			local legCF = dockCF * CFrame.lookAt((basePos + topPos) * 0.5, topPos)
			_makeDockPart(
				string.format("GantryLeg_%s_%d", sideTag, strutIdx),
				Vector3.new(0.75, 0.75, delta.Magnitude),
				legCF,
				steelAmber,
				Enum.Material.Metal,
				proc
			)
		end
		_makeDockPart(
			"GantryCrossbar_" .. sideTag,
			Vector3.new(0.6, 0.6, 4.4),
			dockCF * CFrame.new(xPos, 5.8, centerZ),
			steelDark,
			Enum.Material.Metal,
			proc
		)
	end

	-- Fachwerk-Trägerbrücke oben
	_makeDockPart(
		"GantryBridgeLower",
		Vector3.new(9.2, 0.75, 1.3),
		dockCF * CFrame.new(-6.1, topY, centerZ),
		steelAmber,
		Enum.Material.Metal,
		proc
	)
	_makeDockPart(
		"GantryBridgeUpper",
		Vector3.new(9.2, 0.5, 1.1),
		dockCF * CFrame.new(-6.1, topY + 1.35, centerZ),
		steelDark,
		Enum.Material.Metal,
		proc
	)
	for t = -3, 3 do
		local tx = -6.1 + t * 1.2
		_makeDockPart(
			"GantryTrussStrut_" .. tostring(t + 4),
			Vector3.new(0.28, 1.35, 0.28),
			dockCF
				* CFrame.new(tx, topY + 0.68, centerZ)
				* CFrame.Angles(0, 0, math.rad(if t % 2 == 0 then 28 else -28)),
			steelAmber,
			Enum.Material.Metal,
			proc,
			false
		)
	end

	-- Laufkatze, Seil & Hakenblock
	_makeDockPart(
		"GantryTrolley",
		Vector3.new(2.2, 0.9, 1.8),
		dockCF * CFrame.new(-5.5, topY - 0.65, centerZ),
		steelDark,
		Enum.Material.Metal,
		proc,
		false
	)
	_makeDockPart(
		"GantryCable",
		Vector3.new(0.22, 4.4, 0.22),
		dockCF * CFrame.new(-5.5, topY - 3.2, centerZ),
		Color3.fromRGB(36, 40, 48),
		Enum.Material.Metal,
		proc,
		false
	)
	local hookBlock = _makeDockPart(
		"GantryHookBlock",
		Vector3.new(1.2, 1.3, 0.9),
		dockCF * CFrame.new(-5.5, topY - 5.7, centerZ),
		Color3.fromRGB(232, 180, 42),
		Enum.Material.Metal,
		proc,
		false
	)
	_makeDockPart(
		"GantryHookTip",
		Vector3.new(0.45, 0.9, 0.45),
		hookBlock.CFrame * CFrame.new(0, -0.95, 0),
		steelDark,
		Enum.Material.Metal,
		proc,
		false
	)

	-- Leuchtende Amber-Warnleuchte + PointLight
	local beacon = _makeDockPart(
		"GantryWarningBeacon",
		Vector3.new(0.95, 0.95, 0.95),
		dockCF * CFrame.new(-6.1, topY + 2.05, centerZ),
		Color3.fromRGB(255, 175, 40),
		Enum.Material.Neon,
		proc,
		false
	)
	beacon.Shape = Enum.PartType.Ball
	local beaconLight = Instance.new("PointLight")
	beaconLight.Color = Color3.fromRGB(255, 175, 40)
	beaconLight.Range = 16
	beaconLight.Brightness = 2
	beaconLight.Parent = beacon

	if
		AssetRegistry.cloneVisual(
			AssetRegistry.NAMES.DockCraneGantry,
			dockCF * CFrame.new(-6.1, 0.7, centerZ), -- Modell-Ursprung liegt unten: Fuesse auf die Plattform
			gantryModel
		)
	then
		_hideProceduralModel(proc)
		-- Kopfplatten verbinden Beine und Bruecke, sonst klafft dazwischen ein Spalt
		for _, x in { -9.3, -2.9 } do
			_makeDockPart(
				"GantryHeadPlate",
				Vector3.new(1, 0.4, 2.9),
				dockCF * CFrame.new(x, 6.9, centerZ),
				steelDark,
				Enum.Material.Metal,
				gantryModel
			)
		end
	end
end

local function _buildScrapSmelterHopper(
	dockModel: Model,
	dockCF: CFrame
): (BasePart, TextLabel, ParticleEmitter, PointLight)
	local hopperModel = Instance.new("Model")
	hopperModel.Name = "ScrapSmelterHopper"
	hopperModel.Parent = dockModel

	local proc = Instance.new("Model")
	proc.Name = "ProceduralHopper"
	proc.Parent = hopperModel

	local centerCF = dockCF * CFrame.new(-5.5, 0.7, -4.5)

	-- Glühendes Neon-Schmelzbett + PointLight
	local glowBed = _makeDockPart(
		"SmelterGlowBed",
		Vector3.new(5.4, 0.35, 5.4),
		centerCF * CFrame.new(0, 0.18, 0),
		Color3.fromRGB(255, 115, 30),
		Enum.Material.Neon,
		proc,
		false
	)
	local glowLight = Instance.new("PointLight")
	glowLight.Color = Color3.fromRGB(255, 130, 40)
	glowLight.Range = 14
	glowLight.Brightness = 2.2
	glowLight.Parent = glowBed

	-- 4 abgeschrägte dunkelstählerne Trichterwände
	local wallDefs = {
		{
			name = "HopperWall_N",
			offset = CFrame.new(0, 0.85, -3.1) * CFrame.Angles(math.rad(-26), 0, 0),
			size = Vector3.new(6.8, 1.5, 0.45),
		},
		{
			name = "HopperWall_S",
			offset = CFrame.new(0, 0.85, 3.1) * CFrame.Angles(math.rad(26), 0, 0),
			size = Vector3.new(6.8, 1.5, 0.45),
		},
		{
			name = "HopperWall_W",
			offset = CFrame.new(-3.1, 0.85, 0) * CFrame.Angles(0, 0, math.rad(26)),
			size = Vector3.new(0.45, 1.5, 6.8),
		},
		{
			name = "HopperWall_E",
			offset = CFrame.new(3.1, 0.85, 0) * CFrame.Angles(0, 0, math.rad(-26)),
			size = Vector3.new(0.45, 1.5, 6.8),
		},
	}
	for _, wd in ipairs(wallDefs) do
		_makeDockPart(
			wd.name,
			wd.size,
			centerCF * wd.offset,
			Color3.fromRGB(36, 40, 48),
			Enum.Material.DiamondPlate,
			proc
		)
	end

	-- Gelb-schwarzer Warnstreifen-Rand
	for sideIdx, edge in ipairs({
		{ pos = CFrame.new(0, 1.55, -3.45), size = Vector3.new(7.2, 0.24, 0.45) },
		{ pos = CFrame.new(0, 1.55, 3.45), size = Vector3.new(7.2, 0.24, 0.45) },
		{ pos = CFrame.new(-3.45, 1.55, 0), size = Vector3.new(0.45, 0.24, 7.2) },
		{ pos = CFrame.new(3.45, 1.55, 0), size = Vector3.new(0.45, 0.24, 7.2) },
	}) do
		local color = if sideIdx % 2 == 1
			then Color3.fromRGB(245, 190, 32)
			else Color3.fromRGB(26, 30, 36)
		_makeDockPart(
			"HopperHazardRim_" .. tostring(sideIdx),
			edge.size,
			centerCF * edge.pos,
			color,
			Enum.Material.Metal,
			proc,
			false
		)
	end

	-- Diegetisches SurfaceGui (LightInfluence = 0) an der Vorderseite (+Z Richtung SpawnPad)
	local displayPlate = _makeDockPart(
		"SmelterDisplayPlate",
		Vector3.new(4.8, 1.3, 0.25),
		centerCF * CFrame.new(0, 0.65, 3.55),
		Color3.fromRGB(20, 24, 30),
		Enum.Material.SmoothPlastic,
		hopperModel,
		false
	)
	local smelterGui = Instance.new("SurfaceGui")
	smelterGui.Name = "SmelterSurfaceGui"
	smelterGui.Face = Enum.NormalId.Back
	smelterGui.LightInfluence = 0
	smelterGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	smelterGui.PixelsPerStud = 36
	smelterGui.Parent = displayPlate

	local flashLabel = Instance.new("TextLabel")
	flashLabel.Size = UDim2.fromScale(1, 1)
	flashLabel.BackgroundColor3 = Color3.fromRGB(18, 22, 28)
	flashLabel.BackgroundTransparency = 0.08
	flashLabel.Text = SELL_IDLE
	flashLabel.TextColor3 = Color3.fromRGB(255, 195, 95)
	flashLabel.TextScaled = true
	flashLabel.Font = Enum.Font.GothamBold
	flashLabel.Parent = smelterGui

	-- Funktionales SellZone-Touch-Part (Name & Touch-Logik 100% erhalten)
	local sellZone = Instance.new("Part")
	sellZone.Name = "SellZone"
	sellZone.Size = Vector3.new(6.5, 1.2, 6.5)
	sellZone.CFrame = centerCF * CFrame.new(0, 0.75, 0)
	sellZone.Anchored = true
	sellZone.CanCollide = false
	sellZone.Transparency = 1
	sellZone.Parent = dockModel

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "SmelterSparks"
	sparks.Enabled = false
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 220, 110), Color3.fromRGB(255, 110, 30))
	sparks.Size = NumberSequence.new(0.28, 0.05)
	sparks.Lifetime = NumberRange.new(0.4, 0.85)
	sparks.Speed = NumberRange.new(10, 20)
	sparks.SpreadAngle = Vector2.new(38, 38)
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.LightEmission = 0.9
	sparks.Parent = sellZone

	if FeatureFlags.NEW_ISLAND then
		_hideProceduralModel(proc)
		local pad = _makeDockPart(
			"SellDisc",
			Vector3.new(0.3, 6.8, 6.8),
			centerCF * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(53, 201, 74),
			Enum.Material.SmoothPlastic,
			hopperModel,
			false
		)
		pad.Shape = Enum.PartType.Cylinder
		pad:SetAttribute("KeepColor", true)
		-- die Anzeige liegt flach auf dem Feld, von der Inselmitte aus aufrecht
		displayPlate.Size = Vector3.new(6, 0.1, 6)
		displayPlate.CFrame = centerCF * CFrame.new(0, 0.36, 0)
		displayPlate.Transparency = 1
		smelterGui.Face = Enum.NormalId.Top
		flashLabel.BackgroundTransparency = 1
		flashLabel.Font = Enum.Font.FredokaOne
		flashLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		flashLabel.TextStrokeTransparency = 0
		flashLabel.Rotation = -90
	elseif
		AssetRegistry.cloneVisual(AssetRegistry.NAMES.ScrapSmelterHopper, centerCF, hopperModel)
	then
		_hideProceduralModel(proc)
	end

	return sellZone, flashLabel, sparks, glowLight
end

local function _buildArena(): ()
	local arena = WorldBuilderService.getArenaFolder()

	-- 12 Spieler-Docks im Kreis auf Ebene 2 (Y = 18, Radius = 136)
	table.clear(_docks)
	for i = 1, TitanConfig.DOCK_COUNT do
		local angle = TitanConfig.dockAngle(i)
		local radius = if FeatureFlags.NEW_ISLAND
			then TitanConfig.ISLAND_DOCK_RADIUS
			else TitanConfig.DOCK_RADIUS
		local height = if FeatureFlags.NEW_ISLAND
			then TitanConfig.ISLAND_DOCK_HEIGHT
			else TitanConfig.DOCK_HEIGHT - 0.5
		local pos = Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
		local dockCF = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))

		local dockModel = Instance.new("Model")
		dockModel.Name = "Dock_" .. tostring(i)
		dockModel.Parent = arena

		local platform = Instance.new("Part")
		platform.Name = "Platform"
		platform.Size = Vector3.new(24, 1.4, 24)
		platform.CFrame = dockCF
		platform.Anchored = true
		platform.Material = Enum.Material.SmoothPlastic
		platform.Color = Color3.fromRGB(78, 84, 94)
		platform.Parent = dockModel

		-- Kran und Werkzeugkiste nur im alten Hafen: auf der Insel verdeckten sie die Sockel
		if not FeatureFlags.NEW_ISLAND then
			_buildDockGantryCrane(dockModel, dockCF)
		end

		-- Detail-Geländer & Werkzeugkiste
		for _, rx in ipairs({ -11.4, 11.4 }) do
			local rail = Instance.new("Part")
			rail.Name = "SafetyRail"
			rail.Size = Vector3.new(0.5, 2.2, 16)
			rail.CFrame = dockCF * CFrame.new(rx, 1.8, -2)
			rail.Anchored = true
			rail.Material = Enum.Material.Metal
			rail.Color = Color3.fromRGB(230, 184, 48)
			rail.Parent = dockModel
		end

		local toolbox = Instance.new("Part")
		toolbox.Name = "ToolboxProp"
		toolbox.Size = Vector3.new(2.4, 1.3, 1.4)
		toolbox.CFrame = dockCF * CFrame.new(-9.2, 1.35, 3) -- neben dem Kranbein, nicht darin
		toolbox.Anchored = true
		toolbox.Material = Enum.Material.Metal
		toolbox.Color = Color3.fromRGB(196, 90, 50)
		toolbox.Parent = if FeatureFlags.NEW_ISLAND then nil else dockModel

		-- Diegetische 3D-Status-Tafel (SurfaceGui)
		local statusBoard = Instance.new("Part")
		statusBoard.Name = "DockStatusBoard"
		statusBoard.Size = Vector3.new(8.5, 4.2, 0.6)
		statusBoard.CFrame = dockCF * CFrame.new(0, 3.2, -11.2)
		statusBoard.Anchored = true
		statusBoard.Material = Enum.Material.SmoothPlastic
		statusBoard.Color = Color3.fromRGB(20, 24, 32)
		-- auf der Insel zeigt das Torschild Name und Geld: die Tafel doppelt es nur
		statusBoard.Parent = if FeatureFlags.NEW_ISLAND then nil else dockModel

		local consoleVis = if FeatureFlags.NEW_ISLAND
			then nil
			else AssetRegistry.cloneVisual(
				AssetRegistry.NAMES.DockControlConsole,
				statusBoard.CFrame * CFrame.new(0, -2.5, 0), -- Ursprung unten: steht auf der Plattform
				dockModel
			)
		if consoleVis then
			statusBoard.Transparency = 1
			statusBoard.CanCollide = false
			statusBoard.CFrame = statusBoard.CFrame * CFrame.new(0, 0, -0.08)
		end

		local boardGui = Instance.new("SurfaceGui")
		boardGui.Face = Enum.NormalId.Back
		boardGui.LightInfluence = 0
		boardGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		boardGui.PixelsPerStud = 32
		boardGui.Parent = statusBoard

		local statusBoardLabel = Instance.new("TextLabel")
		statusBoardLabel.Size = UDim2.fromScale(1, 1)
		statusBoardLabel.BackgroundColor3 = Color3.fromRGB(16, 19, 25)
		statusBoardLabel.Text = string.format("DOCK #%d\nFREI\n+$0/s", i)
		statusBoardLabel.TextColor3 = Color3.fromRGB(185, 200, 220)
		statusBoardLabel.TextScaled = true
		statusBoardLabel.Font = Enum.Font.GothamBold
		statusBoardLabel.Parent = boardGui

		local spawnPad = Instance.new("Part")
		spawnPad.Name = "SpawnPad"
		spawnPad.Size = Vector3.new(4, 0.3, 4)
		spawnPad.CFrame = dockCF * CFrame.new(0, 0.75, 4)
		spawnPad.Anchored = true
		spawnPad.CanCollide = false
		spawnPad.Material = Enum.Material.Neon
		spawnPad.Color = Color3.fromRGB(90, 160, 255)
		spawnPad.Transparency = 0.5
		spawnPad.Parent = dockModel

		local ownerLabel = _createBillboard(
			platform,
			string.format("DOCK #%d (Frei)", i),
			UDim2.fromOffset(150, 26),
			Vector3.new(0, 6.2, 0),
			Color3.fromRGB(220, 225, 235),
			42
		)

		local sellZone, sellFlashLabel, sellSparkEmitter, sellGlowLight =
			_buildScrapSmelterHopper(dockModel, dockCF)

		local sockets: { SocketVisual } = {}
		for s = 1, TitanConfig.SOCKET_COUNT + 1 do
			local xOffset = if s <= TitanConfig.SOCKET_COUNT then (1.5 + (s - 1) * 3.8) else -1.8
			local pedestal = Instance.new("Part")
			pedestal.Name = "Socket_" .. tostring(s)
			pedestal.Size = Vector3.new(2.8, 1.8, 2.8)
			pedestal.CFrame = dockCF * CFrame.new(xOffset, 1.5, -5.5)
			pedestal.Anchored = true
			pedestal.Material = Enum.Material.Metal
			pedestal.Color = if s <= TitanConfig.SOCKET_COUNT
				then Color3.fromRGB(45, 95, 120)
				else Color3.fromRGB(30, 35, 42)
			pedestal.Transparency = if s <= TitanConfig.SOCKET_COUNT then 0 else 0.72
			pedestal.Parent = dockModel

			-- von oben lesbar: hier kommt ein Kern hin
			if s <= TitanConfig.SOCKET_COUNT then
				local top = Instance.new("SurfaceGui")
				top.Face = Enum.NormalId.Top
				top.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				top.PixelsPerStud = 40
				top.LightInfluence = 0
				top.Parent = pedestal
				local mark = Instance.new("TextLabel")
				mark.Size = UDim2.fromScale(1, 1)
				mark.BackgroundTransparency = 1
				mark.Font = Enum.Font.FredokaOne
				mark.Text = "◆\nKERN"
				mark.TextColor3 = Color3.fromRGB(150, 245, 255)
				mark.TextStrokeTransparency = 0
				mark.TextScaled = true
				mark.Rotation = -90 -- so steht das Wort von der Inselmitte aus aufrecht
				mark.Parent = top
			end

			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "SocketPrompt"
			prompt:SetAttribute("EmptySocket", true)
			prompt.ActionText = "Kern platzieren"
			prompt.ObjectText = if s <= TitanConfig.SOCKET_COUNT
				then string.format("Sockel %d (Leer)", s)
				else "Bonus-Sockel 4 (Tycoon-Skill)"
			prompt.MaxActivationDistance = 9
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			prompt.Enabled = s <= TitanConfig.SOCKET_COUNT
			prompt.Parent = pedestal

			local socketLabel = _createBillboard(
				pedestal,
				string.format("S%d · LEER", s),
				UDim2.fromOffset(82, 22),
				Vector3.new(0, 2.5, 0),
				Color3.fromRGB(190, 210, 220),
				22
			)

			socketLabel.Visible = false

			table.insert(sockets, {
				pedestal = pedestal,
				prompt = prompt,
				label = socketLabel,
				coreMesh = nil,
			})
		end

		local shieldBarrier = Instance.new("Part")
		shieldBarrier.Name = "ShieldBarrier"
		shieldBarrier.Size = Vector3.new(13.5, 6.5, 5.5)
		shieldBarrier.CFrame = dockCF * CFrame.new(5.2, 3.8, -5.5)
		shieldBarrier.Anchored = true
		shieldBarrier.CanCollide = false
		shieldBarrier.Material = Enum.Material.ForceField
		shieldBarrier.Color = Color3.fromRGB(70, 210, 255)
		shieldBarrier.Transparency = 0.55
		shieldBarrier.Parent = dockModel

		local warningBeacon = Instance.new("Part")
		warningBeacon.Name = "WarningBeacon"
		warningBeacon.Shape = Enum.PartType.Ball
		warningBeacon.Size = Vector3.new(1.8, 1.8, 1.8)
		warningBeacon.CFrame = dockCF * CFrame.new(8.5, 3.5, 8.5)
		warningBeacon.Anchored = true
		warningBeacon.CanCollide = false
		warningBeacon.Material = Enum.Material.Neon
		warningBeacon.Color = Color3.fromRGB(70, 210, 255)
		warningBeacon.Transparency = 0.7
		warningBeacon.Parent = dockModel

		local beaconPost = Instance.new("Part")
		beaconPost.Name = "BeaconPost"
		beaconPost.Size = Vector3.new(0.35, 2, 0.35)
		beaconPost.CFrame = dockCF * CFrame.new(8.5, 1.7, 8.5)
		beaconPost.Anchored = true
		beaconPost.CanCollide = false
		beaconPost.Material = Enum.Material.Metal
		beaconPost.Color = Color3.fromRGB(48, 54, 64)
		beaconPost.Parent = dockModel

		-- ohne Raubzuege sind Schutzkasten und Alarmlampe nur im Weg
		if FeatureFlags.NEW_ISLAND and not FeatureFlags.DOCK_DEFENSE then
			shieldBarrier.Parent = nil
			warningBeacon.Parent = nil
			beaconPost.Parent = nil
		end

		local dockSlot: DockSlot = {
			index = i,
			owner = nil,
			platform = platform,
			spawnPad = spawnPad,
			ownerLabel = ownerLabel,
			statusBoardLabel = statusBoardLabel,
			sellZone = sellZone,
			sellFlashLabel = sellFlashLabel,
			sellSparkEmitter = sellSparkEmitter,
			sellGlowLight = sellGlowLight,
			sellFlashToken = 0,
			shieldBarrier = shieldBarrier,
			warningBeacon = warningBeacon,
			sockets = sockets,
		}

		sellZone.Touched:Connect(function(hit: BasePart)
			_handleSellTouch(dockSlot, hit)
		end)

		for sIdx, socketVisual in ipairs(sockets) do
			socketVisual.prompt.Triggered:Connect(function(player: Player)
				_handleSocketPrompt(dockSlot, sIdx, player)
			end)
		end

		table.insert(_docks, dockSlot)
	end
end

_updateDockShieldVisual = function(dock: DockSlot): ()
	local owner = dock.owner
	if not owner then
		dock.shieldBarrier.Transparency = 1
		dock.warningBeacon.Transparency = 0.8
		dock.warningBeacon.Color = Color3.fromRGB(120, 130, 140)
		dock.statusBoardLabel.Text = string.format("DOCK #%d\nFREIES DOCK\n+$0/s", dock.index)
		dock.statusBoardLabel.TextColor3 = Color3.fromRGB(165, 175, 190)
		return
	end

	local session = PlayerDataService.get(owner)
	if not session then
		return
	end

	local passive = PlayerDataService.getPassiveIncome(owner)
	if os.clock() < session.shieldOutageUntil then
		dock.shieldBarrier.Transparency = 1
		dock.warningBeacon.Transparency = 0
		dock.warningBeacon.Color = Color3.fromRGB(255, 50, 50)
		dock.statusBoardLabel.Text =
			string.format("%s\nACHTUNG: OFFEN!\n+$%d/s", owner.DisplayName, passive)
		dock.statusBoardLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
	elseif session.shieldVoluntaryOff then
		dock.shieldBarrier.Transparency = 1
		dock.warningBeacon.Transparency = 0
		dock.warningBeacon.Color = Color3.fromRGB(255, 215, 45)
		dock.statusBoardLabel.Text =
			string.format("%s\nOVERCHARGE 2× (OFFEN)\n+$%d/s", owner.DisplayName, passive)
		dock.statusBoardLabel.TextColor3 = Color3.fromRGB(255, 215, 65)
	else
		dock.shieldBarrier.Transparency = 0.55
		dock.warningBeacon.Transparency = 0.65
		dock.warningBeacon.Color = Color3.fromRGB(70, 210, 255)
		dock.statusBoardLabel.Text =
			string.format("%s\nGESCHÜTZT\n+$%d/s", owner.DisplayName, passive)
		dock.statusBoardLabel.TextColor3 = Color3.fromRGB(85, 235, 255)
	end
end

function DockService.refreshBonusSocket(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session or session.dockIndex <= 0 then
		return
	end
	local dock = _docks[session.dockIndex]
	if not dock then
		return
	end
	local bonusIdx = TitanConfig.SOCKET_COUNT + 1
	local bonusSocket = dock.sockets[bonusIdx]
	if not bonusSocket then
		return
	end

	local unlocked = PlayerDataService.hasSkill(player, "Tyc_BonusSocket")
	bonusSocket.pedestal.Transparency = if unlocked then 0 else 0.72
	bonusSocket.pedestal.Color = if unlocked
		then Color3.fromRGB(165, 130, 40)
		else Color3.fromRGB(30, 35, 42)
	bonusSocket.prompt.Enabled = unlocked

	if not unlocked and session.socketCores[bonusIdx] then
		local removedCore = session.socketCores[bonusIdx]
		PlayerDataService.persistSocketCore(player, bonusIdx, nil)
		if removedCore then
			table.insert(session.profile.coreInventory, removedCore)
		end
	end

	_refreshSocketVisual(dock, bonusIdx, player)
	_updateDockShieldVisual(dock)
	DockVisualProgressionService.refreshPlayerHangar(player)
end

-- Legt einen Kern in den ersten freien Sockel; false, wenn keiner frei ist
function DockService.storeCore(player: Player, core: CarryService.CarriedItem): boolean
	local session = PlayerDataService.get(player)
	local dock = session and _docks[session.dockIndex]
	if not session or not dock then
		return false
	end
	for index = 1, TitanConfig.SOCKET_COUNT do
		if not session.socketCores[index] then
			PlayerDataService.persistSocketCore(player, index, core)
			_refreshSocketVisual(dock, index, player)
			DockVisualProgressionService.refreshPlayerHangar(player)
			return true
		end
	end
	return false
end

function DockService.refreshDockShieldVisual(player: Player): ()
	for _, dock in ipairs(_docks) do
		if dock.owner == player then
			_updateDockShieldVisual(dock)
			return
		end
	end
end

function DockService.triggerKoShieldOutage(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	session.shieldOutageUntil = os.clock() + TitanConfig.DOCK_KO_SHIELD_OUTAGE
	DockService.refreshDockShieldVisual(player)
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		string.format(
			"K.O.! Dein Dock-Schild ist %ds ausgefallen!",
			TitanConfig.DOCK_KO_SHIELD_OUTAGE
		),
		Color3.fromRGB(255, 70, 70)
	)

	task.delay(TitanConfig.DOCK_KO_SHIELD_OUTAGE + 0.1, function()
		if player.Parent then
			DockService.refreshDockShieldVisual(player)
			PlayerDataService.sync(player)
		end
	end)
end

local function _assignDock(player: Player): ()
	local session = PlayerDataService.ensureSession(player)
	if session.dockIndex > 0 or player.Parent ~= Players then
		return
	end

	-- Kerne aus dem Lager (alte Sockel-4-Faelle) zurueck in freie Sockel
	local stored = session.profile.coreInventory
	for index = 1, TitanConfig.SOCKET_COUNT do
		if #stored > 0 and not session.socketCores[index] then
			PlayerDataService.persistSocketCore(player, index, table.remove(stored))
		end
	end

	for _, dock in ipairs(_docks) do
		if dock.owner == nil then
			dock.owner = player
			session.dockIndex = dock.index
			dock.ownerLabel.Text = string.format("DOCK #%d — %s", dock.index, player.DisplayName)
			dock.ownerLabel.TextColor3 = Color3.fromRGB(115, 220, 255)
			for sIdx = 1, TitanConfig.SOCKET_COUNT + 1 do
				_refreshSocketVisual(dock, sIdx, player)
			end
			DockService.refreshBonusSocket(player)
			DockTrophyService.refreshTrophy(player)
			DockVisualProgressionService.refreshPlayerHangar(player)
			_updateDockShieldVisual(dock)
			PlayerDataService.sync(player)
			return
		end
	end
end

-- O76: gemeinsamer Trichter auf der Insel, verkauft fuer das Dock des Spielers
function DockService.handleFunnelTouch(hit: BasePart): ()
	local character = hit.Parent
	if not character or not character:IsA("Model") then
		return
	end
	local player = Players:GetPlayerFromCharacter(character)
	local session = player and PlayerDataService.get(player)
	local dock = session and _docks[session.dockIndex]
	if dock then
		_handleSellTouch(dock, hit)
	end
end

local function _teleportToDock(player: Player, character: Model): ()
	local session = PlayerDataService.ensureSession(player)
	if session.dockIndex <= 0 then
		return
	end
	local dock = _docks[session.dockIndex]
	if not dock then
		return
	end

	task.defer(function()
		local hrp = character:WaitForChild("HumanoidRootPart", 5)
		if hrp and hrp:IsA("BasePart") then
			if FeatureFlags.NEW_ISLAND then
				-- Alle starten am selben Platz und schauen auf den Titan
				local at = TitanConfig.ISLAND_SPAWN + Vector3.new(0, 4, 0)
				character:PivotTo(CFrame.lookAt(at, Vector3.new(0, at.Y, 0)))
			else
				character:PivotTo(dock.spawnPad.CFrame * CFrame.new(0, 3.5, 0))
			end
		end
	end)
end

local function _releaseDock(player: Player): ()
	_sellDebounce[player] = nil
	_toggleShieldLimiter:clear(player.UserId)
	for _, dock in ipairs(_docks) do
		if dock.owner == player then
			dock.owner = nil
			dock.ownerLabel.Text = string.format("DOCK #%d (Frei)", dock.index)
			dock.ownerLabel.TextColor3 = Color3.fromRGB(220, 225, 235)
			for sIdx = 1, TitanConfig.SOCKET_COUNT + 1 do
				_refreshSocketVisual(dock, sIdx, nil)
			end
			local bonusSocket = dock.sockets[TitanConfig.SOCKET_COUNT + 1]
			if bonusSocket then
				bonusSocket.pedestal.Transparency = 0.72
				bonusSocket.pedestal.Color = Color3.fromRGB(30, 35, 42)
				bonusSocket.prompt.Enabled = false
			end
			DockTrophyService.clearDock(dock.index)
			DockVisualProgressionService.clearPlayerHangar(player)
			_updateDockShieldVisual(dock)
		end
	end
end

-- Die Docks zeigen Name, Ausbau-Stufe und Verdienst ihres Besitzers
local function _updateIslandDocks(): ()
	for _, dock in ipairs(_docks) do
		local model = dock.platform.Parent
		local owner = dock.owner
		local session = owner and PlayerDataService.get(owner)
		if model and model:IsA("Model") then
			model:SetAttribute("OwnerUserId", if owner then owner.UserId else 0)
			-- Name und Verdienst stehen am Torbogen: alte Doppel-Schilder aus
			local oldSign = dock.ownerLabel:FindFirstAncestorOfClass("BillboardGui")
			if oldSign then
				oldSign.Enabled = false
			end
			local board = model:FindFirstChild("DockStatusBoard")
			local boardGui = board and board:FindFirstChildOfClass("SurfaceGui")
			if boardGui then
				boardGui.Enabled = false
			end
			IslandDock.update(model, {
				ownerName = if owner then owner.DisplayName else nil,
				stage = if owner then DockVisualProgressionService.getTierForPlayer(owner) else 1,
				cash = if session then session.cash else 0,
				passivePerSec = if owner then PlayerDataService.getPassiveIncome(owner) else 0,
			})
		end
	end
end

function DockService.init(): ()
	_buildArena()
	DockVisualProgressionService.init()

	Remotes.get("ToggleDockShield").OnServerEvent:Connect(function(player: Player)
		if not _toggleShieldLimiter:consume(player.UserId) then
			return
		end
		local session = PlayerDataService.get(player)
		if not session then
			return
		end
		if os.clock() < session.shieldOutageUntil then
			PlayerDataService.sendToast(
				player,
				"Schild im K.O.-Ausfall!",
				Color3.fromRGB(255, 85, 85)
			)
			return
		end

		session.shieldVoluntaryOff = not session.shieldVoluntaryOff
		DockService.refreshDockShieldVisual(player)
		PlayerDataService.sync(player)
		if session.shieldVoluntaryOff then
			PlayerDataService.sendToast(
				player,
				"OVERCHARGE AKTIV (2× Sockel-Geld)! Schild AUS!",
				Color3.fromRGB(255, 215, 50)
			)
		else
			PlayerDataService.sendToast(
				player,
				"Dock-Schild wieder AKTIV (1× Geld).",
				Color3.fromRGB(80, 230, 255)
			)
		end
	end)

	Players.PlayerAdded:Connect(function(player: Player)
		_assignDock(player)
		player.CharacterAdded:Connect(function(character: Model)
			_teleportToDock(player, character)
		end)
		if player.Character then
			_teleportToDock(player, player.Character)
		end
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		_assignDock(player)
		player.CharacterAdded:Connect(function(character: Model)
			_teleportToDock(player, character)
		end)
		if player.Character then
			_teleportToDock(player, player.Character)
		end
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_socketLimiter.clear(player)
		_sellDebounce[player] = nil
		_releaseDock(player)
	end)

	if FeatureFlags.NEW_ISLAND then
		task.spawn(function()
			while true do
				SafeLoop.step("DockService", function()
					_updateIslandDocks()
					task.wait(1)
				end)
			end
		end)
	end

	-- Passives Einkommen jede Sekunde auszahlen
	task.spawn(function()
		while true do
			SafeLoop.step("DockService", function()
				task.wait(1)
				for _, player in ipairs(Players:GetPlayers()) do
					local passive = PlayerDataService.getPassiveIncome(player)
					if passive > 0 then
						PlayerDataService.addCash(player, passive)
						PlayerDataService.sync(player)
					end
				end
			end)
		end
	end)
end

return DockService
