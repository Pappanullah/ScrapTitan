--!strict
-- Level-Up-Moment (Referenz REF_UI_026): goldenes Banner mit gezeichneter Krone, Belohnungskarte,
-- Konfetti-Regen. Ausgeloest vom Server beim Aufstieg der Saison-Stufe (Remote "SeasonLevelUp").
-- Keine Glyphen: Krone und Konfetti sind gezeichnete Rahmen. Konfetti hoechstens 24 Stueck (10 bei LowVfxMode).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local FeedbackController = require(script.Parent:WaitForChild("FeedbackController"))
local PopupQueue = require(script.Parent:WaitForChild("PopupQueue"))
local UiTheme = require(script.Parent.Parent:WaitForChild("ui"):WaitForChild("UiTheme"))

local LevelUpController = {}

local SHOW_SECONDS = 4.2
local MAX_CONFETTI = 24
local CONFETTI_COLORS = {
	UiTheme.COLORS.ACCENT_GOLD,
	UiTheme.COLORS.ACCENT_CYAN,
	UiTheme.COLORS.ACCENT_MAGENTA,
	UiTheme.COLORS.ACCENT_SUCCESS,
	UiTheme.COLORS.ACCENT_AMBER,
}

local _player = Players.LocalPlayer
local _gui: ScreenGui? = nil
local _root: Frame? = nil
local _title: TextLabel? = nil
local _levelText: TextLabel? = nil
local _rewardText: TextLabel? = nil
local _hintText: TextLabel? = nil
local _scale: UIScale? = nil
local _confetti: { Frame } = {}
local _token = 0
local _rng = Random.new()

local function _isLowVfx(): boolean
	return _player:GetAttribute("LowVfxMode") == true
		or workspace:GetAttribute("LowVfxMode") == true
end

local function _box(parent: Instance, name: string, size: UDim2, pos: UDim2, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = size
	frame.Position = pos
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function _label(
	parent: Instance,
	name: string,
	size: UDim2,
	pos: UDim2,
	textSize: number,
	color: Color3
): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size = size
	label.Position = pos
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextSize = textSize
	label.TextColor3 = color
	label.TextStrokeColor3 = Color3.fromRGB(70, 36, 12)
	label.TextStrokeTransparency = 0
	label.Text = ""
	label.Parent = parent
	return label
end

-- Krone aus Rahmen: Sockel plus drei Zacken (gedrehte Quadrate) mit dunklem Rand
local function _drawCrown(parent: Instance): ()
	local crown = Instance.new("Frame")
	crown.Name = "Crown"
	crown.AnchorPoint = Vector2.new(0.5, 1)
	crown.Position = UDim2.new(0.5, 0, 0, 14)
	crown.Size = UDim2.fromOffset(86, 50)
	crown.BackgroundTransparency = 1
	crown.Parent = parent
	for i = -1, 1 do
		local spike = _box(
			crown,
			"Spike",
			UDim2.fromOffset(24, 24),
			UDim2.new(0.5, i * 28, 0, 14),
			UiTheme.COLORS.ACCENT_GOLD
		)
		spike.Rotation = 45
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(110, 60, 14)
		stroke.Thickness = 3
		stroke.Parent = spike
		local ball = _box(
			crown,
			"Ball",
			UDim2.fromOffset(9, 9),
			UDim2.new(0.5, i * 28, 0, 3),
			UiTheme.COLORS.TEXT_MAIN
		)
		Instance.new("UICorner", ball).CornerRadius = UDim.new(0.5, 0)
	end
	local base = _box(
		crown,
		"Base",
		UDim2.fromOffset(78, 16),
		UDim2.new(0.5, 0, 1, -8),
		UiTheme.COLORS.ACCENT_GOLD
	)
	Instance.new("UICorner", base).CornerRadius = UDim.new(0, 5)
	local baseStroke = Instance.new("UIStroke")
	baseStroke.Color = Color3.fromRGB(110, 60, 14)
	baseStroke.Thickness = 3
	baseStroke.Parent = base
	local gem = _box(
		crown,
		"Gem",
		UDim2.fromOffset(12, 12),
		UDim2.new(0.5, 0, 1, -8),
		UiTheme.COLORS.ACCENT_DANGER
	)
	gem.Rotation = 45
end

local function _build(): ()
	local gui = Instance.new("ScreenGui")
	gui.Name = "LevelUpGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	_gui = gui

	local scale = Instance.new("UIScale")
	_scale = scale
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.Position = UDim2.new(0.5, 0, 0, 108)
	root.Size = UDim2.fromOffset(440, 250)
	root.BackgroundTransparency = 1
	root.Parent = gui
	scale.Parent = root
	_root = root

	-- Banner (orange, abgerundet, dunkler Rand)
	local banner = _box(
		root,
		"Banner",
		UDim2.fromOffset(420, 96),
		UDim2.new(0.5, 0, 0, 72),
		UiTheme.COLORS.METAL_COPPER
	)
	Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 22)
	local bannerStroke = Instance.new("UIStroke")
	bannerStroke.Color = Color3.fromRGB(90, 44, 14)
	bannerStroke.Thickness = 5
	bannerStroke.Parent = banner
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(UiTheme.COLORS.ACCENT_AMBER, UiTheme.COLORS.METAL_COPPER)
	gradient.Parent = banner
	_drawCrown(root)
	_title = _label(
		banner,
		"Title",
		UDim2.new(1, 0, 0, 52),
		UDim2.fromScale(0.5, 0.34),
		46,
		UiTheme.COLORS.ACCENT_GOLD
	)
	_levelText = _label(
		banner,
		"Level",
		UDim2.new(1, 0, 0, 30),
		UDim2.fromScale(0.5, 0.76),
		24,
		UiTheme.COLORS.TEXT_MAIN
	)

	-- Belohnungskarte (Messing mit goldenem Rand)
	local card = _box(
		root,
		"RewardCard",
		UDim2.fromOffset(300, 78),
		UDim2.new(0.5, 0, 0, 194),
		UiTheme.COLORS.BG_PANEL
	)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = UiTheme.COLORS.METAL_BRASS
	cardStroke.Thickness = 4
	cardStroke.Parent = card
	local chest = _box(
		card,
		"Chest",
		UDim2.fromOffset(40, 28),
		UDim2.new(0, 38, 0.5, 6),
		UiTheme.COLORS.METAL_COPPER
	)
	Instance.new("UICorner", chest).CornerRadius = UDim.new(0, 5)
	local chestStroke = Instance.new("UIStroke")
	chestStroke.Color = Color3.fromRGB(90, 44, 14)
	chestStroke.Thickness = 3
	chestStroke.Parent = chest
	local lid = _box(
		chest,
		"Lid",
		UDim2.fromOffset(40, 12),
		UDim2.new(0.5, 0, 0, -4),
		UiTheme.COLORS.METAL_BRASS
	)
	Instance.new("UICorner", lid).CornerRadius = UDim.new(0, 6)
	local lock = _box(
		chest,
		"Lock",
		UDim2.fromOffset(8, 10),
		UDim2.fromScale(0.5, 0.3),
		UiTheme.COLORS.ACCENT_GOLD
	)
	Instance.new("UICorner", lock).CornerRadius = UDim.new(0, 2)
	_rewardText = _label(
		card,
		"Reward",
		UDim2.new(1, -76, 0, 32),
		UDim2.new(0.5, 38, 0.34, 0),
		26,
		UiTheme.COLORS.ACCENT_SUCCESS
	)
	_hintText = _label(
		card,
		"Hint",
		UDim2.new(1, -76, 0, 22),
		UDim2.new(0.5, 38, 0.74, 0),
		16,
		UiTheme.COLORS.TEXT_MAIN
	)
	_hintText.TextStrokeTransparency = 0.5

	gui.Parent = _player:WaitForChild("PlayerGui")
