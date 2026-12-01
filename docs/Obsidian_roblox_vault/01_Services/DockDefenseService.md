---
tags: [service, server]
layer: server
status: active
source: src/server/services/DockDefenseService.luau
loc: 307
security_audit: true
player_removing_cleanup: true
---

# DockDefenseService

> **Layer:** Server Service | **Source:** `src/server/services/DockDefenseService.luau` | **LOC:** 307 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[AssetRegistry]]
- [[CarryService]]
- [[GadgetConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]

## Referenced By

- [[GadgetService]]

## Remotes Fired

- [[GadgetVfx]] (`FireAllClients`)

## Remotes Handled

- [[BuyDockDefense]] (`OnServerEvent`)

## Public API

- `DockDefenseService.refreshDockDefenses()`
- `DockDefenseService.empDisableInRadius()`
- `DockDefenseService.init()`

