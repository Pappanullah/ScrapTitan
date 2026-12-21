--!strict
-- Sieg-Tafel: erscheint, wenn der Boss-Rush gewonnen ist (Workspace-Attribut BossRushState = "Victory").
-- Gold-Hintergrund, grünes Band mit Titel, ein Satz und ein Knopf. Schliesst nach 9 Sekunden von selbst.
-- Es gibt keine Niederlage im Boss-Rush (Zustaende: Idle, Active, Victory), darum gibt es dafuer keine Tafel.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local UiKit = require(script.Parent:WaitForChild("UiKit"))
local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local VictoryPanel = {}

local AUTO_CLOSE_SECONDS = 9

local _gui: ScreenGui? = nil
local _token = 0

local function _close(): ()
	local gui = _gui
	if not gui then
		return
	end
	_gui = nil
	gui:Destroy()
end

local function _label(parent: Instance, text: string, size: number, y: number, h: number): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(16, y)
	l.Size = UDim2.new(1, -32, 0, h)
	l.Font = Enum.Font.FredokaOne
	l.TextSize = size
	l.TextWrapped = true
	l.Text = text
	l.TextColor3 = Color3.fromRGB(70, 36, 8)
	l.TextStrokeColor3 = Color3.fromRGB(255, 246, 210)
	l.TextStrokeTransparency = 0.3
	l.ZIndex = 6
	l.Parent = parent
	return l
end

function VictoryPanel.show(): ()
	if _gui then
		return
	end
	_token += 1
	local token = _token
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "VictoryPanel"
	gui.DisplayOrder = 60
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	_gui = gui

	local phone = UiTheme.isSmallScreen()
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, if phone then 0.56 else 0.58)
	panel.Size = if phone then UDim2.fromOffset(430, 230) else UDim2.fromOffset(560, 320)
	panel.BackgroundColor3 = Color3.fromRGB(255, 196, 64)
	panel.BorderSizePixel = 0
	panel.ClipsDescendants = true
	panel.Parent = gui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)
	local rim = Instance.new("UIStroke")
	rim.Color = Color3.fromRGB(60, 36, 10)
	rim.Thickness = 4
	rim.Parent = panel

	local sceneId = UiKit.image("Hintergrund_Sieg-Hintergrund")
	if sceneId then
		local scene = Instance.new("ImageLabel")
		scene.Name = "Scene"
		scene.Size = UDim2.fromScale(1, 1)
		scene.BackgroundTransparency = 1
		scene.ScaleType = Enum.ScaleType.Crop
		scene.Image = sceneId
		scene.ZIndex = 2
		scene.Parent = panel
	end

	local bandId = UiKit.image("Rahmen_BannerSieg")
	local bandH = if phone then 64 else 84
	if bandId then
		local band = Instance.new("ImageLabel")
		band.Name = "Band"
		band.AnchorPoint = Vector2.new(0.5, 0)
		band.Position = UDim2.new(0.5, 0, 0, 14)
		band.Size = UDim2.new(1, -16, 0, bandH)
		band.BackgroundTransparency = 1
		band.ScaleType = Enum.ScaleType.Fit
		band.Image = bandId
		band.ZIndex = 4
		band.Parent = panel
	end
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.new(0.5, 0, 0, 14 + bandH * 0.25)
	title.Size = UDim2.new(0.62, 0, 0, bandH * 0.5)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.Text = "BOSS-RUSH GESCHAFFT!"
	title.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	title.TextStrokeColor3 = Color3.fromRGB(20, 70, 24)
	title.TextStrokeTransparency = 0.1
	title.ZIndex = 6
	title.Parent = panel

	local top = 14 + bandH + 18
	_label(panel, "Die ganze Crew hat die Titanen besiegt.", if phone then 20 else 24, top, 34)
	local xpRaw = Workspace:GetAttribute("BossRushVictoryXp")
	local xp = if type(xpRaw) == "number" then math.floor(xpRaw) else 0
	local reward = if xp > 0
		then string.format("Alle bekommen +%d Season-XP.", xp)
		else "Alle auf dem Server bekommen Season-XP."
	_label(panel, reward, if phone then 18 else 20, top + 40, 30)

	local ok = UiKit.skinButton(panel, "Super!", "PrimaerGruen")
	local button: TextButton
	if ok then
		button = ok
	else
		button = Instance.new("TextButton")
		button.Text = "Super!"
		button.Font = Enum.Font.FredokaOne
		button.TextSize = 22
		button.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		button.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
		Instance.new("UICorner", button).CornerRadius = UDim.new(0, 12)
		button.Parent = panel
	end
	button.Name = "NiceButton"
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -14)
	button.Size = UDim2.fromOffset(180, 52)
	button.ZIndex = 8
	button.Activated:Connect(_close)

	-- kurzes Aufpoppen, ausser bei reduzierten Effekten
	if
		player:GetAttribute("LowVfxMode") ~= true
		and player:GetAttribute("ReducedMotion") ~= true
	then
		local scale = Instance.new("UIScale")
		scale.Scale = 0.7
		scale.Parent = panel
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end

	task.delay(AUTO_CLOSE_SECONDS, function()
		if _token == token then
			_close()
		end
	end)
end

function VictoryPanel.init(): ()
	local last = ""
	local function check(): ()
		local raw = Workspace:GetAttribute("BossRushState")
		local state = if type(raw) == "string" then raw else ""
		if state == "Victory" and last ~= "Victory" then
			VictoryPanel.show()
		elseif state ~= "Victory" and last == "Victory" then
			_close()
		end
		last = state
	end
	Workspace:GetAttributeChangedSignal("BossRushState"):Connect(check)
	check()
end

return VictoryPanel
