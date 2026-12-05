---
tags: [service, server]
layer: server
status: active
source: src/server/services/FinisherChainService.luau
loc: 94
security_audit: false
player_removing_cleanup: false
---

# FinisherChainService

> **Layer:** Server Service | **Source:** `src/server/services/FinisherChainService.luau` | **LOC:** 94 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- `Remotes`
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]
- [[SalvageService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `FinisherChainService.resetFinisherChainState()`
- `FinisherChainService.getCashMultiplier()`
- `FinisherChainService.recordWeakpointBreak()`
- `FinisherChainService.registerChainHitForTest()`
- `FinisherChainService.init()`

