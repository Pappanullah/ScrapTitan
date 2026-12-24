---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: IceFactory
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_IceFactory

TL;DR: Eisfabrik (IceFactory), Zone Nr. 4: Geld-Faktor 3, braucht 10 Titanen, empfohlene Schneid-Stufe 6, Boss Boss_FrostForeman.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(120,200,255) | - | 182 |
| `bossId` | Boss_FrostForeman | - | 194 |
| `cashMult` | 3 | Cash (aus Namen) | 192 |
| `center` | (-450, 0.75, 260) | - | 185 |
| `enemyIds` | FrostDrone, IcicleTurret, SkidBot, SnowGolem | - | 196 |
| `markId` | IceMark | - | 193 |
| `mood` | blau, rutschig, funkelnd | - | 181 |
| `name` | Eisfabrik | - | 180 |
| `needTitans` | 10 | - | 184 |
| `order` | 4 | - | 179 |
| `recommendedCutterLevel` | 6 | - | 191 |
| `secret` | Eingefrorenes Schiff mit Schatzkiste | - | 210 |
| `targetHoursToReach` | 5 | Studs (aus Namen) | 190 |
| `titans` | MK3_AbyssalColossus | - | 195 |
| `weather` | Snow, Blizzard, Aurora | - | 197 |
| `wildlife` | FrostDrone, PenguinBot, SnowHare, IceFox, Seal, ConveyorBot, FrostMoth, PolarBear, Snowflake, CrystalBat | - | 198 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 178.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_FrostDrone]] (Frost-Drohne), [[Gegner_IcicleTurret]] (Eiszapfen-Turm), [[Gegner_SkidBot]] (Rutsch-Bot), [[Gegner_SnowGolem]] (Schnee-Golem).
- Boss: [[Boss_FrostForeman]].
- Titanen: [[Titan_MK3_AbyssalColossus]].
- Dekor-Tiere (wildlife, 10): FrostDrone, PenguinBot, SnowHare, IceFox, Seal, ConveyorBot, FrostMoth, PolarBear, Snowflake, CrystalBat.

## Verbindungen
- nach [[Zone_AcidSwamp]] per zipline
- nach [[Zone_SkyArchipelago]] per airship

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `IceFactory` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
