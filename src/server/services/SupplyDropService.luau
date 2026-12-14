--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local SupplyDropService = {}

local DROP_INTERVAL_SECONDS = 180
local FIRST_DROP_DELAY_SECONDS = 75
local DESPAWN_SECONDS = 90
local MIN_RADIUS = 35
local MAX_RADIUS = 75
local DROP_Y = 4
local BEACON_HEIGHT = 90

local REWARD_CASH = 500
local REWARD_FREE_SPINS = 1
local REWARD_SEASON_XP = 40

local _rng = Random.new()
local _claimLimiter = SecurityAudit.createLimiter("SupplyDrop", 2, 1)
local _initialized = false
local _activeCrate: BasePart? = nil

local function _pickDropPosition(): Vector3
	local angle = _rng:NextNumber(0, math.pi * 2)
	local radius = _rng:NextNumber(MIN_RADIUS, MAX_RADIUS)
	return Vector3.new(math.cos(angle) * radius, DROP_Y, math.sin(angle) * radius)
end

local function _createSkyBeacon(crate: BasePart, pos: Vector3): ()
	local pillar = Instance.new("Part")
	pillar.Name = "SkyBeaconPillar"
	pillar.Size = Vector3.new(2.2, BEACON_HEIGHT, 2.2)
	pillar.Anchored = true
	pillar.CanCollide = false
	pillar.CastShadow = false
	pillar.Material = Enum.Material.Neon
	pillar.Color = Color3.fromRGB(0, 228, 255)
	pillar.Transparency = 0.68
	pillar.CFrame = CFrame.new(pos + Vector3.new(0, BEACON_HEIGHT * 0.5, 0))
	pillar.Parent = crate

	local bottomAtt = Instance.new("Attachment")
	bottomAtt.Position = Vector3.new(0, 0, 0)
	bottomAtt.Parent = crate

	local topAtt = Instance.new("Attachment")
	topAtt.Position = Vector3.new(0, BEACON_HEIGHT, 0)
	topAtt.Parent = crate

	local beam = Instance.new("Beam")
	beam.Name = "SkyBeaconBeam"
	beam.Attachment0 = bottomAtt
	beam.Attachment1 = topAtt
	beam.Width0 = 3.6
	beam.Width1 = 1.4
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 205, 65)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 228, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 228, 255)),
	})
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 0.88),
	})
	beam.Parent = crate

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(0, 228, 255)
	light.Range = 24
	light.Brightness = 2.6
	light.Parent = crate
end

local function _createBillboard(crate: BasePart): ()
	local bb = Instance.new("BillboardGui")
	bb.Name = "SupplyDropBillboard"
	bb.Size = UDim2.fromOffset(170, 40)
	bb.StudsOffset = Vector3.new(0, 4.4, 0)
	bb.MaxDistance = 160
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Parent = crate

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(16, 19, 25)
	lbl.BackgroundTransparency = 0.2
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 15
	lbl.Text = "SUPPLY DROP [E]"
	lbl.TextColor3 = Color3.fromRGB(255, 205, 65)
	lbl.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = lbl

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(0, 228, 255)
	stroke.Thickness = 1.5
	stroke.Parent = lbl
end

local function _spawnSupplyDrop(): ()
	if _activeCrate and _activeCrate.Parent then
		_activeCrate:Destroy()
		_activeCrate = nil
	end

	local pos = _pickDropPosition()

	local crate = Instance.new("Part")
	crate.Name = "SupplyDropCrate"
	crate.Size = Vector3.new(4.2, 4.2, 4.2)
	crate.Anchored = true
	crate.CanCollide = true
	crate.Material = Enum.Material.Metal
	crate.Color = Color3.fromRGB(255, 195, 55)
	crate.CFrame = CFrame.new(pos) * CFrame.Angles(0, _rng:NextNumber(0, math.pi * 2), 0)
	crate.Parent = Workspace
	_activeCrate = crate

	_createSkyBeacon(crate, pos)
	_createBillboard(crate)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SupplyDropPrompt"
	prompt.ActionText = "Öffnen"
	prompt.ObjectText = "Versorgungskiste"
	prompt.HoldDuration = 1.2
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = crate

	local claimed = false

	prompt.Triggered:Connect(function(player: Player)
		if claimed or not crate.Parent then
			return
		end
		if not player:IsDescendantOf(Players) then
			return
		end
		if
			not _claimLimiter.consume(player)
			or not SecurityAudit.isWithinDistance(player, crate.Position, 16, "SupplyDrop")
		then
			return
		end

		local session = PlayerDataService.get(player)
		if not session then
			return
		end

		claimed = true
		if _activeCrate == crate then
			_activeCrate = nil
		end

		PlayerDataService.addCash(player, REWARD_CASH)
		AnalyticsService.logEconomySource(player, REWARD_CASH, "SupplyDrop", "Crate")
		session.profile.freeSpins = (session.profile.freeSpins or 0) + REWARD_FREE_SPINS
		PlayerDataService.addSeasonXp(player, REWARD_SEASON_XP)

		DataService.savePlayer(player)
		PlayerDataService.sync(player)
		PlayerDataService.sendToast(
			player,
			string.format(
				"SUPPLY DROP: +$%d, +%d Gratis-Spin & +%d Saison-XP!",
				REWARD_CASH,
				REWARD_FREE_SPINS,
				REWARD_SEASON_XP
			),
			Color3.fromRGB(255, 205, 65)
		)

		crate:Destroy()
	end)

	local feedPayload: Remotes.ActionFeedPayload = {
		text = "SUPPLY DROP ABGEWORFEN! Schnell zur Leuchtsäule!",
		color = Color3.fromRGB(255, 205, 65),
	}
	Remotes.get("ActionFeed"):FireAllClients(feedPayload)

	task.delay(DESPAWN_SECONDS, function()
		if not claimed and crate.Parent then
			if _activeCrate == crate then
				_activeCrate = nil
			end
			crate:Destroy()
		end
	end)
end

function SupplyDropService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	Players.PlayerRemoving:Connect(function(player: Player)
		_claimLimiter.clear(player)
	end)

	-- O76: keine Abwuerfe mehr, sie lenken von der Kernschleife ab
	if FeatureFlags.NEW_ISLAND then
		return
	end

	task.spawn(function()
		task.wait(FIRST_DROP_DELAY_SECONDS)
		while true do
			SafeLoop.step("SupplyDropService", function()
				_spawnSupplyDrop()
				task.wait(DROP_INTERVAL_SECONDS)
			end)
		end
	end)
end

return SupplyDropService
