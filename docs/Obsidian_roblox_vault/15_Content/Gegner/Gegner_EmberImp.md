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

# Gegner_EmberImp

TL;DR: Glut-Kobold (EmberImp): Gegner in Lava-Schmiede, Verhalten thief, 340 HP, 10 Schaden, Beute 70 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,220,80) | - | 477 |
| `aggro` | 60 | Studs (aus Namen) | 475 |
| `behavior` | thief | - | 469 |
| `body` | rgb(255,110,40) | - | 476 |
| `count` | 3 | - | 490 |
| `damage` | 10 | HP (aus Namen) | 472 |
| `group` | 1 | - | 492 |
| `hp` | 340 | HP (aus Namen) | 470 |
| `lootCount` | 1 | - | 487 |
| `lootName` | Glut-Beutel | - | 485 |
| `lootValue` | 150 | Cash (aus Namen) | 486 |
| `name` | Glut-Kobold | - | 467 |
| `range` | 5 | Studs (aus Namen) | 474 |
| `respawn` | 40 | s (aus Namen) | 489 |
| `reward` | 70 | Cash (aus Namen) | 488 |
| `speed` | 15 | - | 471 |
| `weakness` | Klaut Beute: schnapp ihn, bevor er entwischt. | - | 491 |
| `windup` | 0.7 | s (aus Namen) | 473 |
| `zone` | LavaForge | - | 468 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 466.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 340: Platz 28 von 40 (1 = meiste HP).
- Schaden 10: Platz 29 von 40.
- Vorwarnzeit 0.7 s: Platz 11 von 40 (1 = kuerzeste Warnung).
- Verhalten `thief`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `thief`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x block).
- Blender-Modell `BB_EmberImp` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_LavaForge]], [[EnemyService]]
