---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: AbyssWreck
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_LeviathanBell

TL;DR: Glocken-Leviathan (Boss_LeviathanBell): Boss in Tiefsee-Wrackfeld, 180000 HP, 3 Phasen, Belohnung 12000 Cash, erster Sieg 55000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(120,255,230) | - | 329 |
| `body` | rgb(40,90,130) | - | 328 |
| `firstBonus` | 55000 | Cash (aus Namen) | 332 |
| `hp` | 180000 | HP (aus Namen) | 327 |
| `lootCount` | 3 | - | 335 |
| `lootName` | Leviathan-Glocke | - | 333 |
| `lootValue` | 2400 | Cash (aus Namen) | 334 |
| `name` | Glocken-Leviathan | - | 325 |
| `respawn` | 260 | s (aus Namen) | 336 |
| `reward` | 12000 | Cash (aus Namen) | 331 |
| `shape` | kraken | - | 330 |
| `zone` | AbyssWreck | - | 326 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 324.

## Phasen und Angriffe
### Phase 1: Glockenschlag (ab 100 Prozent HP, Abklingzeit 2.8 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 24 | 11 | 1.1 | 1 |
| wave | 24 | 28 | 1.6 | 1 |

### Phase 2: Tiefenstrom (ab 66 Prozent HP, Abklingzeit 2.3 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 3 |
| line | 24 | 8 | 1 | 1 |

### Phase 3: Abgrund (ab 33 Prozent HP, Abklingzeit 1.9 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| rain | 26 | 7 | 1 | 12 |
| wave | 28 | 28 | 1.4 | 1 |
| line | 28 | 8 | 0.9 | 1 |

Hoechster Einzelschaden: 28 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_LeviathanBell` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AbyssWreck]], [[BossService]]
