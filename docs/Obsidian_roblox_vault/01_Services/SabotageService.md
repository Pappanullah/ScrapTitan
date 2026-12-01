---
tags: [service, server]
layer: server
status: active
source: src/server/services/SabotageService.luau
loc: 169
security_audit: true
player_removing_cleanup: true
---

# SabotageService

> **Layer:** Server Service | **Source:** `src/server/services/SabotageService.luau` | **LOC:** 169 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isValidFiniteNumber`, `logViolation`, `withTransferLock`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[BountyService]]
- [[CarryService]]
- [[PlayerDataService]]
- [[QuestService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[MagnetBeamVfx]] (`FireAllClients`)
- [[SabotageFeedback]] (`FireClient`)

## Remotes Handled

- [[MagnetSnatch]] (`OnServerEvent`)

## Public API

- `SabotageService.init()`

