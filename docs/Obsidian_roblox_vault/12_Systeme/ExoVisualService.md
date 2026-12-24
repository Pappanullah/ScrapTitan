---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ExoVisualService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ExoVisualService

TL;DR: Zeigt Exo-Rucksack-Packs am Charakter (vier Stufen mit Namen), angeheftet am Torso per WeldConstraint, Teile Massless und CanQuery=false.

## Datei
`src/server/services/ExoVisualService.luau` (574 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
