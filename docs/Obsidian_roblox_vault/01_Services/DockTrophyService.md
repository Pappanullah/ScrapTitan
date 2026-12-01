---
tags: [service, server]
layer: server
status: active
source: src/server/services/DockTrophyService.luau
loc: 545
security_audit: false
player_removing_cleanup: false
---

# DockTrophyService

> **Layer:** Server Service | **Source:** `src/server/services/DockTrophyService.luau` | **LOC:** 545 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- `Remotes`
- [[SkillTreeConfig]]
- [[TitanConfig]]

## Referenced By

- [[AdminTestService]]
- [[ContractService]]
- [[DockService]]
- [[RebirthService]]

## Remotes Fired

- [[TrophyShowcaseSync]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `DockTrophyService.clearDock()`
- `DockTrophyService.refreshTrophy()`
- `DockTrophyService.init()`

