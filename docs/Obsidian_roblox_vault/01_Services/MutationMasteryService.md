---
tags: [service, server]
layer: server
status: active
source: src/server/services/MutationMasteryService.luau
loc: 126
security_audit: false
player_removing_cleanup: false
---

# MutationMasteryService

> **Layer:** Server Service | **Source:** `src/server/services/MutationMasteryService.luau` | **LOC:** 126 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[PlayerDataService]]
- `Remotes`
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `MutationMasteryService.recordMutationDestroyed()`
- `MutationMasteryService.recordMutationMasteryForTest()`
- `MutationMasteryService.resetMutationMasteryState()`
- `MutationMasteryService.getBonusMultiplier()`
- `MutationMasteryService.getSummary()`
- `MutationMasteryService.init()`

