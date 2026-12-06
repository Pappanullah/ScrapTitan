---
tags: [service, server]
layer: server
status: active
source: src/server/services/CarryService.luau
loc: 634
security_audit: false
player_removing_cleanup: true
---

# CarryService

> **Layer:** Server Service | **Source:** `src/server/services/CarryService.luau` | **LOC:** 634 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[Monetization]]
- [[MutationConfig]]
- [[PlayerDataService]]
- `RateLimiter`
- `Remotes`
- [[TitanConfig]]
- [[Upgrades]]

## Referenced By

- [[AdminTestService]]
- [[AnomalyService]]
- [[AuctionService]]
- [[CompanionDroneService]]
- [[CraftingService]]
- [[CrawlerAiService]]
- [[DailyRewardService]]
- [[DockDefenseService]]
- [[DockService]]
- [[GadgetService]]
- [[HoverboardService]]
- [[OverloadPhaseService]]
- [[RelicService]]
- [[SabotageService]]
- [[SeasonPassService]]
- [[TitanSpawnerService]]
- [[TradeService]]
- [[UpgradeService]]
- [[WorldBuilderService]]
- [[WorldEventService]]

## Remotes Fired

- [[CoreExtractionCelebration]] (`FireAllClients`)
- [[HoverboardState]] (`FireClient`)
- [[RareDropBanner]] (`FireClient`)

## Remotes Handled

- [[DropScrap]] (`OnServerEvent`)
- [[PickupScrap]] (`OnServerEvent`)

## Public API

- `CarryService.setOnCoreCarrierChanged()`
- `CarryService.setOnPlayerDied()`
- `CarryService.recalculateWalkSpeed()`
- `CarryService.updateCarryVisuals()`
- `CarryService.registerDrop()`
- `CarryService.tryPickup()`
- `CarryService.spawnDropAtPosition()`
- `CarryService.dropLastItem()`
- `CarryService.transferCoreAtomic()`
- `CarryService.knockDropCarriedItems()`
- `CarryService.clearAllCarriedOnDeath()`
- `CarryService.init()`

