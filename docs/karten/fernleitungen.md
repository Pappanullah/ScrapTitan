# Karte: Fernleitungen

101 Leitungen. Die Spalten zum Schutz sind aus dem Text gelesen (Stufe D):
ein "nein" heisst nachsehen, nicht automatisch Fehler (die Pruefung kann in einer Unterfunktion stehen).

## Vom Spieler zum Server

| Leitung | Empfaenger | Haeufigkeit begrenzt | Typ geprueft | lebt | Abstand | Sender |
|---|---|---|---|---|---|---|
| CutBreakGroup | CompanionDroneService | ja | ja | - | - | CutterController |
| CutBreakGroup | SalvageService | ja | ja | - | ja | CutterController |
| PickupScrap | CarryService | ja | ja | - | - | **niemand** |
| DropScrap | CarryService | ja | **nein** | - | - | MainHud |
| BuyUpgrade | UpgradeService | ja | ja | - | - | ShopModal, ShopWindow |
| MagnetSnatch | SabotageService | ja | ja | - | - | SabotageController |
| ToggleDockShield | DockService | ja | **nein** | - | - | MainHud |
| RedeemCode | MonetizationService | ja | ja | - | - | QuestAndCodesModal, QuestWindow, ShopModal |
| RequestSpin | MonetizationService | ja | ja | - | - | CrateRouletteModal |
| SetGiftTarget | MonetizationService | ja | ja | - | - | ShopModal |
| BuyGadget | GadgetService | ja | ja | - | - | GadgetController, ShopModal |
| UseGadget | GadgetService | ja | ja | ja | - | GadgetController, ShopModal |
| BuyDockDefense | DockDefenseService | ja | ja | - | - | ShopModal |
| FuseCores | CraftingService | ja | ja | - | - | ShopModal |
| ClaimQuest | QuestService | ja | ja | - | - | QuestAndCodesModal, QuestWindow |
| TradeAction | TradeService | ja | ja | - | - | TradeModal |
| AuctionBid | AuctionService | ja | **nein** | - | - | MainHud |
| CrewAction | CrewService | ja | ja | - | - | TradeModal |
| UnlockSkill | SkillTreeService | ja | ja | - | - | SkillTreeModal, SkillWindow |
| RespecSkills | SkillTreeService | ja | **nein** | - | - | SkillTreeModal, SkillWindow |
| RequestRebirth | RebirthService | ja | **nein** | - | - | SkillTreeModal, SkillWindow |
| SkipTutorial | TutorialService | ja | **nein** | - | - | TutorialController |
| ClaimDailyReward | DailyRewardService | ja | **nein** | - | - | DailyRewardModal, DailyWindow |
| UpdateSetting | PlayerSettingsService | ja | **nein** | - | - | SettingsController |
| PlayEmote | EmoteService | ja | ja | - | - | EmoteController |
| CutterOverdrive | SalvageService | ja | **nein** | ja | - | CutterController |
| CraftRelic | RelicService | ja | **nein** | - | - | SeasonPassModal |
| EquipRelic | RelicService | ja | ja | - | - | SeasonPassModal |
| ClaimPassTier | SeasonPassService | ja | ja | - | - | SeasonPassModal |
| ToggleHoverboard | HoverboardService | ja | **nein** | ja | - | HoverboardController |
| EquipTitle | AchievementService | ja | ja | - | - | CustomizationModal, StyleWindow |
| BuyOrEquipDockSkin | DockSkinService | ja | ja | - | - | CustomizationModal, StyleWindow |
| ClaimContract | ContractService | ja | ja | - | - | MainHud |
| RequestFastTravel | ZoneFastTravelService | ja | ja | ja | - | **niemand** |
| RequestDroneFusion | DroneFusionService | ja | **nein** | ja | - | DroneWindow |

## Vom Server zum Spieler

