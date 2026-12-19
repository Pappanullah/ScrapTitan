--!strict
-- Weltausbau W1b: Karte der Inseln mit Schnellreise. Der Server entscheidet ueber Zugang, Preis und Ziel;
-- dieses Fenster zeigt nur an und schickt "travel <Zone>".

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUiKit = require(script.Parent:WaitForChild("StudsUiKit"))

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
-- Welt-Ausschnitt der Karte (Studs): z laeuft nach rechts, x nach unten
local Z_MIN, Z_MAX = -640, 640
local X_MIN, X_MAX = -640, 680

function ZoneMapWindow.create(parent: Instance, api: Api): Handle
	local shell = UiTheme.createModalShell(
		parent,
		"KARTE",
		COLORS.ACCENT_CYAN,
		UDim2.fromOffset(UiTheme.phoneSize(820, 560), UiTheme.phoneSize(500, 330))
	)
	local body = shell.body
	local bottomH = UiTheme.phoneSize(90, 76)

	local mapFrame = WindowKit.box(body, Color3.fromRGB(22, 70, 120))
	mapFrame.Name = "Map"
	mapFrame.Size = UDim2.new(1, 0, 1, -(bottomH + 8))
	mapFrame.ClipsDescendants = true
	WindowKit.outline(mapFrame)
	StudsUiKit.applyStudBackdrop(mapFrame, 0.86, 34)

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
	StudsUiKit.applyButtonGloss(go, 0.65)
	StudsUiKit.attachMotion(go)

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

	local function draw(): ()
		for _, node in nodes do
			node:Destroy()
		end
		table.clear(nodes)
		local size = UiTheme.phoneSize(64, 44)
		local posMap: { [string]: Vector2 } = {}
		for _, z in zones do
			local u = (z.z - Z_MIN) / (Z_MAX - Z_MIN)
			local v = (z.x - X_MIN) / (X_MAX - X_MIN)
			posMap[z.id] = Vector2.new(0.06 + u * 0.88, 0.14 + v * 0.62)
		end
		-- Saubere Verbindungslinien zwischen Hauptinsel und ersten Zonen
		local links = {
			{ "Home", "Harbor" },
			{ "Home", "GearDesert" },
			{ "Home", "AcidSwamp" },
			{ "GearDesert", "LavaForge" },
			{ "AcidSwamp", "IceFactory" },
		}
		for _, pair in ipairs(links) do
			local p1, p2 = posMap[pair[1]], posMap[pair[2]]
			if p1 and p2 then
				local line = Instance.new("Frame")
				line.Name = "MapLink"
				line.AnchorPoint = Vector2.new(0.5, 0.5)
				local mid = (p1 + p2) * 0.5
				local delta = p2 - p1
				local dist = math.sqrt((delta.X * 720) ^ 2 + (delta.Y * 330) ^ 2)
				line.Position = UDim2.fromScale(mid.X, mid.Y)
				line.Size = UDim2.fromOffset(dist, 4)
				line.Rotation = math.deg(math.atan2(delta.Y * 330, delta.X * 720))
				line.BackgroundColor3 = Color3.fromRGB(115, 195, 255)
				line.BackgroundTransparency = 0.45
				line.BorderSizePixel = 0
				line.ZIndex = 34
				line.Parent = mapFrame
			end
		end
		for _, z in zones do
			local p = posMap[z.id]
			local locked = z.done < z.need or (z.travel and not z.seen)
			local node = WindowKit.button(mapFrame, "", z.color)
			node.Name = "Node_" .. z.id
			node.AnchorPoint = Vector2.new(0.5, 0.5)
			node.Position = UDim2.fromScale(p.X, p.Y)
			node.Size = UDim2.fromOffset(size, size)
			node.BackgroundTransparency = if locked then 0.35 else 0
			node.ZIndex = 36
			node.ClipsDescendants = false
			if locked then
				StudsUiKit.createIcon(
					node,
					"icon_status_lock",
					UDim2.fromOffset(math.round(size * 0.58), math.round(size * 0.58)),
					UDim2.fromScale(0.21, 0.21),
					38
				)
			end
			local corner = node:FindFirstChildOfClass("UICorner")
			if corner then
				corner.CornerRadius = UDim.new(1, 0)
			end
			local stroke = StudsUiKit.addOutline(node, if z.here then 4 else 3)
			if z.here then
				stroke.Color = StudsUiKit.PALETTE.ACCENT_GOLD
			end
			StudsUiKit.applyButtonGloss(node, 0.72)
			StudsUiKit.attachMotion(node)
			local label = WindowKit.label(
				node,
				if z.here then "★ " .. z.name else z.name,
				UiTheme.phoneSize(16, 16),
				size,
				UiTheme.phoneSize(22, 20)
			)
			label.Position = UDim2.new(0.5, 0, 1, 2)
			label.AnchorPoint = Vector2.new(0.5, 0)
			label.Size = UDim2.fromOffset(size + 110, UiTheme.phoneSize(22, 20))
			label.TextWrapped = false
			label.TextStrokeTransparency = 0
			label.TextStrokeColor3 = COLORS.OUTLINE
			node.Activated:Connect(function()
				selected = z.id
				refreshInfo()
			end)
			nodes[z.id] = node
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
