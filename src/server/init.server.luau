--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameInfo = require(Shared:WaitForChild("config"):WaitForChild("GameInfo"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ServicesFolder = script:WaitForChild("services")
local SecurityAudit = require(ServicesFolder:WaitForChild("SecurityAudit"))
local DataService = require(ServicesFolder:WaitForChild("DataService"))
local AnalyticsService = require(ServicesFolder:WaitForChild("AnalyticsService"))
local PlayerDataService = require(ServicesFolder:WaitForChild("PlayerDataService"))
local CarryService = require(ServicesFolder:WaitForChild("CarryService"))
local MonetizationService = require(ServicesFolder:WaitForChild("MonetizationService"))
local CoreAlarmService = require(ServicesFolder:WaitForChild("CoreAlarmService"))
local AnomalyService = require(ServicesFolder:WaitForChild("AnomalyService"))
local WorldBuilderService = require(ServicesFolder:WaitForChild("WorldBuilderService"))
local DockService = require(ServicesFolder:WaitForChild("DockService"))
local TitanSpawnerService = require(ServicesFolder:WaitForChild("TitanSpawnerService"))
local SalvageService = require(ServicesFolder:WaitForChild("SalvageService"))
local UpgradeService = require(ServicesFolder:WaitForChild("UpgradeService"))
local SabotageService = require(ServicesFolder:WaitForChild("SabotageService"))
local ToolVisualService = require(ServicesFolder:WaitForChild("ToolVisualService"))

Remotes.initServer()
SecurityAudit.init()
DataService.init()
AnalyticsService.init()
PlayerDataService.init()
CarryService.init()
MonetizationService.init()
CoreAlarmService.init()
AnomalyService.init()

CarryService.setOnCoreCarrierChanged(CoreAlarmService.refreshCoreCarriers)
CarryService.setOnPlayerDied(DockService.triggerKoShieldOutage)
CoreAlarmService.setOnAlarmChanged(function(active: boolean, anomalySpeed: number?)
	WorldBuilderService.setAcidRising(active)
	if active then
		AnomalyService.startPatrol(anomalySpeed)
	else
		AnomalyService.stopPatrol()
	end
end)

WorldBuilderService.init()
DockService.init()
TitanSpawnerService.init()
SalvageService.init()
UpgradeService.init()
SabotageService.init()
ToolVisualService.init()

print(string.format("[ScrapTitan/Server] %s v%s — Overhaul 2 3D-Tools & VFX bereit.", GameInfo.NAME, GameInfo.VERSION))
