---
tags: [service, server]
layer: server
status: active
source: src/server/services/NpcHubService.luau
loc: 508
security_audit: true
player_removing_cleanup: true
---

# NpcHubService

> **Layer:** Server Service | **Source:** `src/server/services/NpcHubService.luau` | **LOC:** 508 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[OpenHubStation]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `NpcHubService.init()`

