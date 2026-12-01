---
tags: [service, server]
layer: server
status: active
source: src/server/services/SeasonPassService.luau
loc: 89
security_audit: true
player_removing_cleanup: true
---

# SeasonPassService

> **Layer:** Server Service | **Source:** `src/server/services/SeasonPassService.luau` | **LOC:** 89 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isValidFiniteNumber`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[CarryService]]
- [[DataService]]
- [[PlayerDataService]]
- `Remotes`
- [[SeasonPassConfig]]
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- [[ClaimPassTier]] (`OnServerEvent`)

## Public API

- `SeasonPassService.init()`

