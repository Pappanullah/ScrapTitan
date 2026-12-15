---
tags: [service, server]
layer: server
status: active
source: src/server/services/FlashDealService.luau
loc: 188
security_audit: false
player_removing_cleanup: true
---

# FlashDealService

> **Layer:** Server Service | **Source:** `src/server/services/FlashDealService.luau` | **LOC:** 188 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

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

- `FlashDealService.rotateFlashDealForTest()`
- `FlashDealService.resetFlashDealState()`
- `FlashDealService.init()`

