---
tags: [service, server]
layer: server
status: active
source: src/server/services/MonetizationService.luau
loc: 353
security_audit: true
player_removing_cleanup: true
---

# MonetizationService

> **Layer:** Server Service | **Source:** `src/server/services/MonetizationService.luau` | **LOC:** 353 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isValidFiniteNumber`, `isValidString`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[DataService]]
- [[Monetization]]
- [[Overhaul73Config]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[ServerEventBanner]] (`FireAllClients`)
- [[SpinResult]] (`FireClient`)
- [[StarterPackOffer]] (`FireClient`)

## Remotes Handled

- [[RedeemCode]] (`OnServerEvent`)
- [[RequestSpin]] (`OnServerEvent`)
- [[SetGiftTarget]] (`OnServerEvent`)

## Public API

- `MonetizationService.init()`

