---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/SabotageController.luau
loc: 85
---

# SabotageController

> **Layer:** Client Controller | **Source:** `src/client/controllers/SabotageController.luau` | **LOC:** 85 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- `Remotes`
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/client/init.client.luau`*

## Remotes Fired (`FireServer`)

- [[MagnetSnatch]] (`FireServer`)

## Remotes Listened (`OnClientEvent`)

- [[CoreAlarmState]] (`OnClientEvent`)

## Public API

- `SabotageController.triggerSnatch()`
- `SabotageController.init()`

