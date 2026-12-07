---
tags: [service, server]
layer: server
status: active
source: src/server/services/CompanionDroneService.luau
loc: 432
security_audit: false
player_removing_cleanup: true
---

# CompanionDroneService

> **Layer:** Server Service | **Source:** `src/server/services/CompanionDroneService.luau` | **LOC:** 432 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CarryService]]
- [[PlayerDataService]]
- `Remotes`
- [[WorldBuilderService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `CompanionDroneService.getNearestLandingPadPosition()`
- `CompanionDroneService.init()`

