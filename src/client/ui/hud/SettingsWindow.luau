--!strict

-- O76 D: Optionen als Zeilen mit Schiebeschaltern und Reglern. Alles wird gespeichert.

local Players = game:GetService("Players")

local ui = script.Parent.Parent
local controllers = ui.Parent:WaitForChild("controllers")
local SettingsController = require(controllers:WaitForChild("SettingsController"))
local LanguageController = require(controllers:WaitForChild("LanguageController"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))
local StudsUi = require(ui:WaitForChild("StudsUi"))
local ToyWindow = require(ui:WaitForChild("ToyWindow"))
local SettingsToyView = require(script.Parent:WaitForChild("SettingsToyView"))

local SettingsWindow = {}

type Entry = {
	title: string,
	key: string,
	slider: boolean?,
	-- der Schalter zeigt das Gegenteil des gespeicherten Werts ("Ton" gegen "MuteAudio")
	inverted: boolean?,
}

-- zwei Reiter statt neun Zeilen auf einmal: grosse Abstaende, wenig zu lesen
local PAGES: { { Entry } } = {
	{
		{ title = "Töne", key = "MuteAudio", inverted = true },
		{ title = "Effekte", key = "SfxVolume", slider = true },
		{ title = "Musik", key = "MusicVolume", slider = true },
	},
	{
		{ title = "Sparmodus", key = "LowGfx" },
		{ title = "Wackeln", key = "DisableCameraShake", inverted = true },
		{ title = "Trefferzahlen", key = "HideDamageNumbers", inverted = true },
		{ title = "Drohnen zeigen", key = "HideDrone", inverted = true },
		{ title = "Ruhige Bilder", key = "ReducedMotion" },
	},
}
-- zwei Spalten; die Zeilen liegen 14 Pixel auseinander
local ROW_STEP = 70

local function _place(row: Frame, index: number): ()
	row.Position = UDim2.new(((index - 1) % 2) * 0.5, 4, 0, 6 + ((index - 1) // 2) * ROW_STEP)
	row.Size = UDim2.new(0.5, -8, 0, 56)
end

-- alter Aufbau (Studs-Stil), falls der Spielzeug-Stil aus ist
local function _classic(shell: any)
	-- Studs-Stil (Welle 6): Rahmen, X-Knopf, Reiter und Sprach-Knopf aus den eigenen Bildern; fehlt eins, bleibt der alte Look
	local studsWindow = StudsUi.skinWindow(
		shell.root,
		shell.header,
		shell.title,
		shell.closeBtn,
		shell.body,
		UiTheme.COLORS.INK
	)
	local player = Players.LocalPlayer
	local repaint: { () -> () } = {}

	local pages: { Frame } = {}
	for i = 1, #PAGES do
		local page = Instance.new("Frame")
		page.Name = "Page" .. tostring(i)
		page.BackgroundTransparency = 1
		page.Position = UDim2.fromOffset(0, 60)
		page.Size = UDim2.new(1, 0, 1, -60)
		page.ZIndex = 33
		page.Parent = shell.body
		pages[i] = page
	end
	local studsTabs: { [number]: (active: boolean) -> () } = {}
	local chooseTab = WindowKit.tabs(
		shell.body,
		{ "TON", "BILD" },
		UiTheme.COLORS.ACCENT_CYAN,
		function(index: number): ()
			for i, page in ipairs(pages) do
				page.Visible = i == index
			end
			for i, setTab in studsTabs do
				setTab(i == index)
			end
		end
	)
	if studsWindow then
		for i = 1, 2 do
			local tabButton = shell.body:FindFirstChild("Tab" .. tostring(i))
			local setTab = if tabButton and tabButton:IsA("TextButton")
				then StudsUi.skinTab(tabButton, UiTheme.COLORS.INK, UiTheme.COLORS.TEXT_MAIN)
				else nil
			if setTab then
				studsTabs[i] = setTab
			end
		end
	end

	-- Sprache: ein grosser Knopf, der zwischen Deutsch und English wechselt
	local languageRow = WindowKit.row(pages[1], "Sprache")
	_place(languageRow, #PAGES[1] + 1)
	local choose = WindowKit.button(languageRow, "", UiTheme.COLORS.ACCENT_CYAN)
	choose.AnchorPoint = Vector2.new(1, 0.5)
	choose.Position = UDim2.new(1, -10, 0.5, 0)
	choose.Size = UDim2.fromOffset(140, 56)
	choose.ZIndex = 39
	if studsWindow then
		StudsUi.skinTextButton(choose, UiTheme.COLORS.INK, 56)
	end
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

	local entries: { { page: number, index: number, entry: Entry } } = {}
	for page, list in ipairs(PAGES) do
		for index, entry in ipairs(list) do
			table.insert(entries, { page = page, index = index, entry = entry })
		end
	end
	for _, item in entries do
		local entry = item.entry
		local row = WindowKit.row(pages[item.page], entry.title)
		_place(row, item.index)

		if entry.slider then
			table.insert(
				repaint,
				WindowKit.slider(row, function(): number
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
			local function read(): boolean
				return (player:GetAttribute(entry.key) == true) ~= (entry.inverted == true)
			end
			table.insert(
				repaint,
				WindowKit.toggle(row, read, function()
					SettingsController.set(entry.key, player:GetAttribute(entry.key) ~= true)
				end)
			)
		end
	end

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

function SettingsWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"OPTIONEN",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(660, 340)
	)
	if ToyWindow.skin(shell, "blue", "zahnrad", UiTheme.phoneSize(36, 8)) then
		return SettingsToyView.build(shell)
	end
	return _classic(shell)
end

return SettingsWindow
