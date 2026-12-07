# SCRAP TITAN — Frontpage Design Bible (Overhaul 54+)

> **Purpose:** Strategic product, retention, monetization, and world-architecture blueprint aligning **SCRAP TITAN** with the **Top-10 Roblox 2026 Frontpage Benchmarks**. Designed as the North Star for UI/UX, 5-zone world expansion, onboarding, and live-ops systems.

---

## 1. Top-10 Roblox 2026 Market Benchmark

| # | Title | Primary CCU Drivers | Core Loop | Retention Hooks | Monetization Model | Game-Feel & Design Lessons for SCRAP TITAN |
|---|---|---|---|---|---|---|
| 1 | **Brookhaven RP** | Zero-friction social sandbox, instant spawn-to-action, low-end device performance, roleplay identity | Spawn → Pick house/vehicle/avatar → Socialize & improvise stories | Social gravity (friends join friends), frequent free map/prop drops, zero paywall on core RP | Cosmetic/convenience passes (Premium, Music, Estates, Speed) — no P2W | **Instant 0–5s clarity:** Player spawns directly facing the action with zero modal walls; visible social status (Hangar/Exo-Cutter/Monument) drives organic flex. |
| 2 | **Grow a Garden** | Hyper-legible AFK + active hybrid loop, weather/mutation RNG excitement, massive viral gifting | Plant → Wait/Water → Weather mutates crop → Harvest & sell → Reinvest | Offline/idle progression + timed weather events + rare mutation FOMO | Seed/gear skips, storage/plot boosts, gifted packs | **Mutation & Weather Dopamine:** Visible rare mutations (e.g., Golden/Solar/Abyssal scrap) and server-wide weather-hazard synergies create clippable "jackpot" moments. |
| 3 | **Blox Fruits** | Power fantasy progression, iconic fruit/ability collection, sea-to-sea zone mastery | Grind mobs/bosses → Unlock/awaken abilities → Raid/PvP → Advance Sea | Multi-tier zone progression, mastery levels, rare boss/stock drops | Perm Fruits, 2x Mastery/Money/Drop passes, fruit notifier | **Zone-Gated Power Fantasy:** Moving from Rust Canyon to Abyssal Titan Graveyard must feel like a tangible power & gear escalation, not just bigger HP numbers. |
| 4 | **Murder Mystery 2** | 2–3 minute high-tension rounds, crisp asymmetric roles, high-status knife/gun trading economy | Queue → Short tense round → Earn coins/XP → Unbox/Trade rare skins | Fast round cadence ("one more round"), collectible rarity prestige | Unbox crates, godly bundles, radio/elite passes | **Crisp Round Tension & Trading:** Short extraction/boss windows with high-visibility rare drops (`IndexModal` + `TradeModal`) fuel long-tail economy retention. |
| 5 | **Adopt Me!** | Emotional attachment, neon/mega-neon collection crafting, thriving player-driven trading hub | Care/task → Age pets → Fuse Neon/Mega → Trade & decorate | Daily streaks, weekly rotating eggs/events, social trading plaza | VIP, pet slots, event bundles, potions | **Fusion & Companion Loop:** `CompanionDroneService` + `DockDroneLandingPad` should mirror pet-fusion excitement (combining salvaged cores into upgraded/mutated drones). |
| 6 | **99 Nights in the Forest** | Co-op survival dread, escalating nightly threat curve, shared base/campfire defense | Gather by day → Upgrade camp → Survive escalating nights → Rescue/Explore | Shared team tension, milestone night targets (Day 10/50/99), replayable runs | Revives, starter kits, class unlocks, cosmetic skins | **Lethal Risk & Co-op Lifeline:** `OVERLOAD` / extraction phases need genuine "get back to the pod before collapse" dread where teammates (`CoopExtractionService`) materially save runs. |
| 7 | **RIVALS** | Snappy 1v1–5v5 movement/gunplay, instant rematch flow, clean competitive UI | Matchmake → Fast round → Wager/Streak → Unlock & skin weapons | Win-streak flex, ranked/contract mastery, zero downtime between fights | Weapon wraps, finishers, bundle packs (skill-first balance) | **Tactile Feedback & Zero Downtime:** Hitstop, crisp audio cues (`AudioEngineController`), instant `CUT [E]` / `BOOST [SHIFT]` responsiveness, and zero dead time between Titans. |
| 8 | **Jujutsu Shenanigans** | Destructible environment spectacle, skill-expressive combos, chaotic physics comedy | Fight → Land combo/domain → Shatter terrain → Respawn in 2s | Mechanical skill ceiling, viral physics/destruction clips, character variety | Early-access chars, emotes, kill effects, VIP | **Destructible Mech Spectacle:** Armor plates shearing off, sparks, physics debris (`MAX_DEBRIS_SHARDS`), and `Finisher-Chain` executions make every takedown feel cinematic. |
| 9 | **Pet Simulator 99** | Relentless micro-dopamine (numbers popping, breakables shattering, auto-collect magnet) | Break objects → Magnet loot → Hatch/Upgrade → Unlock next zone gate | Satisfying audio-visual pop, Mastery trees, clan/server-wide boosts | Auto-farm, extra equip slots, luck/huge hunter passes | **Juice & Vacuum Satisfaction:** `MAGNET [F]` pulling glowing scrap chunks into the player with escalating pitch ticks (`AudioEngineController`) delivers instant micro-dopamine. |
| 10 | **Fisch** | Chill-yet-exciting RNG collection, zone/weather/rod synergies, Bestiary completionism | Cast → Timing minigame → Catch mutated fish → Appraise/Sell → Upgrade rod | Bestiary/Codex 100% completion, server luck events, rare mutation hunting | Luck totems, boat/appraise passes, cosmetic bobbers/skins | **Codex & Tool Identity:** `Weekly Mutation Mastery Codex` + visible **Exo-Cutter** upgrades give collectors a clear 100%-completion treadmill across zones and hazards. |

