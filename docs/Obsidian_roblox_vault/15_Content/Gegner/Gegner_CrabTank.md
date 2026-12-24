---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: AbyssWreck
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_CrabTank

TL;DR: Panzer-Krabbe (CrabTank): Gegner in Tiefsee-Wrackfeld, Verhalten tank, 2600 HP, 20 Schaden, Beute 380 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,180,90) | - | 763 |
| `aggro` | 45 | Studs (aus Namen) | 761 |
| `behavior` | tank | - | 755 |
| `body` | rgb(190,80,70) | - | 762 |
| `count` | 2 | - | 776 |
| `damage` | 20 | HP (aus Namen) | 758 |
| `group` | 1 | - | 778 |
| `hp` | 2600 | HP (aus Namen) | 756 |
| `lootCount` | 2 | - | 773 |
| `lootName` | Scheren-Platte | - | 771 |
| `lootValue` | 520 | Cash (aus Namen) | 772 |
| `name` | Panzer-Krabbe | - | 753 |
| `range` | 8 | Studs (aus Namen) | 760 |
| `respawn` | 75 | s (aus Namen) | 775 |
| `reward` | 380 | Cash (aus Namen) | 774 |
| `speed` | 6 | - | 757 |
| `weakness` | Sehr zaeh: weiche der Schere aus. | - | 777 |
| `windup` | 1.1 | s (aus Namen) | 759 |
| `zone` | AbyssWreck | - | 754 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 752.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 2600: Platz 3 von 40 (1 = meiste HP).
- Schaden 20: Platz 1 von 40.
- Vorwarnzeit 1.1 s: Platz 34 von 40 (1 = kuerzeste Warnung).
- Verhalten `tank`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `tank`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (4x ball, 1x block).
- Blender-Modell `BB_CrabTank` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AbyssWreck]], [[EnemyService]]
