# SCRAP TITAN — Agent Master Handoff (Stand nach Overhaul 63 & 64)

> **Zweck:** Vollständiger, token-effizienter Projekt-Kontext für nahtloses Weiterarbeiten in einer neuen Conversation ab **Overhaul 65+**. Enthält den verifizierten Ist-Stand, alle Architektur-Gesetze, gelernten Fallstricke und den verbindlichen 6-Stufen-Swarm-Workflow.

---

## 0h. Overhaul 73 — Live-Proof + Retention + Social Loop (neu, **lokal + Live-Smoke verifiziert, nicht gepusht, `GameInfo.VERSION` weiter `1.0.0-rc1`**)
- **Stand:** `LUAU_COUNT = 140`, `23/23` Lune-Checks (Check 23), `35` Smoke-Flags (`O73_SMOKE_PASS`, live in Studio via `runCombatLoopSmokeTest` gruen, 0 Script-Errors), `SCHEMA_VERSION = 6` unveraendert.
- **Live-Funde (Studio-Playtest):** (1) Katapult-Bogen `(-30,31,-152)` -> `(-20,3,-45)` kollisionsfrei, Landung auf `PitFloor`, ausserhalb Lava/OOB; es gibt **keinen Fall-Schaden** im Spiel (nur Void/OOB/Lava in `WorldHazardBoundaryService`). (2) `WorldPerfAuditService` warf `CollisionFidelity`-Write-Fehler zur Laufzeit (Capability) -> behoben (nur `CastShadow`/`CanTouch`). (3) `AdminTestService` las `MaterialVariant.ColorMap` im Script-Kontext (Capability `Plugin`) -> Smoke brach live ab; jetzt per `pcall` uebersprungen. (4) `execute_luau` nutzt eigene Modul-Instanzen: Tests am echten Spielzustand nur ueber ein temporaeres `Script` im Server-DataModel.
- **`src/shared/config/Overhaul73Config.luau`** (Single Source of Truth): `CUT_MULT_CAP 14`, Refund (`REFUND_PCT 0.5`, 50..400, TTL 90s), Katapult-Dwell (0.6s, Radius 6), Auto-Haul (25 %, 20s, Pad-Radius 14, `selectHaulItems`), Offer-Regeln (90s global, 60s Join-Grace, Carry >= 95 %, Upgrade >= 90 %), Duo (10s Fenster, 3 Schritte, $250 + 15 XP, 120s Cooldown, `isSameParty`), `AUDIO_MIX`/`AUDIO_DUCK_MULT 0.45`, Perf-Budgets.
- **Saeule 1-3:** `SalvageService` kappt die Schadenskette auf `CUT_MULT_CAP x Basis`; `MonetizationService` `EmergencySaveLoot` erstattet 50 % des K.O.-Verlusts (Attribute `KoLastLossCash`/`KoLastLossAt`, 0 Persistenz, Fallback +150); `CatapultService` Touch-Pad nur nach 0.6s Stehzeit + `CatapultLandFx`; `TitanCannonService` Beacon + Tag `AnimTitanCannonDrop` (Bob/Spin in `WorldAnimatorController`); `Overhaul72Config.randomPitch` mit Anti-Repeat (>= 0.015).
- **Saeule 4 Auto-Haul:** `CompanionDroneService._tryAutoHaul` (am Landing-Pad, atomar via `SecurityAudit.withTransferLock`): guenstigste Nicht-Core-Items bis 25 % des Nicht-Core-Werts werden entfernt, Cash = Wert x `getCashMultiplier`, Remote `DroneHaulFx`. Live verifiziert (Core bleibt, Cooldown greift).
- **Saeule 5 Offers:** `ContextOfferService` (`tryReserve`: 1 Offer/90s, nie < 60s nach Join, nie bei Boss-Telegraph/Counter-Fenster; K.O.-Offer laeuft ebenfalls darueber) + `ContextOfferHud` (CarryFull -> `DoubleCarrySpeed`, UpgradeNudge ohne Kauf; "DEV PREVIEW" bei `id == 0`). Remote `ContextOffer`.
- **Saeule 6 Social:** `DuoChallengeService.recordCut` (aus `SalvageService` nach akzeptiertem Titan-Schnitt; Mates = `CrewService.areCrewmates` oder gleiche `Player.PartyId`), Remote `DuoChallengeSync`, Chip `DuoChallengeChip`. `QuestAndCodesModal`: `CanSendGameInviteAsync` + 5s-Cooldown vor `PromptGameInvite`.
- **Saeule 7-9:** `ChipStack` (linke Chips x=220 ohne Ueberlappung, Reflow 0.25s, live bestaetigt), Settings-Icon-Jump (`MainHud` +1 Zeile), `AudioEngineController.duckAmbient` bei `BossTelegraphFx`, `WorldPerfAuditService.measure` (Attribute `PerfAuditTotalParts/TopGroups/OverBudget/TotalWarn`), Bericht `docs/PERF_AUDIT_O73.md` (6595 Parts, `ScrapTitanArena` = 85 %).
- **Bewusst NICHT umgesetzt:** Katapult 2.0 (Ziele/Arm/Telegraph/Ghost-Trail/FTUE-Beam), Cannon Pickup-Banner/Last-3s-Pulse/Muzzle-Flash, Haul-Beam, Hangar-Tier-Up-Trigger, `ShopModal`-Hierarchie, Assist-Bonus/Daily-Streak-Chip/Come-back-Toast, Wisp, Terminal-Highlight, Zonen-EQ/Pitch-Inventar, `AUDIO_MIX` nicht in Einzelsounds verdrahtet.
- **Offen fuer Antigravity / Studio-Abnahme:** (1) 2-Client-Test: Duo-Challenge (Crew + Party-Simulator), Offer-Karte, Friend-Bonus; (2) MicroProfiler/SceneAnalysis Hub/Pit/Boss-Phase 3, Mobile-/Netz-Simulation; (3) Device Simulator 1920x477 + Phone (ChipStack, Offer-Karte, Duo-Chip y=390); (4) Ducking hoerbar pruefen; (5) echte Produkt-IDs eintragen; (6) danach `GameInfo.VERSION -> 1.0.0-rc2` (dann Lune-Check 21 + Admin-Assert anpassen). **Kein Push erfolgt.**

