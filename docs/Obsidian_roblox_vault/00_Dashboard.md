---
tags: [dashboard, overview]
project: ScrapTitan
overhaul: 58
status: active
---

# ScrapTitan — Architecture Knowledge Graph

> **Auto-generated** from `C:\Dev\Roblox\ScrapTitan` via `tools/generate_obsidian_vault.ps1`. Press `Ctrl + G` in Obsidian to explore the color-coded Graph View.

## Project KPIs

| Metric | Value | Notes |
| :--- | ---: | :--- |
| Total `.luau` Source Files | **115** | Includes server/client bootstraps, services, controllers, UI, shared configs & network |
| Server Services (`01_Services`) | **59** | 31 with [[SecurityAudit]], 44 with `PlayerRemoving` cleanup |
| Client Controllers & UI (`02_Controllers_UI`) | **33** | 18 Controllers + 15 UI Modules |
| Network Remotes (`03_Remotes`) | **78** | Declared in `src/shared/network/Remotes.luau` |
| Shared Configs (`04_Config_Balancing`) | **19** | Balancing, cosmetics, audio & asset registry |
| Blender `.fbx` Assets (`05_Assets_Design`) | **119** | 25 imported in Studio, 97 pending batch import |
| Total Vault Notes | **193** | 100% automated cross-linked knowledge graph |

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
Core entry points (59 modules, bootstrapped by `src/server/init.server.luau` with 61 requires):
- **Core Gameplay:** [[TitanSpawnerService]], [[SalvageService]], [[CarryService]], [[DockService]], [[CoreAlarmService]], [[OverloadPhaseService]]
- **Data & Security:** [[DataService]], [[PlayerDataService]], [[SecurityAudit]], [[AnalyticsService]], [[MonetizationService]]
- **World & Endgame:** [[WorldBuilderService]], [[WorldZonesService]], [[ZoneGameplayService]], [[DockVisualProgressionService]], [[ExoVisualService]], [[WorldEventService]], [[ContractService]], [[DockTrophyService]], [[SkillTreeService]], [[RebirthService]]

### 2. Client Controllers & UI (`02_Controllers_UI/`)
Client runtime (18 controllers + 15 UI modules, bootstrapped by `src/client/init.client.luau` with 21 requires):
- **Controllers:** [[CutterController]], [[SabotageController]], [[BossCinematicController]], [[AudioEngineController]], [[TitanRigAnimator]], [[BazaarHubAnimator]], [[WorldAnimatorController]]
- **HUD & Modals:** [[MainHud]], [[UiTheme]], [[ShopModal]], [[SkillTreeModal]], [[QuestAndCodesModal]], [[CustomizationModal]], [[MinimapHud]]

### 3. Network Remotes (`03_Remotes/`)
All **78** RemoteEvents declared in `src/shared/network/Remotes.luau`:
- **High-Frequency Sync:** [[StateSync]], [[TitanStateSync]], [[CutBreakGroup]], [[CutVfx]], [[DamageNumber]], [[ActionFeed]]
- **Overhaul 23–58 Remotes:** [[OverloadPhaseState]], [[ContractSync]], [[TitanMutatorSync]], [[TitanCollapseFinisher]], [[TrophyShowcaseSync]], [[LootOrbBurst]], [[RareDropBanner]], [[HangarUpgradeFx]], [[BossTelegraphFx]], [[CoreExtractionCelebration]], [[HangarHypeFx]]

### 4. Config & Balancing (`04_Config_Balancing/`)
All **19** shared configuration modules:
- [[GameInfo]], [[TitanConfig]], [[ToolTiers]], [[Upgrades]], [[MutationConfig]], [[AssetRegistry]], [[Sounds]], [[Monetization]]
- [[GadgetConfig]], [[SkillTreeConfig]], [[RelicConfig]], [[SeasonPassConfig]], [[DailyRewardConfig]], [[AchievementConfig]], [[DockSkinConfig]], [[WorldEventConfig]]

### 5. Assets & Design (`05_Assets_Design/`)
- [[Blender_Assets_Overview]] — Complete 3D PBR pipeline (`assets/blender/exports/*.fbx`) & Studio import status
- [[Figma_Design_System]] — UI/UX design tokens & Figma frames `01`..`10` (`JuubDfACDqANXvU8ZThQgF`)

### 6. Overhaul Chronicle
- [[06_Overhaul_Log]] — Milestones & architectural changes across Overhauls 18–58

