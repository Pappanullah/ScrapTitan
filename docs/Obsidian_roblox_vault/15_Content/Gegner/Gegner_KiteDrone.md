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

# Gegner_KiteDrone

TL;DR: Drachen-Drohne (KiteDrone): Gegner in Himmelsschiff-Archipel, Verhalten jumper, 520 HP, 15 Schaden, Beute 130 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,230,90) | - | 592 |
| `aggro` | 60 | Studs (aus Namen) | 590 |
| `behavior` | jumper | - | 584 |
| `body` | rgb(255,90,100) | - | 591 |
| `count` | 4 | - | 605 |
| `damage` | 15 | HP (aus Namen) | 587 |
| `group` | 1 | - | 607 |
| `hp` | 520 | HP (aus Namen) | 585 |
| `lootCount` | 1 | - | 602 |
| `lootName` | Drachen-Segel | - | 600 |
| `lootValue` | 220 | Cash (aus Namen) | 601 |
| `name` | Drachen-Drohne | - | 582 |
| `range` | 6 | Studs (aus Namen) | 589 |
| `respawn` | 35 | s (aus Namen) | 604 |
| `reward` | 130 | Cash (aus Namen) | 603 |
| `speed` | 12 | - | 586 |
| `weakness` | Nach dem Sprung ist sie kurz benommen. | - | 606 |
| `windup` | 0.8 | s (aus Namen) | 588 |
| `zone` | SkyArchipelago | - | 583 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 581.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 520: Platz 24 von 40 (1 = meiste HP).
- Schaden 15: Platz 20 von 40.
- Vorwarnzeit 0.8 s: Platz 17 von 40 (1 = kuerzeste Warnung).
- Verhalten `jumper`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `jumper`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_KiteDrone` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_SkyArchipelago]], [[EnemyService]]
