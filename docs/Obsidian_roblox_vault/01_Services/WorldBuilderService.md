---
tags: [service, server]
layer: server
status: active
source: src/server/services/WorldBuilderService.luau
loc: 4068
security_audit: true
player_removing_cleanup: true
---

# WorldBuilderService

> **Layer:** Server Service | **Source:** `src/server/services/WorldBuilderService.luau` | **LOC:** 4068 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isWithinDistance`)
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

- [[DockService]]
- [[OverloadPhaseService]]
- [[SalvageService]]
- [[TitanSpawnerService]]
- [[WorldEventService]]

## Remotes Fired

- [[AerialBoostState]] (`FireClient`)
- [[OpenContractBoard]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `WorldBuilderService.setAerialBoosterRingHandler()`
- `WorldBuilderService.updatePitHologram()`
- `WorldBuilderService.updateMutatorBeacons()`
- `WorldBuilderService.getArenaFolder()`
- `WorldBuilderService.getSteamGeyserPositions()`
- `WorldBuilderService.setGeyserRingState()`
- `WorldBuilderService.setAcidRising()`
- `WorldBuilderService.setAcidOverride()`
- `WorldBuilderService.getAcidState()`
- `WorldBuilderService.setResonanceNodesActive()`
- `WorldBuilderService.setPitGratesOverheated()`
- `WorldBuilderService.init()`

