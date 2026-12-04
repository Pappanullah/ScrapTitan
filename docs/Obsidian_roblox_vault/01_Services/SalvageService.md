---
tags: [service, server]
layer: server
status: active
source: src/server/services/SalvageService.luau
loc: 950
security_audit: true
player_removing_cleanup: true
---

# SalvageService

> **Layer:** Server Service | **Source:** `src/server/services/SalvageService.luau` | **LOC:** 950 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[ContractService]]
- [[CoopExtractionService]]
- [[CrawlerAiService]]
- [[CrewService]]
- [[OverloadPhaseService]]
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

- [[AdminTestService]]
- [[PitRailgunService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[AerialBoostState]] (`FireClient`)
- [[CutFeedback]] (`FireClient`)
- [[CutVfx]] (`FireAllClients`)
- [[DamageNumber]] (`FireClient`)
- [[TitanCollapseFinisher]] (`FireAllClients`)
- [[TitanStaggerState]] (`FireAllClients`)

## Remotes Handled

- [[CutBreakGroup]] (`OnServerEvent`)
- [[CutterOverdrive]] (`OnServerEvent`)

## Public API

- `SalvageService.getEndgameCoreBonusPercent()`
- `SalvageService.getEndgameCoreBonusMultiplier()`
- `SalvageService.resetEndgameCoreBonus()`
- `SalvageService.recordEndgameWeakpointDestroyed()`
- `SalvageService.isSynergyOverdriveActive()`
- `SalvageService.resetSynergyOverdrive()`
- `SalvageService.triggerSynergyOverdrive()`
- `SalvageService.isStaggerActive()`
- `SalvageService.damageTitanPartWithExecution()`
- `SalvageService.triggerRailgunOvercharge()`
- `SalvageService.grantAerialBoost()`
- `SalvageService.extendAerialWindow()`
- `SalvageService.init()`

