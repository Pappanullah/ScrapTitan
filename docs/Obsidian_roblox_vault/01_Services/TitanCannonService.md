---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanCannonService.luau
loc: 374
security_audit: true
player_removing_cleanup: true
---

# TitanCannonService

> **Layer:** Server Service | **Source:** `src/server/services/TitanCannonService.luau` | **LOC:** 374 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[Overhaul72Config]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- `Trove`

## Referenced By

- [[AdminTestService]]
- [[SalvageService]]
- [[TitanSpawnerService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[TitanCannonState]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `TitanCannonService.spawnDrop()`
- `TitanCannonService.getCutDamageMult()`
- `TitanCannonService.isActive()`
- `TitanCannonService.getActiveDropCount()`
- `TitanCannonService.simulateForTest()`
- `TitanCannonService.init()`

