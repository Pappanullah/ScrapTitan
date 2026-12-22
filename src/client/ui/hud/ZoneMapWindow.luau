--!strict
-- Weltausbau W1b: Karte der Inseln mit Schnellreise. Der Server entscheidet ueber Zugang, Preis und Ziel;
-- dieses Fenster zeigt nur an und schickt "travel <Zone>".

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local UiKit = require(script.Parent.Parent:WaitForChild("UiKit"))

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
}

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
function ZoneMapWindow.create(parent: Instance, api: Api): Handle
	local shell = UiTheme.createModalShell(
		parent,
		"KARTE",
		COLORS.ACCENT_CYAN,
		UDim2.fromOffset(UiTheme.phoneSize(820, 560), UiTheme.phoneSize(500, 330))
	)
	local body = shell.body
	-- unten steht nur eine Zeile und der Reise-Knopf: den Rest bekommen die Inseln
	local bottomH = UiTheme.phoneSize(64, 58)

	local mapFrame = WindowKit.box(body, Color3.fromRGB(22, 70, 120))
	mapFrame.Name = "Map"
	mapFrame.Size = UDim2.new(1, 0, 1, -(bottomH + 8))
	mapFrame.ClipsDescendants = true

	local info =
		WindowKit.label(body, "Tippe auf eine Insel.", UiTheme.phoneSize(20, 16), 0, bottomH)
	info.AnchorPoint = Vector2.new(0, 1)
	info.Position = UDim2.new(0, 4, 1, 0)
	info.Size = UDim2.new(1, -(UiTheme.phoneSize(210, 150) + 12), 0, bottomH)
	info.TextXAlignment = Enum.TextXAlignment.Left
	info.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = UiTheme.phoneSize(22, 20)
	limit.MinTextSize = 10
	limit.Parent = info

	local go = WindowKit.button(body, "Hinreisen", COLORS.ACCENT_SUCCESS)
	go.AnchorPoint = Vector2.new(1, 1)
	go.Position = UDim2.fromScale(1, 1)
	go.Size = UDim2.fromOffset(UiTheme.phoneSize(200, 144), math.max(52, bottomH - 10))
	go.Visible = false

	local zones: { { [string]: any } } = {}
	local selected: string? = nil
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
				local node = WindowKit.button(mapFrame, "", z.color)
				node.Name = "Node_" .. z.id
				-- kurze Zeile mittig setzen
				node.Position = UDim2.new(
					(column - 1 + (COLUMNS - #line) / 2) / COLUMNS,
					3,
					(row - 1) / rows,
					3
				)
				node.Size = UDim2.new(1 / COLUMNS, -6, 1 / rows, -6)
				node.BackgroundTransparency = if locked then 0.5 else 0
				local note = if z.here then "Du bist hier" elseif locked then "Gesperrt" else ""
				local iconName = ZONE_ICON[z.id]
				local iconSize = UiTheme.phoneSize(48, 38)
				if iconName and UiKit.image("Icon_" .. iconName) then
					local icon = UiKit.icon(node, iconName, "Map", iconSize)
					icon.AnchorPoint = Vector2.new(0, 0.5)
					icon.Position = UDim2.new(0, 4, 0.5, 0)
					icon.ZIndex = node.ZIndex + 1
					if icon:IsA("ImageLabel") and locked then
						icon.ImageTransparency = 0.2
					end
				end
				local label = WindowKit.label(node, z.name, UiTheme.phoneSize(18, 16), 0, 20)
				label.Size = UDim2.new(
					1,
					-(if iconName then iconSize + 9 else 6),
					if note == "" then 1 else 0.6,
					0
				)
				label.Position = UDim2.fromOffset(if iconName then iconSize + 6 else 3, 0)
				label.TextWrapped = true
				label.TextStrokeTransparency = 0
				label.TextStrokeColor3 = COLORS.OUTLINE
				if note ~= "" then
					local state = WindowKit.label(node, note, UiTheme.phoneSize(16, 15), 0, 20)
					state.Size = UDim2.new(1, -(if iconName then iconSize + 9 else 6), 0.4, 0)
					state.Position = UDim2.new(0, if iconName then iconSize + 6 else 3, 0.58, 0)
					state.TextColor3 = if z.here then COLORS.ACCENT_GOLD else COLORS.TEXT_DIM
					state.TextStrokeTransparency = 0
					state.TextStrokeColor3 = COLORS.OUTLINE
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
	end

	local function open(): ()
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
