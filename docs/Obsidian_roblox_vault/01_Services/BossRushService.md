---
tags: [service, server]
layer: server
status: active
source: src/server/services/BossRushService.luau
loc: 308
security_audit: false
player_removing_cleanup: false
---

# BossRushService

> **Layer:** Server Service | **Source:** `src/server/services/BossRushService.luau` | **LOC:** 308 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[LeaderboardService]]
- [[PlayerDataService]]
- `Remotes`
- [[TitanConfig]]
- [[TitanSpawnerService]]
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `BossRushService.isActive()`
- `BossRushService.getCashBonusMultiplier()`
- `BossRushService.getSalvageSpeedMultiplier()`
- `BossRushService.resetBossRushState()`
- `BossRushService.startBossRush()`
- `BossRushService.triggerBossRushForTest()`
- `BossRushService.advanceBossRushStageForTest()`
- `BossRushService.completeBossRushForTest()`
- `BossRushService.init()`

