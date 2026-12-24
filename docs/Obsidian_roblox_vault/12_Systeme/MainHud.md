---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/MainHud.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# MainHud

TL;DR: Haupt-HUD: baut Kampf-Status-Pillen (u. a. Monument-Prestige-Pille) und oeffnet die Modals (Shop, Trade, Skill-Tree, Quests u. a.).

## Datei
`src/client/ui/MainHud.luau` (6683 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[ActionFeedHud]]
- [[ComboBannerHud]]
- [[CustomizationModal]]
- [[DailyRewardModal]]
- [[DroneFusionModal]]
- [[IndexModal]]
- [[MinimapHud]]
- [[Overhaul72Hud]]
- [[QuestAndCodesModal]]
- [[SeasonPassModal]]
- [[SettingsModal]]
- [[ShopModal]]
- [[SkillTreeModal]]
- [[TradeModal]]
- [[UiTheme]]

## Genutzt von
- [[Client_Init]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[AerialBoostState]] | empfaengt vom Server |
| [[BossAttackTelegraph]] | empfaengt vom Server |
| [[CannonStateSync]] | empfaengt vom Server |
| [[CoopSynergyState]] | empfaengt vom Server |
| [[CrewUpdate]] | empfaengt vom Server |
| [[DropScrap]] | sendet an Server |
| [[InspectDockShowcase]] | empfaengt vom Server |
| [[StateSync]] | empfaengt vom Server |
| [[TitanCollapseFinisher]] | empfaengt vom Server |
| [[TitanMutatorSync]] | empfaengt vom Server |
| [[TitanStaggerState]] | empfaengt vom Server |
| [[TitanStateSync]] | empfaengt vom Server |
| [[Toast]] | empfaengt vom Server |
| [[ToggleDockShield]] | sendet an Server |
| [[TradeUpdate]] | empfaengt vom Server |
| [[WorldEventState]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `MuteAudio`
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 7, 17, 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_05_Register_Limit]], [[Gesetz_08_Keine_Glyphen]]
