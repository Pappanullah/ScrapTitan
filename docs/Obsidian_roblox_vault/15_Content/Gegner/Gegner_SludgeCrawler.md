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

# Gegner_SludgeCrawler

TL;DR: Schlammkriecher (SludgeCrawler): Gegner in Saeure-Suempfe, Verhalten swarm, 60 HP, 6 Schaden, Beute 10 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(160,240,80) | - | 221 |
| `aggro` | 50 | Studs (aus Namen) | 219 |
| `behavior` | swarm | - | 213 |
| `body` | rgb(96,130,60) | - | 220 |
| `count` | 3 | - | 232 |
| `damage` | 6 | HP (aus Namen) | 216 |
| `group` | 3 | - | 234 |
| `hp` | 60 | HP (aus Namen) | 214 |
| `lootCount` | 1 | - | 229 |
| `lootName` | Schleim-Klumpen | - | 227 |
| `lootValue` | 34 | Cash (aus Namen) | 228 |
| `name` | Schlammkriecher | - | 211 |
| `range` | 4.4 | Studs (aus Namen) | 218 |
| `respawn` | 30 | s (aus Namen) | 231 |
| `reward` | 10 | Cash (aus Namen) | 230 |
| `speed` | 11 | - | 215 |
| `weakness` | Kommen im Schwarm: weiche zurueck und schneide sie einzeln. | - | 233 |
| `windup` | 0.5 | s (aus Namen) | 217 |
| `zone` | AcidSwamp | - | 212 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 210.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 60: Platz 40 von 40 (1 = meiste HP).
- Schaden 6: Platz 35 von 40.
- Vorwarnzeit 0.5 s: Platz 1 von 40 (1 = kuerzeste Warnung).
- Verhalten `swarm`: 3 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `swarm`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 3 Teile (3x ball).
- Blender-Modell `BB_SludgeCrawler` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AcidSwamp]], [[EnemyService]]
