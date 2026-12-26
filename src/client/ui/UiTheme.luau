--!strict

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local FeatureFlags = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("Shared")
		:WaitForChild("config")
		:WaitForChild("FeatureFlags")
)
local Workspace = game:GetService("Workspace")

local FeedbackController =
	require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController"))

export type ModalHandle = {
	backdrop: Frame,
	root: Frame,
	body: Frame,
	header: Frame,
	title: TextLabel,
	closeBtn: TextButton,
	setVisible: (visible: boolean) -> (),
	isVisible: () -> boolean,
}

local ShopIcons = require(script.Parent:WaitForChild("hud"):WaitForChild("ShopIcons"))

local UiTheme = {}

-- O75 "Bright Scrapyard Neon" (docs/VISUAL_BIBLE_O75.md)
UiTheme.COLORS = table.freeze({
	BG_VOID = Color3.fromRGB(16, 19, 38),
	BG_DARK = Color3.fromRGB(24, 30, 56),
	BG_PANEL = Color3.fromRGB(28, 35, 64),
	BG_ELEVATED = Color3.fromRGB(38, 47, 84),
	BG_CARD = Color3.fromRGB(44, 54, 95),
	BG_GLASS = Color3.fromRGB(24, 30, 56),
	OCHRE = Color3.fromRGB(255, 176, 32),
	ACCENT_AMBER = Color3.fromRGB(255, 176, 32),
	ACCENT_GOLD = Color3.fromRGB(255, 210, 63),
	CYAN = Color3.fromRGB(30, 200, 255),
	ACCENT_CYAN = Color3.fromRGB(30, 200, 255),
	RED = Color3.fromRGB(255, 72, 62),
	ACCENT_DANGER = Color3.fromRGB(255, 72, 62),
	GREEN = Color3.fromRGB(67, 217, 89),
	ACCENT_SUCCESS = Color3.fromRGB(67, 217, 89),
	PURPLE = Color3.fromRGB(188, 104, 255),
	ACCENT_MAGENTA = Color3.fromRGB(188, 104, 255),
	TEXT_MAIN = Color3.fromRGB(255, 255, 255),
	TEXT_DIM = Color3.fromRGB(196, 206, 232),
	OUTLINE = Color3.fromRGB(14, 17, 30),
	-- Nutzer-Ja am 21.12.2026 (docs/ui-neubau/02_bibel/VORSCHLAG_NEUE_FARBEN.md)
	RARITY_COMMON = Color3.fromRGB(185, 194, 214),
	RARITY_SECRET = Color3.fromRGB(255, 92, 200),
	METAL_COPPER = Color3.fromRGB(217, 131, 58),
	METAL_BRASS = Color3.fromRGB(227, 176, 75),
	-- Studs-Stil (docs/ui-neubau/studs/TOKENS_ENTWURF.md, EIGENER_STIL.md Abschnitt 5), Welle 1 am 25.12.2026
	DONE = Color3.fromRGB(140, 151, 176),
	LOCKED = Color3.fromRGB(90, 95, 112),
	STEEL = Color3.fromRGB(138, 150, 174),
	STEEL_BLUE = Color3.fromRGB(75, 123, 200),
	INK = Color3.fromRGB(20, 16, 12),
	WINDOW_INNER = Color3.fromRGB(31, 37, 59),
	RARITY_RARE = Color3.fromRGB(77, 163, 255),
	RARITY_EPIC = Color3.fromRGB(188, 104, 255),
	RARITY_LEGENDARY = Color3.fromRGB(255, 210, 63),
	RARITY_MYTHIC = Color3.fromRGB(255, 77, 109),
})

-- Seltenheit = Farbe + Form + Wort (nie nur Farbe): Formnamen fuer die gezeichneten Marker
UiTheme.RARITY_SHAPES = table.freeze({
	COMMON = "circle",
	RARE = "diamond",
	EPIC = "hexagon",
	LEGENDARY = "gear8",
	MYTHIC = "sawblade12",
	SECRET = "keyhole_shield",
})

-- Studs-Stil: Fasen, Konturen, Schatten, Glanz, Raster (alle Werte in px bzw. Anteil)
UiTheme.EDGE = table.freeze({ WINDOW = 8, BUTTON = 6, BADGE = 4 })
UiTheme.OUTLINE_PX = table.freeze({ NORMAL = 3, BIG = 4 })
UiTheme.SHADOW = table.freeze({ OFFSET = 4, PRESSED = 1, TRANSPARENCY = 0.45 })
UiTheme.GLOSS = table.freeze({ HEIGHT = 0.22, TRANSPARENCY = 0.62 })
UiTheme.GRID = 8
UiTheme.GAP_MIN = 12
UiTheme.TAP_MIN = 44
UiTheme.FONT_STEPS = table.freeze({ 14, 16, 18, 22, 28, 36 })

UiTheme.RADII = table.freeze({
	SM = UDim.new(0, 8),
	MD = UDim.new(0, 12),
	LG = UDim.new(0, 14),
	PILL = UDim.new(1, 0),
})

UiTheme.STROKES = table.freeze({
	HAIRLINE = 1,
	PANEL = 1.5,
	ACCENT = 2,
})

local _lowGraphics = false

function UiTheme.setSfxVolume(mult: number): ()
	FeedbackController.setVolumeMultiplier(mult)
end

function UiTheme.getSfxVolume(): number
	return FeedbackController.getVolumeMultiplier()
end

function UiTheme.setLowGraphics(enabled: boolean): ()
	_lowGraphics = enabled
	Lighting.GlobalShadows = not enabled
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			desc.Enabled = not enabled
		end
	end
end

function UiTheme.isLowGraphics(): boolean
	return _lowGraphics
