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

# Gegner_SkidBot

TL;DR: Rutsch-Bot (SkidBot): Gegner in Eisfabrik, Verhalten charger, 300 HP, 14 Schaden, Beute 50 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(60,90,140) | - | 419 |
| `aggro` | 60 | Studs (aus Namen) | 417 |
| `behavior` | charger | - | 411 |
| `body` | rgb(255,190,40) | - | 418 |
| `count` | 4 | - | 432 |
| `damage` | 14 | HP (aus Namen) | 414 |
| `group` | 1 | - | 434 |
| `hp` | 300 | HP (aus Namen) | 412 |
| `lootCount` | 1 | - | 429 |
| `lootName` | Kufen-Stahl | - | 427 |
| `lootValue` | 90 | Cash (aus Namen) | 428 |
| `name` | Rutsch-Bot | - | 409 |
| `range` | 6 | Studs (aus Namen) | 416 |
| `respawn` | 35 | s (aus Namen) | 431 |
| `reward` | 50 | Cash (aus Namen) | 430 |
| `speed` | 13 | - | 413 |
| `weakness` | Tritt zur Seite, dann ist er wehrlos. | - | 433 |
| `windup` | 0.85 | s (aus Namen) | 415 |
| `zone` | IceFactory | - | 410 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 408.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 300: Platz 29 von 40 (1 = meiste HP).
- Schaden 14: Platz 22 von 40.
- Vorwarnzeit 0.85 s: Platz 23 von 40 (1 = kuerzeste Warnung).
- Verhalten `charger`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `charger`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (1x ball, 4x block).
- Blender-Modell `BB_SkidBot` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_IceFactory]], [[EnemyService]]
