---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: NeonRuins
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_CamoStalker

TL;DR: Tarn-Schleicher (CamoStalker): Gegner in Neon-Stadt-Ruine, Verhalten lurker, 1300 HP, 20 Schaden, Beute 450 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(120,255,170) | - | 964 |
| `aggro` | 40 | Studs (aus Namen) | 962 |
| `behavior` | lurker | - | 956 |
| `body` | rgb(40,80,70) | - | 963 |
| `count` | 3 | - | 976 |
| `damage` | 20 | HP (aus Namen) | 959 |
| `group` | 1 | - | 978 |
| `hp` | 1300 | HP (aus Namen) | 957 |
| `lootCount` | 1 | - | 973 |
| `lootName` | Tarn-Folie | - | 971 |
| `lootValue` | 760 | Cash (aus Namen) | 972 |
| `name` | Tarn-Schleicher | - | 954 |
| `range` | 7 | Studs (aus Namen) | 961 |
| `respawn` | 45 | s (aus Namen) | 975 |
| `reward` | 450 | Cash (aus Namen) | 974 |
| `speed` | 13 | - | 958 |
| `weakness` | Er wartet getarnt: bleib wachsam. | - | 977 |
| `windup` | 0.75 | s (aus Namen) | 960 |
| `zone` | NeonRuins | - | 955 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 953.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1300: Platz 9 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 0.75 s: Platz 16 von 40 (1 = kuerzeste Warnung).
- Verhalten `lurker`: 3 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `lurker`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (4x ball).
- Blender-Modell `BB_CamoStalker` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_NeonRuins]], [[EnemyService]]