### Cross-Benchmark Synthesis: 5 Non-Negotiable Frontpage Rules
1. **0–5 Second Visual Readability:** Every HUD element (`MainHud`, `MinimapHud`) and 3D landmark (`HubMasterControlArch`, `TitanCoreExtractionPod`) must communicate "what do I cut, where do I extract, what did I earn" without reading a paragraph.
2. **Tactile Micro-Juice:** Every `CUT [E]`, weakpoint shatter, and `MAGNET [F]` vacuum pulse needs synchronized hitstop, camera impulse, pitch-escalating SFX, and crisp damage/scrap popups.
3. **Visible Server Social Proof:** Players must *see* other players' progression in the world (Tier-5 Exo-Cutters, glowing `CompanionDrone`s, `ScrapTitanMonumentStatue` buffs, `BazaarHoloLeaderboard`, and Titan Hangar bay status).
4. **Risk-Weighted Extraction:** Safe farming keeps casuals comfortable; pushing deeper zones or staying during `OVERLOAD` / `MagneticSurge` multiplies rewards **only if you extract alive**.
5. **Fair, High-Status Monetization:** Never lock core movement or combat viability behind paywalls. Monetize **speed/convenience** (extra Drone slot, Auto-Magnet radius, 2× Mastery XP), **cosmetics** (Exo-Cutter skins, Finisher VFX, Dock themes), and **server-wide social flex** (Server Luck/Overdrive Totems).

---

## 2. SCRAP TITAN — 1-Sentence Hook & USP

### 1-Sentence Hook
> **"Slice towering mechanical Titans apart piece-by-piece with your Exo-Cutter, vacuum high-value mutated cores under lethal Overload collapse timers, and flex your server-wide Titan Hangar & Drone fleet in the Salvage Citadel."**

