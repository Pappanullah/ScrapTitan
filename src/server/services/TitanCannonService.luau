--!strict

-- Overhaul 72 Pillar 2: Dropped Titan-Cannon (15s Super-Weapon).
-- Requiret keine Gameplay-Services (Zyklus-Gesetz); SalvageService/TitanSpawnerService rufen dieses Modul einseitig.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Overhaul72Config = require(Shared:WaitForChild("config"):WaitForChild("Overhaul72Config"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local TitanCannonService = {}

local GOLD = Color3.fromRGB(255, 205, 70)

type DropRecord = {
	part: Part,
	claimed: boolean,
}

type ActiveBuff = {
	untilClock: number,
	token: number,
	trove: Trove.Trove,
}

local _drops: { [string]: DropRecord } = {}
local _active: { [Player]: ActiveBuff } = {}
local _tokenCounter = 0
local _pickupLimiter = SecurityAudit.createLimiter("TitanCannonPickup", 3, 1)
local _dropsFolder: Folder? = nil

local function _getDropsFolder(): Folder
	if _dropsFolder and _dropsFolder.Parent then
		return _dropsFolder
	end
	local folder = Instance.new("Folder")
	folder.Name = "TitanCannonDrops"
	folder.Parent = Workspace
	_dropsFolder = folder
	return folder
end

local function _syncState(player: Player, active: boolean, durationSec: number): ()
	if not player.Parent then
		return
	end
	local payload: Remotes.TitanCannonStatePayload = {
		active = active,
		untilTime = Workspace:GetServerTimeNow() + durationSec,
		durationSec = durationSec,
	}
	Remotes.get("TitanCannonState"):FireClient(player, payload)
end

local function _endBuff(player: Player, token: number?): ()
	local buff = _active[player]
	if not buff then
		return
	end
	if token ~= nil and buff.token ~= token then
		return
	end
	_active[player] = nil
	buff.trove:Clean()
	if player.Parent then
		player:SetAttribute("TitanCannonUntil", nil)
		_syncState(player, false, 0)
	end
end

local function _makeCannonPart(
	name: string,
	size: Vector3,
	torso: BasePart,
	offset: CFrame,
	parent: Instance
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = GOLD
	p.Material = Enum.Material.Neon
	p.Massless = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Anchored = false
	p.CFrame = torso.CFrame * offset
	p.Parent = parent
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = torso
	weld.Part1 = p
	weld.Parent = p
	return p
end

local function _attachCannonVisual(character: Model, trove: Trove.Trove): boolean
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not torso or not torso:IsA("BasePart") then
		return false
	end
	local rig = Instance.new("Model")
	rig.Name = "TitanCannonRig"
	rig.Parent = character
	trove:Add(rig)

	local housing = _makeCannonPart(
		"CannonHousing",
		Vector3.new(1.6, 1.4, 1.6),
		torso,
		CFrame.new(1.5, 1.5, 0),
		rig
	)
	housing.Material = Enum.Material.Metal
	housing.Color = Color3.fromRGB(70, 60, 40)
	_makeCannonPart(
		"CannonBarrel",
		Vector3.new(0.8, 0.8, 3.2),
		torso,
		CFrame.new(1.5, 1.9, -1.7),
		rig
	)
	local glow = _makeCannonPart(
		"CannonMuzzleGlow",
		Vector3.new(1.0, 1.0, 0.4),
		torso,
		CFrame.new(1.5, 1.9, -3.4),
		rig
	)
	local light = Instance.new("PointLight")
	light.Color = GOLD
	light.Brightness = 2
	light.Range = 14
	light.Shadows = false
	light.Parent = glow
	return true
end

local function _applyBuff(player: Player): boolean
	local alive = SecurityAudit.isAlive(player)
	local character = player.Character
	if not alive or not character then
		return false
	end
	-- Ein aktiver Buff pro Spieler: Re-Pickup refresht
	_endBuff(player, nil)

	_tokenCounter += 1
	local token = _tokenCounter
	local trove = Trove.new()
	local duration = Overhaul72Config.CANNON_BUFF_SEC
	_active[player] = {
		untilClock = os.clock() + duration,
		token = token,
		trove = trove,
	}
	_attachCannonVisual(character, trove)

	player:SetAttribute("TitanCannonUntil", Workspace:GetServerTimeNow() + duration)
	_syncState(player, true, duration)

	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		trove:Connect(hum.Died, function()
			_endBuff(player, token)
		end)
	end
	trove:Connect(player.CharacterRemoving, function()
		_endBuff(player, token)
	end)
	task.delay(duration, function()
		_endBuff(player, token)
	end)

	PlayerDataService.sendToast(
		player,
		string.format(
			"⚡ TITAN CANNON AKTIV — %ds +%d%% Cut-Schaden!",
			duration,
			math.round((Overhaul72Config.CANNON_DAMAGE_MULT - 1) * 100)
		),
		GOLD
	)
	return true
end

local function _removeDrop(side: string): ()
	local rec = _drops[side]
	_drops[side] = nil
	if rec and rec.part.Parent then
		rec.part:Destroy()
	end
end

local function _groundPosition(pos: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { _getDropsFolder() }
	-- Auf der Insel zaehlt nur deren Boden: sonst bleibt die Kanone auf dem Titan in der Luft liegen
	local island = Workspace:FindFirstChild("ScrapIsland")
	if island then
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { island }
		local flat = Vector3.new(pos.X, 0, pos.Z)
		if flat.Magnitude > 0.1 and flat.Magnitude < 17 then
			pos = flat.Unit * 17 + Vector3.new(0, pos.Y, 0)
		end
	end
	local result = Workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -80, 0), params)
	if result then
		return result.Position + Vector3.new(0, 2, 0)
	end
	return pos
end

local function _onPickup(player: Player, side: string, record: DropRecord): ()
	if record.claimed or _drops[side] ~= record then
		return
	end
	local alive, hrp = SecurityAudit.isAlive(player)
	if not alive or not hrp then
		return
	end
	if
		not SecurityAudit.isWithinDistance(
			player,
			record.part.Position,
			Overhaul72Config.CANNON_PICKUP_DISTANCE,
			"TitanCannonPickup"
		)
	then
		return
	end
	if not _pickupLimiter.consume(player, 1) then
		return
	end
	-- Atomares Claim: zuerst Flag + Drop entfernen, dann Buff
	record.claimed = true
	_removeDrop(side)
	if _applyBuff(player) then
		-- O74: Pickup-Banner fuer alle (Social Proof, Streamer-Moment)
		local feed: Remotes.ActionFeedPayload = {
			text = string.format("◆ %s hat die TITAN CANNON!", player.DisplayName),
			color = GOLD,
		}
		Remotes.get("ActionFeed"):FireAllClients(feed)
	end
end

function TitanCannonService.spawnDrop(side: string, worldPos: Vector3): ()
	-- Max. 1 Drop pro Pod-Seite: altes ersetzen
	_removeDrop(side)

	local part = Instance.new("Part")
	part.Name = "TitanCannonDrop"
	part.Size = Vector3.new(2.4, 2.4, 3.6)
	part.Shape = Enum.PartType.Block
	part.Material = Enum.Material.Neon
	part.Color = GOLD
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = true
	part.Position = _groundPosition(worldPos)
	part:SetAttribute("CannonSide", side)
	part.Parent = _getDropsFolder()
	CollectionService:AddTag(part, "AnimTitanCannonDrop")

	-- Fernsicht-Beacon (statisch, Kind des Drops -> verschwindet mit ihm)
	local beacon = Instance.new("Part")
	beacon.Name = "DropBeacon"
	beacon.Size = Vector3.new(0.7, 70, 0.7)
	beacon.CFrame = CFrame.new(part.Position + Vector3.new(0, 35, 0))
	beacon.Anchored = true
	beacon.CanCollide = false
	beacon.CanQuery = false
	beacon.CanTouch = false
	beacon.Massless = true
	beacon.CastShadow = false
	beacon.Material = Enum.Material.Neon
	beacon.Color = GOLD
	beacon.Transparency = 0.55
	beacon.Parent = part

	local light = Instance.new("PointLight")
	light.Color = GOLD
	light.Brightness = 3
	light.Range = 22
	light.Shadows = false
	light.Parent = part

	local gui = Instance.new("BillboardGui")
	gui.Name = "TitanCannonDropGui"
	gui.Size = UDim2.fromOffset(170, 34)
	gui.StudsOffset = Vector3.new(0, 3.4, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = 120
	gui.AlwaysOnTop = false
	gui.Adornee = part
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 16
	label.TextColor3 = GOLD
	label.TextStrokeTransparency = 0.4
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = "⚡ TITAN CANNON"
	label.Parent = gui

	local record: DropRecord = { part = part, claimed = false }
	_drops[side] = record

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TitanCannonPickupPrompt"
	prompt.ActionText = "Nehmen"
	prompt.ObjectText = "Titan-Kanone"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	prompt.Triggered:Connect(function(player: Player)
		_onPickup(player, side, record)
	end)

	task.delay(Overhaul72Config.CANNON_DROP_LIFETIME_SEC, function()
		if _drops[side] == record then
			_removeDrop(side)
		end
	end)
end

function TitanCannonService.getCutDamageMult(player: Player): number
	local buff = _active[player]
	if buff and os.clock() < buff.untilClock then
		return Overhaul72Config.CANNON_DAMAGE_MULT
	end
	return 1.0
end

function TitanCannonService.isActive(player: Player): boolean
	return TitanCannonService.getCutDamageMult(player) > 1.0
end

function TitanCannonService.getActiveDropCount(): number
	local n = 0
	for _ in pairs(_drops) do
		n += 1
	end
	return n
end

-- Smoke-Test: Drop spawnen, claimen, Mult pruefen, aufraeumen (0 DataStore-Writes).
function TitanCannonService.simulateForTest(player: Player): (boolean, number)
	TitanCannonService.spawnDrop("L", Vector3.new(0, 40, 0))
	TitanCannonService.spawnDrop("L", Vector3.new(4, 40, 0))
	local singleDrop = TitanCannonService.getActiveDropCount() == 1
	_removeDrop("L")
	local applied = _applyBuff(player)
	local mult = TitanCannonService.getCutDamageMult(player)
	_endBuff(player, nil)
	local cleaned = TitanCannonService.getCutDamageMult(player) == 1.0
		and player:GetAttribute("TitanCannonUntil") == nil
	return singleDrop and applied and cleaned, mult
end

function TitanCannonService.init(): ()
	Players.PlayerRemoving:Connect(function(player: Player)
		_endBuff(player, nil)
		_pickupLimiter.clear(player)
	end)
end

return TitanCannonService