## 0g. Overhaul 72 — Oddblock Instant Action + Wave-2 Polish (neu, **lokal verifiziert, noch NICHT live in Studio abgenommen / nicht gepusht**)
- **Stand:** `LUAU_COUNT = 135`, `22/22` Lune-Checks (Check 22), `34/34` Smoke-Flags (`O72_SMOKE_PASS`, 0 DataStore-Writes), `SCHEMA_VERSION = 6` unveraendert, `GameInfo.VERSION` weiter `1.0.0-rc1`.
- **`src/shared/config/Overhaul72Config.luau`** (neu, Single Source of Truth): Katapult (`CATAPULT_PAD_POS` Hub-Rand `(-30,31,-152)`, Ziel Pit `(-20,3,-45)`, 3s Cooldown, 1.5s Flugzeit, `computeLaunchVelocity`), Titan-Kanone (15s Buff / 25s Drop-Lifetime / `x1.75`), Friend-Bonus (`computeFriendBonusPercent`: 1. Freund +15, weitere +5, Cap 40), Drohnen (`computeDroneCarryMult`, +10 %/Tier, Cap +40 %; Auto-Haul 10 %), Pitch `0.92..1.08` (`randomPitch`), Audit-Praefixe.
- **Pillar 1 `CatapultService`:** `Workspace.HubCatapult` (`CatapultPad` + `ProximityPrompt` `[E]` + Touch-Pad), `isAlive` + `isWithinDistance(16,"CatapultLaunch")` + Limiter + 3s Cooldown (`PlayerRemoving`-Cleanup), Kern-Traeger gesperrt, ballistische Velocity, Attribut `CatapultLaunchUntil`, Remote `CatapultLaunchFx`. Client (`CombatVfxController` IIFE): FOV-Kick +12 (`DisableCameraShake`/`LowVfxMode`-guarded) + `FeedbackController.playCatapultLaunch` (Pitch 0.92..1.08); Speedlines kommen ueber das vorhandene speed-getriggerte `SpeedlineVfx`.
- **Pillar 2 `TitanCannonService`:** `TitanSpawnerService` ruft bei `ShoulderPod_L/R`-Zerstoerung `spawnDrop(side,pos)` (`TitanCannonDrop`, max. 1/Seite, 25s Despawn). Pickup-Prompt mit `isAlive`/`isWithinDistance(16,"TitanCannonPickup")`/Limiter, atomares Claim. Buff 15s: goldene Kanone (`Massless`, `CanCollide=false`, `CanQuery=false`, `WeldConstraint`), `SalvageService` multipliziert `getCutDamageMult` (1.75), `CutterBeamFx.golden = true` -> goldener Beam, HUD-Chip `⚡ TITAN CANNON: Ns` (`TitanCannonState`). Cleanup bei Ablauf/Tod/`CharacterRemoving`/`PlayerRemoving`.
- **Pillar 3:** `AnalyticsService` (Pair-Cache `IsFriendsWith`, `FriendCoopBonusSync` + ActionFeed + `LogCustomEvent("FriendCoopJoin")`, 1x je Paar), HUD-Chip `◆ CO-OP +N% SCRAP` + Join-Banner (`Overhaul72Hud`, zusaetzlich aus `StateSync.friendBonusPercent`). **Aenderung:** Friend-Bonus war +10 %/Freund (Cap 40) -> jetzt 15/+5 (Cap 40). Drohne: Attribut `CompanionDroneActive` (= Fusion-Tier) -> `PlayerDataService.getMaxWeight` skaliert; Auto-Haul-Bonus = 10 % des Drohnen-Pickup-Werts als Cash (`getCarriedValue`), Toast max. alle 20s.
- **Pillar 4:** `UiTheme.addHoverLean` (in `addButtonJuice`), `addIconJump` (`NavTile_Shop/Index/Settings`), `playGleamSweep`/`addGleamOnHover` (Nav-Tiles, Tactical Buttons, einmalig auf Rarity Cards), alles `LowVfxMode`/`isLowGraphics`-guarded. K.O.-Offer: `ExtractionRiskService._onPlayerDied` sendet `KoLossOffer` nur bei `lost > 0` (60s Cooldown); `Overhaul72Hud` zeigt Card mit `SAVE LOOT` (`EmergencySaveLoot`-DevProduct; solange `id == 0` ohne Kauf-Prompt). `MainHud.luau`: genau 1 Zeile (`require(...).init(screenGui)` inline, 0 neue Locals).
- **Pillar 5:** `FeedbackController.playSfx` -> multiplikativer `0.92..1.08`-Faktor fuer `CUT_TICK/PART_DETACH/SCRAP_PICKUP/CASH_SELL/ANOMALY_HIT/CRIT_HIT/CRAWLER_DESTROY/TITAN_IMPACT/JUMP_PAD_BOUNCE/UI_CLICK`; `AudioEngineController` `_rp()` auf `playOverheatCut`/`playTelemetryPing`/`playCoreLockOn`.
- **Pillar 6 `WorldPerfAuditService`:** einmaliger Pass (6s nach Start): Top-10 Deko-Modelle (Praefix-Whitelist) `CastShadow=false`, `CollisionFidelity=Box` nur fuer nicht-kollidierende `MeshPart`s; interaktive Teile ausgenommen; Attribute `PerfAuditModels`/`PerfAuditShadowOff`. QA: Lune-Check #22, Smoke-Flag #34.
- **Offen fuer Antigravity (Live-Studio, `start_stop_play` + Screenshot):** (1) Katapult-Position wirklich auf dem Hub-Rand, Landung im Pit, kein Hazard-Tod; (2) Cannon-Drop/Pickup/Beam/Chip/Cleanup; (3) Drohne: Carry/Auto-Haul-Toast; 2-Client-Freund-Test; (4) Hover-Lean/Icon-Jump/Gleam, K.O.-Offer nur nach Verlust; (5) Pitch hoerbar, `MuteAudio`; (6) `PerfAudit`-Attribute plausibel, keine optischen Regressionen, `O72_SMOKE_PASS`, 0 Script-Errors. **Kein Push erfolgt.**

## 0f. Overhaul 71 — Final Launch-Readiness `v1.0.0-rc1` (neu, 7-Tage-Sprint-Abschluss O65–O71)
- **Stand:** `v1.0.0-rc1`, `21/21` Lune-Checks, `33/33` Smoke-Flags (`O71_SMOKE_PASS`), `SCHEMA_VERSION = 6` unveraendert.
- **Sprint O65–O71:** O65 Weakpoints/Shield-Nodes, O66 Boss-Phasen + 3 PBR-Assets (131/131), O67 Responsive Modals/Boss-HUD-Chip, O68 Co-op-Raid-Meilensteine, O69 FTUE/Daily-Streak, O70 Luau-LSP-Hardening, O71 Launch-Readiness.
- **`docs/LAUNCH_CHECKLIST.md`** (neu): 4 Gamepasses, 9 DevProducts (IDs in `Monetization.luau` noch `0` — im Creator Hub anlegen), Storefront-Copy DE/EN, RC1-Metriken, Pre-Publish-Liste.
- **`GameInfo.VERSION = "1.0.0-rc1"`**; `AdminTestService` prueft VERSION + `GAMEPASSES.VIP` (0 DataStore-Writes), Flag #33.
- **QA:** Lune-Check #21 (Checklist, RC1-Version, `O71_SMOKE_PASS`).

