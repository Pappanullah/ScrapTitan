---
tags: [service, server]
layer: server
status: active
source: src/server/services/AnalyticsService.luau
loc: 196
security_audit: false
player_removing_cleanup: true
---

# AnalyticsService

> **Layer:** Server Service | **Source:** `src/server/services/AnalyticsService.luau` | **LOC:** 196 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[DataService]]
- [[Overhaul72Config]]
- `Remotes`

## Referenced By

- [[AuctionService]]
- [[CraftingService]]
- [[DailyRewardService]]
- [[DockDefenseService]]
- [[DockService]]
- [[DockSkinService]]
- [[GadgetService]]
- [[MonetizationService]]
- [[PlayerDataService]]
- [[QuestService]]
- [[RelicService]]
- [[SalvageService]]
- [[SeasonPassService]]
- [[SupplyDropService]]
- [[TutorialService]]
- [[UpgradeService]]
- [[WorldBuilderService]]

## Remotes Fired

- [[ActionFeed]] (`FireClient`)
- [[FriendCoopBonusSync]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `AnalyticsService.logFriendCoopJoin()`
- `AnalyticsService.getFriendBonusPercent()`
- `AnalyticsService.getFriendMultiplier()`
- `AnalyticsService.logOnboardingStep()`
- `AnalyticsService.logEconomySource()`
- `AnalyticsService.logEconomySink()`
- `AnalyticsService.init()`

