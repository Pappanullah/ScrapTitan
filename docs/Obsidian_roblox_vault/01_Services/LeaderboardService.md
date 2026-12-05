---
tags: [service, server]
layer: server
status: active
source: src/server/services/LeaderboardService.luau
loc: 574
security_audit: false
player_removing_cleanup: false
---

# LeaderboardService

> **Layer:** Server Service | **Source:** `src/server/services/LeaderboardService.luau` | **LOC:** 574 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[PlayerDataService]]
- [[TitanConfig]]
- [[WorldBuilderService]]

## Referenced By

- [[BossRushService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `LeaderboardService.getPrestigeSeasonSnapshot()`
- `LeaderboardService.init()`

