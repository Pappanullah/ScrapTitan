# Karte: Spielstand-Felder (SCHEMA_VERSION 6)

Aus dem Text gelesen (Stufe D). "schreibt" = Zuweisung an profile/data.FELD oder einen Eintrag darin.

| Feld | Art | schreibt | liest |
|---|---|---|---|
| schemaVersion | `number` | DataService | - |
| cash | `number` | AdminTestService, DataService, PlayerDataService, RebirthService | AchievementService, ContextOfferService, DockService, DockVisualProgressionService, ExoVisualService, IslandDock, LeaderboardService, PlaytimeGiftService, TradeService, WorldBuilderService |
| upgrades | `{ [string]: number }` | DataService, PlayerDataService | BadgeAwardService, ContextOfferService, DockVisualProgressionService, ExoVisualService |
| coreInventory | `{ Remotes.CarriedItem }` | DataService, DockService, MonetizationService | - |
| socketCores | `{ [string]: Remotes.CarriedItem? }` | DataService, PlayerDataService | DockService, DockVisualProgressionService, EmoteService, MonetizationService, SkillTreeService |
| discoveredIndex | `{ [string]: boolean }` | CarryService, CraftingService, DailyRewardService, DataService, MonetizationService, PlayerDataService, SeasonPassService | AchievementService |
| pity | `PityData` | **niemand** | DataService, MonetizationService, PlayerDataService |
| redeemedCodes | `{ [string]: boolean }` | DataService, MonetizationService | - |
| ownedPasses | `{ [string]: boolean }` | DataService, MonetizationService | PlayerDataService |
| starterPackClaimed | `boolean` | DataService, MonetizationService | - |
| processedReceipts | `{ [string]: boolean }` | DataService, MonetizationService | - |
| onboardingStep | `number` | AdminTestService, AnalyticsService, DataService, TutorialService | BadgeAwardService, PlayerDataService |
| ownedGadgets | `{ [string]: boolean }` | DataService, PlayerDataService | - |
| ownedDefenses | `{ [string]: boolean }` | DataService, PlayerDataService | - |
| questProgress | `{ [string]: number }` | DataService, QuestRotation, QuestService | GoldScrewService, PlayerDataService |
| questClaimed | `{ [string]: boolean }` | DataService, QuestRotation, QuestService | PlayerDataService |
| rebirths | `number` | AdminTestService, DataService, RebirthService | AchievementService, DockVisualProgressionService, ExoVisualService, LeaderboardService, PlayerDataService |
| skillPoints | `number` | AdminTestService, DataService, PlayerDataService, SkillTreeService | QuestService |
| unlockedSkills | `{ [string]: boolean }` | AdminTestService, DataService, SkillTreeService | AchievementService, PlayerDataService |
| dailyStreak | `number` | AdminTestService, DailyRewardService, DataService | PlayerDataService |
| lastDailyClaimDay | `number` | AdminTestService, DailyRewardService, DataService | PlayerDataService |
| freeSpins | `number` | AdminTestService, DailyRewardService, DataService, MonetizationService, RaidRewardService, SeasonPassService, SupplyDropService | PlayerDataService |
| droneTier | `number?` | DataService, DroneFusionService | - |
| tutorialRewardClaimed | `boolean` | AdminTestService, DataService, TutorialService | PlayerDataService |
| seasonXp | `number` | DataService, PlayerDataService | AchievementService, LeaderboardService, SeasonPassService |
| claimedPassTiers | `{ [string]: boolean }` | DataService, SeasonPassService | PlayerDataService |
| ownedRelics | `{ Remotes.OwnedRelic }` | DataService, RelicService | AchievementService, PlayerDataService |
| equippedRelics | `{ string }` | DataService, RelicService | PlayerDataService |
| unlockedAchievements | `{ [string]: boolean }` | AchievementService, DataService | PlayerDataService |
| equippedTitle | `string` | AchievementService, DataService | PlayerDataService |
| ownedDockSkins | `{ [string]: boolean }` | DataService, DockSkinService | PlayerDataService |
| equippedDockSkin | `string` | DataService, DockSkinService | PlayerDataService |
| salesCount | `number` | DataService | PlayerDataService |
| titanCount | `number` | DataService | FoundryService |
| visitCount | `number` | DataService, PlayerDataService | - |
| lastVisitDay | `number` | PlayerDataService | - |
| settings | `{ [string]: boolean | number | string }` | DataService, PlayerSettingsService | - |
