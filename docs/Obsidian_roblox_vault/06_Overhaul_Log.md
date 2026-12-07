---
tags: [changelog, overview]
layer: docs
status: active
---

# ScrapTitan Overhaul Log (18–64)

> Chronological architecture log of AAA Overhauls 18 through 64. Return to [[00_Dashboard]].

## Overhaul 63 & 64 — Volatile Extraction Greed Engine, Armor-Shear Destruction, Live Server Bounties, Squad-Link, 14-Check QA Fortress & 128 Blender PBR Assets
- **Volatile Extraction Greed Engine:** Added [[ExtractionRiskService]] (3D `VolatileCargoTank`, 4 `ZoneExtractionPods`, [[ExtractionJackpotFx]]) and `VolatileCargoChip` in [[MainHud]].
- **Live Server Bounties & Squad-Link:** Added [[ServerBountyService]] (`ServerBountyBoardStation`, [[ServerBountySync]], `ServerBountyChip` in [[MainHud]]) and [[SquadLinkFx]] co-op tether VFX.
- **Armor-Shear Destruction & Speedline Juice:** Added [[ArmorShearFx]], [[TitanCollapseFx]], and `SpeedlineVfx` (`MAX_SPEEDLINE_BARS = 12`) in [[CombatVfxController]].
- **14-Check QA Fortress & 128 Blender PBR Assets:** Expanded `tests/run_all.luau` to 14 checks (Checks 12–14: `Packages.Trove`, `UiTheme.COLORS.*`, tofu-box glyph whitelist), added `O63_SMOKE_PASS` (`26/26`) in [[AdminTestService]], and added 3 Blender PBR assets (`ZoneExtractionPodRig.fbx`, `TitanArmorPlateDebris.fbx`, `ServerBountyHoloBoard.fbx` — `128` `.fbx` total).

## Overhaul 61 & 62 — Plasma Exo-Cutter Combat Feel, Drone Fusion Fleet, 0–30s Golden Path, Server Overdrive Spectacle & 125 Blender PBR Assets
- **Plasma Exo-Cutter Combat Feel:** Added [[ExoCutterVisualService]] and [[CutterBeamFx]] for responsive plasma cutter rig and beam VFX feedback.
- **Drone Fusion Fleet:** Added [[DroneFusionService]] and [[DroneFusionModal]] wired via [[RequestDroneFusion]] and [[DroneFusionFx]].
- **0–30s Golden Path & 5-Zone Lighting Clarity:** Added [[FtueGuideController]] for 0–30s onboarding and upgraded 5-zone atmospheric clarity in [[LightingController]].
- **Server Overdrive Spectacle & 125 Blender PBR Assets:** Added [[ServerOverdriveService]] + [[ServerOverdriveFx]], `O61_SMOKE_PASS` (`25/25`) in [[AdminTestService]], and 3 new Blender PBR assets (`PlasmaExoCutterRig.fbx`, `FusionDroneCorePod.fbx`, `ServerOverdriveBeacon.fbx` — `125` `.fbx` total).

## Overhaul 59 & 60 — AAA Mesh Polish, Boss Choreography, Co-op Raid MVP, 6-Zone Fast Travel & 122 Blender PBR Assets
- **AAA Mesh Polish & PBR Auto-Mapping:** Extended [[AssetRegistry]] (`applyIndustrialPbrMaterials` + `alignBottom` / `maxExtent` in `cloneVisual`) and audited `100%` `BillboardGui` `LightInfluence = 0` compliance across world and UI.
- **Boss Attack Choreography, Stagger Kneel & Phase-2 Enrage:** Extended [[TitanRigAnimator]] with telegraphed boss attack choreography (`BossTelegraphFx`), `BossCounterWindowUntil` stagger kneel pose + pulsing weakpoint glow, and `TitanEnrageActive` Phase-2 Enrage (`< 40%` integrity torso tremor + crimson-magenta conduit/eye pulse).
- **Co-op Raid MVP & Top-3 Rewards:** Added [[RaidRewardService]] tracking live Titan damage (`RaidTopSummary`, `RaidTotalDamage`, `LastRaidMvpName`) and awarding Top-3 bonus cash (`+35%` / `+20%` / `+10%`), `#1` Free Crate-Spin, [[LootOrbBurst]], and server-wide [[RaidMvpBanner]].
- **6-Destination Zone Fast Travel & 122 Blender PBR Assets:** Added [[ZoneFastTravelService]] (`Workspace.ZoneFastTravelPads`, [[SecurityAudit]] rate-limiter, `CarryingCore` guard) + [[FastTravelModal]] ([[RequestFastTravel]] / [[FastTravelFx]]), `O59_SMOKE_PASS` (`24/24`) in [[AdminTestService]], and 3 new Blender PBR assets (`FastTravelTeleporterPad.fbx`, `PhaseTwoEnrageCore.fbx`, `RaidMvpTrophyHolo.fbx` — `122/122` synced to Open Cloud & hydrated).

## Overhaul 57 & 58 — Colossus Awakening, Exo-Suit Evolution, Hangar Showcase Hype, Modal Conversion Polish & 119 Blender PBR Assets
- **Colossus Awakening & 2.5x Counter Window:** Extended [[TitanBossAttackService]] with 3 telegraphed boss attacks (`MoltenSlagSlam`, `OrbitalArcBarrage`, `AbyssalCorePulse` via [[BossTelegraphFx]]) and `BossCounterWindowUntil` (`2.5x` Titan damage + `+6` bonus Magnet-Loot-Orbs in [[SalvageService]]), rendered by [[CombatVfxController]].
- **Exo-Suit Evolution & 3D Core Carry:** Added [[ExoVisualService]] (4-tier torso-welded Exo-Pack progression: `Rookie Scrap Pack` -> `Foundry Mk.II Rig` -> `Plasma Overclock Pack` -> `Apex Rebirth Overlord`), 3D `CarriedCoreVisual` (`CoreSphere` + dual `EnergyRing`s + `CoreGlow`) and [[CoreExtractionCelebration]] in [[CarryService]].
- **Hangar Showcase Hype, Modal Polish & Wave 3 Audio:** Added Hangar Showcase Terminal (`★ HYPE / SALUTE`, `HangarHypeCount`, [[HangarHypeFx]], [[SecurityAudit]] limiter) in [[DockVisualProgressionService]], `QAOpenModal` / `MainHud.openModalForTest` in [[MainHud]], Asphalt Wave 3 SFX (`BossTelegraph`, `OrbPickupChime`, `HangarTierUp` in [[AsphaltAudioAssets]] + `playHypeFanfare` in [[FeedbackController]]), and `O57_SMOKE_PASS` (`23/23`) in [[AdminTestService]].
- **119 Blender PBR Assets:** Exported `ApexExoPackUnit.fbx`, `ColossusBossWeakpointCore.fbx`, and `HangarShowcaseTerminal.fbx` via Blender 5.3 (`119` `.fbx` total, 119/119 parity in [[AssetRegistry]] & `docs/ASSET_IMPORT_MAP.md`).

