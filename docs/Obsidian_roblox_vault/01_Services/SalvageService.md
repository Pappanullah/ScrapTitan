---
tags: [service, server]
layer: server
status: active
source: src/server/services/SalvageService.luau
loc: 411
security_audit: true
player_removing_cleanup: true
---

# SalvageService

> **Layer:** Server Service | **Source:** `src/server/services/SalvageService.luau` | **LOC:** 411 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[ContractService]]
- [[CoopExtractionService]]
- [[CrawlerAiService]]
- [[CrewService]]
- [[PlayerDataService]]
- [[QuestService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[ToolTiers]]
- [[Upgrades]]
- [[WorldBuilderService]]
- [[WorldEventService]]

## Referenced By

- *Bootstrapped via `src/server/init.server.luau`*

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[AerialBoostState]] (`FireClient`)
- [[CutFeedback]] (`FireClient`)
- [[CutVfx]] (`FireAllClients`)
- [[DamageNumber]] (`FireClient`)
- [[TitanStaggerState]] (`FireAllClients`)

## Remotes Handled

- [[CutBreakGroup]] (`OnServerEvent`)
- [[CutterOverdrive]] (`OnServerEvent`)

## Public API

- `SalvageService.grantAerialBoost()`
- `SalvageService.extendAerialWindow()`
- `SalvageService.init()`

