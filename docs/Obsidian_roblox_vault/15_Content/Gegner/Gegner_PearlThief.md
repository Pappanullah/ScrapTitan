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

# Gegner_PearlThief

TL;DR: Perlen-Dieb (PearlThief): Gegner in Tiefsee-Wrackfeld, Verhalten thief, 650 HP, 10 Schaden, Beute 300 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,245,210) | - | 849 |
| `aggro` | 60 | Studs (aus Namen) | 847 |
| `behavior` | thief | - | 841 |
| `body` | rgb(100,150,170) | - | 848 |
| `count` | 2 | - | 862 |
| `damage` | 10 | HP (aus Namen) | 844 |
| `group` | 1 | - | 864 |
| `hp` | 650 | HP (aus Namen) | 842 |
| `lootCount` | 1 | - | 859 |
| `lootName` | Perlen-Beutel | - | 857 |
| `lootValue` | 480 | Cash (aus Namen) | 858 |
| `name` | Perlen-Dieb | - | 839 |
| `range` | 5 | Studs (aus Namen) | 846 |
| `respawn` | 50 | s (aus Namen) | 861 |
| `reward` | 300 | Cash (aus Namen) | 860 |
| `speed` | 16 | - | 843 |
| `weakness` | Klaut Beute: schnapp ihn schnell. | - | 863 |
| `windup` | 0.7 | s (aus Namen) | 845 |
| `zone` | AbyssWreck | - | 840 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 838.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 650: Platz 20 von 40 (1 = meiste HP).
- Schaden 10: Platz 29 von 40.
- Vorwarnzeit 0.7 s: Platz 11 von 40 (1 = kuerzeste Warnung).
- Verhalten `thief`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `thief`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x block).
- Blender-Modell `BB_PearlThief` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AbyssWreck]], [[EnemyService]]
