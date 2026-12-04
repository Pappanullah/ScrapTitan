---
tags: [service, server]
layer: server
status: active
source: src/server/services/OverloadPhaseService.luau
loc: 608
security_audit: false
player_removing_cleanup: true
---

# OverloadPhaseService

> **Layer:** Server Service | **Source:** `src/server/services/OverloadPhaseService.luau` | **LOC:** 608 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[CarryService]]
- [[ContractService]]
- [[MutationConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[TitanConfig]]
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]
- [[SalvageService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[AerialBoostState]] (`FireClient`)
- [[OverloadPhaseState]] (`FireAllClients, FireClient`)
- [[TitanAnimEvent]] (`FireAllClients`)
- [[WorldEventPulse]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `OverloadPhaseService.setForcedOverload()`
- `OverloadPhaseService.isActive()`
- `OverloadPhaseService.init()`

