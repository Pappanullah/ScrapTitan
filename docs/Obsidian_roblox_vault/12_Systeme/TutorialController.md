---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/TutorialController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TutorialController

TL;DR: Client-Tutorial: Banner mit Schritttext, Beam und Zielmarke ZIEL (BillboardGui) fuer den aktuellen Schritt; nutzt GoalArrows und FeedbackController.

## Datei
`src/client/controllers/TutorialController.luau` (603 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[FeedbackController]]
- [[GoalArrows]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[SkipTutorial]] | sendet an Server |
| [[StateSync]] | empfaengt vom Server |
| [[TutorialComplete]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