## Overhaul 55 & 56 — Living World, Visible 4-Tier Hangar Rebuild, Magnet-Loot-Orbs, Zero-Clutter HUD & 116 Blender PBR Assets
- **Living 5-Zone World & Zone Gameplay:** Added [[ZoneGameplayService]] (`Workspace.ZoneWrecks` with 13 grounded multi-part wrecks across Zones 1–4, `LightInfluence = 0` HP bars, `18s` respawn & mutation rolls; 3 monumental `ZonePortal`s `ZoneGate_MoltenFoundry` `1.8x`, `ZoneGate_ReactorCore` `2.5x`, `ZoneGate_AbyssalGraveyard` `3.5x`; 10 grounded Express `JumpPad`s), upgraded Zone 3/4 materials, fill/rim lights & CollectionService tags in [[WorldZonesService]], integrated `ZoneWrecks` targeting in [[CutterController]] & [[SalvageService]], and added `O55_SMOKE_PASS` (`22/22`) in [[AdminTestService]].
- **Visible 4-Tier Hangar Rebuild:** Added [[DockVisualProgressionService]] (`Workspace.DockVisualProgression` 4-tier Titan-Rebuild & Hangar assemblies from T1 Rookie Scrap Bay to T4 Apex Overlord Hangar with `LightInfluence = 0` nameplate and [[HangarUpgradeFx]] remote) wired into [[DockService]].
- **World Animator, Magnet-Loot-Orbs & Lighting:** Added [[WorldAnimatorController]] (`CollectionService`-driven `AnimTurbineRing`, `AnimMagmaCascade`, `AnimAbyssalCrystal`, `AnimWarningBeacon`, `0 GetDescendants()` in `Heartbeat`, `LowVfxMode`-guarded), upgraded `ReactorCore` & `AbyssalGraveyard` atmosphere in [[LightingController]], and added Magnet-Loot-Orbs (`MAX_LOOT_ORBS = 20 <= 24`, quadratic Bezier arc via [[LootOrbBurst]]) + `playOrbPickupChime` in [[CombatVfxController]] & [[FeedbackController]].
- **Zero-Clutter HUD & 116 Blender PBR Assets:** Tightened Top-Center Bossbar stack (`90px <= 92px`), moved `FlashDealTickerPill` Top-Right, added `_initRareDropBanner` ([[RareDropBanner]]) in [[MainHud]], compacted `TutorialBanner` in [[TutorialController]], audited glyphs/`TextTruncate.AtEnd` across modals, and exported `TitanRebuildBayGantry.fbx`, `ReactorPlasmaTurbine.fbx`, and `ZonePortalArchway.fbx` via Blender 5.3 (`116` `.fbx` total, 116/116 parity in [[AssetRegistry]] & `docs/ASSET_IMPORT_MAP.md`).

## Overhaul 54 — Frontpage Design Bible, 5-Zone World & Hazard Perimeter, UI/Lighting/Combat Juice & 113 Blender PBR Assets
- **Frontpage Design Bible & 5-Zone World:** Created `docs/FRONTPAGE_DESIGN_BIBLE.md` (Top-10 Roblox 2026 Benchmark, Hook & USP, Core Loop, 5-Zone Map Blueprint). Added [[WorldZonesService]] (`SalvageCitadel`, `RustCanyon`, `MoltenFoundry`, `ReactorCore`, `AbyssalGraveyard` in `Workspace.ScrapTitanZones`), [[WorldHazardBoundaryService]] (`LethalLava`, `LethalVoltage`, void/OOB watchdog, `ScrapTitanBoundary`, `HazardDeathFx` remote in `Remotes`), expanded `HubFloor` piers in [[WorldBuilderService]], and added `O54_SMOKE_PASS` (`21/21`) in [[AdminTestService]].
- **UI, Lighting & Combat Juice:** Upgraded [[UiTheme]] (`stylePanel`, `addButtonJuice`, `createModalShell`, `animateCounter`), [[MainHud]] (`_initZoneBannerHud`, `_initHazardDeathOverlay`), [[MinimapHud]] (`WORLD_HALF_EXTENT = 260`, zone badges), [[TutorialController]] (instant 3D guide beam & distance marker), [[LightingController]] (5-zone dynamic atmosphere/color-grading), [[FeedbackController]] (`impactPunch`, `playComboHitSfx`, `triggerHazardDeathFeedback`), and [[CombatVfxController]] / [[CutterController]] (`MAX_HIT_SPARK_BURSTS = 16 <= 24`).
- **113 Blender PBR Assets:** Exported `RustCanyonMechHand.fbx`, `MoltenFoundryCrucible.fbx`, and `AbyssalTitanRibArch.fbx` via headless Blender 5.3 (`113` `.fbx` total, 113/113 parity in [[AssetRegistry]] & `docs/ASSET_IMPORT_MAP.md`).

## Overhaul 53 — Weekly Mutation Mastery Codex, 11-Check Lune Suite, Luau-LSP Sweep & 110 Blender PBR Assets
- **Weekly Mutation Mastery Codex:** Added [[MutationMasteryService]] (`Verrostet`, `Radioaktiv`, `Ueberladen`, `Abyssal`, `+5%..+20%` Mastery Bonus, `0` schema changes), diegetic `BazaarMutationCodexWall` (`MutationCodexGui` `LightInfluence = 0`, `MutationCodexPrompt` with `SecurityAudit` & `_mutationCodexLimiter`) + `SecurityAudit` hardening on 5 legacy prompts in [[WorldBuilderService]], live `MutationMasteryBar` in [[IndexModal]], and `O53_SMOKE_PASS` (`20/20`) in [[AdminTestService]].
- **11-Check Lune Suite & Luau-LSP Sweep:** Extended `tests/run_all.luau` to `11/11` checks (Asphalt `34/34` ID parity & `12/12` `ProximityPrompt` security audit), fixed all `luau-lsp` strict errors in [[GadgetConfig]], [[Monetization]], and [[RelicConfig]], and verified `stylua --check` + `rojo build`.
- **110 Blender PBR Assets:** Exported `BazaarMutationCodexWall.fbx`, `AbyssalMutationVat.fbx`, and `ScrapTitanOverlordBanner.fbx` (`110` `.fbx` total, 110/110 parity in [[AssetRegistry]]), and verified `BazaarMutationCodexWall.fbx` via live Blender 5.3.0 MCP.

