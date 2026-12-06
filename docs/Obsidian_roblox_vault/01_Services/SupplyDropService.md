---
tags: [service, server]
layer: server
status: active
source: src/server/services/SupplyDropService.luau
loc: 219
security_audit: false
player_removing_cleanup: false
---

# SupplyDropService

> **Layer:** Server Service | **Source:** `src/server/services/SupplyDropService.luau` | **LOC:** 219 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[PlayerDataService]]
- `Remotes`

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `SupplyDropService.init()`

