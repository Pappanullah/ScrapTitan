---
tags: [service, server]
layer: server
status: active
source: src/server/services/CoopExtractionService.luau
loc: 128
security_audit: true
player_removing_cleanup: true
---

# CoopExtractionService

> **Layer:** Server Service | **Source:** `src/server/services/CoopExtractionService.luau` | **LOC:** 128 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`isAlive`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]

## Referenced By

- [[SalvageService]]
- [[TitanSpawnerService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[CoopSynergyState]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `CoopExtractionService.getSynergyMultiplier()`
- `CoopExtractionService.getSynergyLuckBonus()`
- `CoopExtractionService.setOnSynergyActiveHandler()`
- `CoopExtractionService.init()`

