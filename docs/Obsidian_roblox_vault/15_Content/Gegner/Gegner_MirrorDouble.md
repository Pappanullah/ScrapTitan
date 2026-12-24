---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: NeonRuins
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_MirrorDouble

TL;DR: Spiegel-Roboter (MirrorDouble): Gegner in Neon-Stadt-Ruine, Verhalten chaser, 1100 HP, 18 Schaden, Beute 390 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(90,230,255) | - | 935 |
| `aggro` | 55 | Studs (aus Namen) | 933 |
| `behavior` | chaser | - | 927 |
| `body` | rgb(200,220,240) | - | 934 |
| `count` | 4 | - | 948 |
| `damage` | 18 | HP (aus Namen) | 930 |
| `group` | 1 | - | 950 |
| `hp` | 1100 | HP (aus Namen) | 928 |
| `lootCount` | 1 | - | 945 |
| `lootName` | Spiegel-Scherbe | - | 943 |
| `lootValue` | 640 | Cash (aus Namen) | 944 |
| `name` | Spiegel-Roboter | - | 925 |
| `range` | 5 | Studs (aus Namen) | 932 |
| `respawn` | 35 | s (aus Namen) | 947 |
| `reward` | 390 | Cash (aus Namen) | 946 |
| `speed` | 14 | - | 929 |
| `weakness` | Schnell, aber zerbrechlich. | - | 949 |
| `windup` | 0.6 | s (aus Namen) | 931 |
| `zone` | NeonRuins | - | 926 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 924.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1100: Platz 11 von 40 (1 = meiste HP).
- Schaden 18: Platz 9 von 40.
- Vorwarnzeit 0.6 s: Platz 7 von 40 (1 = kuerzeste Warnung).
- Verhalten `chaser`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `chaser`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x block).
- Blender-Modell `BB_MirrorDouble` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_NeonRuins]], [[EnemyService]]
