---
tags: [service, server]
layer: server
status: active
source: src/server/services/PlayerDataService.luau
loc: 527
security_audit: false
player_removing_cleanup: true
---

# PlayerDataService

> **Layer:** Server Service | **Source:** `src/server/services/PlayerDataService.luau` | **LOC:** 527 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[GadgetConfig]]
- [[Monetization]]
- [[Overhaul72Config]]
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
- [[CatapultService]]
- [[CompanionDroneService]]
- [[ContextOfferService]]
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
- [[DuoChallengeService]]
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
- [[TitanCannonService]]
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
- `PlayerDataService.getCarriedValue()`
- `PlayerDataService.getMaxWeight()`
- `PlayerDataService.isCarryingCore()`
- `PlayerDataService.isDockShieldActive()`
- `PlayerDataService.isOverchargeActive()`
- `PlayerDataService.getPassiveIncome()`
- `PlayerDataService.sync()`
- `PlayerDataService.sendToast()`

