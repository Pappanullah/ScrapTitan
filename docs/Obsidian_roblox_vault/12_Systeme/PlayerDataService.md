---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/PlayerDataService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# PlayerDataService

TL;DR: Verwaltet die Spieler-Sitzungen (Typ PlayerSession mit Bargeld, Rucksack, Upgrades, Dock-Index, Schilden, Combo) und laedt die Profile ueber DataService.

## Datei
`src/server/services/PlayerDataService.luau` (640 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[AnalyticsService]]
- [[DataService]]
- [[QuestRotation]]

## Genutzt von
- [[AchievementService]]
- [[AdminTestService]]
- [[AirshipDropService]]
- [[BadgeAwardService]]
- [[BonusCoinService]]
- [[BoostService]]
- [[BossRushService]]
- [[BossService]]
- [[BountyService]]
- [[CarryService]]
- [[CatapultService]]
- [[CompanionDroneService]]
- [[ContextOfferService]]
- [[CoreCarrierService]]
- [[CraftingService]]
- [[CrewService]]
- [[DailyRewardService]]
- [[DevConsoleService]]
- [[DockDefenseService]]
- [[DockService]]
- [[DockSkinService]]
- [[DockTrophyService]]
- [[DockVisualProgressionService]]
- [[DroneFusionService]]
- [[DuoChallengeService]]
- und 43 weitere

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[SeasonLevelUp]] | sendet an Client |
| [[StateSync]] | sendet an Client |
| [[Toast]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
