--!strict

-- SCRAP TITAN Studs UI Design System (docs/ui_redesign/UI_STYLE_BIBLE.md).
-- Zentrale Palette, Rarity-Sunbursts, Stud-Kacheln, schraege Header-Ribbons & 60-FPS-Micro-Interactions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AsphaltUiAssets = require(Shared:WaitForChild("config"):WaitForChild("AsphaltUiAssets"))

local StudsUiKit = {}

StudsUiKit.PALETTE = table.freeze({
	OUTLINE = Color3.fromRGB(12, 14, 24),
	BG_VOID = Color3.fromRGB(18, 21, 38),
	BG_PANEL = Color3.fromRGB(23, 26, 46),
	BG_CARD = Color3.fromRGB(30, 34, 61),
	BG_ELEVATED = Color3.fromRGB(38, 43, 78),
	TEXT_MAIN = Color3.fromRGB(255, 255, 255),
	TEXT_DIM = Color3.fromRGB(196, 206, 232),
	ACCENT_CASH = Color3.fromRGB(67, 217, 89),
	ACCENT_SCREW = Color3.fromRGB(46, 200, 255),
	ACCENT_GOLD = Color3.fromRGB(255, 210, 63),
	ACCENT_SHOP = Color3.fromRGB(255, 76, 94),
	ACCENT_MECH = Color3.fromRGB(181, 107, 255),
	ACCENT_REBIRTH = Color3.fromRGB(255, 77, 166),
	ACCENT_DAILY = Color3.fromRGB(108, 235, 59),
	ACCENT_STEEL = Color3.fromRGB(143, 155, 192),
})

StudsUiKit.RARITY = table.freeze({
	Common = table.freeze({
		base = Color3.fromRGB(184, 194, 214),
		burst = Color3.fromRGB(230, 235, 245),
		rim = Color3.fromRGB(122, 133, 156),
	}),
	Rare = table.freeze({
		base = Color3.fromRGB(46, 200, 255),
		burst = Color3.fromRGB(110, 224, 255),
		rim = Color3.fromRGB(18, 150, 212),
	}),
	Epic = table.freeze({
		base = Color3.fromRGB(168, 85, 247),
		burst = Color3.fromRGB(201, 139, 255),
		rim = Color3.fromRGB(126, 34, 206),
	}),
	Legendary = table.freeze({
		base = Color3.fromRGB(255, 176, 32),
		burst = Color3.fromRGB(255, 217, 102),
		rim = Color3.fromRGB(217, 119, 6),
	}),
	Mythical = table.freeze({
		base = Color3.fromRGB(255, 59, 154),
		burst = Color3.fromRGB(255, 120, 188),
		rim = Color3.fromRGB(194, 24, 106),
	}),
})

local function _isReducedMotion(): boolean
	local players = game:GetService("Players")
	local lp = players.LocalPlayer
	if not lp then
		return false
	end
	return lp:GetAttribute("ReducedMotion") == true or lp:GetAttribute("LowVfxMode") == true
end

function StudsUiKit.addOutline(target: GuiObject, thickness: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness or 3
	stroke.Color = StudsUiKit.PALETTE.OUTLINE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
	return stroke
end

function StudsUiKit.applyStudBackdrop(
	parent: GuiObject,
	transparency: number?,
	zIndex: number?
): ImageLabel
	local existing = parent:FindFirstChild("StudBackdrop")
	if existing and existing:IsA("ImageLabel") then
		return existing
	end
	local img = Instance.new("ImageLabel")
	img.Name = "StudBackdrop"
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = AsphaltUiAssets.get("tex_stud_tile_gray")
	img.ImageTransparency = transparency or 0.88
	img.ImageColor3 = Color3.fromRGB(220, 230, 255)
	img.ScaleType = Enum.ScaleType.Tile
	img.TileSize = UDim2.fromOffset(48, 48)
	img.ZIndex = zIndex or math.max(1, parent.ZIndex)
	img.Active = false
	img.Parent = parent
	local corner = parent:FindFirstChildOfClass("UICorner")
	if corner then
		corner:Clone().Parent = img
	end
	return img
end

function StudsUiKit.applyButtonGloss(button: GuiObject, transparency: number?): ImageLabel
	local existing = button:FindFirstChild("GlossOverlay")
	if existing and existing:IsA("ImageLabel") then
		return existing
	end
	local img = Instance.new("ImageLabel")
	img.Name = "GlossOverlay"
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = AsphaltUiAssets.get("tex_button_gloss")
	img.ImageTransparency = transparency or 0.7
	img.ScaleType = Enum.ScaleType.Stretch
	img.ZIndex = button.ZIndex + 1
	img.Active = false
	img.Parent = button
	local corner = button:FindFirstChildOfClass("UICorner")
	if corner then
		corner:Clone().Parent = img
	end
	return img
end

function StudsUiKit.createIcon(
	parent: Instance,
	key: string,
	size: UDim2,
	pos: UDim2?,
	zIndex: number?
): ImageLabel
	local img = Instance.new("ImageLabel")
	img.Name = "Icon_" .. key
	img.BackgroundTransparency = 1
	img.Size = size
	img.Position = pos or UDim2.fromScale(0, 0)
	img.Image = AsphaltUiAssets.get(key)
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = zIndex or 36
	img.Active = false
	img.Parent = parent
	return img
end

function StudsUiKit.createSunburst(
	parent: Instance,
	tintColor: Color3,
	transparency: number?,
	zIndex: number?
): ImageLabel
	local img = Instance.new("ImageLabel")
	img.Name = "Sunburst"
	img.BackgroundTransparency = 1
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.5, 0.5)
	img.Size = UDim2.fromScale(1.35, 1.35)
	img.Image = AsphaltUiAssets.get("tex_sunburst_white")
	img.ImageColor3 = tintColor
	img.ImageTransparency = transparency or 0.55
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = zIndex or 1
	img.Active = false
	img.Parent = parent
	return img
