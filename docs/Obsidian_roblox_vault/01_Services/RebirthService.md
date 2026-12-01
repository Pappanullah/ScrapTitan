---
tags: [service, server]
layer: server
status: active
source: src/server/services/RebirthService.luau
loc: 137
security_audit: true
player_removing_cleanup: true
---

# RebirthService

> **Layer:** Server Service | **Source:** `src/server/services/RebirthService.luau` | **LOC:** 137 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[DataService]]
- [[DockTrophyService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[SkillTreeConfig]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- *None*

## Remotes Handled

- [[RequestRebirth]] (`OnServerEvent`)

## Public API

- `RebirthService.setVisualsCallback()`
- `RebirthService.applyRankTag()`
- `RebirthService.init()`

