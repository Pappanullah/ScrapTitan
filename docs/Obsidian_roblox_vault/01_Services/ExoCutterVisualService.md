---
tags: [service, server]
layer: server
status: active
source: src/server/services/ExoCutterVisualService.luau
loc: 427
security_audit: false
player_removing_cleanup: true
---

# ExoCutterVisualService

> **Layer:** Server Service | **Source:** `src/server/services/ExoCutterVisualService.luau` | **LOC:** 427 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- `Trove`

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `ExoCutterVisualService.refreshCutter()`
- `ExoCutterVisualService.init()`

