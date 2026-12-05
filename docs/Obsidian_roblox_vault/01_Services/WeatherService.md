---
tags: [service, server]
layer: server
status: active
source: src/server/services/WeatherService.luau
loc: 155
security_audit: false
player_removing_cleanup: false
---

# WeatherService

> **Layer:** Server Service | **Source:** `src/server/services/WeatherService.luau` | **LOC:** 155 | **Dashboard:** [[00_Dashboard]]

## Security & Lifecycle

- **SecurityAudit:** Not directly referenced
- **PlayerRemoving Cleanup:** No direct `PlayerRemoving` hook

## Dependencies (`require`)

- `Remotes`
- [[WorldBuilderService]]

## Referenced By

- [[AdminTestService]]

## Remotes Fired

- [[ActionFeed]] (`FireAllClients`)
- [[WeatherState]] (`FireAllClients, FireClient`)

## Remotes Handled

- *None*

## Public API

- `WeatherService.setWeatherSynergyForTest()`
- `WeatherService.resetWeatherSynergyState()`
- `WeatherService.init()`

