---
tags: [service, server]
layer: server
status: active
source: src/server/services/GadgetService.luau
loc: 355
security_audit: true
player_removing_cleanup: true
---

# GadgetService

> **Layer:** Server Service | **Source:** `src/server/services/GadgetService.luau` | **LOC:** 355 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[CarryService]]
- [[DockDefenseService]]
- [[GadgetConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[GadgetVfx]] (`FireAllClients`)

## Remotes Handled

- [[BuyGadget]] (`OnServerEvent`)
- [[UseGadget]] (`OnServerEvent`)

## Public API

- `GadgetService.init()`

