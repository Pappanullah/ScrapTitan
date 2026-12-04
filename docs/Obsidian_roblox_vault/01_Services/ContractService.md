---
tags: [service, server]
layer: server
status: active
source: src/server/services/ContractService.luau
loc: 315
security_audit: true
player_removing_cleanup: true
---

# ContractService

> **Layer:** Server Service | **Source:** `src/server/services/ContractService.luau` | **LOC:** 315 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`, `withTransferLock`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[DataService]]
- [[DockTrophyService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[WorldBuilderService]]

## Referenced By

- [[OverloadPhaseService]]
- [[SalvageService]]
- [[TitanSpawnerService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[ContractSync]] (`FireClient`)

## Remotes Handled

- [[ClaimContract]] (`OnServerEvent`)

## Public API

- `ContractService.syncPlayer()`
- `ContractService.recordCannonDestroyed()`
- `ContractService.recordOverloadVentDestroyed()`
- `ContractService.recordPartDetached()`
- `ContractService.recordAerialDetach()`
- `ContractService.init()`

