---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/CarryService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CarryService

TL;DR: erst fallen sehen, dann zieht der Magnet; selbst verlorene Teile bleiben laenger liegen

## Datei
`src/server/services/CarryService.luau` (838 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[PlayerDataService]]

## Genutzt von
- [[AdminTestService]]
- [[BossService]]
- [[CompanionDroneService]]
- [[CraftingService]]
- [[DailyRewardService]]
- [[DevConsoleService]]
- [[DockDefenseService]]
- [[DockService]]
- [[EnemyService]]
- [[FoundryService]]
- [[GadgetService]]
- [[GearService]]
- [[HarbourCrabService]]
- [[HoverboardService]]
- [[MagnetService]]
- [[PetService]]
- [[RelicService]]
- [[ScrapRainService]]
- [[ScrapSprinterService]]
- [[SeasonPassService]]
- [[Server_Init]]
- [[TitanSpawnerService]]
- [[TradeService]]
- [[UpgradeService]]
- [[WorldBuilderService]]
- und 2 weitere

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[CoreExtractionCelebration]] | sendet an alle Clients |
| [[DropScrap]] | empfaengt vom Client |
| [[HoverboardState]] | sendet an Client |
| [[RareDropBanner]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
