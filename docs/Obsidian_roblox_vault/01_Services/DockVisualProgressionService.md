---
tags:
  - service
  - server
layer: server
status: active
source: src/server/services/DockVisualProgressionService.luau
loc: 1236
security_audit: true
player_removing_cleanup: true
---

# DockVisualProgressionService

> **Layer:** Server Service | **Source:** `src/server/services/DockVisualProgressionService.luau` | **LOC:** 1236 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[ContextOfferService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]

## Referenced By

- [[AdminTestService]]
- [[DockService]]

## Remotes Fired

- [[HangarHypeFx]] (`FireAllClients`)
- [[HangarUpgradeFx]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `DockVisualProgressionService.getTierForPlayer()`
- `DockVisualProgressionService.clearPlayerHangar()`
- `DockVisualProgressionService.refreshPlayerHangar()`
- `DockVisualProgressionService.triggerHypeForTest()`
- `DockVisualProgressionService.setPreviewTierForTest()`
- `DockVisualProgressionService.init()`