end

local function _clearConfetti(): ()
	for _, piece in _confetti do
		piece:Destroy()
	end
	table.clear(_confetti)
end

local function _rain(token: number): ()
	local root = _root
	local gui = _gui
	if not root or not gui then
		return
	end
	local count = if _isLowVfx() then 10 else MAX_CONFETTI
	for i = 1, count do
		local piece = Instance.new("Frame")
		piece.Name = "Confetti"
		piece.AnchorPoint = Vector2.new(0.5, 0.5)
		piece.Size = UDim2.fromOffset(_rng:NextInteger(8, 14), _rng:NextInteger(14, 22))
		piece.BackgroundColor3 = CONFETTI_COLORS[(i % #CONFETTI_COLORS) + 1]
		piece.BorderSizePixel = 0
		piece.Rotation = _rng:NextInteger(0, 180)
		local startX = _rng:NextNumber(0.15, 0.85)
		piece.Position = UDim2.fromScale(startX, -0.05)
		piece.ZIndex = 50
		piece.Parent = gui
		table.insert(_confetti, piece)
		local fall = _rng:NextNumber(1.6, 2.8)
		TweenService
			:Create(piece, TweenInfo.new(fall, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(startX + _rng:NextNumber(-0.12, 0.12), 1.08),
				Rotation = piece.Rotation + _rng:NextInteger(-300, 300),
			})
			:Play()
		task.delay(fall + 0.1, function()
			if token == _token then
				local idx = table.find(_confetti, piece)
				if idx then
					table.remove(_confetti, idx)
				end
			end
			piece:Destroy()
		end)
	end
end

local function _show(tier: number, reward: string): ()
	local gui, root, scale = _gui, _root, _scale
	if not gui or not root or not scale then
		return
	end
	local title, levelText, rewardText, hint = _title, _levelText, _rewardText, _hintText
	if not title or not levelText or not rewardText or not hint then
		return
	end
	_token += 1
	local token = _token
	_clearConfetti()
	title.Text = "LEVEL UP!"
	levelText.Text = "Pass level " .. tostring(tier)
	rewardText.Text = reward
	hint.Text = "Claim it in the Season Pass"
	local camera = workspace.CurrentCamera
	local fit = math.clamp(camera.ViewportSize.X / 900, 0.55, 1)
	root.Visible = true
	gui.Enabled = true
	scale.Scale = 0.2
	TweenService:Create(
		scale,
		TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = fit }
	):Play()
	FeedbackController.playSfx("MYTHIC_DROP")
	_rain(token)
	task.delay(SHOW_SECONDS - 0.5, function()
		if token == _token then
			TweenService:Create(
				scale,
				TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				{ Scale = 0.01 }
			):Play()
		end
	end)
	task.delay(SHOW_SECONDS, function()
		if token == _token then
			gui.Enabled = false
			_clearConfetti()
		end
	end)
end

function LevelUpController.init(): ()
	_build()
	Remotes.get("SeasonLevelUp").OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" or type(payload.tier) ~= "number" then
			return
		end
		local reward = if type(payload.reward) == "string" then payload.reward else ""
		local tier = math.floor(payload.tier)
		PopupQueue.push(SHOW_SECONDS, function()
			_show(tier, reward)
		end)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		if player == _player then
			_token += 1
			_clearConfetti()
		end
	end)
end

return LevelUpController
