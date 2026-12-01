---
tags: [service, server]
layer: server
status: active
source: src/server/services/DockSkinService.luau
loc: 116
security_audit: true
player_removing_cleanup: true
---

# DockSkinService

> **Layer:** Server Service | **Source:** `src/server/services/DockSkinService.luau` | **LOC:** 116 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isValidString`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[DockSkinConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- [[BuyOrEquipDockSkin]] (`OnServerEvent`)

## Public API

- `DockSkinService.applySkin()`
- `DockSkinService.init()`

