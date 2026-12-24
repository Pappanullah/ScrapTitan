---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: AcidSwamp
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_AcidSwamp

TL;DR: Saeure-Suempfe (AcidSwamp), Zone Nr. 3: Geld-Faktor 2.2, braucht 7 Titanen, empfohlene Schneid-Stufe 4, Boss Boss_BogMother.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(110,220,70) | - | 146 |
| `bossId` | Boss_BogMother | - | 159 |
| `cashMult` | 2.2 | Cash (aus Namen) | 157 |
| `center` | (0, 0.75, 520) | - | 149 |
| `enemyIds` | SludgeCrawler, AcidSpitter, BogLurker, ToxicBloom, MudThief | - | 161 |
| `markId` | SwampMark | - | 158 |
| `mood` | giftgruen, Nebel, blubbernd | - | 145 |
| `name` | Saeure-Suempfe | - | 144 |
| `needTitans` | 7 | - | 148 |
| `order` | 3 | - | 143 |
| `recommendedCutterLevel` | 4 | - | 156 |
| `secret` | Heiltrank-Rezept in der verlassenen Huette | - | 175 |
| `targetHoursToReach` | 2.5 | Studs (aus Namen) | 155 |
| `titans` | MK2_UhrwerkEngel, MK3_AbyssalColossus | - | 160 |
| `weather` | Fog, AcidRain, Clear | - | 162 |
| `wildlife` | SludgeCrawler, SwampFrog, GlowMoth, BogTurtle, Mosquito, LilyBot, Heron, Newt, MudSkipper, BubbleJelly | - | 163 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 142.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_SludgeCrawler]] (Schlammkriecher), [[Gegner_AcidSpitter]] (Saeurespucker), [[Gegner_BogLurker]] (Moor-Lauerer), [[Gegner_ToxicBloom]] (Giftbluete), [[Gegner_MudThief]] (Schlamm-Dieb).
- Boss: [[Boss_BogMother]].
- Titanen: [[Titan_MK2_UhrwerkEngel]], [[Titan_MK3_AbyssalColossus]].
- Dekor-Tiere (wildlife, 10): SludgeCrawler, SwampFrog, GlowMoth, BogTurtle, Mosquito, LilyBot, Heron, Newt, MudSkipper, BubbleJelly.

## Verbindungen
- nach [[Zone_Harbor]] per walk
- nach [[Zone_GearDesert]] per train
- nach [[Zone_IceFactory]] per zipline

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `AcidSwamp` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