end

-- O75: dunkle 3D-Lippe am unteren Rand (Buttons, Kacheln, Kopfzeilen)
local function _addLip(target: GuiObject, fill: Color3, height: number): Frame
	local lip = Instance.new("Frame")
	lip.Name = "_Lip"
	lip.Size = UDim2.new(1, 0, 0, height)
	lip.Position = UDim2.new(0, 0, 1, -height)
	lip.BackgroundColor3 = fill:Lerp(Color3.new(0, 0, 0), 0.32)
	lip.BorderSizePixel = 0
	lip.ZIndex = target.ZIndex
	lip.Parent = target
	Instance.new("UICorner", lip).CornerRadius = UDim.new(0, height)
	return lip
end

-- O75: heller Text bekommt einen harten dunklen Rand, dunkler Text bleibt ohne
local function _outlineText(label: GuiObject, textColor: Color3): ()
	local luminance = 0.299 * textColor.R + 0.587 * textColor.G + 0.114 * textColor.B
	if luminance < 0.55 then
		return
	end
	local textStroke = Instance.new("UIStroke")
	textStroke.Name = "_TextOutline"
	textStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	textStroke.Color = UiTheme.COLORS.OUTLINE
	textStroke.Thickness = 1.6
	textStroke.Parent = label
end

function UiTheme.stylePanel(frame: GuiObject, accentColor: Color3?, radius: number?): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = frame

	local resolvedAccent = accentColor or Color3.fromRGB(62, 72, 90)

	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.OUTLINE
	stroke.Thickness = 3
	stroke.Transparency = 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = frame

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(238, 242, 248)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 194, 210)),
	})
	grad.Parent = frame

	-- Layered cyber-industrial inner bevel & subtle top highlight without colliding with child layouts
	local innerBevel = Instance.new("Frame")
	innerBevel.Name = "_CyberInnerBevel"
	innerBevel.Size = UDim2.new(1, -4, 1, -4)
	innerBevel.Position = UDim2.fromOffset(2, 2)
	innerBevel.BackgroundTransparency = 1
	innerBevel.ZIndex = frame.ZIndex
	innerBevel.Parent = frame

	local innerCorner = Instance.new("UICorner")
	innerCorner.CornerRadius = UDim.new(0, math.max(2, (radius or 10) - 2))
	innerCorner.Parent = innerBevel

	local innerStroke = Instance.new("UIStroke")
	innerStroke.Color = resolvedAccent
	innerStroke.Thickness = 2
	innerStroke.Transparency = 0.2
	innerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	innerStroke.Parent = innerBevel

	local bottomShadow = Instance.new("Frame")
	bottomShadow.Name = "_CyberBottomShadow"
	bottomShadow.Size = UDim2.new(1, -12, 0, 2)
	bottomShadow.Position = UDim2.new(0, 6, 1, -2)
	bottomShadow.BackgroundColor3 = Color3.fromRGB(4, 6, 10)
	bottomShadow.BackgroundTransparency = 0.45
	bottomShadow.BorderSizePixel = 0
	bottomShadow.ZIndex = frame.ZIndex
	bottomShadow.Parent = frame
end

-- Overhaul 72 (@phoxik.dev): Micro-Animations. Alle respektieren LowVfxMode / LowGraphics.
local ICON_JUMP_TILES: { [string]: boolean } = {
	NavTile_Shop = true,
	NavTile_Index = true,
	NavTile_Settings = true,
}

local function _microFxAllowed(): boolean
	if _lowGraphics then
		return false
	end
	local lp = Players.LocalPlayer
	return lp == nil
		or (lp:GetAttribute("LowVfxMode") ~= true and lp:GetAttribute("ReducedMotion") ~= true)
end

-- Hover-Lean/Tilt: +-2 Grad, Richtung deterministisch pro Button-Name
function UiTheme.addHoverLean(button: GuiButton): ()
	local baseRotation = button.Rotation
	local sum = 0
	for i = 1, #button.Name do
		sum += string.byte(button.Name, i)
	end
	local leanDeg = if sum % 2 == 0 then 2 else -2
	button.MouseEnter:Connect(function()
		-- breite Knoepfe sehen gekippt schief aus, nur kleine neigen sich
		if not _microFxAllowed() or button.AbsoluteSize.X > 220 then
			return
		end
		TweenService:Create(
			button,
			TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Rotation = baseRotation + leanDeg }
		):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(
			button,
			TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Rotation = baseRotation }
		):Play()
	end)
end

-- Icon-Jump: Glyph huepft beim Hover 4px nach oben (Shop/Index/Settings)
function UiTheme.addIconJump(trigger: GuiButton, icon: GuiObject): ()
	local rest = icon.Position
	trigger.MouseEnter:Connect(function()
		if not _microFxAllowed() then
			return
		end
		TweenService:Create(
			icon,
			TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Position = rest - UDim2.fromOffset(0, 4) }
		):Play()
	end)
	trigger.MouseLeave:Connect(function()
		TweenService:Create(
			icon,
			TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = rest }
		):Play()
	end)
end

