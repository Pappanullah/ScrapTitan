--!strict

-- O76 P6: Dock-Farben und Titel als Karten.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FeatureFlags = require(Shared:WaitForChild("config"):WaitForChild("FeatureFlags"))
local AchievementConfig = require(Shared:WaitForChild("config"):WaitForChild("AchievementConfig"))
local DockSkinConfig = require(Shared:WaitForChild("config"):WaitForChild("DockSkinConfig"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUi = require(ui:WaitForChild("StudsUi"))

local StyleWindow = {}

local SKIN_NAMES: { [string]: string } = {
	IndustrialDefault = "Standard",
	CyberCyan = "Eisblau",
	MoltenGold = "Gold",
	RadioactiveToxic = "Giftgrün",
	AbyssalVoid = "Lila",
}

-- kleine gezeichnete Dock-Vorschau: Steg, zwei Pfosten, helle Plattform-Kante, Nieten
local function _part(
	parent: Instance,
	color: Color3,
	x: UDim,
	y: number,
	w: UDim,
	h: number,
	radius: number
): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Position = UDim2.new(x.Scale, x.Offset, 0, y)
	frame.Size = UDim2.new(w.Scale, w.Offset, 0, h)
	frame.ZIndex = 35
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = frame
	return frame
end

local function _outline(target: Frame, color: Color3): ()
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = color
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

local function _dockPreview(card: Frame, base: Color3, platform: Color3): ()
	local view = WindowKit.box(card, UiTheme.COLORS.BG_DARK)
	view.Position = UDim2.fromOffset(8, 8)
	view.Size = UDim2.new(1, -16, 0, 96)
	view.ClipsDescendants = true
	local edge = platform:Lerp(Color3.new(1, 1, 1), 0.45)
	local dark = base:Lerp(Color3.new(0, 0, 0), 0.45)
	-- zwei Pfosten
	for _, left in { 0.2, 0.7 } do
		_outline(_part(view, base, UDim.new(left, 0), 16, UDim.new(0.1, 0), 50, 4), dark)
	end
	-- Steg: breit, flach, abgerundet
	local deck = _part(view, platform, UDim.new(0.06, 0), 56, UDim.new(0.88, 0), 26, 8)
	_outline(deck, dark)
	-- Plattform-Kante oben in hellerer Farbe
	_part(deck, edge, UDim.new(0, 6), 3, UDim.new(1, -12), 5, 2)
	-- Nieten
	for _, rx in { 0.12, 0.38, 0.62, 0.88 } do
		local rivet = _part(deck, dark, UDim.new(rx, -3), 14, UDim.new(0, 6), 6, 3)
		rivet.Size = UDim2.fromOffset(6, 6)
	end
end

function StyleWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"STIL",
		UiTheme.COLORS.ACCENT_MAGENTA,
		UDim2.fromOffset(700, 350)
	)
	-- Studs-Stil (Welle 8): Rahmen, X-Knopf und Reiter aus den eigenen Bildern; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK,
		UiTheme.phoneSize(30, 10)
	)
	local body = shell.body

	local skinPage = Instance.new("Frame")
	-- Titel stehen in einem Scrollbereich mit festen Kartenhoehen: acht Karten passen nicht in eine feste Seite
	local titlePage = Instance.new("ScrollingFrame")
	titlePage.BorderSizePixel = 0
	titlePage.ScrollBarThickness = 6
	titlePage.ScrollingDirection = Enum.ScrollingDirection.Y
	local pageList: { GuiObject } = { skinPage, titlePage }
	for _, page in pageList do
		page.BackgroundTransparency = 1
		page.Position = UDim2.fromOffset(0, 56)
		page.Size = UDim2.new(1, 0, 1, -56)
		page.ZIndex = 33
		page.Parent = body
	end

	local skins = {}
	for index, def in ipairs(DockSkinConfig.LIST) do
		local card = WindowKit.box(skinPage, UiTheme.COLORS.BG_CARD)
		card.Position = UDim2.new((index - 1) * 0.2, 3, 0, 0)
		card.Size = UDim2.new(0.2, -6, 1, -4)
		WindowKit.outline(card)
		local cardSkin = if studsWindow then StudsUi.skin(card, "karte_01", 230) else nil
		_dockPreview(card, def.craneColor, def.platformColor)
		WindowKit.label(card, SKIN_NAMES[def.id] or def.name, 20, 116, 40)
		local button = WindowKit.button(card, "", UiTheme.COLORS.ACCENT_SUCCESS)
		button.Position = UDim2.new(0, 6, 1, -62)
		button.Size = UDim2.new(1, -12, 0, 54)
		button.Activated:Connect(function()
			Remotes.get("BuyOrEquipDockSkin"):FireServer(def.id)
		end)
		if cardSkin then
			StudsUi.inset(card, 12)
		end
		skins[def.id] = { button = button, cost = def.cost, studs = cardSkin ~= nil }
	end

	local titles = {}
	local titleText: { [string]: string } = {}
	local slot = 0
	for _, def in ipairs(AchievementConfig.LIST) do
		-- ein Titel fuer etwas, das abgeschaltet ist, waere nie erreichbar
		if def.id == "SeasonTier10" and not FeatureFlags.SEASON_PASS then
			continue
		end
		-- Stufen-Erfolge ohne Titel stehen im Sammel-Buch
		if def.titleReward == "" then
			continue
		end
		slot += 1
		local card = WindowKit.box(titlePage, UiTheme.COLORS.BG_CARD)
		card.Position = UDim2.new(((slot - 1) % 4) * 0.25, 4, 0, ((slot - 1) // 4) * 132)
		card.Size = UDim2.new(0.25, -12, 0, 126)
		WindowKit.outline(card)
		WindowKit.label(card, def.name, 17, 4, 20).TextColor3 = def.color
		WindowKit.label(card, def.desc, 17, 24, 32) -- 14 war am Handy unter 13 Pixel
		local button = WindowKit.button(card, "", UiTheme.COLORS.BG_ELEVATED)
		button.Position = UDim2.new(0, 6, 1, -58)
		button.Size = UDim2.new(1, -12, 0, 54)
		button.TextSize = 17
		button.Activated:Connect(function()
			-- der Server kennt den Titeltext (titleReward), nicht die Aufgaben-Nummer
			Remotes.get("EquipTitle"):FireServer(def.titleReward)
		end)
		titles[def.id] = button
		titleText[def.id] = def.titleReward
	end

	titlePage.CanvasSize = UDim2.fromOffset(0, math.ceil(slot / 4) * 132)

	local latest: Remotes.PlayerStatePayload? = nil
	local function render(): ()
		local state = latest
		local owned = if state and state.ownedDockSkins then state.ownedDockSkins else {}
		local equipped = if state and state.equippedDockSkin
			then state.equippedDockSkin
			else "IndustrialDefault"
		local cash = if state then state.cash else 0
		for id, skin in skins do
			local has = owned[id] == true or skin.cost == 0
			-- zu teuer sieht anders aus als kaufbar: "noch $X" wie im Shop
			skin.button.Text = if equipped == id
				then "Aktiv"
				elseif has then "Nehmen"
				elseif cash >= skin.cost then "$" .. WindowKit.money(skin.cost)
				else "noch $" .. WindowKit.money(skin.cost - cash)
			-- Anlegen ist tuerkis, Kaufen gruen
			skin.button.BackgroundColor3 = if has
				then UiTheme.COLORS.ACCENT_CYAN
				else UiTheme.COLORS.ACCENT_SUCCESS
			WindowKit.setClickable(
				skin.button,
				equipped ~= id and (has or cash >= skin.cost),
				if equipped == id then UiTheme.COLORS.ACCENT_GOLD else nil
			)
			-- auf dem goldenen Schild der Karte waere goldene Schrift unlesbar
			if skin.studs and equipped == id then
				skin.button.TextColor3 = UiTheme.COLORS.INK
				for _, part in skin.button:GetDescendants() do
					if part:IsA("TextLabel") then
						part.TextColor3 = UiTheme.COLORS.INK
					end
				end
			end
		end
		local unlocked = if state and state.unlockedAchievements
			then state.unlockedAchievements
			else {}
		for id, button in titles do
			local active = state ~= nil and state.equippedTitle == titleText[id]
			local has = unlocked[id] == true
			button.Text = if active then "Aktiv" elseif has then "Nehmen" else "noch nicht"
			button.BackgroundColor3 = UiTheme.COLORS.ACCENT_CYAN
			WindowKit.setClickable(
				button,
				has and not active,
				if active then UiTheme.COLORS.ACCENT_GOLD else nil
			)
		end
	end

	local studsTabs: { [number]: (active: boolean) -> () } = {}
	local choose = WindowKit.tabs(
		body,
		{ "DOCK", "TITEL" },
		UiTheme.COLORS.ACCENT_MAGENTA,
		function(index: number)
			skinPage.Visible = index == 1
			titlePage.Visible = index == 2
			for i, setTab in studsTabs do
				setTab(i == index)
			end
		end
	)
	if studsWindow then
		studsTabs = StudsUi.skinTabs(body, 2, UiTheme.COLORS.INK, UiTheme.COLORS.TEXT_MAIN)
	end

	return {
		shell = shell,
		updateState = function(state: Remotes.PlayerStatePayload): ()
			latest = state
			if shell.isVisible() then
				render()
			end
		end,
		open = function(): ()
			choose(1)
			render()
			shell.setVisible(true)
		end,
	}
end

return StyleWindow
