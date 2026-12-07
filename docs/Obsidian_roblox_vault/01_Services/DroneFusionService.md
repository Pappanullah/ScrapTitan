---
tags: [service, server]
layer: server
status: active
source: src/server/services/DroneFusionService.luau
loc: 355
security_audit: true
player_removing_cleanup: true
---

# DroneFusionService

> **Layer:** Server Service | **Source:** `src/server/services/DroneFusionService.luau` | **LOC:** 355 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]
- `Trove`

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `DroneFusionService.getTier()`
- `DroneFusionService.getSalvageSpeedMult()`
- `DroneFusionService.getMutationLuckBonus()`
- `DroneFusionService.spawnStation()`
- `DroneFusionService.init()`

