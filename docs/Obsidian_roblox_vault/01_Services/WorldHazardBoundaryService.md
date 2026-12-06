---
tags: [service, server]
layer: server
status: active
source: src/server/services/WorldHazardBoundaryService.luau
loc: 417
security_audit: false
player_removing_cleanup: true
---

# WorldHazardBoundaryService

> **Layer:** Server Service | **Source:** `src/server/services/WorldHazardBoundaryService.luau` | **LOC:** 417 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- `Remotes`

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `WorldHazardBoundaryService.isPositionInPitLavaTrench()`
- `WorldHazardBoundaryService.isBoundaryActive()`
- `WorldHazardBoundaryService.getCachedHazardCounts()`
- `WorldHazardBoundaryService.init()`

