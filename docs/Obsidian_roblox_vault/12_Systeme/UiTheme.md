---
type: system
status: aktuell
beweisstufe: D
bereich: ui
system: client
tags: [system/client]
aliases: []
quelle: src/client/ui/UiTheme.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# UiTheme

TL;DR: Zentrale UI-Werte: Farb-Tokens in COLORS (z.B. BG_VOID, ACCENT_GOLD), Radien, Strichstaerken sowie Sound-Lautstaerke ueber FeedbackController.

## Datei
`src/client/ui/UiTheme.luau` (1320 Zeilen), Schicht: Client-UI-Modul. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Genutzt von
- [[ActionFeedHud]]
- [[BoostPage]]
- [[ComboBannerHud]]
- [[ContextOfferHud]]
- [[DailyWindow]]
- [[DevConsoleWindow]]
- [[DroneWindow]]
- [[GearController]]
- [[IndexModal]]
- [[IndexWindow]]
- [[LoadingCover]]
- [[MainHud]]
- [[MinimapHud]]
- [[NextGoalPill]]
- [[Overhaul72Hud]]
- [[QuestWindow]]
- [[SeasonPassModal]]
- [[SettingsWindow]]
- [[ShopWindow]]
- [[SkillWindow]]
- [[StartHud]]
- [[StarterPackWindow]]
- [[StyleWindow]]
- [[ToastView]]
- [[TradeModal]]
- und 4 weitere

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Barrierefreiheits-Schalter: `LowVfxMode`
- nutzt `FeatureFlags`
- Erwaehnt in Lune-Test(s): 13, 17, 19

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_08_Keine_Glyphen]]
