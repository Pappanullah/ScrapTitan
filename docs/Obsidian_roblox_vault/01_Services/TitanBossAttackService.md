---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanBossAttackService.luau
loc: 221
security_audit: false
player_removing_cleanup: false
---

# TitanBossAttackService

> **Layer:** Server Service | **Source:** `src/server/services/TitanBossAttackService.luau` | **LOC:** 221 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- `Remotes`
- [[TitanConfig]]
- [[TitanSpawnerService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[BossAttackTelegraph]] (`FireAllClients`)
- [[TitanAnimEvent]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `TitanBossAttackService.init()`

