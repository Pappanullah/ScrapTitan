--!strict
-- O83: Lebendige Zonen-Atmosphaere — kompakte Studs-Zonen-Titelkarte (echtes PNG-Icon,
-- lokalisierter Name + Loot-Faktor) + genau 1 leichtgewichtiger Client-Ambient-Emitter
-- passend zur aktiven Zone. Respektiert ReducedMotion & LowVfxMode.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local WorldConfig = require(Shared:WaitForChild("config"):WaitForChild("WorldConfig"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local Ui = script.Parent.Parent:WaitForChild("ui")
local UiTheme = require(Ui:WaitForChild("UiTheme"))
local StudsUiKit = require(Ui:WaitForChild("hud"):WaitForChild("StudsUiKit"))

local ZoneAtmosphereController = {}

local POLL_INTERVAL = 0.35
local SHOW_SECONDS = 2.2
local ZONE_RADIUS = 135
local HARBOR_Z = -340

type ZoneStyle = {
	id: string,
	name: string,
	icon: string,
	accent: Color3,
	mult: number,
	particleColor: Color3,
	particleRate: number,
	particleSpeed: number,
	particleDir: Enum.NormalId,
}

local ZONE_ICON: { [string]: string } = {
	Home = "icon_vip_crown",
	Harbor = "icon_zone_harbor",
	GearDesert = "icon_zone_desert",
	AcidSwamp = "icon_zone_swamp",
	IceFactory = "icon_zone_ice",
	LavaForge = "icon_zone_lava",
	SkyArchipelago = "icon_zone_sky",
	AbyssWreck = "icon_zone_abyss",
	NeonRuins = "icon_zone_neon",
	ReactorCore = "icon_zone_reactor",
	SecretIsles = "icon_zone_secret",
}

local _initialized = false
local _trove: Trove.Trove? = nil
local _lastZoneId = ""
local _bannerToken = 0

local function _buildStyle(id: string, name: string, accent: Color3, mult: number): ZoneStyle
	local dir = if id == "IceFactory"
		then Enum.NormalId.Bottom
		elseif id == "LavaForge" or id == "AcidSwamp" or id == "AbyssWreck" then Enum.NormalId.Top
		else Enum.NormalId.Right
	return {
		id = id,
		name = name,
		icon = ZONE_ICON[id] or "icon_map",
		accent = accent,
		mult = mult,
		particleColor = accent,
		particleRate = if id == "Home" then 3 else 7,
		particleSpeed = if id == "IceFactory" then 3.2 elseif id == "LavaForge" then 2.6 else 1.8,
		particleDir = dir,
	}
end

local function _resolveZone(pos: Vector3): ZoneStyle
	for _, z in WorldConfig.ZONES do
		if
			z.center
			and (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(z.center.X, 0, z.center.Z)).Magnitude
				< ZONE_RADIUS
		then
			return _buildStyle(z.id, z.name, z.accent, z.cashMult)
		end
	end
	if pos.Z < HARBOR_Z then
		return _buildStyle("Harbor", "Schrotthafen", Color3.fromRGB(255, 176, 32), 1.0)
	end
	return _buildStyle("Home", "Heimatinsel", Color3.fromRGB(90, 200, 255), 1.0)
end

function ZoneAtmosphereController.init(): ()
	if _initialized then
		return
	end
	_initialized = true
	local trove = Trove.new()
	_trove = trove

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "ZoneAtmosphereGui"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 22
	gui.IgnoreGuiInset = false
	gui.Parent = playerGui
	trove:Add(gui)

	local phone = UiTheme.isSmallScreen()
	local bannerW = if phone then 250 else 330
	local bannerH = if phone then 44 else 52
	local showY = if phone then 52 else 72
	local hideY = -70

	local card = Instance.new("Frame")
	card.Name = "ZoneTitleCard"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, hideY)
	card.Size = UDim2.fromOffset(bannerW, bannerH)
	card.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	card.BorderSizePixel = 0
	card.Visible = false
	card.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = UiTheme.COLORS.ACCENT_CYAN
	stroke.Parent = card

	StudsUiKit.applyStudBackdrop(card, 0.88, 22)

	local iconHolder = Instance.new("Frame")
	iconHolder.Name = "ZoneIconHolder"
	iconHolder.AnchorPoint = Vector2.new(0, 0.5)
	iconHolder.Position = UDim2.new(0, 10, 0.5, 0)
	iconHolder.Size = UDim2.fromOffset(bannerH - 12, bannerH - 12)
	iconHolder.BackgroundTransparency = 1
	iconHolder.Parent = card

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "ZoneTitle"
	titleLabel.BackgroundTransparency = 1
	titleLabel.Position = UDim2.fromOffset(bannerH + 8, 4)
	titleLabel.Size = UDim2.new(1, -(bannerH + 18), 0.54, 0)
	titleLabel.Font = Enum.Font.FredokaOne
	titleLabel.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextScaled = true
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	titleLabel.Text = ""
	titleLabel.Parent = card

	local titleStroke = Instance.new("UIStroke")
	titleStroke.Thickness = 1.8
	titleStroke.Color = UiTheme.COLORS.OUTLINE
	titleStroke.Parent = titleLabel

	local subLabel = Instance.new("TextLabel")
	subLabel.Name = "ZoneSubtitle"
	subLabel.BackgroundTransparency = 1
	subLabel.Position = UDim2.new(0, bannerH + 8, 0.56, 0)
	subLabel.Size = UDim2.new(1, -(bannerH + 18), 0.36, 0)
	subLabel.Font = Enum.Font.GothamBlack
	subLabel.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
	subLabel.TextXAlignment = Enum.TextXAlignment.Left
	subLabel.TextScaled = true
	subLabel.TextTruncate = Enum.TextTruncate.AtEnd
	subLabel.Text = ""
	subLabel.Parent = card

	-- Genau 1 leichtgewichtiger Client-Ambient-Partikel-Emitter
	local ambientPart = Instance.new("Part")
	ambientPart.Name = "ClientZoneAmbient"
	ambientPart.Size = Vector3.new(44, 18, 44)
	ambientPart.Transparency = 1
	ambientPart.Anchored = true
	ambientPart.CanCollide = false
	ambientPart.CanQuery = false
	ambientPart.CanTouch = false
	ambientPart.CastShadow = false
	ambientPart.Parent = Workspace
	trove:Add(ambientPart)

	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "ZoneAmbientParticles"
	emitter.Rate = 4
	emitter.Lifetime = NumberRange.new(2.2, 4.0)
	emitter.Speed = NumberRange.new(1.2, 2.6)
	emitter.SpreadAngle = Vector2.new(180, 35)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.25, 0.32),
		NumberSequenceKeypoint.new(0.75, 0.24),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.LightEmission = 0.7
	emitter.Enabled = false
	emitter.Parent = ambientPart

	local currentIcon: Instance? = nil

	local function showBanner(style: ZoneStyle): ()
		_bannerToken += 1
		local token = _bannerToken
		if currentIcon then
			currentIcon:Destroy()
			currentIcon = nil
		end
		currentIcon = StudsUiKit.createIcon(
			iconHolder,
			style.icon,
			UDim2.fromScale(1, 1),
			UDim2.fromScale(0, 0),
			Vector2.new(0, 0)
		)
		stroke.Color = style.accent
		titleLabel.Text = string.upper(style.name)
		subLabel.Text = if style.mult > 1.01
			then string.format("%.1fx LOOT", style.mult)
			else "1.0x LOOT"
		card.Visible = true
		local reduced = player:GetAttribute("ReducedMotion") == true
		if reduced then
			card.Position = UDim2.new(0.5, 0, 0, showY)
		else
			card.Position = UDim2.new(0.5, 0, 0, hideY)
			TweenService:Create(
				card,
				TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Position = UDim2.new(0.5, 0, 0, showY) }
			):Play()
		end
		task.delay(SHOW_SECONDS, function()
			if token ~= _bannerToken then
				return
			end
			if player:GetAttribute("ReducedMotion") == true then
				card.Visible = false
			else
				local out = TweenService:Create(
					card,
					TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Position = UDim2.new(0.5, 0, 0, hideY) }
				)
				out:Play()
				out.Completed:Once(function()
					if token == _bannerToken then
						card.Visible = false
					end
				end)
			end
		end)
	end

	task.spawn(function()
		while gui.Parent do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				ambientPart.Position = root.Position + Vector3.new(0, 10, 0)
				local style = _resolveZone(root.Position)
				local lowVfx = player:GetAttribute("LowVfxMode") == true
				emitter.Enabled = not lowVfx
				if style.id ~= _lastZoneId then
					local hadPrevious = _lastZoneId ~= ""
					_lastZoneId = style.id
					emitter.Color = ColorSequence.new(style.particleColor)
					emitter.Rate = style.particleRate
					emitter.Speed = NumberRange.new(style.particleSpeed * 0.6, style.particleSpeed)
					emitter.EmissionDirection = style.particleDir
					if hadPrevious then
						showBanner(style)
					end
				end
			else
				emitter.Enabled = false
			end
			task.wait(POLL_INTERVAL)
		end
	end)
end

return ZoneAtmosphereController
