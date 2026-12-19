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
		local size = UiTheme.phoneSize(56, 42)
		-- Feste, ueberlappungsfreie Kartenpositionen fuer alle 10 Inseln
		local MAP_POS: { [string]: Vector2 } = {
			Harbor = Vector2.new(0.11, 0.24),
			Home = Vector2.new(0.30, 0.48),
			GearDesert = Vector2.new(0.49, 0.22),
			AcidSwamp = Vector2.new(0.49, 0.72),
			IceFactory = Vector2.new(0.68, 0.72),
			LavaForge = Vector2.new(0.68, 0.22),
			SkyArchipelago = Vector2.new(0.86, 0.20),
			AbyssWreck = Vector2.new(0.15, 0.72),
			NeonRuins = Vector2.new(0.86, 0.48),
			ReactorCore = Vector2.new(0.86, 0.76),
			Foundry = Vector2.new(0.32, 0.76),
		}
		local ZONE_ICON: { [string]: string } = {
			Harbor = "icon_zone_harbor",
			Home = "icon_vip_crown",
			Foundry = "icon_zone_lava",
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
		local posMap: { [string]: Vector2 } = {}
		for i, z in ipairs(zones) do
			posMap[z.id] = MAP_POS[z.id]
				or Vector2.new(0.12 + ((i - 1) % 5) * 0.19, 0.28 + ((i - 1) // 5) * 0.42)
		end
		local links = {
			{ "Harbor", "Home" },
			{ "Home", "GearDesert" },
			{ "Home", "AcidSwamp" },
			{ "Home", "AbyssWreck" },
			{ "GearDesert", "LavaForge" },
			{ "AcidSwamp", "IceFactory" },
			{ "LavaForge", "SkyArchipelago" },
			{ "LavaForge", "NeonRuins" },
			{ "IceFactory", "ReactorCore" },
			{ "NeonRuins", "ReactorCore" },
		}
		for _, pair in ipairs(links) do
			local p1, p2 = posMap[pair[1]], posMap[pair[2]]
			if p1 and p2 then
				local line = Instance.new("Frame")
				line.Name = "MapLink"
				line.AnchorPoint = Vector2.new(0.5, 0.5)
				local mid = (p1 + p2) * 0.5
				local delta = p2 - p1
				local dist = math.sqrt((delta.X * 720) ^ 2 + (delta.Y * 320) ^ 2)
				line.Position = UDim2.fromScale(mid.X, mid.Y)
				line.Size = UDim2.fromOffset(dist, 4)
				line.Rotation = math.deg(math.atan2(delta.Y * 320, delta.X * 720))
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
			node.BackgroundTransparency = if locked then 0.25 else 0
			node.ZIndex = 36
			node.ClipsDescendants = false
			StudsUiKit.createIcon(
				node,
				if locked then "icon_status_lock" else (ZONE_ICON[z.id] or "icon_zone_secret"),
				UDim2.fromOffset(math.round(size * 0.78), math.round(size * 0.78)),
				UDim2.fromScale(0.11, 0.11),
				38
			)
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
				z.name,
				UiTheme.phoneSize(13, 12),
				size,
				UiTheme.phoneSize(18, 16)
			)
			label.Position = UDim2.new(0.5, 0, 1, 2)
			label.AnchorPoint = Vector2.new(0.5, 0)
			label.Size = UDim2.fromOffset(size + 96, UiTheme.phoneSize(18, 16))
			label.TextWrapped = false
			label.TextTruncate = Enum.TextTruncate.AtEnd
			label.TextStrokeTransparency = 0
			label.TextStrokeColor3 = COLORS.OUTLINE
			if z.cashMult and z.cashMult > 1 then
				local chip = WindowKit.box(node, StudsUiKit.PALETTE.BG_VOID)
				chip.AnchorPoint = Vector2.new(0.5, 1)
				chip.Position = UDim2.new(0.5, 0, 0, -2)
				chip.Size = UDim2.fromOffset(40, 16)
				chip.ZIndex = 39
				WindowKit.outline(chip)
				local multLbl =
					WindowKit.label(chip, string.format("%.1f×", z.cashMult), 11, 0, 16)
				multLbl.TextColor3 = StudsUiKit.PALETTE.ACCENT_GOLD
				multLbl.ZIndex = 40
			end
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
