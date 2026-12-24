---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/DevConsoleController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DevConsoleController

TL;DR: Entwickler-Konsole: baut sich nur, wenn der Server sagt "du bist Besitzer". Fuer alle anderen Spieler entsteht nichts (kein Fenster, kein Knopf, keine Taste).

## Datei
`src/client/controllers/DevConsoleController.luau` (90 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Kopfkommentar der Datei.

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[DevConsoleAction]] | sendet an Server |
| [[DevConsoleState]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Erwaehnt in Lune-Test(s): 28

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
