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

# Gegner_RodCharger

TL;DR: Brennstab-Ramme (RodCharger): Gegner in Reaktor-Kern, Verhalten charger, 2200 HP, 20 Schaden, Beute 700 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,250,120) | - | 1165 |
| `aggro` | 60 | Studs (aus Namen) | 1163 |
| `behavior` | charger | - | 1157 |
| `body` | rgb(110,200,90) | - | 1164 |
| `count` | 3 | - | 1178 |
| `damage` | 20 | HP (aus Namen) | 1160 |
| `group` | 1 | - | 1180 |
| `hp` | 2200 | HP (aus Namen) | 1158 |
| `lootCount` | 1 | - | 1175 |
| `lootName` | Brennstab | - | 1173 |
| `lootValue` | 1100 | Cash (aus Namen) | 1174 |
| `name` | Brennstab-Ramme | - | 1155 |
| `range` | 7 | Studs (aus Namen) | 1162 |
| `respawn` | 45 | s (aus Namen) | 1177 |
| `reward` | 700 | Cash (aus Namen) | 1176 |
| `speed` | 15 | - | 1159 |
| `weakness` | Zur Seite, wenn das Zeichen kommt. | - | 1179 |
| `windup` | 0.85 | s (aus Namen) | 1161 |
| `zone` | ReactorCore | - | 1156 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 1154.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 2200: Platz 4 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 0.85 s: Platz 23 von 40 (1 = kuerzeste Warnung).
- Verhalten `charger`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `charger`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (1x ball, 4x block).
- Blender-Modell `BB_RodCharger` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_ReactorCore]], [[EnemyService]]
