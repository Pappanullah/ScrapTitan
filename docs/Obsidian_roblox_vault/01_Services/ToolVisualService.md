---
tags: [service, server]
layer: server
status: active
source: src/server/services/ToolVisualService.luau
loc: 222
security_audit: false
player_removing_cleanup: false
---

# ToolVisualService

> **Layer:** Server Service | **Source:** `src/server/services/ToolVisualService.luau` | **LOC:** 222 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- [[ToolTiers]]

## Referenced By

- [[AdminTestService]]
- [[UpgradeService]]
- [[WorldBuilderService]]

## Remotes Fired

- *None*

## Remotes Handled

- *None*

## Public API

- `ToolVisualService.refreshTool()`
- `ToolVisualService.init()`