### Core USP Pillars
1. **Tactile Physical Mech Dismantling:** Titans are not static HP sponges—players grapple/boost (`SHIFT`), sever physical armor plates and Weakpoints (`CUT [E]`), trigger `ShieldBreak` & `RailgunOvercharge`, and vacuum flying physics scrap (`MAGNET [F]`).
2. **Lethal Extraction Risk (`OVERLOAD` & Zone Depth):** Salvage stays "Volatile" until banked at a `TitanCoreExtractionPod` or carried back through `PitEmergencyCatwalkGate`s. Staying one more cut during `MagneticSurge` or reactor meltdown risks losing unbanked cargo for massive multipliers.
3. **Visible Server-Wide Titan Hangar & Exo-Cutter Progression:** Every player's Dock (`DockUpgradeWorkbench`, `DockDroneLandingPad_1..12`, `DockScrapConveyorChute_1..12`) and Exo-Cutter silhouette physically evolve in the shared hub, turning personal progression into live server spectacle.

---

## 3. Addictive Core Loop (0–30s → 10m → 10h+)

```
[0–30s Instant Hook] ──▶ [10m Zone Extraction Run] ──▶ [10h+ Meta & Live-Ops]
  Spawn facing Titan       Push Zones 1→4 for rare       Mutation Mastery Codex
  1st Cut & Magnet Pop     Volatile Scrap & Weakpoints   Boss-Rush (Tier 3→4→5)
  Instant Dock Bank        Extract before OVERLOAD       Prestige Monument & Trading
```

### A. 0–30 Seconds: Instant Dopamine Onboarding
* **0–5s:** Player spawns in the **Salvage Citadel Hub** directly aligned with `HubMasterControlArch` and a live **Training/Tier-1 Titan** (`MK1_RostKrake`) already taking sparks in the adjacent **Rust Canyon** pit. Zero blocking popups.
* **5–15s:** Diegetic world beam + `TutorialBanner` points to the glowing Weakpoint: *"HOLD `[E]` TO CUT ARMOR"*. First cut shears off a physical plate with hitstop, `MAX_DEBRIS_SHARDS` burst, and loud metallic crunch.
* **15–25s:** Prompt flashes *"PRESS `[F]` TO MAGNET SCRAP"*. Vacuuming 5–8 glowing chunks triggers escalating pitch chimes and fills the backpack bar.
* **25–30s:** Step onto the nearest `TitanCoreExtractionPod` / `DockScrapConveyorChute` → instant Cash + XP cascade, first `ContractTerminal` micro-quest auto-completes, and **Exo-Cutter Mk.II** preview lights up on `DockUpgradeWorkbench`.

### B. 10-Minute Session Loop: 5-Zone Risk-vs-Reward Extraction
1. **Prep in Salvage Citadel (30–60s):** Grab a live contract at `BazaarContractTerminal`, check `Bazaar Flash-Deal` kiosk, deploy `CompanionDrone`, and trigger `MonumentPrestige` buff if active.
2. **Deploy & Dismantle (4–6m):** Enter Zone 1–4 based on Exo-Cutter Tier. Break shields (`TitanOverloadShieldGen`), chain aerial weakpoints (`MAX AERIAL ×3`), and trigger `SynergyOverdrive` with nearby players.
3. **Escalation & Greed Check (2–3m):** Titan enters `OVERLOAD` / `MagneticSurge`. Drop rates & Mutation odds spike (+25% to +100%), but hazards (`PitMagneticArcCoil`, thermal vents, void pulls) threaten a wipe that drops **unbanked Volatile Scrap**.
4. **Extract & Bank (1m):** Dash via `PitEmergencyJumpPad` + `BOOST [SHIFT]` to an active `TitanCoreExtractionPod` or Citadel conveyor gate. Banked loot feeds Cash, Season Pass XP, and `DockTrophyService` displays.

