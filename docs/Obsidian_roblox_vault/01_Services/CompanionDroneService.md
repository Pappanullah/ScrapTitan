---
tags: [service, server]
layer: server
status: active
source: src/server/services/CompanionDroneService.luau
loc: 496
security_audit: true
player_removing_cleanup: true
---

# CompanionDroneService

> **Layer:** Server Service | **Source:** `src/server/services/CompanionDroneService.luau` | **LOC:** 496 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`withTransferLock`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CarryService]]
- [[Overhaul73Config]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[WorldBuilderService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[DroneHaulFx]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `CompanionDroneService.getNearestLandingPadPosition()`
- `CompanionDroneService.init()`

