--!strict
-- O76 Start-HUD: Geld + Rucksack, Zahnrad, Shop + Mehr, grosser Schneide-Knopf.
-- Alte Dauer-Elemente wandern in einen unsichtbaren Container (nichts wird geloescht).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local SocialService = game:GetService("SocialService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local FeedbackController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController")
)
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))
local NextGoalPill = require(script.Parent:WaitForChild("NextGoalPill"))
local StarterPackWindow = require(script.Parent:WaitForChild("StarterPackWindow"))
local Unlocks = require(Shared:WaitForChild("config"):WaitForChild("Unlocks"))
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))
local LanguageController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("LanguageController")
)
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))

local StartHud = {}

local HIDDEN_NAMES: { [string]: boolean } = {
	ActionFeedFrame = true,
	TacticalRadar = true,
	CannonSubBarRow = true,
	MutatorBadgePill = true,
	ZoneIndicatorPill = true,
	DroneFusionBtn = true,
	BossPhaseChip = true,
	ServerBountyChip = true,
	RaidTrackerFrame = true,
	StatsCard = true,
	NavTileGrid = true,
	StyleTopBtn = true,
	SettingsTopBtn = true,
	DockCompassPill = true,
	GadgetHotbar = true,
	KeybindSeasonXpStrip = true,
	MagnetButton = true,
	BoostButton = true,
	ServerOverdriveBanner = true,
	ServerOverdrivePill = true,
}

local MENU_ITEMS = {
	{
		id = "Index",
		glyph = "★",
		iconKey = "icon_index",
		text = "Sammlung",
		color = StudsUiKit.PALETTE.ACCENT_SCREW,
	},
	{
		id = "Quests",
		glyph = "✓",
		iconKey = "icon_quests",
		text = "Aufgaben",
		color = StudsUiKit.PALETTE.ACCENT_GOLD,
	},
	{
		id = "Daily",
		glyph = "◆",
		iconKey = "icon_daily",
		text = "Geschenk",
		color = StudsUiKit.PALETTE.ACCENT_DAILY,
	},
	{
		id = "Style",
		glyph = "◆",
		iconKey = "icon_gear",
		text = "Stil",
		color = UiTheme.COLORS.ACCENT_AMBER,
	},
	{
		id = "Skills",
		glyph = "⚡",
		iconKey = "icon_rebirth",
		text = "Talente",
		color = StudsUiKit.PALETTE.ACCENT_REBIRTH,
	},
	{
		id = "Invite",
		glyph = "⇄",
		iconKey = "icon_trade",
		text = "Freunde",
		color = Color3.fromRGB(70, 130, 255),
	},
}

-- kommt mit jedem Spielstand vom Server
local _unlocks: { [string]: boolean } = {}
local _sales = 0

local function _lockedBy(window: string): string?
	local id = if window == "Catapult" then "Catapult" else Unlocks.WINDOWS[window]
	if id and not _unlocks[id] then
		return Unlocks.hint(id, _sales)
	end
	return nil
end

local function _shortNumber(value: number): string
	local english = LanguageController.current() == "en"
	local function withComma(n: number, german: string, short: string): string
		local text = string.format("%.1f", math.floor(n * 10) / 10)
		-- wie auf Schildern und Preisen: "10 Mio.", nicht "10,0 Mio."
		text = string.gsub(text, "%.0$", "")
		if english then
			return text .. short
		end
		return (string.gsub(text, "%.", ",")) .. german
	end
	if value >= 1e9 then
		return withComma(value / 1e9, " Mrd.", "B")
	elseif value >= 1e6 then
		return withComma(value / 1e6, " Mio.", "M")
	elseif value >= 1e4 then
		return withComma(value / 1e3, " Tsd.", "K")
	end
	local text = tostring(math.floor(value))
	-- "4.776" statt "4776" (Englisch: "4,776")
	return (string.gsub(text, "^(%d+)(%d%d%d)$", if english then "%1,%2" else "%1.%2"))
end

-- eine fertige Aufgabe liegt bereit: sonst sieht man das erst im Fenster
local function _questReady(payload: Remotes.PlayerStatePayload): boolean
	for questId, status in payload.quests or {} do
		local def = GadgetConfig.QUESTS[questId]
		if def and not status.claimed and status.progress >= def.target then
			return true
		end
	end
	return false
end

