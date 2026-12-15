# Archiv: Karte (5 Zonen) und Overhaul-Verlauf 55 bis 64

Stand bis Overhaul 64. Vieles hier ist gelöscht (alte Zonen, Schnellreise, Server-Overdrive, Kisten) und gilt nicht mehr.
Heutige Wahrheit: `docs/AGENT_HANDOFF.md`, `docs/BESTAND.md`, `docs/ZAHLEN.md`.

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
