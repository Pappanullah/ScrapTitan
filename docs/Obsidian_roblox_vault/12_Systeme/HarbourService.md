---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/HarbourService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# HarbourService

TL;DR: Spiel ohne Kampf im Schrotthafen: 3 Verstecke, Kletter-Parcours und zwei Roboter, die sagen, was noch fehlt. Gefunden wird je Server einmal gemerkt (kein Speicher-Schema).

## Datei
`src/server/services/HarbourService.luau` (213 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
