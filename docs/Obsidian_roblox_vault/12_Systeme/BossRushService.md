---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/BossRushService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BossRushService

TL;DR: Steuert den Boss-Rush-Modus mit den Zustaenden Idle, Active und Victory, Stufen mit Titan-Klassen MK3 bis MK5, Countdown und Bonus-Attributen im Workspace (Cash-Bonus, Salvage-Speed).

## Datei
`src/server/services/BossRushService.luau` (308 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[LeaderboardService]]
- [[PlayerDataService]]
- [[TitanSpawnerService]]
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