## 0e. Overhaul 70 — Luau-LSP Type Hardening, Performance & Cleanup Audit (neu)
- **Stand:** `20/20` Lune-Checks, `32/32` Smoke-Flags (`O70_SMOKE_PASS`).
- **Type-Hardening:** `luau-lsp analyze` 0 Errors in `FeedbackController`, `AudioEngineController`, `BazaarHubAnimator`, `TitanRigAnimator`, `PlayerDataService`. Fallstrick: Literal-Union-Keys (`StationKey`, `QuestId`) verlieren in `ipairs`/Truthiness-Refinement ihre Singleton-Typen — numerische `for` mit `local k: Key = list[i]` bzw. `if x == nil` + `:: Key`-Rebind nutzen.
- **`AdminTestService`:** `getCashMultiplier(player) >= 1.0` (0 DataStore-Writes), Flag #32.
- **QA:** Lune-Check #20 (`O70_SMOKE_PASS`, 0 `:: any` in Economy/BossPhase/CoopEvent/Onboarding-Config). `SCHEMA_VERSION = 6` unveraendert.

## 0d. Overhaul 69 — 0–60s OnboardingConfig, Daily Streak Multiplier & Live 3D Guide (neu)
- **Stand:** `LUAU_COUNT = 130`, `19/19` Lune-Checks, `31/31` Smoke-Flags (`O69_SMOKE_PASS`).
- **`src/shared/config/OnboardingConfig.luau`** (neu): `FTUE_STEPS` (4 Schritte, Cash 40/55/75/150), `STARTER_COMPLETION_BONUS = 150`, `getStepSpec` (clamp 1..4), `getDailyStreakBonusMult` (1.0/1.15/1.30/1.50).
- **`TutorialService`:** Starter-Bonus aus Config, Attribute `TutorialComplete`/`TutorialSkipped`/`FtueStepIndex`/`FtueStepLabel`, `syncStepAttributes`, `simulateForTest`.
- **`DailyRewardConfig`:** `getEffectiveCashReward(day, streakDays)`.
- **`FtueGuideController`:** `STEP_COLORS` aus `OnboardingConfig`.
- **QA:** Lune-Check #19, Smoke-Flag #31. `SCHEMA_VERSION = 6` unveraendert.

## 0c. Overhaul 68 — Social Co-op Raid Milestones, Squad Synergy & Rare Titan Broadcasts (neu)
- **Stand:** `LUAU_COUNT = 129`, `18/18` Lune-Checks, `30/30` Smoke-Flags (`O68_SMOKE_PASS`).
- **`src/shared/config/CoopEventConfig.luau`** (neu): `RAID_MILESTONES` (5K/18K/45K DMG), `RARE_TITAN_ANNOUNCE_COOLDOWN_SEC = 15`, `computeSquadSynergyMult` (1.0/1.15/1.30/1.40), `formatRareTitanBanner`.
- **`RaidRewardService`:** Meilenstein-Auszahlung an alle Teilnehmer (Cash + Season-XP + ActionFeed), `RaidMilestoneTier` Attribut, Hit-Clamp 50000, `simulateMilestonesForTest`.
- **`CrewService`:** `getSquadSynergyMultiplier`, Spieler-Attribut `SquadSynergyMult`.
- **`TitanSpawnerService`:** Rare-Titan-Broadcast (Mult >= 1.5, 15s Cooldown), Attribut `LastRareTitanAnnounced`.
- **QA:** Lune-Check #18, Smoke-Flag #30. `SCHEMA_VERSION = 6` unveraendert.

## 0b. Overhaul 67 — Responsive Modal UIScale, Boss-Phase HUD Chip & Weakpoint Combo Damage (neu)
- **Stand:** `17/17` Lune-Checks, `29/29` Smoke-Flags (`O67_SMOKE_PASS`).
- **`UiTheme`:** `computeResponsiveModalScale(targetW, targetH, viewportSize)` (clamp 0.52-1.0); `createModalShell` skaliert beim Oeffnen und live per `ViewportSize`-Signal (Back-Out 0.22s).
- **`MainHud`:** Modul-Helper `_initBossPhaseHud` -> `BossPhaseChip` (196x26 @ 220,294) mit Phasenfarbe + Pulse bei `BossPhaseIndex`.
- **`SalvageService`:** Weakpoint-Combo pro Spieler (Fenster 4.5s, `PlayerRemoving`-Cleanup), Schaden x `computeWeakpointComboMult`, Attribut `WeakpointComboStacks`, `getWeakpointComboStacks`.
- **QA:** Lune-Check #17, Smoke-Flag #29. `SCHEMA_VERSION = 6` unveraendert.

## 0a. Overhaul 66 — Interactive Boss Phases & Destructible Shield Nodes (neu)
- **Stand:** `LUAU_COUNT = 128`, `FBX_COUNT = 131`, `16/16` Lune-Checks, `28/28` Smoke-Flags (`O66_SMOKE_PASS`).
- **`src/shared/config/BossPhaseConfig.luau`** (neu): 3 Phasen (`ArmoredSiege` >= 0.65, `OverchargeSurge` >= 0.30, `AbyssalMeltdown`), `resolvePhase`, `getPhaseSpec`, `computeWeakpointComboMult` (max. 5 Stacks, +12% je Stack).
- **`TitanBossAttackService`:** pflegt `Workspace` Attribute `BossPhaseIndex`/`BossPhaseLabel` (HP-Ratio aus `TitanHpRatio`, Fallback `IntegrityPercent/100`), skaliert Angriffs-Intervall mit `attackCooldownMult`, ActionFeed bei Phasenwechsel; `getCurrentPhaseIndex`, `simulatePhaseTransitionForTest`.
- **`TitanShieldService`:** Pylon-HP skaliert mit `shieldNodeHpMult`, Phasen-Akzentfarbe, Hero-Asset `BossShieldGeneratorNode` (Fallback Sockel), `ActiveShieldPylonCount`, `simulateForTest`.
- **QA:** Lune-Check #16, Smoke-Flag #28 in `AdminTestService.runCombatLoopSmokeTest`. `SCHEMA_VERSION = 6` unveraendert.

## 0. Overhaul 65 — Core-Loop & Economy-Balancing (neu)
- **Stand:** `LUAU_COUNT = 127`, `15/15` Lune-Checks, `27/27` Smoke-Flags (`O65_SMOKE_PASS`), `selene 0/0/0`.
- **`src/shared/config/EconomyConfig.luau`** (neu): Single Source of Truth fuer `ZONE_PROFILES` (6 Zonen), `KO_LOSS_RATIO = 0.35`, `OVERLOAD_GREED_BONUS = 0.75`, Soft-Cap (`applySoftCap`: linear bis 6.0, danach glatte Daempfung bis 18.0), `getRebirthCashBonus`, `getZoneExtractionMultiplier`, `getZoneWreckMultiplier`, `simulateProgressionSnapshot`.
- **`Upgrades.luau`:** alle 4 Upgrades auf 8 Stufen (Lv. 7-8 = Mid-/Endgame-Sink, max. Kosten 8500 / 9200 / 10000 / 11500).
- **Einbindung:** `ExtractionRiskService` (Zonen-Multiplikator, KO-Verlust, Greed-Bonus) und `ZoneGameplayService` (Wreck-Payout-Multiplikator mit `applySoftCap`) nutzen `EconomyConfig`.
- **QA:** Lune-Check #15, Smoke-Flag #27 in `AdminTestService.runCombatLoopSmokeTest`.
- `SCHEMA_VERSION = 6` unveraendert.

## 1. Verifizierter Projekt-Stand (Baseline nach Overhaul 63 & 64)

