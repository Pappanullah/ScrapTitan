--!strict

-- Overhaul 73: Kontext-Offer-Karte (CarryFull / UpgradeNudge), Duo-Challenge-Chip, Auto-Haul-Pop.
-- Wird von Overhaul72Hud.init() aufgerufen (MainHud bleibt unangetastet: 200-Register-Limit).

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Monetization = require(Shared:WaitForChild("config"):WaitForChild("Monetization"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))
local Trove = require(Shared:WaitForChild("utils"):WaitForChild("Trove"))

local UiTheme = require(script.Parent:WaitForChild("UiTheme"))

local ContextOfferHud = {}

local _localPlayer = Players.LocalPlayer

local function _makeLabel(
	parent: Instance,
	name: string,
	pos: UDim2,
	size: UDim2,
	font: Enum.Font,
	textSize: number,
	color: Color3,
	z: number
): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = pos
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = font
	label.TextSize = textSize
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.ZIndex = z
	label.Parent = parent
	return label
end

local function _resolveProductId(kind: string?, key: string?): number
	if kind == nil or key == nil then
		return -1
	end
	local source: any = if kind == "pass"
		then Monetization.GAMEPASSES
		else Monetization.DEV_PRODUCTS
	local def = source[key]
	if type(def) == "table" and type(def.id) == "number" then
		return def.id
	end
	return -1
end

local function _initOfferCard(screenGui: ScreenGui, trove: Trove.Trove): ()
	-- Handy: groessere Schrift und Knoepfe, schmal genug, um zwischen SHOP-Knopf links und Schneide-Knopf rechts zu bleiben
	local small = UiTheme.isSmallScreen()
	local card = Instance.new("Frame")
	card.Name = "ContextOfferCard"
	card.AnchorPoint = Vector2.new(0.5, 1)
	card.Position = UDim2.new(0.5, if small then -10 else 0, 1, -150)
	card.Size = if small then UDim2.fromOffset(310, 80) else UDim2.fromOffset(340, 62)
	card.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	card.BackgroundTransparency = 0.05
	card.Visible = false
	card.ZIndex = 40
	card.Parent = screenGui
	trove:Add(card)
	Instance.new("UICorner", card).CornerRadius = UiTheme.RADII.MD
	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_AMBER
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Parent = card

	local title = _makeLabel(
		card,
		"Title",
		UDim2.fromOffset(10, 6),
		UDim2.new(1, if small then -170 else -120, 0, if small then 28 else 24),
		Enum.Font.GothamBlack,
		if small then 17 else 13,
		UiTheme.COLORS.ACCENT_AMBER,
		41
	)
	local sub = _makeLabel(
		card,
		"Sub",
		UDim2.fromOffset(10, if small then 40 else 32),
		UDim2.new(1, if small then -170 else -120, 0, if small then 28 else 20),
		Enum.Font.GothamBold,
		if small then 14 else 11,
		UiTheme.COLORS.TEXT_DIM,
		41
	)

	local buyBtn = UiTheme.createTacticalButton(
		card,
		"OfferBuy",
		"ANSEHEN",
		UiTheme.COLORS.ACCENT_AMBER,
		UiTheme.COLORS.BG_VOID,
		if small then UDim2.fromOffset(108, 44) else UDim2.fromOffset(88, 34),
		UiTheme.COLORS.ACCENT_AMBER
	)
	buyBtn.AnchorPoint = Vector2.new(1, 0.5)
	buyBtn.Position = UDim2.new(1, if small then -50 else -30, 0.5, 0)
	buyBtn.TextSize = if small then 14 else 11

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "Close"
	closeBtn.Size = if small then UDim2.fromOffset(40, 40) else UDim2.fromOffset(20, 20)
	closeBtn.AnchorPoint = Vector2.new(1, 0)
	closeBtn.Position = UDim2.new(1, -6, 0, 6)
	closeBtn.BackgroundTransparency = 1
	closeBtn.Font = Enum.Font.GothamBlack
	closeBtn.TextSize = if small then 20 else 14
	closeBtn.Text = "X"
	closeBtn.TextColor3 = UiTheme.COLORS.TEXT_DIM
	closeBtn.ZIndex = 42
	closeBtn.Parent = card

	local token = 0
	local activeKind: string? = nil
	local activeKey: string? = nil
	local function _hide(): ()
		token += 1
		card.Visible = false
	end

	trove:Connect(closeBtn.Activated, _hide)
	trove:Connect(buyBtn.Activated, function()
		local id = _resolveProductId(activeKind, activeKey)
		local kind = activeKind
		_hide()
		-- Nur bei echter Produkt-ID kaufen.
		if id > 0 then
			if kind == "pass" then
				MarketplaceService:PromptGamePassPurchase(_localPlayer, id)
			else
				MarketplaceService:PromptProductPurchase(_localPlayer, id)
			end
		end
	end)

	local remote = Remotes.get("ContextOffer")
	trove:Connect(remote.OnClientEvent, function(payload: Remotes.ContextOfferPayload)
		if
			type(payload) ~= "table"
			or type(payload.title) ~= "string"
			or type(payload.sub) ~= "string"
		then
			return
		end
		activeKind = payload.productKind
		activeKey = payload.productKey
		local id = _resolveProductId(activeKind, activeKey)
		-- Kein Angebot ohne echtes Produkt: Spieler duerfen nie einen Platzhalter sehen
		if activeKind ~= nil and id <= 0 then
			return
		end
		title.Text = payload.title
		if activeKind == nil then
			buyBtn.Visible = false
			sub.Text = payload.sub
		else
			buyBtn.Visible = true
			buyBtn.Text = "KAUFEN"
			sub.Text = payload.sub
		end
		-- reiner Hinweis ohne Kaufknopf: der Text darf bis zum X reichen
		local reserve = if buyBtn.Visible then (if small then -170 else -120) else -50
		title.Size = UDim2.new(1, reserve, 0, title.Size.Y.Offset)
		sub.Size = UDim2.new(1, reserve, 0, sub.Size.Y.Offset)
		-- erst zeigen, wenn die grossen Meldungen durch sind
		local popups =
			require(script.Parent.Parent:WaitForChild("controllers"):WaitForChild("PopupQueue"))
		while popups.isBusy() do
			task.wait(0.3)
		end
		card.Visible = true
		token += 1
		local myToken = token
		local life = if type(payload.expiresIn) == "number" then payload.expiresIn else 10
		task.delay(life, function()
			if myToken == token then
				card.Visible = false
			end
		end)
		TweenService:Create(
			stroke,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Transparency = 0.1 }
		):Play()
	end)
