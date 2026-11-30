--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local MutationConfig = require(Shared:WaitForChild("config"):WaitForChild("MutationConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local RateLimiter = require(Shared:WaitForChild("utils"):WaitForChild("RateLimiter"))
local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local CoreAlarmService = require(script.Parent:WaitForChild("CoreAlarmService"))
local DockTrophyService = require(script.Parent:WaitForChild("DockTrophyService"))
local CrewService = require(script.Parent:WaitForChild("CrewService"))
local QuestService = require(script.Parent:WaitForChild("QuestService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local WorldEventService = require(script.Parent:WaitForChild("WorldEventService"))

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
	shieldBarrier: BasePart,
	warningBeacon: BasePart,
	sockets: { SocketVisual },
}

local DockService = {}
local _docks: { DockSlot } = {}
local _sellDebounce: { [Player]: number } = {}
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
		corePart.Size = Vector3.new(2.2, 2.2, 2.2)
		corePart.Material = Enum.Material.Neon
		corePart.Color = coreItem.mutationColor or Color3.fromRGB(0, 235, 255)
		corePart.Anchored = true
		corePart.CanCollide = false
		corePart.CFrame = socket.pedestal.CFrame * CFrame.new(0, 2.2, 0)
		corePart.Parent = socket.pedestal
		if coreItem.mutationId then
			MutationConfig.applyVisuals(corePart, MutationConfig.get(coreItem.mutationId))
		end
		local coreAsset = if coreItem.passiveCashPerSec >= 15
			then AssetRegistry.NAMES.CoreAbyssal
			else AssetRegistry.NAMES.CoreStandard
		AssetRegistry.attachVisualToPart(coreAsset, corePart, { color = coreItem.mutationColor })
		socket.coreMesh = corePart

		socket.prompt.ActionText = "Kern aufnehmen"
		socket.prompt.ObjectText = string.format("%s (+$%d/s)", coreItem.name, coreItem.passiveCashPerSec)
		socket.label.Text = string.format("S%d · +$%d/s", socketIndex, coreItem.passiveCashPerSec)
		socket.label.TextColor3 = Color3.fromRGB(80, 255, 255)
	else
		socket.prompt.ActionText = "Kern platzieren"
		socket.prompt.ObjectText = string.format("Sockel %d (Leer)", socketIndex)
		socket.label.Text = string.format("S%d · LEER", socketIndex)
		socket.label.TextColor3 = Color3.fromRGB(190, 210, 220)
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
	local finalCash = math.floor(soldValue * PlayerDataService.getCashMultiplier(player) * WorldEventService.getActiveCashMultiplier())
	PlayerDataService.addCash(player, finalCash)
	AnalyticsService.logEconomySource(player, finalCash, "ScrapSale", "DockSell")
	AnalyticsService.logOnboardingStep(player, 3, "FirstScrapSold")
	PlayerDataService.addSeasonXp(player, 8)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	PlayerDataService.sendToast(
		player,
		string.format("+$%d (%d× Schrott verkauft!)", finalCash, soldCount),
		Color3.fromRGB(100, 255, 130)
	)
end

local function _handleSocketPrompt(dock: DockSlot, socketIndex: number, player: Player): ()
	if dock.owner ~= nil and dock.owner ~= player then
		local owner = dock.owner :: Player
		if CrewService.areCrewmates(owner, player) then
			PlayerDataService.sendToast(player, "Crew-Mitglieder können nicht bestohlen werden!", Color3.fromRGB(110, 255, 145))
			return
		end
		if PlayerDataService.isDockShieldActive(owner) then
			PlayerDataService.sendToast(player, "Dock-Schild aktiv! Kein Diebstahl möglich.", Color3.fromRGB(255, 100, 100))
			return
		end

		local ownerSession = PlayerDataService.get(owner)
		local thiefSession = PlayerDataService.get(player)
		if not ownerSession or not thiefSession then
			return
		end

		local targetCore = ownerSession.socketCores[socketIndex]
		if not targetCore then
			PlayerDataService.sendToast(player, "Dieser Sockel ist leer!", Color3.fromRGB(255, 195, 80))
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
			local breachTime = if PlayerDataService.hasSkill(player, "Phan_VaultBreak") then 1.5 else 3.0
			local breachAttr = "VaultBreach_" .. tostring(player.UserId)
			local breachAt = (dock.sockets[socketIndex].pedestal:GetAttribute(breachAttr) :: number?) or 0
			local nowTime = os.clock()
			if breachAt == 0 or nowTime - breachAt > 8 then
				dock.sockets[socketIndex].pedestal:SetAttribute(breachAttr, nowTime)
				PlayerDataService.sendToast(
					player,
					string.format("Tresor-Sockel! Warte %.1fs und drücke erneut zum Klauen!", breachTime),
					Color3.fromRGB(245, 200, 65)
				)
				PlayerDataService.sendToast(
					owner,
					string.format("TRESOR-ALARM! %s knackt Sockel %d!", player.DisplayName, socketIndex),
					Color3.fromRGB(255, 85, 85)
				)
				return
			elseif nowTime - breachAt < breachTime then
				PlayerDataService.sendToast(
					player,
					string.format("Tresor wird geknackt... noch %.1fs!", breachTime - (nowTime - breachAt)),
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
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		CoreAlarmService.refreshCoreCarriers()
		QuestService.recordProgress(player, "StealCore1", 1)
		PlayerDataService.sync(owner)
		PlayerDataService.sync(player)

		Remotes.get("SabotageFeedback"):FireClient(owner, {
			isDockAlarm = true,
			alarmText = string.format("ALARM! %s hat deinen Kern von Sockel %d gestohlen!", player.DisplayName, socketIndex),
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
		PlayerDataService.sendToast(player, "Dieses Dock gehört niemandem!", Color3.fromRGB(255, 100, 100))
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
		CarryService.updateCarryVisuals(player)
		CarryService.recalculateWalkSpeed(player)
		CoreAlarmService.refreshCoreCarriers()
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(player, "Kern vom Sockel genommen.", Color3.fromRGB(160, 235, 255))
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
	_refreshSocketVisual(dock, socketIndex, player)
	_updateDockShieldVisual(dock)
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

local function _buildArena(): ()
	local arena = WorldBuilderService.getArenaFolder()

	-- 12 Spieler-Docks im Kreis auf Ebene 2 (Y = 18, Radius = 136)
	table.clear(_docks)
	for i = 1, TitanConfig.DOCK_COUNT do
		local angle = ((i - 1) / TitanConfig.DOCK_COUNT) * math.pi * 2
		local pos = Vector3.new(
			math.cos(angle) * TitanConfig.DOCK_RADIUS,
			TitanConfig.DOCK_HEIGHT - 0.5,
			math.sin(angle) * TitanConfig.DOCK_RADIUS
		)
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

		-- Diorama Kran-Ausleger über der SellZone
		local craneMast = Instance.new("Part")
		craneMast.Name = "CraneMast"
		craneMast.Size = Vector3.new(1.4, 13, 1.4)
		craneMast.CFrame = dockCF * CFrame.new(-9.5, 7, -8.5)
		craneMast.Anchored = true
		craneMast.Material = Enum.Material.Metal
		craneMast.Color = Color3.fromRGB(212, 155, 75)
		craneMast.Parent = dockModel

		local craneBoom = Instance.new("Part")
		craneBoom.Name = "CraneBoom"
		craneBoom.Size = Vector3.new(1.2, 1.2, 10)
		craneBoom.CFrame = dockCF * CFrame.new(-7.5, 13, -5) * CFrame.Angles(math.rad(-14), math.rad(-22), 0)
		craneBoom.Anchored = true
		craneBoom.Material = Enum.Material.Metal
		craneBoom.Color = Color3.fromRGB(212, 155, 75)
		craneBoom.Parent = dockModel
		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.DockCraneBoom, craneBoom.CFrame, dockModel) then
			craneBoom.Transparency = 1
			craneBoom.CanCollide = false
		end

		-- Hängendes Kranseil & schwingender Haken
		local craneCable = Instance.new("Part")
		craneCable.Name = "CraneCable"
		craneCable.Size = Vector3.new(0.22, 4.8, 0.22)
		craneCable.CFrame = dockCF * CFrame.new(-5.8, 11.4, -1.8)
		craneCable.Anchored = true
		craneCable.CanCollide = false
		craneCable.Material = Enum.Material.Metal
		craneCable.Color = Color3.fromRGB(45, 48, 55)
		craneCable.Parent = dockModel

		local craneHook = Instance.new("Part")
		craneHook.Name = "CraneHook"
		craneHook.Size = Vector3.new(1.1, 1.4, 0.7)
		craneHook.CFrame = dockCF * CFrame.new(-5.8, 8.6, -1.8)
		craneHook.Anchored = true
		craneHook.CanCollide = false
		craneHook.Material = Enum.Material.Metal
		craneHook.Color = Color3.fromRGB(230, 184, 48)
		craneHook.Parent = dockModel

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
		toolbox.CFrame = dockCF * CFrame.new(-9.2, 1.35, -3.5)
		toolbox.Anchored = true
		toolbox.Material = Enum.Material.Metal
		toolbox.Color = Color3.fromRGB(196, 90, 50)
		toolbox.Parent = dockModel

		-- Diegetische 3D-Status-Tafel (SurfaceGui)
		local statusBoard = Instance.new("Part")
		statusBoard.Name = "DockStatusBoard"
		statusBoard.Size = Vector3.new(8.5, 4.2, 0.6)
		statusBoard.CFrame = dockCF * CFrame.new(0, 3.2, -11.2)
		statusBoard.Anchored = true
		statusBoard.Material = Enum.Material.SmoothPlastic
		statusBoard.Color = Color3.fromRGB(20, 24, 32)
		statusBoard.Parent = dockModel

		local consoleVis = AssetRegistry.cloneVisual(AssetRegistry.NAMES.DockControlConsole, statusBoard.CFrame, dockModel)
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

		local sellZone = Instance.new("Part")
		sellZone.Name = "SellZone"
		sellZone.Size = Vector3.new(6.5, 0.4, 6.5)
		sellZone.CFrame = dockCF * CFrame.new(-5.5, 0.8, -4.5)
		sellZone.Anchored = true
		sellZone.CanCollide = false
		sellZone.Material = Enum.Material.Neon
		sellZone.Color = Color3.fromRGB(65, 220, 105)
		sellZone.Parent = dockModel

		-- Crisp Top-Face SurfaceGui direkt auf sellZone (kein schwebendes Billboard!)
		local sellGui = Instance.new("SurfaceGui")
		sellGui.Name = "SellZoneSurfaceGui"
		sellGui.Face = Enum.NormalId.Top
		sellGui.LightInfluence = 0
		sellGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sellGui.PixelsPerStud = 36
		sellGui.Parent = sellZone

		local sellFrame = Instance.new("Frame")
		sellFrame.Size = UDim2.new(1, -12, 1, -12)
		sellFrame.Position = UDim2.fromOffset(6, 6)
		sellFrame.BackgroundColor3 = Color3.fromRGB(14, 34, 22)
		sellFrame.BackgroundTransparency = 0.14
		sellFrame.BorderSizePixel = 0
		sellFrame.Parent = sellGui

		local sellCorner = Instance.new("UICorner")
		sellCorner.CornerRadius = UDim.new(0, 12)
		sellCorner.Parent = sellFrame

		local sellStroke = Instance.new("UIStroke")
		sellStroke.Color = Color3.fromRGB(120, 255, 145)
		sellStroke.Thickness = 4
		sellStroke.Parent = sellFrame

		local sellPad = Instance.new("UIPadding")
		sellPad.PaddingTop = UDim.new(0, 10)
		sellPad.PaddingBottom = UDim.new(0, 10)
		sellPad.PaddingLeft = UDim.new(0, 10)
		sellPad.PaddingRight = UDim.new(0, 10)
		sellPad.Parent = sellFrame

		local sellText = Instance.new("TextLabel")
		sellText.Size = UDim2.fromScale(1, 1)
		sellText.BackgroundTransparency = 1
		sellText.Text = "SELL SCRAP\nHier abgeben"
		sellText.TextColor3 = Color3.fromRGB(130, 255, 155)
		sellText.TextScaled = true
		sellText.Font = Enum.Font.GothamBold
		sellText.Parent = sellFrame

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

			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "SocketPrompt"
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

		local dockSlot: DockSlot = {
			index = i,
			owner = nil,
			platform = platform,
			spawnPad = spawnPad,
			ownerLabel = ownerLabel,
			statusBoardLabel = statusBoardLabel,
			sellZone = sellZone,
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
		dock.statusBoardLabel.Text = string.format("%s\nSCHILD: OFFLINE (RAUB!)\n+$%d/s", owner.DisplayName, passive)
		dock.statusBoardLabel.TextColor3 = Color3.fromRGB(255, 75, 75)
	elseif session.shieldVoluntaryOff then
		dock.shieldBarrier.Transparency = 1
		dock.warningBeacon.Transparency = 0
		dock.warningBeacon.Color = Color3.fromRGB(255, 215, 45)
		dock.statusBoardLabel.Text = string.format("%s\nOVERCHARGE 2× (OFFEN)\n+$%d/s", owner.DisplayName, passive)
		dock.statusBoardLabel.TextColor3 = Color3.fromRGB(255, 215, 65)
	else
		dock.shieldBarrier.Transparency = 0.55
		dock.warningBeacon.Transparency = 0.65
		dock.warningBeacon.Color = Color3.fromRGB(70, 210, 255)
		dock.statusBoardLabel.Text = string.format("%s\nSCHILD: ONLINE\n+$%d/s", owner.DisplayName, passive)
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
	bonusSocket.pedestal.Color = if unlocked then Color3.fromRGB(165, 130, 40) else Color3.fromRGB(30, 35, 42)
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
		string.format("K.O.! Dein Dock-Schild ist %ds ausgefallen!", TitanConfig.DOCK_KO_SHIELD_OUTAGE),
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
	if session.dockIndex > 0 then
		return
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
			_updateDockShieldVisual(dock)
			PlayerDataService.sync(player)
			return
		end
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
			character:PivotTo(dock.spawnPad.CFrame * CFrame.new(0, 3.5, 0))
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
			_updateDockShieldVisual(dock)
		end
	end
end

function DockService.init(): ()
	_buildArena()

	Remotes.get("ToggleDockShield").OnServerEvent:Connect(function(player: Player)
		if not _toggleShieldLimiter:consume(player.UserId) then
			return
		end
		local session = PlayerDataService.get(player)
		if not session then
			return
		end
		if os.clock() < session.shieldOutageUntil then
			PlayerDataService.sendToast(player, "Schild im K.O.-Ausfall!", Color3.fromRGB(255, 85, 85))
			return
		end

		session.shieldVoluntaryOff = not session.shieldVoluntaryOff
		DockService.refreshDockShieldVisual(player)
		PlayerDataService.sync(player)
		if session.shieldVoluntaryOff then
			PlayerDataService.sendToast(
				player,
				"OVERCHARGE AKTIV (2× Sockel-Cash)! Schild AUS!",
				Color3.fromRGB(255, 215, 50)
			)
		else
			PlayerDataService.sendToast(player, "Dock-Schild wieder AKTIV (1× Cash).", Color3.fromRGB(80, 230, 255))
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
		_releaseDock(player)
	end)

	-- Passives Einkommen jede Sekunde auszahlen
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local passive = PlayerDataService.getPassiveIncome(player)
				if passive > 0 then
					PlayerDataService.addCash(player, passive)
					PlayerDataService.sync(player)
				end
			end
		end
	end)
end

return DockService
