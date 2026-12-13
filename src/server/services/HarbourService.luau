--!strict

-- Spiel ohne Kampf im Schrotthafen: 3 Verstecke, Kletter-Parcours und zwei Roboter,
-- die sagen, was noch fehlt. Gefunden wird je Server einmal gemerkt (kein Speicher-Schema).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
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

function HarbourService.init(): ()
	local area = Workspace:FindFirstChild("Schrotthafen")
	if not area then
		return
	end
	for _, inst in area:GetDescendants() do
		_bind(inst)
	end
	CollectionService:AddTag(area, "PlayArea")
	Players.PlayerRemoving:Connect(function(player: Player)
		_talkLimiter.clear(player)
		-- Gefundenes bleibt je Server gemerkt, damit Neu-Beitreten kein Geld druckt
	end)
end

return HarbourService