| Leitung | sendet | empfaengt |
|---|---|---|
| StateSync | PlayerDataService | AnimationController, CombatVfxController, ComboBannerHud, DroneWindow, FeedbackController, FtueGuideController, GadgetController, MainHud, MinimapHud, NextGoalPill, Overhaul72Hud, StartHud, TutorialController |
| TitanStateSync | TitanSpawnerService | BossCinematicController, CombatVfxController, MainHud |
| TitanImpact | TitanSpawnerService | AudioEngineController, BossCinematicController, FeedbackController |
| WorldEventState | WorldEventService | LightingController, MainHud |
| WorldEventPulse | DockService, OverloadPhaseService, TitanSpawnerService, WorldEventService | AudioEngineController, CombatVfxController, FeedbackController |
| PartBurst | TitanSpawnerService | DetachBurst |
| CoreAlarmState | CoreAlarmService | AudioEngineController, FeedbackController, LightingController, SabotageController |
| SabotageFeedback | CrewService, DockService, SabotageService | LightingController |
| CutFeedback | SalvageService | FeedbackController |
| CutVfx | SalvageService | AudioEngineController, CombatVfxController, CutFeelController, CutterVfxController, TitanRigAnimator |
| MagnetBeamVfx | SabotageService | CutterVfxController |
| GadgetVfx | DockDefenseService, GadgetService | GadgetController |
| TradeUpdate | TradeService | MainHud |
| AuctionUpdate | AuctionService | MainHud |
| CrewUpdate | CrewService | MainHud |
| SpinResult | MonetizationService | FeedbackController, MainHud |
| ServerEventBanner | MonetizationService | FeedbackController |
| StarterPackOffer | MonetizationService | StarterPackWindow |
| Toast | PlayerDataService | MainHud |
| TutorialComplete | TutorialService | FtueGuideController, TutorialController |
| PlayEmote | EmoteService | EmoteController |
| BossAttackTelegraph | TitanBossAttackService | AudioEngineController, CombatVfxController, MainHud |
| DamageNumber | PitRailgunService, SalvageService | AudioEngineController, CombatVfxController |
| ActionFeed | AchievementService, AirshipDropService, AnalyticsService, BossRushService, BountyService, ContractService, CoopExtractionService, DuoChallengeService, FinisherChainService, FoundryService, GoldScrewService, HarbourCrabService, HarbourService, OverloadPhaseService, PitRailgunService, RaidRewardService, SalvageService, ScrapRainService, ScrapSprinterService, ServerBountyService, ServerOverdriveService, SupplyDropService, TeamGoalService, TitanBossAttackService, TitanCannonService, TitanShieldService, TitanSpawnerService, TitanWindowService, WeatherService | ActionFeedHud, AnnounceBanner |
| HoverboardState | CarryService, HoverboardService | HoverboardController |
| WeatherState | WeatherService | LightingController |
| RailgunFireVfx | PitRailgunService | CombatVfxController |
| CoopSynergyState | CoopExtractionService | BossCinematicController, MainHud |
| BossIntroEvent | TitanSpawnerService | BossCinematicController |
| CannonStateSync | TitanSpawnerService | MainHud |
| TitanAnimEvent | OverloadPhaseService, TitanBossAttackService, TitanSpawnerService | AudioEngineController, TitanRigAnimator |
| OverloadPhaseState | OverloadPhaseService | AudioEngineController, CombatVfxController, LightingController, MainHud |
| OpenHubStation | NpcHubService | MainHud |
| ContractSync | ContractService | MainHud |
| OpenContractBoard | WorldBuilderService | MainHud |
| TitanMutatorSync | TitanSpawnerService | MainHud |
| TitanCollapseFinisher | SalvageService, TitanSpawnerService | AudioEngineController, CombatVfxController, MainHud, TitanRigAnimator |
| TrophyShowcaseSync | DockTrophyService | MainHud |
| AerialBoostState | OverloadPhaseService, SalvageService, WorldBuilderService | AudioEngineController, CombatVfxController, ComboBannerHud, MainHud |
| InspectDockShowcase | DockTrophyService | MainHud |
| TitanStaggerState | SalvageService | CombatVfxController, MainHud, TitanRigAnimator |
| HazardDeathFx | WorldHazardBoundaryService | MainHud |
| LootOrbBurst | ExtractionRiskService, RaidRewardService, SalvageService, ServerBountyService, ZoneGameplayService | CombatVfxController |
| RareDropBanner | CarryService, ZoneGameplayService | MainHud |
| BossTelegraphFx | TitanBossAttackService | AudioEngineController, CombatVfxController, TitanRigAnimator |
| CoreExtractionCelebration | CarryService | CombatVfxController |
| HangarHypeFx | DockVisualProgressionService | CombatVfxController |
| RaidMvpBanner | RaidRewardService | CombatVfxController, MainHud |
| FastTravelFx | ZoneFastTravelService | CombatVfxController |
| CutterBeamFx | CompanionDroneService, SalvageService | CombatVfxController |
| ServerOverdriveFx | ServerOverdriveService | CombatVfxController, MainHud |
| ArmorShearFx | SalvageService | CombatVfxController |
| TitanCollapseFx | TitanSpawnerService | CombatVfxController |
| ExtractionJackpotFx | ExtractionRiskService | CombatVfxController, MainHud |
| ServerBountySync | ServerBountyService | MainHud |
| SquadLinkFx | SalvageService | CombatVfxController |
| CatapultLaunchFx | CatapultService | CombatVfxController |
| CatapultLandFx | CatapultService | CombatVfxController |
| TitanCannonState | TitanCannonService | Overhaul72Hud |
| FriendCoopBonusSync | AnalyticsService | Overhaul72Hud |
| KoLossOffer | ExtractionRiskService | Overhaul72Hud |
| DroneHaulFx | CompanionDroneService | ContextOfferHud |
| ContextOffer | ContextOfferService | ContextOfferHud |
| DuoChallengeSync | DuoChallengeService | ContextOfferHud |
| CutV2State | SalvageService | CutFeelV2 |

## Ohne jede Nutzung im Text

- PlaceCoreOnSocket
