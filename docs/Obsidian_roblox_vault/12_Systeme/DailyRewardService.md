---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/DailyRewardService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DailyRewardService

TL;DR: Tagesbelohnung: Claim-Limiter, Serienzaehler 1 bis 7, Bargeld mit Serien-Bonus oder Streak-Kern ins Dock (sonst in den Rucksack).

## Datei
`src/server/services/DailyRewardService.luau` (98 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[CarryService]]
- [[DataService]]
- [[DockService]]
- [[PlayerDataService]]
- [[SecurityAudit]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ClaimDailyReward]] | empfaengt vom Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
