---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/SalvageService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# SalvageService

TL;DR: Zentraler Bergungs- und Schneid-Service: Cut-Limiter, Overdrive, Stagger und Execution, Synergie, Monument-Buff und Titan-Kill-Zaehler (nur Kopf gelesen).

## Datei
`src/server/services/SalvageService.luau` (1525 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[BossService]]
- [[CoopExtractionService]]
- [[CrewService]]
- [[CutRulesService]]
- [[DuoChallengeService]]
- [[EnemyService]]
- [[FinisherChainService]]
- [[HarbourCrabService]]
- [[PlayerDataService]]
- [[QuestService]]
- [[RaidRewardService]]
- [[ScrapSprinterService]]
- [[SecurityAudit]]
- [[TitanCannonService]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[TitanWindowService]]
- [[WorldBuilderService]]
- [[WorldEventService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |
| [[AerialBoostState]] | sendet an Client |
| [[ArmorShearFx]] | sendet an alle Clients |
| [[CutBreakGroup]] | empfaengt vom Client |
| [[CutFeedback]] | sendet an Client |
| [[CutV2State]] | sendet an Client |
| [[CutVfx]] | sendet an alle Clients |
| [[CutterBeamFx]] | sendet an alle Clients |
| [[CutterOverdrive]] | empfaengt vom Client |
| [[DamageNumber]] | sendet an Client |
| [[LootOrbBurst]] | sendet an Client |
| [[SquadLinkFx]] | sendet an alle Clients |
| [[TitanCollapseFinisher]] | sendet an alle Clients |
| [[TitanStaggerState]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `createLimiter`, `isAlive`, `isWithinDistance`, `logViolation`, `PlayerRemoving`
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 17, 19, 31, 32

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
