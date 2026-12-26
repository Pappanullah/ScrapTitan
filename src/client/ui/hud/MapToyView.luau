--!strict

-- Spielzeug-Stil: eine Insel der Karte als bunte Kachel mit eigenem Bild. Nur Anzeige;
-- Zugang, Preis und Ziel entscheidet der Server.

local ToyUi = require(script.Parent.Parent:WaitForChild("ToyUi"))
local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local FeedbackController = require(
	script.Parent.Parent.Parent:WaitForChild("controllers"):WaitForChild("FeedbackController")
)

local MapToyView = {}

local SYMBOL: { [string]: string } = {
	Home = "kran",
	Harbor = "anker",
	Foundry = "barren",
	GearDesert = "duene",
	AcidSwamp = "flasche",
	IceFactory = "schneeflocke",
	LavaForge = "amboss",
	SkyArchipelago = "luftschiff",
	AbyssWreck = "krake",
	NeonRuins = "hochhaus",
	ReactorCore = "reaktor",
}

-- Meer unter den Inseln
function MapToyView.sea(frame: Frame): ()
	ToyUi.plate(frame, "blue", { radius = 18, height = 200, lip = 0, gloss = false })
end

local function _pill(
	node: TextButton,
	icon: string?,
	text: string,
	dark: boolean,
	height: number
): Frame
	local pill = Instance.new("Frame")
	pill.Name = "Status"
	pill.AutomaticSize = Enum.AutomaticSize.X
	pill.Size = UDim2.fromOffset(0, height)
	pill.BackgroundColor3 = if dark then ToyUi.INK else ToyUi.GOLD_TEXT
	pill.BackgroundTransparency = if dark then 0.2 else 0
	pill.BorderSizePixel = 0
	pill.ZIndex = node.ZIndex + 2
	pill.Parent = node
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = pill
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = pill
	if icon then
		local picture = ToyUi.icon(pill, icon, height)
		picture.LayoutOrder = 1
	end
	local word = ToyUi.label(pill, height - 7, if dark then ToyUi.WHITE else ToyUi.INK)
	word.LayoutOrder = 2
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromScale(0, 1)
	word.Text = text
	if not dark then
		for _, child in word:GetChildren() do
			child:Destroy()
		end
	end
	return pill
end

-- Hinweiszeile unter den Inseln: groesser und mit Kontur
function MapToyView.info(label: TextLabel, limit: UITextSizeConstraint): ()
	ToyUi.ink(label, 2)
	limit.MaxTextSize = UiTheme.phoneSize(26, 17)
end

-- Handy: das Fenster ist durch die Hoehe begrenzt, also Hinweis und Reise-Knopf rechts daneben
function MapToyView.phoneLayout(root: Frame, map: Frame, info: TextLabel, go: TextButton): ()
	if not UiTheme.phoneSize(false, true) then
		return
	end
	local side = 164
	root.Size = UDim2.fromOffset(750, root.Size.Y.Offset)
	map.Size = UDim2.new(1, -(side + 8), 1, 0)
	info.AnchorPoint = Vector2.new(1, 0)
	info.Position = UDim2.fromScale(1, 0)
	info.Size = UDim2.new(0, side, 1, -70)
	info.TextXAlignment = Enum.TextXAlignment.Center
	info.TextWrapped = true
	go.Size = UDim2.fromOffset(side, 62)
	go.TextWrapped = true
	go.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 20
	limit.MinTextSize = 14
	limit.Parent = go
end

