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

# Gegner_FusionHopper

TL;DR: Fusions-Huepfer (FusionHopper): Gegner in Reaktor-Kern, Verhalten jumper, 1900 HP, 20 Schaden, Beute 650 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,255,255) | - | 1194 |
| `aggro` | 60 | Studs (aus Namen) | 1192 |
| `behavior` | jumper | - | 1186 |
| `body` | rgb(255,90,160) | - | 1193 |
| `count` | 3 | - | 1207 |
| `damage` | 20 | HP (aus Namen) | 1189 |
| `group` | 1 | - | 1209 |
| `hp` | 1900 | HP (aus Namen) | 1187 |
| `lootCount` | 1 | - | 1204 |
| `lootName` | Fusions-Feder | - | 1202 |
| `lootValue` | 1000 | Cash (aus Namen) | 1203 |
| `name` | Fusions-Huepfer | - | 1184 |
| `range` | 7 | Studs (aus Namen) | 1191 |
| `respawn` | 40 | s (aus Namen) | 1206 |
| `reward` | 650 | Cash (aus Namen) | 1205 |
| `speed` | 13 | - | 1188 |
| `weakness` | Nach der Landung zuschlagen. | - | 1208 |
| `windup` | 0.8 | s (aus Namen) | 1190 |
| `zone` | ReactorCore | - | 1185 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 1183.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1900: Platz 5 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 0.8 s: Platz 17 von 40 (1 = kuerzeste Warnung).
- Verhalten `jumper`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `jumper`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x block).
- Blender-Modell `BB_FusionHopper` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_ReactorCore]], [[EnemyService]]
