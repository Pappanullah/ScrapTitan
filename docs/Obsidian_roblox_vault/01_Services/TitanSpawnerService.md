---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanSpawnerService.luau
loc: 1584
security_audit: false
player_removing_cleanup: false
---

# TitanSpawnerService

> **Layer:** Server Service | **Source:** `src/server/services/TitanSpawnerService.luau` | **LOC:** 1584 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AssetRegistry]]
- [[CarryService]]
- [[ContractService]]
- [[CoopExtractionService]]
- [[CoreAlarmService]]
- [[MutationConfig]]
- [[PlayerDataService]]
- [[RaidRewardService]]
- `Remotes`
- [[TitanConfig]]
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]
- [[BossRushService]]
- [[PitRailgunService]]
- [[SalvageService]]
- [[TitanBossAttackService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[BossIntroEvent]] (`FireAllClients`)
- [[CannonStateSync]] (`FireAllClients`)
- [[TitanAnimEvent]] (`FireAllClients`)
- [[TitanCollapseFinisher]] (`FireAllClients`)
- [[TitanCollapseFx]] (`FireAllClients`)
- [[TitanImpact]] (`FireAllClients`)
- [[TitanMutatorSync]] (`FireAllClients, FireClient`)
- [[TitanStateSync]] (`FireAllClients`)
- [[WorldEventPulse]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `TitanSpawnerService.setOnTitanRespawnHandler()`
- `TitanSpawnerService.getTelemetrySnapshot()`
- `TitanSpawnerService.refreshStatusPylons()`
- `TitanSpawnerService.getAliveCannonCount()`
- `TitanSpawnerService.getCannonPositions()`
- `TitanSpawnerService.spawnTitan()`
- `TitanSpawnerService.getAnyActiveTargetPart()`
- `TitanSpawnerService.damagePart()`
- `TitanSpawnerService.init()`

