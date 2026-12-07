--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local TitanConfig = require(Shared:WaitForChild("config"):WaitForChild("TitanConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local ServerOverdriveService = {}

local OVERDRIVE_DURATION = 180
local OVERDRIVE_COST = 2500
local FREE_KILLS_INTERVAL = 5
local OVERDRIVE_MULT = 1.5
local PROMPT_DISTANCE = 16

local BEACON_POS = Vector3.new(0, TitanConfig.HUB_HEIGHT + 1.0, -228)

local _trove = Trove.new()
local _limiter = SecurityAudit.createLimiter("ServerOverdriveBeacon", 2, 0.5)
local _overdriveUntil = 0
local _overdriveToken = 0
local _claimedFreeMilestones = 0
local _statusLabel: TextLabel? = nil
local _subLabel: TextLabel? = nil
local _coreOrb: BasePart? = nil
local _prompt: ProximityPrompt? = nil

local function _updateDisplay(): ()
	local now = os.clock()
	local remaining = math.max(0, _overdriveUntil - now)
	local active = remaining > 0

	if _statusLabel then
		if active then
			local mins = math.floor(remaining / 60)
			local secs = math.floor(remaining % 60)
			_statusLabel.Text = string.format("⚡ OVERDRIVE AKTIV (%d:%02d)", mins, secs)
			_statusLabel.TextColor3 = Color3.fromRGB(255, 220, 85)
		else
			local kills = (Workspace:GetAttribute("ServerTitanKills") :: number?) or 0
			local unlockedMilestones = math.floor(kills / FREE_KILLS_INTERVAL)
			if unlockedMilestones > _claimedFreeMilestones then
				_statusLabel.Text = "⚡ OVERDRIVE BEREIT (GRATIS!)"
				_statusLabel.TextColor3 = Color3.fromRGB(110, 255, 155)
			else
				local intoCycle = kills % FREE_KILLS_INTERVAL
				_statusLabel.Text = string.format(
					"⚡ SERVER OVERDRIVE ($2.500 | %d/%d KILLS)",
					intoCycle,
					FREE_KILLS_INTERVAL
				)
				_statusLabel.TextColor3 = Color3.fromRGB(0, 235, 255)
			end
		end
	end

	if _subLabel then
		if active then
			local activator = (Workspace:GetAttribute("ServerOverdriveActivator") :: string?)
				or "Server"
			_subLabel.Text = string.format("★ %s | +50%% LUCK | +25%% CASH | +2 ORBS", activator)
		else
			_subLabel.Text = "◈ +50%% MUTATION-LUCK | +25%% CASH | +2 LOOT-ORBS"
		end
	end

	if _coreOrb then
		_coreOrb.Color = if active
			then Color3.fromRGB(255, 200, 55)
			else Color3.fromRGB(0, 225, 255)
	end

	if _prompt then
		if active then
			_prompt.ActionText = "⚡ OVERDRIVE AKTIV"
		else
			local kills = (Workspace:GetAttribute("ServerTitanKills") :: number?) or 0
			if math.floor(kills / FREE_KILLS_INTERVAL) > _claimedFreeMilestones then
				_prompt.ActionText = "⚡ SERVER OVERDRIVE (GRATIS!)"
			else
				_prompt.ActionText = "⚡ SERVER OVERDRIVE ($2.500)"
			end
		end
	end
end

local function _activate(player: Player, isTest: boolean): ()
	local now = os.clock()
	_overdriveToken += 1
	local token = _overdriveToken
	_overdriveUntil = now + OVERDRIVE_DURATION

	Workspace:SetAttribute("ServerOverdriveUntil", _overdriveUntil)
	Workspace:SetAttribute("ServerOverdriveActivator", player.Name)
	Workspace:SetAttribute("ServerOverdriveMult", OVERDRIVE_MULT)

	local payload: Remotes.ServerOverdriveFxPayload = {
		active = true,
		activatorName = player.Name,
		remainingSeconds = OVERDRIVE_DURATION,
		beaconPos = BEACON_POS,
	}
	Remotes.get("ServerOverdriveFx"):FireAllClients(payload)

	if not isTest then
		Remotes.get("ActionFeed"):FireAllClients({
			text = string.format(
				"⚡ SERVER OVERDRIVE durch %s! +50%% Mutation-Luck, +25%% Cash & +2 Loot-Orbs (3 Min)!",
				player.DisplayName
			),
			color = Color3.fromRGB(255, 210, 65),
		})
	end

	_updateDisplay()

	task.spawn(function()
		while _overdriveToken == token do
			local remaining = _overdriveUntil - os.clock()
			if remaining <= 0 then
				break
			end
			_updateDisplay()
			task.wait(math.min(1.0, remaining))
		end
		if _overdriveToken == token then
			_overdriveUntil = 0
			Workspace:SetAttribute("ServerOverdriveUntil", 0)
			Workspace:SetAttribute("ServerOverdriveActivator", "")
			Workspace:SetAttribute("ServerOverdriveMult", 1.0)
			local endPayload: Remotes.ServerOverdriveFxPayload = {
				active = false,
				activatorName = "",
				remainingSeconds = 0,
				beaconPos = BEACON_POS,
			}
			Remotes.get("ServerOverdriveFx"):FireAllClients(endPayload)
			_updateDisplay()
		end
	end)
end

local function _buildProceduralFallback(station: Model): BasePart
	local pillar = Instance.new("Part")
	pillar.Name = "BeaconPillar"
	pillar.Size = Vector3.new(3.2, 8.5, 3.2)
	pillar.Anchored = true
	pillar.CanCollide = true
	pillar.Material = Enum.Material.Metal
	pillar.Color = Color3.fromRGB(38, 44, 54)
	pillar.CFrame = CFrame.new(BEACON_POS + Vector3.new(0, 5.25, 0))
	pillar.Parent = station

	local orb = Instance.new("Part")
	orb.Name = "BeaconEnergyCore"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(3.6, 3.6, 3.6)
	orb.Anchored = true
	orb.CanCollide = false
	orb.Material = Enum.Material.Neon
	orb.Color = Color3.fromRGB(0, 225, 255)
	orb.CFrame = CFrame.new(BEACON_POS + Vector3.new(0, 11.2, 0))
	orb.Parent = station

	return orb
end

local function _buildStation(): ()
	local existing = Workspace:FindFirstChild("ServerOverdriveBeaconStation")
	if existing then
		existing:Destroy()
	end

	local station = Instance.new("Model")
	station.Name = "ServerOverdriveBeaconStation"

	local base = Instance.new("Part")
	base.Name = "BeaconBasePlinth"
	base.Size = Vector3.new(8.5, 1.2, 8.5)
	base.Anchored = true
	base.CanCollide = true
	base.Material = Enum.Material.DiamondPlate
	base.Color = Color3.fromRGB(46, 52, 62)
	base.CFrame = CFrame.new(BEACON_POS + Vector3.new(0, 0.6, 0))
	base.Parent = station
	station.PrimaryPart = base

	local cloned = AssetRegistry.cloneVisual(
		"ServerOverdriveBeacon",
		CFrame.new(BEACON_POS + Vector3.new(0, 1.2, 0)),
		station,
		{
			anchored = true,
			canCollide = true,
			alignBottom = true,
		}
	)

	if not cloned then
		_coreOrb = _buildProceduralFallback(station)
	else
		local orb = Instance.new("Part")
		orb.Name = "BeaconEnergyCore"
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(2.2, 2.2, 2.2)
		orb.Anchored = true
		orb.CanCollide = false
		orb.Material = Enum.Material.Neon
		orb.Color = Color3.fromRGB(0, 225, 255)
		orb.CFrame = CFrame.new(BEACON_POS + Vector3.new(0, 10.5, 0))
		orb.Parent = station
		_coreOrb = orb
	end

	local signBoard = Instance.new("Part")
	signBoard.Name = "OverdriveDisplayPanel"
	signBoard.Size = Vector3.new(7.4, 2.8, 0.4)
	signBoard.Anchored = true
	signBoard.CanCollide = false
	signBoard.Material = Enum.Material.Metal
	signBoard.Color = Color3.fromRGB(22, 26, 34)
	signBoard.CFrame = CFrame.new(BEACON_POS + Vector3.new(0, 4.4, 4.1))
	signBoard.Parent = station

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "OverdriveStatusGui"
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.LightInfluence = 0
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 40
	surfaceGui.Parent = signBoard

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	bg.BorderSizePixel = 0
	bg.Parent = surfaceGui

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -16, 0.55, 0)
	title.Position = UDim2.new(0, 8, 0.05, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(0, 235, 255)
	title.Text = "⚡ SERVER OVERDRIVE ($2.500)"
	title.Parent = bg
	_statusLabel = title

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -16, 0.35, 0)
	sub.Position = UDim2.new(0, 8, 0.60, 0)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamMedium
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(215, 225, 240)
	sub.Text = "◈ +50% MUTATION-LUCK | +25% CASH | +2 LOOT-ORBS"
	sub.Parent = bg
	_subLabel = sub

	local promptHost = Instance.new("Part")
	promptHost.Name = "OverdrivePromptAnchor"
	promptHost.Size = Vector3.new(2, 2, 2)
	promptHost.Anchored = true
	promptHost.CanCollide = false
	promptHost.Transparency = 1
	promptHost.CFrame = CFrame.new(BEACON_POS + Vector3.new(0, 3.0, 0))
	promptHost.Parent = station

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ServerOverdrivePrompt"
	prompt.ObjectText = "SALVAGE CITADEL"
	prompt.ActionText = "⚡ SERVER OVERDRIVE ($2.500)"
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Parent = promptHost
	_prompt = prompt

	_trove:Connect(prompt.Triggered, function(player: Player)
		if not SecurityAudit.isAlive(player) then
			return
		end
		if not _limiter.consume(player) then
			return
		end
		if
			not SecurityAudit.isWithinDistance(
				player,
				BEACON_POS,
				PROMPT_DISTANCE,
				"ServerOverdriveBeacon"
			)
		then
			return
		end

		if ServerOverdriveService.isActive() then
			local rem = math.max(1, math.ceil(_overdriveUntil - os.clock()))
			PlayerDataService.sendToast(
				player,
				string.format("⚡ Server Overdrive bereits aktiv (%ds verbleibend)!", rem),
				Color3.fromRGB(255, 210, 70)
			)
			return
		end

		local kills = (Workspace:GetAttribute("ServerTitanKills") :: number?) or 0
		local unlockedMilestones = math.floor(kills / FREE_KILLS_INTERVAL)
		if unlockedMilestones > _claimedFreeMilestones then
			_claimedFreeMilestones = unlockedMilestones
			_activate(player, false)
			PlayerDataService.sendToast(
				player,
				"⚡ Gratis Server Overdrive aktiviert (5 Titan-Kills Meilenstein)!",
				Color3.fromRGB(110, 255, 155)
			)
			return
		end

		if not PlayerDataService.spendCash(player, OVERDRIVE_COST) then
			PlayerDataService.sendToast(
				player,
				string.format(
					"Nicht genug Cash! Benötigt: $%d (oder %d Titan-Kills).",
					OVERDRIVE_COST,
					FREE_KILLS_INTERVAL
				),
				Color3.fromRGB(255, 105, 90)
			)
			return
		end

		PlayerDataService.sync(player)
		_activate(player, false)
	end)

	station.Parent = Workspace
	_trove:Add(station)
	_updateDisplay()
end

function ServerOverdriveService.isActive(): boolean
	return os.clock() < _overdriveUntil
end

function ServerOverdriveService.getBeaconPosition(): Vector3
	return BEACON_POS
end

function ServerOverdriveService.activateForTest(player: Player): ()
	_activate(player, true)
end

function ServerOverdriveService.init(): ()
	Workspace:SetAttribute("ServerOverdriveUntil", 0)
	Workspace:SetAttribute("ServerOverdriveActivator", "")
	Workspace:SetAttribute("ServerOverdriveMult", 1.0)

	_buildStation()

	_trove:Connect(Workspace:GetAttributeChangedSignal("ServerTitanKills"), function()
		_updateDisplay()
	end)

	_trove:Connect(Players.PlayerRemoving, function(player: Player)
		_limiter.clear(player)
	end)
end

return ServerOverdriveService
