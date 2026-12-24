---
type: content
status: aktuell
beweisstufe: C
bereich: zone
zone: GearDesert
system: WorldConfig
tags: [content/zone]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Zone_GearDesert

TL;DR: Zahnrad-Wueste (GearDesert), Zone Nr. 2: Geld-Faktor 1.6, braucht 4 Titanen, empfohlene Schneid-Stufe 3, Boss Boss_ClockworkSphinx.

## Werte (aus WorldConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in WorldConfig |
|---|---|---|---|
| `accent` | rgb(240,190,90) | - | 110 |
| `bossId` | Boss_ClockworkSphinx | - | 123 |
| `cashMult` | 1.6 | Cash (aus Namen) | 121 |
| `center` | (450, 0.75, 260) | - | 113 |
| `enemyIds` | SandSkitter, CogBeetle, SpringJumper, DustDevilBot, ClockMender | - | 125 |
| `markId` | GearMark | - | 122 |
| `mood` | heiss, Sandstuerme, Uhrwerk | - | 109 |
| `name` | Zahnrad-Wueste | - | 108 |
| `needTitans` | 4 | - | 112 |
| `order` | 2 | - | 107 |
| `recommendedCutterLevel` | 3 | - | 120 |
| `secret` | Oase mit Haendler, nur bei Sandsturm sichtbar | - | 139 |
| `targetHoursToReach` | 1 | Studs (aus Namen) | 119 |
| `titans` | MK2_UhrwerkEngel | - | 124 |
| `weather` | Clear, Sandstorm, HeatWave | - | 126 |
| `wildlife` | SandSkitter, CogBeetle, DesertFox, VultureBot, CaravanCamel, Scarab, Tumbleweed, OasisFrog, WindmillBot, LizardBot | - | 127 |

Definition: `src/shared/config/WorldConfig.luau` ab Zeile 106.

## Gegner und Boss
- Gegner (enemyIds): [[Gegner_SandSkitter]] (Sandflitzer), [[Gegner_CogBeetle]] (Zahnrad-Kaefer), [[Gegner_SpringJumper]] (Sprungfeder), [[Gegner_DustDevilBot]] (Staubwirbel), [[Gegner_ClockMender]] (Uhrwerk-Heiler).
- Boss: [[Boss_ClockworkSphinx]].
- Titanen: [[Titan_MK2_UhrwerkEngel]].
- Dekor-Tiere (wildlife, 10): SandSkitter, CogBeetle, DesertFox, VultureBot, CaravanCamel, Scarab, Tumbleweed, OasisFrog, WindmillBot, LizardBot.

## Verbindungen
- nach [[Zone_Harbor]] per boat
- nach [[Zone_AcidSwamp]] per train
- nach [[Zone_LavaForge]] per tunnel

## Wirtschaft (EconomyConfig)
Kein Eintrag fuer `GearDesert` in `EconomyConfig.ZONE_PROFILES` (dort stehen andere Zonen-Namen, siehe [[Zonen_Uebersicht]]).

## Siehe auch
[[Content_Uebersicht]], [[Zonen_Uebersicht]], [[WorldConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[ZoneTravelService]], [[WorldBuilderService]]