-- Gleam-Sweep: weisser Glanzstreifen laeuft einmal ueber die Karte/den Button
function UiTheme.playGleamSweep(target: GuiObject): ()
	if not _microFxAllowed() or not target.Parent then
		return
	end
	local mask = target:FindFirstChild("GleamMask")
	if not mask then
		local newMask = Instance.new("Frame")
		newMask.Name = "GleamMask"
		newMask.Size = UDim2.fromScale(1, 1)
		newMask.BackgroundTransparency = 1
		newMask.ClipsDescendants = true
		newMask.Active = false
		newMask.ZIndex = target.ZIndex -- gleiche Ebene wie die Karte: Kinder (Text/Icons) liegen darueber
		newMask.Parent = target
		Instance.new("UICorner", newMask).CornerRadius = UiTheme.RADII.MD
		local streak = Instance.new("Frame")
		streak.Name = "Streak"
		streak.AnchorPoint = Vector2.new(0.5, 0.5)
		streak.Size = UDim2.fromScale(0.22, 1.6)
		streak.Position = UDim2.fromScale(-0.3, 0.5)
		streak.Rotation = 18
		streak.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		streak.BackgroundTransparency = 0.82
		streak.BorderSizePixel = 0
		streak.ZIndex = newMask.ZIndex
		streak.Parent = newMask
		mask = newMask
	end
	local streakFrame = (mask :: Instance):FindFirstChild("Streak") :: Frame?
	if not streakFrame then
		return
	end
	streakFrame.Position = UDim2.fromScale(-0.3, 0.5)
	TweenService:Create(
		streakFrame,
		TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ Position = UDim2.fromScale(1.3, 0.5) }
	):Play()
end

function UiTheme.addGleamOnHover(button: GuiButton): ()
	button.MouseEnter:Connect(function()
		UiTheme.playGleamSweep(button)
	end)
end

function UiTheme.addButtonJuice(button: TextButton): ()
	local uiScale = button:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Scale = 1
		uiScale.Parent = button
	end
	local scaleObj = uiScale :: UIScale

	local existingStroke = button:FindFirstChildOfClass("UIStroke")
	local baseStrokeTransparency = if existingStroke then existingStroke.Transparency else 0.25
	local baseStrokeThickness = if existingStroke then existingStroke.Thickness else 1.5
	local isHovering = false
	local isPressed = false
	-- breite Knoepfe wachsen weniger, sonst ragen sie aus ihrer Karte
	local function hoverScale(): number
		return if button.AbsoluteSize.X > 220 then 1.02 else 1.05
	end

	button.MouseEnter:Connect(function()
		isHovering = true
		-- am Touch-Schirm kommt "drueber" erst nach "gedrueckt": der Druck gewinnt
		if isPressed then
			return
		end
		TweenService:Create(
			scaleObj,
			TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = hoverScale() }
		):Play()
		if existingStroke then
			TweenService:Create(
				existingStroke,
				TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					Transparency = math.max(0, baseStrokeTransparency - 0.18),
					Thickness = baseStrokeThickness + 0.5,
				}
			):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		isHovering = false
		isPressed = false
		TweenService:Create(
			scaleObj,
			TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Scale = 1.0 }
		):Play()
		if existingStroke then
			TweenService:Create(
				existingStroke,
				TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					Transparency = baseStrokeTransparency,
					Thickness = baseStrokeThickness,
				}
			):Play()
		end
	end)
	button.MouseButton1Down:Connect(function()
		isPressed = true
		TweenService:Create(
			scaleObj,
			TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Scale = 0.93 }
		):Play()
	end)
	button.MouseButton1Up:Connect(function()
		isPressed = false
		local targetScale = if isHovering then hoverScale() else 1.0
		TweenService:Create(
			scaleObj,
			TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = targetScale }
		):Play()
	end)
	button.Activated:Connect(function()
		FeedbackController.playSfx("UI_CLICK")
	end)
	UiTheme.addHoverLean(button)
end

local _activeCounters: { [TextLabel]: number } = {}

function UiTheme.animateCounter(
	label: TextLabel,
	fromVal: number,
	toVal: number,
	formatter: (number) -> string,
	duration: number?
): ()
	local token = (_activeCounters[label] or 0) + 1
	_activeCounters[label] = token

	if math.abs(toVal - fromVal) < 0.01 then
		label.Text = formatter(toVal)
		return
	end

	local dur = math.max(0.08, duration or 0.35)
	local uiScale = label:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Scale = 1
		uiScale.Parent = label
	end
	local scaleObj = uiScale :: UIScale
	scaleObj.Scale = 1.08
	TweenService:Create(
		scaleObj,
		TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = 1.0 }
	):Play()

	task.spawn(function()
		local elapsed = 0
		while elapsed < dur do
			if _activeCounters[label] ~= token or not label.Parent then
				return
			end
			local alpha = math.clamp(elapsed / dur, 0, 1)
			local eased = 1 - (1 - alpha) ^ 3
			local current = fromVal + (toVal - fromVal) * eased
			label.Text = formatter(current)
			elapsed += task.wait()
		end
		if _activeCounters[label] == token and label.Parent then
			label.Text = formatter(toVal)
		end
	end)
end

-- flaches Handy: Fenster niedriger (dadurch weniger verkleinert), Knoepfe hoeher,
-- sonst sind sie fuer Kinderfinger zu klein (unter 48 Pixel)
function UiTheme.isSmallScreen(): boolean
	local cam = workspace.CurrentCamera
	if not cam then
		return false
	end
	-- beim Spielstart meldet die Kamera erst 1 x 1: kurz warten, sonst gilt jedes Handy als PC
	local started = os.clock()
	while cam.ViewportSize.Y <= 1 and os.clock() - started < 8 do
		task.wait()
	end
	return cam.ViewportSize.Y > 1 and cam.ViewportSize.Y < 500
end

function UiTheme.phoneSize(normal: number, phone: number): number
	return if UiTheme.isSmallScreen() then phone else normal
end

-- Handy hochkant (Beruehrung): eigener Platz, damit Figur, Stick und Sprungknopf frei bleiben
function UiTheme.isPortraitTouch(): boolean
	local cam = Workspace.CurrentCamera
	if not cam or UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
		return false
	end
	return cam.ViewportSize.Y > cam.ViewportSize.X
