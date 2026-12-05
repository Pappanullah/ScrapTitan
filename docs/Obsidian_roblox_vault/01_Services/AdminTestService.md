---
tags: [service, server]
layer: server
status: active
source: src/server/services/AdminTestService.luau
loc: 836
security_audit: false
player_removing_cleanup: false
---

# AdminTestService

> **Layer:** Server Service | **Source:** `src/server/services/AdminTestService.luau` | **LOC:** 836 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AsphaltAudioAssets]]
- [[AssetRegistry]]
- [[AuctionService]]
- [[BossRushService]]
- [[CarryService]]
- [[DataService]]
- [[DockService]]
- [[DockTrophyService]]
- [[FinisherChainService]]
- [[FlashDealService]]
- [[OverloadPhaseService]]
- [[PlayerDataService]]
- [[RebirthService]]
- [[SalvageService]]
- [[TitanBossAttackService]]
- [[TitanConfig]]
- [[TitanSpawnerService]]
- [[ToolVisualService]]
- [[WorldBuilderService]]
- [[WorldEventService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `AdminTestService.runCombatLoopSmokeTest()`
- `AdminTestService.init()`

