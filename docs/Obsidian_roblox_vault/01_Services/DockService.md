---
tags: [service, server]
layer: server
status: active
source: src/server/services/DockService.luau
loc: 1066
security_audit: true
player_removing_cleanup: true
---

# DockService

> **Layer:** Server Service | **Source:** `src/server/services/DockService.luau` | **LOC:** 1066 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Active (`withTransferLock`)
- **PlayerRemoving Cleanup:** Yes (`Players.PlayerRemoving` connected)

## Dependencies (`require`)

- [[AnalyticsService]]
- [[AssetRegistry]]
- [[CarryService]]
- [[CoreAlarmService]]
- [[CrewService]]
- [[DockTrophyService]]
- [[MutationConfig]]
- [[PlayerDataService]]
- [[QuestService]]
- `RateLimiter`
- `Remotes`
- [[SecurityAudit]]
- [[TitanConfig]]
- [[WorldBuilderService]]
- [[WorldEventService]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[SabotageFeedback]] (`FireClient`)
- [[WorldEventPulse]] (`FireClient`)

## Remotes Handled

- [[ToggleDockShield]] (`OnServerEvent`)

## Public API

- `DockService.refreshBonusSocket()`
- `DockService.refreshDockShieldVisual()`
- `DockService.triggerKoShieldOutage()`
- `DockService.init()`

