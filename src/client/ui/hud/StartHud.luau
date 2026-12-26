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
local UiKit = require(script.Parent.Parent:WaitForChild("UiKit"))
local StudsUi = require(script.Parent.Parent:WaitForChild("StudsUi"))
local ToyUi = require(script.Parent.Parent:WaitForChild("ToyUi"))
local ToyHud = require(script.Parent:WaitForChild("ToyHud"))
local ShopIcons = require(script.Parent:WaitForChild("ShopIcons"))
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

-- kind: feste Bildart der Kachel. Gold waere sonst die Art "Entsperren" mit gemaltem Schloss;
-- Freunde sind rot: auf dem blauen Fenster blau auf blau.
local MENU_ITEMS: { { id: string, glyph: string, text: string, color: Color3, kind: string? } } = {
	{
		id = "Index",
		glyph = "",
		text = "Sammlung",
		color = UiTheme.COLORS.ACCENT_GOLD,
		kind = "Max",
	},
	{ id = "Quests", glyph = "", text = "Aufgaben", color = UiTheme.COLORS.ACCENT_SUCCESS },
	{ id = "Daily", glyph = "", text = "Geschenk", color = UiTheme.COLORS.ACCENT_MAGENTA },
	{ id = "Style", glyph = "", text = "Stil", color = UiTheme.COLORS.ACCENT_AMBER },
	{ id = "Skills", glyph = "", text = "Talente", color = UiTheme.COLORS.ACCENT_CYAN },
	{ id = "Invite", glyph = "", text = "Freunde", color = UiTheme.COLORS.ACCENT_DANGER },
}

-- Studs-Stil: Geld-Karte plus Taschen-Leiste sind hoeher; Handy-Menue und Hinweisblase ruecken nach unten
local STUDS_CARD = { width = 200, pill = 67, bar = 28, gap = 4 }
local STUDS_CARD_TOUCH = { width = 138, pill = 46, bar = 20, gap = 4 }
local STUDS_TOUCH_SHIFT = 12
-- Menue-Kacheln mit passendem eigenem Symbol; die uebrigen behalten ihr gezeichnetes
local STUDS_MENU: { [string]: string } =
	{ Index = "sym_menue_06", Quests = "sym_menue_03", Daily = "sym_menue_07" }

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
	if value >= 1e12 then
		return withComma(value / 1e12, " Bio.", "T")
	elseif value >= 1e9 then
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

-- wie viele fertige Aufgaben liegen bereit: sonst sieht man das erst im Fenster
local function _questsReady(payload: Remotes.PlayerStatePayload): number
	local count = 0
	for questId, status in payload.quests or {} do
		local def = GadgetConfig.QUESTS[questId]
		if def and not status.claimed and status.progress >= def.target then
			count += 1
		end
	end
	return count
end

-- roter Punkt mit Zahl; inside: ganz in der Kachelecke, sonst sauber an der Ecke eines Knopfes
local function _notifyDot(target: GuiObject, inside: boolean): (Frame, TextLabel)
	local dot = WindowKit.box(target, UiTheme.COLORS.ACCENT_DANGER)
	dot.Name = "GiftDot"
	dot.AnchorPoint = Vector2.new(1, 0)
	dot.Position = if inside then UDim2.new(1, -8, 0, 8) else UDim2.new(1, 6, 0, -6)
	dot.Size = UDim2.fromOffset(26, 26)
	dot.ZIndex = 40
	dot.Visible = false
	WindowKit.outline(dot)
	local number = WindowKit.label(dot, "", 16, 0, 26)
	number.Name = "Count"
	number.Position = UDim2.fromOffset(0, 0)
	number.Size = UDim2.fromScale(1, 1)
	number.TextWrapped = false
	number.ZIndex = 41
	number.TextStrokeTransparency = 0.4
	return dot, number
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
local function _badge(btn: TextButton, id: string, studsKey: string?): ()
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 30)
	padding.Parent = btn
	local holder = Instance.new("Frame")
	holder.Name = "Badge"
	holder.ZIndex = 40 -- ueber dem Knopfbild
	holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(0, -27, 0.5, 0)
	holder.Size = UDim2.fromOffset(60, 56)
	holder.BackgroundTransparency = 1
	-- der UIScale schrumpft um den Ankerpunkt: links mittig bleibt stehen
	Instance.new("UIScale", holder).Scale = 0.55
	holder.Parent = btn
	if not (studsKey and StudsUi.icon(holder, studsKey)) then
		ShopIcons.draw(holder, id, 0)
	end
