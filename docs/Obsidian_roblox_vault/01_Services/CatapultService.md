---
tags: [service, server]
layer: server
status: active
source: src/server/services/CatapultService.luau
loc: 301
security_audit: true
player_removing_cleanup: true
---

# CatapultService

> **Layer:** Server Service | **Source:** `src/server/services/CatapultService.luau` | **LOC:** 301 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[Overhaul72Config]]
- [[Overhaul73Config]]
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
- `CatapultService.isBuilt()`
- `CatapultService.init()`