local function _button(parent: Instance, name: string, text: string, color: Color3): TextButton
	local btn = UiTheme.createTacticalButton(
		parent,
		name,
		text,
		color,
		UiTheme.COLORS.TEXT_MAIN,
		UDim2.fromOffset(110, 52),
		UiTheme.COLORS.OUTLINE
	)
	btn.TextSize = 18
	return btn
end

-- Bild links im Knopf statt eines Schriftzeichens
local function _badge(btn: TextButton, id: string): ()
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 30)
	padding.Parent = btn
	local holder = Instance.new("Frame")
	holder.Name = "Badge"
	holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(0, -27, 0.5, 0)
	holder.Size = UDim2.fromOffset(60, 56)
	holder.BackgroundTransparency = 1
	-- der UIScale schrumpft um den Ankerpunkt: links mittig bleibt stehen
	Instance.new("UIScale", holder).Scale = 0.55
	holder.Parent = btn
	ShopIcons.draw(holder, id, 0)
end

local function _buildMoneyCard(screenGui: ScreenGui): ()
	local card = Instance.new("Frame")
	card.Name = "StartMoneyCard"
	card.Size = UDim2.fromOffset(238, 74)
	-- unter Robloxs eigener Leiste oben links
	card.Position = UDim2.fromOffset(10, 66)
	card.BackgroundColor3 = StudsUiKit.PALETTE.BG_PANEL
	card.BorderSizePixel = 0
	card.Parent = screenGui
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)
	StudsUiKit.addOutline(card, 3.5)
	StudsUiKit.applyStudBackdrop(card, 0.88, 1)

	local cashIcon = StudsUiKit.createIcon(
		card,
		"icon_cash",
		UDim2.fromOffset(40, 40),
		UDim2.fromOffset(6, 2),
		4
	)
	cashIcon.Rotation = -4

	local money = Instance.new("TextLabel")
	money.Name = "Money"
	money.BackgroundTransparency = 1
	money.Position = UDim2.fromOffset(48, 4)
	money.Size = UDim2.new(1, -104, 0, 34)
	money.Font = Enum.Font.FredokaOne
	money.TextSize = 28
	money.TextXAlignment = Enum.TextXAlignment.Left
	money.TextColor3 = StudsUiKit.PALETTE.ACCENT_CASH
	money.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
	money.TextStrokeTransparency = 0
	money.TextTruncate = Enum.TextTruncate.AtEnd
	money.Text = "$0"
	money.ZIndex = 4
	money.Parent = card

	local bagIcon = StudsUiKit.createIcon(card, "icon_backpack", UDim2.fromOffset(44, 44), nil, 4)
	bagIcon.AnchorPoint = Vector2.new(1, 0)
	bagIcon.Position = UDim2.new(1, -6, 0, -2)

	local bar = Instance.new("Frame")
	bar.Name = "Bag"
	bar.Position = UDim2.fromOffset(10, 44)
	bar.Size = UDim2.new(1, -20, 0, 20)
	bar.BackgroundColor3 = StudsUiKit.PALETTE.BG_VOID
	bar.BorderSizePixel = 0
	bar.ZIndex = 3
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	StudsUiKit.addOutline(bar, 2)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = StudsUiKit.PALETTE.ACCENT_GOLD
	fill.BorderSizePixel = 0
	fill.ZIndex = 4
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local bagText = Instance.new("TextLabel")
	bagText.Name = "BagText"
	bagText.BackgroundTransparency = 1
	bagText.Size = UDim2.fromScale(1, 1)
	bagText.ZIndex = 5
	bagText.Font = Enum.Font.GothamBold
	bagText.TextSize = 14
	bagText.TextColor3 = StudsUiKit.PALETTE.TEXT_MAIN
	bagText.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
	bagText.TextStrokeTransparency = 0.1
	bagText.Text = "Tasche"
	bagText.Parent = bar

	local shownCash = 0
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		UiTheme.animateCounter(money, shownCash, payload.cash, function(v: number): string
			return "$" .. _shortNumber(v)
		end)
		shownCash = payload.cash

		local ratio = math.clamp(payload.currentWeight / math.max(1, payload.maxWeight), 0, 1)
		-- weich fuellen statt springen
		-- unter einem Zehntel waere der Balken nur ein Punkt mitten im Wort
		fill.Visible = ratio >= 0.1
		-- Phase 10: fast voll = rot, sonst bernstein
		fill.BackgroundColor3 = if ratio >= 0.85
			then UiTheme.COLORS.ACCENT_DANGER
			else UiTheme.COLORS.ACCENT_AMBER
		TweenService:Create(fill, TweenInfo.new(0.25), { Size = UDim2.fromScale(ratio, 1) }):Play()
		-- Beute-Wert: man sieht bei jedem Fund, dass es sich lohnt
		local worth = 0
		for _, item in payload.carriedItems do
			if not item.isCore then
				worth += item.value
			end
		end
		-- bei 32 von 33 kg passt nichts mehr hinein: auch das ist voll
		bagText.Text = if ratio >= 0.85
			then "VOLL! · $" .. _shortNumber(worth)
			elseif worth > 0 then string.format(
				"Tasche %d/%d kg · $%s",
				math.floor(payload.currentWeight),
				math.floor(payload.maxWeight),
				_shortNumber(worth)
			)
			else string.format(
				"Tasche %d/%d kg",
				math.floor(payload.currentWeight),
				math.floor(payload.maxWeight)
			)
	end)
