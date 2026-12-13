--!strict

-- Blechflitzer: eine goldene Aufzieh-Maus, die alle paar Minuten durch die Arena saust,
-- vor Spielern wegrennt und beim Zerlegen Beute verstreut. Alle paar Sekunden muss sie
-- sich neu aufziehen: das ist der Moment, sie zu erwischen.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local AnalyticsService = require(script.Parent:WaitForChild("AnalyticsService"))
local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local ScrapSprinterService = {}

local GOLD = Color3.fromRGB(255, 200, 40)
local GOLD_DARK = Color3.fromRGB(196, 136, 24)
local PINK = Color3.fromRGB(255, 120, 150)
local DARK = Color3.fromRGB(32, 36, 58)

local FIRST_AFTER = 75
local EVERY = 180
local LIFETIME = 45
local RADIUS = 33
local SPEED = 14
local IDLE_SPEED = 5
local FLEE_RANGE = 34
local RUN_SECONDS = 4.5
local WIND_SECONDS = 1.6
local HEALTH = 150
local REWARD = 100
local LOOT_COUNT = 8

type Sprinter = {
	model: Model,
	root: Part,
	body: Part,
	key: Weld,
	fill: Frame,
	title: TextLabel,
	angle: number,
	direction: number,
	height: number,
	hp: number,
	bornAt: number,
	phaseUntil: number,
	winding: boolean,
	keyTurn: number,
	helpers: { [number]: boolean },
}

local _sprinter: Sprinter? = nil
local _nextAt = 0
local _accumulator = 0
local _initialized = false

local function _announce(text: string, color: Color3): ()
	local payload: Remotes.ActionFeedPayload = { text = text, color = color }
	Remotes.get("ActionFeed"):FireAllClients(payload)
end

local function _folder(): Folder
	local found = Workspace:FindFirstChild("ScrapSprinter")
	if found and found:IsA("Folder") then
		return found
	end
	local made = Instance.new("Folder")
	made.Name = "ScrapSprinter"
	made.Parent = Workspace
	return made
end

local function _part(
	model: Model,
	root: BasePart,
	size: Vector3,
	color: Color3,
	offset: CFrame,
	shape: Enum.PartType?
): (Part, Weld)
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Anchored = false
	p.CFrame = root.CFrame * offset
	local weld = Instance.new("Weld")
	weld.Part0 = root
	weld.Part1 = p
	weld.C0 = offset
	weld.Parent = p
	p.Parent = model
	return p, weld
end

local function _buildBar(body: BasePart): (Frame, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Name = "SprinterBar"
	gui.Size = UDim2.fromOffset(150, 40)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 6, 0)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.MaxDistance = 260
	gui.Parent = body

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 24)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 18
	title.TextColor3 = GOLD
	title.TextStrokeTransparency = 0
	title.Text = "★ BLECHFLITZER"
	title.Parent = gui

	local back = Instance.new("Frame")
	back.Position = UDim2.new(0.1, 0, 0, 27)
	back.Size = UDim2.new(0.8, 0, 0, 9)
	back.BackgroundColor3 = DARK
	back.BorderSizePixel = 0
	back.Parent = gui
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = GOLD
	fill.BorderSizePixel = 0
	fill.Parent = back
	return fill, title
end

local function _groundHeight(position: Vector3): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { _folder() }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit =
		Workspace:Raycast(Vector3.new(position.X, 14, position.Z), Vector3.new(0, -30, 0), params)
	return if hit then math.clamp(hit.Position.Y, 0, 6) else 1
end

local function _frame(sprinter: Sprinter): CFrame
	local position = Vector3.new(
		math.cos(sprinter.angle) * RADIUS,
		sprinter.height + 3.2,
		math.sin(sprinter.angle) * RADIUS
	)
	local ahead = Vector3.new(-math.sin(sprinter.angle), 0, math.cos(sprinter.angle))
		* sprinter.direction
	return CFrame.lookAt(position, position + ahead)
end

