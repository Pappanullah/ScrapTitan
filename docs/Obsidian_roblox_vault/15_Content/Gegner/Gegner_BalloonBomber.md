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

# Gegner_BalloonBomber

TL;DR: Ballon-Bomber (BalloonBomber): Gegner in Himmelsschiff-Archipel, Verhalten bloom, 780 HP, 18 Schaden, Beute 190 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,255,255) | - | 649 |
| `aggro` | 50 | Studs (aus Namen) | 647 |
| `behavior` | bloom | - | 641 |
| `body` | rgb(190,110,255) | - | 648 |
| `count` | 3 | - | 661 |
| `damage` | 18 | HP (aus Namen) | 644 |
| `group` | 1 | - | 663 |
| `hp` | 780 | HP (aus Namen) | 642 |
| `lootCount` | 1 | - | 658 |
| `lootName` | Ballon-Seide | - | 656 |
| `lootValue` | 320 | Cash (aus Namen) | 657 |
| `name` | Ballon-Bomber | - | 639 |
| `range` | 11 | Studs (aus Namen) | 646 |
| `respawn` | 50 | s (aus Namen) | 660 |
| `reward` | 190 | Cash (aus Namen) | 659 |
| `speed` | 8 | - | 643 |
| `weakness` | Sein Knall braucht lange: geh rechtzeitig weg. | - | 662 |
| `windup` | 1.2 | s (aus Namen) | 645 |
| `zone` | SkyArchipelago | - | 640 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 638.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 780: Platz 18 von 40 (1 = meiste HP).
- Schaden 18: Platz 9 von 40.
- Vorwarnzeit 1.2 s: Platz 39 von 40 (1 = kuerzeste Warnung).
- Verhalten `bloom`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `bloom`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (4x ball).
- Blender-Modell `BB_BalloonBomber` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_SkyArchipelago]], [[EnemyService]]
