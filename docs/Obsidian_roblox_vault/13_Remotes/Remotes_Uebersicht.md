---
type: moc
status: aktuell
beweisstufe: D
bereich: netzwerk
tags: [moc, remote]
aliases: [Remote-Liste]
quelle: src/shared/network/Remotes.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Remotes Uebersicht

TL;DR: Alle 95 RemoteEvents aus `REMOTE_NAMES` mit Richtung, Sendern und Empfaengern, aus dem Code gelesen (Stufe D). `OpenContractBoard` stand bis 24.12.2026 nicht in der Liste und wurde am selben Tag nachgetragen (siehe unten).

| Remote | Richtung | Sender | Empfaenger |
|---|---|---|---|
| [[ActionFeed]] | Server -> Client | [[AchievementService]], [[AirshipDropService]], [[AnalyticsService]], [[BossRushService]], [[BossService]], [[BountyService]], [[CoopExtractionService]], [[DuoChallengeService]] und 22 weitere (vollstaendig in der Notiz des Remotes) | [[ActionFeedHud]], [[AnnounceBanner]] |
| [[AerialBoostState]] | Server -> Client | [[SalvageService]], [[WorldBuilderService]] | [[AudioEngineController]], [[CombatVfxController]], [[ComboBannerHud]], [[MainHud]] |
| [[ArmorShearFx]] | Server -> Client | [[SalvageService]] |  |
| [[BoostAction]] | Client -> Server | [[BoostPage]] | [[BoostService]] |
| [[BoostState]] | Server -> Client | [[BoostService]] | [[BoostPage]] |
| [[BossAttackTelegraph]] | Server -> Client | [[TitanBossAttackService]] | [[AudioEngineController]], [[CombatVfxController]], [[MainHud]] |
| [[BossIntroEvent]] | Server -> Client | [[TitanSpawnerService]] | [[BossCinematicController]] |
| [[BossTelegraphFx]] | Server -> Client | [[TitanBossAttackService]] | [[AudioEngineController]], [[TitanRigAnimator]] |
| [[BuyDockDefense]] | Client -> Server |  | [[DockDefenseService]] |
| [[BuyGadget]] | Client -> Server | [[GadgetController]] | [[GadgetService]] |
| [[BuyOrEquipDockSkin]] | Client -> Server | [[StyleWindow]] | [[DockSkinService]] |
| [[BuyUpgrade]] | Client -> Server | [[ShopWindow]] | [[UpgradeService]] |
| [[CannonStateSync]] | Server -> Client | [[TitanSpawnerService]] | [[MainHud]] |
| [[CatapultLandFx]] | Server -> Client | [[CatapultService]] |  |
| [[CatapultLaunchFx]] | Server -> Client | [[CatapultService]] |  |
| [[ClaimDailyReward]] | Client -> Server | [[DailyWindow]] | [[DailyRewardService]] |
| [[ClaimPassTier]] | Client -> Server | [[SeasonPassModal]] | [[SeasonPassService]] |
| [[ClaimQuest]] | Client -> Server | [[QuestWindow]] | [[QuestService]] |
| [[ContextOffer]] | Server -> Client | [[ContextOfferService]] | [[ContextOfferHud]] |
| [[CoopSynergyState]] | Server -> Client | [[CoopExtractionService]] | [[BossCinematicController]], [[MainHud]] |
| [[CoreExtractionCelebration]] | Server -> Client | [[CarryService]] |  |
| [[CraftRelic]] | Client -> Server | [[SeasonPassModal]] | [[RelicService]] |
| [[CrewAction]] | Client -> Server | [[TradeModal]] | [[CrewService]] |
| [[CrewUpdate]] | Server -> Client | [[CrewService]] | [[MainHud]] |
| [[CutBreakGroup]] | Client -> Server | [[CutterController]] | [[CompanionDroneService]], [[SalvageService]] |
| [[CutFeedback]] | Server -> Client | [[SalvageService]] | [[FeedbackController]] |
| [[CutV2State]] | Server -> Client | [[SalvageService]] | [[CutFeelV2]] |
| [[CutVfx]] | Server -> Client | [[SalvageService]] | [[AudioEngineController]], [[CombatVfxController]], [[CutFeelController]], [[CutterVfxController]], [[TitanRigAnimator]] |
| [[CutterBeamFx]] | Server -> Client | [[CompanionDroneService]], [[SalvageService]] |  |
| [[CutterOverdrive]] | Client -> Server | [[CutterController]] | [[SalvageService]] |
| [[DamageNumber]] | Server -> Client | [[SalvageService]] | [[AudioEngineController]], [[CombatVfxController]] |
| [[DevConsoleAction]] | Client -> Server | [[DevConsoleController]] | [[DevConsoleService]] |
| [[DevConsoleState]] | Server -> Client | [[DevConsoleService]] | [[DevConsoleController]] |
| [[DroneFusionFx]] | unbekannt (nur indirekt benutzt) |  |  |
| [[DroneHaulFx]] | Server -> Client | [[CompanionDroneService]] | [[ContextOfferHud]] |
| [[DropScrap]] | Client -> Server | [[MainHud]] | [[CarryService]] |
| [[DuoChallengeSync]] | Server -> Client | [[DuoChallengeService]] | [[ContextOfferHud]] |
| [[EquipRelic]] | Client -> Server | [[SeasonPassModal]] | [[RelicService]] |
| [[EquipTitle]] | Client -> Server | [[StyleWindow]] | [[AchievementService]] |
| [[ExtractionJackpotFx]] | Server -> Client | [[ExtractionRiskService]] |  |
| [[FriendCoopBonusSync]] | Server -> Client | [[AnalyticsService]] | [[Overhaul72Hud]] |
| [[FuseCores]] | Client -> Server |  | [[CraftingService]] |
| [[GadgetVfx]] | Server -> Client | [[DockDefenseService]], [[GadgetService]] | [[GadgetController]] |
| [[GearAction]] | Client -> Server | [[GearController]] | [[GearService]] |
| [[GearState]] | Server -> Client | [[GearService]] | [[GearController]] |
| [[HangarHypeFx]] | Server -> Client | [[DockVisualProgressionService]] |  |
| [[HangarUpgradeFx]] | Server -> Client | [[DockVisualProgressionService]] |  |
| [[HazardDeathFx]] | unbekannt (nur indirekt benutzt) |  |  |
| [[HoverboardState]] | Server -> Client | [[CarryService]], [[HoverboardService]] | [[HoverboardController]] |
| [[InspectDockShowcase]] | Server -> Client | [[DockTrophyService]] | [[MainHud]] |
| [[KoLossOffer]] | Server -> Client | [[ExtractionRiskService]] | [[Overhaul72Hud]] |
| [[LootOrbBurst]] | Server -> Client | [[ExtractionRiskService]], [[RaidRewardService]], [[SalvageService]], [[ServerBountyService]] |  |
| [[MagnetBeamVfx]] | Server -> Client |  | [[CutterVfxController]] |
| [[PartBurst]] | Server -> Client | [[TitanSpawnerService]] | [[DetachBurst]] |
| [[PetAction]] | Client -> Server | [[CollectionController]] | [[PetService]] |
| [[OpenContractBoard]] | Server -> Client | [[WorldBuilderService]] | keiner ermittelt |
| [[PetState]] | Server -> Client | [[PetService]] | [[CollectionController]] |
| [[PlayEmote]] | beide Richtungen | [[EmoteController]], [[EmoteService]] | [[EmoteController]], [[EmoteService]] |
| [[RaidMvpBanner]] | Server -> Client | [[RaidRewardService]] |  |
| [[RareDropBanner]] | Server -> Client | [[CarryService]] |  |
| [[RedeemCode]] | Client -> Server | [[QuestWindow]] | [[MonetizationService]] |
| [[RequestDroneFusion]] | Client -> Server | [[DroneWindow]] | [[DroneFusionService]] |
| [[RequestRebirth]] | Client -> Server | [[SkillWindow]] | [[RebirthService]] |
| [[RespecSkills]] | Client -> Server | [[SkillWindow]] | [[SkillTreeService]] |
| [[SabotageFeedback]] | Server -> Client | [[CrewService]], [[DockService]] | [[LightingController]] |
| [[SeasonLevelUp]] | Server -> Client | [[PlayerDataService]] | [[LevelUpController]] |
| [[ServerBountySync]] | Server -> Client | [[ServerBountyService]] |  |
| [[ServerEventBanner]] | Server -> Client | [[MonetizationService]] | [[FeedbackController]] |
| [[SetGiftTarget]] | Client -> Server |  | [[MonetizationService]] |
| [[SkipTutorial]] | Client -> Server | [[TutorialController]] | [[TutorialService]] |
| [[SquadLinkFx]] | Server -> Client | [[SalvageService]] |  |
| [[StarterPackOffer]] | Server -> Client | [[MonetizationService]] | [[StarterPackWindow]] |
| [[StateSync]] | Server -> Client | [[PlayerDataService]] | [[AnimationController]], [[CombatVfxController]], [[ComboBannerHud]], [[DroneWindow]], [[FeedbackController]], [[FtueGuideController]], [[GadgetController]], [[MainHud]] und 5 weitere (vollstaendig in der Notiz des Remotes) |
| [[TitanAnimEvent]] | Server -> Client | [[TitanBossAttackService]], [[TitanSpawnerService]] | [[AudioEngineController]], [[TitanRigAnimator]] |
| [[TitanCannonState]] | Server -> Client | [[TitanCannonService]] | [[Overhaul72Hud]] |
| [[TitanCollapseFinisher]] | Server -> Client | [[SalvageService]], [[TitanSpawnerService]] | [[AudioEngineController]], [[CombatVfxController]], [[MainHud]], [[TitanRigAnimator]] |
| [[TitanCollapseFx]] | Server -> Client | [[TitanSpawnerService]] |  |
| [[TitanImpact]] | Server -> Client | [[TitanSpawnerService]] | [[AudioEngineController]], [[BossCinematicController]], [[FeedbackController]] |
| [[TitanMutatorSync]] | Server -> Client | [[TitanSpawnerService]] | [[MainHud]] |
| [[TitanStaggerState]] | Server -> Client | [[SalvageService]] | [[CombatVfxController]], [[MainHud]], [[TitanRigAnimator]] |
| [[TitanStateSync]] | Server -> Client | [[TitanSpawnerService]] | [[BossCinematicController]], [[CombatVfxController]], [[MainHud]] |
| [[Toast]] | Server -> Client | [[PlayerDataService]] | [[MainHud]] |
| [[ToggleDockShield]] | Client -> Server | [[MainHud]] | [[DockService]] |
| [[ToggleHoverboard]] | Client -> Server | [[HoverboardController]] | [[HoverboardService]] |
| [[TradeAction]] | Client -> Server | [[TradeModal]] | [[TradeService]] |
| [[TradeUpdate]] | Server -> Client | [[TradeService]] | [[MainHud]] |
| [[TutorialComplete]] | Server -> Client | [[TutorialService]] | [[FtueGuideController]], [[TutorialController]] |
| [[UnlockSkill]] | Client -> Server | [[SkillWindow]] | [[SkillTreeService]] |
| [[UpdateSetting]] | Client -> Server | [[SettingsController]] | [[PlayerSettingsService]] |
| [[UseGadget]] | Client -> Server | [[GadgetController]] | [[GadgetService]] |
| [[WeatherState]] | Server -> Client | [[WeatherService]] | [[LightingController]] |
| [[WorldEventPulse]] | Server -> Client | [[DockService]], [[TitanSpawnerService]], [[WorldEventService]] | [[AudioEngineController]], [[CombatVfxController]], [[FeedbackController]] |
| [[WorldEventState]] | Server -> Client | [[WorldEventService]] | [[LightingController]], [[MainHud]] |
| [[ZoneMapAction]] | Client -> Server | [[ZoneMapController]] | [[ZoneTravelService]] |
| [[ZoneMapState]] | Server -> Client | [[ZoneTravelService]] | [[ZoneMapController]] |

## Befund (behoben)
`OpenContractBoard` wird in `WorldBuilderService.luau:4413` per `Remotes.get("OpenContractBoard"):FireClient(player)` benutzt und stand nicht in `REMOTE_NAMES`. Behoben am 24.12.2026: der Name steht jetzt als letzter Eintrag in `REMOTE_NAMES`. Im Spiel gemessen (Stufe B, Server-Ansicht): 95 Remotes im Ordner, `OpenContractBoard` ist ein RemoteEvent, `FireClient` lief ohne Fehler. Offen: in `src/client` hoert niemand auf dieses Remote, und das Terminal liegt mit `NEW_ISLAND` an im geparkten `ServerStorage.LegacyWorld`. Siehe [[Vorfall_OpenContractBoard_fehlt]] und [[OpenContractBoard]].

Siehe auch: [[Systeme_Uebersicht]], [[Remotes]], [[SecurityAudit]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[00_Dashboard]]
