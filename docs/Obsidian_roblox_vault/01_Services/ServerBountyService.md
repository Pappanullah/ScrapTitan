---
tags: [service, server]
layer: server
status: active
source: src/server/services/ServerBountyService.luau
loc: 536
security_audit: true
player_removing_cleanup: true
---

# ServerBountyService

> **Layer:** Server Service | **Source:** `src/server/services/ServerBountyService.luau` | **LOC:** 536 | **Dashboard:** [[00_Dashboard]]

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

- [[ActionFeed]] (`FireAllClients`)
- [[LootOrbBurst]] (`FireAllClients`)
- [[ServerBountySync]] (`FireAllClients, FireClient`)

## Remotes Handled

- *None*

## Public API

- `ServerBountyService.recordProgress()`
- `ServerBountyService.getState()`
- `ServerBountyService.simulateForTest()`
- `ServerBountyService.init()`

