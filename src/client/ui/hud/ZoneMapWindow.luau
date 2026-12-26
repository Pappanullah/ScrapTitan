--!strict
-- Weltausbau W1b: Karte der Inseln mit Schnellreise. Der Server entscheidet ueber Zugang, Preis und Ziel;
-- dieses Fenster zeigt nur an und schickt "travel <Zone>".

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local UiKit = require(script.Parent.Parent:WaitForChild("UiKit"))
local StudsUi = require(script.Parent.Parent:WaitForChild("StudsUi"))
local ToyWindow = require(script.Parent.Parent:WaitForChild("ToyWindow"))
local MapToyView = require(script.Parent:WaitForChild("MapToyView"))

-- Gebiet -> Bild (Icon_16_Zone...)
local ZONE_ICON: { [string]: string } = {
	Home = "ZoneSchrottinsel",
	Harbor = "ZoneHafen",
	Foundry = "ZoneDock",
	LavaForge = "ZoneMagma",
	IceFactory = "ZoneEis",
	SkyArchipelago = "ZoneHimmel",
	AbyssWreck = "ZoneAbgrundWrack",
	AcidSwamp = "ZoneMoor",
	NeonRuins = "ZoneSpielplatz",
	GearDesert = "ZoneWueste",
	-- kein eigenes Inselbild: der Titan-Kern passt zum Reaktor
	ReactorCore = "TitanKern",
}
-- gezeichnetes Ersatzsymbol, falls das Bild fehlt
local ZONE_FALLBACK: { [string]: string } = { ReactorCore = "GiftCore" }

local ZoneMapWindow = {}

export type Api = {
	fire: (action: string, id: string?) -> (),
}

export type Handle = {
	shell: UiTheme.ModalHandle,
	onState: (payload: { [string]: any }) -> (),
	open: () -> (),
	close: () -> (),
	toggle: () -> (),
}

local COLORS = UiTheme.COLORS

-- helle Kachelfarben (Himmel, Reaktor, Hafen) bekommen dunkle Schrift
local function _isLight(color: Color3): boolean
	return 0.299 * color.R + 0.587 * color.G + 0.114 * color.B > 0.62
end

-- eine Zeile der Statusflaeche: kleines gezeichnetes Symbol (oder keins) plus Text
local function _statusRow(
	block: Frame,
	order: number,
	height: number,
	icon: string?,
	text: string,
	color: Color3
): ()
	local row = Instance.new("Frame")
	row.Name = "Row" .. order
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, height)
	row.ZIndex = 37
	row.Parent = block
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = row
	local size = height - 2
	local symbol: GuiObject? = nil
	if icon == "lock" then
		symbol = WindowKit.lockIcon(row, size)
	elseif icon == "coin" then
		symbol = UiKit.icon(row, "14_Muenze", "GiftCoin", size)
	elseif icon == "core" then
		symbol = UiKit.icon(row, "TitanKern", "GiftCore", size)
	elseif icon == "open" and UiKit.image("Icon_16_Entsperrt") then
		symbol = UiKit.icon(row, "16_Entsperrt", "Gear", size)
	end
	if symbol then
		symbol.LayoutOrder = 1
		symbol.ZIndex = 38
	end
	if text ~= "" then
		local label = Instance.new("TextLabel")
		label.LayoutOrder = 2
		label.BackgroundTransparency = 1
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromOffset(0, height)
		label.Font = Enum.Font.FredokaOne
		label.TextSize = math.max(12, height - 5)
		label.Text = text
		label.TextColor3 = color
		label.ZIndex = 38
		label.Parent = row
	end
end

