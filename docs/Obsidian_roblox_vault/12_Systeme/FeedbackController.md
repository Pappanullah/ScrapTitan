---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/FeedbackController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# FeedbackController

TL;DR: Client-Feedback: SFX-Wiedergabe mit Pitch-Zufall fuer bestimmte Keys, Screen-Shake, FOV-Punch, Lautstaerke und MuteAudio-Pruefung.

## Datei
`src/client/controllers/FeedbackController.luau` (924 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PopupQueue]]

## Genutzt von
- [[AnnounceBanner]]
- [[BossCinematicController]]
- [[Client_Init]]
- [[CombatVfxController]]
- [[CutFeelController]]
- [[CutFeelV2]]
- [[CutterController]]
- [[CutterVfxController]]
- [[GadgetController]]
- [[HarbourLifeController]]
- [[HoverboardController]]
- [[LevelUpController]]
- [[ParkourController]]
- [[PlayFun]]
- [[SettingsController]]
- [[SprintController]]
- [[TitanRigAnimator]]
- [[TutorialController]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CutFeedback]] | empfaengt vom Server |
| [[ServerEventBanner]] | empfaengt vom Server |
| [[StateSync]] | empfaengt vom Server |
| [[TitanImpact]] | empfaengt vom Server |
| [[WorldEventPulse]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `LowVfxMode`, `DisableCameraShake`, `MuteAudio`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
