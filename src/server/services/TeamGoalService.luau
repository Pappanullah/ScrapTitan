--!strict
-- Server-Ziel: Alle schneiden gemeinsam Titan-Teile ab. Ist die Tafel voll,
-- gibt es Goldregen und Geld fuer jeden auf dem Server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
local ScrapRainService = require(script.Parent:WaitForChild("ScrapRainService"))

local TeamGoalService = {}

local FIRST_TARGET = 30
local STEP = 10
local MAX_TARGET = 80
local REWARD = 150
-- neben dem Weg, mit Blick zum Startpunkt
local SIGN_AT = Vector3.new(-23, 0.75, 82)
local SIGN_FACES = Vector3.new(-4, 0.75, 104)

local BOARD = Color3.fromRGB(34, 44, 86)
local POST = Color3.fromRGB(255, 160, 40)
local GOLD = Color3.fromRGB(255, 214, 70)
local GREEN = Color3.fromRGB(90, 230, 120)

local _count = 0
local _target = FIRST_TARGET
local _countLabel: TextLabel? = nil
local _fill: Frame? = nil
local _initialized = false

local function _block(parent: Instance, size: Vector3, cf: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanTouch = false
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part:SetAttribute("KeepColor", true)
	part.Parent = parent
	return part
end

local function _text(parent: Instance, y: number, height: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0.04, y)
	label.Size = UDim2.fromScale(0.92, height)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = color
	label.Parent = parent
	return label
end

local function _render(): ()
	if _countLabel then
		_countLabel.Text = string.format("%d/%d Teile", _count, _target)
	end
	if _fill then
		_fill.Size = UDim2.fromScale(math.clamp(_count / _target, 0, 1), 1)
		_fill.Visible = _count > 0
	end
end

local function _buildSign(): ()
	local model = Instance.new("Model")
	model.Name = "TeamGoalSign"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local base = CFrame.lookAt(SIGN_AT, SIGN_FACES)
	for _, side in { -1, 1 } do
		_block(model, Vector3.new(1, 9, 1), base * CFrame.new(side * 6.6, 4.5, 0), POST)
	end
	_block(model, Vector3.new(14.6, 8.2, 0.6), base * CFrame.new(0, 8, 0.2), POST)
	local board = _block(model, Vector3.new(13.6, 7.2, 0.6), base * CFrame.new(0, 8, 0), BOARD)

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = board

	_text(gui, 0.04, 0.26, GOLD).Text = "TEAM-ZIEL"
	_countLabel = _text(gui, 0.31, 0.24, Color3.new(1, 1, 1))

	local track = Instance.new("Frame")
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Color3.fromRGB(14, 18, 38)
	track.Position = UDim2.fromScale(0.07, 0.59)
	track.Size = UDim2.fromScale(0.86, 0.14)
	track.Parent = gui
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = GREEN
	fill.Parent = track
	_fill = fill

	_text(gui, 0.77, 0.19, GREEN).Text = string.format("Goldregen + $%d", REWARD)

	-- kleiner als das eigentliche Ziel, vom Boden aus skaliert
	model.WorldPivot = base
	model:ScaleTo(0.75)

	model.Parent = Workspace
	_render()
end

local function _reward(): ()
	Remotes.get("ActionFeed"):FireAllClients({
		text = string.format("★ TEAM-ZIEL GESCHAFFT! +$%d", REWARD),
		color = GOLD,
	})
	for _, player in Players:GetPlayers() do
		if PlayerDataService.get(player) then
			PlayerDataService.addCash(player, REWARD)
			PlayerDataService.sync(player)
		end
	end
	-- erst die Meldung lesen lassen, dann der Regen
	task.delay(3, ScrapRainService.rainNow)
end

-- Ein Titan-Teil wurde abgeschnitten
function TeamGoalService.record(): ()
	_count += 1
	if _count >= _target then
		_count = 0
		_target = math.min(MAX_TARGET, _target + STEP)
		_reward()
	end
	_render()
end

function TeamGoalService.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	_buildSign()
end

return TeamGoalService
