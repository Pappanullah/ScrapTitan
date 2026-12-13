--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local ActionFeedHud = {}

local MAX_VISIBLE_PILLS = 4
local PILL_LIFETIME_SEC = 5.5
local FADE_DURATION_SEC = 0.35

function ActionFeedHud.init(parent: Instance): ()
	local feedFrame = Instance.new("Frame")
	feedFrame.Name = "ActionFeedFrame"
	feedFrame.Position = UDim2.new(1, -264, 0, 76)
	feedFrame.Size = UDim2.fromOffset(250, 140)
	feedFrame.BackgroundTransparency = 1
	feedFrame.ClipsDescendants = false
	feedFrame.ZIndex = 12
	feedFrame.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = feedFrame

	local activePills: { Frame } = {}
	local orderCounter = 0

	local function removePill(pill: Frame): ()
		local idx = table.find(activePills, pill)
		if idx then
			table.remove(activePills, idx)
		end
		if pill.Parent then
			pill:Destroy()
		end
	end

	local function pushPill(text: string, color: Color3): ()
		while #activePills >= MAX_VISIBLE_PILLS do
			local oldest = activePills[1]
			if oldest then
				removePill(oldest)
			else
				break
			end
		end

		orderCounter += 1

		local pill = Instance.new("Frame")
		pill.Name = "ActionFeedPill"
		pill.LayoutOrder = orderCounter
		pill.Size = UDim2.new(1, 0, 0, 28)
		pill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
		pill.BackgroundTransparency = 0.9
		pill.ZIndex = 13
		pill.Parent = feedFrame
		Instance.new("UICorner", pill).CornerRadius = UiTheme.RADII.MD

		local stroke = Instance.new("UIStroke")
		stroke.Color = color
		stroke.Thickness = UiTheme.STROKES.HAIRLINE
		stroke.Transparency = 0.9
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = pill

		local pillScale = Instance.new("UIScale")
		pillScale.Scale = 0.92
		pillScale.Parent = pill

		local accentBar = Instance.new("Frame")
		accentBar.Name = "AccentStrip"
		accentBar.Size = UDim2.new(0, 4, 1, -10)
		accentBar.Position = UDim2.fromOffset(6, 5)
		accentBar.BackgroundColor3 = color
		accentBar.BackgroundTransparency = 0.9
		accentBar.BorderSizePixel = 0
		accentBar.ZIndex = 14
		accentBar.Parent = pill
		Instance.new("UICorner", accentBar).CornerRadius = UiTheme.RADII.SM

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -22, 1, 0)
		label.Position = UDim2.fromOffset(16, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
		label.TextTransparency = 0.9
		label.Text = text
		label.ZIndex = 14
		label.Parent = pill

		table.insert(activePills, pill)

		local inInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(pillScale, inInfo, { Scale = 1 }):Play()
		TweenService:Create(pill, inInfo, { BackgroundTransparency = 0.1 }):Play()
		TweenService:Create(accentBar, inInfo, { BackgroundTransparency = 0 }):Play()
		TweenService:Create(label, inInfo, { TextTransparency = 0 }):Play()
		TweenService:Create(stroke, inInfo, { Transparency = 0.25 }):Play()

		task.delay(PILL_LIFETIME_SEC, function()
			if not pill.Parent then
				return
			end
			local twInfo =
				TweenInfo.new(FADE_DURATION_SEC, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(pillScale, twInfo, { Scale = 0.95 }):Play()
			TweenService:Create(pill, twInfo, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(accentBar, twInfo, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(label, twInfo, { TextTransparency = 1 }):Play()
			TweenService:Create(stroke, twInfo, { Transparency = 1 }):Play()

			task.delay(FADE_DURATION_SEC, function()
				removePill(pill)
			end)
		end)
	end

	Remotes.get("ActionFeed").OnClientEvent:Connect(function(payload: Remotes.ActionFeedPayload)
		if type(payload) ~= "table" or type(payload.text) ~= "string" then
			return
		end
		local accent = if typeof(payload.color) == "Color3"
			then payload.color
			else UiTheme.COLORS.ACCENT_CYAN
		pushPill(payload.text, accent)
	end)
end

return ActionFeedHud