- **Repository:** `C:\Dev\Roblox\ScrapTitan` (`origin/main` = `https://github.com/Pappanullah/ScrapTitan.git`)
- **Letzte Commits (O37 → O56):**
  - `2e78691` — Overhaul 37: Core Extraction Pods, Live Contract Terminal, Status Pill Tray & 73 Blender PBR Assets
  - `f4fe261` — Overhaul 38: Shield Generator Break +20%, Hazard Siren Beacons & 76 Blender PBR Assets
  - `67df61f` — Overhaul 39: Co-op Synergy Overdrive, Steam Manifold Sync & 79 Blender PBR Assets
  - `3889a1d` — Overhaul 40: Arena Silhouette Landmarks, Milestone HUD/Pool Audit & 80 Blender PBR Assets
  - `daff846` — Overhaul 41: Tier 4-5 Endgame Titan Archetypes, Core Expose Bonus & 83 Blender PBR Assets
  - `c224314` — Overhaul 42: Monument Prestige Pedestal, Server Milestone Buff & 86 Blender PBR Assets
  - `c5a6290` — Overhaul 43: Magnetic Surge Aerial Hazard, Conveyor Chutes & 89 Blender PBR Assets
  - `0ae9425` — Overhaul 44: Sky Crane Landmarks, 15-Pool Hardening & 90 Blender PBR Assets
  - `f2043ea` — Overhaul 45: Tier 4-5 Endgame Special Attacks, Counter-Nodes, EndgameAttackBanner HUD & 93 Blender PBR Assets
  - `b5acba4` — Overhaul 46: Replayable Boss-Rush Event, Prestige Season Terminal, BossRushBanner HUD & 96 Blender PBR Assets
  - `e23b03e` — Overhaul 47: 96/96 AssetRegistry Parity, World Clone Hardening, Multi-Banner HUD Audit & O47 Smoke Test
  - `b8a4aa0` — Overhaul 48: AAA PBR MaterialService, Asphalt Pipeline, Release Gate CI, SettingsModal PBR Card & 99 Blender Assets
  - `8c2ac4b` — Overhaul 49: Milestone 100 Blender PBR Assets, Asphalt Industrial SFX & Lune Unit-Test Suite
  - `d2ac125` — Overhaul 50: Milestone 50 Finisher-Chain System, Asphalt SFX Wave 2, Luau-LSP Config Hardening & 102 Blender PBR Assets
  - `5e58c3c` — Overhaul 51: Bazaar Flash-Deal Live-Ops Kiosk, 9-Check Lune Suite & 104 Blender PBR Assets
  - `c4cb1a3` — Overhaul 52: Asphalt PBR Wave 2 (6 Sets), Weather-Hazard Synergies, Figma/Blender MCP Sync & 107 PBR Assets
  - `O53` — Overhaul 53: Weekly Mutation Mastery Codex, 11-Check Lune Suite, Luau-LSP Sweep & 110 Blender PBR Assets
  - `O54` — Frontpage Design Bible (`docs/FRONTPAGE_DESIGN_BIBLE.md`), 5-Zone World (`WorldZonesService`, `WorldHazardBoundaryService`), 5-Zone Dynamic Lighting & Hit-Juice, UI/Onboarding Polish & 113 Blender PBR Assets
  - `1d1bb96` — Overhaul 55 & 56: Living World & Zone Gameplay (`ZoneGameplayService`: 13 grounded `ZoneWrecks`, 3 `ZonePortal`s, 10 Express `JumpPad`s), Visible 4-Tier Hangar Rebuild (`DockVisualProgressionService`), `WorldAnimatorController` (`CollectionService` loops), Magnet-Loot-Orbs (`LootOrbBurst` + quadratic Bezier + pitch chime), Zero-Clutter HUD (`FlashDealTickerPill` Top-Right, `<= 92px` Top-Center, `RareDropBanner`, compact `TutorialBanner`, glyph/truncate audit) & 116 Blender PBR Assets
  - `7e0c6f5` — Overhaul 57 & 58: Colossus Awakening, Exo-Suit Evolution & Modal Conversion Polish (`ExoVisualService` 4-Tier Exo-Pack, `TitanBossAttackService` 3 Telegraphs `MoltenSlagSlam` / `OrbitalArcBarrage` / `AbyssalCorePulse` + 2.5× Counter Window `BossCounterWindowUntil`, `CarryService` 3D `CarriedCoreVisual` + `CoreExtractionCelebration`, `DockVisualProgressionService` Hangar Showcase Terminal + `★ HYPE / SALUTE` + `HangarHypeFx`, `MainHud` `QAOpenModal` API, Asphalt Wave 3 SFX `BossTelegraph` / `OrbPickupChime` / `HangarTierUp`, & 119 Blender PBR Assets)
  - `240a58a` — Toolchain & Auto-Asset Pipeline: `darklua` (`rokit.toml`), `Trove` + `Signal` + `Zone` (`wally.toml`), `tools/sync_fbx_assets.ps1` (inkrementeller Open-Cloud-FBX-Upload nach `assets/blender/fbx_manifest.json` & `src/shared/config/FbxAssetIds.luau`), `tools/sync_all.ps1`, `AssetHydratorService.luau` (Auto-Hydration in `ReplicatedStorage.Assets`, 119/119 in Studio hydriert & gespeichert), `.github/workflows/ci.yml` (`stylua --check` + `rbxcloud experience publish`)
  - `O59/O60` — Overhaul 59 & 60: AAA Mesh Polish, Boss Choreography, Co-op Raid MVP & Fast Travel (`AssetRegistry` `applyIndustrialPbrMaterials` PBR Auto-Mapping + `alignBottom` / `maxExtent` in `cloneVisual`, `RaidRewardService` Co-op Raid MVP + Top-3 Bonus Cash `+35%%`/`+20%%`/`+10%%` + `#1` Free Crate-Spin + `RaidMvpBanner`, `ZoneFastTravelService` 6-Destination Fast Travel + `FastTravelModal` + `RequestFastTravel` / `FastTravelFx`, `TitanRigAnimator` Boss Attack Choreography + `BossCounterWindowUntil` Stagger Kneel + `TitanEnrageActive` Phase-2 Enrage `< 40%%`, `100 %%` `BillboardGui` `LightInfluence = 0` Compliance, `O59_SMOKE_PASS` & `122` Blender PBR Assets `FastTravelTeleporterPad`, `RaidMvpTrophyHolo`, `PhaseTwoEnrageCore`)
  - `O61/O62` — Overhaul 61 & 62: Plasma Exo-Cutter Combat Feel, Drone Fusion Fleet, 0–30s Golden Path & Server Overdrive Spectacle (`ExoCutterVisualService` + `CutterBeamFx`, `DroneFusionService` + `DroneFusionModal` + `RequestDroneFusion` / `DroneFusionFx`, `FtueGuideController` 0–30s Golden Path, `ServerOverdriveService` + `ServerOverdriveFx`, `LightingController` 5-Zone Lighting Clarity Upgrade, `O61_SMOKE_PASS` & `125` Blender PBR Assets `PlasmaExoCutterRig`, `FusionDroneCorePod`, `ServerOverdriveBeacon`)
  - `HEAD` — Overhaul 63 & 64: Volatile Extraction Greed Engine, Armor-Shear Destruction, Live Server Bounties, Squad-Link & 14-Check QA Fortress (`ExtractionRiskService` mit 3D `VolatileCargoTank` + 4 `ZoneExtractionPods` + `ExtractionJackpotFx` + `VolatileCargoChip`, `ServerBountyService` mit `ServerBountyBoardStation` + `ServerBountySync` + `ServerBountyChip`, `ArmorShearFx` + `TitanCollapseFx` + `SquadLinkFx` + `SpeedlineVfx`, 14-Check Lune Suite `tests/run_all.luau` Checks 12–14 für `Packages.Trove` / `UiTheme.COLORS.*` / Tofu-Box-Glyph-Whitelist, `O63_SMOKE_PASS` & `128` Blender PBR Assets `ZoneExtractionPodRig`, `TitanArmorPlateDebris`, `ServerBountyHoloBoard`)