end

local function _inviteFriends(): ()
	local player = Players.LocalPlayer
	task.spawn(function()
		local ok, canInvite = pcall(function()
			return SocialService:CanSendGameInviteAsync(player)
		end)
		local shown = ok
			and canInvite
			and pcall(function()
				SocialService:PromptGameInvite(player)
			end)
		if not shown then
			-- der Knopf darf nie einfach nichts tun
			pcall(function()
				StarterGui:SetCore("SendNotification", {
					Title = "Freunde",
					Text = "Einladen geht gerade nicht.",
					Duration = 4,
				})
			end)
		end
	end)
end

-- Stationen auf der Insel oeffnen nur Fenster auf diesem Geraet, der Server tut dabei nichts
local function _buildMenus(screenGui: ScreenGui, openWindow: (string) -> ()): ()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

	local row = Instance.new("Frame")
	row.Name = "StartMenuRow"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(228, 52)
	-- Touch: unten links liegt der Bewegungs-Stick, deshalb dort unter der Geld-Karte.
	-- Desktop: das 5-Slot-StudsBottomDock ersetzt diese Leiste.
	row.Position = if touch then UDim2.fromOffset(10, 142) else UDim2.new(0, 10, 1, -64)
	row.Visible = touch
	row.Parent = screenGui

	local shopBtn = _button(row, "StartShopBtn", "SHOP", UiTheme.COLORS.ACCENT_AMBER)
	local moreBtn = _button(row, "StartMoreBtn", "MEHR", UiTheme.COLORS.ACCENT_CYAN)
	_badge(shopBtn, "Shop")
	_badge(moreBtn, "More")
	moreBtn.Position = UDim2.fromOffset(118, 0)
	moreBtn.Visible = false -- geht nach dem ersten Verkauf auf

	local here = Instance.new("TextLabel")
	here.Name = "HereBubble"
	here.AnchorPoint = Vector2.new(0.5, 1)
	here.Position = if touch then UDim2.fromOffset(65, 236) else UDim2.new(0, 65, 1, -70)
	here.Size = UDim2.fromOffset(96, 34)
	here.BackgroundColor3 = UiTheme.COLORS.ACCENT_GOLD
	here.Font = Enum.Font.FredokaOne
	here.TextSize = 20
	here.TextColor3 = UiTheme.COLORS.BG_VOID
	here.Text = "HIER!"
	here.Visible = false
	here.Parent = screenGui
	Instance.new("UICorner", here).CornerRadius = UDim.new(0, 12)
	local bounce = Instance.new("UIScale")
	bounce.Parent = here
	TweenService:Create(
		bounce,
		TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.2 }
	):Play()
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		here:SetAttribute("Wanted", payload.onboardingStep == 3)
	end)
	-- neben einem offenen Fenster hat die Blase nichts verloren
	task.spawn(function()
		while here.Parent do
			here.Visible = here:GetAttribute("Wanted") == true and not UiTheme.isWindowOpen()
			task.wait(0.2)
		end
	end)

	-- Mehr: ein Fenster mit sechs grossen Kacheln statt einer Liste ueber dem Bewegungs-Stick
	local more = UiTheme.createModalShell(
		screenGui,
		"MEHR",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(520, 340)
	)
	more.body.Parent.Parent.Name = "StartMoreMenu"
	for index, item in ipairs(MENU_ITEMS) do
		local btn = WindowKit.button(more.body, "", item.color)
		btn.Name = "Menu_" .. item.id
		btn.Position = UDim2.new(((index - 1) % 3) / 3, 5, ((index - 1) // 3) / 2, 4)
		btn.Size = UDim2.new(1 / 3, -10, 0.5, -10)
		local halo = WindowKit.box(btn, UiTheme.COLORS.TEXT_MAIN)
		halo.Name = "Halo"
		halo.AnchorPoint = Vector2.new(0.5, 0)
		halo.Position = UDim2.new(0.5, 0, 0, 6)
		halo.Size = UDim2.fromOffset(64, 64)
		halo.BackgroundTransparency = 0.45
		for _, child in halo:GetChildren() do
			if child:IsA("UICorner") then
				child.CornerRadius = UDim.new(1, 0)
			end
		end
		if item.iconKey then
			local ic = StudsUiKit.createIcon(btn, item.iconKey, UDim2.fromOffset(62, 62), nil, 37)
			ic.AnchorPoint = Vector2.new(0.5, 0)
			ic.Position = UDim2.new(0.5, 0, 0, 6)
		elseif not ShopIcons.draw(btn, item.id, 8) then
			WindowKit.label(btn, item.glyph, 48, 14, 52)
		end
		local caption = WindowKit.label(btn, item.text, 22, 68, 44)
		caption.Name = "Caption"
		caption.TextStrokeTransparency = 0.2
		local lockedName = WindowKit.label(btn, item.text, 22, 66, 26)
		lockedName.Name = "LockedName"
		lockedName.TextColor3 = item.color
		lockedName.Visible = false
		-- gezeichnetes Schloss oben rechts
		local lock = Instance.new("Frame")
		lock.Name = "Lock"
		lock.BackgroundTransparency = 1
		lock.Position = UDim2.new(1, -36, 0, 6)
		lock.Size = UDim2.fromOffset(28, 32)
		lock.ZIndex = 38
		lock.Visible = false
		lock.Parent = btn
		local shackle = WindowKit.box(lock, UiTheme.COLORS.TEXT_MAIN)
		shackle.BackgroundTransparency = 1
		shackle.Position = UDim2.fromOffset(6, 2)
		shackle.Size = UDim2.fromOffset(16, 20)
		shackle.ZIndex = 38
		local ring = Instance.new("UIStroke")
		ring.Thickness = 3
		ring.Color = UiTheme.COLORS.ACCENT_GOLD
		ring.Parent = shackle
		local box = WindowKit.box(lock, UiTheme.COLORS.ACCENT_GOLD)
		box.Position = UDim2.fromOffset(2, 14)
		box.Size = UDim2.fromOffset(24, 18)
		box.ZIndex = 39
		local answering = false
		btn.Activated:Connect(function()
			local hint = _lockedBy(item.id)
			if hint then
				if not answering then
					answering = true
					FeedbackController.playSfx("UI_CLICK")
					caption.Text = "Erst " .. hint .. "!"
					caption.TextColor3 = UiTheme.COLORS.ACCENT_GOLD
					task.delay(1.6, function()
						answering = false
						caption.TextColor3 = UiTheme.COLORS.TEXT_MAIN
						caption.Text = _lockedBy(item.id) or item.text
					end)
				end
				return
			end
			more.setVisible(false)
			if item.id == "Invite" then
				_inviteFriends()
			else
				openWindow(item.id)
			end
		end)
	end

	-- Desktop: kompakter schraeger MENU-Knopf + gruener DAILY-Knopf links wie im Mockup
	local topMenuBtn =
		_button(screenGui, "StartTopMenuBtn", "MENU [N]", StudsUiKit.PALETTE.BG_ELEVATED)
	topMenuBtn.Size = UDim2.fromOffset(148, 42)
	topMenuBtn.Position = UDim2.fromOffset(10, 148)
	topMenuBtn.Rotation = -2
	topMenuBtn.TextSize = 15
	topMenuBtn.Visible = not touch
	StudsUiKit.addOutline(topMenuBtn, 3)
	StudsUiKit.applyButtonGloss(topMenuBtn, 0.72)
	StudsUiKit.attachMotion(topMenuBtn)
	local topMenuIcon =
		StudsUiKit.createIcon(topMenuBtn, "icon_settings", UDim2.fromOffset(26, 26), nil, 15)
	topMenuIcon.AnchorPoint = Vector2.new(0, 0.5)
	-- UIPadding.PaddingLeft = 36 verschiebt auch Kinder nach rechts; -28 setzt das Icon sauber auf x=8
	topMenuIcon.Position = UDim2.new(0, -28, 0.5, 0)
	local topMenuPad = Instance.new("UIPadding")
	topMenuPad.PaddingLeft = UDim.new(0, 36)
	topMenuPad.Parent = topMenuBtn

	local dailyQuickBtn = Instance.new("TextButton")
	dailyQuickBtn.Name = "StartDailyBtn"
	dailyQuickBtn.AutoButtonColor = false
	dailyQuickBtn.BackgroundColor3 = StudsUiKit.PALETTE.ACCENT_DAILY
	dailyQuickBtn.Size = UDim2.fromOffset(60, 60)
	-- Direkt neben MENU [N] unter der rechten Haelfte der StartMoneyCard: 0 Overlap auf kurzen Viewports
	dailyQuickBtn.Position = UDim2.fromOffset(168, 144)
	dailyQuickBtn.Text = ""
	dailyQuickBtn.Visible = not touch
	dailyQuickBtn.ZIndex = 12
	dailyQuickBtn.Parent = screenGui
	Instance.new("UICorner", dailyQuickBtn).CornerRadius = UDim.new(0, 14)
	StudsUiKit.addOutline(dailyQuickBtn, 3)
	StudsUiKit.applyButtonGloss(dailyQuickBtn, 0.68)
	local dailyIc =
		StudsUiKit.createIcon(dailyQuickBtn, "icon_daily", UDim2.fromOffset(40, 40), nil, 14)
	dailyIc.AnchorPoint = Vector2.new(0.5, 0)
	dailyIc.Position = UDim2.new(0.5, 0, 0, 2)
	local dailyLbl = Instance.new("TextLabel")
	dailyLbl.BackgroundTransparency = 1
	dailyLbl.AnchorPoint = Vector2.new(0.5, 1)
	dailyLbl.Position = UDim2.new(0.5, 0, 1, -2)
	dailyLbl.Size = UDim2.new(1, -4, 0, 16)
	dailyLbl.Font = Enum.Font.FredokaOne
	dailyLbl.TextSize = 14
	dailyLbl.TextColor3 = StudsUiKit.PALETTE.TEXT_MAIN
	dailyLbl.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
	dailyLbl.TextStrokeTransparency = 0
	dailyLbl.Text = "DAILY"
	dailyLbl.ZIndex = 15
	dailyLbl.Parent = dailyQuickBtn
	local dailyDot = WindowKit.box(dailyQuickBtn, StudsUiKit.PALETTE.ACCENT_SHOP)
	dailyDot.Name = "DailyDot"
	dailyDot.AnchorPoint = Vector2.new(1, 0)
	dailyDot.Position = UDim2.new(1, 4, 0, -4)
	dailyDot.Size = UDim2.fromOffset(20, 20)
	dailyDot.ZIndex = 18
	dailyDot.Visible = false
	WindowKit.outline(dailyDot)
	local dailyBang = Instance.new("TextLabel")
	dailyBang.BackgroundTransparency = 1
	dailyBang.Size = UDim2.fromScale(1, 1)
	dailyBang.Font = Enum.Font.FredokaOne
	dailyBang.TextSize = 14
	dailyBang.TextColor3 = Color3.new(1, 1, 1)
	dailyBang.Text = "!"
	dailyBang.ZIndex = 19
	dailyBang.Parent = dailyDot
	StudsUiKit.attachMotion(dailyQuickBtn, { popY = -4 })
	dailyQuickBtn.Activated:Connect(function()
		more.setVisible(false)
		openWindow("Daily")
	end)

	local topMenuDot = WindowKit.box(topMenuBtn, StudsUiKit.PALETTE.ACCENT_SHOP)
	topMenuDot.Name = "MenuDot"
	topMenuDot.AnchorPoint = Vector2.new(1, 0)
	topMenuDot.Position = UDim2.new(1, 4, 0, -4)
	topMenuDot.Size = UDim2.fromOffset(18, 18)
	topMenuDot.ZIndex = 18
	topMenuDot.Visible = false
	WindowKit.outline(topMenuDot)

	-- roter Punkt statt Fenster, das von selbst aufgeht: etwas wartet
	local dots: { Frame } = {}
	for _, target in
		{
			moreBtn :: GuiObject,
			more.body:FindFirstChild("Menu_Daily") :: GuiObject,
			more.body:FindFirstChild("Menu_Quests") :: GuiObject,
		}
	do
		local dot = WindowKit.box(target, UiTheme.COLORS.ACCENT_DANGER)
		dot.Name = "GiftDot"
		dot.AnchorPoint = Vector2.new(1, 0)
		dot.Position = UDim2.new(1, 2, 0, -2)
		dot.Size = UDim2.fromOffset(18, 18)
		dot.ZIndex = 40
		dot.Visible = false
		WindowKit.outline(dot)
		table.insert(dots, dot)
	end
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		_unlocks = payload.unlocks or {}
		_sales = payload.salesCount or 0
		moreBtn.Visible = _unlocks.More == true
		for _, item in MENU_ITEMS do
			local tile = more.body:FindFirstChild("Menu_" .. item.id) :: TextButton
			local caption = tile:FindFirstChild("Caption") :: TextLabel
			local hint = _lockedBy(item.id)
			tile.BackgroundColor3 = if hint then UiTheme.COLORS.BG_ELEVATED else item.color
			caption.Text = hint or item.text
			caption.TextSize = if hint then 17 else 22
			caption.Position = UDim2.fromOffset(6, if hint then 90 else 68)
			caption.Size = UDim2.new(1, -12, 0, if hint then 44 else 44)
			-- auch gesperrt steht da, was man bekommt
			local title = tile:FindFirstChild("LockedName") :: TextLabel
			title.Visible = hint ~= nil
			local lock = tile:FindFirstChild("Lock") :: Frame
			lock.Visible = hint ~= nil
		end
		-- Geschenk oder fertige Aufgabe: beides liegt hinter "Mehr"
		local gift = payload.dailyCanClaim == true and _unlocks.Daily == true
		local quest = _questReady(payload) and _lockedBy("Quests") == nil
		dots[1].Visible = gift or quest
		dots[2].Visible = gift
		dots[3].Visible = quest
		dailyDot.Visible = gift
		topMenuDot.Visible = gift or quest
	end)

	local function openShop(): ()
		more.setVisible(false)
		openWindow("Shop")
	end
	local function toggleMore(): ()
		local show = not more.isVisible()
		openWindow("None") -- schliesst alle anderen Fenster
		more.setVisible(show)
	end
	shopBtn.Activated:Connect(openShop)
	moreBtn.Activated:Connect(toggleMore)
	topMenuBtn.Activated:Connect(toggleMore)
	if not touch then
		shopBtn.Text = "SHOP [B]"
		moreBtn.Text = "MEHR [N]"
		shopBtn.TextSize = 16
		moreBtn.TextSize = 16
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.B then
			-- dieselbe Taste schliesst auch wieder
			if UiTheme.isWindowOpen() and not more.isVisible() then
				openWindow("None")
			else
				openShop()
			end
		elseif input.KeyCode == Enum.KeyCode.N and moreBtn.Visible then
			toggleMore()
		end
	end)

	local gear = _button(screenGui, "StartSettingsBtn", "", StudsUiKit.PALETTE.BG_PANEL)
	gear.Size = UDim2.fromOffset(52, 52)
	gear.Position = UDim2.new(1, -62, 0, 10)
	StudsUiKit.createIcon(
		gear,
		"icon_settings",
		UDim2.fromOffset(38, 38),
		UDim2.fromOffset(7, 7),
		8
	)
	StudsUiKit.addOutline(gear, 3)
	StudsUiKit.attachMotion(gear)
	gear.Activated:Connect(function()
		more.setVisible(false)
		openWindow("Settings")
	end)

	-- Studs 5-Slot Bottom-Center Dock (Desktop + kompaktes Handy-Layout)
	local dock = Instance.new("Frame")
	dock.Name = "StudsBottomDock"
	dock.AnchorPoint = Vector2.new(0.5, 1)
	dock.Position = if touch then UDim2.new(0.5, 0, 1, -8) else UDim2.new(0.5, 0, 1, -10)
	dock.Size = if touch then UDim2.fromOffset(340, 62) else UDim2.fromOffset(420, 74)
	dock.BackgroundColor3 = StudsUiKit.PALETTE.BG_PANEL
	dock.BorderSizePixel = 0
	dock.ZIndex = 12
	dock.Visible = not touch -- am Handy bleibt der freie Viewport maximal; Shop/Mehr oben links
	dock.Parent = screenGui
	Instance.new("UICorner", dock).CornerRadius = UDim.new(0, 16)
	StudsUiKit.addOutline(dock, 3.5)
	StudsUiKit.applyStudBackdrop(dock, 0.88, 12)

	local dockItems = {
		{
			id = "Drones",
			label = "PETS",
			icon = "icon_pets",
			color = StudsUiKit.PALETTE.ACCENT_MECH,
		},
		{
			id = "Index",
			label = "INDEX",
			icon = "icon_index",
			color = StudsUiKit.PALETTE.ACCENT_SCREW,
		},
		{ id = "Shop", label = "SHOP", icon = "icon_shop", color = StudsUiKit.PALETTE.ACCENT_SHOP },
		{
			id = "ZoneMap",
			label = "MAP",
			icon = "icon_map",
			color = StudsUiKit.PALETTE.ACCENT_DAILY,
		},
		{
			id = "Skills",
			label = "REBIRTH",
			icon = "icon_rebirth",
			color = StudsUiKit.PALETTE.ACCENT_REBIRTH,
		},
	}
	local slotW = 78
	local totalW = #dockItems * slotW
	local dockSlots: { [string]: TextButton } = {}
	for i, dItem in ipairs(dockItems) do
		local slot = Instance.new("TextButton")
		slot.Name = "Dock_" .. dItem.id
		slot.AutoButtonColor = false
		slot.BackgroundColor3 = StudsUiKit.PALETTE.BG_CARD
		slot.Size = UDim2.fromOffset(70, 64)
		slot.Position = UDim2.new(0.5, -totalW / 2 + (i - 1) * slotW + 4, 0, -4)
		slot.Text = ""
		slot.ZIndex = 14
		slot.Parent = dock
		Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 12)
		local slotStroke = StudsUiKit.addOutline(slot, 2.5)
		dockSlots[dItem.id] = slot
		local ic = StudsUiKit.createIcon(slot, dItem.icon, UDim2.fromOffset(48, 48), nil, 15)
		ic.AnchorPoint = Vector2.new(0.5, 0)
		ic.Position = UDim2.new(0.5, 0, 0, -4)
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.AnchorPoint = Vector2.new(0.5, 1)
		lbl.Position = UDim2.new(0.5, 0, 1, -2)
		lbl.Size = UDim2.new(1, -4, 0, 16)
		lbl.Font = Enum.Font.FredokaOne
		lbl.TextSize = 14
		lbl.TextColor3 = dItem.color
		lbl.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
		lbl.TextStrokeTransparency = 0
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Text = dItem.label
		lbl.ZIndex = 16
		lbl.Parent = slot
		StudsUiKit.attachMotion(slot, { popY = -8 })
		slot.Activated:Connect(function()
			more.setVisible(false)
			for otherId, otherSlot in dockSlots do
				local st = otherSlot:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = if otherId == dItem.id
						then dItem.color
						else StudsUiKit.PALETTE.OUTLINE
					st.Thickness = if otherId == dItem.id then 3.5 else 2.5
				end
			end
			slotStroke.Color = dItem.color
			if dItem.id == "Shop" then
				openShop()
			else
				openWindow(dItem.id)
			end
		end)
	end

	local cut = screenGui:FindFirstChild("CutButton")
	-- Low-HP Danger-Vignette (< 35% HP, ReducedMotion/LowVfxMode-sicher)
	do
		local vig = StudsUiKit.createIcon(
			screenGui,
			"tex_danger_vignette",
			UDim2.fromScale(1, 1),
			UDim2.fromScale(0, 0),
			1
		)
		vig.Name = "LowHpDangerVignette"
		vig.ScaleType = Enum.ScaleType.Stretch
		vig.ImageTransparency = 0.45
		vig.Visible = false
		local lp = Players.LocalPlayer
		local function bindChar(char: Model): ()
			local hum = char:WaitForChild("Humanoid", 5)
			if not hum or not hum:IsA("Humanoid") then
				return
			end
			local function refresh(): ()
				local low = hum.MaxHealth > 0
					and (hum.Health / hum.MaxHealth) < 0.35
					and hum.Health > 0
				vig.Visible = low and lp:GetAttribute("LowVfxMode") ~= true
			end
			hum.HealthChanged:Connect(refresh)
			refresh()
		end
		if lp.Character then
			task.spawn(bindChar, lp.Character)
		end
		lp.CharacterAdded:Connect(bindChar)
	end
	if cut and cut:IsA("TextButton") then
		cut.Size = UDim2.fromOffset(174, 70)
		cut.BackgroundColor3 = StudsUiKit.PALETTE.ACCENT_GOLD
		cut.Rotation = -2
		StudsUiKit.addOutline(cut, 3.5)
		StudsUiKit.applyButtonGloss(cut, 0.66)
		StudsUiKit.attachMotion(cut)
		-- Touch: rechts unten sitzt Robloxs Sprungknopf, deshalb darueber.
		-- auf grossen Geraeten ist der Sprungknopf doppelt so gross und sitzt hoeher
		local camera = workspace.CurrentCamera
		local function place(): ()
			local view = camera.ViewportSize
			local up = if math.min(view.X, view.Y) > 500 then -290 else -170
			cut.Position = if touch then UDim2.new(1, -186, 1, up) else UDim2.new(1, -188, 1, -84)
		end
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
		place()
		cut.Text = if touch then "CUT" else "CUT [E]"
		cut.TextSize = 24
		cut.TextColor3 = StudsUiKit.PALETTE.TEXT_MAIN
		cut.TextStrokeColor3 = StudsUiKit.PALETTE.OUTLINE
		cut.TextStrokeTransparency = 0
		-- Echt-Icon links im Schneide-Knopf
		if not cut:FindFirstChild("SawIcon") then
			local ic =
				StudsUiKit.createIcon(cut, "icon_cutter_t1", UDim2.fromOffset(52, 52), nil, 15)
			ic.Name = "SawIcon"
			ic.AnchorPoint = Vector2.new(0, 0.5)
			ic.Position = UDim2.new(0, -40, 0.5, 0)
			ic.Rotation = 2
			local padding = Instance.new("UIPadding")
			padding.PaddingLeft = UDim.new(0, 44)
			padding.Parent = cut
		end
	end
