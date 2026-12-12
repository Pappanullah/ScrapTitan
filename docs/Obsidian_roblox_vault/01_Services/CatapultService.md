---
tags: [service, server]
layer: server
status: active
source: src/server/services/CatapultService.luau
loc: 505
security_audit: true
player_removing_cleanup: true
---

# CatapultService

> **Layer:** Server Service | **Source:** `src/server/services/CatapultService.luau` | **LOC:** 505 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[Overhaul72Config]]
- [[Overhaul73Config]]
- [[Overhaul74Config]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[CatapultLandFx]] (`FireClient`)
- [[CatapultLaunchFx]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `CatapultService.simulateLaunchForTest()`
- `CatapultService.verifyAllArcs()`
- `CatapultService.setTargetForTest()`
- `CatapultService.getDebugCounts()`
- `CatapultService.isBuilt()`
- `CatapultService.init()`

