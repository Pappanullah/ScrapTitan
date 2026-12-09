---
tags: [service, server]
layer: server
status: active
source: src/server/services/RaidRewardService.luau
loc: 263
security_audit: false
player_removing_cleanup: true
---

# RaidRewardService

> **Layer:** Server Service | **Source:** `src/server/services/RaidRewardService.luau` | **LOC:** 263 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CoopEventConfig]]
- [[PlayerDataService]]
- `Remotes`
- `Trove`

## Referenced By

- [[AdminTestService]]
- [[SalvageService]]
- [[TitanSpawnerService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[LootOrbBurst]] (`FireClient`)
- [[RaidMvpBanner]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `RaidRewardService.recordDamage()`
- `RaidRewardService.payoutAndReset()`
- `RaidRewardService.simulateMilestonesForTest()`
- `RaidRewardService.triggerMvpTest()`
- `RaidRewardService.init()`

