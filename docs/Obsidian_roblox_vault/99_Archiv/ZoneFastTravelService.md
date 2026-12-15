---
tags: [service, server]
layer: server
status: active
source: src/server/services/ZoneFastTravelService.luau
loc: 263
security_audit: true
player_removing_cleanup: true
---

# ZoneFastTravelService

> **Layer:** Server Service | **Source:** `src/server/services/ZoneFastTravelService.luau` | **LOC:** 263 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isValidString`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- `Trove`

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[FastTravelFx]] (`FireAllClients`)

## Remotes Handled

- [[RequestFastTravel]] (`OnServerEvent`)

## Public API

- `ZoneFastTravelService.teleportForTest()`
- `ZoneFastTravelService.getDestinationCount()`
- `ZoneFastTravelService.init()`

