--!strict

-- O76 P6: Sammelbuch mit drei Reitern und klarem Fortschritt.

local ui = script.Parent.Parent
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUi = require(script.Parent.Parent:WaitForChild("StudsUi"))
local ToyUi = require(ui:WaitForChild("ToyUi"))
local ToyWindow = require(ui:WaitForChild("ToyWindow"))
local IndexToyView = require(script.Parent:WaitForChild("IndexToyView"))

local IndexWindow = {}

export type Entry = {
	key: string,
	name: string,
	category: string,
	color: Color3,
	kind: string,
}

local TAB_NAMES = { "TEILE", "KERNE", "FARBEN" }

-- Geld-Bonus, wie ihn der Server vergibt (PlayerDataService.getIndexBonusPercent):
-- alle Funde zaehlen, die volle Stufe liegt bei 16
local MILESTONES = { { 4, 10 }, { 8, 25 }, { 16, 50 } }

-- Jedes Teil hat eine eigene Form aus wenigen Bausteinen: { x, y, Breite, Hoehe, Rundung, Drehung, hell }
type Shape = { { number } }
local CORE: Shape = {
	{ 3, 3, 40, 40, 0.5, 0, 0 },
	{ 12, 12, 22, 22, 0.15, 45, 1 },
	{ 18, 18, 10, 10, 0.5, 0, 0 },
}
local DROP: Shape = {
	{ 15, 9, 16, 16, 0.1, 45, 0 },
	{ 9, 15, 28, 28, 0.5, 0, 0 },
	{ 15, 23, 7, 9, 0.5, 30, 1 },
}
local SHAPES: { [string]: Shape } = {
	LegArmor_L = {
		{ 10, 3, 26, 26, 0.2, 0, 0 },
		{ 14, 26, 18, 18, 0.35, 0, 0 },
		{ 10, 13, 26, 5, 0, 0, 1 },
	},
	KneeCoil_L = {
		{ 19, 2, 8, 42, 0.4, 0, 0 },
		{ 7, 7, 32, 7, 0.5, 8, 1 },
		{ 7, 17, 32, 7, 0.5, 8, 1 },
		{ 7, 27, 32, 7, 0.5, 8, 1 },
		{ 7, 37, 32, 7, 0.5, 8, 1 },
	},
	FuelTank_BL = {
		{ 17, 1, 12, 8, 0.2, 0, 1 },
		{ 10, 7, 26, 37, 0.35, 0, 0 },
		{ 10, 21, 26, 7, 0, 0, 1 },
	},
	ShoulderPod_L = {
		{ 4, 14, 38, 28, 0.45, 0, 0 },
		{ 11, 4, 24, 24, 0.5, 0, 0 },
		{ 16, 9, 14, 14, 0.5, 0, 1 },
		{ 8, 32, 30, 6, 0.3, 0, 1 },
	},
	VentModule_T = {
		{ 4, 6, 38, 34, 0.15, 0, 0 },
		{ 9, 12, 28, 5, 0.5, 0, 1 },
		{ 9, 21, 28, 5, 0.5, 0, 1 },
		{ 9, 30, 28, 5, 0.5, 0, 1 },
	},
	GoldWing_L = {
		{ 4, 8, 40, 9, 0.5, -18, 0 },
		{ 4, 19, 34, 9, 0.5, -8, 1 },
		{ 5, 30, 26, 9, 0.5, 4, 0 },
		{ 2, 12, 10, 26, 0.5, 0, 0 },
	},
	AbyssalDrum_L = {
		{ 6, 10, 34, 27, 0.2, 0, 0 },
		{ 2, 8, 8, 31, 0.3, 0, 1 },
		{ 36, 8, 8, 31, 0.3, 0, 1 },
		{ 17, 17, 13, 13, 0.5, 0, 1 },
	},
}
-- Fangarm (Wurzel) und Zange der Rost-Krake
local ARM: Shape = {
	{ 8, 2, 22, 22, 0.35, 20, 0 },
	{ 17, 17, 18, 18, 0.35, 35, 0 },
	{ 27, 29, 14, 14, 0.5, 0, 0 },
	{ 14, 9, 8, 8, 0.5, 0, 1 },
}
local CLAW: Shape = {
	{ 17, 22, 13, 22, 0.3, 0, 0 },
	{ 6, 6, 12, 24, 0.5, -30, 0 },
	{ 28, 6, 12, 24, 0.5, 30, 0 },
	{ 18, 20, 10, 10, 0.5, 0, 1 },
}
local SHADOW = Color3.fromRGB(10, 12, 24)

