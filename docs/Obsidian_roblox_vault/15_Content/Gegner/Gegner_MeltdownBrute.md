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

# Gegner_MeltdownBrute

TL;DR: Schmelz-Brocken (MeltdownBrute): Gegner in Reaktor-Kern, Verhalten bloom, 2800 HP, 20 Schaden, Beute 750 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,140,30) | - | 1108 |
| `aggro` | 45 | Studs (aus Namen) | 1106 |
| `behavior` | bloom | - | 1100 |
| `body` | rgb(120,70,50) | - | 1107 |
| `count` | 3 | - | 1120 |
| `damage` | 20 | HP (aus Namen) | 1103 |
| `group` | 1 | - | 1122 |
| `hp` | 2800 | HP (aus Namen) | 1101 |
| `lootCount` | 1 | - | 1117 |
| `lootName` | Schmelz-Klumpen | - | 1115 |
| `lootValue` | 1200 | Cash (aus Namen) | 1116 |
| `name` | Schmelz-Brocken | - | 1098 |
| `range` | 11 | Studs (aus Namen) | 1105 |
| `respawn` | 55 | s (aus Namen) | 1119 |
| `reward` | 750 | Cash (aus Namen) | 1118 |
| `speed` | 6 | - | 1102 |
| `weakness` | Raus aus dem Kreis, bevor er platzt. | - | 1121 |
| `windup` | 1.1 | s (aus Namen) | 1104 |
| `zone` | ReactorCore | - | 1099 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 1097.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 2800: Platz 2 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 1.1 s: Platz 34 von 40 (1 = kuerzeste Warnung).
- Verhalten `bloom`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `bloom`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (4x ball).
- Blender-Modell `BB_MeltdownBrute` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_ReactorCore]], [[EnemyService]]
