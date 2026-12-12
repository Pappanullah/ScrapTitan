---
tags: [service, server]
layer: server
status: active
source: src/server/services/DuoChallengeService.luau
loc: 222
security_audit: true
player_removing_cleanup: true
---

# DuoChallengeService

> **Layer:** Server Service | **Source:** `src/server/services/DuoChallengeService.luau` | **LOC:** 222 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`isAlive`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CrewService]]
- [[Overhaul73Config]]
- [[Overhaul74Config]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanWindowService]]

## Referenced By

- [[AdminTestService]]
- [[ExtractionRiskService]]
- [[SalvageService]]

## Remotes Fired

- [[ActionFeed]] (`FireClient`)
- [[DuoChallengeSync]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `DuoChallengeService.recordKo()`
- `DuoChallengeService.recordCut()`
- `DuoChallengeService.getPairProgress()`
- `DuoChallengeService.getDebugCounts()`
- `DuoChallengeService.init()`

