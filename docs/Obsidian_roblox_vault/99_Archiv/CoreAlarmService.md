---
tags: [service, server]
layer: server
status: active
source: src/server/services/CoreAlarmService.luau
loc: 120
security_audit: false
player_removing_cleanup: false
---

# CoreAlarmService

> **Layer:** Server Service | **Source:** `src/server/services/CoreAlarmService.luau` | **LOC:** 120 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- [[PlayerDataService]]
- `Remotes`

## Referenced By

- [[DockService]]
- [[TitanSpawnerService]]

## Remotes Fired

- [[CoreAlarmState]] (`FireAllClients, FireClient`)

## Remotes Handled

- *None*

## Public API

- `CoreAlarmService.setOnAlarmChanged()`
- `CoreAlarmService.isAlarmActive()`
- `CoreAlarmService.refreshCoreCarriers()`
- `CoreAlarmService.startAlarm()`
- `CoreAlarmService.stopAlarm()`
- `CoreAlarmService.init()`

