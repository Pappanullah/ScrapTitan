---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/HoverboardController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# HoverboardController

TL;DR: Taste V sendet ToggleHoverboard an den Server, der Remote HoverboardState aendert das FOV (76 oder 70) per Tween und spielt den Jetpack-Sound.

## Datei
`src/client/controllers/HoverboardController.luau` (58 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[FeedbackController]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[HoverboardState]] | empfaengt vom Server |
| [[ToggleHoverboard]] | sendet an Server |

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