### C. 10-Hour+ Meta, Boss-Rush, Prestige & Fair Monetization
* **Weekly Mutation Mastery Codex:** Hunting specific weather/hazard-mutated Titan parts (e.g., *Storm-Charged*, *Molten-Forged*, *Void-Etched*, *Solar-Tempered*) across all 5 Titan archetypes unlocks permanent passive perks and Exo-Cutter cosmetic shaders.
* **Hourly Replayable Boss-Rush:** Server-wide event spawning back-to-back **Tier 3 → Tier 4 (`MK4_AbyssalJuggernaut`) → Tier 5 (`MK5_SolarBehemoth`)** Titans with server-wide `BossRushBanner` coordination and exclusive Monument titles.
* **Prestige & Titan Hangar Flex:** Resetting high-tier scrap mastery at the `Prestige Season Terminal` upgrades the player's **Monument Pedestal**, **Hangar Bay**, and **Drone Fleet** (up to 12 `DockDroneLandingPad`s).
* **Fair Gamepasses & Cosmetics:**
  * *Convenience (Non-P2W):* **Dual-Core Magnet** (+35% pull radius), **Extra Drone Bay** (+1 active companion), **2× Mastery XP**, **VIP Dock Lounge** (fast-travel + 10% Bazaar discount).
  * *Cosmetics & Social:* **Exo-Cutter Plasma Skins**, **Finisher-Chain VFX Packs**, **Server Overdrive Beacon** (server-wide +25% Mutation Luck for 15m—drives social applause and viral retention).

---

## 4. 5-Zone Map Blueprint

```
                  [ SALVAGE CITADEL HUB (Safe Zone) ]
                  Dock Bays | Bazaar | Monument | Telemetry
                                  │
         ┌────────────────────────┼────────────────────────┐
         ▼                        ▼                        ▼
[Z1: RUST CANYON] ──▶ [Z2: MOLTEN FOUNDRY] ──▶ [Z3: HIGH-VOLTAGE REACTOR]
 (Tier 1–2 / Safe)      (Tier 2–3 / Thermal)      (Tier 3–4 / Magnetic)
                                                           │
                                                           ▼
                                              [Z4: ABYSSAL TITAN GRAVEYARD]
                                                (Tier 4–5 / Void & Solar)
```

| Zone | Target Tier & Exo-Cutter Gate | Visual Identity & Key Landmarks | Primary Hazards & Synergies | Extraction & Risk Profile |
|---|---|---|---|---|
| **Hub: Salvage Citadel** | All Players (Safe Zone) | Elevated industrial fortress overlooking the pits. Houses `HubMasterControlArch`, `DockUpgradeWorkbench`, `DockDroneLandingPad_1..12`, `DockScrapConveyorChute_1..12`, `BazaarContractTerminal`, `BazaarHoloLeaderboard`, `ScrapTitanMonumentStatue`. | Zero combat damage. Active `MonumentBuffUntil` (+15% Cash / +10% Salvage Speed) & `Bazaar Flash-Deal` live-ops rotation. | **Instant Bank:** Walking onto Dock chutes banks cargo safely; `ArenaTelemetryConsole` shows live threat/loot across all 4 combat zones. |
| **Zone 1: Rust Canyon** | **Tier 1–2** (`MK1_RostKrake`, `MK2_UhrwerkEngel`) · Starter Cutter | Sun-baked red-ochre scrap gorge, rusted girders, `ArenaSkyCraneBoom_1..2`, accessible `PitEmergencyJumpPad`s, wide sightlines. | Mild `OVERLOAD` shockwaves; teaches Weakpoint cutting, `MAGNET [F]`, and `ShieldBreak` (+20% dmg) without punishing wipes. | **Low Risk (1.0× Loot):** 4 permanent `TitanCoreExtractionPod`s on canyon rim; 10% Volatile loss on death. |
| **Zone 2: Molten Foundry** | **Tier 2–3** (`MK2_UhrwerkEngel`, `MK3_AbyssalColossus`) · Mk.II+ Cutter | Blast-furnace catwalks, `TitanCoolingTower_1..2`, `TitanDebrisCrusher`, flowing slag channels, amber/orange PBR glow. | Periodic slag surges & overheating catwalks; **Thermal-Synergy** grants *Molten-Forged* scrap mutations if cut near active vents. | **Medium Risk (1.5× Loot):** Extraction pods cycle on 45s cooling windows; 25% Volatile loss on death. |
| **Zone 3: High-Voltage Reactor Core** | **Tier 3–4** (`MK3_AbyssalColossus`, `MK4_AbyssalJuggernaut`) · Mk.III+ Cutter | Vertical cylindrical turbine chamber, `PitRailgunCapacitorBank_West/East`, `PitMagneticArcCoil_1..4`, `PitAerialRingPylon_1..4`. | `MagneticSurge` (`Idle → Charging → Surge`) electrifies floor plates while granting **+20% Aerial/Catwalk Damage** (`SynergyOverdrive` heaven). | **High Risk (2.25× Loot):** Pods lock during `"Surge"` and unlock for 20s burst extraction; 50% Volatile loss on death. |
| **Zone 4: Abyssal Titan Graveyard** | **Tier 4–5** (`MK4_AbyssalJuggernaut`, `MK5_SolarBehemoth`) · Mk.IV+ Cutter | Colossal sunken Titan ribs, `ScrapTitanApexTrophyCore`, void-lit monoliths, extreme verticality for grapple/boost chains. | **Endgame Special Attacks:** Void-Sog & Solar-Flare Sweeps with Counter-Nodes (`EndgameAttackBanner`), multi-shield generators (`+45%` max Weakpoint Core bonus). | **Lethal Risk (3.5×+ Loot):** Single high-priority `Core Extraction Pod` spawns per phase collapse; 75% Volatile loss on death—high-stakes co-op lifeline essential. |

