--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local EconomyConfig = require(Shared:WaitForChild("config"):WaitForChild("EconomyConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local ContextOfferService = require(script.Parent:WaitForChild("ContextOfferService"))
local DuoChallengeService = require(script.Parent:WaitForChild("DuoChallengeService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local ExtractionRiskService = {}

type PodSpec = {
	zoneId: string,
	displayName: string,
	pos: Vector3,
	accentColor: Color3,
}

type TankParts = {
	body: Part,
	core: Part,
	light: PointLight,
}

local POD_INTERACT_DISTANCE = 16
local KO_LOSS_RATIO = EconomyConfig.KO_LOSS_RATIO
local OVERLOAD_GREED_BONUS = EconomyConfig.OVERLOAD_GREED_BONUS

local POD_SPECS: { PodSpec } = {
	{
		zoneId = "RustCanyon",
		displayName = "RUST CANYON",
		pos = Vector3.new(-218, 18.0, 18),
		accentColor = Color3.fromRGB(255, 165, 65),
	},
	{
		zoneId = "MoltenFoundry",
		displayName = "MOLTEN FOUNDRY",
		pos = Vector3.new(222, 18.0, 18),
		accentColor = Color3.fromRGB(255, 95, 45),
	},
	{
		zoneId = "ReactorCore",
		displayName = "REACTOR CORE",
		pos = Vector3.new(-168, 18.4, 224),
		accentColor = Color3.fromRGB(0, 225, 255),
	},
	{
		zoneId = "AbyssalGraveyard",
		displayName = "ABYSSAL GRAVEYARD",
		pos = Vector3.new(192, 18.0, 246),
		accentColor = Color3.fromRGB(220, 75, 255),
	},
}

local _serviceTrove = Trove.new()
local _podLimiter = SecurityAudit.createLimiter("ZoneExtractionPod", 2, 1.0)

local _volatileCash: { [Player]: number } = {}
local _playerZoneId: { [Player]: string } = {}
local _playerTroves: { [Player]: Trove.Trove } = {}
local _charTroves: { [Player]: Trove.Trove } = {}
local _tankTroves: { [Player]: Trove.Trove } = {}
local _tankParts: { [Player]: TankParts } = {}
local _onExtractedCallback: ((player: Player, payout: number) -> ())? = nil
local _initialized = false

local function _isOverloadActive(): boolean
	if Workspace:GetAttribute("OverloadActive") == true then
		return true
	end
	if Workspace:GetAttribute("MagneticSurgeState") == "Surge" then
		return true
	end
	return false
end

local function _computeMultiplier(zoneId: string?): number
	local resolvedZone = if zoneId and zoneId ~= "" then zoneId else "SalvageCitadel"
	return EconomyConfig.getZoneExtractionMultiplier(resolvedZone, _isOverloadActive())
end

local function _getPlayerMultiplier(player: Player): number
	return _computeMultiplier(_playerZoneId[player])
end

local function _getTankTierVisual(cash: number): (Color3, number)
	if cash < 250 then
		return Color3.fromRGB(0, 225, 255), 1.2 -- Cyan
	elseif cash < 800 then
		return Color3.fromRGB(255, 175, 35), 2.0 -- Amber
	elseif cash < 2000 then
		return Color3.fromRGB(235, 65, 255), 3.0 -- Magenta
	end
	return Color3.fromRGB(255, 240, 175), 4.2 -- White-Gold
end

local function _clearTank(player: Player): ()
	local existingTrove = _tankTroves[player]
	if existingTrove then
		existingTrove:Clean()
		_tankTroves[player] = nil
	end
	_tankParts[player] = nil
end

local function _syncTankVisual(player: Player): ()
	local cash = _volatileCash[player] or 0
	local mult = _getPlayerMultiplier(player)
	player:SetAttribute("VolatileCargoCash", cash)
	player:SetAttribute("VolatileZoneMult", mult)

	if cash <= 0 then
		_clearTank(player)
		return
	end

	local character = player.Character
	if not character or not character.Parent then
		_clearTank(player)
		return
	end

	local tierColor, brightness = _getTankTierVisual(cash)
	local existing = _tankParts[player]
	if existing and existing.core.Parent and existing.core:IsDescendantOf(character) then
		existing.core.Color = tierColor
		existing.light.Color = tierColor
		existing.light.Brightness = brightness
		existing.light.Range = 10 + brightness * 2
		return
	end

	local torsoInst = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not torsoInst or not torsoInst:IsA("BasePart") then
		_clearTank(player)
		return
	end
	local torso = torsoInst :: BasePart

	_clearTank(player)

	local tankTrove = Trove.new()
	_tankTroves[player] = tankTrove

	local tankModel = Instance.new("Model")
	tankModel.Name = "VolatileCargoTank"
	tankModel.Parent = character
	tankTrove:Add(tankModel)

	local body = Instance.new("Part")
	body.Name = "TankFrame"
	body.Size = Vector3.new(1.1, 1.5, 0.75)
	body.Material = Enum.Material.Metal
	body.Color = Color3.fromRGB(34, 40, 50)
	body.CanCollide = false
	body.Massless = true
	body.Anchored = false
	body.CFrame = torso.CFrame * CFrame.new(0, 0.1, 0.75)
	body.Parent = tankModel

	local torsoWeld = Instance.new("WeldConstraint")
	torsoWeld.Part0 = torso
	torsoWeld.Part1 = body
	torsoWeld.Parent = body

	local core = Instance.new("Part")
	core.Name = "VolatileCore"
	core.Shape = Enum.PartType.Cylinder
	core.Size = Vector3.new(1.15, 0.58, 0.58)
	core.Material = Enum.Material.Neon
	core.Color = tierColor
	core.CanCollide = false
	core.Massless = true
	core.Anchored = false
	core.CFrame = body.CFrame * CFrame.Angles(0, 0, math.rad(90))
	core.Parent = tankModel

	local coreWeld = Instance.new("WeldConstraint")
	coreWeld.Part0 = body
	coreWeld.Part1 = core
	coreWeld.Parent = core

	local light = Instance.new("PointLight")
	light.Color = tierColor
	light.Brightness = brightness
	light.Range = 10 + brightness * 2
	light.Parent = core

	_tankParts[player] = {
		body = body,
		core = core,
		light = light,
	}
end

local function _onPlayerDied(player: Player): ()
	local current = _volatileCash[player] or 0
	if current <= 0 then
		return
	end

	local lost = math.max(1, math.round(current * KO_LOSS_RATIO))
	local remaining = math.max(0, current - lost)
	_volatileCash[player] = remaining
	_syncTankVisual(player)
	DuoChallengeService.recordKo(player) -- O74: Assist-Fenster fuer Mates
	-- Overhaul 73: Verlust fuer fairen EmergencySaveLoot-Refund merken (Attribute, 0 Persistenz)
	player:SetAttribute("KoLastLossCash", lost)
	player:SetAttribute("KoLastLossAt", os.time())

	PlayerDataService.sendToast(
		player,
		string.format(
			"◆ K.O.! %d%% VOLATILE CARGO VERLOREN — NUTZE EXTRACTION PODS!",
			math.round(KO_LOSS_RATIO * 100)
		),
		Color3.fromRGB(255, 95, 85)
	)

	-- Overhaul 72: kontextuelles Emergency-Save-Loot-Offer nur bei echtem Verlust (lost > 0), nie bei Join
	-- O73: globale Offer-Fairness (1 Offer/90 s, Join-Grace, Boss-Telegraph) via ContextOfferService
	if ContextOfferService.tryReserve(player) then
		local offer: Remotes.KoLossOfferPayload = {
			lostCash = lost,
			expiresIn = 8,
		}
		Remotes.get("KoLossOffer"):FireClient(player, offer)
	end
end

local function _setupCharacter(player: Player, character: Model): ()
	local prevCharTrove = _charTroves[player]
	if prevCharTrove then
		prevCharTrove:Clean()
	end

	local charTrove = Trove.new()
	_charTroves[player] = charTrove

	_syncTankVisual(player)

	task.spawn(function()
		local hum = character:FindFirstChildOfClass("Humanoid")
		if not hum then
			local waited = character:WaitForChild("Humanoid", 5)
			if waited and waited:IsA("Humanoid") then
				hum = waited
			end
		end
		if not hum or not player.Parent or player.Character ~= character then
			return
		end
		charTrove:Connect(hum.Died, function()
			_onPlayerDied(player)
		end)
		_syncTankVisual(player)
	end)
end

local function _setupPlayer(player: Player): ()
	if _playerTroves[player] then
		return
	end

	_volatileCash[player] = 0
	_playerZoneId[player] = "SalvageCitadel"

	local playerTrove = Trove.new()
	_playerTroves[player] = playerTrove

	playerTrove:Connect(player.CharacterAdded, function(character: Model)
		_setupCharacter(player, character)
	end)

	if player.Character then
		_setupCharacter(player, player.Character)
	else
		_syncTankVisual(player)
	end
end

local function _cleanupPlayer(player: Player): ()
	_clearTank(player)

	local charTrove = _charTroves[player]
	if charTrove then
		charTrove:Clean()
		_charTroves[player] = nil
	end

	local playerTrove = _playerTroves[player]
	if playerTrove then
		playerTrove:Clean()
		_playerTroves[player] = nil
	end

	_volatileCash[player] = nil
	_playerZoneId[player] = nil
	_podLimiter.clear(player)
	if player.Parent then
		player:SetAttribute("KoLastLossCash", nil)
		player:SetAttribute("KoLastLossAt", nil)
	end
end

local function _buildPodFallback(podModel: Model, spec: PodSpec): ()
	local chamber = Instance.new("Part")
	chamber.Name = "PodChamber"
	chamber.Shape = Enum.PartType.Cylinder
	chamber.Size = Vector3.new(6.8, 3.6, 3.6)
	chamber.Anchored = true
	chamber.CanCollide = true
	chamber.Material = Enum.Material.Glass
	chamber.Transparency = 0.45
	chamber.Color = spec.accentColor
	chamber.CFrame = CFrame.new(spec.pos + Vector3.new(0, 3.9, 0))
		* CFrame.Angles(0, 0, math.rad(90))
	chamber.Parent = podModel

	local core = Instance.new("Part")
	core.Name = "PodEnergyCore"
	core.Shape = Enum.PartType.Cylinder
	core.Size = Vector3.new(6.2, 1.4, 1.4)
	core.Anchored = true
	core.CanCollide = false
	core.Material = Enum.Material.Neon
	core.Color = spec.accentColor
	core.CFrame = CFrame.new(spec.pos + Vector3.new(0, 3.9, 0)) * CFrame.Angles(0, 0, math.rad(90))
	core.Parent = podModel

	local cap = Instance.new("Part")
	cap.Name = "PodCap"
	cap.Size = Vector3.new(5.2, 0.9, 5.2)
	cap.Anchored = true
	cap.CanCollide = true
	cap.Material = Enum.Material.Metal
	cap.Color = Color3.fromRGB(36, 42, 52)
	cap.CFrame = CFrame.new(spec.pos + Vector3.new(0, 7.6, 0))
	cap.Parent = podModel

	local light = Instance.new("PointLight")
	light.Color = spec.accentColor
	light.Brightness = 2.4
	light.Range = 22
	light.Parent = core
end

local function _buildExtractionPods(): ()
	local existing = Workspace:FindFirstChild("ZoneExtractionPods")
	if existing then
		existing:Destroy()
	end

	local podsFolder = Instance.new("Folder")
	podsFolder.Name = "ZoneExtractionPods"
	podsFolder.Parent = Workspace
	_serviceTrove:Add(podsFolder)

	for _, spec in ipairs(POD_SPECS) do
		local podModel = Instance.new("Model")
		podModel.Name = "ZoneExtractionPod_" .. spec.zoneId

		-- Embedded -1.5 studs into the terrain so the plinth never floats on slopes
		local plinth = Instance.new("Part")
		plinth.Name = "PodPlinth"
		plinth.Size = Vector3.new(9.0, 2.0, 9.0)
		plinth.Anchored = true
		plinth.CanCollide = true
		plinth.Material = Enum.Material.DiamondPlate
		plinth.Color = Color3.fromRGB(40, 46, 56)
		plinth.CFrame = CFrame.new(spec.pos + Vector3.new(0, -0.5, 0))
		plinth.Parent = podModel
		podModel.PrimaryPart = plinth

		local cloned = AssetRegistry.cloneVisual(
			"ZoneExtractionPodRig",
			CFrame.new(spec.pos + Vector3.new(0, 0.5, 0)),
			podModel,
			{
				anchored = true,
				canCollide = true,
				alignBottom = true,
			}
		)
		if not cloned then
			_buildPodFallback(podModel, spec)
		end

		local signBoard = Instance.new("Part")
		signBoard.Name = "PodDisplayPanel"
		signBoard.Size = Vector3.new(7.6, 2.6, 0.4)
		signBoard.Anchored = true
		signBoard.CanCollide = false
		signBoard.Material = Enum.Material.Metal
		signBoard.Color = Color3.fromRGB(20, 24, 32)
		signBoard.CFrame = CFrame.new(spec.pos + Vector3.new(0, 5.2, 3.9))
		signBoard.Parent = podModel

		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Name = "PodStatusGui"
		surfaceGui.Face = Enum.NormalId.Front
		surfaceGui.LightInfluence = 0
		surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surfaceGui.PixelsPerStud = 40
		surfaceGui.Parent = signBoard

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
		bg.BorderSizePixel = 0
		bg.Parent = surfaceGui

		local titleLabel = Instance.new("TextLabel")
		titleLabel.Size = UDim2.new(1, -16, 0.55, 0)
		titleLabel.Position = UDim2.new(0, 8, 0.05, 0)
		titleLabel.BackgroundTransparency = 1
		titleLabel.Font = Enum.Font.GothamBold
		titleLabel.TextScaled = true
		titleLabel.TextColor3 = spec.accentColor
		titleLabel.Text = "⚡ ZONE EXTRACTION POD // BANK VOLATILE CARGO"
		titleLabel.Parent = bg

		local subLabel = Instance.new("TextLabel")
		subLabel.Size = UDim2.new(1, -16, 0.35, 0)
		subLabel.Position = UDim2.new(0, 8, 0.60, 0)
		subLabel.BackgroundTransparency = 1
		subLabel.Font = Enum.Font.GothamMedium
		subLabel.TextScaled = true
		subLabel.TextColor3 = Color3.fromRGB(220, 230, 245)
		subLabel.Text = string.format(
			"◈ %s (%.1f× RISK-MULT)",
			spec.displayName,
			EconomyConfig.getZoneExtractionMultiplier(spec.zoneId, false)
		)
		subLabel.Parent = bg

		local promptHost = Instance.new("Part")
		promptHost.Name = "PodPromptAnchor"
		promptHost.Size = Vector3.new(2, 2, 2)
		promptHost.Anchored = true
		promptHost.CanCollide = false
		promptHost.Transparency = 1
		promptHost.CFrame = CFrame.new(spec.pos + Vector3.new(0, 2.8, 0))
		promptHost.Parent = podModel

		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "ZoneExtractionPrompt"
		prompt.ObjectText = spec.displayName
		prompt.ActionText = "⚡ BANK VOLATILE CARGO"
		prompt.HoldDuration = 0.4
		prompt.MaxActivationDistance = POD_INTERACT_DISTANCE
		prompt.RequiresLineOfSight = false
		prompt.Parent = promptHost

		_serviceTrove:Connect(prompt.Triggered, function(player: Player)
			if not SecurityAudit.isAlive(player) then
				return
			end
			if not _podLimiter.consume(player) then
				return
			end
			if
				not SecurityAudit.isWithinDistance(
					player,
					spec.pos,
					POD_INTERACT_DISTANCE,
					"ZoneExtractionPod"
				)
			then
				return
			end

			if (_volatileCash[player] or 0) <= 0 then
				PlayerDataService.sendToast(
					player,
					"◆ Kein Volatile Cargo zum Banken!",
					Color3.fromRGB(255, 195, 75)
				)
				return
			end

			_playerZoneId[player] = spec.zoneId
			ExtractionRiskService.bankVolatileCargo(player, spec.pos)
		end)

		podModel.Parent = podsFolder
	end
end

function ExtractionRiskService.setOnExtractedCallback(
	fn: (player: Player, payout: number) -> ()
): ()
	_onExtractedCallback = fn
end

function ExtractionRiskService.addVolatileCargo(
	player: Player,
	baseAmount: number,
	zoneId: string?
): ()
	if not player or not player.Parent then
		return
	end
	if not SecurityAudit.isValidFiniteNumber(baseAmount, 0.01) then
		return
	end
	if not _playerTroves[player] then
		_setupPlayer(player)
	end

	if zoneId and zoneId ~= "" then
		_playerZoneId[player] = zoneId
	elseif not _playerZoneId[player] then
		_playerZoneId[player] = "SalvageCitadel"
	end

	local addAmt = math.max(1, math.round(baseAmount))
	_volatileCash[player] = (_volatileCash[player] or 0) + addAmt
	_syncTankVisual(player)
end

function ExtractionRiskService.bankVolatileCargo(player: Player, originPos: Vector3?): number
	if not player or not player.Parent then
		return 0
	end

	local volatile = _volatileCash[player] or 0
	if volatile <= 0 then
		return 0
	end

	local mult = _getPlayerMultiplier(player)
	local payout = math.max(1, math.round(volatile * mult))

	PlayerDataService.addCash(player, payout)
	PlayerDataService.sync(player)

	_volatileCash[player] = 0
	_syncTankVisual(player)

	local fxPos = originPos
	if not fxPos then
		local alive, hrp = SecurityAudit.isAlive(player)
		if alive and hrp then
			fxPos = hrp.Position
		else
			fxPos = Vector3.new(0, 6, 0)
		end
	end
	local resolvedPos = fxPos :: Vector3

	local jackpotPayload: Remotes.ExtractionJackpotFxPayload = {
		player = player,
		amount = payout,
		multiplier = mult,
		position = resolvedPos,
	}
	Remotes.get("ExtractionJackpotFx"):FireAllClients(jackpotPayload)

	local orbPayload: Remotes.LootOrbBurstPayload = {
		origin = resolvedPos + Vector3.new(0, 2, 0),
		count = math.clamp(math.floor(payout / 150), 6, 20),
		color = Color3.fromRGB(255, 220, 95),
		cashAmount = payout,
		rarityLabel = "EXTRACTION",
	}
	Remotes.get("LootOrbBurst"):FireClient(player, orbPayload)

	PlayerDataService.sendToast(
		player,
		string.format("★ EXTRAHIERT! +$%d (%.2f× RISK-BONUS)!", payout, mult),
		Color3.fromRGB(110, 255, 165)
	)

	if _onExtractedCallback then
		_onExtractedCallback(player, payout)
	end

	return payout
end

function ExtractionRiskService.simulateForTest(player: Player): ()
	local prevCash = _volatileCash[player] or 0
	local prevZone = _playerZoneId[player] or "SalvageCitadel"
	local greed = if _isOverloadActive() then OVERLOAD_GREED_BONUS else 0

	assert(
		math.abs(_computeMultiplier("RustCanyon") - EconomyConfig.applySoftCap(1.0 + greed)) < 0.001,
		"RustCanyon mult mismatch"
	)
	assert(
		math.abs(_computeMultiplier("MoltenFoundry") - EconomyConfig.applySoftCap(1.6 + greed))
			< 0.001,
		"MoltenFoundry mult mismatch"
	)
	assert(
		math.abs(_computeMultiplier("ReactorCore") - EconomyConfig.applySoftCap(2.4 + greed))
			< 0.001,
		"ReactorCore mult mismatch"
	)
	assert(
		math.abs(_computeMultiplier("AbyssalGraveyard") - EconomyConfig.applySoftCap(3.8 + greed))
			< 0.001,
		"AbyssalGraveyard mult mismatch"
	)

	_playerZoneId[player] = "ReactorCore"
	_volatileCash[player] = 1250
	_syncTankVisual(player)

	assert(player:GetAttribute("VolatileCargoCash") == 1250, "VolatileCargoCash attribute mismatch")
	assert(
		math.abs(
			((player:GetAttribute("VolatileZoneMult") :: number?) or 0)
				- EconomyConfig.applySoftCap(2.4 + greed)
		) < 0.001,
		"VolatileZoneMult attribute mismatch"
	)

	local character = player.Character
	if
		character and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
	then
		assert(
			character:FindFirstChild("VolatileCargoTank") ~= nil,
			"VolatileCargoTank missing on character"
		)
	end

	_playerZoneId[player] = prevZone
	_volatileCash[player] = prevCash
	_syncTankVisual(player)
end

function ExtractionRiskService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	_buildExtractionPods()

	for _, player in ipairs(Players:GetPlayers()) do
		_setupPlayer(player)
	end

	_serviceTrove:Connect(Players.PlayerAdded, _setupPlayer)
	_serviceTrove:Connect(Players.PlayerRemoving, _cleanupPlayer)

	local function _refreshAllMultipliers(): ()
		for _, player in ipairs(Players:GetPlayers()) do
			player:SetAttribute("VolatileZoneMult", _getPlayerMultiplier(player))
		end
	end

	_serviceTrove:Connect(
		Workspace:GetAttributeChangedSignal("OverloadActive"),
		_refreshAllMultipliers
	)
	_serviceTrove:Connect(
		Workspace:GetAttributeChangedSignal("MagneticSurgeState"),
		_refreshAllMultipliers
	)
end

return ExtractionRiskService