## Overhaul 52 — Figma Education Sync, Asphalt PBR Wave 2 (6 Sets), Weather-Hazard Synergies & 107 Blender PBR Assets
- **Asphalt PBR Wave 2 & Weather Synergies:** Synthesized and uploaded `ScrapCarbonAlloy` & `ScrapMoltenSlag` (`6` PBR sets / `24` textures in [[AsphaltPbrAssets]]) + `IonThunder` & `AcidHiss` (`10` SFX in [[AsphaltAudioAssets]]), extended [[PbrMaterialService]] to 6 `MaterialVariant`s, mapped `WeatherSynergyMode` buffs (`IonStorm`, `AcidRain`, `SolarEclipse`) across [[WeatherService]] & [[SalvageService]], placed `PitWeatherSensorArray_1..2` (`WeatherSensorGui` `LightInfluence = 0`) in [[WorldBuilderService]], updated [[SettingsModal]] (`6 SETS`), added IIFE `WeatherSynergyRing` pool (`<= 8`) in [[CombatVfxController]], and added `O52_SMOKE_PASS` in [[AdminTestService]].
- **Figma Education & Blender 5.3 MCP:** Created Figma Design System (`HEEPobDMouKhQzOJZkfeWI`) + FigJam architecture (`JWXT6pKBJm2fcCA0KyuWJT`), exported `PitWeatherSensorArray.fbx`, `CarbonAlloyChassisRack.fbx`, and `SolarEclipseDish.fbx` (`107` `.fbx` total, 107/107 parity in [[AssetRegistry]]), and verified `PitWeatherSensorArray.fbx` via live Blender 5.3.0 MCP.

## Overhaul 51 — Bazaar Flash-Deal Live-Ops Kiosk, 9-Check Lune Suite & 104 Blender PBR Assets
- **Bazaar Flash-Deals Live-Ops System:** Added [[FlashDealService]] (`900s` rotation, `OVERCLOCKED CUTTER SURGE` / `MAGNETIC SALVAGE RUSH` / `CRATE BONUS DROP`, single-claim per rotation via [[PlayerDataService]]), diegetic `BazaarFlashDealKiosk` (`FlashDealGui` `LightInfluence = 0`, `FlashDealPrompt` with `SecurityAudit` & `_flashDealLimiter`) in [[WorldBuilderService]], `_initFlashDealTicker` in [[MainHud]], and `O51_SMOKE_PASS` in [[AdminTestService]].
- **9-Check Lune Suite & Build Verification:** Extended `tests/run_all.luau` to `9/9` checks (added `0 GetDescendants()` in frame loops, `MAX_* <= 24`, and `SurfaceGui.LightInfluence = 0`) and verified `rojo build` (`0` errors).
- **104 Blender PBR Assets:** Exported `BazaarFlashDealKiosk.fbx` and `DockPrestigeTrophyPedestal.fbx` via headless Blender 5.3 (`104` `.fbx` total, 104/104 parity in [[AssetRegistry]]).

## Overhaul 50 — MILESTONE 50: Weakpoint Finisher-Chain, Asphalt SFX Wave 2, Luau-LSP Config Hardening & 102 Blender PBR Assets
- **Weakpoint Finisher-Chain System:** Added [[FinisherChainService]] (`10.0s` window, `0..5` stacks, `+8%` crit / `+6%` cash per stack, `⚡ APEX FINISHER CHAIN ×5! +40% CRIT` at max), wired into [[SalvageService]], diegetic `PitChainResonancePylon_1..2` (`ChainPylonGui` `LightInfluence = 0`) in [[WorldBuilderService]], `_initFinisherChainBadge` in [[MainHud]], IIFE-encapsulated `FinisherChainRing` pool (`MAX_FINISHER_CHAIN_RINGS = 8 <= 24`) in [[CombatVfxController]], and `O50_SMOKE_PASS` in [[AdminTestService]].
- **Asphalt SFX Wave 2 & Luau-LSP Config Strictness:** Synthesized and uploaded 4 additional Ogg Vorbis SFX (`sfx_chain_hit.ogg`, `sfx_chain_apex.ogg`, `sfx_railgun_blast.ogg`, `sfx_shield_shatter.ogg`) to [[AsphaltAudioAssets]] + [[AudioEngineController]], and resolved all `luau-lsp` strict type errors in `AsphaltAudioAssets`, [[MutationConfig]], [[TitanConfig]], [[Upgrades]], and [[WorldEventConfig]].
- **102 Blender PBR Assets:** Exported `PitChainResonancePylon.fbx` and `MilestoneFiftyArch.fbx` via headless Blender 5.3 (`102` `.fbx` total, 102/102 parity in [[AssetRegistry]]).

## Overhaul 49 — Milestone 100 Blender PBR Assets, Custom Asphalt Industrial SFX & Lune Unit-Test Suite
- **Milestone 100 Blender PBR Asset & Landmark:** Modeled and exported `ScrapTitanCenturyCore.fbx` (`100` `.fbx` total, 100/100 parity in [[AssetRegistry]]), placed `ScrapTitanCenturyCore` in [[WorldBuilderService]] (Gold-Cyan `PointLight`s, `CenturyCoreGui` `LightInfluence = 0` outside `_hideModelParts`), and added Step `0n` (`O49_SMOKE_PASS`) in [[AdminTestService]].
- **Custom Asphalt Industrial SFX:** Synthesized 4 Ogg Vorbis SFX (`sfx_void_pull.ogg`, `sfx_solar_flare.ogg`, `sfx_counter_strike.ogg`, `sfx_boss_rush_horn.ogg`), uploaded 4/4 via `asphalt sync cloud`, created [[AsphaltAudioAssets]] (`resolveSoundId` fallback), and wired into [[AudioEngineController]].
- **Lune Sub-Second Unit-Test Suite:** Added `tests/run_all.luau` (`lune run tests/run_all.luau`, 6/6 invariant checks) and integrated into `tools/release_gate.ps1` & `.github/workflows/ci.yml`.

## Overhaul 48 — AAA PBR MaterialService, Asphalt Pipeline, Release Gate CI & 99 Blender PBR Assets
- **AAA PBR MaterialService & Asphalt Open Cloud:** Added [[AsphaltPbrAssets]] (`16` verified 1024x1024 PBR texture IDs) and [[PbrMaterialService]] creating 4 `MaterialVariant`s (`ScrapGunmetal`, `ScrapRustedPlate`, `ScrapHazardStripes`, `ScrapIndustrialGrate`) + global `SetBaseMaterialOverride`s before [[WorldBuilderService]] init, plus `ScrapIndustrialGrate` on `DockBridgeSpan_*` and Pit-Catwalk decks and `O48_SMOKE_PASS` in [[AdminTestService]].
- **Release Gate CI, Workspace Laws & SettingsModal:** Added `.agents/rules/scraptitan-laws.md`, `tools/release_gate.ps1` (1-command gate with Asphalt whitelist & `selene`/`luau-lsp`), `.github/workflows/ci.yml`, and `PbrMaterialsStatusCard` in [[SettingsModal]].
- **99 Blender PBR Assets:** Modeled and exported `PbrMaterialFoundry.fbx`, `ArenaFloodlightGantry.fbx`, and `TitanSalvageCraneHook.fbx` via headless Blender 5.3 (`99` `.fbx` total, 99/99 parity in [[AssetRegistry]]).

