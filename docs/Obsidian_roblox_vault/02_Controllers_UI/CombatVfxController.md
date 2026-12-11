---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/CombatVfxController.luau
loc: 10832
---

# CombatVfxController

> **Layer:** Client Controller | **Source:** `src/client/controllers/CombatVfxController.luau` | **LOC:** 10832 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[FeedbackController]]
- `Remotes`
- [[TitanConfig]]

## Referenced By

- *Bootstrapped via `src/client/init.client.luau`*

## Remotes Fired (`FireServer`)

- *None*

## Remotes Listened (`OnClientEvent`)

- [[AerialBoostState]] (`OnClientEvent`)
- [[BossAttackTelegraph]] (`OnClientEvent`)
- [[CutVfx]] (`OnClientEvent`)
- [[DamageNumber]] (`OnClientEvent`)
- [[OverloadPhaseState]] (`OnClientEvent`)
- [[RailgunFireVfx]] (`OnClientEvent`)
- [[StateSync]] (`OnClientEvent`)
- [[TitanCollapseFinisher]] (`OnClientEvent`)
- [[TitanStaggerState]] (`OnClientEvent`)
- [[TitanStateSync]] (`OnClientEvent`)
- [[WorldEventPulse]] (`OnClientEvent`)

## Public API

- `CombatVfxController.playCoreExtractionBeam()`
- `CombatVfxController.playShieldBreak()`
- `CombatVfxController.init()`