local function _icon(card: Instance, entry: Entry, has: boolean): ()
	local holder = Instance.new("Frame")
	holder.Name = "Icon"
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.new(0.5, -23, 0, 6)
	holder.Size = UDim2.fromOffset(46, 46)
	holder.ZIndex = 34
	holder.Parent = card
	local krake = if string.match(entry.key, "^KrakeArm%dA$")
		then ARM
		elseif string.match(entry.key, "^KrakeArm%dB$") then CLAW
		else nil
	local shape = SHAPES[entry.key]
		or krake
		or (if entry.category == "Mutation" then DROP else CORE)
	for index, piece in ipairs(shape) do
		local color = if not has
			then SHADOW
			elseif piece[7] == 1 then entry.color:Lerp(Color3.new(1, 1, 1), 0.5)
			else entry.color
		local block = Instance.new("Frame")
		block.BackgroundColor3 = color
		block.BorderSizePixel = 0
		block.AnchorPoint = Vector2.new(0.5, 0.5)
		block.Position = UDim2.fromOffset(piece[1] + piece[3] / 2, piece[2] + piece[4] / 2)
		block.Size = UDim2.fromOffset(piece[3], piece[4])
		block.Rotation = piece[6]
		block.ZIndex = 34 + index
		block.Parent = holder
		Instance.new("UICorner", block).CornerRadius = UDim.new(piece[5], 0)
	end
	-- acht Fangarme haben dieselbe Form: die Nummer unterscheidet sie
	local arm = string.match(entry.key, "^KrakeArm(%d)[AB]$")
	if arm then
		local badge = WindowKit.box(holder, UiTheme.COLORS.BG_PANEL)
		badge.Position = UDim2.new(1, -8, 0, -2)
		badge.Size = UDim2.fromOffset(22, 22)
		badge.ZIndex = 46
		WindowKit.outline(badge)
		local number = WindowKit.label(badge, arm, 16, 0, 22)
		number.Position = UDim2.fromOffset(0, 0)
		number.Size = UDim2.fromScale(1, 1)
		number.ZIndex = 47
	end
	if not has then
		local mark = WindowKit.label(holder, "?", 26, 0, 46)
		mark.ZIndex = 45
	end
end

local function _tabOf(entry: Entry): number
	if entry.category == "Mutation" then
		return 3
	end
	return if entry.kind == "Core" then 2 else 1
end

local function _classic(shell: any, entries: { Entry }): any
	-- Studs-Stil (Welle 7): Rahmen, X-Knopf und Reiter; fehlt ein Bild, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK,
		UiTheme.phoneSize(40, 10)
	)
	local body = shell.body

	local progress = WindowKit.label(body, "", 18, 54, 24)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(0, 82)
	scroll.Size = UDim2.new(1, 0, 1, -82)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 8
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.ZIndex = 33
	scroll.Parent = body
	WindowKit.scrollHint(scroll)

	local grid = Instance.new("UIGridLayout")
	-- 80 hoch: die dritte Reihe schaut unten hervor, man sieht, dass es weitergeht
	grid.CellSize = UDim2.new(0.25, -12, 0, 80)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 4)
	padding.PaddingTop = UDim.new(0, 4)
	padding.Parent = scroll

	local discovered: { [string]: boolean } = {}
	local tab = 1

	local function render(): ()
		for _, child in ipairs(scroll:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end

		-- nur zaehlen, was man im Fenster auch sehen kann
		local found = 0
		for _, entry in entries do
			if discovered[entry.key] then
				found += 1
			end
		end
		for order, entry in ipairs(entries) do
			local has = discovered[entry.key] == true
			if _tabOf(entry) ~= tab then
				continue
			end
			-- Slot-Bilder getestet (Phase E): zu unruhig fuer 80 hohe Karten, bleibt gezeichnet
			local card = WindowKit.box(scroll, UiTheme.COLORS.BG_CARD)
			card.LayoutOrder = if has then order else 1000 + order
			WindowKit.outline(card)
			_icon(card, entry, has)
			-- leere Karten sagen, was zu tun ist
			local todo = if tab == 1
				then "Schneide es ab!"
				elseif tab == 2 then "Hol den Kern!"
				else "Noch nie gefunden"
			WindowKit.label(card, if has then entry.name else todo, 16, 48, 32)
		end

		local goal = ""
		for _, step in ipairs(MILESTONES) do
			if found < step[1] then
				goal = string.format("  ·  noch %d bis +%d%% Geld", step[1] - found, step[2])
				break
			end
		end
		progress.Text = if found == 0
			then "Schneide den Titan und finde Teile!"
			else string.format("Gefunden: %d von %d%s", found, #entries, goal)
	end

	local studsTabs: { [number]: (active: boolean) -> () } = {}
	local chooseTab = WindowKit.tabs(
		body,
		TAB_NAMES,
		UiTheme.COLORS.ACCENT_AMBER,
		function(index: number)
			tab = index
			scroll.CanvasPosition = Vector2.zero
			render()
			for i, setTab in studsTabs do
				setTab(i == index)
			end
		end
	)
	if studsWindow then
		for i = 1, #TAB_NAMES do
			local tabButton = body:FindFirstChild("Tab" .. tostring(i))
			local setTab = if tabButton and tabButton:IsA("TextButton")
				then StudsUi.skinTab(tabButton, UiTheme.COLORS.INK, UiTheme.COLORS.TEXT_MAIN)
				else nil
			if setTab then
				studsTabs[i] = setTab
			end
		end
	end

	return {
		shell = shell,
		updateState = function(state: any): ()
			discovered = state.discoveredIndex or {}
			if shell.isVisible() then
				render()
			end
		end,
		open = function(): ()
			shell.setVisible(true)
			chooseTab(1)
		end,
	}
end

function IndexWindow.create(parent: Instance, entries: { Entry })
	local toy = ToyUi.on()
	local shell = UiTheme.createModalShell(
		parent,
		"SAMMLUNG",
		UiTheme.COLORS.ACCENT_GOLD,
		if toy
			then UDim2.fromOffset(UiTheme.phoneSize(760, 640), UiTheme.phoneSize(500, 350))
			else UDim2.fromOffset(640, 350)
	)
	if ToyWindow.skin(shell, "violet", "buch") then
		return IndexToyView.build(shell, entries)
	end
	return _classic(shell, entries)
end

return IndexWindow
