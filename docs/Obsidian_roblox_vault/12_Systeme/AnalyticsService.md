---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/AnalyticsService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# AnalyticsService

TL;DR: Overhaul 72: Freundschafts-Cache pro Paar (IsFriendsWith nur 1x je Paar/Session) + Join-Ankuendigung 1x je Paar

## Datei
`src/server/services/AnalyticsService.luau` (360 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Kopfkommentar der Datei.

## Abhaengigkeiten (require)
- [[DataService]]

## Genutzt von
- [[BoostService]]
- [[CraftingService]]
- [[DailyRewardService]]
- [[DevConsoleService]]
- [[DockDefenseService]]
- [[DockService]]
- [[DockSkinService]]
- [[GadgetService]]
- [[MonetizationService]]
- [[PlayerDataService]]
- [[PlaytimeGiftService]]
- [[QuestService]]
- [[RelicService]]
- [[SalvageService]]
- [[ScrapSprinterService]]
- [[SeasonPassService]]
- [[Server_Init]]
- [[SupplyDropService]]
- [[TutorialService]]
- [[UpgradeService]]
- [[WorldBuilderService]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[ActionFeed]] | sendet an Client |
| [[FriendCoopBonusSync]] | sendet an Client |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
