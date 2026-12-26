--!strict

-- Spielzeug-Stil: die Sammlung. Drei Reiter, ein Fortschrittsbalken und je Teil eine Karte mit
-- eigenem Bild. Nur Anzeige; was gefunden ist, sagt der Server.

local ui = script.Parent.Parent
local ToyUi = require(ui:WaitForChild("ToyUi"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local PartPictures = require(script.Parent:WaitForChild("PartPictures"))

local IndexToyView = {}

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

local function _frame(parent: Instance, position: UDim2, size: UDim2, z: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = position
	frame.Size = size
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end

local function _tabOf(entry: Entry): number
	if entry.category == "Mutation" then
		return 3
	end
	return if entry.kind == "Core" then 2 else 1
end

local function _card(grid: Instance, entry: Entry, has: boolean, order: number, height: number): ()
	local card = _frame(grid, UDim2.new(), UDim2.new(), 35)
	card.Name = entry.key
	card.LayoutOrder = order
	-- ohne Glanzstreifen: er laege sonst als heller Balken ueber dem Bild
	ToyUi.plate(
		card,
		if has then "blue" else "night",
		{ radius = 16, height = height, gloss = false }
	)

	local size = height - 48
	-- farbiger Schein hinter dem Bild: die Farbe des Teils
	local halo = _frame(card, UDim2.new(0.5, 0, 0, 4), UDim2.fromOffset(size, size), 36)
	halo.AnchorPoint = Vector2.new(0.5, 0)
	halo.BackgroundColor3 = if has then entry.color:Lerp(Color3.new(1, 1, 1), 0.45) else ToyUi.WHITE
	halo.BackgroundTransparency = if has then 0.45 else 0.82
	Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)
	local picture = _frame(card, UDim2.new(0.5, 0, 0, 4), UDim2.fromOffset(size, size), 37)
	picture.AnchorPoint = Vector2.new(0.5, 0)
	PartPictures.draw(picture, entry.key, entry.color, size, has)

	if not has then
		local mark = ToyUi.label(picture, math.floor(size * 0.5))
		mark.Text = "?"
		mark.ZIndex = 45
	end
	-- acht Fangarme haben fast dieselbe Form: die Nummer unterscheidet sie
	local arm = string.match(entry.key, "^KrakeArm(%d)[AB]$")
	if arm then
		local badge = _frame(card, UDim2.fromOffset(6, 6), UDim2.fromOffset(28, 28), 44)
		ToyUi.plate(badge, "orange", { height = 28, round = true, gloss = false })
		ToyUi.label(badge, 18).Text = arm
	end

	local todo = if _tabOf(entry) == 1
		then "Schneide es ab!"
		elseif _tabOf(entry) == 2 then "Hol den Kern!"
		else "Noch nie gefunden"
	local name = ToyUi.label(card, 18, if has then ToyUi.WHITE else ToyUi.GOLD_TEXT)
	name.Position = UDim2.new(0, 5, 1, -44)
	name.Size = UDim2.new(1, -10, 0, 40)
	name.TextWrapped = true
	name.Text = if has then entry.name else todo
	-- am Handy wird das Fenster verkleinert: dort groessere Schrift
	ToyUi.fit(name, UiTheme.phoneSize(18, 20))
	name.ZIndex = 44
end

function IndexToyView.build(shell: any, entries: { Entry })
	local body: Frame = shell.body

	local track = _frame(body, UDim2.fromOffset(6, 68), UDim2.new(1, -12, 0, 30), 34)
	local fill = _frame(track, UDim2.new(), UDim2.fromScale(0, 1), 35)
	ToyUi.bar(track, fill, "green", 30)
	local progress = ToyUi.label(track, 18)
	progress.ZIndex = 44

	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(0, 104)
	scroll.Size = UDim2.new(1, 0, 1, -104)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 8
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.ZIndex = 33
	scroll.Parent = body

	-- so hoch, dass die naechste Reihe unten hervorschaut
	local height = UiTheme.phoneSize(140, 132)
	local columns = UiTheme.phoneSize(5, 4)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(1 / columns, -10, 0, height)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 5)
	padding.PaddingRight = UDim.new(0, 10)
	padding.PaddingTop = UDim.new(0, 5)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.Parent = scroll

	local discovered: { [string]: boolean } = {}
	local tab = 1
	local shown = ""

	local function render(force: boolean?): ()
		local found = 0
		local marks = { tostring(tab) }
		for _, entry in entries do
			local has = discovered[entry.key] == true
			if has then
				found += 1
			end
			table.insert(marks, if has then "1" else "0")
		end
		-- die 3D-Bilder nur neu bauen, wenn sich wirklich etwas geaendert hat
		local signature = table.concat(marks)
		if signature == shown and not force then
			return
		end
		shown = signature

		for _, child in scroll:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		for order, entry in entries do
			if _tabOf(entry) == tab then
				local has = discovered[entry.key] == true
				_card(scroll, entry, has, if has then order else 1000 + order, height)
			end
		end

		local goal = ""
		for _, step in MILESTONES do
			if found < step[1] then
				goal = string.format("  ·  noch %d bis +%d%% Geld", step[1] - found, step[2])
				break
			end
		end
		fill.Size = UDim2.fromScale(found / math.max(1, #entries), 1)
		fill.Visible = found > 0
		progress.Text = if found == 0
			then "Schneide den Titan und finde Teile!"
			else string.format("Gefunden: %d von %d%s", found, #entries, goal)
	end

	local chooseTab = WindowKit.tabs(
		body,
		TAB_NAMES,
		UiTheme.COLORS.ACCENT_GOLD,
		function(index: number): ()
			tab = index
			scroll.CanvasPosition = Vector2.zero
			render(true)
		end
	)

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

return IndexToyView
