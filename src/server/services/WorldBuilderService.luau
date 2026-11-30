--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Upgrades = require(Shared:WaitForChild("config"):WaitForChild("Upgrades"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local ToolVisualService = require(script.Parent:WaitForChild("ToolVisualService"))

local WorldBuilderService = {}

local _arenaFolder: Folder? = nil
local _acidPart: BasePart? = nil
local _acidY = TitanConfig.ACID_MIN_Y
local _acidRising = false
local _acidColorOverride: Color3? = nil
local _acidHeightOverride: number? = nil
local _acidDamageCooldown: { [Player]: number } = {}
local _jumpPadCooldown: { [Player]: number } = {}
local _ziplineActive: { [Player]: boolean } = {}
local _ziplineLimiter = SecurityAudit.createLimiter("Zipline", 3, 1)
local _hubBoothLimiter = SecurityAudit.createLimiter("HubBooth", 4, 2)
local _leaderboardLabel: TextLabel? = nil
local _pitHoloLabels: { TextLabel } = {}
local _pitHoloRing: BasePart? = nil

local function _makePart(props: {
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	parent: Instance,
	canCollide: boolean?,
	transparency: number?,
	shape: Enum.PartType?,
}): BasePart
	local p = Instance.new("Part")
	p.Name = props.name
	p.Size = props.size
	p.CFrame = props.cf
	p.Color = props.color
	p.Material = props.material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = if props.canCollide ~= nil then props.canCollide else true
	p.Transparency = props.transparency or 0
	if props.shape then
		p.Shape = props.shape
	end
	p.Parent = props.parent
	return p
end

local function _addSign(parent: Instance, text: string, size: UDim2, offset: Vector3, color: Color3): ()
	local bb = Instance.new("BillboardGui")
	bb.Size = size
	bb.StudsOffset = offset
	bb.MaxDistance = 48
	bb.AlwaysOnTop = false
	bb.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	lbl.BackgroundTransparency = 0.2
	lbl.Text = text
	lbl.TextColor3 = color
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = lbl
end

local function _buildJumpPad(arena: Folder, pos: Vector3, idx: number): ()
	local pad = _makePart({
		name = "JumpPad_" .. tostring(idx),
		size = Vector3.new(7, 0.8, 7),
		cf = CFrame.new(pos),
		color = Color3.fromRGB(65, 225, 255),
		material = Enum.Material.Neon,
		parent = arena,
	})
	_addSign(pad, "JUMP PAD", UDim2.fromOffset(110, 30), Vector3.new(0, 3.2, 0), Color3.fromRGB(115, 240, 255))

	pad.Touched:Connect(function(hit: BasePart)
		local char = hit.Parent
		if not char or not char:IsA("Model") then
			return
		end
		local player = Players:GetPlayerFromCharacter(char)
		if not player then
			return
		end
		local now = os.clock()
		if _jumpPadCooldown[player] and now - _jumpPadCooldown[player] < 1.2 then
			return
		end
		_jumpPadCooldown[player] = now

		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
			local inward = (Vector3.new(0, pos.Y, 0) - pos)
			local dir = if inward.Magnitude > 0.1 then inward.Unit else Vector3.new(0, 0, -1)
			hum.Jump = true
			hrp.AssemblyLinearVelocity = dir * 32 + Vector3.new(0, TitanConfig.JUMP_PAD_POWER, 0)
		end
	end)
end

local function _buildScaffolding(arena: Folder, angleRad: number, idx: number): ()
	local radius = 54
	local basePos = Vector3.new(math.cos(angleRad) * radius, 0.5, math.sin(angleRad) * radius)
	local cf = CFrame.lookAt(basePos, Vector3.new(0, 0.5, 0))

	local model = Instance.new("Model")
	model.Name = "Scaffold_" .. tostring(idx)
	model.Parent = arena

	-- 4 Stahl-Stützen bis Y=16
	for _, ox in ipairs({ -6, 6 }) do
		for _, oz in ipairs({ -6, 6 }) do
			_makePart({
				name = "Pillar",
				size = Vector3.new(1.2, 16.5, 1.2),
				cf = cf * CFrame.new(ox, 8.25, oz),
				color = Color3.fromRGB(56, 61, 71),
				material = Enum.Material.Metal,
				parent = model,
			})
		end
	end

	-- Plattform 1 (Y=8) & Plattform 2 (Y=16)
	_makePart({
		name = "Deck_Mid",
		size = Vector3.new(14, 0.8, 14),
		cf = cf * CFrame.new(0, 8, 0),
		color = Color3.fromRGB(212, 155, 75),
		material = Enum.Material.DiamondPlate,
		parent = model,
	})
	_makePart({
		name = "Deck_Top",
		size = Vector3.new(14, 0.8, 14),
		cf = cf * CFrame.new(0, 16, 0),
		color = Color3.fromRGB(125, 133, 144),
		material = Enum.Material.DiamondPlate,
		parent = model,
	})

	-- Begehbare Treppen-Rampe Boden -> Y=8
	local ramp1 = Instance.new("WedgePart")
	ramp1.Name = "RampLow"
	ramp1.Size = Vector3.new(5, 8, 16)
	ramp1.CFrame = cf * CFrame.new(-9.5, 4, 0) * CFrame.Angles(0, math.pi, 0)
	ramp1.Anchored = true
	ramp1.Material = Enum.Material.Metal
	ramp1.Color = Color3.fromRGB(196, 90, 50)
	ramp1.Parent = model

	-- Begehbare Treppen-Rampe Y=8 -> Y=16
	local ramp2 = Instance.new("WedgePart")
	ramp2.Name = "RampHigh"
	ramp2.Size = Vector3.new(5, 8, 16)
	ramp2.CFrame = cf * CFrame.new(9.5, 12, 0)
	ramp2.Anchored = true
	ramp2.Material = Enum.Material.Metal
	ramp2.Color = Color3.fromRGB(230, 184, 48)
	ramp2.Parent = model
end

local function _rideZipline(player: Player, startPos: Vector3, endPos: Vector3): ()
	if _ziplineActive[player] then
		return
	end
	if not _ziplineLimiter.consume(player) then
		return
	end
	if not SecurityAudit.isWithinDistance(player, startPos, 16, "Zipline") then
		return
	end

	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 then
		return
	end

	_ziplineActive[player] = true
	hrp.Anchored = true
	hum.PlatformStand = true

	local duration = TitanConfig.ZIPLINE_DURATION
	local elapsed = 0
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		local alpha = math.clamp(elapsed / duration, 0, 1)
		if not hrp.Parent or not hum.Parent or hum.Health <= 0 or alpha >= 1 then
			conn:Disconnect()
			_ziplineActive[player] = nil
			if hrp.Parent then
				hrp.CFrame = CFrame.lookAt(endPos, Vector3.new(endPos.X, endPos.Y, endPos.Z) + (endPos - startPos))
				hrp.Anchored = false
				hrp.AssemblyLinearVelocity = Vector3.new(0, 10, 0)
			end
			if hum.Parent then
				hum.PlatformStand = false
			end
			return
		end

		local pos = startPos:Lerp(endPos, alpha)
		hrp.CFrame = CFrame.lookAt(pos, endPos)
	end)
end

local function _buildZipline(arena: Folder, angleRad: number, idx: number): ()
	local startPos = Vector3.new(math.cos(angleRad) * 62, 6, math.sin(angleRad) * 62)
	local endPos = Vector3.new(math.cos(angleRad) * 114, TitanConfig.DOCK_HEIGHT + 2.5, math.sin(angleRad) * 114)
	local delta = endPos - startPos

	local startPylon = _makePart({
		name = "ZiplineStart_" .. tostring(idx),
		size = Vector3.new(3, 8, 3),
		cf = CFrame.new(startPos - Vector3.new(0, 2, 0)),
		color = Color3.fromRGB(230, 184, 48),
		material = Enum.Material.Metal,
		parent = arena,
	})
	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.ZiplinePylon, startPylon.CFrame, arena) then
		startPylon.Transparency = 1
	end
	local endPylon = _makePart({
		name = "ZiplineEnd_" .. tostring(idx),
		size = Vector3.new(3.5, 5, 3.5),
		cf = CFrame.new(endPos - Vector3.new(0, 1, 0)),
		color = Color3.fromRGB(230, 184, 48),
		material = Enum.Material.Metal,
		parent = arena,
	})
	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.ZiplinePylon, endPylon.CFrame, arena) then
		endPylon.Transparency = 1
	end
	_makePart({
		name = "ZiplineCable_" .. tostring(idx),
		size = Vector3.new(0.35, 0.35, delta.Magnitude),
		cf = CFrame.lookAt(startPos:Lerp(endPos, 0.5) + Vector3.new(0, 2, 0), endPos + Vector3.new(0, 2, 0)),
		color = Color3.fromRGB(0, 240, 255),
		material = Enum.Material.Neon,
		parent = arena,
		canCollide = false,
	})

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Zipline hochfahren"
	prompt.ObjectText = "Schnell-Flucht zum Rim"
	prompt.MaxActivationDistance = 12
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.Parent = startPylon

	_addSign(startPylon, "ZIPLINE [E]", UDim2.fromOffset(120, 32), Vector3.new(0, 5.5, 0), Color3.fromRGB(0, 240, 255))

	prompt.Triggered:Connect(function(player: Player)
		_rideZipline(player, startPos + Vector3.new(0, 2, 0), endPos + Vector3.new(0, 2, 0))
	end)
