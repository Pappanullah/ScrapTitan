---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: ReactorCore
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_ShardSwarm

TL;DR: Splitter-Schwarm (ShardSwarm): Gegner in Reaktor-Kern, Verhalten swarm, 600 HP, 9 Schaden, Beute 200 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(90,230,255) | - | 1136 |
| `aggro` | 55 | Studs (aus Namen) | 1134 |
| `behavior` | swarm | - | 1128 |
| `body` | rgb(255,240,150) | - | 1135 |
| `count` | 3 | - | 1149 |
| `damage` | 9 | HP (aus Namen) | 1131 |
| `group` | 3 | - | 1151 |
| `hp` | 600 | HP (aus Namen) | 1129 |
| `lootCount` | 1 | - | 1146 |
| `lootName` | Kern-Splitter | - | 1144 |
| `lootValue` | 350 | Cash (aus Namen) | 1145 |
| `name` | Splitter-Schwarm | - | 1126 |
| `range` | 4 | Studs (aus Namen) | 1133 |
| `respawn` | 30 | s (aus Namen) | 1148 |
| `reward` | 200 | Cash (aus Namen) | 1147 |
| `speed` | 18 | - | 1130 |
| `weakness` | Viele kleine: eins nach dem anderen. | - | 1150 |
| `windup` | 0.5 | s (aus Namen) | 1132 |
| `zone` | ReactorCore | - | 1127 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 1125.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 600: Platz 22 von 40 (1 = meiste HP).
- Schaden 9: Platz 32 von 40.
- Vorwarnzeit 0.5 s: Platz 1 von 40 (1 = kuerzeste Warnung).
- Verhalten `swarm`: 3 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `swarm`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_ShardSwarm` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_ReactorCore]], [[EnemyService]]