end

function StudsUiKit.createRibbonHeader(
	parent: Instance,
	title: string,
	accentColor: Color3,
	iconKey: string?,
	onClose: (() -> ())?
): Frame
	local ribbon = Instance.new("Frame")
	ribbon.Name = "StudsRibbonHeader"
	ribbon.AnchorPoint = Vector2.new(0.5, 0.5)
	ribbon.Position = UDim2.fromScale(0.5, 0)
	ribbon.Size = UDim2.fromOffset(310, 56)
	ribbon.BackgroundColor3 = accentColor
	ribbon.Rotation = -2.5
	ribbon.ZIndex = 42
	ribbon.Parent = parent
	Instance.new("UICorner", ribbon).CornerRadius = UDim.new(0, 12)
	StudsUiKit.addOutline(ribbon, 3.5)

	local rivets = Instance.new("ImageLabel")
	rivets.BackgroundTransparency = 1
	rivets.Size = UDim2.fromScale(1, 1)
	rivets.Image = AsphaltUiAssets.get("tex_header_rivets")
	rivets.ImageTransparency = 0.72
	rivets.ScaleType = Enum.ScaleType.Stretch
	rivets.ZIndex = 43
	rivets.Active = false
	rivets.Parent = ribbon
	Instance.new("UICorner", rivets).CornerRadius = UDim.new(0, 12)

	local textOffset = 0
	if iconKey and AsphaltUiAssets.get(iconKey) ~= "" then
		local ic = StudsUiKit.createIcon(
			ribbon,
			iconKey,
			UDim2.fromOffset(50, 50),
			UDim2.fromOffset(-10, -2),
			45
		)
		ic.Rotation = 2.5
		textOffset = 22
	end

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(textOffset + 12, 0)
	label.Size = UDim2.new(1, -(textOffset + 24), 1, 0)
	label.Font = Enum.Font.FredokaOne
	label.Text = string.upper(title)
	label.TextSize = 26
	label.TextColor3 = StudsUiKit.PALETTE.TEXT_MAIN
	label.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
	label.TextStrokeTransparency = 0
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.ZIndex = 45
	label.Parent = ribbon

	if onClose then
		local closeBtn = Instance.new("TextButton")
		closeBtn.Name = "StudsCloseBtn"
		closeBtn.AutoButtonColor = false
		closeBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		closeBtn.Position = UDim2.new(1, -6, 0, 6)
		closeBtn.Size = UDim2.fromOffset(48, 48)
		closeBtn.BackgroundColor3 = StudsUiKit.PALETTE.ACCENT_SHOP
		closeBtn.Rotation = -4
		closeBtn.Font = Enum.Font.FredokaOne
		closeBtn.Text = "X"
		closeBtn.TextSize = 26
		closeBtn.TextColor3 = StudsUiKit.PALETTE.TEXT_MAIN
		closeBtn.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
		closeBtn.TextStrokeTransparency = 0
		closeBtn.ZIndex = 48
		closeBtn.Parent = parent
		Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 12)
		StudsUiKit.addOutline(closeBtn, 3)
		StudsUiKit.applyButtonGloss(closeBtn, 0.65)
		StudsUiKit.attachMotion(closeBtn)
		closeBtn.Activated:Connect(onClose)
	end

	return ribbon
end

