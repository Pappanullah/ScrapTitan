---
tags: [service, server]
layer: server
status: active
source: src/server/services/AnomalyService.luau
loc: 264
security_audit: false
player_removing_cleanup: true
---

# AnomalyService

> **Layer:** Server Service | **Source:** `src/server/services/AnomalyService.luau` | **LOC:** 264 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CarryService]]
- [[PlayerDataService]]
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `AnomalyService.startPatrol()`
- `AnomalyService.stopPatrol()`
- `AnomalyService.init()`

