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

# Gegner_CogBeetle

TL;DR: Zahnrad-Kaefer (CogBeetle): Gegner in Zahnrad-Wueste, Verhalten tank, 420 HP, 15 Schaden, Beute 55 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(226,160,48) | - | 107 |
| `aggro` | 45 | Studs (aus Namen) | 105 |
| `behavior` | tank | - | 99 |
| `body` | rgb(200,98,56) | - | 106 |
| `count` | 3 | - | 120 |
| `damage` | 15 | HP (aus Namen) | 102 |
| `group` | 1 | - | 122 |
| `hp` | 420 | HP (aus Namen) | 100 |
| `lootCount` | 2 | - | 117 |
| `lootName` | Kaefer-Zahnrad | - | 115 |
| `lootValue` | 60 | Cash (aus Namen) | 116 |
| `name` | Zahnrad-Kaefer | - | 97 |
| `range` | 7 | Studs (aus Namen) | 104 |
| `respawn` | 45 | s (aus Namen) | 119 |
| `reward` | 55 | Cash (aus Namen) | 118 |
| `speed` | 7 | - | 101 |
| `weakness` | Langsam: laufe im Kreis und schneide, waehrend er zielt. | - | 121 |
| `windup` | 0.9 | s (aus Namen) | 103 |
| `zone` | GearDesert | - | 98 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 96.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 420: Platz 26 von 40 (1 = meiste HP).
- Schaden 15: Platz 20 von 40.
- Vorwarnzeit 0.9 s: Platz 25 von 40 (1 = kuerzeste Warnung).
- Verhalten `tank`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `tank`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_CogBeetle` in [[AssetRegistry]]: ja.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_GearDesert]], [[EnemyService]]
