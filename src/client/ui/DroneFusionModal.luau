--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/DroneWindow.
local DroneWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("DroneWindow"))

local DroneFusionModal = {}

function DroneFusionModal.create(parent: Instance)
	return DroneWindow.create(parent) :: any
end

return DroneFusionModal
