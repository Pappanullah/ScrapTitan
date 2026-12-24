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

# Titan_MK3_AbyssalColossus

TL;DR: MK-III Tiefsee-Riese (Stufe 3, SEHR SELTEN (2.5x)): 20 Bruchgruppen, 1870 HP gesamt, Geld-Faktor 2.5, Spawn-Gewicht 13.

## Werte (aus TitanConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in TitanConfig |
|---|---|---|---|
| `accentColor` | rgb(92,214,64) | - |  |
| `cashMultiplier` | 2.5 | Cash (aus Namen) |  |
| `displayName` | MK-III Tiefsee-Riese | - |  |
| `frameColor` | rgb(28,52,34) | - |  |
| `instantHorrorAlarm` | ja | - |  |
| `minCoreMutation` | Radioaktiv | - |  |
| `rarityLabel` | SEHR SELTEN (2.5x) | - |  |
| `spawnWeight` | 13 | - |  |
| `tier` | 3 | - |  |

Definition: `src/shared/config/TitanConfig.luau` ab Zeile 720.

## Einordnung
- Spawn-Gewicht 13 von 100 = 13.0 Prozent (nur Gewicht, ohne Zonen-Filter).
- Bruchgruppen: 20 Teile, zusammen 1870 HP.
- Zonen, in denen der Titan vorkommt: [[Zone_AcidSwamp]], [[Zone_IceFactory]], [[Zone_AbyssWreck]], [[Zone_SecretIsles]].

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
| rgb(165,70,235) | DrillPod_L | 130 | Tiefsee-Bohrer Links | (-12.5, 5, 4) | (4, 6, 4) | 85 | 15 |
| rgb(165,70,235) | DrillPod_R | 130 | Tiefsee-Bohrer Rechts | (12.5, 5, 4) | (4, 6, 4) | 85 | 15 |
| rgb(100,255,95) | AbyssalDrum_L | 140 | Reaktor-Trommel Links | (-8.5, 15, -4) | (4.5, 5.5, 4.5) | 95 | 16 |
| rgb(100,255,95) | AbyssalDrum_R | 140 | Reaktor-Trommel Rechts | (8.5, 15, -4) | (4.5, 5.5, 4.5) | 95 | 16 |
| rgb(195,65,255) | CraneBeacon_T | 155 | Abyssal-Kranmast | (0, 21.5, -1) | (4, 5, 4) | 115 | 18 |
| rgb(140,50,195) | CoreShield_F | 145 | Front-Panzerklappe | (0, 6.5, 6.5) | (6, 4, 2.2) | 105 | 17 |

## Modell
Modellname siehe [[AssetRegistry]] (`BB_Titan...`) und Mesh-Pipeline in docs/neubau-360. Ob dieses Modell im Spiel sichtbar ist, ist hier nicht geprueft.

## Siehe auch
[[Content_Uebersicht]], [[Titanen_Uebersicht]], [[TitanConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[CarryService]], [[MutationConfig]]
