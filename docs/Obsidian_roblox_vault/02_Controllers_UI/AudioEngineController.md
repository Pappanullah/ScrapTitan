---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/AudioEngineController.luau
loc: 2067
---

# AudioEngineController

> **Layer:** Client Controller | **Source:** `src/client/controllers/AudioEngineController.luau` | **LOC:** 2067 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[AsphaltAudioAssets]]
- [[Overhaul72Config]]
- [[Overhaul73Config]]
- `Remotes`

## Referenced By

- [[TitanRigAnimator]]

## Remotes Fired (`FireServer`)

- *None*

## Remotes Listened (`OnClientEvent`)

- [[AerialBoostState]] (`OnClientEvent`)
- [[BossAttackTelegraph]] (`OnClientEvent`)
- [[BossTelegraphFx]] (`OnClientEvent`)
- [[CoreAlarmState]] (`OnClientEvent`)
- [[CutVfx]] (`OnClientEvent`)
- [[DamageNumber]] (`OnClientEvent`)
- [[OverloadPhaseState]] (`OnClientEvent`)
- [[TitanAnimEvent]] (`OnClientEvent`)
- [[TitanCollapseFinisher]] (`OnClientEvent`)
- [[TitanImpact]] (`OnClientEvent`)
- [[WorldEventPulse]] (`OnClientEvent`)

## Public API

- `AudioEngineController.duckAmbient()`
- `AudioEngineController.getCurrentZoneLabel()`
- `AudioEngineController.pulseHaptic()`
- `AudioEngineController.playOverchargeBreach()`
- `AudioEngineController.playResonanceStagger()`
- `AudioEngineController.playSmelterPayout()`
- `AudioEngineController.playOverchargedRailgun()`
- `AudioEngineController.playStaggerExecution()`
- `AudioEngineController.playOverheatCut()`
- `AudioEngineController.playSpotlightSweep()`
- `AudioEngineController.playCoreLockOn()`
- `AudioEngineController.playRailgunCharge()`
- `AudioEngineController.playTelemetryPing()`
- `AudioEngineController.playCoreExtractionConfirm()`
- `AudioEngineController.playShieldBreak()`
- `AudioEngineController.playSynergyOverdrive()`
- `AudioEngineController.playEndgameBossSpawn()`
- `AudioEngineController.playPrestigeChime()`
- `AudioEngineController.playMagneticSurge()`
- `AudioEngineController.playVoidPullTelegraph()`
- `AudioEngineController.playSolarFlareSweepTelegraph()`
- `AudioEngineController.playEndgameCounterDisrupt()`
- `AudioEngineController.playBossRushStart()`
- `AudioEngineController.playBossRushStageEscalation()`
- `AudioEngineController.playBossRushVictory()`
- `AudioEngineController.playFinisherChainStep()`
- `AudioEngineController.playWeatherSynergyCue()`
- `AudioEngineController.init()`

