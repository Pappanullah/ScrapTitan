---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: ReactorCore
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_PlasmaWisp

TL;DR: Plasma-Geist (PlasmaWisp): Gegner in Reaktor-Kern, Verhalten mender, 1800 HP, 0 Schaden, Beute 600 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,120,255) | - | 1079 |
| `aggro` | 55 | Studs (aus Namen) | 1077 |
| `behavior` | mender | - | 1071 |
| `body` | rgb(255,230,120) | - | 1078 |
| `count` | 2 | - | 1092 |
| `damage` | 0 | HP (aus Namen) | 1074 |
| `group` | 1 | - | 1094 |
| `hp` | 1800 | HP (aus Namen) | 1072 |
| `lootCount` | 1 | - | 1089 |
| `lootName` | Plasma-Tropfen | - | 1087 |
| `lootValue` | 950 | Cash (aus Namen) | 1088 |
| `name` | Plasma-Geist | - | 1069 |
| `range` | 16 | Studs (aus Namen) | 1076 |
| `respawn` | 50 | s (aus Namen) | 1091 |
| `reward` | 600 | Cash (aus Namen) | 1090 |
| `speed` | 12 | - | 1073 |
| `weakness` | Er heilt die anderen: zuerst erledigen. | - | 1093 |
| `windup` | 0.6 | s (aus Namen) | 1075 |
| `zone` | ReactorCore | - | 1070 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 1068.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1800: Platz 6 von 40 (1 = meiste HP).
- Schaden 0: Platz 37 von 40.
- Vorwarnzeit 0.6 s: Platz 7 von 40 (1 = kuerzeste Warnung).
- Verhalten `mender`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `mender`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_PlasmaWisp` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_ReactorCore]], [[EnemyService]]
