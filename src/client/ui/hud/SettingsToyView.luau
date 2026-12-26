--!strict

-- Spielzeug-Stil: Optionen als Kacheln mit Bild, grossem Schalter und Regler. Alles wird gespeichert.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local ui = script.Parent.Parent
local controllers = ui.Parent:WaitForChild("controllers")
local SettingsController = require(controllers:WaitForChild("SettingsController"))
local LanguageController = require(controllers:WaitForChild("LanguageController"))
local FeedbackController = require(controllers:WaitForChild("FeedbackController"))
local ToyUi = require(ui:WaitForChild("ToyUi"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))

local SettingsToyView = {}

type Entry = {
	title: string,
	key: string,
	icon: string,
	tone: string,
	slider: boolean?,
	-- der Schalter zeigt das Gegenteil des gespeicherten Werts ("Ton" gegen "MuteAudio")
	inverted: boolean?,
}

local SOUND: { Entry } = {
	{
		title = "Töne",
		key = "MuteAudio",
		icon = "ton",
		tone = "orange",
		inverted = true,
	},
	{
		title = "Effekte",
		key = "SfxVolume",
		icon = "stern",
		tone = "gold",
		slider = true,
	},
	{
		title = "Musik",
		key = "MusicVolume",
		icon = "note",
		tone = "violet",
		slider = true,
	},
}
local PICTURE: { Entry } = {
	{ title = "Sparmodus", key = "LowGfx", icon = "zahnrad", tone = "gray" },
	{
		title = "Wackeln",
		key = "DisableCameraShake",
		icon = "amboss",
		tone = "orange",
		inverted = true,
	},
	{
		title = "Trefferzahlen",
		key = "HideDamageNumbers",
		icon = "ziel",
		tone = "red",
		inverted = true,
	},
	{
		title = "Drohnen zeigen",
		key = "HideDrone",
		icon = "drohne",
		tone = "cyan",
		inverted = true,
	},
	{ title = "Ruhige Bilder", key = "ReducedMotion", icon = "herz", tone = "violet" },
}

local function _frame(parent: Instance, position: UDim2, size: UDim2, z: number): Frame
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = position
	frame.Size = size
	frame.ZIndex = z
	frame.Parent = parent
	return frame
end

local function _hit(parent: GuiObject, z: number): TextButton
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = z
	hit.Parent = parent
	return hit
end

-- Kachel mit Bild links; rechts daneben Platz fuer Name und Bedienung
local function _tile(
	page: Frame,
	index: number,
	rowHeight: number,
	icon: string,
	tone: string
): (Frame, number)
	local column, line = (index - 1) % 2, (index - 1) // 2
	local tile = _frame(
		page,
		UDim2.new(column * 0.5, 4, 0, line * (rowHeight + 8)),
		UDim2.new(0.5, -8, 0, rowHeight),
		34
	)
	ToyUi.plate(tile, "blue", { radius = 16, height = rowHeight })
	local side = math.min(rowHeight - 14, 76)
	local head =
		_frame(tile, UDim2.new(0, 7, 0.5, -side // 2 - 2), UDim2.fromOffset(side, side), 35)
	ToyUi.plate(head, tone, { radius = 12, height = side, lip = 3 })
	ToyUi.icon(head, icon, side - 6)
	return tile, side + 14
end

local function _title(tile: Frame, text: string, x: number, width: UDim2, y: UDim2): ()
	local label = ToyUi.label(tile, 22)
	label.Text = text
	label.Position = UDim2.new(0, x, y.Y.Scale, y.Y.Offset)
	label.Size = width
	label.TextXAlignment = Enum.TextXAlignment.Left
	ToyUi.fit(label, 22)
end

-- Schiebeschalter: gruen AN, dunkel AUS
local function _switch(tile: Frame, position: UDim2, read: () -> boolean, flip: () -> ()): () -> ()
	local track = _frame(tile, position, UDim2.fromOffset(92, 42), 36)
	track.AnchorPoint = Vector2.new(1, 0.5)

	local state = ToyUi.label(track, 18)
	state.Size = UDim2.new(0, 46, 1, -3)
	state.ZIndex = 44

	local knob = _frame(track, UDim2.fromOffset(4, 3), UDim2.fromOffset(34, 34), 42)
	knob.BackgroundTransparency = 0
	knob.BackgroundColor3 = ToyUi.WHITE
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	ToyUi.outline(knob, 3)

	local shown: boolean? = nil
	local function paint(animate: boolean?): ()
		local on = read()
		if on ~= shown then
			shown = on
			ToyUi.plate(
				track,
				if on then "green" else "night",
				{ radius = 21, height = 42, lip = 3, gloss = false }
			)
		end
		state.Text = if on then "AN" else "AUS"
		state.Position = UDim2.fromOffset(if on then 4 else 42, 0)
		local goal = UDim2.fromOffset(if on then 53 else 4, 3)
		if animate and ToyUi.motion() then
			TweenService
				:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Position = goal })
				:Play()
		else
			knob.Position = goal
		end
	end
	-- die ganze Kachel ist die Trefferflaeche
	_hit(tile, 48).Activated:Connect(function()
		flip()
		paint(true)
		FeedbackController.playSfx("UI_CLICK")
	end)
	paint()
	return function()
		paint()
	end
end

