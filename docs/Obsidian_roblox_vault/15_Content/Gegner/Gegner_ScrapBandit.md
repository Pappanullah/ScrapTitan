---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: NeonRuins
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_ScrapBandit

TL;DR: Neon-Bandit (ScrapBandit): Gegner in Neon-Stadt-Ruine, Verhalten thief, 1100 HP, 12 Schaden, Beute 480 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,220,70) | - | 1021 |
| `aggro` | 60 | Studs (aus Namen) | 1019 |
| `behavior` | thief | - | 1013 |
| `body` | rgb(150,60,180) | - | 1020 |
| `count` | 2 | - | 1034 |
| `damage` | 12 | HP (aus Namen) | 1016 |
| `group` | 1 | - | 1036 |
| `hp` | 1100 | HP (aus Namen) | 1014 |
| `lootCount` | 1 | - | 1031 |
| `lootName` | Banden-Beute | - | 1029 |
| `lootValue` | 800 | Cash (aus Namen) | 1030 |
| `name` | Neon-Bandit | - | 1011 |
| `range` | 5 | Studs (aus Namen) | 1018 |
| `respawn` | 55 | s (aus Namen) | 1033 |
| `reward` | 480 | Cash (aus Namen) | 1032 |
| `speed` | 16 | - | 1015 |
| `weakness` | Klaut Beute: nicht entwischen lassen. | - | 1035 |
| `windup` | 0.7 | s (aus Namen) | 1017 |
| `zone` | NeonRuins | - | 1012 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 1010.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1100: Platz 11 von 40 (1 = meiste HP).
- Schaden 12: Platz 26 von 40.
- Vorwarnzeit 0.7 s: Platz 11 von 40 (1 = kuerzeste Warnung).
- Verhalten `thief`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `thief`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x block).
- Blender-Modell `BB_ScrapBandit` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_NeonRuins]], [[EnemyService]]
