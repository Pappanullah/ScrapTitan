--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local CarryService = require(script.Parent:WaitForChild("CarryService"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local SecurityAudit = require(script.Parent:WaitForChild("SecurityAudit"))

local BOARD_NAME = "CyberHoverboard"
local CYAN_COLOR = Color3.fromRGB(0, 225, 255)

local HoverboardService = {}
local _toggleLimiter = SecurityAudit.createLimiter("ToggleHoverboard", 4, 1)
local _initialized = false

local function _destroyBoard(character: Model?): ()
	if not character then
		return
	end
	local existing = character:FindFirstChild(BOARD_NAME)
	if existing then
		existing:Destroy()
	end
end

local function _addTrail(board: BasePart, xOffset: number, nameSuffix: string): ()
	local att0 = Instance.new("Attachment")
	att0.Name = "TrailAtt0_" .. nameSuffix
	att0.Position = Vector3.new(xOffset, 0, -2.0)
	att0.Parent = board

	local att1 = Instance.new("Attachment")
	att1.Name = "TrailAtt1_" .. nameSuffix
	att1.Position = Vector3.new(xOffset, 0, 2.2)
	att1.Parent = board

	local trail = Instance.new("Trail")
	trail.Name = "CyanTrail_" .. nameSuffix
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Color = ColorSequence.new(CYAN_COLOR, Color3.fromRGB(0, 110, 255))
	trail.Transparency = NumberSequence.new(0.15, 1)
	trail.WidthScale = NumberSequence.new(0.45, 0)
	trail.Lifetime = 0.35
	trail.LightEmission = 1
	trail.Parent = board
end

local function _spawnBoard(character: Model, hrp: BasePart): ()
	_destroyBoard(character)

	local board = Instance.new("Part")
	board.Name = BOARD_NAME
	board.Size = Vector3.new(2.2, 0.35, 4.6)
	board.Material = Enum.Material.Neon
	board.Color = CYAN_COLOR
	board.CanCollide = false
	board.Massless = true
	board.Anchored = false
	board.CFrame = hrp.CFrame * CFrame.new(0, -2.7, 0)

	local weld = Instance.new("Weld")
	weld.Name = "HoverboardWeld"
	weld.Part0 = hrp
	weld.Part1 = board
	weld.C0 = CFrame.new(0, -2.7, 0)
	weld.Parent = board

	_addTrail(board, -0.9, "Left")
	_addTrail(board, 0.9, "Right")

	local light = Instance.new("PointLight")
	light.Name = "HoverboardGlow"
	light.Color = CYAN_COLOR
	light.Brightness = 1.8
	light.Range = 14
	light.Parent = board

	board.Parent = character
end

local function _onToggleHoverboard(player: Player): ()
	if not _toggleLimiter.consume(player) then
		return
	end

	local alive, hrp = SecurityAudit.isAlive(player)
	if not alive or not hrp then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	if PlayerDataService.isCarryingCore(player) then
		player:SetAttribute("HoverboardActive", false)
		_destroyBoard(character)
		PlayerDataService.sendToast(
			player,
			"Hoverboard deaktiviert während du einen Kern trägst!",
			Color3.fromRGB(255, 175, 75)
		)
		return
	end

	local active = not (player:GetAttribute("HoverboardActive") == true)
	player:SetAttribute("HoverboardActive", active)

	if active then
		_spawnBoard(character, hrp)
	else
		_destroyBoard(character)
	end

	CarryService.recalculateWalkSpeed(player)
	Remotes.get("HoverboardState"):FireClient(player, active)
end

function HoverboardService.init(): ()
	if _initialized then
		return
	end
	_initialized = true

	Remotes.get("ToggleHoverboard").OnServerEvent:Connect(_onToggleHoverboard)

	Players.PlayerAdded:Connect(function(player: Player)
		player:SetAttribute("HoverboardActive", false)
		player.CharacterAdded:Connect(function()
			player:SetAttribute("HoverboardActive", false)
		end)
	end)

	for _, player in Players:GetPlayers() do
		player:SetAttribute("HoverboardActive", false)
		player.CharacterAdded:Connect(function()
			player:SetAttribute("HoverboardActive", false)
		end)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		_destroyBoard(player.Character)
		_toggleLimiter.clear(player)
	end)
end

return HoverboardService
