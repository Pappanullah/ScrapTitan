---
tags: [service, server]
layer: server
status: active
source: src/server/services/WorldPerfAuditService.luau
loc: 135
security_audit: false
player_removing_cleanup: false
---

# WorldPerfAuditService

> **Layer:** Server Service | **Source:** `src/server/services/WorldPerfAuditService.luau` | **LOC:** 135 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[Overhaul72Config]]
- [[Overhaul73Config]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `WorldPerfAuditService.measure()`
- `WorldPerfAuditService.run()`
- `WorldPerfAuditService.init()`

