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

# Gegner_LaserSentry

TL;DR: Laser-Posten (LaserSentry): Gegner in Neon-Stadt-Ruine, Verhalten spitter, 1500 HP, 20 Schaden, Beute 420 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,60,90) | - | 907 |
| `aggro` | 60 | Studs (aus Namen) | 905 |
| `behavior` | spitter | - | 899 |
| `body` | rgb(70,70,100) | - | 906 |
| `count` | 3 | - | 919 |
| `damage` | 20 | HP (aus Namen) | 902 |
| `group` | 1 | - | 921 |
| `hp` | 1500 | HP (aus Namen) | 900 |
| `lootCount` | 1 | - | 916 |
| `lootName` | Laser-Linse | - | 914 |
| `lootValue` | 720 | Cash (aus Namen) | 915 |
| `name` | Laser-Posten | - | 897 |
| `range` | 34 | Studs (aus Namen) | 904 |
| `respawn` | 45 | s (aus Namen) | 918 |
| `reward` | 420 | Cash (aus Namen) | 917 |
| `speed` | 3 | - | 901 |
| `weakness` | Er zielt lange: lauf weiter. | - | 920 |
| `windup` | 1 | s (aus Namen) | 903 |
| `zone` | NeonRuins | - | 898 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 896.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1500: Platz 8 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 1 s: Platz 29 von 40 (1 = kuerzeste Warnung).
- Verhalten `spitter`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `spitter`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (2x ball, 2x block).
- Blender-Modell `BB_LaserSentry` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_NeonRuins]], [[EnemyService]]