---

## 5. Overhaul 55/56 — Living World & Visible Hangar Rebuild

* **Living 5-Zone World (`ZoneGameplayService` & `WorldAnimatorController`):**
  * **13 Grounded `ZoneWrecks` (Zones 1–4):** Multi-part salvageable wrecks with `-2` stud embedded pedestals, `LightInfluence = 0` HP bars, `18s` respawn, mutation rolls, and full `CutterController` / `SalvageService` integration.
  * **3 Monumental `ZonePortal`s & 10 Express `JumpPad`s:** Tier-gated archways (`ZoneGate_MoltenFoundry` `1.8×`, `ZoneGate_ReactorCore` `2.5×`, `ZoneGate_AbyssalGraveyard` `3.5×`) plus grounded JumpPads for rapid vertical traversal.
  * **Ambient World Motion & Lighting:** `WorldAnimatorController` animates `AnimTurbineRing`, `AnimMagmaCascade`, `AnimAbyssalCrystal`, and `AnimWarningBeacon` via `CollectionService` (`0 GetDescendants()` in `Heartbeat`, `LowVfxMode`-guarded), paired with upgraded `ReactorCore` & `AbyssalGraveyard` atmosphere in `LightingController`.
* **Visible 4-Tier Hangar Rebuild (`DockVisualProgressionService`):**
  * Claimed docks physically evolve in `Workspace.DockVisualProgression` across 4 tiers: **T1 Rookie Scrap Bay** (cyan leg blueprint hologram) → **T2 Automated Foundry Dock** (steel gantry, floodlights, physical Titan legs/pelvis) → **T3 Cyber-Titan Drydock** (neon conduits, pulsing maintenance ring, torso, reactor core & shoulder cannons) → **T4 Apex Overlord Hangar** (Apex Titan, shield aura, sky beacon beam & `LightInfluence = 0` nameplate), firing `HangarUpgradeFx` on tier-up.
* **Magnet-Loot-Orbs & Zero-Clutter HUD:**
  * **Magnet-Loot-Orbs (`LootOrbBurst`):** Pooled orbs (`MAX_LOOT_ORBS = 20`) pop for `0.22s` and arc via quadratic Bezier into the player with escalating pitch chimes (`FeedbackController.playOrbPickupChime`).
  * **Zero-Clutter HUD:** `FlashDealTickerPill` moved Top-Right (`280×26`), Top-Center Bossbar stack tightened to `<= 92px` (`90px`), `RareDropBanner` anchored bottom-center, `TutorialBanner` compacted to `440×36`, and all modals audited for whitelist glyphs & `TextTruncate.AtEnd`.