## Overhaul 47 — 96/96 AssetRegistry Parity, World Clone Hardening & Multi-Banner HUD Audit
- **96/96 AssetRegistry Parity & Studio Import Checklist:** Verified 1:1 parity across all `96` `.fbx` exports and [[AssetRegistry]] (`0` missing, `0` orphans), audited live `ReplicatedStorage/Assets` (`25/96` imported), and added a 71-item prioritized Studio Bulk-Import Checklist in `docs/ASSET_IMPORT_MAP.md`.
- **World Clone Hardening & Smoke Test:** Added `_tryCloneAsset` / `_hideModelParts` hooks for `PitEndgameCounterNode_1..4`, `BazaarPrestigeSeasonTerminal`, `PitBossRushBeacon_1..2`, and `ApexBossRushGate` in [[WorldBuilderService]] preserving root `Screen` + `SurfaceGui` (`LightInfluence = 0`), plus Step `0l` (`O47_SMOKE_PASS`) in [[AdminTestService]].
- **Multi-Banner HUD & 17-Pool VFX Audit:** Hardened simultaneous 3-banner layout on `1920x477` ultrawide in [[MainHud]] and verified all 17 VFX pools `<= 24` with `0 GetDescendants()` in frame loops in [[CombatVfxController]] and [[AudioEngineController]].

## Overhaul 46 — Replayable Boss-Rush Event, Prestige Season Terminal & 96 Blender PBR Assets
- **Hourly 3-Stage Boss-Rush & Prestige Terminal:** Added [[BossRushService]] (`3600s` cycle, Tier 3 -> Tier 4 -> Tier 5 back-to-back waves, `300s` timer, `+35%` Cash / `+25%` Salvage-Speed bonus) wired into [[SalvageService]] and [[LeaderboardService]] (`getPrestigeSeasonSnapshot`), plus diegetic `BazaarPrestigeSeasonTerminal` (`PrestigeSeasonGui` `LightInfluence = 0`, `PrestigeSeasonPrompt` with `SecurityAudit` & rate-limiter), `PitBossRushBeacon_1..2`, and `ApexBossRushGate` in [[WorldBuilderService]] and `O46_SMOKE_PASS` in [[AdminTestService]].
- **Boss-Rush HUD, VFX & Audio:** Added `_initBossRushBanner` in [[MainHud]], bounded `BossRushPulse` pool (`MAX_BOSS_RUSH_RINGS = 8 <= 24`) in [[CombatVfxController]], and `playBossRushStart` / `playBossRushStageEscalation` / `playBossRushVictory` (`rbxasset://sounds/` only) in [[AudioEngineController]].
- **96 Blender PBR Assets:** Modeled and exported `BossRushBeacon.fbx`, `PrestigeSeasonObelisk.fbx`, and `ApexBossRushGate.fbx` via Blender 5.3 and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`96` `.fbx` total).

## Overhaul 45 — Tier 4–5 Endgame Special Attacks, Counter-Nodes & 93 Blender PBR Assets
- **Tier 4–5 Special Attacks & Counter-Nodes:** Added `VoidPull` (Tier 4) and `SolarFlareSweep` (Tier 5) in [[TitanBossAttackService]] with diegetic `PitEndgameCounterNode_1..4` (`CounterNodeGui` `LightInfluence = 0`, `EndgameCounterPrompt` with `SecurityAudit` & rate-limiter) in [[WorldBuilderService]], `+25%` Counter-Strike damage bonus (`8s`) in [[SalvageService]], and `O45_SMOKE_PASS` in [[AdminTestService]].
- **Endgame Attack HUD, VFX & Audio:** Added `_initEndgameAttackBanner` in [[MainHud]], bounded `EndgameAttackRing` pool (`MAX_ENDGAME_ATTACK_RINGS = 12 <= 24`) in [[CombatVfxController]], and `playVoidPullTelegraph` / `playSolarFlareSweepTelegraph` / `playEndgameCounterDisrupt` (`rbxasset://sounds/` only) in [[AudioEngineController]]; cleared pre-existing `selene` warnings in [[SprintController]] and [[WorldEventService]].
- **93 Blender PBR Assets:** Modeled and exported `PitEndgameCounterNode.fbx`, `AbyssalVoidEmitter.fbx`, and `SolarFlarePylon.fbx` via Blender 5.3 and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`93` `.fbx` total).

## Overhaul 44 — Sky Crane Landmarks, 15-Pool Hardening & 90 Blender PBR Assets
- **Sky Crane Landmarks & 90-Asset Apex Core:** Placed `ArenaSkyCraneBoom_1..2`, `PitEmergencyJumpPad_1..4`, `HubMasterControlArch`, and `ScrapTitanApexTrophyCore` (with gold-cyan `PointLight`s) in [[WorldBuilderService]], plus full 11-stage `O32..O44_SMOKE_PASS` verification in [[AdminTestService]].
- **Milestone UI & 15-Pool Hardening:** Audited simultaneous 4-pill `CombatStatusPillTray` + `1920x477` Ultrawide layout + `TextTruncate.AtEnd` in [[MainHud]] and [[UiTheme]]; verified all 15 VFX pools `<= 24`, `0 GetDescendants()` in frame loops, and full `PlayerRemoving`/`TitanStateSync` cleanup in [[CombatVfxController]] and [[AudioEngineController]].
- **90 Blender PBR Assets Milestone:** Modeled and exported `ScrapTitanApexTrophyCore.fbx` via Blender 5.3 MCP and registered it in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`90` `.fbx` total).

