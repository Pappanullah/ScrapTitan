---
tags: [service, server]
layer: server
status: active
source: src/server/services/PitRailgunService.luau
loc: 541
security_audit: true
player_removing_cleanup: true
---

# PitRailgunService

> **Layer:** Server Service | **Source:** `src/server/services/PitRailgunService.luau` | **LOC:** 541 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[PlayerDataService]]
- `Remotes`
- [[SalvageService]]
- [[SecurityAudit]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[WorldBuilderService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[DamageNumber]] (`FireClient`)
- [[RailgunFireVfx]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `PitRailgunService.init()`

