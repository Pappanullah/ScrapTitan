---
tags: [service, server]
layer: server
status: active
source: src/server/services/ExtractionRiskService.luau
loc: 656
security_audit: true
player_removing_cleanup: true
---

# ExtractionRiskService

> **Layer:** Server Service | **Source:** `src/server/services/ExtractionRiskService.luau` | **LOC:** 656 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`createLimiter`, `isAlive`, `isValidFiniteNumber`, `isWithinDistance`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AssetRegistry]]
- [[EconomyConfig]]
- [[PlayerDataService]]
- `Remotes`
- [[SecurityAudit]]
- `Trove`

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[ExtractionJackpotFx]] (`FireAllClients`)
- [[LootOrbBurst]] (`FireClient`)

## Remotes Handled

- *None*

## Public API

- `ExtractionRiskService.setOnExtractedCallback()`
- `ExtractionRiskService.addVolatileCargo()`
- `ExtractionRiskService.bankVolatileCargo()`
- `ExtractionRiskService.simulateForTest()`
- `ExtractionRiskService.init()`