## Overhaul 43 — Magnetic Surge Aerial Hazard, Conveyor Chutes & 89 Blender PBR Assets
- **Magnetic Surge Hazard & World Hooks:** Placed `PitMagneticArcCoil_1..4` (`setMagneticArcCoilsState`), `DockScrapConveyorChute_1..12`, and `BazaarNeonSignBanner_1..2` in [[WorldBuilderService]]; added periodic `Charging`/`Surge` overload cycle (`+20%` aerial/catwalk damage, fair ground impulse) across [[OverloadPhaseService]] and [[SalvageService]], plus `O43_SMOKE_PASS` in [[AdminTestService]].
- **Magnetic Surge HUD & VFX/Audio:** Added `_initMagneticSurgeBanner` in [[MainHud]] and pooled Cyan-Violet `MagneticArc`s (`MAX_MAGNETIC_ARCS = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playMagneticSurge()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].
- **89 Blender PBR Assets:** Modeled and exported `ArenaSkyCraneBoom.fbx`, `PitEmergencyJumpPad.fbx`, and `HubMasterControlArch.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 42 — Monument Prestige Pedestal, Server Milestone Buff & 86 Blender PBR Assets
- **Monument Prestige Pedestal & Server Buff:** Placed `BazaarPrestigePedestal_1..2` (`MonumentPrestigeGui` `LightInfluence = 0`, `MonumentPrestigePrompt` with `setMonumentPrestigeHandler` & `updateMonumentPrestigeDisplay`) in [[WorldBuilderService]]; every 3rd Titan kill or milestone monument interaction triggers a server-wide `45.0s` `+15%` Cash / `+10%` Salvage-Speed buff across [[SalvageService]] and [[DockTrophyService]], plus `O42_SMOKE_PASS` in [[AdminTestService]].
- **Prestige HUD & VFX/Audio:** Added `MonumentPrestigePill` (`★ PRESTIGE +15%`) in [[MainHud]] and pooled golden `PrestigePulse` (`MAX_PRESTIGE_PULSES = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playPrestigeChime()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].
- **86 Blender PBR Assets:** Modeled and exported `PitMagneticArcCoil.fbx`, `DockScrapConveyorChute.fbx`, and `BazaarNeonSignBanner.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 41 — Tier 4–5 Endgame Titan Archetypes („ABYSSAL JUGGERNAUT“ & „SOLAR BEHEMOTH“), Core Expose Bonus & 83 Blender PBR Assets
- **Endgame Boss Tiers & Core Expose Bonus:** Added `MK4_AbyssalJuggernaut` (Tier 4) and `MK5_SolarBehemoth` (Tier 5) in [[TitanConfig]], weighted spawn + `TitanEndgameTier` attribute in [[TitanSpawnerService]], `+15%` per broken weakpoint (capped at `+45%`) Core Expose Bonus in [[SalvageService]], and `O41_SMOKE_PASS` in [[AdminTestService]].
- **Endgame HUD, Index & Spawn VFX/Audio:** Added `EndgameTierBadge` (`◆ TIER IV` / `★ TIER V`) in [[MainHud]], Tier 4–5 cards in [[IndexModal]], and pooled `EndgameAuraRing` (`MAX_ENDGAME_AURA_RINGS = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playEndgameBossSpawn()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].
- **83 Blender PBR Assets:** Modeled and exported `TitanSolarCoreReactor.fbx`, `TitanAbyssalPauldron.fbx`, and `BazaarPrestigePedestal.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 40 — Arena Silhouette Landmarks, Milestone HUD/Pool Audit & 80 Blender PBR Assets
- **Arena Silhouette Landmarks & Drone Pad Link:** Placed `TitanCoolingTower_1..2`, `DockDroneLandingPad_1..12` (linked unidirectionally to [[CompanionDroneService]] via `getDroneLandingPadPositions`), `PitEmergencyCatwalkGate_1..4`, and `ScrapTitanMonumentStatue` (with gold accent `PointLight`) in [[WorldBuilderService]], plus full `O32..O40_SMOKE_PASS` verification in [[AdminTestService]].
- **Milestone UI & VFX Pool Audit:** Completed `1920x477` Ultrawide/Mobile Zero-Overlap & Gotham-safe glyph audit in [[MainHud]] and [[UiTheme]]; verified all 12 VFX pools `<= 24`, `0 GetDescendants()` in `RenderStepped`/`Heartbeat`, and full `PlayerRemoving`/`TitanStateSync` cleanup in [[CombatVfxController]] and [[AudioEngineController]].
- **80 Blender PBR Assets Milestone:** Modeled and exported `ScrapTitanMonumentStatue.fbx` via Blender 5.3 MCP and registered it in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`80` `.fbx` total).

## Overhaul 39 — Co-op Synergy Overdrive („SALVAGE LINK 2.0“), Steam Manifold Sync & 79 Blender PBR Assets
- **Co-op Synergy Overdrive & Steam Manifolds:** Placed `PitSteamPipeManifold_1..4` (`setSteamManifoldState`), `BazaarHoloLeaderboard`, and `TitanDebrisCrusher` in [[WorldBuilderService]]; added server-authoritative `SYNERGY OVERDRIVE` (`12.0s` `+25%` damage/salvage speed, `+15%` cash, `20.0s` cooldown, Co-op/Extraction/Solo-Aerial triggers) across [[SalvageService]] and [[CoopExtractionService]], plus `O39_SMOKE_PASS` in [[AdminTestService]].
- **Synergy HUD & VFX/Audio:** Added `SynergyOverdrivePill` (`⚡ SYNERGY OVERDRIVE +25%`) + `combatTrayScale` in [[MainHud]] and pooled Gold-Cyan `SynergyRing` (`MAX_SYNERGY_RINGS = 12 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playSynergyOverdrive()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].
- **79 Blender PBR Assets:** Modeled and exported `TitanCoolingTower.fbx`, `DockDroneLandingPad.fbx`, and `PitEmergencyCatwalkGate.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 38 — Shield Generator Break +20%, Hazard Siren Beacons & 76 Blender PBR Assets
- **Shield Generator Break & Hazard Sirens:** Placed `TitanOverloadShieldGen_1..3` (`setShieldGeneratorState`), `PitHazardSirenBeacon_1..4` (`setHazardSirensActive` for `Idle`/`Overload`/`Critical`), and `DockUpgradeWorkbench` in [[WorldBuilderService]], synced unidirectionally from [[TitanShieldService]] (`6.0s` `+20%` stackable Shield Break window), [[SalvageService]], and [[OverloadPhaseService]], plus `O38_SMOKE_PASS` in [[AdminTestService]].
- **Shield Break HUD & VFX/Audio:** Added `ShieldBreakPill` (`⚡ SHIELD BREAK +20%`) in [[MainHud]] `CombatStatusPillTray` plus pooled `ShieldBreakShockwaveRing` (`MAX_SHIELD_BREAK_RINGS = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) and `playShieldBreak()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].
- **76 Blender PBR Assets:** Modeled and exported `BazaarHoloLeaderboard.fbx`, `PitSteamPipeManifold.fbx`, and `TitanDebrisCrusher.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 37 — Core Extraction Pods, Live Contract Terminal, Status Pill Tray & 73 Blender PBR Assets
- **World Hero Hooks & Live Contract Terminal:** Placed `TitanCoreExtractionPod_1..N` (`triggerCoreExtractionPodPulse` from [[DockService]]), `PitAerialRingPylon_1..4`, and `BazaarContractTerminal` (`ContractTerminalGui` `LightInfluence = 0`, `ContractTerminalPrompt` with `setContractTerminalHandler` + `updateContractTerminalDisplay` from [[ContractService]]) in [[WorldBuilderService]], plus `O37_SMOKE_PASS` in [[AdminTestService]].
- **Status Pill Tray & Contracts UI:** Added horizontal `CombatStatusPillTray` above `GadgetHotbar` in [[MainHud]] and upgraded the Contracts header in [[QuestAndCodesModal]] (`BG_GLASS`, `ACCENT_GOLD`, Windows-safe glyphs).
- **Core Extraction VFX & Terminal Audio:** Added pooled `CoreExtractionBeam` (`MAX_EXTRACTION_BEAMS = 8 <= 24`, `LowVfxMode`-guarded) + `playCoreExtractionConfirm()` (`rbxasset://sounds/`, `MuteAudio`-guarded) and `ContractTerminalPrompt` -> `playTelemetryPing()` in [[CombatVfxController]] and [[AudioEngineController]].
- **73 Blender PBR Assets:** Modeled and exported `TitanOverloadShieldGen.fbx`, `DockUpgradeWorkbench.fbx`, and `PitHazardSirenBeacon.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 36 — Railgun Capacitor Charge Sync, 100% Industrial UI Suite, Overcharge Telegraph VFX & 70 Blender PBR Assets
- **World Hero Hooks & Railgun Capacitor Sync:** Integrated `PitRailgunCapacitorBank_West`/`East` (`setRailgunCapacitorState` for `Idle`/`Charging`/`Ready`/`Overcharged`), `TelemetryHoloProjector` above `ArenaTelemetryConsole`, and `DockRepairGantry` in [[WorldBuilderService]], synced unidirectionally from [[PitRailgunService]] and [[SalvageService]], plus `O36_SMOKE_PASS` in [[AdminTestService]].
- **100% Industrial Cyber-Salvage UI Suite (15/15):** Migrated [[ActionFeedHud]] and [[ComboBannerHud]] to `BG_GLASS` / `STROKES` / `RADII`, fixed `RarityStrip` text padding in [[SettingsModal]], and added `RailgunOverchargePill` in [[MainHud]].
- **Railgun Overcharge Telegraph VFX & Audio:** Added pooled Gold-Cyan targeting beams (`MAX_RAILGUN_CHARGE_BEAMS = 4 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded, `0 GetDescendants()` in `Heartbeat`) + `playRailgunCharge()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].
- **70 Blender PBR Assets:** Modeled and exported `TitanCoreExtractionPod.fbx`, `PitAerialRingPylon.fbx`, and `BazaarContractTerminal.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 35 — 3D Diegetic Telemetry Dashboard, Full Modal Suite Polish, Core Lock-On Telegraphing & 67 Blender PBR Assets
- **3D Diegetic Telemetry Dashboard (`ArenaTelemetryConsole`):** Upgraded `TelemetryConsoleGui` (`LightInfluence = 0`, `PixelsPerStud = 64`) in [[WorldBuilderService]] into a 3-zone live dashboard (Titan HP bar + parts/core status, Phase/Resonance/Mutator badge, and Geysir/Railgun/Co-op readiness strip) driven unidirectionally by [[TitanSpawnerService]], [[OverloadPhaseService]], and [[SalvageService]].
- **Full Modal Suite & HUD Micro-Polish:** Migrated [[CustomizationModal]] and [[SettingsModal]] to 100% O34/O35 Industrial Cyber-Salvage (`BG_GLASS`, `BG_ELEVATED`, `createRarityCard`, `createTacticalButton`, Windows-safe glyphs) and unified Top-Right `STYLE`/`Settings` + [[MinimapHud]] radar framing in [[MainHud]].
- **Core Lock-On Telegraphing & Terminal Audio:** Added pooled Cyan-Gold lock-on rings (`MAX_LOCKON_RINGS = 24`, `LowVfxMode`/`DisableCameraShake`-guarded, `0 GetDescendants()` in frame loops) + `playCoreLockOn()` / `playTelemetryPing()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].
- **67 Blender PBR Assets:** Modeled and exported `TelemetryHoloProjector.fbx`, `PitRailgunCapacitorBank.fbx`, and `DockRepairGantry.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 34 — Industrial Cyber-Salvage UI Redesign, 2x4 Nav Grid, Unified Modals, Zero-Overlap Intro & Live Telemetry
- **Industrial Cyber-Salvage Design System (`UiTheme`):** Expanded [[UiTheme]] with `BG_VOID`, `BG_ELEVATED`, `BG_GLASS`, semantic accents (`ACCENT_CYAN`, `ACCENT_AMBER`, `ACCENT_GOLD`, `ACCENT_DANGER`, `ACCENT_SUCCESS`, `ACCENT_MAGENTA`), `RADII`, `STROKES`, `createNavTile`, `createTacticalButton`, `createRarityCard`, and upgraded `createModalShell` (documented in [[Figma_Design_System]]).
- **HUD Overhaul & Zero-Overlap Fix (`MainHud`):** Replaced the 8 stacked left-rail bars in [[MainHud]] with a `2x4` `NavTileGrid` (`88x42`), upgraded `StatsCard`, `GadgetHotbar`, and right-hand Action Cluster (`CUT [E]`, `MAGNET [F]`, `BOOST [SHIFT]`), and eliminated `BossIntroBanner` vs `SCHRITT 1/3` overlap via dynamic `safeY` + temporary `TutorialBanner` suppression.
- **Unified 8-Modal Suite:** Migrated [[ShopModal]], [[CrateRouletteModal]], [[IndexModal]], [[QuestAndCodesModal]], [[TradeModal]], [[SkillTreeModal]], [[DailyRewardModal]], and [[SeasonPassModal]] to unified `BG_GLASS`/`BG_ELEVATED` surfaces, `createRarityCard` rows, and `createTacticalButton` CTAs.
- **Live Arena Telemetry & Console Interaction:** Added HP-threshold updates (`100%`, `<=75%`, `<=50%`, `<40%` Overload, `<=15%` Kritisch) on `ArenaStatusPylon_1..2` with Stagger/Execution priority locks and an interactive `TelemetryConsolePrompt` on `ArenaTelemetryConsole` (`setTelemetryConsoleHandler` callback, `1.5s` rate limit, `<=16` studs check) across [[WorldBuilderService]], [[TitanSpawnerService]], and [[SalvageService]].

## Overhaul 33 — Diegetic Arena Telemetry, Smooth Spotlight Sweeps, Dock Bridges & 64 Blender Assets
- **Diegetic Arena Telemetry (`ArenaStatusPylon_1..2`):** Cached `_arenaStatusPylons` and exported `updateArenaStatusPylons(title, detail, accentColor)` in [[WorldBuilderService]], driven unidirectionally by [[TitanSpawnerService]], [[OverloadPhaseService]], and [[SalvageService]].
- **Smooth Spotlight Sweeps & Audio Stinger:** Replaced hard spotlight snaps in [[WorldBuilderService]] with token-guarded `TweenService` sweeps (`0.45s` `Cubic` CFrame, `0.35s` `Quad` light/lens), paired with `playSpotlightSweep(mode)` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[AudioEngineController]] and [[CombatVfxController]].
- **Dock Bridges, Cable Gantries, Console & Smoke Test:** Added `DockBridgeSpan_1..4`, `OverheadCableGantry_1..4`, and `ArenaTelemetryConsole` (`LightInfluence = 0`) in [[WorldBuilderService]], plus `O33_SMOKE_PASS` verification in [[AdminTestService]].
- **64 Blender PBR Assets:** Added `DockBridgeSpan`, `OverheadCableGantry`, and `ArenaTelemetryConsole` in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 32 — Arena Spotlight Sync, Bazaar Gate Arch, Pit Entry Ramps & Combat Smoke Test
- **ARENA SPOTLIGHT SYNC:** Cached `_arenaFloodlights` (`Idle`, `Overload` pulse, `Stagger` cyan-gold `lookAt` titan focus, `Execution` 2.2s victory flash) in [[WorldBuilderService]], driven unidirectionally by [[OverloadPhaseService]] & [[SalvageService]].
- **Landmark Architecture & Sightlines:** Added `BazaarGateArch` (`INDUSTRIAL BAZAAR` `SurfaceGui` `LightInfluence = 0`), upgraded `PitEntryRamp_1..4` (safety guardrails + cyan sightline strips), and `ArenaStatusPylon_1..2` (`ARENA STATUS: ONLINE`) in [[WorldBuilderService]].
- **Combat Smoke Test & Hardening:** Added Studio-only `runCombatLoopSmokeTest` (`/smoketest`, 0 DataStore writes) in [[AdminTestService]], hardened `_handleOverloadPhaseState` (`geyserIndices` type guard) in [[CombatVfxController]], and verified zero-overlap HUD safe-areas in [[MainHud]].
- **61 Blender PBR Assets:** Added `BazaarGateArch`, `PitEntryRamp`, and `ArenaStatusPylon` in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 31 — Reactor Overheat Zone (+25%), Pit Power Conduits & Arena Floodlight Towers
- **Reactor Overheat Zone (+25%):** Active `OverloadPhase` in [[OverloadPhaseService]] triggers `WorldBuilderService.setPitGratesOverheated(true)` and grants `1.25x` melee damage inside `<= 22` studs of `TitanPitPedestal` in [[SalvageService]] (`isOverheatZone` on [[DamageNumber]], fiery `OVERHEAT +25%` badge in [[CombatVfxController]], `playOverheatCut` in [[AudioEngineController]], and zero-overlap `OverheatZonePill` in [[MainHud]]).
- **Pit Power Conduits & Floodlight Towers:** Added `PitPowerConduit_1..8`, `ArenaFloodlightTower_1..4` (`SpotLight`), and `ReactorOverheatCore` hook in [[WorldBuilderService]] with cached Idle-Cyan -> Overheat Plasma-Orange transitions.
- **58 Blender PBR Assets:** Added `PitPowerConduit`, `ArenaFloodlightTower`, and `ReactorOverheatCore` in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 30 — Stagger Execution (+35%), Overcharged Railgun Sync & Titan Reactor Pit Base
- **OVERCHARGED RAILGUN & STAGGER EXECUTION:** Firing `PitRailgun_West`/`East` during active `RESONANCE STAGGER` in [[PitRailgunService]] & [[SalvageService]] triggers `1.75x` railgun damage, `+1.5s` stagger extension (once per window), breach chain-sparks, and `isOvercharged` on [[RailgunFireVfx]]. Core detachment during stagger triggers `STAGGER EXECUTION` (`+35%` bonus loot/cash, `isStaggerExecution` on [[TitanCollapseFinisher]], `0.07s` hitstop, `ExecutionShockwaveRing` & `playStaggerExecution` in [[CombatVfxController]] & [[AudioEngineController]], Gold-Cyan `FinisherBanner` in [[MainHud]]).
- **Titan Reactor Pit Base & Reactive Resonance Nodes:** Replaced central pit floor in [[WorldBuilderService]] with `TitanPitPedestal`, `PitCoolingGrate_1..4`, `TitanAnchorClamp_1..4`, and reactive `StaggerResonanceNode_1..4` beams (`setResonanceNodesActive`) + `RailgunOverchargeCoil` turret hooks.
- **55 Blender PBR Assets:** Added `TitanPitPedestal`, `PitCoolingGrate`, and `RailgunOverchargeCoil` in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 29 — Co-op Resonance Stagger (1.5x), Heavy Railgun Turrets & Smelter Payout VFX
- **RESONANCE STAGGER (1.5x):** Dual `OVERCHARGE BREACH` hits (`3.5s` Co-op / `8.0s` Solo fallback, `14.0s` cooldown) in [[SalvageService]] & [[TitanSpawnerService]] trigger a `3.0s` `1.5x` stagger window synced via [[TitanStaggerState]], driving knee-buckle recoil in [[TitanRigAnimator]], `StaggerShockwaveRing` + `0.06s` hitstop + FOV sweep in [[CombatVfxController]], sub-bass drop + `0.95` haptics in [[AudioEngineController]], and `TitanStaggerBar` + `BreachLinkPill` in [[MainHud]].
- **Industrial Hazard Barriers, Heavy Railguns & Smelter Payout:** Replaced pit railings & railgun pedestals in [[WorldBuilderService]] & [[PitRailgunService]] (`PitHazardBarrier`, `PitRailgunTurret`, `StaggerResonanceNode`) and added `SmelterPayout` molten sparks + `PointLight` flare + metallic sizzle in [[DockService]].
- **52 Blender PBR Assets:** Added `PitRailgunTurret`, `PitHazardBarrier`, and `StaggerResonanceNode` in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 28 — Overcharge Breach Weakpoint Finisher, BoosterRing Aerial Extension & Dock Smelter
- **Aerial-Ring Extension & OVERCHARGE BREACH:** `AerialBoosterRing_1..4` triggers in [[WorldBuilderService]] extend active aerial windows (`+2.2s`, `6.0s` cap) via `SalvageService.extendAerialWindow` callback, while `MAX AERIAL x3` weakpoint/`OverloadHeatVent` hits in [[SalvageService]] trigger `OVERCHARGE BREACH` (`4.0s` cooldown, `+25%` damage/scrap, `isBreach` on [[DamageNumber]] & [[CutVfx]], triple `OverchargeBreachRing` + `0.045s` hitstop + `78.5` FOV in [[CombatVfxController]], spatial breach audio + `0.9` haptics in [[AudioEngineController]]).
- **Dock Smelter Hopper, Gantry Crane & Adaptive HUD:** Replaced flat dock sell pads & simple cranes in [[DockService]] with `ScrapSmelterHopper` (`SurfaceGui` payout flash + spark burst) and `DockCraneGantry`, plus viewport-safe `AerialReadyPill` & `BREACH READY` pulse in [[MainHud]].
- **49 Blender PBR Assets:** Added `DockCraneGantry`, `ScrapSmelterHopper`, and `OverchargeBreachCore` in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 27 — Aerial-Chain-Combo (1.6x -> 1.9x -> 2.2x), Industrial Catwalk Towers & Zipline Aerial Boost
- **Aerial-Chain-Combo System:** Escalating 5.5s airborne combo chain (`1.6x -> 1.9x -> 2.2x` damage, `15% -> 20% -> 30%` detach bonus) in [[SalvageService]], [[CombatVfxController]], [[AudioEngineController]], and [[MainHud]] via [[AerialBoostState]], [[DamageNumber]], and [[CutVfx]] (`MAX AERIAL x3` PitHologram flash).
- **Industrial Catwalk Towers & Zipline Anchor Rigs:** Replaced `Scaffold_1..4` with cross-braced guardrailed catwalk towers + amber worklights and upgraded Zipline anchors in [[WorldBuilderService]] (`AirborneBoostUntil` + [[AerialBoostState]] on Zipline ride/dismount).
- **46 Blender PBR Assets:** Added `ScaffoldCatwalkTower`, `ZiplineAnchorRig`, and `AerialComboBeacon` in [[AssetRegistry]] and [[Blender_Assets_Overview]].

## Overhaul 26 — Airborne High-Ground Cut 1.6x, Animated 4-Slot Dock Trophies & Visitor Inspect
- **Aerial Cut 1.6x Skill Loop:** Server-authoritative airborne detection in [[SalvageService]], [[OverloadPhaseService]], and [[WorldBuilderService]] (`JumpPad` / `SteamGeyser`) synced via [[AerialBoostState]], with `1.6x` damage, `+15%` detach bonus, `AERIAL 1.6x` VFX/Audio in [[CombatVfxController]] & [[AudioEngineController]], HUD countdown pill in [[MainHud]], and 4th weekly contract `aerial_ace` in [[ContractService]].
- **Animated 4-Slot Dock Trophies & Visitor Inspect:** 60-FPS trophy float/rotation in [[BazaarHubAnimator]] and rate-limited `ProximityPrompt` visitor inspection modal via [[InspectDockShowcase]] between [[DockTrophyService]] and [[MainHud]].
- **Arena Polish & 43 Blender Assets:** `IndustrialJumpPad`, `AerialBoosterRing`, and `TrophyAerialAce` registered in [[AssetRegistry]] and documented in [[Blender_Assets_Overview]].

## Overhaul 25 — Titan Collapse Finisher, Dock Trophy Showcase & Automated Obsidian Vault
- **Collapse Finisher Sequence:** Dramatic Titan collapse finale synced via [[TitanCollapseFinisher]] between [[TitanSpawnerService]], [[BossCinematicController]], and [[AudioEngineController]].
- **Dock Trophy Showcase:** Persistent trophy display on player docks managed by [[DockTrophyService]] and [[TrophyShowcaseSync]].
- **Architecture Knowledge Graph:** Automated zero-dependency PowerShell vault generator producing this color-coded Obsidian Graph ([[00_Dashboard]], [[Blender_Assets_Overview]], [[Figma_Design_System]]).

## Overhaul 24 — 3-Stem Adaptive 3D Audio, Weekly Contracts & Endgame Titan Mutators
- **Adaptive 3D Audio:** Dynamic combat/alarm/ambient layering in [[AudioEngineController]] and [[Sounds]].
- **Weekly Contract Terminal:** Interactive hub terminal via [[ContractService]], [[ContractSync]], [[ClaimContract]], [[OpenContractBoard]], and [[QuestAndCodesModal]].
- **Endgame Titan Mutators:** High-stakes boss modifiers synced via [[TitanMutatorSync]] and [[MutationConfig]].
- **3D & UI Sync:** Expanded to 37 Blender PBR assets ([[Blender_Assets_Overview]]) and synced Figma frames ([[Figma_Design_System]]).

## Overhaul 23 — Overload Phase (<40% HP), Steam Geysers & Living Bazaar Hub
- **Overload Phase:** Sub-40% HP mechanic with 3x Heat Vent and Steam Geyser hazards driven by [[OverloadPhaseService]] and [[OverloadPhaseState]].
- **Living Bazaar Hub:** Articulated NPC stations and 3D Hologram emitters orchestrated by [[NpcHubService]], [[WorldBuilderService]], [[BazaarHubAnimator]], and [[OpenHubStation]].

## Overhaul 22 — Destructible Shoulder Cannons, Titan Rig Animator & Industrial Bazaar
- **Mortar Counterplay:** Destructible left/right shoulder cannons tracked by [[TitanBossAttackService]] and [[CannonStateSync]].
- **Titan Rig Animation:** Procedural boss animations driven by [[TitanRigAnimator]] and [[TitanAnimEvent]].
- **Clean Docks & Bazaar:** Upgraded player docks in [[DockService]] and expanded Blender asset set.

## Overhaul 21 — Vivid Lighting, Co-op Synergy & Boss Intro Cinematics
- **Co-op Extraction Synergy:** Multi-player cutting bonus managed by [[CoopExtractionService]] and [[CoopSynergyState]].
- **Boss Intro Cinematics:** Camera fly-in and title card via [[BossCinematicController]] and [[BossIntroEvent]].
- **Visual Polish:** Floodlights and vivid atmosphere in [[LightingController]] plus Titan armor meshes.

## Overhaul 20 — Smooth Terrain Canyon, Destructible Shield Pylons & Pit Railguns
- **Shield Pylons:** Destructible Titan shields via [[TitanShieldService]].
- **Mounted Pit Railguns:** Heavy arena counter-fire handled by [[PitRailgunService]] and [[RailgunFireVfx]].
- **Arena & HUD:** Smooth terrain canyon in [[WorldBuilderService]] and clean topbar layout in [[MainHud]].

## Overhaul 19 — Achievements/Titles, Dock Skins & Supply Drops
- **Progression & Cosmetics:** [[AchievementService]] ([[AchievementConfig]], [[EquipTitle]]) and [[DockSkinService]] ([[DockSkinConfig]], [[BuyOrEquipDockSkin]]).
- **Dynamic Loot:** Arena supply drops via [[SupplyDropService]].
- **Blender & Figma:** Completed initial 25/25 PBR Blender meshes and Figma modal suite.

## Overhaul 18 — Figma UI System, Bounty Hunting, Companion Drone & Dynamic Weather
- **UI Foundation:** Established [[Figma_Design_System]] and [[UiTheme]] across all modals.
- **PvP & Utility:** [[BountyService]], [[CompanionDroneService]], and tactical radar in [[MinimapHud]].
- **Dynamic Weather:** Industrial Sunset, Neon Smog Night, and Ion Storm cycles via [[WeatherService]] and [[WeatherState]].