-- zone: Eintrag aus dem Kartenstand des Servers
function MapToyView.tile(parent: Instance, zone: { [string]: any }, locked: boolean): TextButton
	local phone = UiTheme.phoneSize(false, true)
	local node = Instance.new("TextButton")
	node.Name = "Node_" .. zone.id
	node.AutoButtonColor = false
	node.Text = ""
	node.BorderSizePixel = 0
	node.ZIndex = 35
	node.Parent = parent
	if locked then
		ToyUi.plate(node, "gray", { radius = 16, height = 100 })
	else
		node.BackgroundColor3 = zone.color
		ToyUi.plate(node, "blue", { radius = 16, height = 100, shade = true })
	end
	UiTheme.addButtonJuice(node)

	-- eine Vorlage fuer beide Geraete: Bild oben, Name, Schild unten (am Handy nur kleiner)
	local size = if phone then 44 else 82
	local nameH = if phone then 18 else 24
	local pillH = if phone then 20 else 26
	local picture = ToyUi.icon(node, SYMBOL[zone.id] or "stern", size)
	picture.Name = "ZoneIcon"
	-- so gross, wie ueber Name und Schild Platz ist
	picture.AnchorPoint = Vector2.new(0.5, 0)
	picture.Position = UDim2.new(0.5, 0, 0, if phone then 2 else 4)
	picture.Size = UDim2.new(1, -12, 1, -(nameH + pillH + (if phone then 8 else 14)))
	local square = Instance.new("UIAspectRatioConstraint")
	square.DominantAxis = Enum.DominantAxis.Height
	square.AspectType = Enum.AspectType.FitWithinMaxSize
	square.Parent = picture
	local most = Instance.new("UISizeConstraint")
	most.MaxSize = Vector2.new(size, size)
	most.Parent = picture
	if locked then
		for _, child in picture:GetDescendants() do
			if child:IsA("ImageLabel") then
				child.ImageTransparency = 0.45
			end
		end
		local lock = ToyUi.icon(node, "schloss", if phone then 30 else 40)
		lock.AnchorPoint = Vector2.new(0.5, 0.5)
		lock.Position = if phone then UDim2.new(1, -8, 0, 6) else UDim2.new(1, -20, 0, 20)
		lock.ZIndex = node.ZIndex + 8
		for _, child in lock:GetDescendants() do
			if child:IsA("GuiObject") then
				child.ZIndex = lock.ZIndex
			end
		end
	end

	local name = ToyUi.label(node, 22)
	name.Name = "ZoneName"
	name.Text = zone.name
	ToyUi.fit(name, if phone then 18 else 23)
	name.AnchorPoint = Vector2.new(0.5, 1)
	name.Position = UDim2.new(0.5, 0, 1, -(pillH + (if phone then 5 else 9)))
	name.Size = UDim2.new(1, -8, 0, nameH)

	local height = pillH
	local pill: Frame
	if zone.here then
		pill = _pill(node, nil, "Du bist hier", false, height)
	elseif locked then
		if zone.done < zone.need then
			pill = _pill(node, "krake", string.format("%d/%d", zone.done, zone.need), true, height)
		else
			pill = _pill(node, nil, "Gesperrt", true, height)
		end
	elseif not zone.travel then
		pill = _pill(node, nil, "Zu Fuss", true, height)
	elseif not zone.seen then
		-- nur noch nie besucht: erreichbar, also bunt und ohne Schloss
		pill = _pill(node, nil, "Seilbahn", true, height)
	elseif zone.fee > 0 and zone.id ~= "Home" then
		pill = _pill(node, "muenze", "$" .. WindowKit.money(zone.fee), true, height)
	else
		pill = _pill(node, nil, "Hinreisen", true, height)
	end
	pill.AnchorPoint = Vector2.new(0.5, 1)
	pill.Position = UDim2.new(0.5, 0, 1, if phone then -5 else -10)
	-- nur das Bild ploppt: die Kachel selbst hat schon eine Druck-Bewegung
	ToyUi.pop(picture, 0.5)
	if locked then
		node.Activated:Connect(function()
			FeedbackController.playSfx("UI_DENY")
			ToyUi.shake(node)
		end)
	end
	return node
end

-- gewaehlte Insel: dicker goldener Rand
function MapToyView.select(node: TextButton, on: boolean): ()
	local rim = node:FindFirstChild("ToyInk")
	if not rim or not rim:IsA("UIStroke") then
		return
	end
	local picture = node:FindFirstChild("ZoneIcon")
	if on and rim.Thickness < 5 and picture and picture:IsA("GuiObject") then
		ToyUi.pop(picture, 0.6)
	end
	rim.Color = if on then ToyUi.GOLD_TEXT else ToyUi.INK
	rim.Thickness = if on then 6 else 3
end

return MapToyView