end

local function _buildBlackMarketHub(arena: Folder): ()
	local hub = Instance.new("Model")
	hub.Name = "BlackMarketHub"
	hub.Parent = arena

	local hubPos = Vector3.new(0, TitanConfig.HUB_HEIGHT, TitanConfig.HUB_Z)
	-- Hauptplattform (72 x 2 x 48)
	_makePart({
		name = "HubFloor",
		size = Vector3.new(72, 2, 48),
		cf = CFrame.new(hubPos),
		color = Color3.fromRGB(48, 52, 60),
		material = Enum.Material.Slate,
		parent = hub,
	})

	-- Breite Stahl-Brückenrampe vom Nord-Rim (Y=18, Z=-118) hoch zum Hub (Y=30, Z=-148)
	local bridgeStart = Vector3.new(0, TitanConfig.DOCK_HEIGHT, -118)
	local bridgeEnd = Vector3.new(0, TitanConfig.HUB_HEIGHT, -148)
	local bridgeLen = (bridgeEnd - bridgeStart).Magnitude
	_makePart({
		name = "HubAccessBridge",
		size = Vector3.new(18, 1.5, bridgeLen + 4),
		cf = CFrame.lookAt(bridgeStart:Lerp(bridgeEnd, 0.5), bridgeEnd),
		color = Color3.fromRGB(95, 102, 112),
		material = Enum.Material.DiamondPlate,
		parent = hub,
	})

	-- Portal-Torbogen
	local arch = _makePart({
		name = "HubArch",
		size = Vector3.new(26, 2.5, 3),
		cf = CFrame.new(0, TitanConfig.HUB_HEIGHT + 13, -150),
		color = Color3.fromRGB(212, 155, 75),
		material = Enum.Material.Metal,
		parent = hub,
	})
	_addSign(arch, "BLACK MARKET HUB", UDim2.fromOffset(260, 54), Vector3.new(0, 3.5, 0), Color3.fromRGB(255, 205, 85))

	-- Stand 1: Tool-Schmiede (Schnell-Kauf CutterPower)
	local smith = _makePart({
		name = "Booth_ToolSmith",
		size = Vector3.new(10, 4, 6),
		cf = CFrame.new(-24, TitanConfig.HUB_HEIGHT + 3, TitanConfig.HUB_Z - 6),
		color = Color3.fromRGB(196, 90, 50),
		material = Enum.Material.Metal,
		parent = hub,
	})
	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.BlackMarketBooth, smith.CFrame, hub) then
		smith.Transparency = 1
		smith.CanCollide = false
	end
	_addSign(smith, "TOOL-SCHMIEDE\n(Cutter-Upgrade)", UDim2.fromOffset(170, 46), Vector3.new(0, 4.5, 0), Color3.fromRGB(255, 180, 95))
	local smithPrompt = Instance.new("ProximityPrompt")
	smithPrompt.ActionText = "Cutter upgraden"
	smithPrompt.ObjectText = "Tool-Schmiede"
	smithPrompt.MaxActivationDistance = 12
	smithPrompt.HoldDuration = 0
	smithPrompt.Parent = smith
	smithPrompt.Triggered:Connect(function(player: Player)
		if not _hubBoothLimiter.consume(player) then
			return
		end
		local lvl = PlayerDataService.getUpgradeLevel(player, "CutterPower")
		local cost = Upgrades.getNextCost("CutterPower", lvl)
		if not cost then
			PlayerDataService.sendToast(player, "Cutter bereits auf Max-Level!", Color3.fromRGB(255, 210, 90))
			return
		end
		if not PlayerDataService.spendCash(player, cost) then
			PlayerDataService.sendToast(player, string.format("Nicht genug Cash ($%d nötig)!", cost), Color3.fromRGB(255, 95, 95))
			return
		end
		PlayerDataService.setUpgradeLevel(player, "CutterPower", lvl + 1)
		ToolVisualService.refreshTool(player)
		AnalyticsService.logEconomySink(player, cost, "HubUpgrade", "CutterPower")
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(player, string.format("Schmiede: Cutter auf Lv.%d!", lvl + 1), Color3.fromRGB(110, 255, 145))
	end)

	-- Stand 2: Gadget-Händler (Carry-Upgrade & Vorschau)
	local gadget = _makePart({
		name = "Booth_Gadgets",
		size = Vector3.new(10, 4, 6),
		cf = CFrame.new(-8, TitanConfig.HUB_HEIGHT + 3, TitanConfig.HUB_Z - 6),
		color = Color3.fromRGB(45, 140, 175),
		material = Enum.Material.Metal,
		parent = hub,
	})
	if AssetRegistry.cloneVisual(AssetRegistry.NAMES.BlackMarketBooth, gadget.CFrame, hub) then
		gadget.Transparency = 1
		gadget.CanCollide = false
	end
	_addSign(gadget, "GADGET-HÄNDLER\n(Carry-Upgrade)", UDim2.fromOffset(170, 46), Vector3.new(0, 4.5, 0), Color3.fromRGB(95, 235, 255))
	local gadgetPrompt = Instance.new("ProximityPrompt")
	gadgetPrompt.ActionText = "Carry upgraden"
	gadgetPrompt.ObjectText = "Gadget-Händler"
	gadgetPrompt.MaxActivationDistance = 12
	gadgetPrompt.HoldDuration = 0
	gadgetPrompt.Parent = gadget
	gadgetPrompt.Triggered:Connect(function(player: Player)
		if not _hubBoothLimiter.consume(player) then
			return
		end
		local lvl = PlayerDataService.getUpgradeLevel(player, "CarryCapacity")
		local cost = Upgrades.getNextCost("CarryCapacity", lvl)
		if not cost then
			PlayerDataService.sendToast(player, "Carry bereits auf Max-Level!", Color3.fromRGB(255, 210, 90))
			return
		end
		if not PlayerDataService.spendCash(player, cost) then
			PlayerDataService.sendToast(player, string.format("Nicht genug Cash ($%d nötig)!", cost), Color3.fromRGB(255, 95, 95))
			return
		end
		PlayerDataService.setUpgradeLevel(player, "CarryCapacity", lvl + 1)
		CarryService.recalculateWalkSpeed(player)
		AnalyticsService.logEconomySink(player, cost, "HubUpgrade", "CarryCapacity")
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(player, string.format("Händler: Carry auf Lv.%d!", lvl + 1), Color3.fromRGB(110, 255, 145))
	end)

	-- Stand 3: Kern-Fusions-Reaktor (Mutation-Upgrade für getragenen Kern)
	local reactor = _makePart({
		name = "Booth_FusionReactor",
		size = Vector3.new(8, 6, 8),
		cf = CFrame.new(10, TitanConfig.HUB_HEIGHT + 4, TitanConfig.HUB_Z - 6),
		color = Color3.fromRGB(175, 45, 235),
		material = Enum.Material.Neon,
		parent = hub,
	})
	_addSign(reactor, "KERN-FUSIONS-REAKTOR\n(Kern aufwerten: $400)", UDim2.fromOffset(200, 48), Vector3.new(0, 5.5, 0), Color3.fromRGB(220, 130, 255))
	local reactorPrompt = Instance.new("ProximityPrompt")
	reactorPrompt.ActionText = "Kern überladen ($400)"
	reactorPrompt.ObjectText = "Fusions-Reaktor"
	reactorPrompt.MaxActivationDistance = 12
	reactorPrompt.HoldDuration = 0.5
	reactorPrompt.Parent = reactor
	reactorPrompt.Triggered:Connect(function(player: Player)
		if not _hubBoothLimiter.consume(player) then
			return
		end
		local session = PlayerDataService.get(player)
		if not session then
			return
		end
		local targetCore: PlayerDataService.CarriedItem? = nil
		for _, item in ipairs(session.carriedItems) do
			if item.isCore then
				targetCore = item
				break
			end
		end
		if not targetCore then
			PlayerDataService.sendToast(player, "Bringe einen Titan-Kern zum Reaktor!", Color3.fromRGB(255, 195, 85))
			return
		end
		if not PlayerDataService.spendCash(player, 400) then
			PlayerDataService.sendToast(player, "Nicht genug Cash ($400 nötig)!", Color3.fromRGB(255, 95, 95))
			return
		end
		targetCore.passiveCashPerSec = math.ceil(targetCore.passiveCashPerSec * 1.5)
		targetCore.value = math.ceil(targetCore.value * 1.5)
		targetCore.mutationColor = Color3.fromRGB(195, 50, 255)
		if not string.find(targetCore.name, "FUSION") then
			targetCore.name = "[FUSION] " .. targetCore.name
		end
		AnalyticsService.logEconomySink(player, 400, "CoreFusion", targetCore.id)
		CarryService.updateCarryVisuals(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format("KERN FUSIONIERT! Jetzt +$%d/s!", targetCore.passiveCashPerSec),
			Color3.fromRGB(215, 100, 255)
		)
	end)

	-- Stand 4: Live Top-Sammler Leaderboard-Tafel
	local board = _makePart({
		name = "Booth_Leaderboard",
		size = Vector3.new(16, 10, 1.2),
		cf = CFrame.new(26, TitanConfig.HUB_HEIGHT + 6, TitanConfig.HUB_Z - 6),
		color = Color3.fromRGB(22, 25, 32),
		material = Enum.Material.SmoothPlastic,
		parent = hub,
	})
	local sgui = Instance.new("SurfaceGui")
	sgui.Face = Enum.NormalId.Front
	sgui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sgui.PixelsPerStud = 30
	sgui.Parent = board

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	lbl.TextColor3 = Color3.fromRGB(255, 215, 90)
	lbl.Text = "TOP SAMMLER\nLade..."
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = sgui
	_leaderboardLabel = lbl
