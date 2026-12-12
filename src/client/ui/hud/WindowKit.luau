--!strict

-- O76 P6: gemeinsamer Baukasten der neuen Fenster (dicke Rander, grosse Karten, gruene Knopfe).

local UiTheme = require(script.Parent.Parent:WaitForChild("UiTheme"))

local WindowKit = {}

function WindowKit.label(
	parent: Instance,
	text: string,
	size: number,
	y: number,
	height: number
): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(4, y)
	label.Size = UDim2.new(1, -8, 0, height)
	label.Font = Enum.Font.FredokaOne
	label.Text = text
	label.TextSize = size
	label.TextWrapped = true
	label.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	label.ZIndex = 35
	label.Parent = parent
	return label
end

function WindowKit.outline(target: GuiObject): ()
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = UiTheme.COLORS.OUTLINE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

function WindowKit.box(parent: Instance, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.ZIndex = 34
	frame.Parent = parent
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
	return frame
end

function WindowKit.button(parent: Instance, text: string, color: Color3): TextButton
	local button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.BackgroundColor3 = color
	button.Font = Enum.Font.FredokaOne
	button.Text = text
	button.TextSize = 20
	button.TextWrapped = true
	button.TextColor3 = UiTheme.COLORS.TEXT_MAIN
	button.TextStrokeTransparency = 0.2
	button.ClipsDescendants = true
	button.ZIndex = 35
	button.Parent = parent
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 14)
	WindowKit.outline(button)
	UiTheme.addButtonJuice(button)
	return button
end

-- Preisknopf: gruen wenn bezahlbar, sonst bleibt er farbig und der Balken zeigt wie weit man ist.
function WindowKit.priceButton(parent: Instance): (TextButton, (cash: number, cost: number) -> ())
	local button = WindowKit.button(parent, "", UiTheme.COLORS.ACCENT_SUCCESS)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = UiTheme.COLORS.ACCENT_SUCCESS
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	fill.ZIndex = 36
	fill.Parent = button
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 14)

	local price = WindowKit.label(button, "", 22, 0, 0)
	price.Size = UDim2.new(1, -8, 1, 0)
	price.TextStrokeTransparency = 0.2
	price.ZIndex = 37

	return button,
		function(cash: number, cost: number): ()
			local enough = cash >= cost
			button.BackgroundColor3 = if enough
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
			fill.Visible = not enough
			fill.Size = UDim2.fromScale(math.clamp(cash / math.max(1, cost), 0, 1), 1)
			price.Text = if enough then "$" .. tostring(cost) else "noch $" .. tostring(cost - cash)
		end
end

-- Zeigt genau eine Seite und hebt ihren Reiter hervor. Gibt zurueck, womit man die Seite waehlt.
function WindowKit.tabs(
	body: Frame,
	names: { string },
	accent: Color3,
	onSelect: (index: number) -> ()
): (index: number) -> ()
	local buttons: { TextButton } = {}
	local function choose(index: number): ()
		for i, button in ipairs(buttons) do
			button.BackgroundColor3 = if i == index then accent else UiTheme.COLORS.BG_ELEVATED
		end
		onSelect(index)
	end
	for i, name in ipairs(names) do
		local button = WindowKit.button(body, name, UiTheme.COLORS.BG_ELEVATED)
		button.Name = "Tab" .. tostring(i)
		button.Position = UDim2.new((i - 1) / #names, 4, 0, 2)
		button.Size = UDim2.new(1 / #names, -8, 0, 48)
		button.Activated:Connect(function()
			choose(i)
		end)
		buttons[i] = button
	end
	return choose
end

-- Erst beim zweiten Druck (innerhalb von 3 s) passiert es: fuer Dinge, die man nicht zurueckholen kann.
function WindowKit.confirmClick(button: TextButton, action: () -> ()): ()
	local armed = 0
	button.Activated:Connect(function()
		if armed > os.clock() then
			armed = 0
			action()
			return
		end
		armed = os.clock() + 3
		local text = button.Text
		button.Text = "Sicher? Nochmal"
		task.delay(3, function()
			if button.Text == "Sicher? Nochmal" then
				button.Text = text
			end
		end)
	end)
end

return WindowKit
