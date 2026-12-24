---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/RaidRewardService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# RaidRewardService

TL;DR: Raid-Schadensrangliste mit Bonus 35/20/10 Prozent fuer Top 3, Summary-Text als Workspace-Attribut und Meilenstein-Belohnungen fuer alle Teilnehmer.

## Datei
`src/server/services/RaidRewardService.luau` (271 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[BadgeAwardService]]
- [[PlayerDataService]]

## Genutzt von
- [[AdminTestService]]
- [[SalvageService]]
- [[Server_Init]]
- [[TitanSpawnerService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |
| [[LootOrbBurst]] | sendet an Client |
| [[RaidMvpBanner]] | sendet an alle Clients, sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 18

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
