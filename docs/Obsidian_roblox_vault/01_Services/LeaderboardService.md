---
tags: [service, server]
layer: server
status: active
source: src/server/services/LeaderboardService.luau
loc: 435
security_audit: false
player_removing_cleanup: false
---

# LeaderboardService

> **Layer:** Server Service | **Source:** `src/server/services/LeaderboardService.luau` | **LOC:** 435 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[PlayerDataService]]
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `LeaderboardService.init()`

