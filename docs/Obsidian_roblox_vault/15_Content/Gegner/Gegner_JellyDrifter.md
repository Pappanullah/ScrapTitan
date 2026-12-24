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

# Gegner_JellyDrifter

TL;DR: Qualle (JellyDrifter): Gegner in Tiefsee-Wrackfeld, Verhalten chaser, 700 HP, 16 Schaden, Beute 210 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(220,190,255) | - | 734 |
| `aggro` | 55 | Studs (aus Namen) | 732 |
| `behavior` | chaser | - | 726 |
| `body` | rgb(120,90,200) | - | 733 |
| `count` | 4 | - | 747 |
| `damage` | 16 | HP (aus Namen) | 729 |
| `group` | 1 | - | 749 |
| `hp` | 700 | HP (aus Namen) | 727 |
| `lootCount` | 1 | - | 744 |
| `lootName` | Gallert-Kern | - | 742 |
| `lootValue` | 340 | Cash (aus Namen) | 743 |
| `name` | Qualle | - | 724 |
| `range` | 6 | Studs (aus Namen) | 731 |
| `respawn` | 35 | s (aus Namen) | 746 |
| `reward` | 210 | Cash (aus Namen) | 745 |
| `speed` | 11 | - | 728 |
| `weakness` | Langsam: halte Abstand und schneide. | - | 748 |
| `windup` | 0.7 | s (aus Namen) | 730 |
| `zone` | AbyssWreck | - | 725 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 723.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 700: Platz 19 von 40 (1 = meiste HP).
- Schaden 16: Platz 17 von 40.
- Vorwarnzeit 0.7 s: Platz 11 von 40 (1 = kuerzeste Warnung).
- Verhalten `chaser`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `chaser`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_JellyDrifter` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AbyssWreck]], [[EnemyService]]
