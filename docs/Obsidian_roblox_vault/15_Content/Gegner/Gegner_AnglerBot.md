---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: AbyssWreck
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_AnglerBot

TL;DR: Angler-Bot (AnglerBot): Gegner in Tiefsee-Wrackfeld, Verhalten lurker, 900 HP, 18 Schaden, Beute 260 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(150,255,220) | - | 706 |
| `aggro` | 45 | Studs (aus Namen) | 704 |
| `behavior` | lurker | - | 698 |
| `body` | rgb(40,90,120) | - | 705 |
| `count` | 3 | - | 718 |
| `damage` | 18 | HP (aus Namen) | 701 |
| `group` | 1 | - | 720 |
| `hp` | 900 | HP (aus Namen) | 699 |
| `lootCount` | 1 | - | 715 |
| `lootName` | Laternen-Koeder | - | 713 |
| `lootValue` | 420 | Cash (aus Namen) | 714 |
| `name` | Angler-Bot | - | 696 |
| `range` | 7 | Studs (aus Namen) | 703 |
| `respawn` | 45 | s (aus Namen) | 717 |
| `reward` | 260 | Cash (aus Namen) | 716 |
| `speed` | 12 | - | 700 |
| `weakness` | Er lauert: achte auf das Licht. | - | 719 |
| `windup` | 0.8 | s (aus Namen) | 702 |
| `zone` | AbyssWreck | - | 697 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 695.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 900: Platz 15 von 40 (1 = meiste HP).
- Schaden 18: Platz 9 von 40.
- Vorwarnzeit 0.8 s: Platz 17 von 40 (1 = kuerzeste Warnung).
- Verhalten `lurker`: 3 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `lurker`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (4x ball).
- Blender-Modell `BB_AnglerBot` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AbyssWreck]], [[EnemyService]]
