---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: AbyssWreck
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_InkSpitter

TL;DR: Tinten-Spucker (InkSpitter): Gegner in Tiefsee-Wrackfeld, Verhalten spitter, 800 HP, 17 Schaden, Beute 260 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(90,210,255) | - | 821 |
| `aggro` | 55 | Studs (aus Namen) | 819 |
| `behavior` | spitter | - | 813 |
| `body` | rgb(50,40,90) | - | 820 |
| `count` | 3 | - | 833 |
| `damage` | 17 | HP (aus Namen) | 816 |
| `group` | 1 | - | 835 |
| `hp` | 800 | HP (aus Namen) | 814 |
| `lootCount` | 1 | - | 830 |
| `lootName` | Tinten-Patrone | - | 828 |
| `lootValue` | 430 | Cash (aus Namen) | 829 |
| `name` | Tinten-Spucker | - | 811 |
| `range` | 30 | Studs (aus Namen) | 818 |
| `respawn` | 45 | s (aus Namen) | 832 |
| `reward` | 260 | Cash (aus Namen) | 831 |
| `speed` | 5 | - | 815 |
| `weakness` | Lauf aus dem roten Kreis. | - | 834 |
| `windup` | 0.95 | s (aus Namen) | 817 |
| `zone` | AbyssWreck | - | 812 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 810.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 800: Platz 17 von 40 (1 = meiste HP).
- Schaden 17: Platz 16 von 40.
- Vorwarnzeit 0.95 s: Platz 27 von 40 (1 = kuerzeste Warnung).
- Verhalten `spitter`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `spitter`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (2x ball, 2x block).
- Blender-Modell `BB_InkSpitter` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AbyssWreck]], [[EnemyService]]
