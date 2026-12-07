---
tags: [asset, figma, design]
layer: design
status: active
figma_file: JuubDfACDqANXvU8ZThQgF
---

# Figma Design System

> **Figma File Key:** `JuubDfACDqANXvU8ZThQgF` | **Code Theme:** [[UiTheme]] | **Dashboard:** [[00_Dashboard]]

## Design Tokens (`UiTheme.COLORS`)

| Token | RGB | Role |
| :--- | :--- | :--- |
| `BG_VOID` | `rgb(10, 12, 17)` | Deepest recessed slot & progress-bar track |
| `BG_DARK` | `rgb(16, 19, 25)` | Deep industrial obsidian backdrop |
| `BG_PANEL` | `rgb(24, 29, 38)` | Primary modal and HUD panel surface |
| `BG_ELEVATED` | `rgb(30, 36, 48)` | Elevated slot, hover & active container surface |
| `BG_CARD` | `rgb(34, 40, 52)` | Interactive item cards & stat tiles |
| `BG_GLASS` | `rgb(18, 22, 30)` | Translucent HUD glass cards, tab bars & nav tiles |
| `OCHRE` / `ACCENT_AMBER` | `rgb(235, 170, 58)` | Industrial amber/gold accent (Cash, Forge, Cut CTA) |
| `ACCENT_GOLD` | `rgb(255, 206, 78)` | Highlighted rewards, SP badges & tier milestones |
| `CYAN` / `ACCENT_CYAN` | `rgb(0, 228, 255)` | Plasma cutter, telemetry, holograms & active states |
| `RED` / `ACCENT_DANGER` | `rgb(245, 68, 78)` | Core alarm, overload danger, close & sabotage |
| `GREEN` / `ACCENT_SUCCESS` | `rgb(85, 235, 130)` | Ready states, shields, cash income & completed claims |
| `PURPLE` / `ACCENT_MAGENTA` | `rgb(195, 75, 255)` | Mythic/Abyssal cores, crates, relics & mutators |
| `TEXT_MAIN` | `rgb(242, 245, 250)` | High-contrast primary typography |
| `TEXT_DIM` | `rgb(168, 178, 195)` | Secondary labels & metadata |

## Overhaul 34 — Industrial Cyber-Salvage Component Spec

- **Radii (`UiTheme.RADII`):** `SM = 6px`, `MD = 10px`, `LG = 14px`, `PILL = 100%`
- **Strokes (`UiTheme.STROKES`):** `HAIRLINE = 1px`, `PANEL = 1.5px`, `ACCENT = 2px`
- **Master Factories in [[UiTheme]]:** `createNavTile` (`88x42` 2x4 grid tile with top accent bar, glyph, label, badge), `createTacticalButton` (stroke-framed CTA with button juice), `createRarityCard` (`RarityStrip` left bar + hairline rarity stroke), upgraded `createModalShell` (`2px` header accent line + `X` close + `UIScale` reset).
- **HUD Safe-Area & Zero-Overlap:** 2x4 `NavTileGrid` under `StatsCard`, `BossIntroBanner` dynamically positioned at `safeY >= 178` with temporary `TutorialBanner` suppression (`0 px` overlap).
- **Figma Sync Status:** Luau implementation & Obsidian spec active in Overhaul 34; remote `use_figma` write sync on `JuubDfACDqANXvU8ZThQgF` deferred due to Figma Starter-plan rate limit.

## Figma Frames (`01` .. `10`) -> Luau UI Mapping

| Frame | Name | Primary Luau Module(s) | Key Remotes |
| :--- | :--- | :--- | :--- |
| **01** | Core HUD & Topbar | [[MainHud]], [[ActionFeedHud]], [[ComboBannerHud]] | [[StateSync]], [[TitanStateSync]], [[ActionFeed]] |
| **02** | Tactical Radar & Minimap | [[MinimapHud]] | [[CoreAlarmState]], [[WorldEventState]] |
| **03** | Upgrade Forge & Shop | [[ShopModal]] | [[BuyUpgrade]], [[BuyGadget]], [[BuyDockDefense]] |
| **04** | Crate Roulette & Pity | [[CrateRouletteModal]] | [[RequestSpin]], [[SpinResult]] |
| **05** | 3-Path Skill Tree & Rebirth | [[SkillTreeModal]] | [[UnlockSkill]], [[RespecSkills]], [[RequestRebirth]] |
| **06** | Quests, Codes & Weekly Contracts | [[QuestAndCodesModal]] | [[ClaimQuest]], [[RedeemCode]], [[ContractSync]], [[ClaimContract]] |
| **07** | Scrap Pass (30 Tiers) | [[SeasonPassModal]] | [[ClaimPassTier]] |
| **08** | Relics, Titles & Dock Skins | [[CustomizationModal]] | [[CraftRelic]], [[EquipRelic]], [[EquipTitle]], [[BuyOrEquipDockSkin]] |
| **09** | Trading, Index & Daily Streak | [[TradeModal]], [[IndexModal]], [[DailyRewardModal]] | [[TradeAction]], [[TradeUpdate]], [[ClaimDailyReward]] |
| **10** | Settings, Audio & Graphics | [[SettingsModal]], [[UiTheme]] | [[PlayEmote]], [[WeatherState]] |