local function _spawn(now: number): ()
	local model = Instance.new("Model")
	model.Name = "Blechflitzer"

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Anchored = true
	local angle = math.random() * math.pi * 2
	local start = Vector3.new(math.cos(angle) * RADIUS, 0, math.sin(angle) * RADIUS)
	local height = _groundHeight(start)
	root.CFrame = CFrame.new(start.X, height + 3.2, start.Z)
	root.Parent = model
	model.PrimaryPart = root

	local ball = Enum.PartType.Ball
	local roll = Enum.PartType.Cylinder
	local function egg(name: string, size: Vector3, color: Color3, offset: CFrame): Part
		local p = _part(model, root, size, color, offset)
		p.Name = name
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	local body = egg("SprinterBody", Vector3.new(3.2, 2.8, 4.6), GOLD, CFrame.new(0, 0, 0.3))
	body.CanQuery = true
	body:SetAttribute("IsSprinter", true)
	body:SetAttribute("LimbId", "Sprinter")
	body:SetAttribute("DisplayName", "Blechflitzer")

	-- spitze Schnauze, rosa Nase, Schnurrhaare
	egg("Head", Vector3.new(2.2, 2, 2.6), GOLD, CFrame.new(0, 0.2, -2.3))
	egg("Snout", Vector3.new(1.2, 1, 2), GOLD_DARK, CFrame.new(0, -0.1, -3.5))
	_part(model, root, Vector3.new(0.6, 0.6, 0.6), PINK, CFrame.new(0, 0, -4.5), ball)
	for _, side in { -1, 1 } do
		for _, tilt in { -0.25, 0.2 } do
			local whisker = CFrame.new(side * 1.1, tilt, -3.8) * CFrame.Angles(0, 0, side * tilt)
			_part(model, root, Vector3.new(1.6, 0.08, 0.08), DARK, whisker)
		end
		-- grosse runde Ohren, hoch genug, um sie auch von hinten zu sehen
		local ear = CFrame.new(side * 1.35, 2.2, -1.8) * CFrame.Angles(0, math.rad(90), 0)
		_part(model, root, Vector3.new(0.35, 2.2, 2.2), GOLD_DARK, ear, roll)
		_part(model, root, Vector3.new(0.5, 1.4, 1.4), PINK, ear, roll)
		_part(
			model,
			root,
			Vector3.new(0.5, 0.5, 0.5),
			DARK,
			CFrame.new(side * 0.65, 0.9, -3.1),
			ball
		)
		for _, z in { -1.2, 1.5 } do
			_part(
				model,
				root,
				Vector3.new(0.7, 1.3, 1.3),
				DARK,
				CFrame.new(side * 1.6, -1.3, z),
				roll
			)
		end
	end
	-- langer rosa Ringelschwanz
	for i = 1, 8 do
		local tail = CFrame.new(math.sin(i * 0.9) * 0.6, -0.5 + i * 0.3, 2.3 + i * 0.55)
		_part(model, root, Vector3.new(0.5, 0.5, 0.5), PINK, tail, ball)
	end
	-- Aufziehschluessel auf dem Ruecken
	local _, key =
		_part(model, root, Vector3.new(0.35, 1.4, 0.35), GOLD_DARK, CFrame.new(0, 2, 0.6))
	local handle = Instance.new("Part")
	handle.Size = Vector3.new(2, 0.9, 0.3)
	handle.Color = GOLD
	handle.CanCollide = false
	handle.CanQuery = false
	handle.CanTouch = false
	handle.Massless = true
	handle.CFrame = (key.Part1 :: BasePart).CFrame * CFrame.new(0, 1, 0)
	local hold = Instance.new("WeldConstraint")
	hold.Part0 = key.Part1
	hold.Part1 = handle
	hold.Parent = handle
	handle.Parent = model

	local fill, title = _buildBar(body)
	model:ScaleTo(1.5)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = _folder()

	_sprinter = {
		model = model,
		root = root,
		body = body,
		key = key,
		fill = fill,
		title = title,
		angle = angle,
		direction = 1,
		height = height,
		hp = HEALTH,
		bornAt = now,
		phaseUntil = now + RUN_SECONDS,
		winding = false,
		keyTurn = 0,
		helpers = {},
	}
	_announce("★ Ein Blechflitzer! Fang ihn in der Arena!", GOLD)