end

local function _bindStations(openWindow: (string) -> ()): ()
	local function attach(instance: Instance): ()
		if not instance:IsA("BasePart") or not instance:GetAttribute("OpensWindow") then
			return
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "StationPrompt"
		prompt.ObjectText = (instance:GetAttribute("StationTitle") :: string?) or ""
		prompt.ActionText = "Öffnen"
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Parent = instance
	end

	task.spawn(function()
		local island = Workspace:WaitForChild("ScrapIsland", 60)
		if not island then
			return
		end
		island.DescendantAdded:Connect(attach)
		for _, instance in ipairs(island:GetDescendants()) do
			attach(instance)
		end
	end)

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		local pad = prompt.Parent
		local window = pad and pad:GetAttribute("OpensWindow")
		if window == "Invite" then
			_inviteFriends()
		elseif type(window) == "string" and _lockedBy(window) then
			prompt.ObjectText = "Noch zu: " .. (_lockedBy(window) :: string)
		elseif type(window) == "string" then
			prompt.ObjectText = (pad:GetAttribute("StationTitle") :: string?) or ""
			openWindow(window)
		end
	end)
end

-- leere Sockel fragen erst, wenn man wirklich einen Kern traegt
local function _bindSockets(): ()
	local carrying = false
	local hidden: { [ProximityPrompt]: boolean } = {}
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		if not carrying and prompt:GetAttribute("EmptySocket") == true then
			hidden[prompt] = true
			prompt.Enabled = false
		end
	end)
	Remotes.get("StateSync").OnClientEvent:Connect(function(payload: Remotes.PlayerStatePayload)
		carrying = false
		for _, item in payload.carriedItems do
			if item.isCore then
				carrying = true
			end
		end
		if carrying then
			for prompt in hidden do
				prompt.Enabled = true
			end
			table.clear(hidden)
		end
	end)
end

function StartHud.init(screenGui: ScreenGui, openWindow: (string) -> ()): ()
	_bindSockets()
	openWindow = StarterPackWindow.init(screenGui, openWindow)
	if FeatureFlags.NEW_ISLAND then
		_bindStations(openWindow)
	end
	local store = Instance.new("Frame")
	store.Name = "LegacyHudStore"
	store.Size = UDim2.fromScale(1, 1)
	store.BackgroundTransparency = 1
	store.Visible = false
	store.Parent = screenGui

	local function stash(child: Instance)
		if HIDDEN_NAMES[child.Name] and child:IsA("GuiObject") then
			child.Parent = store
		end
	end
	for _, child in ipairs(screenGui:GetChildren()) do
		stash(child)
	end
	-- Manche Module haengen ihre Chips erst spaeter an.
	screenGui.ChildAdded:Connect(function(child: Instance)
		task.defer(stash, child)
	end)

	_buildMoneyCard(screenGui)
	_buildMenus(screenGui, openWindow)
	NextGoalPill.init(screenGui, function()
		openWindow("Shop")
	end)
end

return StartHud