end

local function _hideDefaultBaseplate(): ()
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate.Transparency = 1
		baseplate.CanCollide = false
		baseplate.CanQuery = false
		for _, child in ipairs(baseplate:GetChildren()) do
			if child:IsA("Texture") or child:IsA("Decal") then
				child.Transparency = 1
			end
		end
	end

	-- Standard-SpawnLocation aus dem Titan-Zentrum (0, 0.5, 0) auf den sicheren Rim verlegen
	local defaultSpawn = Workspace:FindFirstChild("SpawnLocation")
	if defaultSpawn and defaultSpawn:IsA("SpawnLocation") then
		local safeRimPos = Vector3.new(0, TitanConfig.DOCK_HEIGHT + 0.6, TitanConfig.PIT_RADIUS + 8)
		defaultSpawn.CFrame = CFrame.lookAt(safeRimPos, Vector3.new(0, TitanConfig.DOCK_HEIGHT + 0.6, 0))
		defaultSpawn.Anchored = true
		defaultSpawn.CanCollide = false
		defaultSpawn.Transparency = 1
		defaultSpawn.Duration = 0
		for _, child in ipairs(defaultSpawn:GetChildren()) do
			if child:IsA("Decal") or child:IsA("Texture") then
				child.Transparency = 1
			end
		end
	end
