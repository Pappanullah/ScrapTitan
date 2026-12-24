---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: NeonRuins
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_NeonRuins

TL;DR: Neon-Stadt-Ruine (NeonRuins), Zone Nr. 8: Geld-Faktor 10, braucht 30 Titanen, empfohlene Schneid-Stufe 12, Boss Boss_GridWarden.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(255,70,200) | - | 330 |
| `bossId` | Boss_GridWarden | - | 343 |
| `cashMult` | 10 | Cash (aus Namen) | 341 |
| `center` | (320, 0.75, 540) | - | 333 |
| `enemyIds` | GlitchBot, LaserSentry, MirrorDouble, CamoStalker, DroneMedic, ScrapBandit | - | 345 |
| `markId` | NeonMark | - | 342 |
| `mood` | Neonlicht, Hacker-Roboter, Regen | - | 329 |
| `name` | Neon-Stadt-Ruine | - | 328 |
| `needTitans` | 30 | - | 332 |
| `order` | 8 | - | 327 |
| `recommendedCutterLevel` | 12 | - | 340 |
| `secret` | Geheimer Laden: Schwarzmarkt-Nacht | - | 366 |
| `targetHoursToReach` | 26 | Studs (aus Namen) | 339 |
| `titans` | MK5_SolarBehemoth | - | 344 |
| `weather` | NeonRain, Clear, Blackout | - | 353 |
| `wildlife` | GlitchBot, HoloCat, StreetBot, NeonMoth, DroneTaxi, VendingBot, Pigeon, Rat, Billboard, Hacker | - | 354 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 326.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_GlitchBot]] (Glitch-Bot), [[Gegner_LaserSentry]] (Laser-Posten), [[Gegner_MirrorDouble]] (Spiegel-Roboter), [[Gegner_CamoStalker]] (Tarn-Schleicher), [[Gegner_DroneMedic]] (Sani-Drohne), [[Gegner_ScrapBandit]] (Neon-Bandit).
- Boss: [[Boss_GridWarden]].
- Titanen: [[Titan_MK5_SolarBehemoth]].
- Dekor-Tiere (wildlife, 10): GlitchBot, HoloCat, StreetBot, NeonMoth, DroneTaxi, VendingBot, Pigeon, Rat, Billboard, Hacker.

## Verbindungen
- nach [[Zone_LavaForge]] per train
- nach [[Zone_SkyArchipelago]] per zipline
- nach [[Zone_ReactorCore]] per tunnel

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `NeonRuins` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
