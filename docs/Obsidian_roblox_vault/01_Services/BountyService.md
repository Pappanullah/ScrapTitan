---
tags: [service, server]
layer: server
status: active
source: src/server/services/BountyService.luau
loc: 199
security_audit: false
player_removing_cleanup: true
---

# BountyService

> **Layer:** Server Service | **Source:** `src/server/services/BountyService.luau` | **LOC:** 199 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[PlayerDataService]]
- `Remotes`

## Referenced By

- [[SabotageService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)

## Remotes Handled

- *None*

## Public API

- `BountyService.claimBounty()`
- `BountyService.init()`

