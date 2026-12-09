---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/TitanRigAnimator.luau
loc: 2108
---

# TitanRigAnimator

> **Layer:** Client Controller | **Source:** `src/client/controllers/TitanRigAnimator.luau` | **LOC:** 2108 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[AudioEngineController]]
- [[FeedbackController]]
- `Remotes`
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/client/init.client.luau`*

## Remotes Fired (`FireServer`)

- *None*

## Remotes Listened (`OnClientEvent`)

- [[BossTelegraphFx]] (`OnClientEvent`)
- [[CutVfx]] (`OnClientEvent`)
- [[TitanAnimEvent]] (`OnClientEvent`)
- [[TitanCollapseFinisher]] (`OnClientEvent`)
- [[TitanStaggerState]] (`OnClientEvent`)

## Public API

- `TitanRigAnimator.init()`

