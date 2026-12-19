# Zahlen (automatisch erzeugt, nicht von Hand ändern)

Neu erzeugen: `lune run tools/docs_zahlen_schreiben.luau`. Check 27 in `tests/run_all.luau` meldet,
wenn diese Datei nicht mehr zum Code passt.

| Was | Wert |
|---|---|
| Luau-Dateien in `src/` | 237 |
| Zeilen in `src/` | 105487 |
| Lune-Checks in `tests/run_all.luau` | 36 |
| Remote-Namen | 93 |
| 3D-Modelle (`FbxAssetIds`) | 243 |
| `SCHEMA_VERSION` | 6 |

## Dateien je Bereich
| Bereich | Dateien | Zeilen |
|---|---|---|
| `src/client/controllers` | 48 | 28457 |
| `src/client/init` | 1 | 118 |
| `src/client/ui` | 36 | 16529 |
| `src/server/init` | 1 | 219 |
| `src/server/services` | 84 | 43208 |
| `src/server/world` | 23 | 6883 |
| `src/shared/config` | 40 | 9314 |
| `src/shared/network` | 1 | 631 |
| `src/shared/utils` | 3 | 128 |

## Server-Services
AchievementService, AdminTestService, AirshipDropService, AnalyticsService, ArtDirectionService, AssetHydratorService, BadgeAwardService, BonusCoinService, BoostService, BossRushService, BossService, BountyService, CarryService, CatapultService, CompanionDroneService, ContextOfferService, CoopExtractionService, CoreCarrierService, CraftingService, CrewService, CutRulesService, DailyRewardService, DataService, DevConsoleService, DockDefenseService, DockService, DockSkinService, DockTrophyService, DockVisualProgressionService, DroneFusionService, DuoChallengeService, EmoteService, EnemyService, ExoCutterVisualService, ExoVisualService, ExtractionRiskService, FinisherChainService, FoundryService, GadgetService, GearService, GoldScrewService, HarbourCrabService, HarbourService, HoverboardService, LeaderboardService, MagnetService, MonetizationService, MutationMasteryService, PbrMaterialService, PetService, PlayerDataService, PlayerSettingsService, PlaytimeGiftService, QuestRotation, QuestService, RaidRewardService, RebirthService, RelicService, SalvageService, ScrapOutfitService, ScrapRainService, ScrapSprinterService, SeasonPassService, SecurityAudit, ServerBountyService, SkillTreeService, SupplyDropService, TeamGoalService, TitanBossAttackService, TitanCannonService, TitanShieldService, TitanSpawnerService, TitanVisuals, TitanWindowService, ToolVisualService, TradeService, TutorialService, UpgradeService, WeatherService, WorldBuilderService, WorldEventService, WorldHazardBoundaryService, WorldPerfAuditService, ZoneTravelService

## Client-Controller
AirshipController, AnimationController, AnnounceBanner, AudioEngineController, BazaarHubAnimator, BossBarController, BossCinematicController, CollectionController, CombatVfxController, CompanionController, CutFeelController, CutFeelV2, CutterController, CutterVfxController, DetachBurst, DevConsoleController, DockMarkerController, DoubleJumpController, DroneFollow, EmoteController, FeedbackController, FerrisRide, FtueGuideController, GadgetController, GearController, GoalArrows, GoldScrewController, HarbourLifeController, HoverboardController, LanguageController, LightingController, MagnetFlight, ParkourController, PetBotController, PlayFun, PlaytimeGiftHud, PopupQueue, SceneryController, SeeThroughController, SettingsController, SignController, SprintController, TitanRigAnimator, TutorialController, WildlifeController, WorldAnimatorController, ZoneAtmosphereController, ZoneMapController

## Fenster und Anzeigen (UI)
ActionFeedHud, ChipStack, ComboBannerHud, ContextOfferHud, CustomizationModal, DailyRewardModal, DroneFusionModal, IndexModal, MainHud, MinimapHud, Overhaul72Hud, QuestAndCodesModal, SeasonPassModal, SettingsModal, ShopModal, SkillTreeModal, TradeModal, UiTheme

## Fenster-Bausteine (`ui/hud`)
BoostPage, DailyWindow, DevConsoleWindow, DroneWindow, IndexWindow, NextGoalPill, PlaytimeRewardsWindow, QuestWindow, SettingsWindow, ShopIcons, ShopWindow, SkillWindow, StartHud, StarterPackWindow, StudsUiKit, StyleWindow, WindowKit, ZoneMapWindow

## Schalter (`FeatureFlags`)
SERVER_BOUNTY=false, TITAN_MUTATORS=false, ACID_RISE=false, GADGETS=false, WORLD_EVENTS=false, TRADE=false, SEASON_PASS=false, DOCK_DEFENSE=false, NEW_HUD=true, NEW_ISLAND=true, NEW_TITAN=true, NEW_CUT=true, CUT_V2=true, SCRAP_OUTFIT=true, NEW_UI_KIT=true
