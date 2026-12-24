---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: LavaForge
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_AnvilBrute

TL;DR: Amboss-Brocken (AnvilBrute): Gegner in Lava-Schmiede, Verhalten tank, 1600 HP, 20 Schaden, Beute 220 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,150,40) | - | 534 |
| `aggro` | 45 | Studs (aus Namen) | 532 |
| `behavior` | tank | - | 526 |
| `body` | rgb(80,80,100) | - | 533 |
| `count` | 2 | - | 547 |
| `damage` | 20 | HP (aus Namen) | 529 |
| `group` | 1 | - | 549 |
| `hp` | 1600 | HP (aus Namen) | 527 |
| `lootCount` | 2 | - | 544 |
| `lootName` | Amboss-Stueck | - | 542 |
| `lootValue` | 260 | Cash (aus Namen) | 543 |
| `name` | Amboss-Brocken | - | 524 |
| `range` | 8 | Studs (aus Namen) | 531 |
| `respawn` | 75 | s (aus Namen) | 546 |
| `reward` | 220 | Cash (aus Namen) | 545 |
| `speed` | 6 | - | 528 |
| `weakness` | Langsam und hart: Helm hilft. | - | 548 |
| `windup` | 1.1 | s (aus Namen) | 530 |
| `zone` | LavaForge | - | 525 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 523.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1600: Platz 7 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 1.1 s: Platz 34 von 40 (1 = kuerzeste Warnung).
- Verhalten `tank`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `tank`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (4x ball, 1x block).
- Blender-Modell `BB_AnvilBrute` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_LavaForge]], [[EnemyService]]
