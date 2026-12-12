--!strict

-- O76 P6: Einstellungen als sechs grosse Schalter.

local Players = game:GetService("Players")

local ui = script.Parent.Parent
local controllers = ui.Parent:WaitForChild("controllers")
local FeedbackController = require(controllers:WaitForChild("FeedbackController"))
local LightingController = require(controllers:WaitForChild("LightingController"))
local UiTheme = require(ui:WaitForChild("UiTheme"))
local WindowKit = require(script.Parent:WaitForChild("WindowKit"))

local SettingsWindow = {}

local VOLUMES = { 1.0, 0.5, 0.0 }

function SettingsWindow.create(parent: Instance)
	local shell = UiTheme.createModalShell(
		parent,
		"OPTIONEN",
		UiTheme.COLORS.ACCENT_CYAN,
		UDim2.fromOffset(560, 350)
	)
	local player = Players.LocalPlayer
	local volumeIndex = 1
	local lowGfx = false

	local function tile(
		index: number,
		title: string,
		read: () -> (string, boolean),
		flip: () -> ()
	): ()
		local button = WindowKit.button(shell.body, "", UiTheme.COLORS.ACCENT_SUCCESS)
		button.Name = "Option" .. tostring(index)
		button.Position = UDim2.new(((index - 1) % 2) * 0.5, 4, ((index - 1) // 2) / 3, 2)
		button.Size = UDim2.new(0.5, -8, 1 / 3, -8)
		local function paint(): ()
			local value, on = read()
			button.Text = title .. ": " .. value
			button.BackgroundColor3 = if on
				then UiTheme.COLORS.ACCENT_SUCCESS
				else UiTheme.COLORS.BG_ELEVATED
		end
		button.Activated:Connect(function()
			flip()
			paint()
		end)
		paint()
	end

	local function onOff(on: boolean): (string, boolean)
		return if on then "AN" else "AUS", on
	end

	local function attributeTile(
		index: number,
		title: string,
		attribute: string,
		inverted: boolean
	): ()
		tile(index, title, function()
			return onOff((player:GetAttribute(attribute) == true) ~= inverted)
		end, function()
			player:SetAttribute(attribute, player:GetAttribute(attribute) ~= true)
		end)
	end

	attributeTile(1, "Ton", "MuteAudio", true)
	tile(2, "Effekt-Laut", function()
		local mult = VOLUMES[volumeIndex]
		return string.format("%d%%", mult * 100), mult > 0
	end, function()
		volumeIndex = volumeIndex % #VOLUMES + 1
		FeedbackController.setVolumeMultiplier(VOLUMES[volumeIndex])
	end)
	attributeTile(3, "Wackeln", "DisableCameraShake", true)
	attributeTile(4, "Zahlen", "HideDamageNumbers", true)
	tile(5, "Sparmodus", function()
		return onOff(lowGfx)
	end, function()
		lowGfx = not lowGfx
		local setLowGfx = (LightingController :: any).setLowGfx
		if type(setLowGfx) == "function" then
			setLowGfx(lowGfx)
		else
			UiTheme.setLowGraphics(lowGfx)
		end
	end)
	attributeTile(6, "Ruhig", "ReducedMotion", false)

	return {
		shell = shell,
		open = function(): ()
			shell.setVisible(true)
		end,
	}
end

return SettingsWindow
