# Zahlen (automatisch erzeugt, nicht von Hand ändern)

Neu erzeugen: `lune run tools/docs_zahlen_schreiben.luau`. Check 27 in `tests/run_all.luau` meldet,
wenn diese Datei nicht mehr zum Code passt.

| Was | Wert |
|---|---|
| Luau-Dateien in `src/` | 226 |
| Zeilen in `src/` | 99752 |
| Lune-Checks in `tests/run_all.luau` | 32 |
| Remote-Namen | 89 |
| 3D-Modelle (`FbxAssetIds`) | 164 |
| `SCHEMA_VERSION` | 6 |

## Dateien je Bereich
| Bereich | Dateien | Zeilen |
|---|---|---|
| `src/client/controllers` | 45 | 27244 |
| `src/client/init` | 1 | 112 |
| `src/client/ui` | 33 | 14888 |
| `src/server/init` | 1 | 215 |
| `src/server/services` | 82 | 42307 |
| `src/server/world` | 23 | 6699 |
| `src/shared/config` | 37 | 7532 |
| `src/shared/network` | 1 | 627 |
| `src/shared/utils` | 3 | 128 |

## Server-Services
AchievementService, AdminTestService, AirshipDropService, AnalyticsService, ArtDirectionService, AssetHydratorService, BadgeAwardService, BonusCoinService, BossRushService, BossService, BountyService, CarryService, CatapultService, CompanionDroneService, ContextOfferService, CoopExtractionService, CoreCarrierService, CraftingService, CrewService, CutRulesService, DailyRewardService, DataService, DevConsoleService, DockDefenseService, DockService, DockSkinService, DockTrophyService, DockVisualProgressionService, DroneFusionService, DuoChallengeService, EmoteService, EnemyService, ExoCutterVisualService, ExoVisualService, ExtractionRiskService, FinisherChainService, FoundryService, GadgetService, GearService, GoldScrewService, HarbourCrabService, HarbourService, HoverboardService, LeaderboardService, MagnetService, MonetizationService, MutationMasteryService, PbrMaterialService, PlayerDataService, PlayerSettingsService, PlaytimeGiftService, QuestRotation, QuestService, RaidRewardService, RebirthService, RelicService, SalvageService, ScrapOutfitService, ScrapRainService, ScrapSprinterService, SeasonPassService, SecurityAudit, ServerBountyService, SkillTreeService, SupplyDropService, TeamGoalService, TitanBossAttackService, TitanCannonService, TitanShieldService, TitanSpawnerService, TitanVisuals, TitanWindowService, ToolVisualService, TradeService, TutorialService, UpgradeService, WeatherService, WorldBuilderService, WorldEventService, WorldHazardBoundaryService, WorldPerfAuditService, ZoneTravelService

## Client-Controller
AirshipController, AnimationController, AnnounceBanner, AudioEngineController, BazaarHubAnimator, BossBarController, BossCinematicController, CombatVfxController, CutFeelController, CutFeelV2, CutterController, CutterVfxController, DetachBurst, DevConsoleController, DockMarkerController, DoubleJumpController, DroneFollow, EmoteController, FeedbackController, FerrisRide, FtueGuideController, GadgetController, GearController, GoalArrows, GoldScrewController, HarbourLifeController, HoverboardController, LanguageController, LightingController, MagnetFlight, ParkourController, PetBotController, PlayFun, PlaytimeGiftHud, PopupQueue, SceneryController, SeeThroughController, SettingsController, SignController, SprintController, TitanRigAnimator, TutorialController, WildlifeController, WorldAnimatorController, ZoneMapController

## Fenster und Anzeigen (UI)
ActionFeedHud, ChipStack, ComboBannerHud, ContextOfferHud, CustomizationModal, DailyRewardModal, DroneFusionModal, IndexModal, MainHud, MinimapHud, Overhaul72Hud, QuestAndCodesModal, SeasonPassModal, SettingsModal, ShopModal, SkillTreeModal, TradeModal, UiTheme

## Fenster-Bausteine (`ui/hud`)
DailyWindow, DevConsoleWindow, DroneWindow, IndexWindow, NextGoalPill, QuestWindow, SettingsWindow, ShopIcons, ShopWindow, SkillWindow, StartHud, StarterPackWindow, StyleWindow, WindowKit, ZoneMapWindow

## Schalter (`FeatureFlags`)
SERVER_BOUNTY=false, TITAN_MUTATORS=false, ACID_RISE=false, GADGETS=false, WORLD_EVENTS=false, TRADE=false, SEASON_PASS=false, DOCK_DEFENSE=false, NEW_HUD=true, NEW_ISLAND=true, NEW_TITAN=true, NEW_CUT=true, CUT_V2=true, SCRAP_OUTFIT=true, NEW_UI_KIT=true