end

local function _loot(position: Vector3, value: number): ()
	CarryService.spawnDropAtPosition({
		id = HttpService:GenerateGUID(false),
		name = "Goldzahnrad",
		value = value,
		weight = 1,
		isCore = false,
		passiveCashPerSec = 0,
		mutationId = "Normal",
		mutationColor = nil,
	}, position)
end

local function _end(now: number): ()
	local sprinter = _sprinter
	if sprinter then
		sprinter.model:Destroy()
		_sprinter = nil
	end
	_nextAt = now + EVERY
end

function ScrapSprinterService.damage(
	player: Player,
	part: BasePart,
	damage: number
): (boolean, boolean, number)
	local sprinter = _sprinter
	if not sprinter or part ~= sprinter.body then
		return false, false, 1
	end
	sprinter.helpers[player.UserId] = true
	sprinter.hp -= damage
	local ratio = math.clamp(sprinter.hp / HEALTH, 0, 1)
	sprinter.fill.Size = UDim2.fromScale(ratio, 1)
	if sprinter.hp > 0 then
		return true, false, ratio
	end

	local center = sprinter.body.Position
	for i = 1, LOOT_COUNT do
		local angle = (i / LOOT_COUNT) * math.pi * 2
		_loot(center + Vector3.new(math.cos(angle) * 4, 2, math.sin(angle) * 4), 25)
	end
	for userId in sprinter.helpers do
		local helper = Players:GetPlayerByUserId(userId)
		if helper then
			PlayerDataService.addCash(helper, REWARD)
			AnalyticsService.logEconomySource(helper, REWARD, "Sprinter", "Caught")
			PlayerDataService.sync(helper)
		end
	end
	_announce(string.format("★ Blechflitzer erwischt! +$%d", REWARD), GOLD)
	_end(os.clock())
	return true, true, 0
end

local function _step(dt: number, now: number): ()
	local sprinter = _sprinter
	if not sprinter then
		if now >= _nextAt and #Players:GetPlayers() > 0 then
			_spawn(now)
		end
		return
	end
	if now - sprinter.bornAt > LIFETIME then
		_announce("Der Blechflitzer ist entwischt.", GOLD_DARK)
		_end(now)
		return
	end

	if now >= sprinter.phaseUntil then
		sprinter.winding = not sprinter.winding
		sprinter.phaseUntil = now + (if sprinter.winding then WIND_SECONDS else RUN_SECONDS)
		sprinter.title.Text = if sprinter.winding then "⚡ JETZT!" else "★ BLECHFLITZER"
	end

	if not sprinter.winding then
		local nearest: Vector3? = nil
		local best = FLEE_RANGE
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local d = (root.Position - sprinter.root.Position).Magnitude
				if d < best then
					nearest, best = root.Position, d
				end
			end
		end
		local speed = IDLE_SPEED
		if nearest then
			-- vom Spieler weg, immer auf der Kreisbahn
			local theirs = math.atan2(nearest.Z, nearest.X)
			local ahead = (sprinter.angle - theirs + math.pi) % (math.pi * 2) - math.pi
			sprinter.direction = if ahead >= 0 then 1 else -1
			speed = SPEED
		end
		sprinter.angle += sprinter.direction * speed / RADIUS * dt
		sprinter.keyTurn += dt * 9
		sprinter.key.C0 = CFrame.new(0, 2, 0.6) * CFrame.Angles(0, sprinter.keyTurn, 0)
	end
	sprinter.root.CFrame = _frame(sprinter)
end

function ScrapSprinterService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_nextAt = os.clock() + FIRST_AFTER
	RunService.Heartbeat:Connect(function(dt: number)
		_accumulator += dt
		if _accumulator < 1 / 30 then
			return
		end
		local elapsed = _accumulator
		_accumulator = 0
		_step(elapsed, os.clock())
	end)
end

return ScrapSprinterService
