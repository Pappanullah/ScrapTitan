---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/SprintController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# SprintController

TL;DR: Client-Sprint: Ausdauer (Start 100), Boost mit Kosten 35 und Cooldown 2.2 s, Shift-Taste, schaltet Exo-Trails beim Boost ein.

## Datei
`src/client/controllers/SprintController.luau` (287 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[FeedbackController]]

## Genutzt von
- [[Client_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