-- Regler 0 bis 100 %. Gemeldet wird beim Ziehen, gespeichert erst beim Loslassen.
local function _slider(
	tile: Frame,
	x: number,
	read: () -> number,
	change: (value: number, done: boolean) -> ()
): () -> ()
	local hit = _hit(tile, 48)
	hit.Position = UDim2.new(0, x, 0.42, 0)
	hit.Size = UDim2.new(1, -(x + 22), 0.58, 0)

	local track = _frame(hit, UDim2.new(0, 0, 0.5, -10), UDim2.new(1, 0, 0, 20), 37)
	local fill = _frame(track, UDim2.new(), UDim2.fromScale(0, 1), 38)
	ToyUi.bar(track, fill, "green", 20)

	local knob = _frame(track, UDim2.new(), UDim2.fromOffset(32, 32), 46)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.BackgroundTransparency = 0
	knob.BackgroundColor3 = ToyUi.WHITE
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	ToyUi.outline(knob, 3)

	local percent = ToyUi.label(tile, 18, ToyUi.GOLD_TEXT)
	percent.Position = UDim2.new(1, -64, 0, 4)
	percent.Size = UDim2.fromOffset(56, 30)

	local value = read()
	local function paint(): ()
		fill.Size = UDim2.fromScale(value, 1)
		fill.Visible = value > 0
		knob.Position = UDim2.fromScale(value, 0.5)
		percent.Text = string.format("%d%%", math.floor(value * 100 + 0.5))
	end

	local dragging: InputObject? = nil
	local function follow(x2: number): ()
		value =
			math.clamp((x2 - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		value = math.floor(value * 20 + 0.5) / 20
		paint()
		change(value, false)
	end
	hit.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = input
			follow(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		local active = dragging
		if not active then
			return
		end
		if
			input == active
			or (
				active.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
			)
		then
			follow(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if dragging and input.UserInputType == dragging.UserInputType then
			dragging = nil
			change(value, true)
			-- Klang erst beim Loslassen: so hoert man die neue Lautstaerke
			FeedbackController.playSfx("UI_CLICK")
		end
	end)
	paint()
	return function()
		value = read()
		paint()
	end
end

function SettingsToyView.build(shell: any)
	local body: Frame = shell.body
	local player = Players.LocalPlayer
	local repaint: { () -> () } = {}

	local pages: { Frame } = {}
	for i = 1, 2 do
		local page = _frame(body, UDim2.fromOffset(0, 66), UDim2.new(1, 0, 1, -66), 33)
		page.Visible = i == 1
		pages[i] = page
	end

	local function add(
		page: Frame,
		index: number,
		rowHeight: number,
		entry: Entry,
		tall: boolean
	): ()
		local tile, x = _tile(page, index, rowHeight, entry.icon, entry.tone)
		if tall then
			_title(tile, entry.title, x, UDim2.new(1, -(x + 8), 0, 30), UDim2.fromOffset(0, 4))
		else
			_title(tile, entry.title, x, UDim2.new(1, -(x + 100), 1, -4), UDim2.new())
		end
		if entry.slider then
			table.insert(
				repaint,
				_slider(tile, x + 18, function(): number
					local value = player:GetAttribute(entry.key)
					return if type(value) == "number" then value else 1
				end, function(value: number, done: boolean)
					if done then
						SettingsController.set(entry.key, value)
					else
						player:SetAttribute(entry.key, value)
					end
				end)
			)
		else
			table.insert(
				repaint,
				_switch(tile, UDim2.new(1, -8, if tall then 0.68 else 0.5, -2), function(): boolean
					return (player:GetAttribute(entry.key) == true) ~= (entry.inverted == true)
				end, function()
					SettingsController.set(entry.key, player:GetAttribute(entry.key) ~= true)
				end)
			)
		end
	end

	local tall = UiTheme.phoneSize(108, 98)
	for index, entry in SOUND do
		add(pages[1], index, tall, entry, true)
	end

	-- Sprache: ein grosser Knopf, der zwischen Deutsch und English wechselt
	local tile, x = _tile(pages[1], #SOUND + 1, tall, "leute", "green")
	_title(tile, "Sprache", x, UDim2.new(1, -(x + 8), 0, 30), UDim2.fromOffset(0, 4))
	local choose = WindowKit.button(tile, "", UiTheme.COLORS.ACCENT_SUCCESS)
	choose.Position = UDim2.new(0, x, 1, -(54 + 8))
	choose.Size = UDim2.new(1, -(x + 10), 0, 54)
	choose.ZIndex = 39
	local function paintLanguage(): ()
		choose.Text = if LanguageController.current() == "de" then "Deutsch" else "English"
	end
	choose.Activated:Connect(function()
		SettingsController.set(
			"Language",
			if LanguageController.current() == "de" then "en" else "de"
		)
		paintLanguage()
	end)
	table.insert(repaint, paintLanguage)

	local compact = UiTheme.phoneSize(72, 64)
	for index, entry in PICTURE do
		add(pages[2], index, compact, entry, false)
	end

	local chooseTab = WindowKit.tabs(
		body,
		{ "TON", "BILD" },
		UiTheme.COLORS.ACCENT_GOLD,
		function(index: number): ()
			for i, page in pages do
				page.Visible = i == index
			end
			ToyUi.pop(pages[index], 0.96)
		end
	)

	return {
		shell = shell,
		open = function(): ()
			chooseTab(1)
			for _, paint in repaint do
				paint()
			end
			shell.setVisible(true)
		end,
	}
end

return SettingsToyView
