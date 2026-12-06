---
tags: [service, server]
layer: server
status: active
source: src/server/services/AdminTestService.luau
loc: 955
security_audit: false
player_removing_cleanup: false
---

# AdminTestService

> **Layer:** Server Service | **Source:** `src/server/services/AdminTestService.luau` | **LOC:** 955 | **Dashboard:** [[00_Dashboard]]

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
- [[MutationMasteryService]]
- [[OverloadPhaseService]]
- [[PlayerDataService]]
- [[RebirthService]]
- `Remotes`
- [[SalvageService]]
- [[TitanBossAttackService]]
- [[TitanConfig]]
- [[TitanSpawnerService]]
- [[ToolVisualService]]
- [[WeatherService]]
- [[WorldBuilderService]]
- [[WorldEventService]]
- [[WorldHazardBoundaryService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `AdminTestService.runCombatLoopSmokeTest()`
- `AdminTestService.init()`

