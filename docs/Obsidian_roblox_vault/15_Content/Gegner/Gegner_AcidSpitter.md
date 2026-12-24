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

# Gegner_AcidSpitter

TL;DR: Saeurespucker (AcidSpitter): Gegner in Saeure-Suempfe, Verhalten spitter, 130 HP, 14 Schaden, Beute 36 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(190,255,60) | - | 248 |
| `aggro` | 55 | Studs (aus Namen) | 246 |
| `behavior` | spitter | - | 240 |
| `body` | rgb(70,150,80) | - | 247 |
| `count` | 4 | - | 261 |
| `damage` | 14 | HP (aus Namen) | 243 |
| `group` | 1 | - | 263 |
| `hp` | 130 | HP (aus Namen) | 241 |
| `lootCount` | 1 | - | 258 |
| `lootName` | Saeure-Beutel | - | 256 |
| `lootValue` | 62 | Cash (aus Namen) | 257 |
| `name` | Saeurespucker | - | 238 |
| `range` | 28 | Studs (aus Namen) | 245 |
| `respawn` | 35 | s (aus Namen) | 260 |
| `reward` | 36 | Cash (aus Namen) | 259 |
| `speed` | 8 | - | 242 |
| `weakness` | Das rote Zeichen zeigt, wo es einschlaegt: einfach weitergehen. | - | 262 |
| `windup` | 1.1 | s (aus Namen) | 244 |
| `zone` | AcidSwamp | - | 239 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 237.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 130: Platz 36 von 40 (1 = meiste HP).
- Schaden 14: Platz 22 von 40.
- Vorwarnzeit 1.1 s: Platz 34 von 40 (1 = kuerzeste Warnung).
- Verhalten `spitter`: 5 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `spitter`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (2x ball, 2x block, 1x cyl).
- Blender-Modell `BB_AcidSpitter` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AcidSwamp]], [[EnemyService]]