- **Codebase-Metriken:**
  - `LUAU_COUNT = 126` `.luau`-Dateien unter `src/` (`100 % --!strict`, `MISSING_STRICT = 0`, `RBXASSETID_HITS = 0` außerhalb der Asphalt-Whitelist `AsphaltPbrAssets.luau` & `AsphaltAudioAssets.luau`, `selene` `0 errors / 0 warnings / 0 parse errors`).
  - `SCHEMA_VERSION = 6` in `src/server/services/DataService.luau` (**NIEMALS** ungefragt ändern).
  - Release-Gate, Tests & CI: `tools/release_gate.ps1`, `tools/sync_all.ps1`, `lune run tests/run_all.luau` (`14 passed, 0 failed` — inkl. Checks 12–14 für `0 Packages.Trove`, `UiTheme.COLORS.*`-Validierung & Tofu-Box-Glyph-Whitelist), `.agents/rules/scraptitan-laws.md` (inkl. Gesetz #8 Auto-Sync & Hydration), `.github/workflows/ci.yml`.
- **Smoke-Test-Kette (`AdminTestService.runCombatLoopSmokeTest(player)`):**
  - `26` aktive Flags (`0` DataStore-Writes): `O32_SMOKE_PASS`, `O33_SMOKE_PASS`, `O36_SMOKE_PASS`, `O37_SMOKE_PASS`, `O38_SMOKE_PASS`, `O39_SMOKE_PASS`, `O40_SMOKE_PASS`, `O41_SMOKE_PASS`, `O42_SMOKE_PASS`, `O43_SMOKE_PASS`, `O44_SMOKE_PASS`, `O45_SMOKE_PASS`, `O46_SMOKE_PASS`, `O47_SMOKE_PASS`, `O48_SMOKE_PASS`, `O49_SMOKE_PASS`, `O50_SMOKE_PASS`, `O51_SMOKE_PASS`, `O52_SMOKE_PASS`, `O53_SMOKE_PASS`, `O54_SMOKE_PASS`, `O55_SMOKE_PASS`, `O57_SMOKE_PASS`, `O59_SMOKE_PASS`, `O61_SMOKE_PASS`, `O63_SMOKE_PASS`.
- **Blender 5.3 PBR Assets:**
  - `FBX_COUNT = 128` unter `assets/blender/exports/` (inkl. `ZoneExtractionPodRig`, `TitanArmorPlateDebris`, `ServerBountyHoloBoard`; `128/128` Registry-Parität in `src/shared/config/AssetRegistry.luau`, `FbxAssetIds.luau` & `docs/ASSET_IMPORT_MAP.md`).
- **Frontpage Strategy & Design Bible:**
  - `docs/FRONTPAGE_DESIGN_BIBLE.md` (Top-10 Roblox 2026 Market Benchmark, SCRAP TITAN 1-Sentence Hook & USP, 0–30s / 10m / 10h+ Core Loop, 5-Zone Map Blueprint, Overhaul 55/56 Living World & Visible Hangar Rebuild, Overhaul 57/58 Colossus Awakening, Exo-Suit Evolution & Modal Conversion Polish, Overhaul 59/60 AAA Mesh Polish, Boss Choreography, Co-op Raid MVP & Storefront Pack, Overhaul 61/62 Plasma Exo-Cutter Combat Feel, Drone Fusion Fleet, 0–30s Golden Path & Server Overdrive Spectacle, Overhaul 63/64 Volatile Extraction Greed Engine, Armor-Shear Destruction, Live Server Bounties, Squad-Link & 14-Check QA Fortress).
- **Obsidian Knowledge Graph:**
  - `docs/Obsidian_roblox_vault/` (`OBSIDIAN_MD_COUNT = 215`, `Broken [[WikiLinks]] = 0`).
  - Generator: `tools/generate_obsidian_vault.ps1`.
- **Figma MCP:**
  - Design System File Key: `HEEPobDMouKhQzOJZkfeWI` (`SCRAP TITAN — Industrial Cyber-Salvage Design System`, `21` `UiTheme`-Variables + `1920×1080` & `1920×477` HUD-Specs).
  - FigJam Architecture Board: `JWXT6pKBJm2fcCA0KyuWJT` (`SCRAP TITAN Architecture (Overhaul 52)`).

---

## 2. Architektur-Überblick (Was bereits existiert)

### UI-System (15/15 Module im „Industrial Cyber-Salvage“-Design-System)
- **Theme-Master (`src/client/ui/UiTheme.luau`):**
  - Tokens: `BG_VOID`, `BG_DARK`, `BG_PANEL`, `BG_ELEVATED`, `BG_CARD`, `BG_GLASS`, `ACCENT_AMBER`, `ACCENT_GOLD`, `ACCENT_CYAN`, `ACCENT_DANGER`, `ACCENT_SUCCESS`, `ACCENT_MAGENTA`, `RADII` (`SM`/`MD`/`LG`/`PILL`), `STROKES` (`HAIRLINE`/`PANEL`/`ACCENT`).
  - Factory-Helper: `createNavTile`, `createTacticalButton` (inkl. `TextTruncate.AtEnd`), `createRarityCard`, `createModalShell` (`2px` Header-Accent-Line, `X`-Close-Button, `UIScale`-Reset).
- **HUD (`src/client/ui/MainHud.luau`, `MinimapHud.luau`, `ActionFeedHud.luau`, `ComboBannerHud.luau`, `TutorialController.luau`):**
  - Links: Top-Left `StatsCard` + `2×4` `NavTileGrid` (`SHOP`, `CRATE`, `INDEX`, `QUESTS`, `SOCIAL`, `SKILLS`, `DAILY`, `PASS`).
  - Oben Mitte: Bossbar + `EndgameTierBadge` (`◆ TIER IV` / `★ TIER V`) + Kanonen + Mutator (`<= 92px` Gesamthöhe, Zero-Clutter `90px`) + kompakter `TutorialBanner` (`440×36` Chip mit `◆ ZIEL ...` & `X` Skip) + `_initMagneticSurgeBanner` + Zero-Overlap `BossIntroContainer`.
  - Oben Rechts: `◆ STYLE`, `⚙`, `DOCK #1` (`46px` `BG_GLASS`), `FlashDealTickerPill` (`UDim2.new(1,-294,0,58)`, `280×26`) + `ActionFeedFrame` (`Y = 76`, oberhalb `TacticalRadar`), plus Live-Telemetry-Chips `VolatileCargoChip` (Volatile-Risk-Status) und `ServerBountyChip` (aktives Server-Bounty-Ziel).
  - Unten Mitte: `RareDropBanner` (`_initRareDropBanner`, hört auf `RareDropBanner` & `HangarUpgradeFx`) + `CombatStatusPillTray` (4 gleichzeitige Pills: `RailgunOverchargePill`, `ShieldBreakPill`, `SynergyOverdrivePill`, `MonumentPrestigePill` mit dynamischem `combatTrayScale` + Left-Dock-Fallback auf `1920×477`) über `GadgetHotbar` & `KeybindSeasonXpStrip`.
  - Unten Rechts: `MinimapHud` (`TacticalRadar`) + `BOOST [SHIFT]`, `MAGNET [F]`, `CUT [E]`.
- **Modals & `QAOpenModal` API:**
  - `ShopModal`, `CrateRouletteModal`, `IndexModal` (inkl. Tier 4–5), `QuestAndCodesModal`, `TradeModal`, `SkillTreeModal`, `DailyRewardModal`, `SeasonPassModal`, `CustomizationModal`, `SettingsModal` (`RarityStrip`-Text-Padding gefixt), `FastTravelModal` (6-Zonen-Schnellreise mit `RequestFastTravel`), `DroneFusionModal` (Drone-Fusion-UI mit `RequestDroneFusion` / `DroneFusionFx`).
  - `MainHud.openModalForTest(modalName)` & `QAOpenModal` Player-Attribut (`_initQaModalListener`) erlauben deterministisches Öffnen/Schließen aller Modals für Conversion- & Play-QA-Checks.

### Server-Services & Diegetische 3D-Welt
- **Endgame-Titans (`TitanConfig.luau`, `TitanSpawnerService.luau`, `SalvageService.luau`):**
  - Tier 1–5 (`MK1_RostKrake`, `MK2_UhrwerkEngel`, `MK3_AbyssalColossus`, `MK4_AbyssalJuggernaut`, `MK5_SolarBehemoth`), `TitanEndgameTier`-Workspace-Attribut, `+15 %` Core-Schaden pro zerstörtem Weakpoint bei Tier 4–5 (max. `+45 %`).
- **Combat-Synergien & Hazards (`Workspace`-Attribute + Push-Updates):**
  - `ShieldBreakUntil`: `6.0s` `+20 %` Bonusschaden nach Zerstörung von `TitanOverloadShieldGen_1..3` (`TitanShieldService`).
  - `SynergyOverdriveUntil`: `12.0s` `+25 %` Schaden/Salvage-Speed + `+15 %` Cash (`20.0s` Cooldown) bei Co-op-Cut/Co-op-Extraction oder Solo `MAX AERIAL ×3` in `OVERLOAD` (`SalvageService` + `CoopExtractionService` + `PitSteamPipeManifold_1..4`).
  - `MonumentBuffUntil`: `45.0s` `+15 %` Cash + `+10 %` Salvage-Speed alle 3 Titan-Kills / Monument-Interaktion (`BazaarPrestigePedestal_1..2` + `MonumentPrestigeGui`).
  - `MagneticSurgeState` (`"Idle" | "Charging" | "Surge"`): periodisch in `OVERLOAD`, `+20 %` Luft-/Catwalk-Schaden während `"Surge"` (`PitMagneticArcCoil_1..4` + `OverloadPhaseService` + `SalvageService`).
- **Welt-Landmarks, Living-World-Gameplay & Hangar-Rebuild (`WorldBuilderService.luau`, `WorldZonesService.luau`, `ZoneGameplayService.luau`, `DockVisualProgressionService.luau`):**
  - `ArenaTelemetryConsole` (`TelemetryConsoleGui`, `LightInfluence = 0`, 3-Zonen-Live-Dashboard, `TelemetryConsolePrompt`), `BazaarContractTerminal` (`ContractTerminalGui`, `LightInfluence = 0`, `ContractTerminalPrompt`), `ArenaStatusPylon_1..2`, `PitRailgunCapacitorBank_West/East` (`setRailgunCapacitorState`), `TelemetryHoloProjector`, `DockRepairGantry`, `TitanCoreExtractionPod_1..12` (`triggerCoreExtractionPodPulse`), `PitAerialRingPylon_1..4`, `DockUpgradeWorkbench`, `BazaarHoloLeaderboard`, `TitanDebrisCrusher`, `TitanCoolingTower_1..2`, `DockDroneLandingPad_1..12` (gekoppelt an `CompanionDroneService`), `PitEmergencyCatwalkGate_1..4`, `ScrapTitanMonumentStatue`, `DockScrapConveyorChute_1..12`, `BazaarNeonSignBanner_1..2`, `ArenaSkyCraneBoom_1..2`, `PitEmergencyJumpPad_1..4`, `HubMasterControlArch`, `ScrapTitanApexTrophyCore`.
  - **5-Zone Living World (`ZoneGameplayService` + `WorldZonesService` + `CutterController` + `SalvageService`):** `Workspace.ZoneWrecks` (13 geerdete Multi-Part-Wracks in Zonen 1–4 mit `-2` Stud Sockeln, `LightInfluence = 0` HP-Bars, `18s` Respawn, Mutation-Rolls, `LootOrbBurst` & `RareDropBanner`), 3 monumentale `ZonePortal`s (`ZoneGate_MoltenFoundry` `1.8x`, `ZoneGate_ReactorCore` `2.5x`, `ZoneGate_AbyssalGraveyard` `3.5x`), 10 Express `JumpPad`s und CollectionService-Tags (`AnimTurbineRing`, `AnimMagmaCascade`, `AnimAbyssalCrystal`, `AnimWarningBeacon`).
  - **Visible 4-Tier Hangar Rebuild & Social Showcase (`DockVisualProgressionService` + `DockService`):** `Workspace.DockVisualProgression` baut auf jedem geclaimten Dock 4 physische Ausbaustufen (T1 Rookie Scrap Bay → T2 Automated Foundry Dock → T3 Cyber-Titan Drydock → T4 Apex Overlord Hangar mit `LightInfluence = 0` Nameplate) und feuert `HangarUpgradeFx` bei Tier-Up. Jedes Dock enthält ein diegetisches **Hangar Showcase Terminal** mit `HangarHypePrompt` (`★ HYPE / SALUTE`), `SecurityAudit`-Rate-Limiter, `HangarHypeCount`-Sync (`★ HYPES: %d`) und `HangarHypeFx`.
  - **Exo-Suit Evolution (`ExoVisualService`):** Physisches 4-Tier-Exo-Pack (`Rookie Scrap Pack` → `Foundry Mk.II Rig` → `Plasma Overclock Pack` → `Apex Rebirth Overlord`) am Spieler-Torso mit `WeldConstraint`s.
  - **Boss Telegraphs & 3D Core Carry (`TitanBossAttackService` + `SalvageService` + `CarryService`):** 3 telegraphte Boss-Angriffe (`MoltenSlagSlam`, `OrbitalArcBarrage`, `AbyssalCorePulse` über `BossTelegraphFx`), gefolgt von einem `BossCounterWindowUntil` **2.5× Counter Window** (inkl. +6 Bonus-Loot-Orbs in `SalvageService`); `CarryService` rendert ein leuchtendes 3D `CarriedCoreVisual` (`CoreSphere` + 2 `EnergyRing`s + `CoreGlow`) am Spieler und feuert `CoreExtractionCelebration` beim Abliefern.
  - **Co-op Raid MVP & 6-Zone Fast Travel (`RaidRewardService` + `ZoneFastTravelService` + `AssetRegistry`):** `RaidRewardService` trackt Live-Schaden (`RaidTopSummary`, `RaidTotalDamage`, `LastRaidMvpName`) und schüttet Top-3-Belohnungen (`+35 %` / `+20 %` / `+10 %` Bonus-Cash, `#1` +1 Free Crate-Spin, `LootOrbBurst`) inkl. serverweitem `RaidMvpBanner` aus; `ZoneFastTravelService` baut `Workspace.ZoneFastTravelPads` für 6 Ziele (`SalvageCitadel`, `DeepPit`, `RustCanyon`, `MoltenFoundry`, `ReactorCore`, `AbyssalGraveyard`) mit `RequestFastTravel` / `FastTravelFx` (`SecurityAudit`-Rate-Limiter & `CarryingCore`-Sperre); `AssetRegistry` bietet PBR-Auto-Mapping (`applyIndustrialPbrMaterials`) sowie `alignBottom` / `maxExtent` in `cloneVisual` und `100 %` `BillboardGui` `LightInfluence = 0` Compliance.
  - **Plasma Exo-Cutter, Drone Fusion Fleet & Server Overdrive (`ExoCutterVisualService` + `DroneFusionService` + `ServerOverdriveService`):** `ExoCutterVisualService` rüstet das `PlasmaExoCutterRig` mit `CutterBeamFx`-Feedback aus; `DroneFusionService` steuert die Begleitdrohnen-Fusion (`RequestDroneFusion` / `DroneFusionFx`, `FusionDroneCorePod`, `DroneFusionModal`); `ServerOverdriveService` koordiniert den serverweiten Overdrive-Event (`ServerOverdriveFx`, `ServerOverdriveBeacon`).
  - **Volatile Extraction Greed Engine & Live Server Bounties (`ExtractionRiskService` + `ServerBountyService`):** `ExtractionRiskService` verwaltet das 3D-`VolatileCargoTank`-Risiko und 4 `ZoneExtractionPods` (`ZoneExtractionPodRig.fbx`) inkl. `ExtractionJackpotFx`-Auszahlung und `VolatileCargoChip`-HUD; `ServerBountyService` betreibt die diegetische `ServerBountyBoardStation` (`ServerBountyHoloBoard.fbx`) mit `ServerBountySync` und `ServerBountyChip`.

### Client-VFX, World-Animation & Audio (`CombatVfxController.luau`, `TitanRigAnimator.luau`, `WorldAnimatorController.luau`, `FtueGuideController.luau`, `LightingController.luau`, `FeedbackController.luau`, `AudioEngineController.luau`)
- **TitanRigAnimator Choreography:** Synchronisierte Boss-Attack-Choreographie auf `BossTelegraphFx`, `BossCounterWindowUntil` Stagger-Kneel-Pose mit pulsierendem Weakpoint-Glow und `TitanEnrageActive` Phase-2-Enrage (`< 40 %` Integrität: Torso-Tremor + Crimson-Magenta Conduit/Eye-Pulse).
- **15+ VFX-Pools strikt `<= 24`:** `MAX_DEBRIS_SHARDS=24`, `MAX_BREACH_RINGS=24`, `MAX_STAGGER_RINGS=24`, `MAX_SMELTER_SPARKS=24`, `MAX_EXECUTION_RINGS=24`, `MAX_LOCKON_RINGS=24`, `MAX_RAILGUN_CHARGE_BEAMS=4`, `MAX_EXTRACTION_BEAMS=8`, `MAX_SHIELD_BREAK_RINGS=8`, `MAX_SYNERGY_RINGS=12`, `MAX_ENDGAME_AURA_RINGS=8`, `MAX_PRESTIGE_PULSES=8`, `MAX_MAGNETIC_ARCS=8`, `MAX_DAMAGE_NUMBERS=24`, `MAX_EXPANDING_RINGS=24`, plus IIFE-gekapselte **Magnet-Loot-Orbs** (`MAX_LOOT_ORBS=20`, `LootOrbBurst` mit `0.22s` Pop + quadratischer Bezier-Kurve zum `HumanoidRootPart` + `FeedbackController.playOrbPickupChime(idx)`), **Boss Telegraph VFX** (`BossTelegraphFx`), **Celebration Bursts** (`HangarHypeFx`, `CoreExtractionCelebration`, `ExtractionJackpotFx`), **Armor-Shear & Titan Collapse** (`ArmorShearFx` mit `TitanArmorPlateDebris.fbx`, `TitanCollapseFx`), **Squad-Link Tether** (`SquadLinkFx`) und **Speedline-Juice** (`SpeedlineVfx`, `MAX_SPEEDLINE_BARS=12`).
- **World Animation, FTUE & Lighting:** `WorldAnimatorController` animiert `AnimTurbineRing`, `AnimMagmaCascade`, `AnimAbyssalCrystal` & `AnimWarningBeacon` über `CollectionService` (`0 GetDescendants()` in `Heartbeat`, `LowVfxMode`-guarded); `FtueGuideController` steuert den 0–30s Golden Path; `LightingController` liefert die aufgehellte 5-Zonen-Atmosphäre inkl. 5-Zonen-Clarity-Upgrade (`ReactorCore` & `AbyssalGraveyard` Fill/Rim-Upgrades).
- **Audio:** `rbxasset://sounds/`-Fallbacks + **Asphalt Wave 3 SFX** (`src/shared/config/AsphaltAudioAssets.luau`: `BossTelegraph` / `sfx_boss_telegraph.ogg`, `OrbPickupChime` / `sfx_orb_pickup_chime.ogg`, `HangarTierUp` / `sfx_hangar_tier_up.ogg`), `FeedbackController.playHypeFanfare`, `MuteAudio`- & `_running`-guarded.

---

## 3. Unverhandelbare Regeln & Gelernte Fallstricke (NICHT WIEDERHOLEN!)

1. **`--!strict` & Hygiene:**
   - `--!strict` zwingend auf Zeile 1 jeder `.luau`-Datei unter `src/`.
   - `0 rbxassetid://` unter `src/` (Audio nur `rbxasset://sounds/`).
   - `selene` auf allen geänderten `.luau`-Dateien muss `0 errors, 0 warnings, 0 parse errors` liefern.
2. **`string.format`-Prozent-Regel (KRITISCH!):**
   - Jedes literale `%` innerhalb von `string.format(...)` **MUSS** als `%%` escaped werden (sonst Laufzeit-Crash `missing argument #N`, z. B. in `init.client.luau` bei `"100%%"`!).
3. **Luau 200-Local-Register-Limit in `MainHud.luau` (KRITISCH!):**
   - `MainHud.init()` ist am 200-Register-Limit von Luau! **NIEMALS** neue äußere `local`-Variablen oder `local function`s in `MainHud.init()` anlegen. Neue HUD-Teile/Listener immer als **Modul-Helper außerhalb von `MainHud.init()`** oder gekapselt in `;(function() ... end)()` (mit `;` davor gegen Ambiguous-Syntax!) schreiben.
4. **0 zirkuläre `require()`s (KRITISCH!):**
   - `WorldBuilderService.luau` darf **KEINE** Gameplay-Services (`SalvageService`, `TitanSpawnerService`, `PitRailgunService`, `OverloadPhaseService`, `ContractService`, `DockService`, `TitanShieldService`, `CoopExtractionService`, `CompanionDroneService`, `DockTrophyService`, `AdminTestService`) per `require()` laden — Kommunikation nur über Callback-Setter oder Push-Funktionen.
   - `DockTrophyService` darf `SalvageService` **NICHT** `require()`n (verursacht Zyklus `DockService -> DockTrophyService -> SalvageService -> ContractService -> DockService`).
   - `ContractService` (Wochen-Aufträge) ist seit Dezember 2026 entfernt. Erspielte Trophäen-Titel bleiben im Spielstand (`unlockedTitles`). Die alten Terminals liegen nur noch im Lager `ServerStorage.LegacyWorld`.
5. **Performance & Guards:**
   - `0 GetDescendants()` in `RenderStepped` oder `Heartbeat`.
   - Alle VFX-Pools `<= 24`; `LowVfxMode`, `DisableCameraShake`, `MuteAudio`, `HideDamageNumbers` respektieren; vollständiges `Players.PlayerRemoving`- & `TitanStateSync`-Cleanup.
   - `LightInfluence = 0` auf jedem `SurfaceGui`; Screen-Parts direkt unter das Root-Model (außerhalb `_hideModelParts`), damit `SurfaceGui`s beim FBX-Clone sichtbar bleiben.
   - Jeder neue `ProximityPrompt` braucht `SecurityAudit.isAlive(player)`, eigenen Rate-Limiter (mit `PlayerRemoving`-Cleanup) und `SecurityAudit.isWithinDistance(player, pos, 16, "<Tag>")`.
6. **Windows/Gotham-Glyph-Whitelist (KEINE Tofu-Boxen `▯`!):**
   - Ausschließlich verifizierte Zeichen verwenden: `⚙`, `■`, `◈`, `✓`, `⇄`, `⚡`, `★`, `◆`, `X` (z. B. **KEIN** `⬢`, `✦`, `✕`, `🏆`, `🔒`, `🔥`).
7. **Blender 5.3 MCP Pipeline:**
   - Vor jedem Asset: `bpy.ops.wm.read_factory_settings(use_empty=True)`.
   - Benannter Empty-Root `<AssetName>`, Bottom-Center-Pivot exakt `(0, 0, 0)` (`min_z == 0`), 8–18 Sub-Meshes, PBR-Principled-BSDF-Materialien, `bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)`, Export mit `use_selection=True, apply_unit_scale=True, apply_scale_options='FBX_SCALE_ALL', mesh_smooth_type='FACE'`, jede `.fbx > 10.000` Bytes.
8. **Roblox Studio MCP & PowerShell 5.1:**
   - `studio_id` zu Session-Beginn immer frisch über `Roblox_Studio/list_roblox_studios` abfragen.
   - Vor Rojo-Edits sicherstellen, dass Studio im `Edit`-Modus ist (`start_stop_play(is_start=false)`).
   - In `execute_luau` **NIEMALS** `ServerScriptService:WaitForChild("Services")` aufrufen — immer `ServerScriptService:FindFirstChild("<ServiceName>", true)`.
   - PowerShell 5.1: **KEIN** `&&` — immer `;` und `if ($LASTEXITCODE -eq 0) { ... }`. Vor `git`/`selene` immer `$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"`.

---

## 4. Bewährter 6-Stufen-Swarm-Workflow (pro Overhaul)

1. **Pre-Flight (Coordinator):** `list_roblox_studios` (`Edit`-Mode) → Boot-Logs (`src/server/init.server.luau` Z. 129 & `src/client/init.client.luau` Z. 63, `%%` beachten!) → `selene` (`0/0/0`) → `swarm{action:"title"}`.
2. **4 Parallele Feature-Worker:** `o<N>-world`, `o<N>-ui`, `o<N>-vfx-audio`, `o<N>-blender` (100 % disjunkte Datei-Ownership) → `swarm_wait(mentions_only=false)`.
3. **Obsidian Sync:** `tools/generate_obsidian_vault.ps1` aktualisieren (`18–<N>`, `.fbx`-Zahl) & ausführen (`Broken [[WikiLinks]] : 0`).
4. **Read-Only QA (`o<N>-qa`):** Prüft `LUAU_COUNT`, `MISSING_STRICT=0`, `RBXASSETID_HITS=0`, `FBX_COUNT`, `selene` `0/0/0`, `0` zirkuläre `require()`s, `0 GetDescendants()` in Frame-Loops, `LightInfluence = 0`, Vault-Sync (`[qa-pass]`).
5. **Live Studio Play-QA:** `start_stop_play(is_start=true)` → `AdminTestService.runCombatLoopSmokeTest(p)` (`SMOKE=true` + alle `O*_SMOKE_PASS`) → Live-UI/State triggern → `screen_capture` + `read_file` → `get_console_output` (`0` Script-Errors!) → Fix-Loop bei jedem Mangel → `start_stop_play(is_start=false)`.
6. **Shutdown, Release Gate & Commit:** Alle 5 Worker killen → PowerShell Release Gate → `git add -A` → `git commit` → `git push -u origin main`.

---

## 5. Nächste empfohlene AAA-Hebel (Overhaul 45+)

1. **Batch-Import der 65 ausstehenden Blender-PBR-Assets (`25/90 → 90/90`):** Hero-Assets aus `assets/blender/exports/` in `ReplicatedStorage/Assets` importieren (`docs/ASSET_IMPORT_MAP.md`).
2. **Tier-4/5-Titan-Spezialangriffe & Mutator-Kombos:** Dedizierte Angriffs-Muster für `MK-IV ABYSSAL JUGGERNAUT` (Void-Sog) und `MK-V SOLAR BEHEMOTH` (Solar-Flare-Sweeps) mit Audio-Cues & Weakpoint-Counters.
3. **Globaler Prestige-Season-Leaderboard & Replayable Boss-Rush-Event:** Stündliches Server-Event mit Back-to-Back-Spawns (Tier 3 → Tier 4 → Tier 5) und exklusiven Monument-Titeln/Dock-Skins.
