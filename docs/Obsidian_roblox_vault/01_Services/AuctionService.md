---
tags: [service, server]
layer: server
status: active
source: src/server/services/AuctionService.luau
loc: 207
security_audit: true
player_removing_cleanup: true
---

# AuctionService

> **Layer:** Server Service | **Source:** `src/server/services/AuctionService.luau` | **LOC:** 207 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[CarryService]]
- [[DataService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[AuctionUpdate]] (`FireAllClients`)

## Remotes Handled

- [[AuctionBid]] (`OnServerEvent`)

## Public API

- `AuctionService.startAuction()`
- `AuctionService.init()`

