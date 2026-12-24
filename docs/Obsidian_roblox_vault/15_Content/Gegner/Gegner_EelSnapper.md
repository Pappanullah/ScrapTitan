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

# Gegner_EelSnapper

TL;DR: Blitz-Aal (EelSnapper): Gegner in Tiefsee-Wrackfeld, Verhalten charger, 850 HP, 18 Schaden, Beute 250 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(230,255,80) | - | 792 |
| `aggro` | 60 | Studs (aus Namen) | 790 |
| `behavior` | charger | - | 784 |
| `body` | rgb(60,130,90) | - | 791 |
| `count` | 3 | - | 805 |
| `damage` | 18 | HP (aus Namen) | 787 |
| `group` | 1 | - | 807 |
| `hp` | 850 | HP (aus Namen) | 785 |
| `lootCount` | 1 | - | 802 |
| `lootName` | Aal-Spule | - | 800 |
| `lootValue` | 400 | Cash (aus Namen) | 801 |
| `name` | Blitz-Aal | - | 782 |
| `range` | 6 | Studs (aus Namen) | 789 |
| `respawn` | 40 | s (aus Namen) | 804 |
| `reward` | 250 | Cash (aus Namen) | 803 |
| `speed` | 15 | - | 786 |
| `weakness` | Tritt zur Seite, dann ist er wehrlos. | - | 806 |
| `windup` | 0.8 | s (aus Namen) | 788 |
| `zone` | AbyssWreck | - | 783 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 781.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 850: Platz 16 von 40 (1 = meiste HP).
- Schaden 18: Platz 9 von 40.
- Vorwarnzeit 0.8 s: Platz 17 von 40 (1 = kuerzeste Warnung).
- Verhalten `charger`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `charger`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (1x ball, 4x block).
- Blender-Modell `BB_EelSnapper` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AbyssWreck]], [[EnemyService]]
