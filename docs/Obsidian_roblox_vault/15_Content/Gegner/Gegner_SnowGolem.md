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

# Gegner_SnowGolem

TL;DR: Schnee-Golem (SnowGolem): Gegner in Eisfabrik, Verhalten tank, 950 HP, 18 Schaden, Beute 120 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(130,210,255) | - | 448 |
| `aggro` | 45 | Studs (aus Namen) | 446 |
| `behavior` | tank | - | 440 |
| `body` | rgb(232,244,255) | - | 447 |
| `count` | 2 | - | 461 |
| `damage` | 18 | HP (aus Namen) | 443 |
| `group` | 1 | - | 463 |
| `hp` | 950 | HP (aus Namen) | 441 |
| `lootCount` | 2 | - | 458 |
| `lootName` | Eiskern | - | 456 |
| `lootValue` | 160 | Cash (aus Namen) | 457 |
| `name` | Schnee-Golem | - | 438 |
| `range` | 8 | Studs (aus Namen) | 445 |
| `respawn` | 60 | s (aus Namen) | 460 |
| `reward` | 120 | Cash (aus Namen) | 459 |
| `speed` | 6 | - | 442 |
| `weakness` | Sehr zaeh: nimm dir Zeit und weiche dem Schlag aus. | - | 462 |
| `windup` | 1 | s (aus Namen) | 444 |
| `zone` | IceFactory | - | 439 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 437.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 950: Platz 14 von 40 (1 = meiste HP).
- Schaden 18: Platz 9 von 40.
- Vorwarnzeit 1 s: Platz 29 von 40 (1 = kuerzeste Warnung).
- Verhalten `tank`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `tank`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (4x ball, 1x block).
- Blender-Modell `BB_SnowGolem` in [[AssetRegistry]]: nein.
- Animation: Clip-Datei vorhanden (EnemyClips); Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_IceFactory]], [[EnemyService]]
