--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/DailyWindow.
local DailyWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("DailyWindow"))

local DailyRewardModal = {}

function DailyRewardModal.create(parent: Instance)
	return DailyWindow.create(parent) :: any
end

return DailyRewardModal
