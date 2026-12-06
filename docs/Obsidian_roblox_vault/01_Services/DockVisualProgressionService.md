---
tags: [service, server]
layer: server
status: active
source: src/server/services/DockVisualProgressionService.luau
loc: 930
security_audit: false
player_removing_cleanup: true
---

# DockVisualProgressionService

> **Layer:** Server Service | **Source:** `src/server/services/DockVisualProgressionService.luau` | **LOC:** 930 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- `Remotes`
- [[TitanConfig]]

## Referenced By

- [[AdminTestService]]
- [[DockService]]

## Remotes Fired

- [[HangarUpgradeFx]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `DockVisualProgressionService.getTierForPlayer()`
- `DockVisualProgressionService.clearPlayerHangar()`
- `DockVisualProgressionService.refreshPlayerHangar()`
- `DockVisualProgressionService.setPreviewTierForTest()`
- `DockVisualProgressionService.init()`

