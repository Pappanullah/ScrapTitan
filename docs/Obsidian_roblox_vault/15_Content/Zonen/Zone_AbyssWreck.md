---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: AbyssWreck
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_AbyssWreck

TL;DR: Tiefsee-Wrackfeld (AbyssWreck), Zone Nr. 7: Geld-Faktor 7.5, braucht 24 Titanen, empfohlene Schneid-Stufe 11, Boss Boss_LeviathanBell.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(40,190,200) | - | 288 |
| `bossId` | Boss_LeviathanBell | - | 300 |
| `cashMult` | 7.5 | Cash (aus Namen) | 298 |
| `center` | (-320, 0.75, 540) | - | 291 |
| `enemyIds` | AnglerBot, JellyDrifter, CrabTank, EelSnapper, InkSpitter, PearlThief | - | 302 |
| `markId` | AbyssMark | - | 299 |
| `mood` | dunkel, Leuchtwesen, Druck | - | 287 |
| `name` | Tiefsee-Wrackfeld | - | 286 |
| `needTitans` | 24 | - | 290 |
| `order` | 7 | - | 285 |
| `recommendedCutterLevel` | 11 | - | 297 |
| `secret` | Versunkene Schatzkammer mit Schluessel-Raetsel | - | 323 |
| `targetHoursToReach` | 18 | Studs (aus Namen) | 296 |
| `titans` | MK3_AbyssalColossus, MK5_SolarBehemoth | - | 301 |
| `weather` | DeepDark, Current, Bioluminescence | - | 310 |
| `wildlife` | AnglerBot, GlowJelly, Plankton, DeepEel, WreckCrab, SeaSnail, Whale, Squid, LanternFish, Coral | - | 311 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 284.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_AnglerBot]] (Angler-Bot), [[Gegner_JellyDrifter]] (Qualle), [[Gegner_CrabTank]] (Panzer-Krabbe), [[Gegner_EelSnapper]] (Blitz-Aal), [[Gegner_InkSpitter]] (Tinten-Spucker), [[Gegner_PearlThief]] (Perlen-Dieb).
- Boss: [[Boss_LeviathanBell]].
- Titanen: [[Titan_MK3_AbyssalColossus]], [[Titan_MK5_SolarBehemoth]].
- Dekor-Tiere (wildlife, 10): AnglerBot, GlowJelly, Plankton, DeepEel, WreckCrab, SeaSnail, Whale, Squid, LanternFish, Coral.

## Verbindungen
- nach [[Zone_SkyArchipelago]] per catapult
- nach [[Zone_ReactorCore]] per tunnel

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `AbyssWreck` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