---

## 6. Overhaul 57/58 — Colossus Awakening, Exo-Suit Evolution & Modal Conversion Polish

* **Colossus Awakening — Telegraphed Boss Attacks & 2.5× Counter Window (`TitanBossAttackService` + `SalvageService` + `CombatVfxController`):**
  * **3 Telegraphed Boss Signatures (`BossTelegraphFx`):** Titans telegraph `MoltenSlagSlam`, `OrbitalArcBarrage`, and `AbyssalCorePulse` with distinct client-side ground/beam telegraphs and Asphalt Wave 3 `BossTelegraph` SFX (`sfx_boss_telegraph.ogg`), transforming static boss DPS into readable dodge-and-punish combat.
  * **2.5× Counter Window (`BossCounterWindowUntil`):** Surviving/dodging the telegraph opens a `BossCounterWindowUntil` burst window granting **2.5× Titan damage** plus **+6 bonus Magnet-Loot-Orbs** per hit in `SalvageService`.
* **Exo-Suit Evolution & 3D Core Extraction Spectacle (`ExoVisualService` + `CarryService`):**
  * **4-Tier Exo-Pack Silhouette (`ExoVisualService`):** Players visibly evolve their torso-welded rig across 4 tiers (**Rookie Scrap Pack** → **Foundry Mk.II Rig** → **Plasma Overclock Pack** → **Apex Rebirth Overlord**), turning progression into instant server-wide social proof.
  * **3D Core Carry & Dock Celebration (`CarryService`):** Carrying a Titan Core attaches a glowing `CarriedCoreVisual` (`CoreSphere`, dual tilted `EnergyRing`s, `CoreGlow`) to the player and fires `CoreExtractionCelebration` upon banking at the Dock.
* **Hangar Showcase Social Hype & Modal Conversion Polish (`DockVisualProgressionService` + `MainHud` + Asphalt Wave 3 SFX):**
  * **Hangar Showcase Terminal (`★ HYPE / SALUTE`):** Every claimed Dock features a diegetic Showcase Terminal with `HangarHypePrompt` (`SecurityAudit`-guarded), live `★ HYPES: %d` counter (`HangarHypeCount`), and `HangarHypeFx` celebration burst + `FeedbackController.playHypeFanfare`.
  * **Modal Conversion & Asphalt Wave 3 SFX:** `MainHud.openModalForTest` / `QAOpenModal` API enables deterministic modal verification across `ShopModal`, `CrateRouletteModal`, `IndexModal`, `SkillTreeModal`, and `SettingsModal`; Asphalt Wave 3 adds `sfx_boss_telegraph.ogg`, `sfx_orb_pickup_chime.ogg`, and `sfx_hangar_tier_up.ogg` (`AsphaltAudioAssets.luau`), alongside 3 new Blender PBR hero assets (`ApexExoPackUnit.fbx`, `ColossusBossWeakpointCore.fbx`, `HangarShowcaseTerminal.fbx` — `119` total).

---

## 7. Overhaul 59/60 — AAA Mesh Polish, Boss Choreography, Co-op Raid MVP & Storefront Pack

* **AAA Mesh Polish & PBR Auto-Mapping (`AssetRegistry` + `BillboardGui` `LightInfluence = 0`):**
  * **`applyIndustrialPbrMaterials` & Grounded `cloneVisual`:** `AssetRegistry.cloneVisual` automatically applies industrial PBR material variants (`ScrapGunmetal`, etc.) via `applyIndustrialPbrMaterials` and enforces `alignBottom` + `maxExtent` scaling so all `122` Blender PBR `.fbx` meshes sit flush on terrain/decks with zero floating geometry.
  * **100% `BillboardGui` `LightInfluence = 0` Compliance:** Every diegetic `BillboardGui` and `SurfaceGui` across HUD/world landmarks is audited for `LightInfluence = 0` so readability holds across all 5 lighting zones.
