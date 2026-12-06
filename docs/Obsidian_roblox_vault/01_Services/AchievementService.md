---
tags: [service, server]
layer: server
status: active
source: src/server/services/AchievementService.luau
loc: 257
security_audit: true
player_removing_cleanup: true
---

# AchievementService

> **Layer:** Server Service | **Source:** `src/server/services/AchievementService.luau` | **LOC:** 257 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AchievementConfig]]
- [[DataService]]
- [[PlayerDataService]]
- `Remotes`
- [[SeasonPassConfig]]
- [[SecurityAudit]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- [[EquipTitle]] (`OnServerEvent`)

## Public API

- `AchievementService.applyTitleTag()`
- `AchievementService.init()`

