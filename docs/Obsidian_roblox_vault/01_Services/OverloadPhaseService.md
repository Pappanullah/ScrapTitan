---
tags: [service, server]
layer: server
status: active
source: src/server/services/OverloadPhaseService.luau
loc: 548
security_audit: false
player_removing_cleanup: true
---

# OverloadPhaseService

> **Layer:** Server Service | **Source:** `src/server/services/OverloadPhaseService.luau` | **LOC:** 548 | **Dashboard:** [[00_Dashboard]]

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

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[OverloadPhaseState]] (`FireAllClients, FireClient`)
- [[TitanAnimEvent]] (`FireAllClients`)
- [[WorldEventPulse]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `OverloadPhaseService.setForcedOverload()`
- `OverloadPhaseService.isActive()`
- `OverloadPhaseService.init()`

