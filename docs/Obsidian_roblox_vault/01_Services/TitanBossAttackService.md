---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanBossAttackService.luau
loc: 636
security_audit: false
player_removing_cleanup: false
---

# TitanBossAttackService

> **Layer:** Server Service | **Source:** `src/server/services/TitanBossAttackService.luau` | **LOC:** 636 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[BossPhaseConfig]]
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

- `TitanBossAttackService.getCurrentPhaseIndex()`
- `TitanBossAttackService.simulatePhaseTransitionForTest()`
- `TitanBossAttackService.triggerAttackForTest()`
- `TitanBossAttackService.triggerEndgameAttackForTest()`
- `TitanBossAttackService.triggerCounterDisrupt()`
- `TitanBossAttackService.resetEndgameAttackState()`
- `TitanBossAttackService.init()`

