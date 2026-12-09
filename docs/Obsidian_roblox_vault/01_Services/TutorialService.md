---
tags: [service, server]
layer: server
status: active
source: src/server/services/TutorialService.luau
loc: 96
security_audit: true
player_removing_cleanup: true
---

# TutorialService

> **Layer:** Server Service | **Source:** `src/server/services/TutorialService.luau` | **LOC:** 96 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[OnboardingConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[AdminTestService]]
- [[UpgradeService]]

## Remotes Fired

- [[TutorialComplete]] (`FireClient`)

## Remotes Handled

- [[SkipTutorial]] (`OnServerEvent`)

## Public API

- `TutorialService.syncStepAttributes()`
- `TutorialService.simulateForTest()`
- `TutorialService.checkCompletionReward()`
- `TutorialService.init()`

