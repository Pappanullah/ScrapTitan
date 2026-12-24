---
tags: [dashboard, overview, archiv]
type: moc
beweisstufe: E
quelle: Kopie des Dashboards von Overhaul 64, ersetzt am 2026-12-24
project: ScrapTitan
overhaul: 64
status: veraltet
---

# ScrapTitan — Architecture Knowledge Graph

> **Stand 15.12.2026.** Die Zahlen und die Liste aller Dienste stehen jetzt in [[Systemkarte]] und in `docs/ZAHLEN.md`
> (beide automatisch aus dem Code erzeugt, Check 27 meldet Veraltetes). Die Notizen in den Ordnern 01 bis 07 stammen
> teils von Overhaul 64; Notizen zu gelöschten Diensten liegen in `99_Archiv`. Die alte Zahlentabelle ist entfernt, sie war falsch.
> `tools/generate_obsidian_vault.ps1` **nicht ausführen**: Das Skript ist von Overhaul 64 und löscht vorhandene Notizen.

## Core Gameplay Loop

```mermaid
flowchart LR
    A["Titan Spawn & Mutator"] --> B["Shield Pylons & Shoulder Cannons"]
    B --> C["Plasma Cutting & Overload Vent"]
    C --> D["Core Extraction & Core Alarm"]
    D --> E["Dock Socket & Passive Income"]
    E --> F["Sabotage / Defenses / Overcharge"]
    E --> G["Upgrades, Relics, Skills & Rebirth"]
    G --> A
```

### Core Loop Architecture Map
- **Spawn & Combat:** [[TitanSpawnerService]] -> [[TitanShieldService]] -> [[TitanBossAttackService]] -> [[OverloadPhaseService]] -> [[PitRailgunService]]
- **Cutting & Carry:** [[CutterController]] -> [[CutBreakGroup]] -> [[SalvageService]] -> [[CarryService]] -> [[CoopExtractionService]]
- **Alarm & Escape:** [[CoreAlarmService]] -> [[AnomalyService]] + [[CrawlerAiService]] -> [[DockService]] -> [[DockDefenseService]]
- **PvP & Economy:** [[SabotageController]] -> [[MagnetSnatch]] -> [[SabotageService]] | [[UpgradeService]] -> [[CraftingService]] -> [[RelicService]] -> [[RebirthService]]

## Vault Navigation (All 6 Sections)

### 1. Server Services (`01_Services/`)
Core entry points (73 modules, bootstrapped by `src/server/init.server.luau` with 75 requires):
- **Core Gameplay:** [[TitanSpawnerService]], [[SalvageService]], [[CarryService]], [[DockService]], [[CoreAlarmService]], [[OverloadPhaseService]]
- **Data & Security:** [[DataService]], [[PlayerDataService]], [[SecurityAudit]], [[AnalyticsService]], [[MonetizationService]]
- **World & Endgame:** [[WorldBuilderService]], [[WorldZonesService]], [[ZoneGameplayService]], [[ZoneFastTravelService]], [[RaidRewardService]], [[DockVisualProgressionService]], [[ExoVisualService]], [[ExoCutterVisualService]], [[DroneFusionService]], [[ServerOverdriveService]], [[ExtractionRiskService]], [[ServerBountyService]], [[WorldEventService]], [[ContractService]], [[DockTrophyService]], [[SkillTreeService]], [[RebirthService]]

### 2. Client Controllers & UI (`02_Controllers_UI/`)
Client runtime (19 controllers + 20 UI modules, bootstrapped by `src/client/init.client.luau` with 22 requires):
- **Controllers:** [[CutterController]], [[SabotageController]], [[BossCinematicController]], [[AudioEngineController]], [[TitanRigAnimator]], [[BazaarHubAnimator]], [[WorldAnimatorController]], [[FtueGuideController]]
- **HUD & Modals:** [[MainHud]], [[UiTheme]], [[ShopModal]], [[SkillTreeModal]], [[QuestAndCodesModal]], [[CustomizationModal]], [[FastTravelModal]], [[DroneFusionModal]], [[MinimapHud]]

### 3. Network Remotes (`03_Remotes/`)
All **98** RemoteEvents declared in `src/shared/network/Remotes.luau`:
- **High-Frequency Sync:** [[StateSync]], [[TitanStateSync]], [[CutBreakGroup]], [[CutVfx]], [[DamageNumber]], [[ActionFeed]]
- **Overhaul 23–64 Remotes:** [[OverloadPhaseState]], [[ContractSync]], [[TitanMutatorSync]], [[TitanCollapseFinisher]], [[TrophyShowcaseSync]], [[LootOrbBurst]], [[RareDropBanner]], [[HangarUpgradeFx]], [[BossTelegraphFx]], [[CoreExtractionCelebration]], [[HangarHypeFx]], [[RaidMvpBanner]], [[RequestFastTravel]], [[FastTravelFx]], [[CutterBeamFx]], [[RequestDroneFusion]], [[DroneFusionFx]], [[ServerOverdriveFx]], [[ArmorShearFx]], [[TitanCollapseFx]], [[ExtractionJackpotFx]], [[ServerBountySync]], [[SquadLinkFx]]

### 4. Config & Balancing (`04_Config_Balancing/`)
All **26** shared configuration modules:
- [[GameInfo]], [[TitanConfig]], [[ToolTiers]], [[Upgrades]], [[MutationConfig]], [[AssetRegistry]], [[Sounds]], [[Monetization]]
- [[GadgetConfig]], [[SkillTreeConfig]], [[RelicConfig]], [[SeasonPassConfig]], [[DailyRewardConfig]], [[AchievementConfig]], [[DockSkinConfig]], [[WorldEventConfig]]

### 5. Assets & Design (`05_Assets_Design/`)
- [[Blender_Assets_Overview]] — Complete 3D PBR pipeline (`assets/blender/exports/*.fbx`) & Studio import status
- [[Figma_Design_System]] — UI/UX design tokens & Figma frames `01`..`10` (`JuubDfACDqANXvU8ZThQgF`)

### 6. Overhaul Chronicle
- [[06_Overhaul_Log]] — Milestones & architectural changes across Overhauls 18–64