## Related Design Notes

- [[Blender_Assets_Overview]] — 3D PBR Blender pipeline (128 `.fbx` hero assets)
- [[06_Overhaul_Log]] — Visual & UI evolution across Overhauls 18–64

## Overhaul 35 — Full Modal Suite & Tactical Radar Polish

- **Remaining Modals Migrated:** [[CustomizationModal]] (`740x410`, `ACCENT_MAGENTA`, `createRarityCard` for Dock Skins & Achievements/Titles) and [[SettingsModal]] (`460x404`, `ACCENT_CYAN`, `createRarityCard` + `createTacticalButton` for Audio/VFX/Shake/Damage-Number toggles).
- **HUD & Radar Polish:** Top-right `StyleTopBtn` (`◈ STYLE`) and `SettingsTopBtn` (`⚙`) unified to `BG_GLASS` + `46px` height in [[MainHud]]; [[MinimapHud]] upgraded to `BG_GLASS`, `ACCENT_CYAN` hairline stroke, inner range ring, and crosshairs.

## Overhaul 36 — 15/15 Industrial Cyber-Salvage UI Completion

- **100% UI Suite Coverage:** Migrated [[ActionFeedHud]] (`BG_GLASS`, `RADII.MD`/`SM`, `STROKES.HAIRLINE`, left `AccentStrip`, `TextTruncate.AtEnd`, zero-overlap `Y=76` right rail) and [[ComboBannerHud]] (`BG_GLASS`, `BG_VOID` text stroke, `STROKES.ACCENT`, collision-free `Y=196`).
- **Micro-Polish & Telegraphing:** Fixed `RarityStrip` text offset (`+6px`) in [[SettingsModal]] and added `RailgunOverchargePill` (`⚡ RAILGUN OVERCHARGE BEREIT`) in [[MainHud]] during active `TitanStaggerState`.

## Overhaul 37 — CombatStatusPillTray & Contracts Header

- **Unified Status Pill Tray:** Added horizontal `CombatStatusPillTray` above `GadgetHotbar` in [[MainHud]] (`0 px` overlap across `16:9` and `1920x477`) and upgraded the Contracts header in [[QuestAndCodesModal]] (`BG_GLASS`, `ACCENT_GOLD`, safe glyphs).

## Overhaul 38 — ShieldBreakPill Escalation Indicator

- **Shield Break Pill:** Added `ShieldBreakPill` (`⚡ SHIELD BREAK +20%`) inside `CombatStatusPillTray` in [[MainHud]] synced via `ShieldBreakUntil` / `TitanShieldState` (`0 px` overlap).

## Overhaul 39 — SynergyOverdrivePill & Dynamic Tray Scaling

- **Synergy Overdrive Pill:** Added `SynergyOverdrivePill` (`⚡ SYNERGY OVERDRIVE +25%` with live countdown) and dynamic `combatTrayScale` in [[MainHud]] `CombatStatusPillTray` (`0 px` overlap with all 3 pills active simultaneously on `16:9` and `1920x477`).

## Overhaul 40 — Milestone Zero-Overlap, Ultrawide (1920x477) & Glyph Audit

- **Full Safe-Area Audit:** Hardened [[MainHud]] and [[UiTheme]] across `1920x1080`, `1920x477`, and mobile viewports (`CombatStatusPillTray` left-dock fallback, `AerialReadyPill`, `ActionFeedFrame`, `TacticalRadar`, `ComboBannerPill`, `BossIntroContainer`, `TextTruncate.AtEnd`, 100% Windows/Gotham-safe glyphs).

## Overhaul 41 — Tier IV–V Endgame Bossbar Badge & IndexModal

- **Endgame Tier Visuals:** Added `EndgameTierBadge` (`◆ TIER IV` in `ACCENT_MAGENTA` / `★ TIER V` in `ACCENT_GOLD`) inside `titanFrame` in [[MainHud]] (`0 px` overlap) and added Tier 4–5 entries in [[IndexModal]] (`18` total entries, `ClipsDescendants`, `TextTruncate.AtEnd`).

## Overhaul 42 — MonumentPrestigePill (4-Pill Tray)