function ZoneMapWindow.create(parent: Instance, api: Api): Handle
	local shell = UiTheme.createModalShell(
		parent,
		"KARTE",
		COLORS.ACCENT_CYAN,
		UDim2.fromOffset(UiTheme.phoneSize(820, 560), UiTheme.phoneSize(500, 330))
	)
	-- Studs-Stil (Welle 4): Rahmen, X-Knopf und Reise-Knopf aus den eigenen Bildern; fehlt eins, bleibt der alte Look
	local toy = ToyWindow.skin(shell, "cyan", "karte", UiTheme.phoneSize(40, 0))
	local studsWindow = not toy
		and StudsUi.skinWindow(
			shell.root,
			shell.header,
			shell.title,
			shell.closeBtn,
			shell.body,
			COLORS.INK
		)
	local body = shell.body
	-- unten steht nur eine Zeile und der Reise-Knopf: den Rest bekommen die Inseln
	local bottomH = UiTheme.phoneSize(48, 52)

	local mapFrame = WindowKit.box(body, Color3.fromRGB(22, 70, 120))
	mapFrame.Name = "Map"
	mapFrame.Size = UDim2.new(1, 0, 1, -(bottomH + 8))
	mapFrame.ClipsDescendants = true
	if toy then
		MapToyView.sea(mapFrame)
	end

	-- schmale Hinweiszeile statt grossem leeren Fussbereich
	local info =
		WindowKit.label(body, "Tippe auf eine Insel.", UiTheme.phoneSize(18, 15), 0, bottomH)
	info.AnchorPoint = Vector2.new(0, 1)
	info.Position = UDim2.new(0, 4, 1, 0)
	info.Size = UDim2.new(1, -(UiTheme.phoneSize(210, 150) + 12), 0, bottomH)
	info.TextXAlignment = Enum.TextXAlignment.Left
	info.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = UiTheme.phoneSize(20, 17)
	limit.MinTextSize = UiTheme.phoneSize(10, 14)
	limit.Parent = info
	if toy then
		MapToyView.info(info, limit)
	end

	local go = WindowKit.button(body, "Hinreisen", COLORS.ACCENT_SUCCESS)
	go.AnchorPoint = Vector2.new(1, 1)
	go.Position = UDim2.fromScale(1, 1)
	go.Size = UDim2.fromOffset(UiTheme.phoneSize(200, 144), bottomH - 2)
	if studsWindow then
		StudsUi.skinTextButton(go, COLORS.INK, bottomH - 2)
	end
	go.Visible = false
	if toy then
		MapToyView.phoneLayout(shell.root, mapFrame, info, go)
	end

	local zones: { { [string]: any } } = {}
	local selected: string? = nil
	local travelTo: string? = nil
	local nodes: { [string]: TextButton } = {}

	local function selectedEntry(): { [string]: any }?
		for _, z in zones do
			if z.id == selected then
				return z
			end
		end
		return nil
	end

	local function refreshInfo(): ()
		local z = selectedEntry()
		go.Visible = false
		-- gewaehlte Insel: goldener Rand
		for id, node in nodes do
			if toy then
				MapToyView.select(node, id == selected)
				continue
			end
			local rim = node:FindFirstChildOfClass("UIStroke")
			if rim then
				rim.Color = if id == selected then COLORS.ACCENT_GOLD else COLORS.OUTLINE
			end
		end
		if not z then
			info.Text = "Tippe auf eine Insel."
			return
		end
		if z.here then
			info.Text = string.format("%s: Du bist hier.", z.name)
		elseif not z.travel then
			info.Text = string.format("%s: Zu Fuss ueber die Bruecke oder den Pier.", z.name)
		elseif z.done < z.need then
			info.Text = string.format(
				"%s: Erst %d Titanen besiegen (%d/%d)",
				z.name,
				z.need,
				z.done,
				z.need
			)
		elseif not z.seen then
			info.Text = string.format("%s: Noch nie besucht. Erst mit der Seilbahn hin.", z.name)
		else
			go.Visible = true
			local price = if z.fee > 0 and z.id ~= "Home"
				then string.format("Hinreisen $%d", z.fee)
				else "Hinreisen"
			go.Text = price
			info.Text = string.format("%s: Schnellreise bereit.", z.name)
		end
	end

	-- festes Raster statt echter Weltkoordinaten: dort lagen Inseln uebereinander.
	-- Zeilen nach Nord/Sued, in der Zeile nach West/Ost, so bleibt die Lage grob erhalten.
	local COLUMNS = 4
	local function draw(): ()
		for _, node in nodes do
			node:Destroy()
		end
		table.clear(nodes)
		local sorted = table.clone(zones)
		table.sort(sorted, function(a, b)
			return a.x < b.x
		end)
		local rows = math.max(1, math.ceil(#sorted / COLUMNS))
		local small = UiTheme.isSmallScreen()
		local iconSize = UiTheme.phoneSize(52, 30)
		local nameX = iconSize + 14
		local statusH = UiTheme.phoneSize(22, 17)
		for row = 1, rows do
			local line = {}
			for index = (row - 1) * COLUMNS + 1, math.min(row * COLUMNS, #sorted) do
				table.insert(line, sorted[index])
			end
			table.sort(line, function(a, b)
				return a.z < b.z
			end)
			for column, z in line do
				local locked = z.done < z.need or (z.travel and not z.seen)
				if toy then
					local tile = MapToyView.tile(mapFrame, z, z.done < z.need)
					local gap = UiTheme.phoneSize(6, 3)
					tile.Position = UDim2.new(
						(column - 1 + (COLUMNS - #line) / 2) / COLUMNS,
						gap,
						(row - 1) / rows,
						gap
					)
					tile.Size = UDim2.new(1 / COLUMNS, -2 * gap, 1 / rows, -2 * gap)
					tile.Activated:Connect(function()
						selected = z.id
						refreshInfo()
					end)
					nodes[z.id] = tile
					continue
				end
				-- eine Vorlage fuer alle Inseln: Symbol links, Name oben, Status unten.
				-- Gesperrte Kacheln sind alle gleich entsaettigt.
				local node = Instance.new("TextButton")
				node.Name = "Node_" .. z.id
				node.AutoButtonColor = false
				node.Text = ""
				node.BorderSizePixel = 0
				node.BackgroundColor3 = if locked
					then (z.color :: Color3):Lerp(COLORS.BG_ELEVATED, 0.82)
					else z.color
				node.ZIndex = 35
				node.ClipsDescendants = true
				node.Parent = mapFrame
				Instance.new("UICorner", node).CornerRadius = UDim.new(0, 14)
				WindowKit.outline(node)
				UiTheme.addButtonJuice(node)
				-- kurze Zeile mittig setzen
				node.Position = UDim2.new(
					(column - 1 + (COLUMNS - #line) / 2) / COLUMNS,
					3,
					(row - 1) / rows,
					3
				)
				node.Size = UDim2.new(1 / COLUMNS, -6, 1 / rows, -6)

				-- Symbol: fester Platz links, jede Insel hat eines
				local icon = UiKit.icon(
					node,
					ZONE_ICON[z.id] or "Karte",
					ZONE_FALLBACK[z.id] or "Map",
					iconSize
				)
				icon.Name = "ZoneIcon"
				icon.AnchorPoint = Vector2.new(0, 0.5)
				icon.Position = UDim2.new(0, 8, 0.5, 0)
				icon.ZIndex = 36
				if locked and icon:IsA("ImageLabel") then
					icon.ImageTransparency = 0.4
				end

				-- Name: immer oben an derselben Stelle; helle Kacheln dunkle Schrift, sonst weiss mit Kontur
				local light = not locked and _isLight(z.color)
				local name = Instance.new("TextLabel")
				name.Name = "ZoneName"
				name.BackgroundTransparency = 1
				name.Position = UDim2.new(0, nameX, 0.06, 0)
				name.Size = UDim2.new(1, -(nameX + 6), 0.5, 0)
				name.Font = Enum.Font.FredokaOne
				name.Text = z.name
				name.TextScaled = true
				name.TextWrapped = true
				name.TextXAlignment = Enum.TextXAlignment.Left
				name.TextYAlignment = Enum.TextYAlignment.Top
				name.ZIndex = 36
				name.TextColor3 = if light
					then COLORS.BG_VOID
					elseif locked then COLORS.TEXT_DIM
					else COLORS.TEXT_MAIN
				name.Parent = node
				local nameLimit = Instance.new("UITextSizeConstraint")
				nameLimit.MaxTextSize = UiTheme.phoneSize(22, 16)
				nameLimit.MinTextSize = UiTheme.phoneSize(10, 14)
				nameLimit.Parent = name
				if not light then
					local outline = Instance.new("UIStroke")
					outline.Thickness = 2
					outline.Color = COLORS.OUTLINE
					outline.Parent = name
				end

				-- Status: dunkle Marke unten, darin Symbol und Text
				local block = Instance.new("Frame")
				block.Name = "Status"
				block.AnchorPoint = Vector2.new(0, 1)
				block.Position = UDim2.new(0, nameX, 1, -6)
				block.AutomaticSize = Enum.AutomaticSize.XY
				block.Size = UDim2.fromOffset(0, 0)
				block.BackgroundColor3 = COLORS.OUTLINE
				block.BackgroundTransparency = 0.35
				block.BorderSizePixel = 0
				block.ZIndex = 36
				block.Parent = node
				Instance.new("UICorner", block).CornerRadius = UDim.new(0, 8)
				local blockPad = Instance.new("UIPadding")
				blockPad.PaddingLeft = UDim.new(0, 6)
				blockPad.PaddingRight = UDim.new(0, 6)
				blockPad.PaddingTop = UDim.new(0, 2)
				blockPad.PaddingBottom = UDim.new(0, 2)
				blockPad.Parent = block
				local blockLayout = Instance.new("UIListLayout")
				blockLayout.SortOrder = Enum.SortOrder.LayoutOrder
				blockLayout.Parent = block
				if z.here then
					_statusRow(
						block,
						1,
						statusH,
						nil,
						if small then "Hier" else "Du bist hier",
						COLORS.ACCENT_GOLD
					)
				elseif locked then
					_statusRow(block, 1, statusH, "lock", "Gesperrt", COLORS.TEXT_DIM)
					-- Grund: so viele Titanen fehlen noch (am kleinen Handy steht er in der Infozeile)
					if z.done < z.need and not small then
						_statusRow(
							block,
							2,
							statusH,
							"core",
							string.format("%d/%d", z.done, z.need),
							COLORS.TEXT_DIM
						)
					end
				elseif not z.travel then
					_statusRow(block, 1, statusH, "open", "", COLORS.TEXT_MAIN)
				elseif z.fee > 0 and z.id ~= "Home" then
					_statusRow(
						block,
						1,
						statusH,
						"coin",
						"$" .. WindowKit.money(z.fee),
						COLORS.TEXT_MAIN
					)
				else
					_statusRow(block, 1, statusH, "open", "Hinreisen", COLORS.TEXT_MAIN)
				end

				node.Activated:Connect(function()
					selected = z.id
					refreshInfo()
				end)
				nodes[z.id] = node
			end
		end
	end

	go.Activated:Connect(function()
		if selected then
			travelTo = selected
			api.fire("travel", selected)
		end
	end)

	local function onState(payload: { [string]: any }): ()
		if payload.kind ~= "map" or type(payload.zones) ~= "table" then
			return
		end
		zones = payload.zones
		draw()
		refreshInfo()
		-- angekommen: Karte zu, sonst bliebe ein Tipp zu viel
		for _, z in zones do
			if z.id == travelTo and z.here then
				travelTo = nil
				shell.setVisible(false)
			end
		end
	end

	local function open(): ()
		travelTo = nil
		shell.setVisible(true)
		api.fire("state", nil)
	end
	local function close(): ()
		shell.setVisible(false)
	end

	return {
		shell = shell,
		onState = onState,
		open = open,
		close = close,
		toggle = function()
			if shell.isVisible() then
				close()
			else
				open()
			end
		end,
	}
end

return ZoneMapWindow