end

local function _buildSmoothTerrainCanyon(): ()
	local terrain = Workspace.Terrain
	terrain:Clear()

	-- Glühende CrackedLava-Schlacke-Simse & dunkles Basalt-Fundament unter dem äußeren Gruben-Graben (Y = -4)
	local trenchSegments = 36
	for i = 1, trenchSegments do
		local ang = ((i - 0.5) / trenchSegments) * math.pi * 2
		local cosA = math.cos(ang)
		local sinA = math.sin(ang)

		-- Tiefes Basalt-Fundament unter dem äußeren Graben (R = 114..170, Y = -12..-6)
		local bedPos = Vector3.new(cosA * 142, -9.5, sinA * 142)
		local bedCF = CFrame.lookAt(bedPos, Vector3.new(0, bedPos.Y, 0))
		terrain:FillBlock(bedCF, Vector3.new(32, 6, 56), Enum.Material.Basalt)

		-- Glühende CrackedLava-Schlacke-Simse (Y = -4) unter den Dock-Brücken & äußerem Pit-Graben
		local ledgeJitter = math.sin(ang * 5) * 4
		local lavaR = 134 + ledgeJitter
		local lavaPos = Vector3.new(cosA * lavaR, -4, sinA * lavaR)
		local lavaCF = CFrame.lookAt(lavaPos, Vector3.new(0, lavaPos.Y, 0))
		terrain:FillBlock(lavaCF, Vector3.new(27, 4.5, 36), Enum.Material.CrackedLava)

		-- Abgestufte Schlacke-Ausläufer am äußeren Rand des Grabens (R = 156, Y = -4)
		if i % 2 == 0 then
			local shelfPos = Vector3.new(cosA * 156, -4, sinA * 156)
			local shelfCF = CFrame.lookAt(shelfPos, Vector3.new(0, shelfPos.Y, 0))
			terrain:FillBlock(shelfCF, Vector3.new(22, 4, 18), Enum.Material.CrackedLava)
		end
	end

	-- Abgestufter industrieller Basalt- & Rock-Canyon-Rand um das 350x350-Perimeter (R = 166..228, Y = -12..62)
	-- Nord-Korridor (X in [-36, 36], Z < -140) bleibt komplett frei für den Black Market Hub!
	local cliffSegments = 48
	for i = 1, cliffSegments do
		local ang = ((i - 0.5) / cliffSegments) * math.pi * 2
		local cosA = math.cos(ang)
		local sinA = math.sin(ang)

		-- Prüfen ob dieser Winkel im Nord-Korridor des Black Market Hubs liegt
		local probeX = cosA * 185
		local probeZ = sinA * 185
		if probeZ < -136 and math.abs(probeX) < 52 then
			continue
		end

		local wave1 = math.sin(ang * 7 + 0.4) * 4.5 + math.cos(ang * 3) * 2.5
		local wave2 = math.cos(ang * 5 - 0.8) * 6.5 + math.sin(ang * 9) * 3.0
		local wave3 = math.sin(ang * 6 + 1.2) * 8.0 + math.cos(ang * 11) * 4.0

		-- Stufe 1: Innerer Basalt-Absatz (R = 166..184, Y = -12..18..25)
		local top1 = math.clamp(18 + wave1, 12, 26)
		local h1 = top1 - (-12)
		local p1 = Vector3.new(cosA * 175, -12 + h1 * 0.5, sinA * 175)
		local cf1 = CFrame.lookAt(p1, Vector3.new(0, p1.Y, 0))
		terrain:FillBlock(cf1, Vector3.new(29, h1, 18), Enum.Material.Basalt)

		-- Stufe 2: Mittlere abgestufte Basalt/Rock-Klippe (R = 182..206, Y = -12..34..46)
		local top2 = math.clamp(38 + wave2, 28, 48)
		local h2 = top2 - (-12)
		local p2 = Vector3.new(cosA * 194, -12 + h2 * 0.5, sinA * 194)
		local cf2 = CFrame.lookAt(p2, Vector3.new(0, p2.Y, 0))
		local mat2 = if i % 3 == 0 then Enum.Material.Rock else Enum.Material.Basalt
		terrain:FillBlock(cf2, Vector3.new(33, h2, 24), mat2)

		-- Stufe 3: Äußerer hoher Canyon-Grat (R = 204..228, Y = -12..50..62)
		local top3 = math.clamp(52 + wave3, 44, 62)
		local h3 = top3 - (-12)
		local p3 = Vector3.new(cosA * 216, -12 + h3 * 0.5, sinA * 216)
		local cf3 = CFrame.lookAt(p3, Vector3.new(0, p3.Y, 0))
		local mat3 = if i % 2 == 0 then Enum.Material.Rock else Enum.Material.Basalt
		terrain:FillBlock(cf3, Vector3.new(38, h3, 24), mat3)

		-- Organische Basalt-Felsvorsprünge & zerklüftete Gratspitzen
		if i % 2 == 1 then
			local cragPos = Vector3.new(cosA * 174, top1 - 4, sinA * 174)
			terrain:FillBall(cragPos, 8, Enum.Material.Basalt)
		end
		if i % 3 == 1 then
			local spirePos = Vector3.new(cosA * 214, math.min(54, top3 - 4), sinA * 214)
			terrain:FillBall(spirePos, 8, Enum.Material.Rock)
		end
	end

	-- Sauberer Nord-Korridor (X in [-36, 36], Z < -140) für Black Market Hub & Zufahrtsbrücke
	terrain:FillBlock(CFrame.new(0, 42, -196), Vector3.new(74, 76, 112), Enum.Material.Air)
