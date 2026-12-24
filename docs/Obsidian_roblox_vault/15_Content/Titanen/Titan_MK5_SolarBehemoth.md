---
type: content
status: aktuell
beweisstufe: C
bereich: titan
zone: 
system: TitanService
tags: [content/titan]
aliases: []
quelle: src/shared/config/TitanConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Titan_MK5_SolarBehemoth

TL;DR: MK-V Sonnen-Riese (Stufe 5, MYTHISCH (TIER V)): 20 Bruchgruppen, 2220 HP gesamt, Geld-Faktor 5, Spawn-Gewicht 4.

## Werte (aus TitanConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in TitanConfig |
|---|---|---|---|
| `accentColor` | rgb(255,206,78) | - |  |
| `cashMultiplier` | 5 | Cash (aus Namen) |  |
| `displayName` | MK-V Sonnen-Riese | - |  |
| `frameColor` | rgb(58,44,22) | - |  |
| `instantHorrorAlarm` | ja | - |  |
| `minCoreMutation` | Abyssal | - |  |
| `rarityLabel` | MYTHISCH (TIER V) | - |  |
| `spawnWeight` | 4 | - |  |
| `tier` | 5 | - |  |

Definition: `src/shared/config/TitanConfig.luau` ab Zeile 746.

## Einordnung
- Spawn-Gewicht 4 von 100 = 4.0 Prozent (nur Gewicht, ohne Zonen-Filter).
- Bruchgruppen: 20 Teile, zusammen 2220 HP.
- Zonen, in denen der Titan vorkommt: [[Zone_SkyArchipelago]], [[Zone_AbyssWreck]], [[Zone_NeonRuins]], [[Zone_ReactorCore]].

### breakGroups (20 Eintraege)
| color | id | maxHp | name | offset | size | value | weight |
|---|---|---|---|---|---|---|---|
| rgb(140,145,152) | LegArmor_L | 45 | Linke Beinpanzerung | (-6, 3.5, 2.5) | (4, 5, 4) | 18 | 6 |
| rgb(140,145,152) | LegArmor_R | 45 | Rechte Beinpanzerung | (6, 3.5, 2.5) | (4, 5, 4) | 18 | 6 |
| rgb(205,130,60) | KneeCoil_L | 55 | Linke Knie-Spule | (-6, 4, -2.5) | (3.5, 4, 3.5) | 24 | 8 |
| rgb(205,130,60) | KneeCoil_R | 55 | Rechte Knie-Spule | (6, 4, -2.5) | (3.5, 4, 3.5) | 24 | 8 |
| rgb(118,125,135) | RibPlate_FL | 70 | Front-Rippe Links | (-4, 8.5, 5) | (4.5, 5, 2.5) | 30 | 10 |
| rgb(118,125,135) | RibPlate_FR | 70 | Front-Rippe Rechts | (4, 8.5, 5) | (4.5, 5, 2.5) | 30 | 10 |
| rgb(185,85,55) | FuelTank_BL | 80 | Treibstofftank Links | (-4, 9, -5.5) | (4, 5.5, 3) | 36 | 11 |
| rgb(185,85,55) | FuelTank_BR | 80 | Treibstofftank Rechts | (4, 9, -5.5) | (4, 5.5, 3) | 36 | 11 |
| rgb(160,165,170) | Forearm_L | 65 | Linker Greifarm | (-10.5, 7, 1) | (3.5, 6, 3.5) | 28 | 9 |
| rgb(160,165,170) | Forearm_R | 65 | Rechter Greifarm | (10.5, 7, 1) | (3.5, 6, 3.5) | 28 | 9 |
| rgb(215,160,50) | ShoulderPod_L | 95 | Schulter-Reaktor Links | (-9.5, 12.5, 0) | (5, 4.5, 5) | 44 | 13 |
| rgb(215,160,50) | ShoulderPod_R | 95 | Schulter-Reaktor Rechts | (9.5, 12.5, 0) | (5, 4.5, 5) | 44 | 13 |
| rgb(95,145,175) | VentModule_T | 100 | Kuehler-Modul | (0, 14.5, -3.5) | (6, 3.5, 4) | 48 | 14 |
| rgb(220,110,45) | ChestHatch_F | 110 | Brust-Luke | (0, 10, 5.5) | (5, 5, 2) | 55 | 16 |
| rgb(255,206,78) | SolarReactor_L | 185 | Solar-Reaktor Links | (-13, 11, 3.5) | (4.5, 6, 4.5) | 155 | 17 |
| rgb(255,206,78) | SolarReactor_R | 185 | Solar-Reaktor Rechts | (13, 11, 3.5) | (4.5, 6, 4.5) | 155 | 17 |
| rgb(255,190,55) | SolarWing_L | 195 | Solar-Schwinge Links | (-14.5, 15.5, -3.5) | (8, 5.5, 2) | 165 | 18 |
| rgb(255,190,55) | SolarWing_R | 195 | Solar-Schwinge Rechts | (14.5, 15.5, -3.5) | (8, 5.5, 2) | 165 | 18 |
| rgb(245,175,45) | SolarAegis_F | 210 | Solar-Aegis-Schild | (0, 8, 7) | (7.2, 5, 2.5) | 180 | 19 |
| rgb(255,225,115) | HeliosCrown_T | 220 | Helios-Krone | (0, 22.5, 0) | (6, 3.5, 6) | 195 | 20 |

## Modell
Modellname siehe [[AssetRegistry]] (`BB_Titan...`) und Mesh-Pipeline in docs/neubau-360. Ob dieses Modell im Spiel sichtbar ist, ist hier nicht geprueft.

## Siehe auch
[[Content_Uebersicht]], [[Titanen_Uebersicht]], [[TitanConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[CarryService]], [[MutationConfig]]
