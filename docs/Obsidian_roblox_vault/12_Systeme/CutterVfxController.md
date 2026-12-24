---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/CutterVfxController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CutterVfxController

TL;DR: Schneid-VFX: baut bei einem Schnitt Schneidstrahl, Funken und PointLight am Trefferpunkt; ist mit FeatureFlags.NEW_CUT abgeschaltet, dann uebernimmt CutFeelController.

## Datei
`src/client/controllers/CutterVfxController.luau` (237 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[FeedbackController]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CutVfx]] | empfaengt vom Server |
| [[MagnetBeamVfx]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
