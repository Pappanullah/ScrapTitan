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

# Gegner_MudThief

TL;DR: Schlamm-Dieb (MudThief): Gegner in Saeure-Suempfe, Verhalten thief, 100 HP, 5 Schaden, Beute 30 Cash.

## Werte (aus EnemyConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in EnemyConfig |
|---|---|---|---|
| `accent` | rgb(255,205,60) | - | 333 |
| `aggro` | 55 | Studs (aus Namen) | 331 |
| `behavior` | thief | - | 325 |
| `body` | rgb(110,90,130) | - | 332 |
| `count` | 3 | - | 346 |
| `damage` | 5 | HP (aus Namen) | 328 |
| `group` | 1 | - | 348 |
| `hp` | 100 | HP (aus Namen) | 326 |
| `lootCount` | 1 | - | 343 |
| `lootName` | Diebes-Beutel | - | 341 |
| `lootValue` | 66 | Cash (aus Namen) | 342 |
| `name` | Schlamm-Dieb | - | 323 |
| `range` | 4.6 | Studs (aus Namen) | 330 |
| `respawn` | 40 | s (aus Namen) | 345 |
| `reward` | 30 | Cash (aus Namen) | 344 |
| `speed` | 17 | - | 327 |
| `weakness` | Klaut ein Beutestueck und flieht: erwische ihn, dann bekommst du es zurueck. | - | 347 |
| `windup` | 0.5 | s (aus Namen) | 329 |
| `zone` | AcidSwamp | - | 324 |

Definition: `src/shared/config/EnemyConfig.luau` ab Zeile 322.

## Einordnung (berechnet aus allen 40 Gegnern)
- HP 100: Platz 38 von 40 (1 = meiste HP).
- Schaden 5: Platz 36 von 40.
- Vorwarnzeit 0.5 s: Platz 1 von 40 (1 = kuerzeste Warnung).
- Verhalten `thief`: 4 Gegner dieser Art.

## Verhalten und Angriffe
Verhaltenstyp `thief`. Die Logik steht in [[EnemyService]], die Angriffs-Effekte in [[AttackFx]]. Test 31 verlangt je Gegner Beute, Warnzeit, Schwaeche und Verhalten.

## Modell und Animation
- Aufbau aus Code-Teilen: 5 Teile (3x ball, 2x block).
- Blender-Modell `BB_MudThief` in [[AssetRegistry]]: nein.
- Animation: keine Clip-Datei; Schalter `ENEMY_ANIMATIONS` ist aus ([[Schalter_Atlas]]).

## Siehe auch
[[Content_Uebersicht]], [[Gegner_Uebersicht]], [[EnemyConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AcidSwamp]], [[EnemyService]]
