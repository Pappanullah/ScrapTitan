---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TitanShieldService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanShieldService

TL;DR: Verwaltet drei Schild-Pylonen (Radius 44, je 120 HP) um den Titan, Schild-Break fuer 6 s, Belohnungen fuer Cash und XP bei Zerstoerung.

## Datei
`src/server/services/TitanShieldService.luau` (540 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
- [[SalvageService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 16

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
