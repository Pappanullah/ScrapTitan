---
tags: [service, server]
layer: server
status: active
source: src/server/services/RelicService.luau
loc: 137
security_audit: true
player_removing_cleanup: true
---

# RelicService

> **Layer:** Server Service | **Source:** `src/server/services/RelicService.luau` | **LOC:** 137 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[CarryService]]
- [[DataService]]
- [[PlayerDataService]]
- [[RelicConfig]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- [[CraftRelic]] (`OnServerEvent`)
- [[EquipRelic]] (`OnServerEvent`)

## Public API

- `RelicService.init()`

