--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameInfo = require(Shared:WaitForChild("config"):WaitForChild("GameInfo"))

local ControllersFolder = script:WaitForChild("controllers")
local UIFolder = script:WaitForChild("ui")

local LightingController = require(ControllersFolder:WaitForChild("LightingController"))
local FeedbackController = require(ControllersFolder:WaitForChild("FeedbackController"))
local CutterVfxController = require(ControllersFolder:WaitForChild("CutterVfxController"))
local AnimationController = require(ControllersFolder:WaitForChild("AnimationController"))
local SprintController = require(ControllersFolder:WaitForChild("SprintController"))
local SabotageController = require(ControllersFolder:WaitForChild("SabotageController"))
local CutterController = require(ControllersFolder:WaitForChild("CutterController"))
local DebugHud = require(UIFolder:WaitForChild("DebugHud"))

LightingController.init()
FeedbackController.init()
CutterVfxController.init()
AnimationController.init()
SprintController.init()
SabotageController.init()
CutterController.init()
DebugHud.init(
	function(active: boolean)
		CutterController.setMobileCutting(active)
	end,
	function()
		SabotageController.triggerSnatch()
	end,
	function()
		SprintController.triggerBoost()
	end
)

print(string.format("[ScrapTitan/Client] %s v%s — Overhaul 2 3D-Tools & VFX bereit.", GameInfo.NAME, GameInfo.VERSION))
