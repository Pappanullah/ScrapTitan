---
tags: [service, server]
layer: server
status: active
source: src/server/services/WorldZonesService.luau
loc: 1190
security_audit: false
player_removing_cleanup: false
---

# WorldZonesService

> **Layer:** Server Service | **Source:** `src/server/services/WorldZonesService.luau` | **LOC:** 1190 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AssetRegistry]]
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `WorldZonesService.init()`
- `WorldZonesService.getZonesFolder()`

