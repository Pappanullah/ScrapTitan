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

# Titan_MK1_RostKrake

TL;DR: MK-I Rost-Krake (Stufe 1, STANDARD): 16 Bruchgruppen, 1120 HP gesamt, Geld-Faktor 1, Spawn-Gewicht 52.

## Werte (aus TitanConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in TitanConfig |
|---|---|---|---|
| `accentColor` | rgb(212,155,75) | - |  |
| `cashMultiplier` | 1 | Cash (aus Namen) |  |
| `coreOffset` | (0, 8.6, 9.1) | - |  |
| `displayName` | MK-I Rost-Krake | - |  |
| `frameColor` | rgb(62,66,74) | - |  |
| `instantHorrorAlarm` | nein | - |  |
| `minCoreMutation` | Normal | - |  |
| `rarityLabel` | STANDARD | - |  |
| `rig` | Krake | - |  |
| `spawnWeight` | 52 | - |  |
| `tier` | 1 | - |  |

Definition: `src/shared/config/TitanConfig.luau` ab Zeile 692.

## Einordnung
- Spawn-Gewicht 52 von 100 = 52.0 Prozent (nur Gewicht, ohne Zonen-Filter).
- Bruchgruppen: 16 Teile, zusammen 1120 HP.
- Zonen, in denen der Titan vorkommt: [[Zone_Harbor]].

### breakGroups (16 Eintraege)
| color | id | maxHp | name | offset | size | value | weight |
|---|---|---|---|---|---|---|---|
| rgb(242,116,31) | KrakeArm1A | 85 | Fangarm 1 | (7.979, 6.969, 7.961) | (6.5, 9.5, 6.5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm1B | 55 | Fangarm 1 Zange | (14.504, 7.73, 9.936) | (7, 13, 4) | 22 | 7 |
| rgb(242,116,31) | KrakeArm2A | 85 | Fangarm 2 | (11.894, 7.169, 0.344) | (6.5, 9.5, 5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm2B | 55 | Fangarm 2 Haken | (17.283, 3.754, 0.888) | (6, 6, 4) | 22 | 7 |
| rgb(242,116,31) | KrakeArm3A | 85 | Fangarm 3 | (9.738, 6.969, -5.701) | (6.5, 9.5, 6.5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm3B | 55 | Fangarm 3 Haken | (14.515, 5.135, -9.186) | (6, 8, 5) | 22 | 7 |
| rgb(242,116,31) | KrakeArm4A | 85 | Fangarm 4 | (3.137, 7.08, -11.201) | (5.5, 9.5, 6.5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm4B | 55 | Fangarm 4 Haken | (5.44, 3.908, -16.339) | (4.5, 6, 6) | 22 | 7 |
| rgb(242,116,31) | KrakeArm5A | 85 | Fangarm 5 | (-3.736, 7.1, -11.044) | (6.5, 9.5, 6.5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm5B | 55 | Fangarm 5 Haken | (-4.935, 3.881, -16.572) | (4, 6, 6) | 22 | 7 |
| rgb(242,116,31) | KrakeArm6A | 85 | Fangarm 6 | (-9.561, 6.996, -6.216) | (6.5, 9.5, 6.5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm6B | 55 | Fangarm 6 Haken | (-14.803, 5.132, -8.814) | (6, 8, 4.5) | 22 | 7 |
| rgb(242,116,31) | KrakeArm7A | 85 | Fangarm 7 | (-11.85, 7.168, 0.974) | (6.5, 9.5, 5.5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm7B | 55 | Fangarm 7 Haken | (-17.339, 3.742, 0.88) | (6, 6, 4) | 22 | 7 |
| rgb(242,116,31) | KrakeArm8A | 85 | Fangarm 8 | (-8.46, 7.003, 7.599) | (7, 9.5, 6.5) | 36 | 11 |
| rgb(242,116,31) | KrakeArm8B | 55 | Fangarm 8 Zange | (-14.412, 7.729, 10.293) | (7, 13, 4) | 22 | 7 |

## Modell
Modellname siehe [[AssetRegistry]] (`BB_Titan...`) und Mesh-Pipeline in docs/neubau-360. Ob dieses Modell im Spiel sichtbar ist, ist hier nicht geprueft.

## Siehe auch
[[Content_Uebersicht]], [[Titanen_Uebersicht]], [[TitanConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[CarryService]], [[MutationConfig]]