end

local function _buildPitFloodlightTowers(arena: Folder): ()
	local rimRadius = 104.5
	local headRadius = 88
	local headY = 34
	local rimY = TitanConfig.DOCK_HEIGHT

	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2 + math.pi * 0.15
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))

		local tower = Instance.new("Model")
		tower.Name = "PitFloodlightTower_" .. tostring(i)
		tower.Parent = arena

		local mastBasePos = dir * rimRadius + Vector3.new(0, rimY, 0)
		local mastTopPos = dir * rimRadius + Vector3.new(0, headY + 1.5, 0)
		local headPos = dir * headRadius + Vector3.new(0, headY, 0)
		local mastCF = CFrame.lookAt(mastBasePos, Vector3.new(0, rimY, 0))
		local headCF = CFrame.lookAt(headPos, TitanConfig.PIT_CENTER)

		-- Stabiler Sockel am inneren Rim
		_makePart({
			name = "TowerBase",
			size = Vector3.new(5.4, 1.4, 5.4),
			cf = mastCF * CFrame.new(0, 0.7, 0),
			color = Color3.fromRGB(212, 155, 75),
			material = Enum.Material.DiamondPlate,
			parent = tower,
		})

		-- Vertikaler Stahlmast auf dem Rim
		local mastHeight = (headY + 2) - rimY
		_makePart({
			name = "TowerMast",
			size = Vector3.new(3, mastHeight, 3),
			cf = mastCF * CFrame.new(0, mastHeight * 0.5, 0),
			color = Color3.fromRGB(54, 60, 70),
			material = Enum.Material.Metal,
			parent = tower,
		})

		-- Ausleger-Arm zum Lampenkopf (R = 88, Y = 34)
		local boomVec = headPos - mastTopPos
		_makePart({
			name = "CantileverBoom",
			size = Vector3.new(1.8, 1.8, boomVec.Magnitude + 1),
			cf = CFrame.lookAt(mastTopPos:Lerp(headPos, 0.5), headPos),
			color = Color3.fromRGB(68, 74, 84),
			material = Enum.Material.Metal,
			parent = tower,
		})

		-- Diagonale Stahl-Stützstrebe
		local strutStart = dir * rimRadius + Vector3.new(0, rimY + 7.5, 0)
		local strutEnd = dir * (headRadius + 3) + Vector3.new(0, headY - 0.5, 0)
		local strutVec = strutEnd - strutStart
		_makePart({
			name = "SupportStrut",
			size = Vector3.new(1.1, 1.1, strutVec.Magnitude),
			cf = CFrame.lookAt(strutStart:Lerp(strutEnd, 0.5), strutEnd),
			color = Color3.fromRGB(212, 155, 75),
			material = Enum.Material.Metal,
			parent = tower,
		})

		-- Scheinwerfer-Gehäuse hinter der Linse (kein Self-Shadowing)
		_makePart({
			name = "LampHousing",
			size = Vector3.new(7.4, 3.2, 2.2),
			cf = headCF * CFrame.new(0, 0, 1.4),
			color = Color3.fromRGB(44, 50, 58),
			material = Enum.Material.Metal,
			parent = tower,
			canCollide = false,
		})

		-- Subtil leuchtender Lampenkopf auf R = 88, Y = 34 Richtung PIT_CENTER
		local lampHead = _makePart({
			name = "LampHead",
			size = Vector3.new(6.4, 2.2, 0.5),
			cf = headCF,
			color = Color3.fromRGB(255, 242, 215),
			material = Enum.Material.Neon,
			parent = tower,
			canCollide = false,
			transparency = 0.15,
		})
		lampHead.CanQuery = false

		local spotLight = Instance.new("SpotLight")
		spotLight.Name = "PitFloodSpotLight"
		spotLight.Face = Enum.NormalId.Front
		spotLight.Color = Color3.fromRGB(255, 240, 214)
		spotLight.Range = 60
		spotLight.Brightness = 3.2
		spotLight.Angle = 75
		spotLight.Shadows = true
		spotLight.Parent = lampHead
	end
end

