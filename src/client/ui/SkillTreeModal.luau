--!strict
-- Duenne Huelle: das Fenster selbst steht in hud/SkillWindow.
local SkillWindow = require(script.Parent:WaitForChild("hud"):WaitForChild("SkillWindow"))

local SkillTreeModal = {}

function SkillTreeModal.create(parent: Instance)
	return SkillWindow.create(parent) :: any
end

return SkillTreeModal
