---
tags: [service, server]
layer: server
status: active
source: src/server/services/CrewService.luau
loc: 281
security_audit: true
player_removing_cleanup: true
---

# CrewService

> **Layer:** Server Service | **Source:** `src/server/services/CrewService.luau` | **LOC:** 281 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isValidFiniteNumber`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CoopEventConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[AdminTestService]]
- [[DockService]]
- [[DuoChallengeService]]
- [[SalvageService]]

## Remotes Fired

- [[CrewUpdate]] (`FireClient`)
- [[SabotageFeedback]] (`FireClient`)

## Remotes Handled

- [[CrewAction]] (`OnServerEvent`)

## Public API

- `CrewService.getSquadSynergyMultiplier()`
- `CrewService.areCrewmates()`
- `CrewService.notifyCrewDockAlarm()`
- `CrewService.recordTitanCut()`
- `CrewService.getCoopCutMultiplier()`
- `CrewService.init()`

