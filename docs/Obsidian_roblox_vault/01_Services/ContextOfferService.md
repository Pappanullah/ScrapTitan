---
tags: [service, server]
layer: server
status: active
source: src/server/services/ContextOfferService.luau
loc: 192
security_audit: false
player_removing_cleanup: true
---

# ContextOfferService

> **Layer:** Server Service | **Source:** `src/server/services/ContextOfferService.luau` | **LOC:** 192 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[Monetization]]
- [[Overhaul73Config]]
- [[PlayerDataService]]
- `Remotes`
- [[Upgrades]]

## Referenced By

- [[AdminTestService]]
- [[DockVisualProgressionService]]
- [[ExtractionRiskService]]

## Remotes Fired

- [[ContextOffer]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `ContextOfferService.tryReserve()`
- `ContextOfferService.offerTierUp()`
- `ContextOfferService.hasPassDef()`
- `ContextOfferService.getDebugCounts()`
- `ContextOfferService.resetForTest()`
- `ContextOfferService.init()`

