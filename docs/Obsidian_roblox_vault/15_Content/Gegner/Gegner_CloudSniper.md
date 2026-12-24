---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: SkyArchipelago
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_CloudSniper

TL;DR: Wolken-Schuetze (CloudSniper): Gegner in Himmelsschiff-Archipel, Verhalten spitter, 640 HP, 18 Schaden, Beute 170 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(120,220,255) | - | 621 |
| `aggro` | 60 | Studs (aus Namen) | 619 |
| `behavior` | spitter | - | 613 |
| `body` | rgb(150,140,180) | - | 620 |
| `count` | 3 | - | 633 |
| `damage` | 18 | HP (aus Namen) | 616 |
| `group` | 1 | - | 635 |
| `hp` | 640 | HP (aus Namen) | 614 |
| `lootCount` | 1 | - | 630 |
| `lootName` | Fernglas-Linse | - | 628 |
| `lootValue` | 300 | Cash (aus Namen) | 629 |
| `name` | Wolken-Schuetze | - | 611 |
| `range` | 32 | Studs (aus Namen) | 618 |
| `respawn` | 45 | s (aus Namen) | 632 |
| `reward` | 170 | Cash (aus Namen) | 631 |
| `speed` | 6 | - | 615 |
| `weakness` | Lauf aus dem roten Kreis, dann heran. | - | 634 |
| `windup` | 1 | s (aus Namen) | 617 |
| `zone` | SkyArchipelago | - | 612 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 610.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 640: Platz 21 von 40 (1 = meiste HP).
- Schaden 18: Platz 9 von 40.
- Vorwarnzeit 1 s: Platz 29 von 40 (1 = kuerzeste Warnung).
- Verhalten `spitter`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `spitter`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (2x ball, 2x block).
- Blender-Modell `BB_CloudSniper` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_SkyArchipelago]], [[EnemyService]]
