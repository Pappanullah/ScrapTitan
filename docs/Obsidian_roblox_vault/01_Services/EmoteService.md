---
tags: [service, server]
layer: server
status: active
source: src/server/services/EmoteService.luau
loc: 75
security_audit: true
player_removing_cleanup: true
---

# EmoteService

> **Layer:** Server Service | **Source:** `src/server/services/EmoteService.luau` | **LOC:** 75 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[DailyRewardConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[PlayEmote]] (`FireAllClients`)

## Remotes Handled

- [[PlayEmote]] (`OnServerEvent`)

## Public API

- `EmoteService.init()`

