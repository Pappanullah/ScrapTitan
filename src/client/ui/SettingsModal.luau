--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/SettingsWindow.
local SettingsWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("SettingsWindow"))

local SettingsModal = {}

function SettingsModal.create(parent: Instance)
	return SettingsWindow.create(parent) :: any
end

return SettingsModal
