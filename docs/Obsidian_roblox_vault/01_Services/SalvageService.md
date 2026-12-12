---
tags: [service, server]
layer: server
status: active
source: src/server/services/SalvageService.luau
loc: 1476
security_audit: true
player_removing_cleanup: true
---

# SalvageService

> **Layer:** Server Service | **Source:** `src/server/services/SalvageService.luau` | **LOC:** 1476 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isWithinDistance`, `logViolation`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[BossPhaseConfig]]
- [[ContractService]]
- [[CoopExtractionService]]
- [[CrawlerAiService]]
- [[CrewService]]
- [[DuoChallengeService]]
- [[FinisherChainService]]
- [[Overhaul73Config]]
- [[OverloadPhaseService]]
- [[PlayerDataService]]
- [[QuestService]]
- [[RaidRewardService]]
- `Remotes`
- [[SecurityAudit]]
- [[TitanCannonService]]
- [[TitanConfig]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[TitanWindowService]]
- [[ToolTiers]]
- [[Upgrades]]
- [[WorldBuilderService]]
- [[WorldEventService]]
- [[ZoneGameplayService]]

## Referenced By

- [[AdminTestService]]
- [[PitRailgunService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[AerialBoostState]] (`FireClient`)
- [[ArmorShearFx]] (`FireAllClients`)
- [[CutFeedback]] (`FireClient`)
- [[CutterBeamFx]] (`FireAllClients`)
- [[CutVfx]] (`FireAllClients`)
- [[DamageNumber]] (`FireClient`)
- [[LootOrbBurst]] (`FireClient`)
- [[SquadLinkFx]] (`FireAllClients`)
- [[TitanCollapseFinisher]] (`FireAllClients`)
- [[TitanStaggerState]] (`FireAllClients`)

## Remotes Handled

- [[CutBreakGroup]] (`OnServerEvent`)
- [[CutterOverdrive]] (`OnServerEvent`)

## Public API

- `SalvageService.setOnVolatileCargoCallback()`
- `SalvageService.setOnBountyProgressCallback()`
- `SalvageService.getEndgameCoreBonusPercent()`
- `SalvageService.getEndgameCoreBonusMultiplier()`
- `SalvageService.resetEndgameCoreBonus()`
- `SalvageService.getWeakpointComboStacks()`
- `SalvageService.recordEndgameWeakpointDestroyed()`
- `SalvageService.isSynergyOverdriveActive()`
- `SalvageService.isMonumentBuffActive()`
- `SalvageService.getServerTitanKills()`
- `SalvageService.resetMonumentPrestigeBuff()`
- `SalvageService.triggerMonumentPrestigeBuff()`
- `SalvageService.recordServerTitanKill()`
- `SalvageService.resetSynergyOverdrive()`
- `SalvageService.triggerSynergyOverdrive()`
- `SalvageService.isStaggerActive()`
- `SalvageService.damageTitanPartWithExecution()`
- `SalvageService.triggerRailgunOvercharge()`
- `SalvageService.grantAerialBoost()`
- `SalvageService.extendAerialWindow()`
- `SalvageService.init()`