end

local function _initDuoChip(screenGui: ScreenGui, trove: Trove.Trove): ()
	local chip = Instance.new("Frame")
	chip.Name = "DuoChallengeChip"
	chip.Position = UDim2.fromOffset(220, 390)
	chip.Size = UDim2.fromOffset(196, 26)
	chip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	chip.BackgroundTransparency = 0.08
	chip.Visible = false
	chip.ZIndex = 13
	chip.Parent = screenGui
	trove:Add(chip)
	Instance.new("UICorner", chip).CornerRadius = UiTheme.RADII.MD
	local stroke = Instance.new("UIStroke")
	stroke.Color = UiTheme.COLORS.ACCENT_MAGENTA
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 0.15
	stroke.Parent = chip
	local label = _makeLabel(
		chip,
		"ChipLabel",
		UDim2.fromOffset(8, 0),
		UDim2.new(1, -16, 1, 0),
		Enum.Font.GothamBlack,
		12,
		UiTheme.COLORS.ACCENT_MAGENTA,
		14
	)

	local token = 0
	local remote = Remotes.get("DuoChallengeSync")
	trove:Connect(remote.OnClientEvent, function(payload: Remotes.DuoChallengeSyncPayload)
		if type(payload) ~= "table" or type(payload.progress) ~= "number" then
			return
		end
		token += 1
		local myToken = token
		if payload.active then
			label.Text = string.format(
				"◆ DUO %d/%d · %s",
				payload.progress,
				payload.target,
				payload.partnerName
			)
			chip.Visible = true
			local life = if type(payload.remaining) == "number" then payload.remaining else 45
			task.delay(life, function()
				if myToken == token then
					chip.Visible = false
				end
			end)
		else
			label.Text = "★ DUO GESCHAFFT!"
			chip.Visible = true
			task.delay(4, function()
				if myToken == token then
					chip.Visible = false
				end
			end)
		end
	end)