end

function UiTheme.placeByOrientation(target: GuiObject, portrait: UDim2): ()
	local normal = target.Position
	local function apply(): ()
		target.Position = if UiTheme.isPortraitTouch() then portrait else normal
	end
	apply()
	local cam = Workspace.CurrentCamera
	if cam then
		local conn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(apply)
		target.Destroying:Once(function()
			conn:Disconnect()
		end)
	end
end

function UiTheme.computeResponsiveModalScale(
	targetW: number,
	targetH: number,
	viewportSize: Vector2
): number
	return math.clamp(
		math.min(
			(viewportSize.X - 32) / math.max(1, targetW),
			(viewportSize.Y - 28) / math.max(1, targetH)
		),
		0.52,
		-- am grossen Bildschirm duerfen Fenster wachsen, sonst wirken sie winzig
		math.clamp(viewportSize.Y / 760, 1, 1.45)
	)
end

-- O76 D: blaues Fenster mit hellem Rand, Streifen im Kopf und rundem Zeichen.
local KIT_GLYPHS: { [string]: string } = {
	OPTIONEN = "",
	SHOP = "",
	MEHR = "",
	AUFGABEN = "",
	GESCHENK = "",
	SAMMLUNG = "",
	SKILLS = "",
	STIL = "",
	DROHNEN = "",
}

local KIT_ICONS: { [string]: string } = {
	OPTIONEN = "Gear",
	SHOP = "CarryCapacity",
	MEHR = "More",
	AUFGABEN = "Quests",
	GESCHENK = "Daily",
	SAMMLUNG = "Index",
	BUCH = "Index",
	SKILLS = "Skills",
	STIL = "Style",
	DROHNEN = "Drone",
	TALENTE = "Skills",
	WERKSTATT = "Gear",
	KARTE = "Map",
	POKALE = "Trophy",
	STARTERPAKET = "Daily",
	["TAUSCH & TEAM"] = "Invite",
	["PASS & SCHMIEDE"] = "Gear",
}

local function _kitFrame(
	root: Frame,
	header: Frame,
	titleLbl: TextLabel,
	title: string,
	accent: Color3
): ()
	root.BackgroundColor3 = Color3.fromRGB(38, 108, 188)

	local rim = Instance.new("Frame")
	rim.Name = "KitRim"
	rim.BackgroundTransparency = 1
	rim.Position = UDim2.fromOffset(5, 5)
	rim.Size = UDim2.new(1, -10, 1, -10)
	rim.ZIndex = 31
	rim.Parent = root
	Instance.new("UICorner", rim).CornerRadius = UDim.new(0, 12)
	local rimStroke = Instance.new("UIStroke")
	rimStroke.Color = Color3.fromRGB(196, 206, 232)
	rimStroke.Thickness = 7
	rimStroke.Parent = rim

	-- Nieten (Kupfer) in den vier Ecken
	for _, corner in ipairs({
		Vector2.new(0, 0),
		Vector2.new(1, 0),
		Vector2.new(0, 1),
		Vector2.new(1, 1),
	}) do
		local rivet = Instance.new("Frame")
		rivet.Name = "KitRivet"
		rivet.AnchorPoint = Vector2.new(0.5, 0.5)
		rivet.Size = UDim2.fromOffset(12, 12)
		rivet.Position = UDim2.new(
			corner.X,
			if corner.X == 0 then 11 else -11,
			corner.Y,
			if corner.Y == 0 then 11 else -11
		)
		rivet.BackgroundColor3 = Color3.fromRGB(217, 131, 58)
		rivet.BorderSizePixel = 0
		rivet.ZIndex = 34
		rivet.Parent = root
		Instance.new("UICorner", rivet).CornerRadius = UDim.new(1, 0)
		local rivetStroke = Instance.new("UIStroke")
		rivetStroke.Color = UiTheme.COLORS.OUTLINE
		rivetStroke.Thickness = 1.5
		rivetStroke.Parent = rivet
		local shine = Instance.new("Frame")
		shine.Size = UDim2.fromOffset(4, 4)
		shine.Position = UDim2.fromOffset(2, 2)
		shine.BackgroundColor3 = Color3.fromRGB(255, 232, 190)
		shine.BorderSizePixel = 0
		shine.ZIndex = 35
		shine.Parent = rivet
		Instance.new("UICorner", shine).CornerRadius = UDim.new(1, 0)
	end

	header.BackgroundColor3 = accent:Lerp(Color3.new(0, 0, 0), 0.08)
	-- Lesbarkeit: weisser Titel nur, wenn er auf dem Band >= 4.5:1 erreicht, sonst dunkler Titel
	do
		local function lin(c: number): number
			return if c <= 0.03928 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
		end
		local band = header.BackgroundColor3
		local lum = 0.2126 * lin(band.R) + 0.7152 * lin(band.G) + 0.0722 * lin(band.B)
		if 1.05 / (lum + 0.05) < 4.5 then
			titleLbl.TextColor3 = UiTheme.COLORS.OUTLINE
			local ring = titleLbl:FindFirstChild("_TextOutline")
			if ring then
				ring:Destroy()
			end
		end
	end
	header.Position = UDim2.fromOffset(6, 6)
	header.Size = UDim2.new(1, -12, 0, 48)

	local stripes = Instance.new("Frame")
	stripes.Name = "KitStripes"
	stripes.BackgroundColor3 = Color3.new(1, 1, 1)
	stripes.BorderSizePixel = 0
	stripes.Size = UDim2.fromScale(1, 1)
	stripes.ZIndex = 32
	stripes.Parent = header
	Instance.new("UICorner", stripes).CornerRadius = UiTheme.RADII.LG
	local points = {}
	for i = 0, 3 do
		local start = i / 4
		table.insert(points, NumberSequenceKeypoint.new(start, 0.8))
		table.insert(points, NumberSequenceKeypoint.new(start + 0.12, 0.8))
		table.insert(points, NumberSequenceKeypoint.new(start + 0.121, 1))
		table.insert(points, NumberSequenceKeypoint.new(if i == 3 then 1 else start + 0.249, 1))
	end
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 20
	gradient.Transparency = NumberSequence.new(points)
	gradient.Parent = stripes

	local badge = Instance.new("TextLabel")
	badge.Name = "KitBadge"
	badge.Size = UDim2.fromOffset(40, 40)
	badge.Position = UDim2.fromOffset(6, 4)
	badge.BackgroundColor3 = Color3.fromRGB(255, 196, 46)
	badge.Font = Enum.Font.GothamBlack
	badge.Text = KIT_GLYPHS[title] or ""
	badge.TextSize = 24
	badge.TextColor3 = Color3.new(1, 1, 1)
	badge.TextStrokeTransparency = 0.3
	badge.ZIndex = 33
	badge.Parent = header
	Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
	local badgeStroke = Instance.new("UIStroke")
	badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	badgeStroke.Color = UiTheme.COLORS.OUTLINE
	badgeStroke.Thickness = 3
	badgeStroke.Parent = badge
	if ShopIcons.draw(badge, KIT_ICONS[title] or "", 0) then
		-- Bild statt Schriftzeichen, auf hellem Grund
		badge.Text = ""
		badge.BackgroundColor3 = Color3.new(1, 1, 1)
		local icon = badge:FindFirstChild("Icon") :: Frame
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		Instance.new("UIScale", icon).Scale = 0.6
	end

	titleLbl.Position = UDim2.fromOffset(56, 0)
	titleLbl.Size = UDim2.new(1, -120, 1, 0)
