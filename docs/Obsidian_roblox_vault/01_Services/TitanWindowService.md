---
tags: [service, server]
layer: server
status: active
source: src/server/services/TitanWindowService.luau
loc: 101
security_audit: false
player_removing_cleanup: false
---

# TitanWindowService

> **Layer:** Server Service | **Source:** `src/server/services/TitanWindowService.luau` | **LOC:** 101 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[Overhaul74Config]]
- `Remotes`

## Referenced By

- [[AdminTestService]]
- [[DuoChallengeService]]
- [[SalvageService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `TitanWindowService.isActive()`
- `TitanWindowService.getCutMult()`
- `TitanWindowService.getDuoRewardMult()`
- `TitanWindowService.forceStartForTest()`
- `TitanWindowService.forceEndForTest()`
- `TitanWindowService.init()`

