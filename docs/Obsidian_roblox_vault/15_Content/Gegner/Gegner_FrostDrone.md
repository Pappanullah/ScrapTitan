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

# Gegner_FrostDrone

TL;DR: Frost-Drohne (FrostDrone): Gegner in Eisfabrik, Verhalten chaser, 220 HP, 10 Schaden, Beute 32 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,255,255) | - | 362 |
| `aggro` | 55 | Studs (aus Namen) | 360 |
| `behavior` | chaser | - | 354 |
| `body` | rgb(150,210,255) | - | 361 |
| `count` | 5 | - | 375 |
| `damage` | 10 | HP (aus Namen) | 357 |
| `group` | 1 | - | 377 |
| `hp` | 220 | HP (aus Namen) | 355 |
| `lootCount` | 1 | - | 372 |
| `lootName` | Frost-Linse | - | 370 |
| `lootValue` | 60 | Cash (aus Namen) | 371 |
| `name` | Frost-Drohne | - | 352 |
| `range` | 5 | Studs (aus Namen) | 359 |
| `respawn` | 25 | s (aus Namen) | 374 |
| `reward` | 32 | Cash (aus Namen) | 373 |
| `speed` | 16 | - | 356 |
| `weakness` | Fliegt schnell: lass sie kommen und schneide. | - | 376 |
| `windup` | 0.55 | s (aus Namen) | 358 |
| `zone` | IceFactory | - | 353 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 351.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 220: Platz 31 von 40 (1 = meiste HP).
- Schaden 10: Platz 29 von 40.
- Vorwarnzeit 0.55 s: Platz 5 von 40 (1 = kuerzeste Warnung).
- Verhalten `chaser`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `chaser`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_FrostDrone` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_IceFactory]], [[EnemyService]]
