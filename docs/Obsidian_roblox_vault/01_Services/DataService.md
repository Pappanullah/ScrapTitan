---
tags: [service, server]
layer: server
status: active
source: src/server/services/DataService.luau
loc: 480
security_audit: false
player_removing_cleanup: true
---

# DataService

> **Layer:** Server Service | **Source:** `src/server/services/DataService.luau` | **LOC:** 480 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- `Remotes`

## Referenced By

- [[AchievementService]]
- [[AdminTestService]]
- [[AnalyticsService]]
- [[AuctionService]]
- [[ContractService]]
- [[CraftingService]]
- [[DailyRewardService]]
- [[DockSkinService]]
- [[MonetizationService]]
- [[PlayerDataService]]
- [[QuestService]]
- [[RebirthService]]
- [[RelicService]]
- [[SeasonPassService]]
- [[SkillTreeService]]
- [[SupplyDropService]]
- [[TradeService]]
- [[TutorialService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `DataService.loadForPlayer()`
- `DataService.getData()`
- `DataService.savePlayer()`
- `DataService.releasePlayer()`
- `DataService.init()`

