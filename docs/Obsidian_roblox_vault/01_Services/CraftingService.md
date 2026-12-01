---
tags: [service, server]
layer: server
status: active
source: src/server/services/CraftingService.luau
loc: 177
security_audit: true
player_removing_cleanup: true
---

# CraftingService

> **Layer:** Server Service | **Source:** `src/server/services/CraftingService.luau` | **LOC:** 177 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`, `withTransferLock`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[CarryService]]
- [[DataService]]
- [[GadgetConfig]]
- [[MutationConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- [[FuseCores]] (`OnServerEvent`)

## Public API

- `CraftingService.init()`

