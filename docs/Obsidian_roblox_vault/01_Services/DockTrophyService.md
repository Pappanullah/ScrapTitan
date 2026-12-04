---
tags: [service, server]
layer: server
status: active
source: src/server/services/DockTrophyService.luau
loc: 672
security_audit: true
player_removing_cleanup: true
---

# DockTrophyService

> **Layer:** Server Service | **Source:** `src/server/services/DockTrophyService.luau` | **LOC:** 672 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- `Remotes`
- [[SalvageService]]
- [[SecurityAudit]]
- [[SkillTreeConfig]]
- [[TitanConfig]]
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]
- [[ContractService]]
- [[DockService]]
- [[RebirthService]]

## Remotes Fired

- [[InspectDockShowcase]] (`FireClient`)
- [[TrophyShowcaseSync]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `DockTrophyService.clearDock()`
- `DockTrophyService.refreshTrophy()`
- `DockTrophyService.init()`