end

-- Solange ein Fenster offen ist, liegen Joystick und Sprungknopf nicht darueber
local _openWindows: { [Instance]: boolean } = {}
-- je Fenster sein Schliesser, damit nie zwei Fenster uebereinander liegen (auch ueber ScreenGuis hinweg)
local _closers: { [Instance]: () -> () } = {}

function UiTheme.closeAllWindows(except: Instance?): ()
	for window, close in _closers do
		if window ~= except then
			close()
		end
	end
end

local function _trackOpenWindow(window: Instance, open: boolean): ()
	_openWindows[window] = if open then true else nil
	GuiService.TouchControlsEnabled = next(_openWindows) == nil
	local lp = Players.LocalPlayer
	if lp then
		lp:SetAttribute("UiWindowOpen", next(_openWindows) ~= nil)
	end
end

function UiTheme.isWindowOpen(): boolean
	return next(_openWindows) ~= nil
end

-- Ebene fuer Oeffnen-Knoepfe am Rand: unter dem Haupt-HUD, damit sie nie auf einem offenen
-- Fenster liegen
-- Neue Spieler sehen am Anfang weniger: der Knopf erscheint nach dem ersten besiegten Titan
-- (leaderstats "Titans"). Fehlt die Zahl, erscheint er nach 12 Sekunden trotzdem.
function UiTheme.revealAfterFirstTitan(button: GuiObject): ()
	local player = game:GetService("Players").LocalPlayer
	button.Visible = false
	local done = false
	local function show(): ()
		done = true
		button.Visible = true
	end
	local function watch(stat: Instance): ()
		if not stat:IsA("IntValue") then
			return
		end
		local function check(): ()
			if not done and stat.Value > 0 then
				show()
			end
		end
		check()
		stat:GetPropertyChangedSignal("Value"):Connect(check)
	end
	local function look(): ()
		local board = player:FindFirstChild("leaderstats")
		local stat = board and board:FindFirstChild("Titans")
		if stat then
			watch(stat)
		end
	end
	look()
	player.ChildAdded:Connect(function(child: Instance)
		if child.Name == "leaderstats" then
			child.ChildAdded:Connect(function(stat: Instance)
				if stat.Name == "Titans" then
					watch(stat)
				end
			end)
			look()
		end
	end)
	task.delay(12, function()
		if
			not done
			and not (
				player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Titans")
			)
		then
			show()
		end
	end)
end

function UiTheme.sideLayer(name: string): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -2
	gui.IgnoreGuiInset = true
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

-- UiKit haengt hier die Bild-Haut fuer Fenster ein (Titelband, Schliessen-Knopf); UiKit braucht UiTheme,
-- darum kann UiTheme UiKit nicht selbst laden
local _shellSkinner: ((root: Frame, header: Frame, closeBtn: TextButton, accent: Color3) -> ())? =
	nil
function UiTheme.setShellSkinner(skinner: (
	root: Frame,
	header: Frame,
	closeBtn: TextButton,
	accent: Color3
) -> ()): ()
	_shellSkinner = skinner
end

-- Am Handy schrumpft das Fenster (UIScale < 1): Schrift unter 14 Pixel auf dem Schirm wird
-- angehoben, hoechstens um ein Drittel, damit nichts aus den Feldern laeuft.
local function _screenScale(gui: Instance): number
	local scale = 1
	local node: Instance? = gui
	while node and not node:IsA("PlayerGui") do
		for _, child in node:GetChildren() do
			if child:IsA("UIScale") then
				scale *= (child :: UIScale).Scale
			end
		end
		node = node.Parent
	end
	return scale
end

