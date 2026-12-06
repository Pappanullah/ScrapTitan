---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanBossAttackService.luau
loc: 565
security_audit: false
player_removing_cleanup: false
---

# TitanBossAttackService

> **Layer:** Server Service | **Source:** `src/server/services/TitanBossAttackService.luau` | **LOC:** 565 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- `Remotes`
- [[TitanConfig]]
- [[TitanSpawnerService]]
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[BossAttackTelegraph]] (`FireAllClients`)
- [[BossTelegraphFx]] (`FireAllClients`)
- [[TitanAnimEvent]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `TitanBossAttackService.triggerAttackForTest()`
- `TitanBossAttackService.triggerEndgameAttackForTest()`
- `TitanBossAttackService.triggerCounterDisrupt()`
- `TitanBossAttackService.resetEndgameAttackState()`
- `TitanBossAttackService.init()`

