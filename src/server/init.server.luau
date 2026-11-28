--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameInfo = require(Shared:WaitForChild("config"):WaitForChild("GameInfo"))
local Remotes = require(Shared:WaitForChild("network"):WaitForChild("Remotes"))

local ServicesFolder = script:WaitForChild("services")
local PlayerDataService = require(ServicesFolder:WaitForChild("PlayerDataService"))
local CarryService = require(ServicesFolder:WaitForChild("CarryService"))
local CoreAlarmService = require(ServicesFolder:WaitForChild("CoreAlarmService"))
local AnomalyService = require(ServicesFolder:WaitForChild("AnomalyService"))
local DockService = require(ServicesFolder:WaitForChild("DockService"))
local TitanSpawnerService = require(ServicesFolder:WaitForChild("TitanSpawnerService"))
local SalvageService = require(ServicesFolder:WaitForChild("SalvageService"))
local UpgradeService = require(ServicesFolder:WaitForChild("UpgradeService"))
local SabotageService = require(ServicesFolder:WaitForChild("SabotageService"))

Remotes.initServer()
PlayerDataService.init()
CarryService.init()
CoreAlarmService.init()
AnomalyService.init()

CarryService.setOnCoreCarrierChanged(CoreAlarmService.refreshCoreCarriers)
CarryService.setOnPlayerDied(DockService.triggerKoShieldOutage)
CoreAlarmService.setOnAlarmChanged(function(active: boolean)
	if active then
		AnomalyService.startPatrol()
	else
		AnomalyService.stopPatrol()
	end
end)

DockService.init()
TitanSpawnerService.init()
SalvageService.init()
UpgradeService.init()
SabotageService.init()

print(string.format("[ScrapTitan/Server] %s v%s — Phase 2b Chaos/Klau/Horror bereit.", GameInfo.NAME, GameInfo.VERSION))