end

local function _buildMoneyCard(screenGui: ScreenGui): ()
	local card = Instance.new("Frame")
	card.Name = "StartMoneyCard"
	local studs = not ToyUi.on() and StudsUi.has("hud_pill_waehrung") and StudsUi.has("leiste_01")
	local dim = if UserInputService.PreferredInput == Enum.PreferredInput.Touch
		then STUDS_CARD_TOUCH
		else STUDS_CARD
	card.Size = if studs then UDim2.fromOffset(dim.width, dim.pill) else UDim2.fromOffset(210, 68)
	-- unter Robloxs eigener Leiste oben links
	card.Position = UDim2.fromOffset(10, 66)
	card.BackgroundColor3 = UiTheme.COLORS.BG_PANEL
	card.Parent = screenGui
	UiTheme.stylePanel(card, UiTheme.COLORS.ACCENT_SUCCESS)
	-- deckend: sonst scheinen Schilder aus der Welt durch das Geld-Feld
	card.BackgroundTransparency = 0
	local rim = card:FindFirstChildOfClass("UIStroke")
	if rim then
		rim.Thickness = 1.5
	end
	if studs then
		StudsUi.skin(card, "hud_pill_waehrung", dim.pill)
	end

	local money = Instance.new("TextLabel")
	money.Name = "Money"
	money.BackgroundTransparency = 1
	money.Position = UDim2.fromOffset(12, 4)
	money.Size = UDim2.new(1, -24, 0, 34)
	money.Font = Enum.Font.FredokaOne
	money.TextSize = 30
	money.TextXAlignment = Enum.TextXAlignment.Left
	money.TextColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	money.Text = "$0"
	money.Parent = card
	-- gemaltes Muenzsymbol vor der Zahl (Referenzbild); ohne Bild bleibt die Zahl links
	if studs then
		-- Sockel links im Bild: Muenze mittig darauf, Betrag im Kanal rechts
		local coin = UiKit.icon(card, "14_Muenze", "Gear", 30)
		coin.Name = "CoinIcon"
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Position = UDim2.fromScale(0.167, 0.5)
		coin.ZIndex = 5
		money.Position = UDim2.fromScale(0.31, 0.5)
		money.AnchorPoint = Vector2.new(0, 0.5)
		money.Size = UDim2.new(0.62, 0, 0, 34)
		money.TextXAlignment = Enum.TextXAlignment.Center
		money.TextSize = 24
		money.ZIndex = 5
		local fit = Instance.new("UITextSizeConstraint")
		fit.MinTextSize = 14
		fit.MaxTextSize = 24
		fit.Parent = money
		money.TextScaled = true
	elseif UiKit.image("Icon_14_Muenze") then
		local coin = UiKit.icon(card, "14_Muenze", "Gear", 30)
		coin.Name = "CoinIcon"
		coin.Position = UDim2.fromOffset(10, 6)
		money.Position = UDim2.fromOffset(44, 4)
		money.Size = UDim2.new(1, -56, 0, 34)
	end

	-- Rucksack neben dem Geld: die Leiste darunter ist die Tasche
	local bagIcon = Instance.new("Frame")
	bagIcon.Name = "BagIcon"
	bagIcon.AnchorPoint = Vector2.new(1, 0)
	bagIcon.Position = UDim2.new(1, -8, 0, 3)
	bagIcon.Size = UDim2.fromOffset(60, 56)
	bagIcon.BackgroundTransparency = 1
	bagIcon.Parent = card
	Instance.new("UIScale", bagIcon).Scale = 0.62
	ShopIcons.draw(bagIcon, "CarryCapacity", 0)
	bagIcon.Visible = not studs -- mit Bild steht die Tasche in der Leiste unter dem Betrag

	local bar = Instance.new("Frame")
	bar.Name = "Bag"
	bar.Position = if studs
		then UDim2.fromOffset(0, dim.pill + dim.gap)
		else UDim2.fromOffset(12, 42)
	bar.Size = if studs then UDim2.fromOffset(dim.width, dim.bar) else UDim2.new(1, -24, 0, 18)
	bar.BackgroundColor3 = UiTheme.COLORS.BG_VOID
	bar.BorderSizePixel = 0
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = UiTheme.COLORS.ACCENT_AMBER
	fill.BorderSizePixel = 0
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	if studs then
		StudsUi.bar(
			bar,
			fill,
			"leiste_01",
			{ "leiste_02", "leiste_10" },
			function(color: Color3): string
				return if color == UiTheme.COLORS.ACCENT_DANGER then "leiste_10" else "leiste_02"
			end,
			dim.bar
		)
	end

	local bagText = Instance.new("TextLabel")
	bagText.Name = "BagText"
	bagText.BackgroundTransparency = 1
	bagText.Size = UDim2.fromScale(1, 1)
	bagText.ZIndex = 3
	bagText.Font = Enum.Font.GothamBold
	bagText.TextSize = 14
	bagText.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	bagText.TextStrokeTransparency = 0.3
	bagText.Text = "Tasche"
	bagText.TextTruncate = if studs then Enum.TextTruncate.AtEnd else bagText.TextTruncate
	bagText.Parent = bar
	if ToyUi.on() then
		ToyHud.moneyCard(card, money, bar, fill, bagText)
	end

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
		local prefix = if ToyUi.on() then ToyHud.bagPrefix() else "Tasche "
		bagText.Text = if ratio >= 0.85
			then "VOLL! · $" .. _shortNumber(worth)
			elseif worth > 0 then string.format(
				"%s%d/%d kg · $%s",
				prefix,
				math.floor(payload.currentWeight),
				math.floor(payload.maxWeight),
				_shortNumber(worth)
			)
			else string.format(
				"%s%d/%d kg",
				prefix,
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

-- Eigenes Symbol mittig oben in eine Menue-Kachel; die Kachelhaut liegt auf ZIndex 35, das Symbol darueber
local function _studsTileIcon(btn: GuiObject, key: string): boolean
	local holder = Instance.new("Frame")
	holder.Name = "StudsHolder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.new(0.5, 0, 0, 8)
	holder.Size = UDim2.fromOffset(60, 60)
	holder.ZIndex = btn.ZIndex
	holder.Parent = btn
	if StudsUi.icon(holder, key) then
		return true
	end
	holder:Destroy()
	return false
end

-- Stationen auf der Insel oeffnen nur Fenster auf diesem Geraet, der Server tut dabei nichts
local function _buildMenus(screenGui: ScreenGui, openWindow: (string) -> ()): ()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch

	local row = Instance.new("Frame")
	row.Name = "StartMenuRow"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(228, 52)
	-- Touch: unten links liegt der Bewegungs-Stick, deshalb dort unter der Geld-Karte.
	local shift = if StudsUi.has("hud_pill_waehrung") and StudsUi.has("leiste_01")
		then STUDS_TOUCH_SHIFT
		else 0
	row.Position = if touch then UDim2.fromOffset(10, 142 + shift) else UDim2.new(0, 10, 1, -64)
	row.Parent = screenGui

	local shopBtn = _button(row, "StartShopBtn", "SHOP", UiTheme.COLORS.ACCENT_AMBER)
	local moreBtn = _button(row, "StartMoreBtn", "MEHR", UiTheme.COLORS.ACCENT_CYAN)
	if ToyUi.on() then
		ToyHud.menuRow(row)
		ToyHud.menuButton(shopBtn, "gold", "wagen", 0)
		ToyHud.menuButton(moreBtn, "blue", "plus", 1)
	else
		_badge(shopBtn, "Shop", "sym_menue_01")
		_badge(moreBtn, "More")
		-- Bild statt gezeichnetem Knopf (Rueckfall bleibt, wenn das Bild fehlt); Pille = schlicht orange
		UiKit.skinExisting(shopBtn, "Pille")
		UiKit.skinExisting(moreBtn, "SekundaerCyan")
		moreBtn.Position = UDim2.fromOffset(118, 0)
	end
	moreBtn.Visible = false -- geht nach dem ersten Verkauf auf

	local here = Instance.new("TextLabel")
	here.Name = "HereBubble"
	here.AnchorPoint = Vector2.new(0.5, 1)
	here.Position = if touch then UDim2.fromOffset(65, 236 + shift) else UDim2.new(0, 65, 1, -70)
	here.Size = UDim2.fromOffset(96, 34)
	here.BackgroundColor3 = UiTheme.COLORS.ACCENT_GOLD
	here.Font = Enum.Font.FredokaOne
	here.TextSize = 20
	here.TextColor3 = UiTheme.COLORS.BG_VOID
	here.Text = "HIER!"
	here.Visible = false
	here.Parent = screenGui
	Instance.new("UICorner", here).CornerRadius = UDim.new(0, 12)
	if ToyUi.on() then
		ToyHud.hereBubble(here)
	end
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
	-- Studs-Stil (Welle 7): Rahmen und X-Knopf; die bunten Kacheln bleiben
	StudsUi.skinWindow(
		more.root,
		more.header,
		more.title,
		more.closeBtn,
		more.body,
		UiTheme.COLORS.INK,
		UiTheme.phoneSize(20, 8)
	)
	for index, item in ipairs(MENU_ITEMS) do
		local btn = WindowKit.button(more.body, "", item.color, item.kind)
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
		local studsKey = STUDS_MENU[item.id]
		if
			not (studsKey and _studsTileIcon(btn, studsKey)) and not ShopIcons.draw(btn, item.id, 8)
		then
			WindowKit.label(btn, item.glyph, 48, 14, 52)
		end
		local caption = WindowKit.label(btn, item.text, 22, 68, 44)
		caption.Name = "Caption"
		caption.TextStrokeTransparency = 0.2
		local lockedName = WindowKit.label(btn, item.text, 22, 66, 26)
		lockedName.Name = "LockedName"
		lockedName.TextColor3 = item.color
		lockedName.Visible = false
		-- Schloss als kleines Abzeichen in der Kachelecke oben links: Symbol und Schrift bleiben frei
		local lock = WindowKit.lockIcon(btn, 26)
		lock.Name = "Lock"
		lock.Position = UDim2.fromOffset(8, 8)
		lock.ZIndex = 40
		lock.Visible = false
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

	-- roter Punkt mit Zahl statt Fenster, das von selbst aufgeht: etwas wartet
	local dots: { Frame } = {}
	local dotCounts: { TextLabel } = {}
	for index, target in
		{
			moreBtn :: GuiObject,
			more.body:FindFirstChild("Menu_Daily") :: GuiObject,
			more.body:FindFirstChild("Menu_Quests") :: GuiObject,
		}
	do
		local dot, number = _notifyDot(target, index > 1)
		table.insert(dots, dot)
		table.insert(dotCounts, number)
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
			local lock = tile:FindFirstChild("Lock") :: GuiObject
			lock.Visible = hint ~= nil
		end
		-- Geschenk oder fertige Aufgabe: beides liegt hinter "Mehr"
		local gift = if payload.dailyCanClaim == true and _unlocks.Daily == true then 1 else 0
		local quests = if _lockedBy("Quests") == nil then _questsReady(payload) else 0
		local shown = { gift + quests, gift, quests }
		for index, dot in dots do
			dot.Visible = shown[index] > 0
			dotCounts[index].Text = tostring(shown[index])
		end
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
	-- Tastenhinweise nur, wo es eine Tastatur gibt
	if not touch and UserInputService.KeyboardEnabled then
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
				-- auch Karte, Werkstatt und Buch, die nicht ueber das HUD laufen
				UiTheme.closeAllWindows()
			else
				openShop()
			end
		elseif input.KeyCode == Enum.KeyCode.N and moreBtn.Visible then
			toggleMore()
		end
	end)

	local gear = _button(screenGui, "StartSettingsBtn", "", UiTheme.COLORS.BG_PANEL)
	gear.Size = UDim2.fromOffset(52, 52)
	gear.Position = UDim2.new(1, -62, 0, 10)
	gear.TextSize = 26
	if ToyUi.on() then
		ToyHud.gear(gear)
	else
		StudsUi.skin(gear, "hud_knopf_eckig", 52)
		local holder = Instance.new("Frame")
		holder.Name = "GearIcon"
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.5)
		holder.Size = UDim2.fromOffset(60, 56)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 13
		Instance.new("UIScale", holder).Scale = 0.7
		holder.Parent = gear
		if not StudsUi.icon(holder, "sym_menue_05") then
			ShopIcons.draw(holder, "Gear", 0)
		end
	end
	gear.Activated:Connect(function()
		more.setVisible(false)
		openWindow("Settings")
	end)

	local cut = screenGui:FindFirstChild("CutButton")
	if cut and cut:IsA("TextButton") then
		cut.Size = if ToyUi.on()
			then UDim2.fromOffset(ToyHud.cutSize(), ToyHud.cutSize())
			else UDim2.fromOffset(160, 68)
		-- Touch: rechts unten sitzt Robloxs Sprungknopf, deshalb darueber.
		-- auf grossen Geraeten ist der Sprungknopf doppelt so gross und sitzt hoeher
		local camera = workspace.CurrentCamera
		local function place(): ()
			local view = camera.ViewportSize
			local up = if math.min(view.X, view.Y) > 500 then -290 else -170
			-- kleines Handy: Robloxs Werkzeugleiste (Kamera-Knoepfe) steht rechts mittig und deckte den Knopf zu,
			-- deshalb links davon (Bildschirmbreite 750 im Simulator: Leiste beginnt ca. 146 vom Rand)
			local rightGap = if math.min(view.X, view.Y) > 500
				then -174
				elseif ToyUi.on() then -256
				else -318
			cut.Position = if touch
				then UDim2.new(1, rightGap, 1, up)
				elseif ToyUi.on() then UDim2.new(1, -174, 1, -170)
				else UDim2.new(1, -174, 1, -82)
		end
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
		place()
		cut.Text = if touch then "SCHNEIDEN" else "SCHNEIDEN [E]"
		cut.TextSize = 19
		if ToyUi.on() then
			ToyHud.cut(cut)
		elseif not cut:FindFirstChild("SawIcon") then
			-- Bild links, Wort rechts: auch ohne Lesen klar
			local holder = Instance.new("Frame")
			holder.Name = "SawIcon"
			holder.BackgroundTransparency = 1
			holder.AnchorPoint = Vector2.new(0, 0.5)
			holder.Position = UDim2.new(0, -52, 0.5, 0)
			holder.Size = UDim2.fromOffset(60, 56)
			holder.Parent = cut
			local scale = Instance.new("UIScale")
			scale.Scale = 0.6
			scale.Parent = holder
			if not StudsUi.icon(holder, "sym_wk_05") then
				ShopIcons.draw(holder, "CutterPower", 0)
			end
			local padding = Instance.new("UIPadding")
			padding.PaddingLeft = UDim.new(0, 34)
			padding.Parent = cut
		end
		-- Knopfbild; die Farbe je Zustand setzt der CutterController als Toenung des Bildes
		if not ToyUi.on() and UiKit.skinExisting(cut, "Pille") then
			-- Symbol sitzt jetzt im Knopf (Polster links 34) und ueber dem Bild
			local saw = cut:FindFirstChild("SawIcon")
			if saw and saw:IsA("GuiObject") then
				saw.Position = UDim2.new(0, -28, 0.5, 0)
				saw.ZIndex = cut.ZIndex + 5
				for _, part in saw:GetDescendants() do
					if part:IsA("GuiObject") then
						part.ZIndex = cut.ZIndex + 5
					end
				end
			end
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
