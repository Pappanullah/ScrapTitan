---
tags: [service, server]
layer: server
status: active
source: src/server/services/PlayerDataService.luau
loc: 491
security_audit: false
player_removing_cleanup: true
---

# PlayerDataService

> **Layer:** Server Service | **Source:** `src/server/services/PlayerDataService.luau` | **LOC:** 491 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[GadgetConfig]]
- [[Monetization]]
- `Remotes`
- [[SeasonPassConfig]]
- [[TitanConfig]]
- [[Upgrades]]

## Referenced By

- [[AchievementService]]
- [[AdminTestService]]
- [[AnomalyService]]
- [[AuctionService]]
- [[BossRushService]]
- [[BountyService]]
- [[CarryService]]
- [[CompanionDroneService]]
- [[ContractService]]
- [[CoreAlarmService]]
- [[CraftingService]]
- [[CrawlerAiService]]
- [[CrewService]]
- [[DailyRewardService]]
- [[DockDefenseService]]
- [[DockService]]
- [[DockSkinService]]
- [[DockTrophyService]]
- [[DockVisualProgressionService]]
- [[DroneFusionService]]
- [[EmoteService]]
- [[ExoCutterVisualService]]
- [[ExoVisualService]]
- [[ExtractionRiskService]]
- [[FlashDealService]]
- [[GadgetService]]
- [[HoverboardService]]
- [[LeaderboardService]]
- [[MonetizationService]]
- [[MutationMasteryService]]
- [[OverloadPhaseService]]
- [[PitRailgunService]]
- [[QuestService]]
- [[RaidRewardService]]
- [[RebirthService]]
- [[RelicService]]
- [[SabotageService]]
- [[SalvageService]]
- [[SeasonPassService]]
- [[ServerBountyService]]
- [[ServerOverdriveService]]
- [[SkillTreeService]]
- [[SupplyDropService]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[ToolVisualService]]
- [[TradeService]]
- [[TutorialService]]
- [[UpgradeService]]
- [[WorldBuilderService]]
- [[WorldEventService]]
- [[ZoneFastTravelService]]
- [[ZoneGameplayService]]

## Remotes Fired

- [[StateSync]] (`FireClient`)
- [[Toast]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `PlayerDataService.setServerEventProvider()`
- `PlayerDataService.init()`
- `PlayerDataService.ensureSession()`
- `PlayerDataService.get()`
- `PlayerDataService.ownsPass()`
- `PlayerDataService.ownsGadget()`
- `PlayerDataService.grantGadget()`
- `PlayerDataService.ownsDefense()`
- `PlayerDataService.grantDefense()`
- `PlayerDataService.addCombo()`
- `PlayerDataService.getComboMultiplier()`
- `PlayerDataService.getIndexBonusPercent()`
- `PlayerDataService.hasSkill()`
- `PlayerDataService.getRebirths()`
- `PlayerDataService.getSkillPoints()`
- `PlayerDataService.addSkillPoints()`
- `PlayerDataService.getDailyStatus()`
- `PlayerDataService.addSeasonXp()`
- `PlayerDataService.getRelicBonus()`
- `PlayerDataService.getCashMultiplier()`
- `PlayerDataService.addCash()`
- `PlayerDataService.spendCash()`
- `PlayerDataService.getUpgradeLevel()`
- `PlayerDataService.setUpgradeLevel()`
- `PlayerDataService.persistSocketCore()`
- `PlayerDataService.getCarriedWeight()`
- `PlayerDataService.getMaxWeight()`
- `PlayerDataService.isCarryingCore()`
- `PlayerDataService.isDockShieldActive()`
- `PlayerDataService.isOverchargeActive()`
- `PlayerDataService.getPassiveIncome()`
- `PlayerDataService.sync()`
- `PlayerDataService.sendToast()`

