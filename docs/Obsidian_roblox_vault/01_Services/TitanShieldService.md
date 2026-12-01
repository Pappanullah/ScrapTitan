---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanShieldService.luau
loc: 414
security_audit: false
player_removing_cleanup: false
---

# TitanShieldService

> **Layer:** Server Service | **Source:** `src/server/services/TitanShieldService.luau` | **LOC:** 414 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[PlayerDataService]]
- `Remotes`
- [[TitanConfig]]

## Referenced By

- [[PitRailgunService]]
- [[SalvageService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `TitanShieldService.clearPylons()`
- `TitanShieldService.deployPylons()`
- `TitanShieldService.damagePylon()`
- `TitanShieldService.getAnyAlivePylon()`
- `TitanShieldService.init()`

