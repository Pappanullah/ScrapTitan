--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/DailyWindow.
local DailyWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("DailyWindow"))

local DailyRewardModal = {}
DailyRewardModal.onOpenCrate = nil :: (() -> ())?

function DailyRewardModal.create(parent: Instance)
	return DailyWindow.create(parent, function()
		if DailyRewardModal.onOpenCrate then
			DailyRewardModal.onOpenCrate()
		end
	end) :: any
end

return DailyRewardModal
