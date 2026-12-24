---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: GearDesert
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_SpringJumper

TL;DR: Sprungfeder (SpringJumper): Gegner in Zahnrad-Wueste, Verhalten jumper, 140 HP, 12 Schaden, Beute 26 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,255,255) | - | 136 |
| `aggro` | 60 | Studs (aus Namen) | 134 |
| `behavior` | jumper | - | 128 |
| `body` | rgb(110,190,230) | - | 135 |
| `count` | 4 | - | 149 |
| `damage` | 12 | HP (aus Namen) | 131 |
| `group` | 1 | - | 151 |
| `hp` | 140 | HP (aus Namen) | 129 |
| `lootCount` | 1 | - | 146 |
| `lootName` | Sprungfeder | - | 144 |
| `lootValue` | 38 | Cash (aus Namen) | 145 |
| `name` | Sprungfeder | - | 126 |
| `range` | 6 | Studs (aus Namen) | 133 |
| `respawn` | 30 | s (aus Namen) | 148 |
| `reward` | 26 | Cash (aus Namen) | 147 |
| `speed` | 9 | - | 130 |
| `weakness` | Nach dem Sprung ist er kurz benommen: dann schneiden. | - | 150 |
| `windup` | 0.8 | s (aus Namen) | 132 |
| `zone` | GearDesert | - | 127 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 125.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 140: Platz 35 von 40 (1 = meiste HP).
- Schaden 12: Platz 26 von 40.
- Vorwarnzeit 0.8 s: Platz 17 von 40 (1 = kuerzeste Warnung).
- Verhalten `jumper`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `jumper`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x cyl).
- Blender-Modell `BB_SpringJumper` in [[AssetRegistry]]: ja.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_GearDesert]], [[EnemyService]]
