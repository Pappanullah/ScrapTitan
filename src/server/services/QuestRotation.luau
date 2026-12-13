--!strict
-- Tagesaufgaben und Wochenziel erneuern. Die Merker liegen als eigene Schluessel in
-- questProgress, damit alte Spielstaende ohne neues Schema weiterlaufen.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))

local QuestRotation = {}

function QuestRotation.refresh(profile: {
	questProgress: { [string]: number },
	questClaimed: { [string]: boolean },
}): ()
	local day = math.floor(os.time() / 86400)
	-- Tag 0 war ein Donnerstag, +3 laesst die Woche am Montag beginnen
	local week = math.floor((day + 3) / 7)
	if profile.questProgress._day ~= day then
		profile.questProgress._day = day
		for _, questId in GadgetConfig.QUEST_ORDER do
			profile.questProgress[questId] = nil
			profile.questClaimed[questId] = nil
		end
	end
	if profile.questProgress._week ~= week then
		profile.questProgress._week = week
		profile.questProgress.WeeklyTitan = nil
		profile.questClaimed.WeeklyTitan = nil
	end
end

return QuestRotation
