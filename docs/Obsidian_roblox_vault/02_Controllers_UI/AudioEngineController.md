---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/AudioEngineController.luau
loc: 827
---

# AudioEngineController

> **Layer:** Client Controller | **Source:** `src/client/controllers/AudioEngineController.luau` | **LOC:** 827 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- `Remotes`

## Referenced By

- [[TitanRigAnimator]]

## Remotes Fired (`FireServer`)

- *None*

## Remotes Listened (`OnClientEvent`)

- [[CoreAlarmState]] (`OnClientEvent`)
- [[CutVfx]] (`OnClientEvent`)
- [[DamageNumber]] (`OnClientEvent`)
- [[OverloadPhaseState]] (`OnClientEvent`)
- [[TitanAnimEvent]] (`OnClientEvent`)
- [[TitanCollapseFinisher]] (`OnClientEvent`)
- [[TitanImpact]] (`OnClientEvent`)
- [[WorldEventPulse]] (`OnClientEvent`)

## Public API

- `AudioEngineController.getCurrentZoneLabel()`
- `AudioEngineController.pulseHaptic()`
- `AudioEngineController.init()`

