---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/AudioEngineController.luau
loc: 1016
---

# AudioEngineController

> **Layer:** Client Controller | **Source:** `src/client/controllers/AudioEngineController.luau` | **LOC:** 1016 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- `Remotes`

## Referenced By

- [[TitanRigAnimator]]

## Remotes Fired (`FireServer`)

- *None*

## Remotes Listened (`OnClientEvent`)

- [[AerialBoostState]] (`OnClientEvent`)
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
- `AudioEngineController.playOverchargeBreach()`
- `AudioEngineController.playResonanceStagger()`
- `AudioEngineController.playSmelterPayout()`
- `AudioEngineController.init()`

