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

# Gegner_ClockMender

TL;DR: Uhrwerk-Heiler (ClockMender): Gegner in Zahnrad-Wueste, Verhalten mender, 110 HP, 0 Schaden, Beute 40 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(80,220,120) | - | 193 |
| `aggro` | 40 | Studs (aus Namen) | 191 |
| `behavior` | mender | - | 185 |
| `body` | rgb(240,220,150) | - | 192 |
| `count` | 2 | - | 205 |
| `damage` | 0 | HP (aus Namen) | 188 |
| `group` | 1 | - | 207 |
| `hp` | 110 | HP (aus Namen) | 186 |
| `lootCount` | 1 | - | 202 |
| `lootName` | Heiler-Uhr | - | 200 |
| `lootValue` | 52 | Cash (aus Namen) | 201 |
| `name` | Uhrwerk-Heiler | - | 183 |
| `range` | 40 | Studs (aus Namen) | 190 |
| `respawn` | 40 | s (aus Namen) | 204 |
| `reward` | 40 | Cash (aus Namen) | 203 |
| `speed` | 8 | - | 187 |
| `weakness` | Heilt andere Gegner: zuerst ihn zerlegen. | - | 206 |
| `windup` | 1 | s (aus Namen) | 189 |
| `zone` | GearDesert | - | 184 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 182.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 110: Platz 37 von 40 (1 = meiste HP).
- Schaden 0: Platz 37 von 40.
- Vorwarnzeit 1 s: Platz 29 von 40 (1 = kuerzeste Warnung).
- Verhalten `mender`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `mender`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (2x ball, 1x block, 1x cyl).
- Blender-Modell `BB_ClockMender` in [[AssetRegistry]]: ja.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_GearDesert]], [[EnemyService]]
