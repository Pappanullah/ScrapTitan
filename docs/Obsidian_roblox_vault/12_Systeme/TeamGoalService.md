---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TeamGoalService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TeamGoalService

TL;DR: Server-Ziel: Alle schneiden gemeinsam Titan-Teile ab. Ist die Tafel voll, gibt es Goldregen und Geld fuer jeden auf dem Server.

## Datei
`src/server/services/TeamGoalService.luau` (148 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[ScrapRainService]]

## Genutzt von
- [[Server_Init]]
- [[TitanSpawnerService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
