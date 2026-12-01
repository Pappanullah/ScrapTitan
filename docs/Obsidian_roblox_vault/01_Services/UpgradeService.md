---
tags: [service, server]
layer: server
status: active
source: src/server/services/UpgradeService.luau
loc: 73
security_audit: true
player_removing_cleanup: true
---

# UpgradeService

> **Layer:** Server Service | **Source:** `src/server/services/UpgradeService.luau` | **LOC:** 73 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[CarryService]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- [[ToolVisualService]]
- [[TutorialService]]
- [[Upgrades]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- *None*

## Remotes Handled

- [[BuyUpgrade]] (`OnServerEvent`)

## Public API

- `UpgradeService.init()`

