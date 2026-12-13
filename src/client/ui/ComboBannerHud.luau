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
		return "UNSTOPPABLE!", UiTheme.COLORS.ACCENT_MAGENTA
	elseif comboCount == 4 then
		return "TITAN SLAYER!", UiTheme.COLORS.ACCENT_DANGER
	elseif comboCount == 3 then
		return "OVERDRIVE RAMPAGE!", UiTheme.COLORS.ACCENT_AMBER
	else
		return "DOUBLE SALVAGE!", UiTheme.COLORS.ACCENT_GOLD
	end
end

function ComboBannerHud.init(parent: Instance): ()
	local pill = Instance.new("Frame")
	pill.Name = "ComboBannerPill"
	pill.Size = UDim2.fromOffset(340, 44)
	pill.Position = UDim2.new(0.5, -170, 0, 196)
	pill.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	pill.BackgroundTransparency = 1
	pill.Visible = false
	pill.ZIndex = 20
	pill.Parent = parent
	Instance.new("UICorner", pill).CornerRadius = UiTheme.RADII.MD

	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_GOLD
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = pill

	local scale = Instance.new("UIScale")
	scale.Scale = 0.8
	scale.Parent = pill

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -24, 1, 0)
	label.Position = UDim2.fromOffset(12, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 20
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	label.TextStrokeColor3 = UiTheme.COLORS.BG_VOID
	label.TextStrokeTransparency = 0.45
	label.TextTransparency = 1
	label.Text = ""
	label.ZIndex = 21
	label.Parent = pill

	local lastCombo = 0
	local lastAerialChain = 0
	local activeToken = 0

	local function _showBanner(bannerText: string, accentColor: Color3): ()
		activeToken += 1
		local token = activeToken

		label.Text = bannerText
		label.TextColor3 = accentColor
		stroke.Color = accentColor

		pill.Visible = true
		scale.Scale = 0.78
		pill.BackgroundTransparency = 0.85
		label.TextTransparency = 0.85
		stroke.Transparency = 0.85

		local inInfo = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		TweenService:Create(scale, inInfo, { Scale = 1 }):Play()
		TweenService:Create(pill, TweenInfo.new(0.18), { BackgroundTransparency = 0.1 }):Play()
		TweenService:Create(label, TweenInfo.new(0.18), { TextTransparency = 0 }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0.12 }):Play()

		task.delay(BANNER_HOLD_SEC, function()
			if activeToken ~= token or not pill.Parent then
				return
			end
			local outInfo = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			TweenService:Create(scale, outInfo, { Scale = 0.9 }):Play()
			TweenService:Create(pill, outInfo, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(label, outInfo, { TextTransparency = 1 }):Play()
			TweenService:Create(stroke, outInfo, { Transparency = 1 }):Play()
			task.delay(0.34, function()
				if activeToken == token and pill.Parent then
					pill.Visible = false
				end
			end)
		end)
	end

	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		local combo = payload.comboCount or 0
		if combo > lastCombo and combo >= 2 then
			local title, accentColor = _getComboMeta(combo)
			_showBanner(string.format("%s  (%d×)", title, combo), accentColor)
		end
		lastCombo = combo
	end)

	Remotes.get("AerialBoostState").OnClientEvent
		:Connect(function(payload: Remotes.AerialBoostPayload)
			if type(payload) ~= "table" or payload.active ~= true then
				lastAerialChain = 0
				return
			end
			local chain = payload.chainCount or 0
			if chain > lastAerialChain and chain >= 2 then
				local mult = payload.multiplier or 1.6
				local accentColor = if chain >= 4
					then UiTheme.COLORS.ACCENT_GOLD
					elseif chain == 3 then UiTheme.COLORS.ACCENT_AMBER
					else UiTheme.COLORS.ACCENT_CYAN
				_showBanner(string.format("AERIAL CHAIN %d×  (%.1f×)", chain, mult), accentColor)
			end
			lastAerialChain = chain
		end)
end

return ComboBannerHud
