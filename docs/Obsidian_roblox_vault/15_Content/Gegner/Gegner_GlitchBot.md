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

# Gegner_GlitchBot

TL;DR: Glitch-Bot (GlitchBot): Gegner in Neon-Stadt-Ruine, Verhalten jumper, 1200 HP, 18 Schaden, Beute 360 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,70,200) | - | 878 |
| `aggro` | 60 | Studs (aus Namen) | 876 |
| `behavior` | jumper | - | 870 |
| `body` | rgb(60,60,90) | - | 877 |
| `count` | 4 | - | 891 |
| `damage` | 18 | HP (aus Namen) | 873 |
| `group` | 1 | - | 893 |
| `hp` | 1200 | HP (aus Namen) | 871 |
| `lootCount` | 1 | - | 888 |
| `lootName` | Fehler-Chip | - | 886 |
| `lootValue` | 600 | Cash (aus Namen) | 887 |
| `name` | Glitch-Bot | - | 868 |
| `range` | 6 | Studs (aus Namen) | 875 |
| `respawn` | 35 | s (aus Namen) | 890 |
| `reward` | 360 | Cash (aus Namen) | 889 |
| `speed` | 13 | - | 872 |
| `weakness` | Nach dem Sprung ist er kurz benommen. | - | 892 |
| `windup` | 0.8 | s (aus Namen) | 874 |
| `zone` | NeonRuins | - | 869 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 867.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 1200: Platz 10 von 40 (1 = meiste HP).
- Schaden 18: Platz 9 von 40.
- Vorwarnzeit 0.8 s: Platz 17 von 40 (1 = kuerzeste Warnung).
- Verhalten `jumper`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `jumper`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (1x ball, 4x block).
- Blender-Modell `BB_GlitchBot` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_NeonRuins]], [[EnemyService]]
