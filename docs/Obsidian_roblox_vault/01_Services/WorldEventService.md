---
tags: [service, server]
layer: server
status: active
source: src/server/services/WorldEventService.luau
loc: 247
security_audit: false
player_removing_cleanup: true
---

# WorldEventService

> **Layer:** Server Service | **Source:** `src/server/services/WorldEventService.luau` | **LOC:** 247 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CarryService]]
- [[MutationConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[TitanConfig]]
- [[WorldBuilderService]]
- [[WorldEventConfig]]

## Referenced By

- [[AdminTestService]]
- [[DockService]]
- [[SalvageService]]

## Remotes Fired

- [[WorldEventPulse]] (`FireAllClients`)
- [[WorldEventState]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `WorldEventService.getActiveCashMultiplier()`
- `WorldEventService.getActiveCutDamageMultiplier()`
- `WorldEventService.startEvent()`
- `WorldEventService.init()`

