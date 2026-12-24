---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: SkyArchipelago
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_WindWisp

TL;DR: Wind-Geist (WindWisp): Gegner in Himmelsschiff-Archipel, Verhalten mender, 480 HP, 0 Schaden, Beute 160 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,255,255) | - | 677 |
| `aggro` | 55 | Studs (aus Namen) | 675 |
| `behavior` | mender | - | 669 |
| `body` | rgb(170,240,220) | - | 676 |
| `count` | 2 | - | 690 |
| `damage` | 0 | HP (aus Namen) | 672 |
| `group` | 1 | - | 692 |
| `hp` | 480 | HP (aus Namen) | 670 |
| `lootCount` | 1 | - | 687 |
| `lootName` | Wind-Feder | - | 685 |
| `lootValue` | 260 | Cash (aus Namen) | 686 |
| `name` | Wind-Geist | - | 667 |
| `range` | 16 | Studs (aus Namen) | 674 |
| `respawn` | 45 | s (aus Namen) | 689 |
| `reward` | 160 | Cash (aus Namen) | 688 |
| `speed` | 11 | - | 671 |
| `weakness` | Er heilt die anderen: erledige ihn zuerst. | - | 691 |
| `windup` | 0.6 | s (aus Namen) | 673 |
| `zone` | SkyArchipelago | - | 668 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 666.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 480: Platz 25 von 40 (1 = meiste HP).
- Schaden 0: Platz 37 von 40.
- Vorwarnzeit 0.6 s: Platz 7 von 40 (1 = kuerzeste Warnung).
- Verhalten `mender`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `mender`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x block).
- Blender-Modell `BB_WindWisp` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_SkyArchipelago]], [[EnemyService]]
