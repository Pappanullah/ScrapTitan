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

# Gegner_DroneMedic

TL;DR: Sani-Drohne (DroneMedic): Gegner in Neon-Stadt-Ruine, Verhalten mender, 1000 HP, 0 Schaden, Beute 420 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,70,90) | - | 992 |
| `aggro` | 55 | Studs (aus Namen) | 990 |
| `behavior` | mender | - | 984 |
| `body` | rgb(250,250,255) | - | 991 |
| `count` | 2 | - | 1005 |
| `damage` | 0 | HP (aus Namen) | 987 |
| `group` | 1 | - | 1007 |
| `hp` | 1000 | HP (aus Namen) | 985 |
| `lootCount` | 1 | - | 1002 |
| `lootName` | Reparatur-Zelle | - | 1000 |
| `lootValue` | 700 | Cash (aus Namen) | 1001 |
| `name` | Sani-Drohne | - | 982 |
| `range` | 16 | Studs (aus Namen) | 989 |
| `respawn` | 50 | s (aus Namen) | 1004 |
| `reward` | 420 | Cash (aus Namen) | 1003 |
| `speed` | 11 | - | 986 |
| `weakness` | Sie heilt die anderen: zuerst erledigen. | - | 1006 |
| `windup` | 0.6 | s (aus Namen) | 988 |
| `zone` | NeonRuins | - | 983 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 981.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1000: Platz 13 von 40 (1 = meiste HP).
- Schaden 0: Platz 37 von 40.
- Vorwarnzeit 0.6 s: Platz 7 von 40 (1 = kuerzeste Warnung).
- Verhalten `mender`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `mender`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_DroneMedic` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_NeonRuins]], [[EnemyService]]