- **Monument Prestige Pill:** Added `MonumentPrestigePill` (`★ PRESTIGE +15%` with live countdown, `LayoutOrder = 4`) inside `CombatStatusPillTray` via module-level `_initMonumentPrestigePill` in [[MainHud]] (`0` new `init()` registers, `0 px` overlap).

## Overhaul 43 — MagneticSurgeBanner Hazard Telegraph

- **Magnetic Surge Banner:** Added `_initMagneticSurgeBanner` in [[MainHud]] (`440x24`, `TextTruncate.AtEnd`, `⚡ MAGNETIC SURGE — LÄDT AUF!` / `⚡ MAGNETIC SURGE — AB IN DIE LUFT (+20%)!`, `0 px` overlap on `16:9` and `1920x477`).

## Overhaul 44 — 4-Pill Ultrawide Stress Audit & TextTruncate Hardening

- **Milestone 90 UI Audit:** Hardened simultaneous 4-pill `CombatStatusPillTray` (`980px` -> `combatTrayScale` `0.541` on `1920x477` + `_setOverheatZonePillVisible` calling `_layoutBottomPills()`), `TextTruncate.AtEnd` on `UiTheme.createTacticalButton`, and 100% Windows/Gotham-safe glyphs across [[MainHud]] and [[UiTheme]].

## Overhaul 45 — Tier 4–5 Endgame Attack Banner & Counter-Strike HUD

- **Endgame Attack Telegraph Banner:** Added module-level `_initEndgameAttackBanner` in [[MainHud]] (`0` new `init()` locals, `BG_GLASS`, `ACCENT_MAGENTA`/`ACCENT_GOLD`/`ACCENT_CYAN`, whitelist glyphs only) below `MagneticSurgeBanner` with zero overlap across `16:9` and `1920x477`, live countdown for `VoidPull` / `SolarFlareSweep`, and `⚡ COUNTER-STRIKE +25%` buff state.

## Overhaul 46 — Boss-Rush Banner HUD

- **Boss-Rush Telegraph Banner:** Added module-level `_initBossRushBanner` in [[MainHud]] (`0` new `init()` locals, `BG_GLASS`, `ACCENT_GOLD`/`ACCENT_MAGENTA`/`ACCENT_SUCCESS`, whitelist glyphs `★`/`✓`, escaped `%%`) below `EndgameAttackBanner` with zero overlap across `16:9` and `1920x477`, live 3-stage countdown (`★ BOSS RUSH 1/3..3/3 — +35% CASH`), and Victory banner state.

## Overhaul 47 — Multi-Banner Ultrawide (1920x477) Hardening

- **Simultaneous 3-Banner Stack Audit:** Hardened `_layoutTopBanners`, `_layoutAerialReadyPill`, `_layoutCombatStatusPillTray`, and `_computeSafeBossIntroY` in [[MainHud]] so `MagneticSurgeBanner`, `EndgameAttackBanner`, and `BossRushBanner` dock cleanly without overlapping `GadgetHotbar`, `TacticalRadar`, or `BossIntroContainer` on `16:9` and `1920x477` ultrawide.

## Overhaul 48 — AAA PBR MaterialStatus Card in SettingsModal

- **PBR Status Indicator:** Added `PbrMaterialsStatusCard` (`◈ AAA PBR MATERIALS: AKTIV (4 SETS)`) in [[SettingsModal]] using [[UiTheme]] `createRarityCard`, `TextTruncate.AtEnd`, and dynamic `MaterialService` detection.

## Overhaul 50 — Finisher-Chain Badge HUD

- **Finisher-Chain Telemetry Badge:** Added module-level `_initFinisherChainBadge` in [[MainHud]] (`0` new `init()` locals, `BG_GLASS`, `ACCENT_AMBER`/`ACCENT_MAGENTA`/`ACCENT_GOLD`, whitelist glyphs `⚡`/`★`, escaped `%%`) integrated cleanly into `_layoutTopBanners` and `1920x477` side-dock fallback.

## Overhaul 51 — Bazaar Flash-Deal Ticker HUD

- **Flash-Deal Ticker Pill:** Added module-level `_initFlashDealTicker` in [[MainHud]] (`0` new `init()` locals, `FlashDealTickerPill` at `(274, 58)` `380x28`, `BG_GLASS`, `ACCENT_GOLD`, `TextTruncate.AtEnd`, `0 px` overlap on `16:9` & `1920x477`).

## Overhaul 52 — Figma Education Sync & 6-Set PBR SettingsModal

- **Figma Education Design System & FigJam Architecture:** Created `SCRAP TITAN — Industrial Cyber-Salvage Design System` (`HEEPobDMouKhQzOJZkfeWI`, `21` `UiTheme` variables + `1920x1080` & `1920x477` HUD spec frames) and FigJam architecture diagram (`JWXT6pKBJm2fcCA0KyuWJT`).
- **Dynamic PBR Set Counter:** Updated `PbrMaterialsStatusCard` in [[SettingsModal]] to dynamically report `◈ AAA PBR MATERIALS: AKTIV (6 SETS)`.

