---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: World
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_SkyWhale

TL;DR: Himmels-Wal (Boss_SkyWhale): Boss in World, 900000 HP, 3 Phasen, Belohnung 25000 Cash, erster Sieg 120000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,250,240) | - | 469 |
| `body` | rgb(90,140,220) | - | 468 |
| `center` | (280, 0.75, -580) | - | 465 |
| `firstBonus` | 120000 | Cash (aus Namen) | 472 |
| `home` | (-60, 0.75, -96) | - | 466 |
| `hp` | 900000 | HP (aus Namen) | 467 |
| `lootCount` | 3 | - | 475 |
| `lootName` | Wal-Gesang | - | 473 |
| `lootValue` | 5000 | Cash (aus Namen) | 474 |
| `name` | Himmels-Wal | - | 463 |
| `respawn` | 1200 | s (aus Namen) | 476 |
| `reward` | 25000 | Cash (aus Namen) | 471 |
| `shape` | whale | - | 470 |
| `zone` | World | - | 464 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 462.

## Phasen und Angriffe
### Phase 1: Schatten (ab 100 Prozent HP, Abklingzeit 2.8 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 24 | 12 | 1.3 | 1 |
| rain | 22 | 7 | 1.3 | 9 |

### Phase 2: Flossenschlag (ab 66 Prozent HP, Abklingzeit 2.4 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 26 | 28 | 1.6 | 1 |
| line | 26 | 9 | 1.1 | 1 |

### Phase 3: Sturzflug (ab 33 Prozent HP, Abklingzeit 2 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 30 | 14 | 0.9 | 1 |
| rain | 26 | 7 | 1 | 12 |
| wave | 28 | 28 | 1.4 | 1 |

Hoechster Einzelschaden: 30 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_SkyWhale` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], `Zone_World`, [[BossService]]
