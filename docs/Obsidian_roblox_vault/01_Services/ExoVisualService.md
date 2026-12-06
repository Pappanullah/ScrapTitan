---
tags: [service, server]
layer: server
status: active
source: src/server/services/ExoVisualService.luau
loc: 575
security_audit: false
player_removing_cleanup: true
---

# ExoVisualService

> **Layer:** Server Service | **Source:** `src/server/services/ExoVisualService.luau` | **LOC:** 575 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `ExoVisualService.getExoTier()`
- `ExoVisualService.refreshPlayerExo()`
- `ExoVisualService.setPreviewExoTierForTest()`
- `ExoVisualService.init()`

