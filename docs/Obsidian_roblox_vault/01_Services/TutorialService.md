---
tags: [service, server]
layer: server
status: active
source: src/server/services/TutorialService.luau
loc: 60
security_audit: true
player_removing_cleanup: true
---

# TutorialService

> **Layer:** Server Service | **Source:** `src/server/services/TutorialService.luau` | **LOC:** 60 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[UpgradeService]]

## Remotes Fired

- [[TutorialComplete]] (`FireClient`)

## Remotes Handled

- [[SkipTutorial]] (`OnServerEvent`)

## Public API

- `TutorialService.checkCompletionReward()`
- `TutorialService.init()`

