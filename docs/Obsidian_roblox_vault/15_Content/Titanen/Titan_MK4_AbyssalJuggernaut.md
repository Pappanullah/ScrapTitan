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

# Titan_MK4_AbyssalJuggernaut

TL;DR: MK-IV Tiefsee-Koloss (Stufe 4, LEGENDAeR (TIER IV)): 20 Bruchgruppen, 2025 HP gesamt, Geld-Faktor 3.5, Spawn-Gewicht 7.

## Werte (aus TitanConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in TitanConfig |
|---|---|---|---|
| `accentColor` | rgb(195,75,255) | - |  |
| `cashMultiplier` | 3.5 | Cash (aus Namen) |  |
| `displayName` | MK-IV Tiefsee-Koloss | - |  |
| `frameColor` | rgb(34,24,48) | - |  |
| `instantHorrorAlarm` | ja | - |  |
| `minCoreMutation` | Radioaktiv | - |  |
| `rarityLabel` | LEGENDAeR (TIER IV) | - |  |
| `spawnWeight` | 7 | - |  |
| `tier` | 4 | - |  |

Definition: `src/shared/config/TitanConfig.luau` ab Zeile 733.

## Einordnung
- Spawn-Gewicht 7 von 100 = 7.0 Prozent (nur Gewicht, ohne Zonen-Filter).
- Bruchgruppen: 20 Teile, zusammen 2025 HP.
- Zonen, in denen der Titan vorkommt: [[Zone_LavaForge]], [[Zone_SkyArchipelago]].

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
| rgb(195,75,255) | AbyssalFocus_L | 155 | Plasma-Fokus Links | (-12.5, 10.5, 3.5) | (4.2, 5.5, 4.2) | 115 | 16 |
| rgb(195,75,255) | AbyssalFocus_R | 155 | Plasma-Fokus Rechts | (12.5, 10.5, 3.5) | (4.2, 5.5, 4.2) | 115 | 16 |
| rgb(165,60,235) | PlasmaConduit_L | 165 | Plasma-Leitung Links | (-8.5, 16, -4.5) | (4.5, 5.5, 4.5) | 125 | 17 |
| rgb(165,60,235) | PlasmaConduit_R | 165 | Plasma-Leitung Rechts | (8.5, 16, -4.5) | (4.5, 5.5, 4.5) | 125 | 17 |
| rgb(145,55,210) | JuggernautChest_C | 175 | Juggernaut-Brustpanzer | (0, 7.5, 6.8) | (6.8, 4.5, 2.5) | 135 | 18 |
| rgb(210,95,255) | JuggernautCrown | 180 | Abyssal-Krone | (0, 22, -1) | (4.5, 5.2, 4.5) | 145 | 19 |

## Modell
Modellname siehe [[AssetRegistry]] (`BB_Titan...`) und Mesh-Pipeline in docs/neubau-360. Ob dieses Modell im Spiel sichtbar ist, ist hier nicht geprueft.

## Siehe auch
[[Content_Uebersicht]], [[Titanen_Uebersicht]], [[TitanConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[CarryService]], [[MutationConfig]]
