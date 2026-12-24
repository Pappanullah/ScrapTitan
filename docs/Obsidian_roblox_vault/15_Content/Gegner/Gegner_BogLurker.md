---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: AcidSwamp
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_BogLurker

TL;DR: Moor-Lauerer (BogLurker): Gegner in Saeure-Suempfe, Verhalten lurker, 240 HP, 16 Schaden, Beute 48 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,240,120) | - | 277 |
| `aggro` | 18 | Studs (aus Namen) | 275 |
| `behavior` | lurker | - | 269 |
| `body` | rgb(60,96,70) | - | 276 |
| `count` | 3 | - | 289 |
| `damage` | 16 | HP (aus Namen) | 272 |
| `group` | 1 | - | 291 |
| `hp` | 240 | HP (aus Namen) | 270 |
| `lootCount` | 2 | - | 286 |
| `lootName` | Lauerer-Zahn | - | 284 |
| `lootValue` | 80 | Cash (aus Namen) | 285 |
| `name` | Moor-Lauerer | - | 267 |
| `range` | 6 | Studs (aus Namen) | 274 |
| `respawn` | 45 | s (aus Namen) | 288 |
| `reward` | 48 | Cash (aus Namen) | 287 |
| `speed` | 12 | - | 271 |
| `weakness` | Versteckt sich im Moor: achte auf Blasen am Boden. | - | 290 |
| `windup` | 0.7 | s (aus Namen) | 273 |
| `zone` | AcidSwamp | - | 268 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 266.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 240: Platz 30 von 40 (1 = meiste HP).
- Schaden 16: Platz 17 von 40.
- Vorwarnzeit 0.7 s: Platz 11 von 40 (1 = kuerzeste Warnung).
- Verhalten `lurker`: 3 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `lurker`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (3x ball, 1x block).
- Blender-Modell `BB_BogLurker` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AcidSwamp]], [[EnemyService]]
