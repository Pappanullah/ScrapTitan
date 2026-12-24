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

# Gegner_SandSkitter

TL;DR: Sandflitzer (SandSkitter): Gegner in Zahnrad-Wueste, Verhalten chaser, 90 HP, 8 Schaden, Beute 14 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,232,150) | - | 77 |
| `aggro` | 55 | Studs (aus Namen) | 75 |
| `behavior` | chaser | - | 69 |
| `body` | rgb(226,170,70) | - | 76 |
| `count` | 6 | - | 91 |
| `damage` | 8 | HP (aus Namen) | 72 |
| `group` | 1 | - | 93 |
| `hp` | 90 | HP (aus Namen) | 70 |
| `lootCount` | 1 | - | 88 |
| `lootName` | Sandflitzer-Teil | - | 86 |
| `lootValue` | 22 | Cash (aus Namen) | 87 |
| `name` | Sandflitzer | - | 67 |
| `range` | 5 | Studs (aus Namen) | 74 |
| `respawn` | 25 | s (aus Namen) | 90 |
| `reward` | 14 | Cash (aus Namen) | 89 |
| `speed` | 15 | - | 71 |
| `weakness` | Schnell, aber zerbrechlich: Schneide ihn, bevor er zuschlaegt. | - | 92 |
| `windup` | 0.55 | s (aus Namen) | 73 |
| `zone` | GearDesert | - | 68 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 66.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 90: Platz 39 von 40 (1 = meiste HP).
- Schaden 8: Platz 33 von 40.
- Vorwarnzeit 0.55 s: Platz 5 von 40 (1 = kuerzeste Warnung).
- Verhalten `chaser`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `chaser`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 6 Teile (2x ball, 4x block).
- Blender-Modell `BB_SandSkitter` in [[AssetRegistry]]: ja.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_GearDesert]], [[EnemyService]]
