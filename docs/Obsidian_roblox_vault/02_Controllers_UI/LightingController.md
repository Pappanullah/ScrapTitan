---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/LightingController.luau
loc: 919
---

# LightingController

> **Layer:** Client Controller | **Source:** `src/client/controllers/LightingController.luau` | **LOC:** 919 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- `Remotes`

## Referenced By

- [[SettingsModal]]

## Remotes Fired (`FireServer`)

- *None*

## Remotes Listened (`OnClientEvent`)

- [[CoreAlarmState]] (`OnClientEvent`)
- [[OverloadPhaseState]] (`OnClientEvent`)
- [[SabotageFeedback]] (`OnClientEvent`)
- [[WeatherState]] (`OnClientEvent`)
- [[WorldEventState]] (`OnClientEvent`)

## Public API

- `LightingController.setLowGfx()`
- `LightingController.setOverloadMode()`
- `LightingController.setAlarmMode()`
- `LightingController.getCurrentZone()`
- `LightingController.init()`

