---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/TitanRigAnimator.luau
loc: 1735
---

# TitanRigAnimator

> **Layer:** Client Controller | **Source:** `src/client/controllers/TitanRigAnimator.luau` | **LOC:** 1735 | **Dashboard:** [[00_Dashboard]]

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

- [[CutVfx]] (`OnClientEvent`)
- [[TitanAnimEvent]] (`OnClientEvent`)
- [[TitanCollapseFinisher]] (`OnClientEvent`)

## Public API

- `TitanRigAnimator.init()`

