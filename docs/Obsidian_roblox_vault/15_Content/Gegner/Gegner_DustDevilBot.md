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

# Gegner_DustDevilBot

TL;DR: Staubwirbel (DustDevilBot): Gegner in Zahnrad-Wueste, Verhalten charger, 180 HP, 14 Schaden, Beute 34 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,120,60) | - | 165 |
| `aggro` | 60 | Studs (aus Namen) | 163 |
| `behavior` | charger | - | 157 |
| `body` | rgb(180,150,110) | - | 164 |
| `count` | 4 | - | 177 |
| `damage` | 14 | HP (aus Namen) | 160 |
| `group` | 1 | - | 179 |
| `hp` | 180 | HP (aus Namen) | 158 |
| `lootCount` | 1 | - | 174 |
| `lootName` | Wirbel-Kern | - | 172 |
| `lootValue` | 48 | Cash (aus Namen) | 173 |
| `name` | Staubwirbel | - | 155 |
| `range` | 5 | Studs (aus Namen) | 162 |
| `respawn` | 35 | s (aus Namen) | 176 |
| `reward` | 34 | Cash (aus Namen) | 175 |
| `speed` | 10 | - | 159 |
| `weakness` | Er rennt gerade aus: weiche zur Seite aus, dann hat er Pause. | - | 178 |
| `windup` | 0.95 | s (aus Namen) | 161 |
| `zone` | GearDesert | - | 156 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 154.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 180: Platz 33 von 40 (1 = meiste HP).
- Schaden 14: Platz 22 von 40.
- Vorwarnzeit 0.95 s: Platz 27 von 40 (1 = kuerzeste Warnung).
- Verhalten `charger`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `charger`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (1x ball, 3x cyl).
- Blender-Modell `BB_DustDevilBot` in [[AssetRegistry]]: ja.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_GearDesert]], [[EnemyService]]
