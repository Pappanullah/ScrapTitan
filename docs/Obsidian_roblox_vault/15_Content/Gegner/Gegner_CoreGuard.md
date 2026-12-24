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

# Gegner_CoreGuard

TL;DR: Kern-Waechter (CoreGuard): Gegner in Reaktor-Kern, Verhalten tank, 5200 HP, 20 Schaden, Beute 900 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,220,60) | - | 1050 |
| `aggro` | 50 | Studs (aus Namen) | 1048 |
| `behavior` | tank | - | 1042 |
| `body` | rgb(90,90,110) | - | 1049 |
| `count` | 2 | - | 1063 |
| `damage` | 20 | HP (aus Namen) | 1045 |
| `group` | 1 | - | 1065 |
| `hp` | 5200 | HP (aus Namen) | 1043 |
| `lootCount` | 2 | - | 1060 |
| `lootName` | Waechter-Siegel | - | 1058 |
| `lootValue` | 1400 | Cash (aus Namen) | 1059 |
| `name` | Kern-Waechter | - | 1040 |
| `range` | 8 | Studs (aus Namen) | 1047 |
| `respawn` | 80 | s (aus Namen) | 1062 |
| `reward` | 900 | Cash (aus Namen) | 1061 |
| `speed` | 7 | - | 1044 |
| `weakness` | Der zaeheste Brocken: Ausruestung hilft. | - | 1064 |
| `windup` | 1 | s (aus Namen) | 1046 |
| `zone` | ReactorCore | - | 1041 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 1039.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 5200: Platz 1 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 1 s: Platz 29 von 40 (1 = kuerzeste Warnung).
- Verhalten `tank`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `tank`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (4x ball, 1x block).
- Blender-Modell `BB_CoreGuard` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_ReactorCore]], [[EnemyService]]
