--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/QuestWindow.
local QuestWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("QuestWindow"))

local QuestAndCodesModal = {}

function QuestAndCodesModal.create(parent: Instance)
	return QuestWindow.create(parent) :: any
end

return QuestAndCodesModal
