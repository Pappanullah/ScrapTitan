--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/ShopWindow.
local ShopWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("ShopWindow"))

local ShopModal = {}

function ShopModal.create(parent: Instance)
	return ShopWindow.create(parent) :: any
end

return ShopModal
