---
tags: [service, server]
layer: server
status: active
source: src/server/services/QuestService.luau
loc: 97
security_audit: true
player_removing_cleanup: true
---

# QuestService

> **Layer:** Server Service | **Source:** `src/server/services/QuestService.luau` | **LOC:** 97 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[GadgetConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[DockService]]
- [[SabotageService]]
- [[SalvageService]]

## Remotes Fired

- *None*

## Remotes Handled

- [[ClaimQuest]] (`OnServerEvent`)

## Public API

- `QuestService.recordProgress()`
- `QuestService.recordAlarmSurvivedAll()`
- `QuestService.init()`

