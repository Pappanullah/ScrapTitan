---
tags: [service, server]
layer: server
status: active
source: src/server/services/AdminTestService.luau
loc: 1461
security_audit: false
player_removing_cleanup: false
---

# AdminTestService

> **Layer:** Server Service | **Source:** `src/server/services/AdminTestService.luau` | **LOC:** 1461 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AsphaltAudioAssets]]
- [[AssetRegistry]]
- [[AuctionService]]
- [[BossPhaseConfig]]
- [[BossRushService]]
- [[CarryService]]
- [[CoopEventConfig]]
- [[CrewService]]
- [[DailyRewardConfig]]
- [[DataService]]
- [[DockService]]
- [[DockTrophyService]]
- [[DockVisualProgressionService]]
- [[DroneFusionService]]
- [[EconomyConfig]]
- [[ExoCutterVisualService]]
- [[ExoVisualService]]
- [[ExtractionRiskService]]
- [[FinisherChainService]]
- [[FlashDealService]]
- [[GameInfo]]
- [[Monetization]]
- [[MutationMasteryService]]
- [[OnboardingConfig]]
- [[OverloadPhaseService]]
- [[PlayerDataService]]
- [[RaidRewardService]]
- [[RebirthService]]
- `Remotes`
- [[SalvageService]]
- [[ServerBountyService]]
- [[ServerOverdriveService]]
- [[TitanBossAttackService]]
- [[TitanConfig]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[ToolVisualService]]
- [[TutorialService]]
- [[Upgrades]]
- [[WeatherService]]
- [[WorldBuilderService]]
- [[WorldEventService]]
- [[WorldHazardBoundaryService]]
- [[ZoneFastTravelService]]
- [[ZoneGameplayService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `AdminTestService.runCombatLoopSmokeTest()`
- `AdminTestService.init()`