local function _enforceMinText(root: Instance, fallbackScale: number): ()
	for _, d in root:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and not d.TextScaled then
			local base = d:GetAttribute("BaseTS")
			if type(base) ~= "number" then
				base = d.TextSize
				d:SetAttribute("BaseTS", base)
			end
			local size = base :: number
			local scale = if d:IsDescendantOf(game) then _screenScale(d) else fallbackScale
			if size * scale < 14 then
				size = math.min(math.ceil(14 / scale), math.ceil(size * 1.35))
			end
			d.TextSize = size
		end
	end
end

function UiTheme.createModalShell(
	parent: Instance,
	title: string,
	accent: Color3,
	size: UDim2?
): ModalHandle
	local backdrop = Instance.new("Frame")
	backdrop.Name = title .. "_Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(6, 8, 12)
	backdrop.BackgroundTransparency = 0.4
	backdrop.Visible = false
	backdrop.ZIndex = 30
	backdrop.Parent = parent

	local root = Instance.new("Frame")
	root.Size = size or UDim2.fromOffset(720, 470)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundColor3 = UiTheme.COLORS.BG_DARK
	root.ZIndex = 31
	root.Parent = backdrop
	UiTheme.stylePanel(root, accent, 14)

	local modalScale = Instance.new("UIScale")
	modalScale.Scale = 0.92
	modalScale.Parent = root

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 50)
	header.BackgroundColor3 = accent:Lerp(Color3.new(0, 0, 0), 0.12)
	header.ZIndex = 32
	header.Parent = root
	Instance.new("UICorner", header).CornerRadius = UiTheme.RADII.LG

	_addLip(header, accent, 6)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -64, 1, 0)
	titleLbl.Position = UDim2.fromOffset(18, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Text = title
	titleLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	titleLbl.TextSize = 24
	titleLbl.Font = Enum.Font.FredokaOne
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.ZIndex = 33
	titleLbl.Parent = header
	_outlineText(titleLbl, UiTheme.COLORS.TEXT_MAIN)

	local closeBtn = Instance.new("TextButton")
	-- 60: auch auf kleinen Handys (Fenster auf 81 % verkleinert) noch 48 Pixel; nach unten
	-- in den freien Streifen, damit nichts ueber den Rahmen ragt
	closeBtn.Size = UDim2.fromOffset(60, 60)
	closeBtn.Position = UDim2.new(1, -62, 0, -9)
	closeBtn.BackgroundColor3 = UiTheme.COLORS.ACCENT_DANGER
	closeBtn.Text = ""
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextSize = 16
	closeBtn.Font = Enum.Font.GothamBlack
	closeBtn.ZIndex = 33
	closeBtn.Parent = header
	Instance.new("UICorner", closeBtn).CornerRadius = UiTheme.RADII.SM
	local closeStroke = Instance.new("UIStroke")
	closeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	closeStroke.Color = UiTheme.COLORS.OUTLINE
	closeStroke.Thickness = 2.5
	closeStroke.Parent = closeBtn
	_addLip(closeBtn, UiTheme.COLORS.ACCENT_DANGER, 4)
	_outlineText(closeBtn, closeBtn.TextColor3)
	-- gezeichnetes Kreuz statt Buchstabe (zwei gedrehte Balken)
	for _, rot in ipairs({ 45, -45 }) do
		local bar = Instance.new("Frame")
		bar.Name = "_CrossBar"
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.46)
		bar.Size = UDim2.new(0.62, 0, 0, 8)
		bar.Rotation = rot
		bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		bar.BorderSizePixel = 0
		bar.ZIndex = 34
		bar.Parent = closeBtn
		Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 4)
		local barStroke = Instance.new("UIStroke")
		barStroke.Color = UiTheme.COLORS.OUTLINE
		barStroke.Thickness = 1.5
		barStroke.Parent = bar
	end
	UiTheme.addButtonJuice(closeBtn)

	if FeatureFlags.NEW_UI_KIT then
		_kitFrame(root, header, titleLbl, title, accent)
	end
	if _shellSkinner then
		_shellSkinner(root, header, closeBtn, accent)
	end

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -24, 1, -66)
	body.Position = UDim2.fromOffset(12, 58)
	body.BackgroundTransparency = 1
	body.ZIndex = 32
	body.Parent = root

	local function computeTargetScale(): number
		local cam = workspace.CurrentCamera
		local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
		-- flache Handys: unter die Roblox-Leiste (58 px) ruecken, sonst liegen ihre Knoepfe auf dem Titel
		local low = vp.Y < 500
		local usable = if low then Vector2.new(vp.X, vp.Y - 34) else vp
		-- das HUD verkleinert die ganze Oberflaeche auf Handys zusaetzlich; sonst wird das Fenster doppelt kleiner
		local gui = root:FindFirstAncestorWhichIsA("ScreenGui")
		local guiScale = if gui then gui:FindFirstChildOfClass("UIScale") else nil
		local outer = if guiScale then math.max(0.5, guiScale.Scale) else 1
		root.Position = UDim2.new(0.5, 0, 0.5, if low then math.round(28 / outer) else 0)
		return UiTheme.computeResponsiveModalScale(root.Size.X.Offset, root.Size.Y.Offset, usable)
			/ outer
	end

	local viewportConn: RBXScriptConnection? = nil
	local function bindViewport(): ()
		if viewportConn then
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		viewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if backdrop.Visible then
				modalScale.Scale = computeTargetScale()
			end
		end)
	end
	backdrop.Destroying:Once(function()
		if viewportConn then
			viewportConn:Disconnect()
			viewportConn = nil
		end
	end)

	backdrop:GetPropertyChangedSignal("Visible"):Connect(function()
		_trackOpenWindow(backdrop, backdrop.Visible)
	end)
	backdrop.Destroying:Once(function()
		_trackOpenWindow(backdrop, false)
	end)

	local modalToken = 0
	local function setVisible(visible: boolean): ()
		modalToken += 1
		local myToken = modalToken
		if visible then
			UiTheme.closeAllWindows(backdrop)
			-- mit Controller braucht das Fenster eine sichtbare Auswahl (Inhalt entsteht erst nach dem Oeffnen)
			task.delay(0.15, function()
				if
					modalToken == myToken
					and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
				then
					GuiService:Select(root)
				end
			end)
			backdrop.BackgroundTransparency = 1
			backdrop.Visible = true
			bindViewport()
			local targetScale = computeTargetScale()
			local lp = Players.LocalPlayer
			if
				lp
				and (
					lp:GetAttribute("ReducedMotion") == true
					or lp:GetAttribute("LowVfxMode") == true
				)
			then
				-- ohne Huepfen: Fenster steht sofort
				_enforceMinText(root, targetScale)
				modalScale.Scale = targetScale
				backdrop.BackgroundTransparency = 0.4
				return
			end
			_enforceMinText(root, targetScale * (_screenScale(backdrop.Parent :: Instance)))
			-- Inhalt, der erst nach dem Oeffnen entsteht (Listen, Preise), bekommt die Regel danach
			task.delay(0.5, function()
				if modalToken == myToken and backdrop.Visible then
					-- echter Massstab auf dem Schirm (Fenster-Skalierung mal HUD-Skalierung)
					_enforceMinText(root, _screenScale(root))
				end
			end)
			modalScale.Scale = targetScale * 0.88
			TweenService:Create(
				backdrop,
				TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					BackgroundTransparency = 0.4,
				}
			):Play()
			TweenService:Create(
				modalScale,
				TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					Scale = targetScale,
				}
			):Play()
		else
			if not backdrop.Visible then
				return
			end
			local selected = GuiService.SelectedObject
			if selected and selected:IsDescendantOf(root) then
				GuiService.SelectedObject = nil
			end
			TweenService
				:Create(
					backdrop,
					TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{
						BackgroundTransparency = 1,
					}
				)
				:Play()
			local closeTween = TweenService:Create(
				modalScale,
				TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{
					Scale = computeTargetScale() * 0.9,
				}
			)
			closeTween:Play()
			closeTween.Completed:Once(function()
				if modalToken == myToken then
					backdrop.Visible = false
					modalScale.Scale = computeTargetScale()
				end
			end)
		end
	end

	_closers[backdrop] = function()
		setVisible(false)
	end
	backdrop.Destroying:Once(function()
		_closers[backdrop] = nil
	end)

	closeBtn.Activated:Connect(function()
		setVisible(false)
	end)

	-- neben das Fenster tippen schliesst es
	backdrop.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local from, extent = root.AbsolutePosition, root.AbsoluteSize
		local at = input.Position
		if
			at.X < from.X
			or at.Y < from.Y
			or at.X > from.X + extent.X
			or at.Y > from.Y + extent.Y
		then
			FeedbackController.playSfx("UI_CLICK")
			setVisible(false)
		end
	end)

	local backKey = UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.ButtonB and backdrop.Visible then
			FeedbackController.playSfx("UI_CLICK")
			setVisible(false)
		end
	end)
	backdrop.Destroying:Once(function()
		backKey:Disconnect()
	end)

	return {
		backdrop = backdrop,
		root = root,
		body = body,
		header = header,
		title = titleLbl,
		closeBtn = closeBtn,
		setVisible = setVisible,
		isVisible = function(): boolean
			return backdrop.Visible
		end,
	}
