---
tags: [service, server]
layer: server
status: active
source: src/server/services/CrewService.luau
loc: 240
security_audit: true
player_removing_cleanup: true
---

# CrewService

> **Layer:** Server Service | **Source:** `src/server/services/CrewService.luau` | **LOC:** 240 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isValidFiniteNumber`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[DockService]]
- [[SalvageService]]

## Remotes Fired

- [[CrewUpdate]] (`FireClient`)
- [[SabotageFeedback]] (`FireClient`)

## Remotes Handled

- [[CrewAction]] (`OnServerEvent`)

## Public API

- `CrewService.areCrewmates()`
- `CrewService.notifyCrewDockAlarm()`
- `CrewService.recordTitanCut()`
- `CrewService.getCoopCutMultiplier()`
- `CrewService.init()`

