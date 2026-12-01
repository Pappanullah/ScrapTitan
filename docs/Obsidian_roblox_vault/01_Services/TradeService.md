---
tags: [service, server]
layer: server
status: active
source: src/server/services/TradeService.luau
loc: 330
security_audit: true
player_removing_cleanup: true
---

# TradeService

> **Layer:** Server Service | **Source:** `src/server/services/TradeService.luau` | **LOC:** 330 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isValidFiniteNumber`, `isValidString`, `logViolation`, `withTransferLock`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CarryService]]
- [[DataService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[TradeUpdate]] (`FireClient`)

## Remotes Handled

- [[TradeAction]] (`OnServerEvent`)

## Public API

- `TradeService.init()`

