--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/StyleWindow.
local StyleWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("StyleWindow"))

local CustomizationModal = {}

function CustomizationModal.create(parent: Instance)
	return StyleWindow.create(parent) :: any
end

return CustomizationModal
