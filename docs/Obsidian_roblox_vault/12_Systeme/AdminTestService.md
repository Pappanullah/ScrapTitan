---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/AdminTestService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# AdminTestService

TL;DR: Admin- und Test-Service fuer Live-QA; _isAuthorized erlaubt Studio sowie den Creator (User) und bindet viele Gameplay-Services ein.

## Datei
`src/server/services/AdminTestService.luau` (1579 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[BossRushService]]
- [[BossService]]
- [[CarryService]]
- [[CatapultService]]
- [[ContextOfferService]]
- [[CrewService]]
- [[DataService]]
- [[DevConsoleService]]
- [[DockService]]
- [[DockTrophyService]]
- [[DockVisualProgressionService]]
- [[DroneFusionService]]
- [[DuoChallengeService]]
- [[EnemyService]]
- [[ExoCutterVisualService]]
- [[ExoVisualService]]
- [[ExtractionRiskService]]
- [[FinisherChainService]]
- [[MutationMasteryService]]
- [[PlayerDataService]]
- [[RaidRewardService]]
- [[RebirthService]]
- [[SalvageService]]
- [[ServerBountyService]]
- [[TitanBossAttackService]]
- [[TitanCannonService]]
- [[TitanShieldService]]
- [[TitanSpawnerService]]
- [[TitanWindowService]]
- [[ToolVisualService]]
- [[TutorialService]]
- [[WeatherService]]
- [[WorldBuilderService]]
- [[WorldEventService]]
- [[WorldHazardBoundaryService]]
- [[WorldPerfAuditService]]

## Genutzt von
- [[Server_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ArmorShearFx]] | benutzt, Richtung nicht ermittelt |
| [[BossTelegraphFx]] | benutzt, Richtung nicht ermittelt |
| [[CatapultLandFx]] | benutzt, Richtung nicht ermittelt |
| [[CoreExtractionCelebration]] | benutzt, Richtung nicht ermittelt |
| [[CutterBeamFx]] | benutzt, Richtung nicht ermittelt |
| [[DroneFusionFx]] | benutzt, Richtung nicht ermittelt |
| [[ExtractionJackpotFx]] | benutzt, Richtung nicht ermittelt |
| [[HangarHypeFx]] | benutzt, Richtung nicht ermittelt |
| [[HangarUpgradeFx]] | benutzt, Richtung nicht ermittelt |
| [[HazardDeathFx]] | benutzt, Richtung nicht ermittelt |
| [[KoLossOffer]] | benutzt, Richtung nicht ermittelt |
| [[LootOrbBurst]] | benutzt, Richtung nicht ermittelt |
| [[RaidMvpBanner]] | benutzt, Richtung nicht ermittelt |
| [[RareDropBanner]] | benutzt, Richtung nicht ermittelt |
| [[RequestDroneFusion]] | benutzt, Richtung nicht ermittelt |
| [[ServerBountySync]] | benutzt, Richtung nicht ermittelt |
| [[SquadLinkFx]] | benutzt, Richtung nicht ermittelt |
| [[TitanCollapseFx]] | benutzt, Richtung nicht ermittelt |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: keine
- Erwaehnt in Lune-Test(s): 16, 17, 18, 19, 28

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
