--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local BossPhaseConfig = require(Shared:WaitForChild("config"):WaitForChild("BossPhaseConfig"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local WorldBuilderService = require(script.Parent:WaitForChild("WorldBuilderService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

type ShieldPylonUnit = {
	id: string,
	index: number,
	model: Model,
	crystal: BasePart,
	hpBarFill: Frame,
	hp: number,
	maxHp: number,
}

local TitanShieldService = {}

local PYLON_COUNT = 3
local PYLON_RADIUS = 44
local PYLON_Y = 4.5
local PYLON_MAX_HP = 120
local PYLON_CASH_REWARD = 120
local PYLON_XP_REWARD = 25
local MONITOR_INTERVAL = 1.5
local SHIELD_BREAK_DURATION = 6.0

local _initialized = false
local _pylons: { ShieldPylonUnit } = {}
local _trackedTitan: Model? = nil
local _beamTargetAttachment: Attachment? = nil
local _shieldBreakUntil = 0
local _shieldBreakToken = 0

local function _getFolder(): Folder
	local existing = Workspace:FindFirstChild("TitanShieldPylons")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "TitanShieldPylons"
	folder.Parent = Workspace
	return folder
end

local function _setShieldActive(active: boolean): ()
	Workspace:SetAttribute("TitanShieldActive", active)
end

local function _resetShieldBreak(): ()
	_shieldBreakToken += 1
	_shieldBreakUntil = 0
	Workspace:SetAttribute("ShieldBreakUntil", 0)
end

local function _activateShieldBreak(): ()
	_shieldBreakToken += 1
	local token = _shieldBreakToken
	_shieldBreakUntil = os.clock() + SHIELD_BREAK_DURATION
	Workspace:SetAttribute("ShieldBreakUntil", _shieldBreakUntil)
	task.delay(SHIELD_BREAK_DURATION, function()
		if _shieldBreakToken == token then
			_shieldBreakUntil = 0
			Workspace:SetAttribute("ShieldBreakUntil", 0)
		end
	end)
end

function TitanShieldService.isShieldBreakActive(): boolean
	return os.clock() < _shieldBreakUntil
end

local function _getOrCreateTitanBeamTarget(): Attachment?
	local titan = Workspace:FindFirstChild("ActiveTitan")
	if not titan or not titan:IsA("Model") then
		return nil
	end

	local anchor: Instance? = titan:FindFirstChild("TitanCore")
		or titan:FindFirstChild("TopBridge")
		or titan.PrimaryPart
		or titan:FindFirstChildWhichIsA("BasePart")

	if not anchor or not anchor:IsA("BasePart") then
		return nil
	end

	local existing = anchor:FindFirstChild("ShieldBeamTarget")
	if existing and existing:IsA("Attachment") then
		_beamTargetAttachment = existing
		return existing
	end

	local att = Instance.new("Attachment")
	att.Name = "ShieldBeamTarget"
	att.Parent = anchor
	_beamTargetAttachment = att
	return att
end

local function _getActivePhaseSpec(): BossPhaseConfig.BossPhaseSpec
	local phaseAttr = Workspace:GetAttribute("BossPhaseIndex")
	local phaseIdx = if typeof(phaseAttr) == "number" then phaseAttr else 1
	return BossPhaseConfig.getPhaseSpec(phaseIdx)
end

local function _spawnSinglePylon(
	folder: Folder,
	index: number,
	accentColor: Color3,
	titanAttachment: Attachment?
): ShieldPylonUnit
	local id = HttpService:GenerateGUID(false)
	local phaseSpec = _getActivePhaseSpec()
	local pylonMaxHp = math.floor(PYLON_MAX_HP * phaseSpec.shieldNodeHpMult + 0.5)
	local angle = ((index - 1) / PYLON_COUNT) * math.pi * 2 + math.rad(30)
	local crystalPos = Vector3.new(
		TitanConfig.PIT_CENTER.X + math.cos(angle) * PYLON_RADIUS,
		PYLON_Y,
		TitanConfig.PIT_CENTER.Z + math.sin(angle) * PYLON_RADIUS
	)
	local lookTarget = Vector3.new(TitanConfig.PIT_CENTER.X, PYLON_Y, TitanConfig.PIT_CENTER.Z)
	local baseCf = CFrame.lookAt(crystalPos, lookTarget)

	local model = Instance.new("Model")
	model.Name = "ShieldPylon_" .. tostring(index)
	model.Parent = folder

	-- Industrieller Sockel unter dem Kristallkern
	local pedestal = Instance.new("Part")
	pedestal.Name = "PylonPedestal"
	pedestal.Shape = Enum.PartType.Cylinder
	pedestal.Size = Vector3.new(2.2, 6.2, 6.2)
	pedestal.CFrame = CFrame.new(crystalPos.X, 1.4, crystalPos.Z)
		* CFrame.Angles(0, 0, math.rad(90))
	pedestal.Anchored = true
	pedestal.CanCollide = true
	pedestal.Material = Enum.Material.DiamondPlate
	pedestal.Color = Color3.fromRGB(48, 52, 62)
	pedestal.Parent = model

	-- 3 Stabilisator-Streben rund um den Sockel
	for finIdx = 1, 3 do
		local finAngle = ((finIdx - 1) / 3) * math.pi * 2
		local fin = Instance.new("Part")
		fin.Name = "PylonFin_" .. tostring(finIdx)
		fin.Size = Vector3.new(0.7, 4.4, 1.4)
		fin.CFrame = CFrame.new(crystalPos.X, 3.2, crystalPos.Z)
			* CFrame.Angles(0, finAngle, 0)
			* CFrame.new(0, 0, 2.35)
			* CFrame.Angles(math.rad(-14), 0, 0)
		fin.Anchored = true
		fin.CanCollide = false
		fin.Material = Enum.Material.Metal
		fin.Color = Color3.fromRGB(72, 78, 92)
		fin.Parent = model
	end

	-- Leuchtender Neon-Kristallkern (Ziel für Cutter & Railgun)
	local crystal = Instance.new("Part")
	crystal.Name = "PylonCrystal"
	crystal.Size = Vector3.new(2.8, 5.4, 2.8)
	crystal.CFrame = baseCf * CFrame.Angles(0, math.rad(45), 0)
	crystal.Anchored = true
	crystal.CanCollide = true
	crystal.Material = Enum.Material.Neon
	crystal.Color = accentColor
	crystal:SetAttribute("IsShieldPylon", true)
	crystal:SetAttribute("PylonId", id)
	crystal:SetAttribute("Hp", pylonMaxHp)
	crystal:SetAttribute("MaxHp", pylonMaxHp)
	crystal.Parent = model

	-- Blender-Hero-Asset (Fallback: bestehender Sockel bleibt)
	local heroVisual = AssetRegistry.cloneVisual(
		AssetRegistry.NAMES.BossShieldGeneratorNode,
		CFrame.new(crystalPos.X, 0, crystalPos.Z),
		model,
		{ anchored = true, canCollide = false, color = nil, maxExtent = 9 }
	)
	if heroVisual then
		heroVisual.Name = "PylonHeroVisual"
	end

	local glow = Instance.new("PointLight")
	glow.Name = "PylonGlow"
	glow.Color = accentColor
	glow.Brightness = 3.2
	glow.Range = 24
	glow.Parent = crystal

	-- Lichtsaeule: man sieht die Kristalle auch hinter dem Titan
	local pillar = Instance.new("Part")
	pillar.Name = "PylonPillar"
	pillar.Shape = Enum.PartType.Cylinder
	pillar.Size = Vector3.new(60, 2.8, 2.8)
	pillar.CFrame = CFrame.new(crystalPos + Vector3.new(0, 33, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	pillar.Color = accentColor
	pillar.Material = Enum.Material.Neon
	pillar.Transparency = 0.25
	pillar.Anchored = true
	pillar.CanCollide = false
	pillar.CanQuery = false
	pillar.CanTouch = false
	pillar.CastShadow = false
	pillar.Parent = model

	-- BillboardGui mit Lebensbalken
	local bb = Instance.new("BillboardGui")
	bb.Name = "PylonBillboard"
	bb.Size = UDim2.fromOffset(112, 30)
	bb.StudsOffset = Vector3.new(0, 7, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 260
	bb.LightInfluence = 0
	bb.Parent = crystal

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
	bg.BackgroundTransparency = 0.2
	bg.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
	stroke.Color = accentColor
	stroke.Parent = bg

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -6, 0.55, 0)
	title.Position = UDim2.fromOffset(3, 1)
	title.BackgroundTransparency = 1
	title.Text = "★ HIER SCHNEIDEN"
	title.TextColor3 = Color3.fromRGB(240, 225, 255)
	title.TextScaled = true
	title.Font = Enum.Font.GothamBold
	title.Parent = bg

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -10, 0.28, 0)
	barBg.Position = UDim2.new(0, 5, 0.64, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(42, 44, 54)
	barBg.BorderSizePixel = 0
	barBg.Parent = bg

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = accentColor
	fill.BorderSizePixel = 0
	fill.Parent = barBg

	-- Energie-Beam zum ActiveTitan
	local startAtt = Instance.new("Attachment")
	startAtt.Name = "PylonBeamOrigin"
	startAtt.Position = Vector3.new(0, 2.3, 0)
	startAtt.Parent = crystal

	if titanAttachment and titanAttachment.Parent then
		local beam = Instance.new("Beam")
		beam.Name = "ShieldLinkBeam"
		beam.Attachment0 = startAtt
		beam.Attachment1 = titanAttachment
		beam.Color = ColorSequence.new(accentColor)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Transparency = NumberSequence.new(0.15)
		beam.Width0 = 1.15
		beam.Width1 = 1.65
		beam.FaceCamera = true
		beam.CurveSize0 = 4
		beam.CurveSize1 = 4
		beam.Parent = crystal
	end

	model.PrimaryPart = crystal

	return {
		id = id,
		index = index,
		model = model,
		crystal = crystal,
		hpBarFill = fill,
		hp = pylonMaxHp,
		maxHp = pylonMaxHp,
	}
end

local function _readTitanIntegrity(titan: Model): number
	local attrIntegrity = titan:GetAttribute("IntegrityPercent")
	if typeof(attrIntegrity) == "number" then
		return attrIntegrity
	end

	local remaining = 0
	for _, desc in ipairs(titan:GetDescendants()) do
		if desc:IsA("BasePart") and desc:GetAttribute("IsBreakGroup") == true then
			remaining += 1
		end
	end

	local totalAttr = titan:GetAttribute("TotalBreakGroups")
	local total = if typeof(totalAttr) == "number" and totalAttr > 0 then totalAttr else 14
	return math.round((remaining / total) * 100)
end

local function _isHigherTierTitan(titan: Model): boolean
	local classId = titan:GetAttribute("TitanClassId")
	if typeof(classId) == "string" then
		return string.find(classId, "MK2") ~= nil or string.find(classId, "MK3") ~= nil
	end
	return titan:FindFirstChild("WingStrut") ~= nil or titan:FindFirstChild("AbyssalSpire") ~= nil
end

function TitanShieldService.clearPylons(): ()
	for _, unit in ipairs(_pylons) do
		if unit.model.Parent then
			unit.model:Destroy()
		end
	end
	table.clear(_pylons)

	local folder = Workspace:FindFirstChild("TitanShieldPylons")
	if folder and folder:IsA("Folder") then
		for _, child in ipairs(folder:GetChildren()) do
			child:Destroy()
		end
	end

	if _beamTargetAttachment and _beamTargetAttachment.Parent then
		_beamTargetAttachment:Destroy()
	end
	_beamTargetAttachment = nil

	_setShieldActive(false)
	Workspace:SetAttribute("ActiveShieldPylonCount", 0)
	_resetShieldBreak()
	for i = 1, PYLON_COUNT do
		WorldBuilderService.setShieldGeneratorState(i, false)
	end
end

function TitanShieldService.deployPylons(accentColor: Color3): ()
	TitanShieldService.clearPylons()

	local folder = _getFolder()
	local titanAttachment = _getOrCreateTitanBeamTarget()
	local color = accentColor or _getActivePhaseSpec().accentColor

	for i = 1, PYLON_COUNT do
		local unit = _spawnSinglePylon(folder, i, color, titanAttachment)
		table.insert(_pylons, unit)
		WorldBuilderService.setShieldGeneratorState(i, true)
	end

	_setShieldActive(#_pylons > 0)
	Workspace:SetAttribute("ActiveShieldPylonCount", #_pylons)
end

function TitanShieldService.simulateForTest(): boolean
	local spec = BossPhaseConfig.getPhaseSpec(3)
	assert(spec.shieldNodeHpMult == 1.5, "Phase 3 shieldNodeHpMult ~= 1.5")

	local previous = Workspace:GetAttribute("ActiveShieldPylonCount")
	Workspace:SetAttribute("ActiveShieldPylonCount", 3)
	local readBack = Workspace:GetAttribute("ActiveShieldPylonCount")
	Workspace:SetAttribute("ActiveShieldPylonCount", previous)
	assert(readBack == 3, "ActiveShieldPylonCount not settable")
	return true
end

function TitanShieldService.damagePylon(
	player: Player,
	part: BasePart,
	damage: number
): (boolean, boolean, number)
	if part:GetAttribute("IsShieldPylon") ~= true then
		return false, false, 1
	end

	local pylonId = part:GetAttribute("PylonId")
	if typeof(pylonId) ~= "string" then
		return false, false, 1
	end

	for idx, unit in ipairs(_pylons) do
		if unit.id == pylonId or unit.crystal == part then
			local appliedDamage = math.max(0, damage)
			unit.hp = math.max(0, unit.hp - appliedDamage)
			unit.crystal:SetAttribute("Hp", unit.hp)

			local ratio = math.clamp(unit.hp / unit.maxHp, 0, 1)
			unit.hpBarFill.Size = UDim2.fromScale(ratio, 1)

			local destroyed = unit.hp <= 0
			if destroyed then
				unit.crystal:SetAttribute("IsShieldPylon", nil)
				if unit.model.Parent then
					unit.model:Destroy()
				end
				WorldBuilderService.setShieldGeneratorState(unit.index, false)
				table.remove(_pylons, idx)

				local shieldStillActive = #_pylons > 0
				_setShieldActive(shieldStillActive)
				Workspace:SetAttribute("ActiveShieldPylonCount", #_pylons)

				PlayerDataService.addCash(player, PYLON_CASH_REWARD)
				PlayerDataService.addSeasonXp(player, PYLON_XP_REWARD)
				PlayerDataService.sync(player)
				PlayerDataService.sendToast(
					player,
					string.format(
						"Schild-Pylon zerstört! +$%d & +%d Season-XP!",
						PYLON_CASH_REWARD,
						PYLON_XP_REWARD
					),
					Color3.fromRGB(190, 115, 255)
				)

				Remotes.get("ActionFeed"):FireAllClients({
					text = string.format("%s: SCHILD-PYLON ZERSTÖRT!", player.DisplayName),
					color = Color3.fromRGB(195, 115, 255),
				})

				if not shieldStillActive then
					_activateShieldBreak()
					Remotes.get("ActionFeed"):FireAllClients({
						text = "⚡ TITAN-SCHILD GEBROCHEN! 6 Sekunden +20% SCHADEN!",
						color = Color3.fromRGB(95, 255, 165),
						shieldBreakActive = true,
						shieldBreakUntil = _shieldBreakUntil,
					} :: any)
				end
			end

			return true, destroyed, ratio
		end
	end

	return false, false, 1
end

function TitanShieldService.getAnyAlivePylon(): BasePart?
	for _, unit in ipairs(_pylons) do
		if
			unit.hp > 0
			and unit.crystal.Parent
			and unit.crystal:GetAttribute("IsShieldPylon") == true
		then
			return unit.crystal
		end
	end
	return nil
end

function TitanShieldService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_getFolder()
	_setShieldActive(false)
	Workspace:SetAttribute("ActiveShieldPylonCount", 0)
	_resetShieldBreak()

	Players.PlayerRemoving:Connect(function(_player: Player)
		if #Players:GetPlayers() <= 1 then
			_resetShieldBreak()
		end
	end)

	task.spawn(function()
		while true do
			SafeLoop.step("TitanShieldService", function()
				task.wait(MONITOR_INTERVAL)

				local titan = Workspace:FindFirstChild("ActiveTitan")
				if
					not titan
					or not titan:IsA("Model")
					or titan:GetAttribute("CoreHarvested") == true
				then
					if
						_trackedTitan ~= nil
						or #_pylons > 0
						or Workspace:GetAttribute("TitanShieldActive") == true
					then
						TitanShieldService.clearPylons()
						_trackedTitan = nil
					end
					return
				end

				if _trackedTitan ~= titan then
					if #_pylons > 0 or Workspace:GetAttribute("TitanShieldActive") == true then
						TitanShieldService.clearPylons()
					end
					_trackedTitan = titan
				end

				if titan:GetAttribute("ShieldPylonsDeployed") ~= true then
					local integrity = _readTitanIntegrity(titan)
					local shouldDeploy = _isHigherTierTitan(titan) or integrity < 60
					if shouldDeploy then
						titan:SetAttribute("ShieldPylonsDeployed", true)
						local accentAttr = titan:GetAttribute("AccentColor")
						local accentColor = if typeof(accentAttr) == "Color3"
							then accentAttr
							else _getActivePhaseSpec().accentColor
						TitanShieldService.deployPylons(accentColor)
						Remotes.get("ActionFeed"):FireAllClients({
							text = "ORBITALE SCHILD-PYLONE AKTIVIERT! Titan-Schaden halbiert (-50%)!",
							color = accentColor,
						})
					end
				end
			end)
		end
	end)
end

return TitanShieldService
