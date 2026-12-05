--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameInfo = require(Shared:WaitForChild("config"):WaitForChild("GameInfo"))
local GadgetConfig = require(Shared:WaitForChild("config"):WaitForChild("GadgetConfig"))

local ControllersFolder = script:WaitForChild("controllers")
local UIFolder = script:WaitForChild("ui")

local LightingController = require(ControllersFolder:WaitForChild("LightingController"))
local FeedbackController = require(ControllersFolder:WaitForChild("FeedbackController"))
local CutterVfxController = require(ControllersFolder:WaitForChild("CutterVfxController"))
local AnimationController = require(ControllersFolder:WaitForChild("AnimationController"))
local SprintController = require(ControllersFolder:WaitForChild("SprintController"))
local SabotageController = require(ControllersFolder:WaitForChild("SabotageController"))
local GadgetController = require(ControllersFolder:WaitForChild("GadgetController"))
local CutterController = require(ControllersFolder:WaitForChild("CutterController"))
local TutorialController = require(ControllersFolder:WaitForChild("TutorialController"))
local EmoteController = require(ControllersFolder:WaitForChild("EmoteController"))
local ParkourController = require(ControllersFolder:WaitForChild("ParkourController"))
local CombatVfxController = require(ControllersFolder:WaitForChild("CombatVfxController"))
local AudioEngineController = require(ControllersFolder:WaitForChild("AudioEngineController"))
local HoverboardController = require(ControllersFolder:WaitForChild("HoverboardController"))
local BossCinematicController = require(ControllersFolder:WaitForChild("BossCinematicController"))
local TitanRigAnimator = require(ControllersFolder:WaitForChild("TitanRigAnimator"))
local BazaarHubAnimator = require(ControllersFolder:WaitForChild("BazaarHubAnimator"))
local MainHud = require(UIFolder:WaitForChild("MainHud"))

LightingController.init()
FeedbackController.init()
CutterVfxController.init()
AnimationController.init()
SprintController.init()
SabotageController.init()
GadgetController.init()
CutterController.init()
TutorialController.init()
EmoteController.init()
ParkourController.init()
CombatVfxController.init()
AudioEngineController.init()
HoverboardController.init()
BossCinematicController.init()
TitanRigAnimator.init()
BazaarHubAnimator.init()
MainHud.init(
	function(active: boolean)
		CutterController.setMobileCutting(active)
	end,
	function()
		SabotageController.triggerSnatch()
	end,
	function()
		SprintController.triggerBoost()
	end,
	function(gadgetId: GadgetConfig.GadgetId)
		GadgetController.useOrBuyGadget(gadgetId)
	end
)

print(string.format("[ScrapTitan/Client] %s v%s — Overhaul 52 6-Set PBR SettingsModal, Weather Synergy VFX/Audio & 107 Blender Assets bereit.", GameInfo.NAME, GameInfo.VERSION))
