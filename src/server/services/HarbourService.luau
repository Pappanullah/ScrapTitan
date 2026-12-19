--!strict

-- Spiel ohne Kampf im Schrotthafen: 3 Verstecke, Kletter-Parcours und zwei Roboter,
-- die sagen, was noch fehlt. Gefunden wird je Server einmal gemerkt (kein Speicher-Schema).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = require(Shared:WaitForChild("config"):WaitForChild("AssetRegistry"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local HarbourService = {}

local SECRET_REWARD = 250
local ALL_SECRETS_BONUS = 1000
local PARCOURS_REWARD = 400
local PARCOURS_COOLDOWN = 300
local SECRET_COUNT = 3
local GOLD = Color3.fromRGB(255, 208, 40)
local CYAN = Color3.fromRGB(80, 220, 255)

local _found: { [number]: { [string]: boolean } } = {}
local _parcoursAt: { [number]: number } = {}
local _talkLimiter = SecurityAudit.createLimiter("HarbourTalk", 2, 0.5)

local function _say(player: Player, text: string, color: Color3): ()
	local payload: Remotes.ActionFeedPayload = { text = text, color = color }
	Remotes.get("ActionFeed"):FireClient(player, payload)
end

local function _playerFromHit(hit: BasePart): Player?
	local model = hit.Parent
	if not model then
		return nil
	end
	local player = Players:GetPlayerFromCharacter(model)
	if not player or not SecurityAudit.isAlive(player) then
		return nil
	end
	return player
end

local function _count(player: Player): number
	local total = 0
	for _ in _found[player.UserId] or {} do
		total += 1
	end
	return total
end

local function _reward(player: Player, amount: number): ()
	PlayerDataService.addCash(player, amount)
	PlayerDataService.sync(player)
end

local function _bindSecret(part: BasePart, id: string): ()
	part.Touched:Connect(function(hit: BasePart)
		local player = _playerFromHit(hit)
		if not player then
			return
		end
		local found = _found[player.UserId]
		if not found then
			found = {}
			_found[player.UserId] = found
		end
		if found[id] then
			return
		end
		found[id] = true
		local total = _count(player)
		_reward(player, SECRET_REWARD)
		_say(
			player,
			string.format("★ Versteck %d/%d: +$%d", total, SECRET_COUNT, SECRET_REWARD),
			GOLD
		)
		if total == SECRET_COUNT then
			_reward(player, ALL_SECRETS_BONUS)
			_say(player, string.format("★ Alle Verstecke! +$%d", ALL_SECRETS_BONUS), GOLD)
		end
	end)
end

local function _bindParcours(part: BasePart): ()
	part.Touched:Connect(function(hit: BasePart)
		local player = _playerFromHit(hit)
		if not player then
			return
		end
		local now = os.clock()
		local last = _parcoursAt[player.UserId]
		if last and now - last < PARCOURS_COOLDOWN then
			return
		end
		_parcoursAt[player.UserId] = now
		_reward(player, PARCOURS_REWARD)
		_say(player, string.format("★ Ganz oben! +$%d", PARCOURS_REWARD), GOLD)
	end)
end

local function _bindRobot(body: BasePart): ()
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HarbourTalkPrompt"
	prompt.ActionText = "REDEN"
	prompt.ObjectText = "Roboter"
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = body
	prompt.Triggered:Connect(function(player: Player)
		if not SecurityAudit.isAlive(player) or not _talkLimiter.consume(player) then
			return
		end
		if not SecurityAudit.isWithinDistance(player, body.Position, 16, "HarbourTalk") then
			return
		end
		local missing = SECRET_COUNT - _count(player)
		if missing > 0 then
			_say(player, string.format("Noch %d Schatzkisten versteckt!", missing), CYAN)
		else
			_say(player, "Kletter auf den Turm!", CYAN)
		end
	end)
end

-- Verkaufsstand im Hafen, sonst laeuft man mit voller Tasche 580 Studs zurueck
local function _buildStall(area: Instance, onSell: (BasePart) -> ()): ()
	local model = Instance.new("Model")
	model.Name = "HafenVerkaufsstand"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local center = Vector3.new(34, 0.75, -489)
	local green = Color3.fromRGB(56, 200, 96)
	local navy = Color3.fromRGB(34, 40, 70)

	local function add(name: string, size: Vector3, offset: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Position = center + offset
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end

	local pad = add("HafenVerkauf", Vector3.new(11, 0.4, 11), Vector3.new(0, 0.2, 0), green)
	pad.Material = Enum.Material.Neon
	pad.Transparency = 0.25
	pad.CanCollide = false
	pad.Touched:Connect(onSell)
	local stallMesh = if AssetRegistry.has("GEB_verkaufsstand")
		then AssetRegistry.cloneVisual("GEB_verkaufsstand", CFrame.new(center), model, {
			anchored = true,
			canCollide = true,
			alignBottom = true,
			skipPbrAutoMap = true,
			maxExtent = 18,
		})
		else nil
	if not stallMesh then
		for _, x in { -6, 6 } do
			add("Post", Vector3.new(0.9, 9, 0.9), Vector3.new(x, 4.5, -6), navy)
			add("Post", Vector3.new(0.9, 9, 0.9), Vector3.new(x, 4.5, 6), navy)
		end
		for i = 0, 6 do
			local color = if i % 2 == 0 then green else Color3.fromRGB(246, 246, 240)
			add("Roof", Vector3.new(2, 0.6, 14), Vector3.new(-6 + i * 2, 9.3, 0), color)
		end
	end

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(10, 3)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 12, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 250
	gui.Parent = pad
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundColor3 = navy
	text.Font = Enum.Font.GothamBlack
	text.TextScaled = true
	text.TextColor3 = green
	text.Text = "$ VERKAUF"
	text.Parent = gui
	if AssetRegistry.has("LAND_hafen") then
		AssetRegistry.cloneVisual("LAND_hafen", CFrame.new(Vector3.new(-28, 0.75, -525)), area, {
			anchored = true,
			canCollide = true,
			alignBottom = true,
			skipPbrAutoMap = true,
			maxExtent = 58,
		})
	end
	model.Parent = area
end

local function _bind(inst: Instance): ()
	if not inst:IsA("BasePart") then
		return
	end
	local secretId = inst:GetAttribute("SecretId")
	if typeof(secretId) == "string" then
		_bindSecret(inst, secretId)
	elseif inst.Name == "ParcoursZiel" then
		_bindParcours(inst)
	elseif inst.Name == "RobotBody" and inst:GetAttribute("NpcId") then
		_bindRobot(inst)
	end
end

function HarbourService.init(onSell: (BasePart) -> ()): ()
	local area = Workspace:FindFirstChild("Schrotthafen")
	if not area then
		return
	end
	for _, inst in area:GetDescendants() do
		_bind(inst)
	end
	_buildStall(area, onSell)
	CollectionService:AddTag(area, "PlayArea")
	Players.PlayerRemoving:Connect(function(player: Player)
		_talkLimiter.clear(player)
		-- Gefundenes bleibt je Server gemerkt, damit Neu-Beitreten kein Geld druckt
	end)
end

return HarbourService