* **Boss Attack Choreography, Stagger Kneel & Phase-2 Enrage (`TitanRigAnimator`):**
  * **Telegraphed Rig Choreography:** `TitanRigAnimator` animates distinct wind-up and strike poses synced to `BossTelegraphFx` (`MoltenSlagSlam`, `OrbitalArcBarrage`, `AbyssalCorePulse`).
  * **Stagger Kneel & Phase-2 Enrage:** During `BossCounterWindowUntil`, the Titan drops into a readable stagger kneel pose with pulsing weakpoint glow; below `40%` integrity (`TitanEnrageActive`), the rig enters Phase-2 Enrage with torso tremor and crimson-magenta conduit/eye pulses.
* **Co-op Raid MVP & Top-3 Rewards (`RaidRewardService` + `RaidMvpBanner`):**
  * **Live Raid Damage Board & Top-3 Payout:** `RaidRewardService` tracks per-player Titan damage (`RaidTopSummary`, `RaidTotalDamage`, `LastRaidMvpName`) and awards Top-3 bonus cash (`+35%` / `+20%` / `+10%`), a `#1` Free Crate-Spin, `LootOrbBurst` celebration orbs, and a server-wide `RaidMvpBanner` on kill.
* **6-Destination Fast Travel & Storefront Pack (`ZoneFastTravelService` + `FastTravelModal`):**
  * **6-Zone Instant Navigation:** `FastTravelModal` + `ZoneFastTravelService` (`RequestFastTravel` / `FastTravelFx`) connect `SalvageCitadel`, `DeepPit`, `RustCanyon`, `MoltenFoundry`, `ReactorCore`, and `AbyssalGraveyard` via grounded `ZoneFastTravelPads` (`SecurityAudit`-guarded, blocked while `CarryingCore`).
  * **Storefront Pack & 122/122 Open Cloud Parity:** Adds 3 new Blender PBR hero assets (`FastTravelTeleporterPad.fbx`, `PhaseTwoEnrageCore.fbx`, `RaidMvpTrophyHolo.fbx` — `122/122` synced to Open Cloud & hydrated in Studio) alongside `O59_SMOKE_PASS` (`24/24` smoke flags).

---

## 8. Overhaul 61/62 — Plasma Exo-Cutter Combat Feel, Drone Fusion Fleet, 0–30s Golden Path & Server Overdrive Spectacle

* **Plasma Exo-Cutter Combat Feel (`ExoCutterVisualService` + `CutterBeamFx` + `PlasmaExoCutterRig`):**
  * **3D Rig & Live Plasma Beam Feedback:** `ExoCutterVisualService` equips players with the `PlasmaExoCutterRig` visual assembly, while `CutterBeamFx` drives responsive plasma beam, spark, and impact feedback so every cut feels tactile and high-impact.
* **Drone Fusion Fleet (`DroneFusionService` + `DroneFusionModal` + `RequestDroneFusion` / `DroneFusionFx` + `FusionDroneCorePod`):**
  * **Tiered Companion Progression:** Players fuse companion drones via `DroneFusionModal` (`RequestDroneFusion` → `DroneFusionService` → `DroneFusionFx`), backed by the `FusionDroneCorePod` Blender PBR asset, turning duplicate/mid-tier drones into a clear long-term fleet goal.
* **0–30s Golden Path (`FtueGuideController`):**
  * **Frictionless First-30-Seconds Onboarding:** `FtueGuideController` guides new players smoothly through the opening loop (claim/equip → cut Titan/wreck → collect Magnet-Loot-Orbs → extract/bank) without cluttering the HUD.
