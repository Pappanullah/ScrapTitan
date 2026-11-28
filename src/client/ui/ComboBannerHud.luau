--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local ComboBannerHud = {}

local BANNER_HOLD_SEC = 2.0

local function _getComboMeta(comboCount: number): (string, Color3)
	if comboCount >= 5 then
		return "UNSTOPPABLE!", UiTheme.COLORS.PURPLE
	elseif comboCount == 4 then
		return "TITAN SLAYER!", UiTheme.COLORS.RED
	elseif comboCount == 3 then
		return "OVERDRIVE RAMPAGE!", UiTheme.COLORS.OCHRE
	else
		return "DOUBLE SALVAGE!", UiTheme.COLORS.CYAN
	end
end

function ComboBannerHud.init(parent: Instance): ()
	local pill = Instance.new("Frame")
	pill.Name = "ComboBannerPill"
	pill.Size = UDim2.fromOffset(320, 44)
	pill.Position = UDim2.new(0.5, -160, 0, 120)
	pill.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	pill.BackgroundTransparency = 1
	pill.Visible = false
	pill.ZIndex = 20
	pill.Parent = parent

	UiTheme.stylePanel(pill, UiTheme.COLORS.CYAN, 14)
	local stroke = pill:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Transparency = 1
	end

	local scale = Instance.new("UIScale")
	scale.Scale = 0.8
	scale.Parent = pill

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -24, 1, 0)
	label.Position = UDim2.fromOffset(12, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 20
	label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	label.TextTransparency = 1
	label.Text = ""
	label.ZIndex = 21
	label.Parent = pill

	local lastCombo = 0
	local activeToken = 0

	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		local combo = payload.comboCount or 0
		if combo > lastCombo and combo >= 2 then
			activeToken += 1
			local token = activeToken

			local title, accentColor = _getComboMeta(combo)
			label.Text = string.format("%s  (%d×)", title, combo)
			label.TextColor3 = accentColor
			if stroke then
				stroke.Color = accentColor
			end

			pill.Visible = true
			scale.Scale = 0.78
			pill.BackgroundTransparency = 0.85
			label.TextTransparency = 0.85
			if stroke then
				stroke.Transparency = 0.85
			end

			local inInfo = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			TweenService:Create(scale, inInfo, { Scale = 1 }):Play()
			TweenService:Create(pill, TweenInfo.new(0.18), { BackgroundTransparency = 0.12 }):Play()
			TweenService:Create(label, TweenInfo.new(0.18), { TextTransparency = 0 }):Play()
			if stroke then
				TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0.15 }):Play()
			end

			task.delay(BANNER_HOLD_SEC, function()
				if activeToken ~= token or not pill.Parent then
					return
				end
				local outInfo = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				TweenService:Create(scale, outInfo, { Scale = 0.9 }):Play()
				TweenService:Create(pill, outInfo, { BackgroundTransparency = 1 }):Play()
				TweenService:Create(label, outInfo, { TextTransparency = 1 }):Play()
				if stroke then
					TweenService:Create(stroke, outInfo, { Transparency = 1 }):Play()
				end
				task.delay(0.34, function()
					if activeToken == token and pill.Parent then
						pill.Visible = false
					end
				end)
			end)
		end
		lastCombo = combo
	end)
end

return ComboBannerHud
