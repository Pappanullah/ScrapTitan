# Zahlen (automatisch erzeugt, nicht von Hand ändern)

Neu erzeugen: `lune run tools/docs_zahlen_schreiben.luau`. Check 27 in `tests/run_all.luau` meldet,
wenn diese Datei nicht mehr zum Code passt.

| Was | Wert |
|---|---|
| Luau-Dateien in `src/` | 265 |
| Zeilen in `src/` | 115910 |
| Lune-Checks in `tests/run_all.luau` | 38 |
| Remote-Namen | 95 |
| 3D-Modelle (`FbxAssetIds`) | 188 |
| `SCHEMA_VERSION` | 6 |

## Dateien je Bereich
| Bereich | Dateien | Zeilen |
|---|---|---|
| `src/client/controllers` | 54 | 30272 |
| `src/client/init` | 1 | 164 |
| `src/client/ui` | 52 | 23178 |
| `src/server/init` | 1 | 221 |
| `src/server/services` | 86 | 44124 |
| `src/server/world` | 23 | 6877 |
| `src/shared/config` | 43 | 10163 |
| `src/shared/network` | 1 | 633 |
| `src/shared/utils` | 4 | 278 |

## Server-Services
AchievementService, AdminTestService, AirshipDropService, AnalyticsService, ArtDirectionService, AssetHydratorService, AttackFx, BadgeAwardService, BonusCoinService, BoostService, BossRushService, BossService, BountyService, CarryService, CatapultService, CompanionDroneService, ContextOfferService, CoopExtractionService, CoreCarrierService, CraftingService, CrewService, CutRulesService, DailyRewardService, DataService, DevConsoleService, DockDefenseService, DockService, DockSkinService, DockTrophyService, DockVisualProgressionService, DroneFusionService, DuoChallengeService, EmoteService, EnemyService, ExoCutterVisualService, ExoVisualService, ExtractionRiskService, FinisherChainService, FoundryService, GadgetService, GearService, GoldScrewService, HarbourCrabService, HarbourService, HoverboardService, LeaderboardService, MagnetService, MonetizationService, MutationMasteryService, PbrMaterialService, PetService, PlayerDataService, PlayerSettingsService, PlaytimeGiftService, QuestRotation, QuestService, RaidRewardService, RankStatService, RebirthService, RelicService, SalvageService, ScrapOutfitService, ScrapRainService, ScrapSprinterService, SeasonPassService, SecurityAudit, ServerBountyService, SkillTreeService, SupplyDropService, TeamGoalService, TitanBossAttackService, TitanCannonService, TitanShieldService, TitanSpawnerService, TitanVisuals, TitanWindowService, ToolVisualService, TradeService, TutorialService, UpgradeService, WeatherService, WorldBuilderService, WorldEventService, WorldHazardBoundaryService, WorldPerfAuditService, ZoneTravelService

## Client-Controller
AirshipController, AnimationController, AnnounceBanner, AudioEngineController, BazaarHubAnimator, BossAnimController, BossBarController, BossCinematicController, CollectionController, CombatVfxController, CompanionController, CutFeelController, CutFeelV2, CutterController, CutterVfxController, DetachBurst, DevConsoleController, DockMarkerController, DoubleJumpController, DroneFollow, EmoteController, EnemyAnimController, EnemyFxController, FeedbackController, FerrisRide, FtueGuideController, GadgetController, GearController, GoalArrows, GoldScrewController, HarbourLifeController, HoverboardController, LanguageController, LevelUpController, LightingController, MagnetFlight, ParkourController, PetBotController, PlayFun, PlaytimeGiftHud, PopupQueue, SceneryController, SeeThroughController, SettingsController, SignController, SpawnGuardController, SprintController, TitanDamageController, TitanRigAnimator, TutorialController, WeakpointController, WildlifeController, WorldAnimatorController, ZoneMapController

## Fenster und Anzeigen (UI)
ActionFeedHud, ChipStack, ComboBannerHud, ContextOfferHud, CustomizationModal, DailyRewardModal, DroneFusionModal, IndexModal, LoadingCover, MainHud, MinimapHud, Overhaul72Hud, QuestAndCodesModal, SeasonPassModal, SettingsModal, ShopModal, SkillTreeModal, StudsUi, ToastView, ToyUi, ToyWindow, TradeModal, UiKit, UiKitDaten, UiTheme, VictoryPanel

## Fenster-Bausteine (`ui/hud`)
BookToyView, BoostPage, DailyToyView, DailyWindow, DevConsoleWindow, DroneWindow, GearToyView, IndexToyView, IndexWindow, MapToyView, NextGoalPill, PartPictures, QuestToyView, QuestWindow, SettingsToyView, SettingsWindow, ShopIcons, ShopWindow, SkillWindow, StartHud, StarterPackWindow, StyleWindow, ToyHud, VictoryToyView, WindowKit, ZoneMapWindow

## Schalter (`FeatureFlags`)
SERVER_BOUNTY=false, TITAN_MUTATORS=false, ACID_RISE=false, GADGETS=false, WORLD_EVENTS=false, TRADE=false, SEASON_PASS=false, DOCK_DEFENSE=false, NEW_HUD=true, NEW_ISLAND=true, NEW_TITAN=true, NEW_CUT=true, CUT_V2=true, SCRAP_OUTFIT=true, NEW_UI_KIT=true, LOCK_LANDSCAPE=true, UI_BILDER=true, TOY_UI=true, ENEMY_MODELS=true, ENEMY_ANIMATIONS=false
