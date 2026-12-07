---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanShieldService.luau
loc: 484
security_audit: false
player_removing_cleanup: true
---

# TitanShieldService

> **Layer:** Server Service | **Source:** `src/server/services/TitanShieldService.luau` | **LOC:** 484 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[PlayerDataService]]
- `Remotes`
- [[TitanConfig]]
- [[WorldBuilderService]]

## Referenced By

- [[PitRailgunService]]
- [[SalvageService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `TitanShieldService.isShieldBreakActive()`
- `TitanShieldService.clearPylons()`
- `TitanShieldService.deployPylons()`
- `TitanShieldService.damagePylon()`
- `TitanShieldService.getAnyAlivePylon()`
- `TitanShieldService.init()`

