--!strict
-- Giesserei: Seilbahn (ab zwei besiegten Titanen), Glutbrocken, Schmelzofen und Ausbrueche.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local areas = script.Parent.Parent:WaitForChild("world"):WaitForChild("areas")
local Giesserei = require(areas:WaitForChild("Giesserei"))
local Kit = require(script.Parent.Parent:WaitForChild("world"):WaitForChild("StationKit"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SafeLoop = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("utils")
		:WaitForChild("SafeLoop")
)

local FoundryService = {}

local NEED_TITANS = 2
local ORE_COUNT = 16
local ORE_VALUE = 20
local ORE_WEIGHT = 4
local ORE_RESPAWN = 25
local LAVA = Color3.fromRGB(255, 128, 28)
local GLOW = Color3.fromRGB(255, 214, 90)
-- Schmelzen lohnt sich: doppelt so viel wie der Trichter
local SMELT_FACTOR = 2
local ERUPT_EVERY = 45
local CORE_COUNT = 3
local CORE_VALUE = 60
local CORE_WEIGHT = 6
local CORE_LIFETIME = 35

local _lastTouch: { [Player]: number } = {}
local _initialized = false

local function _ride(player: Player, to: Vector3, lookAt: Vector3): ()
	local character = player.Character
	if not character then
		return
	end
	character:PivotTo(CFrame.lookAt(to, Vector3.new(lookAt.X, to.Y, lookAt.Z)))
end

local function _pad(parent: Instance, at: Vector3, text: string, onTouch: (Player) -> ()): ()
	local pad = Kit.part(
		parent,
		"LiftTouch",
		Vector3.new(9, 5, 9),
		CFrame.new(at + Vector3.new(0, 2.8, 0)),
		Kit.ORANGE
	)
	pad.Transparency = 1
	pad.CanCollide = false
	pad.CanQuery = false
	Kit.sign(pad, text, Kit.ORANGE, 11, 55, nil)
	pad.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local now = os.clock()
		if now - (_lastTouch[player] or 0) < 2 then
			return
		end
		_lastTouch[player] = now
		onTouch(player)
	end)
end

local ROCK = Color3.fromRGB(112, 84, 96)

-- Gesteinsstueck oder Kristall, haengt am Brocken und wandert mit
local function _shard(root: Part, size: Vector3, offset: CFrame, color: Color3, glows: boolean): ()
	local shard = Instance.new("Part")
	shard.Name = "Shard"
	shard.Size = size
	shard.Color = color
	shard.Material = if glows then Enum.Material.Neon else Enum.Material.Slate
	shard.CFrame = root.CFrame * offset
	shard.Anchored = false
	shard.Massless = true
	shard.CanCollide = false
	shard.CanQuery = false
	shard.CanTouch = false
	shard.CastShadow = false
	shard:SetAttribute("KeepColor", true)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = shard
	weld.Parent = shard
	shard.Parent = root
end

local function _spawnOre(position: Vector3): ()
	local part = Instance.new("Part")
	part.Size = Vector3.new(2.1, 1.5, 1.9)
	part.Color = ROCK
	part.Material = Enum.Material.Slate
	part:SetAttribute("KeepColor", true)
	part.CFrame = CFrame.new(position + Vector3.new(0, 1.2, 0))
		* CFrame.Angles(0, math.random() * 6, 0)
	_shard(part, Vector3.new(1.7, 1.3, 1.6), CFrame.Angles(0.7, 0.8, 0.4), ROCK, false)
	_shard(
		part,
		Vector3.new(1.4, 1.1, 1.5),
		CFrame.new(0.7, -0.2, 0.3) * CFrame.Angles(0.3, 0.5, 0.9),
		ROCK,
		false
	)
	_shard(
		part,
		Vector3.new(0.55, 1.9, 0.55),
		CFrame.new(-0.3, 0.9, 0.1) * CFrame.Angles(0.2, 0.8, 0.35),
		LAVA,
		true
	)
	_shard(
		part,
		Vector3.new(0.45, 1.4, 0.45),
		CFrame.new(0.55, 0.7, -0.35) * CFrame.Angles(-0.5, 0.2, -0.5),
		GLOW,
		true
	)
	_shard(
		part,
		Vector3.new(0.35, 1.1, 0.35),
		CFrame.new(0.15, 0.7, 0.65) * CFrame.Angles(0.7, 0, -0.2),
		LAVA,
		true
	)
	local light = Instance.new("PointLight")
	light.Color = LAVA
	light.Range = 7
	light.Brightness = 1.2
	light.Parent = part
	CarryService.registerDrop(part, {
		id = HttpService:GenerateGUID(false),
		name = "Glutbrocken",
		value = ORE_VALUE,
		weight = ORE_WEIGHT,
		isCore = false,
		passiveCashPerSec = 0,
		mutationId = "Normal",
		mutationColor = LAVA,
	}, 0.6)
	-- aufgehoben oder verfallen: nach kurzer Zeit liegt wieder einer da
	part.Destroying:Once(function()
		task.delay(ORE_RESPAWN, _spawnOre, position)
	end)
end

local function _glow(name: string, size: number, at: Vector3, color: Color3): Part
	local ball = Instance.new("Part")
	ball.Name = name
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.one * size
	ball.Position = at
	ball.Color = color
	ball.Material = Enum.Material.Neon
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CastShadow = false
	ball:SetAttribute("KeepColor", true)
	ball.Parent = Workspace
	return ball
end

-- Stichflamme: Kugel waechst und verblasst
local function _flare(at: Vector3, size: number): ()
	local ball = _glow("Flare", 3, at, GLOW)
	local tween = TweenService:Create(
		ball,
		TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.one * size, Transparency = 1, Color = LAVA }
	)
	tween.Completed:Once(function()
		ball:Destroy()
	end)
	tween:Play()
