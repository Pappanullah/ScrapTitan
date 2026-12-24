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

# Titan_MK2_UhrwerkEngel

TL;DR: MK-II Uhrwerk-Engel (Stufe 2, SELTEN (1.5x)): 18 Bruchgruppen, 1515 HP gesamt, Geld-Faktor 1.5, Spawn-Gewicht 24.

## Werte (aus TitanConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in TitanConfig |
|---|---|---|---|
| `accentColor` | rgb(70,165,255) | - |  |
| `cashMultiplier` | 1.5 | Cash (aus Namen) |  |
| `displayName` | MK-II Uhrwerk-Engel | - |  |
| `frameColor` | rgb(56,74,108) | - |  |
| `instantHorrorAlarm` | nein | - |  |
| `minCoreMutation` | Ueberladen | - |  |
| `rarityLabel` | SELTEN (1.5x) | - |  |
| `spawnWeight` | 24 | - |  |
| `tier` | 2 | - |  |

Definition: `src/shared/config/TitanConfig.luau` ab Zeile 707.

## Einordnung
- Spawn-Gewicht 24 von 100 = 24.0 Prozent (nur Gewicht, ohne Zonen-Filter).
- Bruchgruppen: 18 Teile, zusammen 1515 HP.
- Zonen, in denen der Titan vorkommt: [[Zone_GearDesert]], [[Zone_AcidSwamp]].

### breakGroups (18 Eintraege)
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
| rgb(245,200,65) | GoldWing_L | 115 | Goldene Schwinge Links | (-13.5, 14, -3) | (7, 5, 1.8) | 65 | 14 |
| rgb(245,200,65) | GoldWing_R | 115 | Goldene Schwinge Rechts | (13.5, 14, -3) | (7, 5, 1.8) | 65 | 14 |
| rgb(230,175,55) | ClockGear_B | 125 | Haupt-Zahnrad | (0, 11.5, -5.5) | (6.5, 6.5, 1.8) | 72 | 15 |
| rgb(255,220,110) | HaloCondenser | 130 | Chrono-Kondensator | (0, 20.5, 0) | (5.5, 2.4, 5.5) | 85 | 16 |

## Modell
Modellname siehe [[AssetRegistry]] (`BB_Titan...`) und Mesh-Pipeline in docs/neubau-360. Ob dieses Modell im Spiel sichtbar ist, ist hier nicht geprueft.

## Siehe auch
[[Content_Uebersicht]], [[Titanen_Uebersicht]], [[TitanConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[CarryService]], [[MutationConfig]]
