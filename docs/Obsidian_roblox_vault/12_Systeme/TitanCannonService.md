---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TitanCannonService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanCannonService

TL;DR: Overhaul 72 Pillar 2: Dropped Titan-Cannon (15s Super-Weapon). Requiret keine Gameplay-Services (Zyklus-Gesetz); SalvageService/TitanSpawnerService rufen dieses Modul einseitig.

## Datei
`src/server/services/TitanCannonService.luau` (383 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[AdminTestService]]
- [[SalvageService]]
- [[Server_Init]]
- [[TitanSpawnerService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |
| [[TitanCannonState]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