end

local function _isOre(name: string): boolean
	return name == "Glutbrocken" or name == "Glutkern"
end

local function _smelt(player: Player): ()
	local session = PlayerDataService.get(player)
	if not session then
		return
	end
	local sum = 0
	for index = #session.carriedItems, 1, -1 do
		local item = session.carriedItems[index]
		if _isOre(item.name) then
			sum += item.value
			table.remove(session.carriedItems, index)
		end
	end
	if sum <= 0 then
		local now = os.clock()
		if now - ((player:GetAttribute("SmeltHintAt") :: number?) or -10) >= 10 then
			player:SetAttribute("SmeltHintAt", now)
			PlayerDataService.sendToast(player, "Erst Glutbrocken sammeln!", GLOW)
		end
		return
	end
	local pay = math.floor(sum * SMELT_FACTOR * PlayerDataService.getCashMultiplier(player))
	PlayerDataService.addCash(player, pay)
	CarryService.updateCarryVisuals(player)
	CarryService.recalculateWalkSpeed(player)
	PlayerDataService.sync(player)
	Remotes.get("ActionFeed"):FireClient(player, {
		text = string.format("★ Geschmolzen! +$%d", pay),
		color = GLOW,
	})
	_flare(Giesserei.SMELT_PAD + Vector3.new(0, 4, 0), 18)
end

local function _visitors(): { Player }
	local found: { Player } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			root
			and root:IsA("BasePart")
			and (root.Position - Giesserei.CENTER).Magnitude < Giesserei.RADIUS
		then
			table.insert(found, player)
		end
	end
	return found
end

local function _dropCore(at: Vector3): ()
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * 3
	part.Color = GLOW
	part.Material = Enum.Material.Neon
	part.Position = at
	part:SetAttribute("KeepColor", true)
	CarryService.registerDrop(part, {
		id = HttpService:GenerateGUID(false),
		name = "Glutkern",
		value = CORE_VALUE,
		weight = CORE_WEIGHT,
		isCore = false,
		passiveCashPerSec = 0,
		mutationId = "Normal",
		mutationColor = GLOW,
	}, 0.6)
	task.delay(CORE_LIFETIME, function()
		if part.Parent then
			part:Destroy()
		end
	end)
end

-- Ein Kern fliegt im Bogen aus dem Ofen und bleibt als Beute liegen
local function _launchCore(to: Vector3): ()
	local from = Giesserei.FURNACE_TOP
	local ball = _glow("FlyingCore", 3.4, from, GLOW)
	local apex = from:Lerp(to, 0.45) + Vector3.new(0, 26, 0)
	local up = TweenService:Create(
		ball,
		TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = apex }
	)
	up.Completed:Once(function()
		local down = TweenService:Create(
			ball,
			TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = to }
		)
		down.Completed:Once(function()
			ball:Destroy()
			_flare(to, 9)
			_dropCore(to)
		end)
		down:Play()
	end)
	up:Play()
end

local function _erupt(rng: Random): ()
	local visitors = _visitors()
	if #visitors == 0 then
		return
	end
	for _, player in visitors do
		Remotes.get("ActionFeed"):FireClient(player, {
			text = "★ OFEN-AUSBRUCH!",
			color = LAVA,
		})
	end
	_flare(Giesserei.FURNACE_TOP, 30)
	task.wait(0.8)
	for _ = 1, CORE_COUNT do
		-- Landeplatz vor dem Ofen, auf der Seite zur Seilbahn
		local angle = rng:NextNumber(0, math.pi * 2)
		local reach = rng:NextNumber(4, 24)
		local to = Giesserei.CENTER
			+ Vector3.new(math.cos(angle) * reach, 2, math.sin(angle) * reach)
		_flare(Giesserei.FURNACE_TOP, 16)
		_launchCore(to)
		task.wait(0.5)
	end
end

function FoundryService.init(): ()
	if _initialized or not FeatureFlags.NEW_ISLAND then
		return
	end
	_initialized = true

	local model = Giesserei.build(Workspace)

	_pad(model, Giesserei.HOME_PAD, "GIESSEREI", function(player: Player)
		local session = PlayerDataService.get(player)
		if not session then
			return
		end
		local done = session.profile.titanCount or 0
		if done < NEED_TITANS then
			PlayerDataService.sendToast(
				player,
				string.format("Erst %d Titanen besiegen (%d/%d)", NEED_TITANS, done, NEED_TITANS),
				Color3.fromRGB(255, 195, 85)
			)
			return
		end
		_ride(player, Giesserei.AREA_ARRIVAL, Giesserei.CENTER)
	end)
	_pad(model, Giesserei.AREA_PAD, "ZUM TITAN", function(player: Player)
		_ride(player, Giesserei.HOME_ARRIVAL, Vector3.zero)
	end)

	_pad(model, Giesserei.SMELT_PAD, "SCHMELZEN x2", _smelt)

	task.spawn(function()
		local eruptions = Random.new()
		while true do
			SafeLoop.step("FoundryService", function()
				task.wait(ERUPT_EVERY)
				_erupt(eruptions)
			end)
		end
	end)

	local rng = Random.new(21)
	for i = 1, ORE_COUNT do
		local angle = (i / ORE_COUNT) * math.pi * 2
		local reach = rng:NextNumber(14, 34)
		_spawnOre(
			Giesserei.CENTER + Vector3.new(math.cos(angle) * reach, 0, math.sin(angle) * reach)
		)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_lastTouch[player] = nil
	end)
end

return FoundryService
