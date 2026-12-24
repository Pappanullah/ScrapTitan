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

# Gegner_LavaSlug

TL;DR: Lava-Schnecke (LavaSlug): Gegner in Lava-Schmiede, Verhalten bloom, 600 HP, 16 Schaden, Beute 110 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,130,30) | - | 506 |
| `aggro` | 45 | Studs (aus Namen) | 504 |
| `behavior` | bloom | - | 498 |
| `body` | rgb(120,60,60) | - | 505 |
| `count` | 4 | - | 518 |
| `damage` | 16 | HP (aus Namen) | 501 |
| `group` | 1 | - | 520 |
| `hp` | 600 | HP (aus Namen) | 499 |
| `lootCount` | 1 | - | 515 |
| `lootName` | Lava-Schleim | - | 513 |
| `lootValue` | 190 | Cash (aus Namen) | 514 |
| `name` | Lava-Schnecke | - | 496 |
| `range` | 10 | Studs (aus Namen) | 503 |
| `respawn` | 45 | s (aus Namen) | 517 |
| `reward` | 110 | Cash (aus Namen) | 516 |
| `speed` | 4 | - | 500 |
| `weakness` | Geh raus aus dem Kreis, bevor sie pulst. | - | 519 |
| `windup` | 1.1 | s (aus Namen) | 502 |
| `zone` | LavaForge | - | 497 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 495.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 600: Platz 22 von 40 (1 = meiste HP).
- Schaden 16: Platz 17 von 40.
- Vorwarnzeit 1.1 s: Platz 34 von 40 (1 = kuerzeste Warnung).
- Verhalten `bloom`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `bloom`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (4x ball).
- Blender-Modell `BB_LavaSlug` in [[AssetRegistry]]: nein.
- Animation: Clip-Datei vorhanden (EnemyClips); Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_LavaForge]], [[EnemyService]]
