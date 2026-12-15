---
tags: [service, server]
layer: server
status: active
source: src/server/services/ZoneGameplayService.luau
loc: 944
security_audit: true
player_removing_cleanup: true
---

# ZoneGameplayService

> **Layer:** Server Service | **Source:** `src/server/services/ZoneGameplayService.luau` | **LOC:** 944 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`isAlive`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[EconomyConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[AdminTestService]]
- [[SalvageService]]

## Remotes Fired

- [[LootOrbBurst]] (`FireClient`)
- [[RareDropBanner]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `ZoneGameplayService.handleZoneWreckCut()`
- `ZoneGameplayService.getWreckCount()`
- `ZoneGameplayService.getPortalCount()`
- `ZoneGameplayService.damageWreckForTest()`
- `ZoneGameplayService.init()`

