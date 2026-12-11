---
tags: [service, server]
layer: server
status: active
source: src/server/services/DuoChallengeService.luau
loc: 156
security_audit: false
player_removing_cleanup: true
---

# DuoChallengeService

> **Layer:** Server Service | **Source:** `src/server/services/DuoChallengeService.luau` | **LOC:** 156 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CrewService]]
- [[Overhaul73Config]]
- [[PlayerDataService]]
- `Remotes`

## Referenced By

- [[SalvageService]]

## Remotes Fired

- [[DuoChallengeSync]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `DuoChallengeService.recordCut()`
- `DuoChallengeService.getPairProgress()`
- `DuoChallengeService.init()`

