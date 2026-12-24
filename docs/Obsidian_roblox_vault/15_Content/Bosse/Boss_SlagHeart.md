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

# Boss_SlagHeart

TL;DR: Schlacken-Herz (Boss_SlagHeart): Boss in World, 70000 HP, 3 Phasen, Belohnung 6000 Cash, erster Sieg 28000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,120,40) | - | 562 |
| `body` | rgb(110,60,50) | - | 561 |
| `center` | (590, 0.75, -340) | - | 558 |
| `firstBonus` | 28000 | Cash (aus Namen) | 565 |
| `home` | (488, 0.75, -240) | - | 559 |
| `hp` | 70000 | HP (aus Namen) | 560 |
| `lootCount` | 3 | - | 568 |
| `lootName` | Schlacken-Kern | - | 566 |
| `lootValue` | 1600 | Cash (aus Namen) | 567 |
| `name` | Schlacken-Herz | - | 556 |
| `respawn` | 300 | s (aus Namen) | 569 |
| `reward` | 6000 | Cash (aus Namen) | 564 |
| `shape` | bogmother | - | 563 |
| `zone` | World | - | 557 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 555.

## Phasen und Angriffe
### Phase 1: Glimmen (ab 100 Prozent HP, Abklingzeit 2.8 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 22 | 10 | 1.1 | 1 |
| rain | 20 | 6 | 1.3 | 8 |

### Phase 2: Aufkochen (ab 66 Prozent HP, Abklingzeit 2.4 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 3 |
| line | 22 | 8 | 1 | 1 |

### Phase 3: Ausbruch (ab 33 Prozent HP, Abklingzeit 2 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 26 | 28 | 1.4 | 1 |
| rain | 24 | 7 | 1 | 11 |

Hoechster Einzelschaden: 26 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_SlagHeart` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], `Zone_World`, [[BossService]]