local function _buildWorld(): ()
	_hideDefaultBaseplate()
	_buildSmoothTerrainCanyon()

	local existing = Workspace:FindFirstChild("ScrapTitanArena")
	if existing then
		existing:Destroy()
	end

	local arena = Instance.new("Folder")
	arena.Name = "ScrapTitanArena"
	arena.Parent = Workspace
	_arenaFolder = arena

	-- EBENE 1: The Deep Pit (Radius 105)
	_makePart({
		name = "PitFloor",
		size = Vector3.new(1, TitanConfig.PIT_RADIUS * 2, TitanConfig.PIT_RADIUS * 2),
		cf = CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(48, 52, 58),
		material = Enum.Material.Concrete,
		parent = arena,
		shape = Enum.PartType.Cylinder,
	})
	_makePart({
		name = "TitanPedestal",
		size = Vector3.new(2.2, 60, 60),
		cf = CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(68, 72, 80),
		material = Enum.Material.Slate,
		parent = arena,
		shape = Enum.PartType.Cylinder,
	})

	-- 4 leuchtende Schlacke-/Säure-Kanäle + Stahl-Brücken
	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		_makePart({
			name = "SlagChannel_" .. tostring(i),
			size = Vector3.new(6, 0.3, 62),
			cf = CFrame.lookAt(dir * 64 + Vector3.new(0, 0.65, 0), Vector3.new(0, 0.65, 0)),
			color = Color3.fromRGB(95, 235, 70),
			material = Enum.Material.Neon,
			parent = arena,
			canCollide = false,
		})
		_makePart({
			name = "ChannelGrate_" .. tostring(i),
			size = Vector3.new(9, 0.5, 10),
			cf = CFrame.lookAt(dir * 60 + Vector3.new(0, 1.1, 0), Vector3.new(0, 1.1, 0)),
			color = Color3.fromRGB(115, 122, 130),
			material = Enum.Material.DiamondPlate,
			parent = arena,
		})
	end

	-- 4 Kletter-Gerüste (NE, NW, SE, SW)
	for i = 1, 4 do
		local diagAngle = ((i - 1) * 0.5 + 0.25) * math.pi
		_buildScaffolding(arena, diagAngle, i)
	end

	-- 4 Jump Pads (N, S, O, W)
	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		_buildJumpPad(arena, Vector3.new(math.cos(ang) * 38, 1.1, math.sin(ang) * 38), i)
	end

	-- Dynamisch steigender Säure-Pegel
	_acidY = TitanConfig.ACID_MIN_Y
	_acidRising = false
	_acidPart = _makePart({
		name = "AcidSurface",
		size = Vector3.new(0.8, TitanConfig.PIT_RADIUS * 1.98, TitanConfig.PIT_RADIUS * 1.98),
		cf = CFrame.new(0, _acidY, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(90, 255, 75),
		material = Enum.Material.Neon,
		parent = arena,
		canCollide = false,
		transparency = 0.42,
		shape = Enum.PartType.Cylinder,
	})

	-- EBENE 2: The Industrial Rim (Y = 18) + 24 Segmente + Lichtmasten + 4 Ziplines + 4 breite Rampen
	local rimSegments = 24
	for i = 1, rimSegments do
		local ang = ((i - 0.5) / rimSegments) * math.pi * 2
		local pos = Vector3.new(math.cos(ang) * (TitanConfig.PIT_RADIUS + 11), TitanConfig.DOCK_HEIGHT * 0.5, math.sin(ang) * (TitanConfig.PIT_RADIUS + 11))
		_makePart({
			name = "PitRim_" .. tostring(i),
			size = Vector3.new(32, TitanConfig.DOCK_HEIGHT, 24),
			cf = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0)),
			color = Color3.fromRGB(64, 68, 76),
			material = Enum.Material.Slate,
			parent = arena,
		})
	end

	for i = 1, 4 do
		local ang = ((i - 1) / 4) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		local ramp = Instance.new("WedgePart")
		ramp.Name = "PitRamp_" .. tostring(i)
		ramp.Size = Vector3.new(18, TitanConfig.DOCK_HEIGHT, 48)
		local pos = dir * (TitanConfig.PIT_RADIUS - 12) + Vector3.new(0, TitanConfig.DOCK_HEIGHT * 0.5, 0)
		ramp.CFrame = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
		ramp.Anchored = true
		ramp.Material = Enum.Material.DiamondPlate
		ramp.Color = Color3.fromRGB(125, 132, 142)
		ramp.Parent = arena

		_buildZipline(arena, ang + math.pi * 0.25, i)
	end

	-- 4 erhöhte Pit-Flutlichtmasten am inneren Rim (R = 88, Y = 34, gerichtet auf PIT_CENTER)
	_buildPitFloodlightTowers(arena)

	-- 12 Verbindungsbrücken zwischen den Docks auf Y=18
	for i = 1, TitanConfig.DOCK_COUNT do
		local a1 = ((i - 1) / TitanConfig.DOCK_COUNT) * math.pi * 2
		local a2 = (i / TitanConfig.DOCK_COUNT) * math.pi * 2
		local p1 = Vector3.new(math.cos(a1) * TitanConfig.DOCK_RADIUS, TitanConfig.DOCK_HEIGHT - 0.5, math.sin(a1) * TitanConfig.DOCK_RADIUS)
		local p2 = Vector3.new(math.cos(a2) * TitanConfig.DOCK_RADIUS, TitanConfig.DOCK_HEIGHT - 0.5, math.sin(a2) * TitanConfig.DOCK_RADIUS)
		_makePart({
			name = "DockBridge_" .. tostring(i),
			size = Vector3.new(7, 0.8, (p2 - p1).Magnitude - 14),
			cf = CFrame.lookAt(p1:Lerp(p2, 0.5), p2),
			color = Color3.fromRGB(92, 98, 108),
			material = Enum.Material.Metal,
			parent = arena,
		})
	end

	-- EBENE 3: Black Market Hub
	_buildBlackMarketHub(arena)

	-- SKYLINE, SCHORNSTEINE, VENTILATOREN & GRUBEN-HOLOGRAMM
	local towerTopAttachments: { Attachment } = {}
	for i = 1, 6 do
		local ang = ((i - 1) / 6) * math.pi * 2 + 0.25
		local tPos = Vector3.new(math.cos(ang) * 175, 0, math.sin(ang) * 175)
		local tower = Instance.new("Model")
		tower.Name = "SmokestackTower_" .. tostring(i)
		tower.Parent = arena

		local towerBase = _makePart({
			name = "TowerBase",
			size = Vector3.new(16, 26, 16),
			cf = CFrame.new(tPos + Vector3.new(0, 13, 0)),
			color = Color3.fromRGB(56, 61, 71),
			material = Enum.Material.Concrete,
			parent = tower,
		})
		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.SmokestackTower, towerBase.CFrame, tower) then
			towerBase.Transparency = 1
			towerBase.CanCollide = false
		end
		_makePart({
			name = "TowerShaft",
			size = Vector3.new(9, 52, 9),
			cf = CFrame.new(tPos + Vector3.new(0, 52, 0)),
			color = Color3.fromRGB(72, 78, 88),
			material = Enum.Material.Metal,
			parent = tower,
		})
		local topCap = _makePart({
			name = "TowerBeacon",
			size = Vector3.new(4, 3, 4),
			cf = CFrame.new(tPos + Vector3.new(0, 79.5, 0)),
			color = Color3.fromRGB(255, 45, 55),
			material = Enum.Material.Neon,
			parent = tower,
		})
		local bLight = Instance.new("PointLight")
		bLight.Color = Color3.fromRGB(255, 50, 50)
		bLight.Range = 36
		bLight.Brightness = 2
		bLight.Parent = topCap

		local smoke = Instance.new("ParticleEmitter")
		smoke.Name = "AmbientSmoke"
		smoke.Color = ColorSequence.new(Color3.fromRGB(80, 86, 95), Color3.fromRGB(35, 38, 44))
		smoke.Size = NumberSequence.new(4, 14)
		smoke.Transparency = NumberSequence.new(0.45, 1)
		smoke.Lifetime = NumberRange.new(4, 7)
		smoke.Rate = 12
		smoke.Speed = NumberRange.new(6, 12)
		smoke.Parent = topCap

		local att = Instance.new("Attachment")
		att.Position = Vector3.new(0, -10, 0)
		att.Parent = topCap
		table.insert(towerTopAttachments, att)
	end

	local godrayAnchor = _makePart({
		name = "PitGodrayAnchor",
		size = Vector3.new(1, 1, 1),
		cf = CFrame.new(TitanConfig.PIT_CENTER + Vector3.new(0, 6, 0)),
		color = Color3.fromRGB(0, 0, 0),
		material = Enum.Material.SmoothPlastic,
		parent = arena,
		canCollide = false,
		transparency = 1,
	})
	godrayAnchor.CanQuery = false
	local godrayTargetAtt = Instance.new("Attachment")
	godrayTargetAtt.Name = "GodrayTarget"
	godrayTargetAtt.Parent = godrayAnchor

	for i = 1, #towerTopAttachments do
		local nextIdx = (i % #towerTopAttachments) + 1
		local beam = Instance.new("Beam")
		beam.Name = "SkylineCable_" .. tostring(i)
		beam.Attachment0 = towerTopAttachments[i]
		beam.Attachment1 = towerTopAttachments[nextIdx]
		beam.Color = ColorSequence.new(Color3.fromRGB(35, 38, 44))
		beam.Width0 = 0.65
		beam.Width1 = 0.65
		beam.CurveSize0 = -16
		beam.CurveSize1 = -16
		beam.FaceCamera = true
		beam.Parent = arena

		-- Volumetric Spotlight Godray cone from each SmokestackTower top into the pit
		local godray = Instance.new("Beam")
		godray.Name = "TowerGodray_" .. tostring(i)
		godray.Attachment0 = towerTopAttachments[i]
		godray.Attachment1 = godrayTargetAtt
		godray.Color = ColorSequence.new(Color3.fromRGB(255, 198, 120), Color3.fromRGB(95, 225, 255))
		godray.FaceCamera = true
		godray.LightEmission = 0.9
		godray.Width0 = 3
		godray.Width1 = 28
		godray.Transparency = NumberSequence.new(0.78, 1)
		godray.Parent = arena
	end

	-- 8 rotierende Abluft-Ventilatoren an den Grubenwänden
	for i = 1, 8 do
		local ang = ((i - 1) / 8) * math.pi * 2 + 0.15
		local fanPos = Vector3.new(math.cos(ang) * 102, 10, math.sin(ang) * 102)
		local fanCF = CFrame.lookAt(fanPos, Vector3.new(0, 10, 0))
		_makePart({
			name = "FanShroud_" .. tostring(i),
			size = Vector3.new(8.5, 8.5, 1.5),
			cf = fanCF,
			color = Color3.fromRGB(42, 46, 54),
			material = Enum.Material.Metal,
			parent = arena,
		})
		local fanBlade = _makePart({
			name = "SpinningFanBlade",
			size = Vector3.new(6.8, 1.1, 0.4),
			cf = fanCF * CFrame.new(0, 0, -0.9),
			color = Color3.fromRGB(212, 155, 75),
			material = Enum.Material.Metal,
			parent = arena,
			canCollide = false,
		})
		AssetRegistry.attachVisualToPart(AssetRegistry.NAMES.IndustrialFan, fanBlade)
	end

	-- Leuchtende Industrie-Rohrleitungen rund um den Rim
	for i = 1, 12 do
		local ang = ((i - 1) / 12) * math.pi * 2
		local pPos = Vector3.new(math.cos(ang) * 120, TitanConfig.DOCK_HEIGHT + 0.8, math.sin(ang) * 120)
		local conduitPipe = _makePart({
			name = "ConduitPipe_" .. tostring(i),
			size = Vector3.new(1.2, 1.2, 22),
			cf = CFrame.lookAt(pPos, Vector3.new(0, pPos.Y, 0)) * CFrame.Angles(0, math.pi * 0.5, 0),
			color = if i % 2 == 0 then Color3.fromRGB(0, 225, 255) else Color3.fromRGB(95, 235, 70),
			material = Enum.Material.Neon,
			parent = arena,
			canCollide = false,
		})
		if AssetRegistry.cloneVisual(AssetRegistry.NAMES.AcidPipeSegment, conduitPipe.CFrame, arena) then
			conduitPipe.Transparency = 1
		end
	end

	-- Warnstreifen-Neon-Akzente rund um den Grubenrand (Pit Rim)
	for i = 1, 24 do
		local ang = ((i - 1) / 24) * math.pi * 2
		local rPos = Vector3.new(math.cos(ang) * 103.5, TitanConfig.DOCK_HEIGHT + 0.14, math.sin(ang) * 103.5)
		local rCF = CFrame.lookAt(rPos, Vector3.new(0, rPos.Y, 0))
		local isHazardAmber = i % 2 == 1
		local stripe = _makePart({
			name = "PitRimWarningStripe_" .. tostring(i),
			size = Vector3.new(11.5, 0.28, 1.6),
			cf = rCF,
			color = if isHazardAmber then Color3.fromRGB(255, 175, 35) else Color3.fromRGB(28, 32, 38),
			material = if isHazardAmber then Enum.Material.Neon else Enum.Material.Metal,
			parent = arena,
			canCollide = false,
		})
		stripe.CanQuery = false
	end

	-- Leuchtende Säure-Kanal-Gitter (Acid-Channel Grates) rund um den Rim
	for i = 1, 12 do
		local ang = ((i - 0.5) / 12) * math.pi * 2
		local gPos = Vector3.new(math.cos(ang) * 111, TitanConfig.DOCK_HEIGHT + 0.08, math.sin(ang) * 111)
		local gCF = CFrame.lookAt(gPos, Vector3.new(0, gPos.Y, 0))
		local glow = _makePart({
			name = "AcidChannelGlow_" .. tostring(i),
			size = Vector3.new(12, 0.14, 3.2),
			cf = gCF,
			color = Color3.fromRGB(85, 240, 75),
			material = Enum.Material.Neon,
			parent = arena,
			canCollide = false,
			transparency = 0.2,
		})
		glow.CanQuery = false

		for barIdx = -1, 1 do
			local bar = _makePart({
				name = "AcidGrateBar_" .. tostring(i) .. "_" .. tostring(barIdx),
				size = Vector3.new(12.2, 0.22, 0.45),
				cf = gCF * CFrame.new(0, 0.08, barIdx * 1.05),
				color = Color3.fromRGB(36, 40, 48),
				material = Enum.Material.DiamondPlate,
				parent = arena,
				canCollide = false,
			})
			bar.CanQuery = false
		end
	end

	-- Riesiges diegetisches Titan-Hologramm über der Grube (Y = 56)
	table.clear(_pitHoloLabels)
	local holoRing = _makePart({
		name = "PitHologramRing",
		size = Vector3.new(1.2, 34, 34),
		cf = CFrame.new(0, 56, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = Color3.fromRGB(0, 228, 255),
		material = Enum.Material.Neon,
		parent = arena,
		canCollide = false,
		transparency = 0.55,
		shape = Enum.PartType.Cylinder,
	})
	_pitHoloRing = holoRing

	local holoCore = _makePart({
		name = "PitHologramDisplay",
		size = Vector3.new(24, 9, 24),
		cf = CFrame.new(0, 62, 0),
		color = Color3.fromRGB(16, 20, 28),
		material = Enum.Material.ForceField,
		parent = arena,
		canCollide = false,
		transparency = 0.35,
	})
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }) do
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 24
		sg.Parent = holoCore

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Text = "SCRAP TITAN\nBEREIT"
		lbl.TextColor3 = Color3.fromRGB(0, 228, 255)
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Parent = sg
		table.insert(_pitHoloLabels, lbl)
	end
