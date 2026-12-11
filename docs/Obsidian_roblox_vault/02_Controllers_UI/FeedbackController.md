---
tags: [client, controller]
layer: client
status: active
source: src/client/controllers/FeedbackController.luau
loc: 688
---

# FeedbackController

> **Layer:** Client Controller | **Source:** `src/client/controllers/FeedbackController.luau` | **LOC:** 688 | **Dashboard:** [[00_Dashboard]]

## Dependencies (`require`)

- [[AsphaltAudioAssets]]
- [[Overhaul72Config]]
- `Remotes`
- [[Sounds]]

## Referenced By

- [[BossCinematicController]]
- [[CombatVfxController]]
- [[CrateRouletteModal]]
- [[CutterController]]
- [[CutterVfxController]]
- [[GadgetController]]
- [[HoverboardController]]
- [[ParkourController]]
- [[SettingsModal]]
- [[SprintController]]
- [[TitanRigAnimator]]
- [[TutorialController]]
- [[UiTheme]]

## Remotes Fired (`FireServer`)

- *None*

## Remotes Listened (`OnClientEvent`)

- [[CoreAlarmState]] (`OnClientEvent`)
- [[CutFeedback]] (`OnClientEvent`)
- [[ServerEventBanner]] (`OnClientEvent`)
- [[SpinResult]] (`OnClientEvent`)
- [[StateSync]] (`OnClientEvent`)
- [[TitanImpact]] (`OnClientEvent`)
- [[WorldEventPulse]] (`OnClientEvent`)

## Public API

- `FeedbackController.setVolumeMultiplier()`
- `FeedbackController.getVolumeMultiplier()`
- `FeedbackController.playSfx()`
- `FeedbackController.playCatapultLaunch()`
- `FeedbackController.impactPunch()`
- `FeedbackController.playComboHitSfx()`
- `FeedbackController.playOrbPickupChime()`
- `FeedbackController.triggerHangarUpgradeFeedback()`
- `FeedbackController.playBossTelegraphSiren()`
- `FeedbackController.playCounterWindowPunch()`
- `FeedbackController.playHypeFanfare()`
- `FeedbackController.playArmorShearSfx()`
- `FeedbackController.playExtractionJackpotSfx()`
- `FeedbackController.triggerHazardDeathFeedback()`
- `FeedbackController.shake()`
- `FeedbackController.flashPart()`
- `FeedbackController.spawnCashPopup()`
- `FeedbackController.showGlobalBanner()`
- `FeedbackController.init()`

