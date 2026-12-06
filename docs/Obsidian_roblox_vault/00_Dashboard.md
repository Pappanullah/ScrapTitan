---
tags: [dashboard, overview]
project: ScrapTitan
overhaul: 60
status: active
---

# ScrapTitan — Architecture Knowledge Graph

> **Auto-generated** from `C:\Dev\Roblox\ScrapTitan` via `tools/generate_obsidian_vault.ps1`. Press `Ctrl + G` in Obsidian to explore the color-coded Graph View.

## Project KPIs

| Metric | Value | Notes |
| :--- | ---: | :--- |
| Total `.luau` Source Files | **118** | Includes server/client bootstraps, services, controllers, UI, shared configs & network |
| Server Services (`01_Services`) | **61** | 32 with [[SecurityAudit]], 46 with `PlayerRemoving` cleanup |
| Client Controllers & UI (`02_Controllers_UI`) | **34** | 18 Controllers + 16 UI Modules |
| Network Remotes (`03_Remotes`) | **81** | Declared in `src/shared/network/Remotes.luau` |
| Shared Configs (`04_Config_Balancing`) | **19** | Balancing, cosmetics, audio & asset registry |
| Blender `.fbx` Assets (`05_Assets_Design`) | **122** | 25 imported in Studio, 100 pending batch import |
| Total Vault Notes | **199** | 100% automated cross-linked knowledge graph |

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
Core entry points (61 modules, bootstrapped by `src/server/init.server.luau` with 63 requires):
- **Core Gameplay:** [[TitanSpawnerService]], [[SalvageService]], [[CarryService]], [[DockService]], [[CoreAlarmService]], [[OverloadPhaseService]]
- **Data & Security:** [[DataService]], [[PlayerDataService]], [[SecurityAudit]], [[AnalyticsService]], [[MonetizationService]]
- **World & Endgame:** [[WorldBuilderService]], [[WorldZonesService]], [[ZoneGameplayService]], [[ZoneFastTravelService]], [[RaidRewardService]], [[DockVisualProgressionService]], [[ExoVisualService]], [[WorldEventService]], [[ContractService]], [[DockTrophyService]], [[SkillTreeService]], [[RebirthService]]

### 2. Client Controllers & UI (`02_Controllers_UI/`)
Client runtime (18 controllers + 16 UI modules, bootstrapped by `src/client/init.client.luau` with 21 requires):
- **Controllers:** [[CutterController]], [[SabotageController]], [[BossCinematicController]], [[AudioEngineController]], [[TitanRigAnimator]], [[BazaarHubAnimator]], [[WorldAnimatorController]]
- **HUD & Modals:** [[MainHud]], [[UiTheme]], [[ShopModal]], [[SkillTreeModal]], [[QuestAndCodesModal]], [[CustomizationModal]], [[FastTravelModal]], [[MinimapHud]]

### 3. Network Remotes (`03_Remotes/`)
All **81** RemoteEvents declared in `src/shared/network/Remotes.luau`:
- **High-Frequency Sync:** [[StateSync]], [[TitanStateSync]], [[CutBreakGroup]], [[CutVfx]], [[DamageNumber]], [[ActionFeed]]
- **Overhaul 23–60 Remotes:** [[OverloadPhaseState]], [[ContractSync]], [[TitanMutatorSync]], [[TitanCollapseFinisher]], [[TrophyShowcaseSync]], [[LootOrbBurst]], [[RareDropBanner]], [[HangarUpgradeFx]], [[BossTelegraphFx]], [[CoreExtractionCelebration]], [[HangarHypeFx]], [[RaidMvpBanner]], [[RequestFastTravel]], [[FastTravelFx]]

### 4. Config & Balancing (`04_Config_Balancing/`)
All **19** shared configuration modules:
- [[GameInfo]], [[TitanConfig]], [[ToolTiers]], [[Upgrades]], [[MutationConfig]], [[AssetRegistry]], [[Sounds]], [[Monetization]]
- [[GadgetConfig]], [[SkillTreeConfig]], [[RelicConfig]], [[SeasonPassConfig]], [[DailyRewardConfig]], [[AchievementConfig]], [[DockSkinConfig]], [[WorldEventConfig]]

### 5. Assets & Design (`05_Assets_Design/`)
- [[Blender_Assets_Overview]] — Complete 3D PBR pipeline (`assets/blender/exports/*.fbx`) & Studio import status
- [[Figma_Design_System]] — UI/UX design tokens & Figma frames `01`..`10` (`JuubDfACDqANXvU8ZThQgF`)

### 6. Overhaul Chronicle
- [[06_Overhaul_Log]] — Milestones & architectural changes across Overhauls 18–60

