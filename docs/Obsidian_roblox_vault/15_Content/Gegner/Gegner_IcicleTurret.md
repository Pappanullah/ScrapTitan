---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: IceFactory
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_IcicleTurret

TL;DR: Eiszapfen-Turm (IcicleTurret): Gegner in Eisfabrik, Verhalten spitter, 380 HP, 14 Schaden, Beute 60 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(130,230,255) | - | 391 |
| `aggro` | 55 | Studs (aus Namen) | 389 |
| `behavior` | spitter | - | 383 |
| `body` | rgb(90,110,140) | - | 390 |
| `count` | 3 | - | 403 |
| `damage` | 14 | HP (aus Namen) | 386 |
| `group` | 1 | - | 405 |
| `hp` | 380 | HP (aus Namen) | 384 |
| `lootCount` | 1 | - | 400 |
| `lootName` | Turm-Kristall | - | 398 |
| `lootValue` | 110 | Cash (aus Namen) | 399 |
| `name` | Eiszapfen-Turm | - | 381 |
| `range` | 28 | Studs (aus Namen) | 388 |
| `respawn` | 40 | s (aus Namen) | 402 |
| `reward` | 60 | Cash (aus Namen) | 401 |
| `speed` | 3 | - | 385 |
| `weakness` | Bleib in Bewegung: er zielt auf deinen Platz. | - | 404 |
| `windup` | 0.9 | s (aus Namen) | 387 |
| `zone` | IceFactory | - | 382 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 380.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 380: Platz 27 von 40 (1 = meiste HP).
- Schaden 14: Platz 22 von 40.
- Vorwarnzeit 0.9 s: Platz 25 von 40 (1 = kuerzeste Warnung).
- Verhalten `spitter`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `spitter`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (2x ball, 2x block).
- Blender-Modell `BB_IcicleTurret` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_IceFactory]], [[EnemyService]]
