---
tags: [service, server]
layer: server
status: active
source: src/server/services/ServerOverdriveService.luau
loc: 371
security_audit: true
player_removing_cleanup: true
---

# ServerOverdriveService

> **Layer:** Server Service | **Source:** `src/server/services/ServerOverdriveService.luau` | **LOC:** 371 | **Dashboard:** [[00_Dashboard]]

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
- [[ServerOverdriveFx]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `ServerOverdriveService.isActive()`
- `ServerOverdriveService.getBeaconPosition()`
- `ServerOverdriveService.activateForTest()`
- `ServerOverdriveService.init()`

