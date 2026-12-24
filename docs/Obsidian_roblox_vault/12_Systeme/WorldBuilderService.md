---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/WorldBuilderService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WorldBuilderService

TL;DR: Baut die Arena-Welt (Saeure-Pegel ACID, Sprungpads, Booster-Ringe, Zipline, Terminals mit Limitern); requires CarryService (Zeile 17) und ToolVisualService (Zeile 20).

## Datei
`src/server/services/WorldBuilderService.luau` (10468 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[CarryService]]
- [[PlayerDataService]]
- [[SecurityAudit]]
- [[ToolVisualService]]

## Genutzt von
- [[AdminTestService]]
- [[BossRushService]]
- [[CompanionDroneService]]
- [[DockService]]
- [[FinisherChainService]]
- [[LeaderboardService]]
- [[MutationMasteryService]]
- [[SalvageService]]
- [[Server_Init]]
- [[TitanBossAttackService]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[WeatherService]]
- [[WorldEventService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[AerialBoostState]] | sendet an Client |
| `OpenContractBoard` (nicht in REMOTE_NAMES) | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `PlayerRemoving`
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 4, 7, 9, 11

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