end

function UiTheme.create3DPreview(parent: Instance, color: Color3, shapeKind: string): ViewportFrame
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromOffset(64, 64)
	vp.BackgroundColor3 = Color3.fromRGB(14, 17, 22)
	vp.Ambient = Color3.fromRGB(180, 190, 210)
	vp.LightColor = Color3.fromRGB(255, 245, 230)
	vp.LightDirection = Vector3.new(-1, -1, -1)
	vp.Parent = parent
	Instance.new("UICorner", vp).CornerRadius = UDim.new(0, 8)

	local world = Instance.new("WorldModel")
	world.Parent = vp

	local part = Instance.new("Part")
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Anchored = true
	if shapeKind == "Tool" then
		part.Size = Vector3.new(0.8, 0.9, 2.4)
		part.Material = Enum.Material.Metal
	elseif shapeKind == "Turret" then
		part.Size = Vector3.new(1.5, 1.5, 1.8)
		part.Material = Enum.Material.Metal
	elseif shapeKind == "Core" then
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1.8, 1.8, 1.8)
	else
		part.Size = Vector3.new(1.7, 1.3, 1.7)
	end
	part.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0.3, 0.6, 0)
	part.Parent = world

	local cam = Instance.new("Camera")
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 1.3, 3.6), Vector3.new(0, 0, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam

	local angle = 0
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt: number)
		if not vp.Parent then
			conn:Disconnect()
			return
		end
		if vp.Visible then
			angle += dt * 1.3
			part.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0.25, angle, 0)
		end
	end)

	return vp
end

export type NavTileHandle = {
	button: TextButton,
	badge: Frame,
	badgeLabel: TextLabel,
	setBadge: (count: number) -> (),
}