* **Server Overdrive Spectacle & 5-Zone Lighting Clarity (`ServerOverdriveService` + `ServerOverdriveFx` + `ServerOverdriveBeacon` + `LightingController`):**
  * **Server-Wide Spectacle:** `ServerOverdriveService` + `ServerOverdriveFx` + `ServerOverdriveBeacon` power a visible server-wide overdrive event that rallies players into the pit together.
  * **5-Zone Lighting Clarity Upgrade:** `LightingController` refines atmospheric contrast and silhouette readability across all 5 zones (`SalvageCitadel`, `RustCanyon`, `MoltenFoundry`, `ReactorCore`, `AbyssalGraveyard`) while preserving `100%` `BillboardGui` `LightInfluence = 0` compliance.
  * **125 Blender PBR Assets & `O61_SMOKE_PASS`:** Adds 3 new Blender PBR hero assets (`PlasmaExoCutterRig.fbx`, `FusionDroneCorePod.fbx`, `ServerOverdriveBeacon.fbx` — `125` `.fbx` total) alongside `O61_SMOKE_PASS` (`25/25` active smoke flags).

---

## 9. Overhaul 63/64 — Volatile Extraction Greed Engine, Armor-Shear Destruction, Live Server Bounties, Squad-Link & 14-Check QA Fortress

* **Volatile Extraction Greed Engine (`ExtractionRiskService` + `VolatileCargoTank` + `ZoneExtractionPods` + `ExtractionJackpotFx` + `VolatileCargoChip`):**
  * **3D Volatile Cargo & Zone Extraction Pods:** `ExtractionRiskService` attaches a diegetic 3D `VolatileCargoTank` to players carrying unbanked salvage and places 4 `ZoneExtractionPods` (`ZoneExtractionPodRig.fbx`) across combat zones, forcing high-tension "one more cut vs. bank now" greed decisions.
  * **Jackpot Payout & Live HUD Telemetry:** Successful high-risk extraction triggers `ExtractionJackpotFx` celebration bursts, while `VolatileCargoChip` in `MainHud` surfaces real-time volatile multiplier and risk status.
* **Armor-Shear Destruction, Titan Collapse & Speedline Juice (`ArmorShearFx` + `TitanCollapseFx` + `SpeedlineVfx` + `TitanArmorPlateDebris`):**
  * **Physical Armor-Plate Shearing & Collapse Spectacle:** `ArmorShearFx` blasts off physical armor debris (`TitanArmorPlateDebris.fbx`) on structural breaks, followed by `TitanCollapseFx` on Titan takedown and `SpeedlineVfx` (`MAX_SPEEDLINE_BARS = 12`) in `CombatVfxController` during high-speed grapple/boost/extraction dashes.
* **Live Server Bounties & Squad-Link (`ServerBountyService` + `ServerBountyBoardStation` + `ServerBountySync` + `ServerBountyChip` + `SquadLinkFx`):**
  * **Diegetic Bounty Board & HUD Chip:** `ServerBountyService` runs a live `ServerBountyBoardStation` (`ServerBountyHoloBoard.fbx`) broadcasting rotating server-wide targets via `ServerBountySync` to `ServerBountyChip` in `MainHud`.
  * **Co-op Squad-Link Feedback:** `SquadLinkFx` renders active co-op tether/synergy feedback between nearby teammates to reinforce cooperative Titan dismantling.
* **14-Check QA Fortress, `O63_SMOKE_PASS` & 128 Blender PBR Assets:**
  * **Expanded Lune QA Suite (`tests/run_all.luau`):** Adds Checks 12–14 (`0 Packages.Trove` references, `UiTheme.COLORS.*` token validation, and `0` forbidden tofu-box glyphs in `src/client/`) for `14 passed, 0 failed`.
  * **26 Smoke Flags & 128 PBR Assets:** Adds `O63_SMOKE_PASS` (`26/26` active smoke flags in `AdminTestService`) and 3 new Blender PBR hero assets (`ZoneExtractionPodRig.fbx`, `TitanArmorPlateDebris.fbx`, `ServerBountyHoloBoard.fbx` — `128` `.fbx` total).