## Overhaul 53 — IndexModal Mutation Mastery Header

- **Mutation Mastery Header Bar:** Added live `MutationMasteryBar` (`◆ MUTATION MASTERY: %d GEBROCHEN (+%d%% DMG | TOP: %s)`) in [[IndexModal]] synced via `MutationMasteryTotal`, `MutationMasteryBonusPct`, and `MutationMasteryLeader` (`0 px` overlap).

## Overhaul 54 — Frontpage Design Bible, 5-Zone HUD & Button/Modal Juice

- **Frontpage Strategy & UI Juice:** Added `docs/FRONTPAGE_DESIGN_BIBLE.md` (Top-10 Roblox 2026 Market Benchmark, Hook/USP, Core Loop, 5-Zone Blueprint), upgraded [[UiTheme]] (`stylePanel`, `addButtonJuice`, `createModalShell`, `animateCounter`), added 5-zone `ZoneIndicatorPill` + `HazardDeathFx` overlay in [[MainHud]], expanded [[MinimapHud]] (`WORLD_HALF_EXTENT = 260`, `HUB`/`Z1`..`Z4` badges), and added immediate Step-1 3D `TutorialGuideBeam` in [[TutorialController]].

## Overhaul 55 & 56 — Zero-Clutter HUD, RareDropBanner & Glyph/Truncate Audit

- **Zero-Clutter HUD & Modal Polish:** Moved `FlashDealTickerPill` to Top-Right (`280x26`), tightened Top-Center Bossbar+Cannons+Mutator stack to `90px` (`<= 92px`), added module-level `_initRareDropBanner` listening to [[RareDropBanner]] & [[HangarUpgradeFx]] in [[MainHud]], compacted `TutorialBanner` to a `440x36` chip in [[TutorialController]], and audited [[IndexModal]], [[SkillTreeModal]], [[ShopModal]], and [[SettingsModal]] for Windows/Gotham-safe glyphs and `TextTruncate.AtEnd`.

## Overhaul 57 & 58 — QAOpenModal API, Hangar Showcase Terminal & Modal Conversion Polish

- **Modal Conversion & Deterministic QA:** Added `_initQaModalListener` (`QAOpenModal` attribute) and `MainHud.openModalForTest` in [[MainHud]], plus modal conversion polish across [[ShopModal]], [[CrateRouletteModal]], [[IndexModal]], [[SkillTreeModal]], and [[SettingsModal]].
- **Diegetic Hangar Showcase Terminal:** Added `HangarHypePrompt` (`★ HYPE / SALUTE`) and live `★ HYPES: %d` SurfaceGui counter in [[DockVisualProgressionService]] synced via [[HangarHypeFx]].

## Overhaul 59 & 60 — FastTravelModal, RaidMvpBanner & 100% LightInfluence = 0 Compliance

- **6-Destination Fast Travel Modal:** Added [[FastTravelModal]] (`SalvageCitadel`, `DeepPit`, `RustCanyon`, `MoltenFoundry`, `ReactorCore`, `AbyssalGraveyard`) wired to [[ZoneFastTravelService]] via [[RequestFastTravel]] and [[FastTravelFx]].
- **Co-op Raid MVP Banner & BillboardGui Audit:** Added [[RaidMvpBanner]] in [[MainHud]] / [[RaidRewardService]] and enforced `100%` `BillboardGui` `LightInfluence = 0` compliance across all 5 lighting zones.

## Overhaul 61 & 62 — DroneFusionModal, FtueGuideController & 5-Zone Lighting Clarity

- **Drone Fusion Modal & Fleet UI:** Added [[DroneFusionModal]] wired to [[DroneFusionService]] via [[RequestDroneFusion]] and [[DroneFusionFx]].
- **0–30s Golden Path & 5-Zone Lighting Clarity:** Added [[FtueGuideController]] for first-30-seconds onboarding and upgraded 5-zone lighting clarity in [[LightingController]].

## Overhaul 63 & 64 — VolatileCargoChip, ServerBountyChip & 14-Check QA Fortress

- **Volatile Extraction & Server Bounty HUD Chips:** Added `VolatileCargoChip` (wired to [[ExtractionRiskService]] & [[ExtractionJackpotFx]]) and `ServerBountyChip` (wired to [[ServerBountyService]] & [[ServerBountySync]]) in [[MainHud]].
- **14-Check QA Fortress:** Extended `tests/run_all.luau` with Checks 12–14 (`0 Packages.Trove` references, `UiTheme.COLORS.*` token validator, and `src/client/` tofu-box glyph whitelist).

