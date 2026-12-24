---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TitanBossAttackService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanBossAttackService

TL;DR: Steuert Titan-Boss-Angriffe (SeismicSlam, SlagMortar, MagnetPulse, LaserSweep, Endgame-Angriffe) mit Telegraph-Phase und Sprung-Toleranz; sanftere Werte fuer die ersten Titan-Stufen.

## Datei
`src/server/services/TitanBossAttackService.luau` (705 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]
- [[TitanSpawnerService]]
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
- [[DevConsoleService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients, sendet an Client |
| [[BossAttackTelegraph]] | sendet an alle Clients |
| [[BossTelegraphFx]] | sendet an alle Clients |
| [[TitanAnimEvent]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 16

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
