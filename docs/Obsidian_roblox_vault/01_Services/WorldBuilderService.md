---
tags: [service, server]
layer: server
status: active
source: src/server/services/WorldBuilderService.luau
loc: 10458
security_audit: true
player_removing_cleanup: true
---

# WorldBuilderService

> **Layer:** Server Service | **Source:** `src/server/services/WorldBuilderService.luau` | **LOC:** 10458 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[AssetRegistry]]
- [[CarryService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]
- [[ToolVisualService]]
- [[Upgrades]]

## Referenced By

- [[AdminTestService]]
- [[BossRushService]]
- [[CompanionDroneService]]
- [[ContractService]]
- [[DockService]]
- [[FinisherChainService]]
- [[FlashDealService]]
- [[LeaderboardService]]
- [[MutationMasteryService]]
- [[OverloadPhaseService]]
- [[PitRailgunService]]
- [[SalvageService]]
- [[TitanBossAttackService]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[WeatherService]]
- [[WorldEventService]]

## Remotes Fired

- [[AerialBoostState]] (`FireClient`)
- [[OpenContractBoard]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `WorldBuilderService.setAerialBoosterRingHandler()`
- `WorldBuilderService.setTelemetryConsoleHandler()`
- `WorldBuilderService.updatePitHologram()`
- `WorldBuilderService.updateMutatorBeacons()`
- `WorldBuilderService.getArenaFolder()`
- `WorldBuilderService.getSteamGeyserPositions()`
- `WorldBuilderService.getDroneLandingPadPositions()`
- `WorldBuilderService.getDroneLandingPadPosition()`
- `WorldBuilderService.setGeyserRingState()`
- `WorldBuilderService.setAcidRising()`
- `WorldBuilderService.setAcidOverride()`
- `WorldBuilderService.getAcidState()`
- `WorldBuilderService.setResonanceNodesActive()`
- `WorldBuilderService.setPitGratesOverheated()`
- `WorldBuilderService.isArenaStatusPylonPriorityActive()`
- `WorldBuilderService.setArenaStatusPylonPriority()`
- `WorldBuilderService.clearArenaStatusPylonPriority()`
- `WorldBuilderService.updateArenaStatusPylons()`
- `WorldBuilderService.setArenaFloodlightMode()`
- `WorldBuilderService.updateTelemetryConsoleDisplay()`
- `WorldBuilderService.setRailgunCapacitorState()`
- `WorldBuilderService.triggerCoreExtractionPodPulse()`
- `WorldBuilderService.setContractTerminalHandler()`
- `WorldBuilderService.setMonumentPrestigeHandler()`
- `WorldBuilderService.updateMonumentPrestigeDisplay()`
- `WorldBuilderService.updateContractTerminalDisplay()`
- `WorldBuilderService.setShieldGeneratorState()`
- `WorldBuilderService.setHazardSirensActive()`
- `WorldBuilderService.setSteamManifoldState()`
- `WorldBuilderService.setMagneticArcCoilsState()`
- `WorldBuilderService.setEndgameCounterCallback()`
- `WorldBuilderService.setEndgameCounterNodeState()`
- `WorldBuilderService.setPrestigeSeasonCallback()`
- `WorldBuilderService.setFlashDealCallback()`
- `WorldBuilderService.updateFlashDealDisplay()`
- `WorldBuilderService.setMutationCodexCallback()`
- `WorldBuilderService.updateMutationCodexDisplay()`
- `WorldBuilderService.updatePrestigeSeasonBoard()`
- `WorldBuilderService.setBossRushWorldState()`
- `WorldBuilderService.setFinisherChainPylonState()`
- `WorldBuilderService.setWeatherSensorState()`
- `WorldBuilderService.init()`

