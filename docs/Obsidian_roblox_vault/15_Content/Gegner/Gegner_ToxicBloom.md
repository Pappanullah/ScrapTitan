---
type: content
status: aktuell
beweisstufe: C
bereich: gegner
zone: AcidSwamp
system: EnemyService
tags: [content/gegner]
aliases: []
quelle: src/shared/config/EnemyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gegner_ToxicBloom

TL;DR: Giftbluete (ToxicBloom): Gegner in Saeure-Suempfe, Verhalten bloom, 200 HP, 12 Schaden, Beute 44 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,230,90) | - | 305 |
| `aggro` | 30 | Studs (aus Namen) | 303 |
| `behavior` | bloom | - | 297 |
| `body` | rgb(190,70,160) | - | 304 |
| `count` | 3 | - | 317 |
| `damage` | 12 | HP (aus Namen) | 300 |
| `group` | 1 | - | 319 |
| `hp` | 200 | HP (aus Namen) | 298 |
| `lootCount` | 2 | - | 314 |
| `lootName` | Giftpollen | - | 312 |
| `lootValue` | 70 | Cash (aus Namen) | 313 |
| `name` | Giftbluete | - | 295 |
| `range` | 13 | Studs (aus Namen) | 302 |
| `respawn` | 50 | s (aus Namen) | 316 |
| `reward` | 44 | Cash (aus Namen) | 315 |
| `speed` | 0 | - | 299 |
| `weakness` | Steht still: lauf aus dem roten Kreis, wenn er sich oeffnet. | - | 318 |
| `windup` | 1.3 | s (aus Namen) | 301 |
| `zone` | AcidSwamp | - | 296 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 294.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 200: Platz 32 von 40 (1 = meiste HP).
- Schaden 12: Platz 26 von 40.
- Vorwarnzeit 1.3 s: Platz 40 von 40 (1 = kuerzeste Warnung).
- Verhalten `bloom`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `bloom`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 4 Teile (3x ball, 1x cyl).
- Blender-Modell `BB_ToxicBloom` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AcidSwamp]], [[EnemyService]]
