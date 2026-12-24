---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/DataService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DataService

TL;DR: Speichert Spielerdaten im DataStore: Profil-Schema mit SCHEMA_VERSION 6, Sperr-Logik mit Autosave, Studio nutzt einen eigenen Test-Store.

## Datei
`src/server/services/DataService.luau` (696 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Genutzt von
- [[AchievementService]]
- [[AdminTestService]]
- [[AnalyticsService]]
- [[BadgeAwardService]]
- [[BoostService]]
- [[CraftingService]]
- [[DailyRewardService]]
- [[DockSkinService]]
- [[GearService]]
- [[MonetizationService]]
- [[PetService]]
- [[PlayerDataService]]
- [[PlayerSettingsService]]
- [[QuestService]]
- [[RebirthService]]
- [[RelicService]]
- [[SeasonPassService]]
- [[Server_Init]]
- [[SkillTreeService]]
- [[SupplyDropService]]
- [[TradeService]]
- [[TutorialService]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Erwaehnt in Lune-Test(s): 5, 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
