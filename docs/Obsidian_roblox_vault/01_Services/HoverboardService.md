---
tags: [service, server]
layer: server
status: active
source: src/server/services/HoverboardService.luau
loc: 154
security_audit: true
player_removing_cleanup: true
---

# HoverboardService

> **Layer:** Server Service | **Source:** `src/server/services/HoverboardService.luau` | **LOC:** 154 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[CarryService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[HoverboardState]] (`FireClient`)

## Remotes Handled

- [[ToggleHoverboard]] (`OnServerEvent`)

## Public API

- `HoverboardService.init()`

