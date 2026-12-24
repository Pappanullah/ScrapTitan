---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/MutationMasteryService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# MutationMasteryService

TL;DR: Zaehlt zerstoerte Mutationen (Verrostet bis Abyssal), ermittelt die Fuehrung und einen Bonus (max. 20 Prozent) und zeigt sie im Mutation-Codex an.

## Datei
`src/server/services/MutationMasteryService.luau` (125 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
