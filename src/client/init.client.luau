--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameInfo = require(Shared:WaitForChild("config"):WaitForChild("GameInfo"))

local ControllersFolder = script:WaitForChild("controllers")
local UIFolder = script:WaitForChild("ui")

local AlarmAtmosphereController = require(ControllersFolder:WaitForChild("AlarmAtmosphereController"))
local SabotageController = require(ControllersFolder:WaitForChild("SabotageController"))
local CutterController = require(ControllersFolder:WaitForChild("CutterController"))
local DebugHud = require(UIFolder:WaitForChild("DebugHud"))

AlarmAtmosphereController.init()
SabotageController.init()
CutterController.init()
DebugHud.init(
	function(active: boolean)
		CutterController.setMobileCutting(active)
	end,
	function()
		SabotageController.triggerSnatch()
	end
)

print(string.format("[ScrapTitan/Client] %s v%s — Phase 2b Chaos/Klau/Horror bereit.", GameInfo.NAME, GameInfo.VERSION))