end

local function _initHaulPop(screenGui: ScreenGui, trove: Trove.Trove): ()
	local remote = Remotes.get("DroneHaulFx")
	trove:Connect(remote.OnClientEvent, function(payload: Remotes.DroneHaulFxPayload)
		if type(payload) ~= "table" or type(payload.amount) ~= "number" then
			return
		end
		if _localPlayer:GetAttribute("HideDamageNumbers") == true then
			return
		end
		local pop = Instance.new("TextLabel")
		pop.Name = "DroneHaulPop"
		pop.AnchorPoint = Vector2.new(0.5, 0.5)
		pop.Position = UDim2.fromScale(0.5, 0.62)
		pop.Size = UDim2.fromOffset(260, 30)
		pop.BackgroundTransparency = 1
		pop.Font = Enum.Font.GothamBlack
		pop.TextSize = 20
		pop.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
		pop.TextStrokeTransparency = 0.4
		pop.Text = string.format("⚙ AUTO-HAUL +$%d", payload.amount)
		pop.ZIndex = 45
		pop.Parent = screenGui
		local tween = TweenService:Create(
			pop,
			TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Position = UDim2.fromScale(0.5, 0.55),
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			}
		)
		tween.Completed:Once(function()
			pop:Destroy()
		end)
		tween:Play()
	end)
end

-- O74: Attribut-getriebene Chips (kein Remote): Drohnen-Haul-Cooldown (Spieler-Attribut) und
-- Titan-Fenster (Workspace-Attribut). Beide nutzen GetServerTimeNow().
local function _initAttributeChip(
	screenGui: ScreenGui,
	trove: Trove.Trove,
	name: string,
	accent: Color3,
	getUntil: () -> number?,
	format: (remaining: number) -> string
): ()
	local chip = Instance.new("Frame")
	chip.Name = name
	chip.Position = UDim2.fromOffset(220, 422)
	chip.Size = UDim2.fromOffset(196, 26)
	chip.BackgroundColor3 = UiTheme.COLORS.BG_GLASS
	chip.BackgroundTransparency = 0.08
	chip.Visible = false
	chip.ZIndex = 13
	chip.Parent = screenGui
	trove:Add(chip)
	Instance.new("UICorner", chip).CornerRadius = UiTheme.RADII.MD
	local stroke = Instance.new("UIStroke")
	stroke.Color = accent
	stroke.Thickness = UiTheme.STROKES.ACCENT
	stroke.Transparency = 0.15
	stroke.Parent = chip
	local label = _makeLabel(
		chip,
		"ChipLabel",
		UDim2.fromOffset(8, 0),
		UDim2.new(1, -16, 1, 0),
		Enum.Font.GothamBlack,
		12,
		accent,
		14
	)
	local running = true
	trove:Add(function()
		running = false
	end)
	task.spawn(function()
		while running do
			local untilAt = getUntil()
			local remaining = if untilAt then untilAt - Workspace:GetServerTimeNow() else 0
			if remaining > 0 then
				label.Text = format(remaining)
				chip.Visible = true
			else
				chip.Visible = false
			end
			task.wait(0.5)
		end
	end)
end

function ContextOfferHud.init(screenGui: ScreenGui, trove: Trove.Trove): ()
	_initAttributeChip(
		screenGui,
		trove,
		"DroneHaulChip",
		UiTheme.COLORS.ACCENT_SUCCESS,
		function(): number?
			local v = _localPlayer:GetAttribute("DroneNextHaulAt")
			return if type(v) == "number" then v else nil
		end,
		function(remaining: number): string
			return string.format("⚙ DRONE: Haul in %ds", math.ceil(remaining))
		end
	)
	_initAttributeChip(
		screenGui,
		trove,
		"TitanWindowChip",
		UiTheme.COLORS.ACCENT_GOLD,
		function(): number?
			local v = Workspace:GetAttribute("TitanWindowUntil")
			return if type(v) == "number" then v else nil
		end,
		function(remaining: number): string
			return string.format("⚡ TITAN WANKT x1.3: %ds", math.ceil(remaining))
		end
	)
	_initOfferCard(screenGui, trove)
	_initDuoChip(screenGui, trove)
	_initHaulPop(screenGui, trove)
end

return ContextOfferHud
