--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared:WaitForChild("config"):WaitForChild("EconomyConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local ZoneGameplayService = {}

type MutationRoll = {
	id: string,
	label: string,
	cashMult: number,
	color: Color3,
	isRare: boolean,
}

type WreckSpec = {
	wreckId: string,
	zoneId: string,
	displayName: string,
	groundPos: Vector3,
	zoneMult: number,
	maxHp: number,
	baseCash: number,
	accentColor: Color3,
	kind: "RustMech" | "SlagCore" | "PlasmaCoil" | "AbyssalRelic",
}

type WreckRecord = {
	spec: WreckSpec,
	model: Model,
	targetPart: Part,
	hpLabel: TextLabel,
	hpFill: Frame,
	billboard: BillboardGui,
	broken: boolean,
}

type PortalSpec = {
	name: string,
	zoneId: string,
	title: string,
	multiplierText: string,
	hazardText: string,
	unlockText: string,
	requiredCutterLevel: number,
	cf: CFrame,
	accentColor: Color3,
	pushBackOffset: Vector3,
}

type JumpPadSpec = {
	name: string,
	pos: Vector3,
	velocity: Vector3,
	color: Color3,
}

local WRECK_RESPAWN_SEC = 18.0
local JUMPPAD_COOLDOWN_SEC = 0.85
local PORTAL_BOUNCE_COOLDOWN_SEC = 1.2

local _wrecksFolder: Folder? = nil
local _portalsFolder: Folder? = nil
local _jumpPadsFolder: Folder? = nil
local _wreckRecords: { [BasePart]: WreckRecord } = {}
local _wreckList: { WreckRecord } = {}
local _portalCount = 0
local _jumpCooldowns: { [Player]: number } = {}
local _portalCooldowns: { [Player]: number } = {}

local MUTATIONS_BY_ZONE: { [string]: { MutationRoll } } = {
	RustCanyon = {
		{
			id = "Verrostet",
			label = "VERROSTET",
			cashMult = 1.0,
			color = Color3.fromRGB(255, 165, 65),
			isRare = false,
		},
		{
			id = "Ueberladen",
			label = "UEBERLADEN",
			cashMult = 1.35,
			color = Color3.fromRGB(255, 210, 75),
			isRare = true,
		},
	},
	MoltenFoundry = {
		{
			id = "Verrostet",
			label = "VERROSTET",
			cashMult = 1.05,
			color = Color3.fromRGB(255, 130, 45),
			isRare = false,
		},
		{
			id = "Ueberladen",
			label = "UEBERLADEN",
			cashMult = 1.45,
			color = Color3.fromRGB(255, 90, 35),
			isRare = true,
		},
	},
	ReactorCore = {
		{
			id = "Ueberladen",
			label = "UEBERLADEN",
			cashMult = 1.25,
			color = Color3.fromRGB(60, 235, 255),
			isRare = false,
		},
		{
			id = "Radioaktiv",
			label = "RADIOAKTIV",
			cashMult = 1.65,
			color = Color3.fromRGB(115, 255, 140),
			isRare = true,
		},
	},
	AbyssalGraveyard = {
		{
			id = "Abyssal",
			label = "ABYSSAL",
			cashMult = 1.85,
			color = Color3.fromRGB(205, 75, 255),
			isRare = true,
		},
	},
}

local WRECK_SPECS: { WreckSpec } = {
	-- Zone 1: Rust Canyon (1.2x Cash, X=-210..-345, Z=-65..+65, ground Y=18)
	{
		wreckId = "Z1_RustMech_1",
		zoneId = "RustCanyon",
		displayName = "ROST-MECH CHASSIS",
		groundPos = Vector3.new(-225, 18, -22),
		zoneMult = 1.2,
		maxHp = 120,
		baseCash = 45,
		accentColor = Color3.fromRGB(255, 165, 48),
		kind = "RustMech",
	},
	{
		wreckId = "Z1_ScrapPod_2",
		zoneId = "RustCanyon",
		displayName = "SCHROTT-CONTAINER",
		groundPos = Vector3.new(-255, 18, 28),
		zoneMult = 1.2,
		maxHp = 135,
		baseCash = 52,
		accentColor = Color3.fromRGB(255, 165, 48),
		kind = "RustMech",
	},
	{
		wreckId = "Z1_RustMech_3",
		zoneId = "RustCanyon",
		displayName = "TITAN-WRACKTORSO",
		groundPos = Vector3.new(-295, 18, -48),
		zoneMult = 1.2,
		maxHp = 150,
		baseCash = 60,
		accentColor = Color3.fromRGB(255, 165, 48),
		kind = "RustMech",
	},
	{
		wreckId = "Z1_ScrapPod_4",
		zoneId = "RustCanyon",
		displayName = "CANYON-FRACHTBOX",
		groundPos = Vector3.new(-335, 18, 12),
		zoneMult = 1.2,
		maxHp = 160,
		baseCash = 68,
		accentColor = Color3.fromRGB(255, 165, 48),
		kind = "RustMech",
	},

	-- Zone 2: Molten Foundry (1.8x Cash, steel catwalks Y=18.8)
	{
		wreckId = "Z2_SlagCore_1",
		zoneId = "MoltenFoundry",
		displayName = "SCHLACKEN-KERN",
		groundPos = Vector3.new(245, 18.8, 0),
		zoneMult = 1.8,
		maxHp = 240,
		baseCash = 110,
		accentColor = Color3.fromRGB(255, 92, 28),
		kind = "SlagCore",
	},
	{
		wreckId = "Z2_SmelterCap_2",
		zoneId = "MoltenFoundry",
		displayName = "SCHMELZ-KONDENSATOR",
		groundPos = Vector3.new(295, 18.8, -58),
		zoneMult = 1.8,
		maxHp = 275,
		baseCash = 128,
		accentColor = Color3.fromRGB(255, 92, 28),
		kind = "SlagCore",
	},
	{
		wreckId = "Z2_SlagCore_3",
		zoneId = "MoltenFoundry",
		displayName = "MAGMA-REAKTORZELLE",
		groundPos = Vector3.new(325, 18.8, 58),
		zoneMult = 1.8,
		maxHp = 300,
		baseCash = 145,
		accentColor = Color3.fromRGB(255, 92, 28),
		kind = "SlagCore",
	},

	-- Zone 3: Reactor Core (2.5x Cash, Reactor catwalk segments Y=18.9)
	{
		wreckId = "Z3_PlasmaCoil_1",
		zoneId = "ReactorCore",
		displayName = "PLASMA-SPULE ALPHA",
		groundPos = Vector3.new(
			-180 + math.cos((0.5 / 12) * math.pi * 2) * 64,
			18.9,
			272 + math.sin((0.5 / 12) * math.pi * 2) * 64
		),
		zoneMult = 2.5,
		maxHp = 420,
		baseCash = 210,
		accentColor = Color3.fromRGB(0, 235, 255),
		kind = "PlasmaCoil",
	},
	{
		wreckId = "Z3_PlasmaCoil_2",
		zoneId = "ReactorCore",
		displayName = "PLASMA-SPULE BETA",
		groundPos = Vector3.new(
			-180 + math.cos((4.5 / 12) * math.pi * 2) * 64,
			18.9,
			272 + math.sin((4.5 / 12) * math.pi * 2) * 64
		),
		zoneMult = 2.5,
		maxHp = 460,
		baseCash = 235,
		accentColor = Color3.fromRGB(0, 235, 255),
		kind = "PlasmaCoil",
	},
	{
		wreckId = "Z3_PlasmaCoil_3",
		zoneId = "ReactorCore",
		displayName = "HOCHSPANNUNGS-KERN",
		groundPos = Vector3.new(
			-180 + math.cos((8.5 / 12) * math.pi * 2) * 64,
			18.9,
			272 + math.sin((8.5 / 12) * math.pi * 2) * 64
		),
		zoneMult = 2.5,
		maxHp = 500,
		baseCash = 260,
		accentColor = Color3.fromRGB(0, 235, 255),
		kind = "PlasmaCoil",
	},

	-- Zone 4: Abyssal Graveyard (3.5x Cash, crater shrine rim Y=22.25)
	{
		wreckId = "Z4_AbyssalRelic_1",
		zoneId = "AbyssalGraveyard",
		displayName = "ABYSSAL-RELIKT I",
		groundPos = Vector3.new(205 + 22, 22.25, 282),
		zoneMult = 3.5,
		maxHp = 750,
		baseCash = 420,
		accentColor = Color3.fromRGB(205, 75, 255),
		kind = "AbyssalRelic",
	},
	{
		wreckId = "Z4_AbyssalRelic_2",
		zoneId = "AbyssalGraveyard",
		displayName = "ABYSSAL-RELIKT II",
		groundPos = Vector3.new(205 - 11, 22.25, 282 + 19),
		zoneMult = 3.5,
		maxHp = 820,
		baseCash = 465,
		accentColor = Color3.fromRGB(205, 75, 255),
		kind = "AbyssalRelic",
	},
	{
		wreckId = "Z4_AbyssalRelic_3",
		zoneId = "AbyssalGraveyard",
		displayName = "UR-TITAN HERZKERN",
		groundPos = Vector3.new(205 - 11, 22.25, 282 - 19),
		zoneMult = 3.5,
		maxHp = 900,
		baseCash = 520,
		accentColor = Color3.fromRGB(205, 75, 255),
		kind = "AbyssalRelic",
	},
}

local function _makePart(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	parent: Instance,
	canCollide: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = if canCollide ~= nil then canCollide else true
	p.Parent = parent
	return p
end

local function _rollMutation(zoneId: string): MutationRoll
	local pool = MUTATIONS_BY_ZONE[zoneId] or MUTATIONS_BY_ZONE.RustCanyon
	if #pool == 1 then
		return pool[1]
	end
	local roll = math.random()
	if roll >= 0.72 then
		return pool[#pool]
	end
	return pool[1]
end

local function _updateWreckHpGui(record: WreckRecord, hp: number): ()
	local maxHp = record.spec.maxHp
	local ratio = math.clamp(hp / math.max(1, maxHp), 0, 1)
	record.hpFill.Size = UDim2.fromScale(ratio, 1)
	record.hpLabel.Text =
		string.format("%s  %d / %d HP", record.spec.displayName, math.max(0, math.ceil(hp)), maxHp)
end

local function _buildWreckAssembly(parent: Folder, spec: WreckSpec): WreckRecord
	local model = Instance.new("Model")
	model.Name = spec.wreckId
	model.Parent = parent

	-- Grounded pedestal embedded -2 studs into ground/platform (total height 3.0 -> center at groundY - 0.5)
	local pedestal = _makePart(
		"Pedestal",
		Vector3.new(8.2, 3.0, 8.2),
		CFrame.new(spec.groundPos + Vector3.new(0, -0.5, 0)),
		Color3.fromRGB(68, 76, 88),
		Enum.Material.DiamondPlate,
		model,
		true
	)
	pedestal.MaterialVariant = "ScrapHazardStripes"

	-- Anchor struts around pedestal
	for _, offset in ipairs({
		Vector3.new(-3.2, 2.2, -3.2),
		Vector3.new(3.2, 2.2, -3.2),
		Vector3.new(-3.2, 2.2, 3.2),
		Vector3.new(3.2, 2.2, 3.2),
	}) do
		local strut = _makePart(
			"Strut",
			Vector3.new(0.9, 3.2, 0.9),
			CFrame.new(spec.groundPos + offset),
			Color3.fromRGB(82, 92, 106),
			Enum.Material.Metal,
			model,
			true
		)
		strut.MaterialVariant = "ScrapGunmetal"
	end

	-- Cuttable target core part
	local targetSize = if spec.kind == "AbyssalRelic"
		then Vector3.new(5.2, 6.2, 5.2)
		elseif spec.kind == "PlasmaCoil" then Vector3.new(4.8, 5.6, 4.8)
		elseif spec.kind == "SlagCore" then Vector3.new(4.6, 4.8, 4.6)
		else Vector3.new(5.4, 4.4, 5.4)

	local targetPart = _makePart(
		"TargetCore",
		targetSize,
		CFrame.new(spec.groundPos + Vector3.new(0, 1.0 + targetSize.Y * 0.5, 0)),
		spec.accentColor,
		Enum.Material.Neon,
		model,
		true
	)
	if spec.kind == "PlasmaCoil" or spec.kind == "SlagCore" then
		targetPart.Shape = Enum.PartType.Cylinder
		targetPart.CFrame = CFrame.new(spec.groundPos + Vector3.new(0, 1.0 + targetSize.Y * 0.5, 0))
			* CFrame.Angles(0, 0, math.rad(90))
	end

	targetPart:SetAttribute("IsZoneWreck", true)
	targetPart:SetAttribute("ZoneId", spec.zoneId)
	targetPart:SetAttribute("WreckId", spec.wreckId)
	targetPart:SetAttribute("MaxHp", spec.maxHp)
	targetPart:SetAttribute("Hp", spec.maxHp)
	targetPart:SetAttribute("CashValue", spec.baseCash)
	targetPart:SetAttribute("Value", spec.baseCash)

	local light = Instance.new("PointLight")
	light.Color = spec.accentColor
	light.Brightness = 1.8
	light.Range = 28
	light.Shadows = false
	light.Parent = targetPart

	-- Glowing HP BillboardGui (LightInfluence = 0)
	local bb = Instance.new("BillboardGui")
	bb.Name = "WreckHpGui"
	bb.Size = UDim2.fromOffset(180, 48)
	bb.StudsOffset = Vector3.new(0, targetSize.Y * 0.65 + 2.2, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 85
	bb.LightInfluence = 0
	bb.Parent = targetPart

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	bg.BackgroundTransparency = 0.15
	bg.BorderSizePixel = 0
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local stroke = Instance.new("UIStroke")
	stroke.Color = spec.accentColor
	stroke.Thickness = 2
	stroke.Parent = bg

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -10, 0.52, 0)
	title.Position = UDim2.fromOffset(5, 2)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextColor3 = Color3.fromRGB(240, 245, 255)
	title.TextScaled = true
	title.Text = string.format("%s  %d / %d HP", spec.displayName, spec.maxHp, spec.maxHp)
	title.Parent = bg

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -12, 0, 10)
	barBg.Position = UDim2.new(0, 6, 0.64, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(32, 38, 50)
	barBg.BorderSizePixel = 0
	barBg.Parent = bg

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(1, 1)
	barFill.BackgroundColor3 = spec.accentColor
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg

	local record: WreckRecord = {
		spec = spec,
		model = model,
		targetPart = targetPart,
		hpLabel = title,
		hpFill = barFill,
		billboard = bb,
		broken = false,
	}
	_wreckRecords[targetPart] = record
	table.insert(_wreckList, record)
	return record
end

local function _buildPortal(parent: Folder, spec: PortalSpec): ()
	local model = Instance.new("Model")
	model.Name = spec.name
	model.Parent = parent

	-- Twin grounded pillars embedded -2 studs below Y=0 of cf
	for _, side in ipairs({ -10, 10 }) do
		local pillar = _makePart(
			"Pillar_" .. tostring(side),
			Vector3.new(3.6, 20, 3.6),
			spec.cf * CFrame.new(side, 8, 0),
			Color3.fromRGB(72, 84, 102),
			Enum.Material.Metal,
			model,
			true
		)
		pillar.MaterialVariant = "ScrapCarbonAlloy"
	end

	-- Arch header beam
	local header = _makePart(
		"HeaderBeam",
		Vector3.new(24, 4.5, 4.0),
		spec.cf * CFrame.new(0, 18.5, 0),
		Color3.fromRGB(64, 74, 90),
		Enum.Material.DiamondPlate,
		model,
		true
	)
	header.MaterialVariant = "ScrapHazardStripes"

	local light = Instance.new("PointLight")
	light.Color = spec.accentColor
	light.Brightness = 1.8
	light.Range = 42
	light.Shadows = false
	light.Parent = header

	-- SurfaceGui (LightInfluence = 0) on both Front and Back of header
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "PortalSign_" .. face.Name
		gui.Face = face
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 32
		gui.Parent = header

		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
		frame.BorderSizePixel = 0
		frame.Parent = gui

		local stroke = Instance.new("UIStroke")
		stroke.Color = spec.accentColor
		stroke.Thickness = 3
		stroke.Parent = frame

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -16, 1, -8)
		lbl.Position = UDim2.fromOffset(8, 4)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextColor3 = spec.accentColor
		lbl.TextScaled = true
		lbl.Text = string.format(
			"%s | %s | %s | %s",
			spec.title,
			spec.multiplierText,
			spec.hazardText,
			spec.unlockText
		)
		lbl.Parent = frame
	end

	-- Translucent portal gate field
	local barrier = _makePart(
		"PortalField",
		Vector3.new(16, 15.5, 1.0),
		spec.cf * CFrame.new(0, 8.0, 0),
		spec.accentColor,
		Enum.Material.ForceField,
		model,
		false
	)
	barrier.Transparency = 0.72

	barrier.Touched:Connect(function(hit: BasePart)
		if Workspace:GetAttribute("UnlockAllZonesForTest") == true then
			return
		end
		local character = hit.Parent
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local now = os.clock()
		if
			_portalCooldowns[player]
			and (now - _portalCooldowns[player]) < PORTAL_BOUNCE_COOLDOWN_SEC
		then
			return
		end
		local cutterLvl = PlayerDataService.getUpgradeLevel(player, "CutterPower")
		if cutterLvl >= spec.requiredCutterLevel then
			return
		end
		_portalCooldowns[player] = now
		local alive, hrp = SecurityAudit.isAlive(player)
		if alive and hrp then
			hrp.CFrame = spec.cf * CFrame.new(spec.pushBackOffset)
			PlayerDataService.sendToast(
				player,
				string.format("%s gesperrt — benötigt %s", spec.title, spec.unlockText),
				spec.accentColor
			)
		end
	end)

	_portalCount += 1
end

local function _buildJumpPad(parent: Folder, spec: JumpPadSpec): ()
	local model = Instance.new("Model")
	model.Name = spec.name
	model.Parent = parent

	-- Grounded pad embedded -2 studs into platform (height 2.4 -> center at pos.Y - 0.8)
	local base = _makePart(
		"PadBase",
		Vector3.new(8.5, 2.4, 8.5),
		CFrame.new(spec.pos + Vector3.new(0, -0.8, 0)),
		Color3.fromRGB(72, 82, 98),
		Enum.Material.DiamondPlate,
		model,
		true
	)
	base.MaterialVariant = "ScrapHazardStripes"

	local padRing = _makePart(
		"PadGlow",
		Vector3.new(0.4, 7.0, 7.0),
		CFrame.new(spec.pos + Vector3.new(0, 0.45, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		spec.color,
		Enum.Material.Neon,
		model,
		false
	)
	padRing.Shape = Enum.PartType.Cylinder

	local light = Instance.new("PointLight")
	light.Color = spec.color
	light.Brightness = 1.6
	light.Range = 22
	light.Shadows = false
	light.Parent = padRing

	padRing.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local now = os.clock()
		if _jumpCooldowns[player] and (now - _jumpCooldowns[player]) < JUMPPAD_COOLDOWN_SEC then
			return
		end
		local alive, hrp = SecurityAudit.isAlive(player)
		if not alive or not hrp then
			return
		end
		_jumpCooldowns[player] = now
		hrp.AssemblyLinearVelocity = spec.velocity
	end)
end

function ZoneGameplayService.handleZoneWreckCut(
	player: Player,
	targetPart: BasePart,
	damage: number
): (boolean, boolean, number)
	local record = _wreckRecords[targetPart]
	if not record or record.broken then
		return false, false, 0
	end

	local maxHp = record.spec.maxHp
	local currentHp = (targetPart:GetAttribute("Hp") :: number?) or maxHp
	local newHp = math.max(0, currentHp - math.max(1, damage))
	targetPart:SetAttribute("Hp", newHp)
	_updateWreckHpGui(record, newHp)

	local hpRatio = math.clamp(newHp / math.max(1, maxHp), 0, 1)
	if newHp > 0 then
		return true, false, hpRatio
	end

	-- Wreck destroyed!
	record.broken = true
	targetPart.Transparency = 0.88
	targetPart.CanCollide = false
	targetPart.CanQuery = false
	record.billboard.Enabled = false

	local mutation = _rollMutation(record.spec.zoneId)
	local playerMult = PlayerDataService.getCashMultiplier(player)
	local zoneMult = EconomyConfig.getZoneWreckMultiplier(record.spec.zoneId)
	local payoutMult = EconomyConfig.applySoftCap(zoneMult * mutation.cashMult * playerMult)
	local totalCash = math.max(5, math.round(record.spec.baseCash * payoutMult))

	PlayerDataService.addCash(player, totalCash)
	PlayerDataService.sync(player)

	local orbPayload: Remotes.LootOrbBurstPayload = {
		origin = targetPart.Position,
		count = if mutation.isRare then 10 else 6,
		color = mutation.color,
		cashAmount = totalCash,
		rarityLabel = mutation.label,
	}
	Remotes.get("LootOrbBurst"):FireClient(player, orbPayload)

	if mutation.isRare or record.spec.zoneId == "AbyssalGraveyard" then
		local bannerPayload: Remotes.RareDropBannerPayload = {
			title = string.format("◆ %s DROP!", mutation.label),
			subtitle = string.format("%s (+$%d)", record.spec.displayName, totalCash),
			accentColor = mutation.color,
			rarityLabel = mutation.label,
		}
		Remotes.get("RareDropBanner"):FireClient(player, bannerPayload)
	end

	task.delay(WRECK_RESPAWN_SEC, function()
		if not targetPart.Parent then
			return
		end
		record.broken = false
		targetPart:SetAttribute("Hp", maxHp)
		targetPart.Transparency = 0
		targetPart.CanCollide = true
		targetPart.CanQuery = true
		record.billboard.Enabled = true
		_updateWreckHpGui(record, maxHp)
	end)

	return true, true, 0
end

function ZoneGameplayService.getWreckCount(): number
	if #_wreckList > 0 then
		return #_wreckList
	end
	local attr = Workspace:GetAttribute("ZoneWreckCount")
	if type(attr) == "number" then
		return attr
	end
	local folder = Workspace:FindFirstChild("ZoneWrecks")
	if folder then
		return #folder:GetChildren()
	end
	return 0
end

function ZoneGameplayService.getPortalCount(): number
	if _portalCount > 0 then
		return _portalCount
	end
	local attr = Workspace:GetAttribute("ZonePortalCount")
	if type(attr) == "number" then
		return attr
	end
	local folder = Workspace:FindFirstChild("ZonePortals")
	if folder then
		return #folder:GetChildren()
	end
	return 0
end

function ZoneGameplayService.damageWreckForTest(player: Player): boolean
	for _, record in ipairs(_wreckList) do
		if not record.broken then
			local hitAccepted =
				ZoneGameplayService.handleZoneWreckCut(player, record.targetPart, 25)
			return hitAccepted
		end
	end
	local folder = Workspace:FindFirstChild("ZoneWrecks")
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			local target = model:FindFirstChild("TargetCore")
			if target and target:IsA("BasePart") and target:GetAttribute("IsZoneWreck") == true then
				local hp = (target:GetAttribute("Hp") :: number?) or 100
				target:SetAttribute("Hp", math.max(1, hp - 25))
				return true
			end
		end
	end
	return false
end

function ZoneGameplayService.init(): ()
	for _, folderName in ipairs({ "ZoneWrecks", "ZonePortals", "ZoneJumpPads" }) do
		local existing = Workspace:FindFirstChild(folderName)
		if existing then
			existing:Destroy()
		end
	end

	table.clear(_wreckRecords)
	table.clear(_wreckList)
	_portalCount = 0

	local wrecksFolder = Instance.new("Folder")
	wrecksFolder.Name = "ZoneWrecks"
	wrecksFolder.Parent = Workspace
	_wrecksFolder = wrecksFolder

	for _, spec in ipairs(WRECK_SPECS) do
		_buildWreckAssembly(wrecksFolder, spec)
	end

	local portalsFolder = Instance.new("Folder")
	portalsFolder.Name = "ZonePortals"
	portalsFolder.Parent = Workspace
	_portalsFolder = portalsFolder

	local portalSpecs: { PortalSpec } = {
		{
			name = "ZoneGate_MoltenFoundry",
			zoneId = "MoltenFoundry",
			title = "MOLTEN FOUNDRY",
			multiplierText = "1.8x CASH",
			hazardText = "GEFAHR: LAVA",
			unlockText = "SCHNEIDER LVL 3",
			requiredCutterLevel = 3,
			cf = CFrame.lookAt(Vector3.new(166, 18, 0), Vector3.new(192, 18, 0)),
			accentColor = Color3.fromRGB(255, 92, 28),
			pushBackOffset = Vector3.new(0, 2, 14),
		},
		{
			name = "ZoneGate_ReactorCore",
			zoneId = "ReactorCore",
			title = "REACTOR CORE",
			multiplierText = "2.5x CASH",
			hazardText = "GEFAHR: SPANNUNG",
			unlockText = "SCHNEIDER LVL 5",
			requiredCutterLevel = 5,
			cf = CFrame.lookAt(Vector3.new(-130, 18, 148), Vector3.new(-155, 18, 190)),
			accentColor = Color3.fromRGB(0, 235, 255),
			pushBackOffset = Vector3.new(0, 2, 14),
		},
		{
			name = "ZoneGate_AbyssalGraveyard",
			zoneId = "AbyssalGraveyard",
			title = "ABYSSAL GRAVEYARD",
			multiplierText = "3.5x CASH",
			hazardText = "GEFAHR: ABYSSAL",
			unlockText = "SCHNEIDER LVL 8",
			requiredCutterLevel = 8,
			cf = CFrame.lookAt(Vector3.new(130, 18, 148), Vector3.new(155, 18, 190)),
			accentColor = Color3.fromRGB(205, 75, 255),
			pushBackOffset = Vector3.new(0, 2, 14),
		},
	}
	for _, pSpec in ipairs(portalSpecs) do
		_buildPortal(portalsFolder, pSpec)
	end

	local jumpPadsFolder = Instance.new("Folder")
	jumpPadsFolder.Name = "ZoneJumpPads"
	jumpPadsFolder.Parent = Workspace
	_jumpPadsFolder = jumpPadsFolder

	local jumpPadSpecs: { JumpPadSpec } = {
		-- Pit <-> Zone 1 (Rust Canyon)
		{
			name = "JumpPad_PitToRust",
			pos = Vector3.new(-142, 18, -12),
			velocity = Vector3.new(-92, 58, 0),
			color = Color3.fromRGB(255, 165, 48),
		},
		{
			name = "JumpPad_RustToPit",
			pos = Vector3.new(-194, 18, 12),
			velocity = Vector3.new(92, 58, 0),
			color = Color3.fromRGB(255, 165, 48),
		},
		-- Pit <-> Zone 2 (Molten Foundry)
		{
			name = "JumpPad_PitToFoundry",
			pos = Vector3.new(142, 18, -12),
			velocity = Vector3.new(92, 58, 0),
			color = Color3.fromRGB(255, 92, 28),
		},
		{
			name = "JumpPad_FoundryToPit",
			pos = Vector3.new(194, 18, 12),
			velocity = Vector3.new(-92, 58, 0),
			color = Color3.fromRGB(255, 92, 28),
		},
		-- Pit <-> Zone 3 (Reactor Core)
		{
			name = "JumpPad_PitToReactor",
			pos = Vector3.new(-102, 18, 112),
			velocity = Vector3.new(-65, 64, 92),
			color = Color3.fromRGB(0, 235, 255),
		},
		{
			name = "JumpPad_ReactorToPit",
			pos = Vector3.new(-158, 18, 194),
			velocity = Vector3.new(65, 64, -92),
			color = Color3.fromRGB(0, 235, 255),
		},
		-- Reactor Core Vertical Tier Boosters
		{
			name = "JumpPad_ReactorTier_A",
			pos = Vector3.new(-180 + 64, 18.9, 272),
			velocity = Vector3.new(-42, 85, 0),
			color = Color3.fromRGB(0, 235, 255),
		},
		{
			name = "JumpPad_ReactorTier_B",
			pos = Vector3.new(-180 - 64, 18.9, 272),
			velocity = Vector3.new(42, 85, 0),
			color = Color3.fromRGB(0, 235, 255),
		},
		-- Pit <-> Zone 4 (Abyssal Graveyard)
		{
			name = "JumpPad_PitToGraveyard",
			pos = Vector3.new(102, 18, 112),
			velocity = Vector3.new(65, 64, 92),
			color = Color3.fromRGB(205, 75, 255),
		},
		{
			name = "JumpPad_GraveyardToPit",
			pos = Vector3.new(158, 18, 194),
			velocity = Vector3.new(-65, 64, -92),
			color = Color3.fromRGB(205, 75, 255),
		},
	}
	for _, jSpec in ipairs(jumpPadSpecs) do
		_buildJumpPad(jumpPadsFolder, jSpec)
	end

	Workspace:SetAttribute("ZoneWreckCount", #_wreckList)
	Workspace:SetAttribute("ZonePortalCount", _portalCount)

	Players.PlayerRemoving:Connect(function(player: Player)
		_jumpCooldowns[player] = nil
		_portalCooldowns[player] = nil
	end)
end

return ZoneGameplayService
