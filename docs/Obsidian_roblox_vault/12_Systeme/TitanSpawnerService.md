---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/TitanSpawnerService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# TitanSpawnerService

TL;DR: Kopf laedt TitanVisuals, Coop- und Mutations-Config und definiert vier Titan-Mutatoren (HOCHDRUCK, GEPANZERT, UEBERLADEN, GOLDRAUSCH) mit Geld- und Glueck-Boni; Rest ab Zeile 81 nicht gelesen.

## Datei
`src/server/services/TitanSpawnerService.luau` (2004 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[CarryService]]
- [[CoopExtractionService]]
- [[PlayerDataService]]
- [[QuestService]]
- [[RaidRewardService]]
- [[TeamGoalService]]
- [[TitanCannonService]]
- [[TitanVisuals]]
- [[WorldBuilderService]]

## Genutzt von
- [[AdminTestService]]
- [[BossRushService]]
- [[DevConsoleService]]
- [[SalvageService]]
- [[Server_Init]]
- [[TitanBossAttackService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an alle Clients |
| [[BossIntroEvent]] | sendet an alle Clients |
| [[CannonStateSync]] | sendet an alle Clients |
| [[PartBurst]] | sendet an alle Clients |
| [[TitanAnimEvent]] | sendet an alle Clients |
| [[TitanCollapseFinisher]] | sendet an alle Clients |
| [[TitanCollapseFx]] | sendet an alle Clients |
| [[TitanImpact]] | sendet an alle Clients |
| [[TitanMutatorSync]] | sendet an alle Clients, sendet an Client |
| [[TitanStateSync]] | sendet an alle Clients |
| [[WorldEventPulse]] | sendet an alle Clients |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 18

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
