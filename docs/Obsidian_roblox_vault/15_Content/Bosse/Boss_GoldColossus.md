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

# Boss_GoldColossus

TL;DR: Goldener Koloss (Boss_GoldColossus): Boss in World, 150000 HP, 3 Phasen, Belohnung 15000 Cash, erster Sieg 90000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,250,180) | - | 516 |
| `body` | rgb(230,180,40) | - | 515 |
| `center` | (-300, 0.75, -580) | - | 512 |
| `firstBonus` | 90000 | Cash (aus Namen) | 519 |
| `home` | (-34, 0.75, -560) | - | 513 |
| `hp` | 150000 | HP (aus Namen) | 514 |
| `lootCount` | 3 | - | 522 |
| `lootName` | Gold-Herz | - | 520 |
| `lootValue` | 4000 | Cash (aus Namen) | 521 |
| `name` | Goldener Koloss | - | 510 |
| `respawn` | 900 | s (aus Namen) | 523 |
| `reward` | 15000 | Cash (aus Namen) | 518 |
| `shape` | golem | - | 517 |
| `zone` | World | - | 511 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 509.

## Phasen und Angriffe
### Phase 1: Glanz (ab 100 Prozent HP, Abklingzeit 2.7 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 24 | 11 | 1.1 | 1 |
| line | 24 | 8 | 1 | 1 |

### Phase 2: Muenzregen (ab 66 Prozent HP, Abklingzeit 2.3 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| rain | 22 | 6 | 1.1 | 12 |
| summon | 0 | 0 | 1 | 2 |

### Phase 3: Goldrausch (ab 33 Prozent HP, Abklingzeit 1.9 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 28 | 28 | 1.4 | 1 |
| rain | 26 | 7 | 0.9 | 12 |

Hoechster Einzelschaden: 28 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_GoldColossus` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], `Zone_World`, [[BossService]]
