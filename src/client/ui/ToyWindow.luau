--!strict

-- Spielzeug-Stil: gemeinsamer Fenster-Rahmen. Farbe und Symbol je Bereich, gestreifter Kopf, grosser
-- roter Schliessen-Knopf, dunkles Inhaltsfeld mit dem Bereichs-Symbol als leisem Motiv.
-- skin() gibt false zurueck, wenn der Schalter aus ist; dann bleibt der bisherige Look.

local ToyUi = require(script.Parent:WaitForChild("ToyUi"))

local ToyWindow = {}

-- schraege helle Streifen ueber einer Flaeche (Verlauf statt Bild)
local function _stripes(parent: GuiObject, zIndex: number): ()
	local sheet = Instance.new("Frame")
	sheet.Name = "ToyStripes"
	sheet.Position = UDim2.fromOffset(5, 5)
	sheet.Size = UDim2.new(1, -10, 1, -12)
	sheet.BackgroundColor3 = ToyUi.WHITE
	sheet.BorderSizePixel = 0
	sheet.ZIndex = zIndex
	sheet.Parent = parent
	Instance.new("UICorner", sheet).CornerRadius = UDim.new(0, 18)
	local points = { NumberSequenceKeypoint.new(0, 1) }
	for i = 0, 3 do
		local a = 0.08 + i * 0.24
		table.insert(points, NumberSequenceKeypoint.new(a, 1))
		table.insert(points, NumberSequenceKeypoint.new(a + 0.001, 0.82))
		table.insert(points, NumberSequenceKeypoint.new(a + 0.1, 0.82))
		table.insert(points, NumberSequenceKeypoint.new(a + 0.101, 1))
	end
	table.insert(points, NumberSequenceKeypoint.new(1, 1))
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 12
	gradient.Transparency = NumberSequence.new(points)
	gradient.Parent = sheet
end

local function _closeButton(button: TextButton): ()
	for _, child in button:GetChildren() do
		if not child:IsA("UIScale") then
			child:Destroy()
		end
	end
	button.Text = ""
	button.Size = UDim2.fromOffset(58, 58)
	button.Position = UDim2.new(1, -46, 0, -14)
	button.ZIndex = 40
	ToyUi.plate(button, "red", { radius = 16, height = 58, outline = 4, gloss = false })
	for _, layer in
		{
			{ color = ToyUi.INK, long = 36, thick = 15 },
			{ color = ToyUi.WHITE, long = 30, thick = 9 },
		}
	do
		for _, turn in { 45, -45 } do
			local arm = Instance.new("Frame")
			arm.AnchorPoint = Vector2.new(0.5, 0.5)
			arm.Position = UDim2.new(0.5, 0, 0.5, -3)
			arm.Size = UDim2.fromOffset(layer.long, layer.thick)
			arm.Rotation = turn
			arm.BackgroundColor3 = layer.color
			arm.BorderSizePixel = 0
			arm.ZIndex = if layer.color == ToyUi.WHITE then 42 else 41
			arm.Parent = button
			Instance.new("UICorner", arm).CornerRadius = UDim.new(1, 0)
		end
	end
end

-- shell: Ergebnis von UiTheme.createModalShell; vor dem Fuellen des Inhalts aufrufen
function ToyWindow.skin(shell: any, tone: string, icon: string, extraHeight: number?): boolean
	if not ToyUi.on() then
		return false
	end
	local root: Frame = shell.root
	local header: Frame = shell.header
	local title: TextLabel = shell.title
	local body: Frame = shell.body

	for _, child in root:GetChildren() do
		if child ~= header and child ~= body and not child:IsA("UIScale") then
			child:Destroy()
		end
	end
	root.Size =
		UDim2.fromOffset(root.Size.X.Offset + 20, root.Size.Y.Offset + 28 + (extraHeight or 0))
	ToyUi.plate(root, tone, { radius = 24, height = 200, outline = 4, gloss = false, lip = 8 })

	for _, child in header:GetChildren() do
		if child ~= title and child ~= shell.closeBtn then
			child:Destroy()
		end
	end
	header.BackgroundTransparency = 1
	header.Position = UDim2.new()
	header.Size = UDim2.new(1, 0, 0, 62)
	_stripes(header, 32)

	-- grosses Symbol ragt oben links ueber den Rahmen
	local picture = ToyUi.icon(header, icon, 92)
	picture.Name = "ToyHeadIcon"
	picture.Position = UDim2.fromOffset(32, 22)
	picture.Rotation = -6
	picture.ZIndex = 38
	for _, child in picture:GetDescendants() do
		if child:IsA("GuiObject") then
			child.ZIndex = 38
		end
	end

	for _, child in title:GetChildren() do
		if child:IsA("UIStroke") then
			child:Destroy()
		end
	end
	title.Position = UDim2.fromOffset(86, 1)
	title.Size = UDim2.new(1, -150, 0, 58)
	title.TextSize = 34
	title.TextColor3 = ToyUi.WHITE
	title.TextStrokeTransparency = 1
	title.ZIndex = 36
	ToyUi.ink(title, 3.5)

	_closeButton(shell.closeBtn)

	-- dunkles Feld hinter dem Inhalt
	body.Position = UDim2.fromOffset(22, 72)
	body.Size = UDim2.new(1, -44, 1, -94)
	local panel = Instance.new("Frame")
	panel.Name = "ToyPanel"
	panel.Position = UDim2.fromOffset(12, 62)
	panel.Size = UDim2.new(1, -24, 1, -76)
	panel.ZIndex = 31
	panel.ClipsDescendants = true
	panel.Parent = root
	ToyUi.plate(panel, "track", { radius = 18, height = 200, lip = 0, gloss = false })

	-- Motiv des Bereichs, so leise, dass keine Schrift darunter leidet
	local motif = ToyUi.icon(panel, icon, 230)
	motif.Name = "ToyMotif"
	motif.Position = UDim2.new(1, -90, 1, -70)
	motif.Rotation = -12
	motif.ZIndex = 31
	for _, child in motif:GetDescendants() do
		if child:IsA("ImageLabel") then
			child.ImageTransparency = 0.9
			child.ZIndex = 31
		elseif child:IsA("Frame") then
			child.BackgroundTransparency = 1
		end
	end
	return true
end

-- Geld oben im Fensterkopf: man sieht beim Kaufen, was man hat
function ToyWindow.moneyPill(header: Frame): TextLabel
	local pill = Instance.new("Frame")
	pill.Name = "ToyMoney"
	pill.AnchorPoint = Vector2.new(1, 0)
	pill.Position = UDim2.new(1, -66, 0, 13)
	pill.Size = UDim2.fromOffset(160, 36)
	pill.ZIndex = 36
	pill.Parent = header
	ToyUi.plate(pill, "night", { height = 36, radius = 18, gloss = false })
	ToyUi.icon(pill, "muenze", 46).Position = UDim2.new(0, 14, 0.5, -1)
	local word = ToyUi.label(pill, 22, ToyUi.GOLD_TEXT)
	word.Name = "Cash"
	word.Position = UDim2.fromOffset(38, -1)
	word.Size = UDim2.new(1, -46, 1, -2)
	ToyUi.fit(word, 24)
	return word
end

return ToyWindow
