---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/init.server.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Server_Init

TL;DR: Server-Startskript: laedt Konfigs, Remotes und bindet die Server-Services aus dem Ordner services ein (gelesen: Zeilen 1-80).

## Datei
`src/server/init.server.luau` (221 Zeilen), Schicht: Server-Start. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AchievementService]]
- [[AdminTestService]]
- [[AirshipDropService]]
- [[AnalyticsService]]
- [[ArtDirectionService]]
- [[AssetHydratorService]]
- [[BadgeAwardService]]
- [[BonusCoinService]]
- [[BoostService]]
- [[BossRushService]]
- [[BossService]]
- [[BountyService]]
- [[CarryService]]
- [[CatapultService]]
- [[CompanionDroneService]]
- [[ContextOfferService]]
- [[CoopExtractionService]]
- [[CoreCarrierService]]
- [[CraftingService]]
- [[CrewService]]
- [[DailyRewardService]]
- [[DataService]]
- [[DevConsoleService]]
- [[DockDefenseService]]
- [[DockService]]
- [[DockSkinService]]
- [[DockTrophyService]]
- [[DockVisualProgressionService]]
- [[DroneFusionService]]
- [[DuoChallengeService]]
- [[EmoteService]]
- [[EnemyService]]
- [[ExoCutterVisualService]]
- [[ExoVisualService]]
- [[ExtractionRiskService]]
- [[FinisherChainService]]
- [[FoundryService]]
- [[GadgetService]]
- [[GearService]]
- [[GoldScrewService]]
- [[HarbourCrabService]]
- [[HarbourService]]
- [[HoverboardService]]
- [[IslandBuilder]]
- [[LeaderboardService]]
- [[MagnetService]]
- [[MonetizationService]]
- [[MutationMasteryService]]
- [[PbrMaterialService]]
- [[PetService]]
- [[PlayerDataService]]
- [[PlayerSettingsService]]
- [[PlaytimeGiftService]]
- [[QuestService]]
- [[RaidRewardService]]
- [[RankStatService]]
- [[RebirthService]]
- [[RelicService]]
- [[SalvageService]]
- [[ScrapOutfitService]]
- [[ScrapRainService]]
- [[ScrapSprinterService]]
- [[SeasonPassService]]
- [[SecurityAudit]]
- [[ServerBountyService]]
- [[SkillTreeService]]
- [[SupplyDropService]]
- [[TeamGoalService]]
- [[TitanBossAttackService]]
- [[TitanCannonService]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[TitanWindowService]]
- [[ToolVisualService]]
- [[TradeService]]
- [[TutorialService]]
- [[UpgradeService]]
- [[WeatherService]]
- [[WorldBuilderService]]
- [[WorldEventService]]
- [[WorldHazardBoundaryService]]
- [[WorldPerfAuditService]]
- [[ZoneTravelService]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