end

function WorldBuilderService.updatePitHologram(title: string, subtitle: string, accentColor: Color3): ()
	if _pitHoloRing and _pitHoloRing.Parent then
		_pitHoloRing.Color = accentColor
	end
	for _, lbl in ipairs(_pitHoloLabels) do
		if lbl.Parent then
			lbl.Text = string.format("%s\n%s", title, subtitle)
			lbl.TextColor3 = accentColor
		end
	end
end

function WorldBuilderService.getArenaFolder(): Folder
	if not _arenaFolder then
		_buildWorld()
	end
	return _arenaFolder :: Folder
end

function WorldBuilderService.setAcidRising(rising: boolean): ()
	_acidRising = rising
end

function WorldBuilderService.setAcidOverride(color: Color3?, minHeight: number?): ()
	_acidColorOverride = color
	_acidHeightOverride = minHeight
	if _acidPart and _acidPart.Parent then
		_acidPart.Color = color or Color3.fromRGB(90, 255, 75)
	end
end

function WorldBuilderService.getAcidState(): (number, boolean)
	return _acidY, _acidRising
end

function WorldBuilderService.init(): ()
	_buildWorld()

	-- Säure-Pegel & Schaden-Loop
	RunService.Heartbeat:Connect(function(dt: number)
		local baseTarget = if _acidRising then TitanConfig.ACID_MAX_Y else TitanConfig.ACID_MIN_Y
		local targetY = math.max(baseTarget, _acidHeightOverride or TitanConfig.ACID_MIN_Y)
		if math.abs(_acidY - targetY) > 0.02 then
			local step = TitanConfig.ACID_RISE_SPEED * dt
			if _acidY < targetY then
				_acidY = math.min(targetY, _acidY + step)
			else
				_acidY = math.max(targetY, _acidY - step * 1.8)
			end
			if _acidPart and _acidPart.Parent then
				_acidPart.CFrame = CFrame.new(0, _acidY, 0) * CFrame.Angles(0, 0, math.rad(90))
			end
		end

		if _acidY > 0.8 then
			local now = os.clock()
			for _, player in ipairs(Players:GetPlayers()) do
				local char = player.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
					if hrp.Position.Magnitude <= TitanConfig.PIT_RADIUS and hrp.Position.Y < _acidY + 1.5 then
						if not _acidDamageCooldown[player] or now - _acidDamageCooldown[player] >= 0.8 then
							_acidDamageCooldown[player] = now
							hum:TakeDamage(TitanConfig.ACID_DAMAGE_PER_TICK)
							PlayerDataService.sendToast(
								player,
								"SÄURE-ALARM! Hoch auf Gerüste oder Zipline!",
								Color3.fromRGB(115, 255, 80)
							)
						end
					end
				end
			end
		end
	end)

	-- Leaderboard-Update alle 3s
	task.spawn(function()
		while true do
			task.wait(3)
			if _leaderboardLabel and _leaderboardLabel.Parent then
				local entries: { { name: string, cash: number, passive: number } } = {}
				for _, p in ipairs(Players:GetPlayers()) do
					local s = PlayerDataService.get(p)
					if s then
						table.insert(entries, {
							name = p.DisplayName,
							cash = s.cash,
							passive = PlayerDataService.getPassiveIncome(p),
						})
					end
				end
				table.sort(entries, function(a, b)
					return a.cash > b.cash
				end)
				local lines = { "TOP SAMMLER" }
				for idx = 1, math.min(5, #entries) do
					local e = entries[idx]
					table.insert(lines, string.format("#%d %s — $%d (+$%d/s)", idx, e.name, e.cash, e.passive))
				end
				_leaderboardLabel.Text = table.concat(lines, "\n")
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		_acidDamageCooldown[player] = nil
		_jumpPadCooldown[player] = nil
		_ziplineActive[player] = nil
		_ziplineLimiter.clear(player)
		_hubBoothLimiter.clear(player)
	end)
end

return WorldBuilderService