function StudsUiKit.attachMotion(button: GuiButton, opts: { popY: number?, tilt: number? }?): ()
	if button:GetAttribute("StudsMotionBound") == true then
		return
	end
	button:SetAttribute("StudsMotionBound", true)

	local scale = button:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = button
	end
	local restPos = button.Position
	local restRot = button.Rotation
	local popY = if opts and opts.popY then opts.popY else 0
	local tilt = if opts and opts.tilt then opts.tilt else 0
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

	local function tween(info: TweenInfo, targetScale: number, dy: number, dRot: number): ()
		if _isReducedMotion() then
			scale.Scale = 1
			return
		end
		TweenService:Create(scale, info, { Scale = targetScale }):Play()
		if dy ~= 0 or popY ~= 0 then
			TweenService:Create(button, info, {
				Position = UDim2.new(
					restPos.X.Scale,
					restPos.X.Offset,
					restPos.Y.Scale,
					restPos.Y.Offset + dy
				),
			}):Play()
		end
		if dRot ~= 0 or tilt ~= 0 then
			TweenService:Create(button, info, { Rotation = restRot + dRot }):Play()
		end
	end

	if not touch then
		button.MouseEnter:Connect(function()
			tween(
				TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				1.06,
				popY,
				tilt
			)
		end)
		button.MouseLeave:Connect(function()
			tween(TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 1.0, 0, 0)
		end)
	end
	button.MouseButton1Down:Connect(function()
		tween(TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 0.93, 0, 0)
	end)
	button.MouseButton1Up:Connect(function()
		tween(TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), 1.0, 0, 0)
	end)
end

function StudsUiKit.applyBarStripes(
	barFill: GuiObject,
	transparency: number?,
	zIndex: number?
): ImageLabel
	local existing = barFill:FindFirstChild("BarStripes")
	if existing and existing:IsA("ImageLabel") then
		return existing
	end
	local img = Instance.new("ImageLabel")
	img.Name = "BarStripes"
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = AsphaltUiAssets.get("tex_bar_stripes")
	img.ImageTransparency = transparency or 0.65
	img.ScaleType = Enum.ScaleType.Tile
	img.TileSize = UDim2.fromOffset(64, 24)
	img.ZIndex = zIndex or (barFill.ZIndex + 1)
	img.Active = false
	img.Parent = barFill
	local corner = barFill:FindFirstChildOfClass("UICorner")
	if corner then
		corner:Clone().Parent = img
	end
	return img
end

function StudsUiKit.createCheckmark(
	parent: Instance,
	size: UDim2,
	pos: UDim2,
	zIndex: number?
): ImageLabel
	return StudsUiKit.createIcon(parent, "tex_checkmark_stamp", size, pos, zIndex or 38)
end

local _burstPool: { ImageLabel } = {}
local _MAX_BURST = 12

function StudsUiKit.playCoinBurst(
	screenGui: ScreenGui?,
	originPos: UDim2,
	targetPos: UDim2,
	count: number?
): ()
	if not screenGui or _isReducedMotion() then
		return
	end
	local n = math.clamp(count or 6, 1, _MAX_BURST)
	for i = 1, n do
		local icon = _burstPool[i]
		if not icon or not icon.Parent then
			icon = Instance.new("ImageLabel")
			icon.Name = "StudsBurstFx_" .. tostring(i)
			icon.BackgroundTransparency = 1
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Size = UDim2.fromOffset(26, 26)
			icon.ScaleType = Enum.ScaleType.Fit
			icon.ZIndex = 90
			icon.Active = false
			icon.Visible = false
			_burstPool[i] = icon
		end
		icon.Image = AsphaltUiAssets.get(if i % 2 == 0 then "tex_ui_sparkle" else "icon_cash")
		icon.ImageTransparency = 0
		icon.Position = originPos
		icon.Rotation = math.random(-20, 20)
		icon.Parent = screenGui
		icon.Visible = true
		local spreadX = math.random(-64, 64)
		local spreadY = math.random(-54, -18)
		local midPos = UDim2.new(
			originPos.X.Scale,
			originPos.X.Offset + spreadX,
			originPos.Y.Scale,
			originPos.Y.Offset + spreadY
		)
		task.delay((i - 1) * 0.03, function()
			local t1 = TweenService:Create(
				icon,
				TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Position = midPos, Rotation = icon.Rotation + 25 }
			)
			t1:Play()
			t1.Completed:Once(function()
				local t2 = TweenService:Create(
					icon,
					TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Position = targetPos, ImageTransparency = 0.25 }
				)
				t2:Play()
				t2.Completed:Once(function()
					icon.Visible = false
				end)
			end)
		end)
	end
end

return StudsUiKit
