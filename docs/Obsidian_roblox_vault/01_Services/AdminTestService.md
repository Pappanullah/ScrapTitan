---
tags: [service, server]
layer: server
status: active
source: src/server/services/AdminTestService.luau
loc: 162
security_audit: false
player_removing_cleanup: false
---

# AdminTestService

> **Layer:** Server Service | **Source:** `src/server/services/AdminTestService.luau` | **LOC:** 162 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AuctionService]]
- [[CarryService]]
- [[DataService]]
- [[DockService]]
- [[DockTrophyService]]
- [[PlayerDataService]]
- [[RebirthService]]
- [[TitanSpawnerService]]
- [[ToolVisualService]]
- [[WorldEventService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `AdminTestService.init()`