function UiTheme.createNavTile(
	parent: Instance,
	name: string,
	glyph: string,
	label: string,
	accent: Color3,
	layoutOrder: number
): NavTileHandle
	local tile = Instance.new("TextButton")
	tile.Name = name
	tile.Size = UDim2.fromOffset(88, 42)
	tile.BackgroundColor3 = accent:Lerp(Color3.new(0, 0, 0), 0.12)
	tile.BackgroundTransparency = 0
	tile.AutoButtonColor = false
	tile.Text = ""
	tile.LayoutOrder = layoutOrder
	tile.ZIndex = 12
	tile.Parent = parent
	Instance.new("UICorner", tile).CornerRadius = UiTheme.RADII.MD

	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = UiTheme.COLORS.OUTLINE
	stroke.Thickness = 2.5
	stroke.Parent = tile

	_addLip(tile, accent, 4)

	local iconLbl = Instance.new("TextLabel")
	iconLbl.Name = "Glyph"
	iconLbl.Size = UDim2.new(1, 0, 0, 18)
	iconLbl.Position = UDim2.fromOffset(0, 4)
	iconLbl.BackgroundTransparency = 1
	iconLbl.Text = glyph
	iconLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	iconLbl.Font = Enum.Font.FredokaOne
	iconLbl.TextSize = 17
	iconLbl.ZIndex = 13
	iconLbl.Parent = tile
	-- gezeichnetes Symbol statt Schriftzeichen (Name des Knopfes ohne "NavTile_")
	local iconId = string.gsub(name, "^NavTile_", "")
	local holder = Instance.new("Frame")
	holder.Name = "IconHolder"
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.new(0.5, 0, 0, 2)
	holder.Size = UDim2.fromOffset(60, 56)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 13
	Instance.new("UIScale", holder).Scale = 0.3
	holder.Parent = tile
	ShopIcons.draw(holder, if iconId == "Social" then "Invite" else iconId, 0)

	local textLbl = Instance.new("TextLabel")
	textLbl.Name = "Label"
	textLbl.Size = UDim2.new(1, -6, 0, 16)
	textLbl.Position = UDim2.fromOffset(3, 22)
	textLbl.BackgroundTransparency = 1
	textLbl.Text = label
	textLbl.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	textLbl.Font = Enum.Font.FredokaOne
	textLbl.TextSize = 12
	textLbl.TextTruncate = Enum.TextTruncate.AtEnd
	textLbl.ZIndex = 13
	textLbl.Parent = tile
	_outlineText(iconLbl, UiTheme.COLORS.TEXT_MAIN)
	_outlineText(textLbl, UiTheme.COLORS.TEXT_MAIN)

	local badge = Instance.new("Frame")
	badge.Name = "Badge"
	badge.Size = UDim2.fromOffset(16, 16)
	badge.Position = UDim2.new(1, -14, 0, -2)
	badge.BackgroundColor3 = UiTheme.COLORS.ACCENT_DANGER
	badge.Visible = false
	badge.ZIndex = 15
	badge.Parent = tile
	Instance.new("UICorner", badge).CornerRadius = UiTheme.RADII.PILL

	local badgeLbl = Instance.new("TextLabel")
	badgeLbl.Size = UDim2.fromScale(1, 1)
	badgeLbl.BackgroundTransparency = 1
	badgeLbl.Text = "!"
	badgeLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	badgeLbl.Font = Enum.Font.GothamBlack
	badgeLbl.TextSize = 10
	badgeLbl.ZIndex = 16
	badgeLbl.Parent = badge

	UiTheme.addButtonJuice(tile)
	UiTheme.addGleamOnHover(tile)
	if ICON_JUMP_TILES[name] then
		UiTheme.addIconJump(tile, iconLbl)
	end

	local function setBadge(count: number): ()
		if count > 0 then
			badge.Visible = true
			badgeLbl.Text = if count > 9 then "9+" else tostring(count)
		else
			badge.Visible = false
		end
	end

	return {
		button = tile,
		badge = badge,
		badgeLabel = badgeLbl,
		setBadge = setBadge,
	}
end

function UiTheme.createTacticalButton(
	parent: Instance,
	name: string,
	text: string,
	bgColor: Color3,
	textColor: Color3,
	size: UDim2,
	accentBorder: Color3?
): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = size
	btn.BackgroundColor3 = bgColor
	btn.AutoButtonColor = false
	btn.Text = text
	btn.TextColor3 = textColor
	btn.Font = Enum.Font.FredokaOne
	btn.TextSize = 15
	btn.TextTruncate = Enum.TextTruncate.AtEnd
	btn.ZIndex = 14
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UiTheme.RADII.MD

	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = UiTheme.COLORS.OUTLINE
	stroke.Thickness = 2.5
	stroke.Transparency = 0
	stroke.Parent = btn

	_addLip(btn, accentBorder or bgColor, 4)
	_outlineText(btn, textColor)

	UiTheme.addButtonJuice(btn)
	UiTheme.addGleamOnHover(btn)
	return btn
end

function UiTheme.createRarityCard(
	parent: Instance,
	name: string,
	rarityColor: Color3,
	size: UDim2?
): Frame
	local card = Instance.new("Frame")
	card.Name = name
	card.Size = size or UDim2.new(1, 0, 0, 74)
	card.BackgroundColor3 = UiTheme.COLORS.BG_CARD
	card.BackgroundTransparency = 0.05
	card.ZIndex = 34
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UiTheme.RADII.MD

	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.OUTLINE
	stroke.Thickness = 2.5
	stroke.Transparency = 0
	stroke.Parent = card

	local leftBar = Instance.new("Frame")
	leftBar.Name = "RarityStrip"
	leftBar.Size = UDim2.new(0, 7, 1, -12)
	leftBar.Position = UDim2.fromOffset(0, 6)
	leftBar.BackgroundColor3 = rarityColor
	leftBar.BorderSizePixel = 0
	leftBar.ZIndex = 35
	leftBar.Parent = card
	Instance.new("UICorner", leftBar).CornerRadius = UiTheme.RADII.SM

	task.delay(0.2, function()
		if card.Parent then
			UiTheme.playGleamSweep(card)
		end
	end)

	return card
end

return UiTheme
