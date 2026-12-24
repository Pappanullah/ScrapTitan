---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/CoopExtractionService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CoopExtractionService

TL;DR: Koop-Synergie am Titan-Pit: zaehlt Spieler im Radius 34, ab 2 Spielern gibt es Multiplikator und Glueck-Bonus, der Status geht per Remote CoopSynergyState an die Clients.

## Datei
`src/server/services/CoopExtractionService.luau` (135 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[SecurityAudit]]

## Genutzt von
- [[SalvageService]]
- [[Server_Init]]
- [[TitanSpawnerService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |
| [[CoopSynergyState]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `isAlive`, `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
