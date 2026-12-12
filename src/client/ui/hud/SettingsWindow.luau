--!strict

-- O76 D: Optionen als Zeilen mit Schiebeschaltern und Reglern. Alles wird gespeichert.

local Players = game:GetService("Players")

local ui = script.Parent.Parent
local controllers = ui.Parent:WaitForChild("controllers")
local SettingsController = require(controllers:WaitForChild("SettingsController"))
local LanguageController = require(controllers:WaitForChild("LanguageController"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))

local SettingsWindow = {}

type Entry = {
	title: string,
	key: string,
	slider: boolean?,
	-- der Schalter zeigt das Gegenteil des gespeicherten Werts ("Ton" gegen "MuteAudio")
	inverted: boolean?,
}

local ENTRIES: { Entry } = {
	{ title = "Töne", key = "MuteAudio", inverted = true },
	{ title = "Sparmodus", key = "LowGfx" },
	{ title = "Effekte", key = "SfxVolume", slider = true },
	{ title = "Wackeln", key = "DisableCameraShake", inverted = true },
	{ title = "Musik", key = "MusicVolume", slider = true },
	{ title = "Trefferzahlen", key = "HideDamageNumbers", inverted = true },
	{ title = "Drohnen zeigen", key = "HideDrone", inverted = true },
	{ title = "Ruhige Bilder", key = "ReducedMotion" },
}

function SettingsWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"OPTIONEN",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(660, 384)
	)
	local player = Players.LocalPlayer
	local repaint: { () -> () } = {}

	-- Sprache: ein grosser Knopf, der zwischen Deutsch und English wechselt
	local languageRow = WindowKit.row(shell.body, "Sprache")
	languageRow.Position = UDim2.fromOffset(4, 2 + 4 * 62)
	languageRow.Size = UDim2.new(1, -8, 0, 56)
	local choose = WindowKit.button(languageRow, "", UiTheme.COLORS.ACCENT_CYAN)
	choose.AnchorPoint = Vector2.new(1, 0.5)
	choose.Position = UDim2.new(1, -10, 0.5, 0)
	choose.Size = UDim2.fromOffset(170, 42)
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

	for index, entry in ipairs(ENTRIES) do
		local row = WindowKit.row(shell.body, entry.title)
		row.Position = UDim2.new(((index - 1) % 2) * 0.5, 4, 0, 2 + ((index - 1) // 2) * 62)
		row.Size = UDim2.new(0.5, -8, 0, 56)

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
			for _, paint in repaint do
				paint()
			end
			shell.setVisible(true)
		end,
	}
end

return SettingsWindow
