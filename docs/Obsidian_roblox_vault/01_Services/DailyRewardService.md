---
tags: [service, server]
layer: server
status: active
source: src/server/services/DailyRewardService.luau
loc: 86
security_audit: true
player_removing_cleanup: true
---

# DailyRewardService

> **Layer:** Server Service | **Source:** `src/server/services/DailyRewardService.luau` | **LOC:** 86 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[CarryService]]
- [[DailyRewardConfig]]
- [[DataService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- [[ClaimDailyReward]] (`OnServerEvent`)

## Public API

- `DailyRewardService.init()`

