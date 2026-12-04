---
tags: [service, server]
layer: server
status: active
source: src/server/services/DockTrophyService.luau
loc: 648
security_audit: true
player_removing_cleanup: true
---

# DockTrophyService

> **Layer:** Server Service | **Source:** `src/server/services/DockTrophyService.luau` | **LOC:** 648 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[SkillTreeConfig]]
- [[TitanConfig]]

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

