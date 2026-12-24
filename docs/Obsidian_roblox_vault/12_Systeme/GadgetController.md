---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/GadgetController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# GadgetController

TL;DR: Client-Steuerung der Gadgets: Tasten 1 bis 5 belegen Gadgets, der Zielpunkt kommt per Raycast aus der Bildmitte, kaufen oder benutzen per Remote, rendert Greifhaken- und Turm-Laser-VFX.

## Datei
`src/client/controllers/GadgetController.luau` (144 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[FeedbackController]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[BuyGadget]] | sendet an Server |
| [[GadgetVfx]] | empfaengt vom Server |
| [[StateSync]] | empfaengt vom Server |
| [[UseGadget]] | sendet an Server |

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
