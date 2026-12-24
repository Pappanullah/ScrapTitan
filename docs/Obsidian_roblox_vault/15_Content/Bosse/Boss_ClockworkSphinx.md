---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: GearDesert
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_ClockworkSphinx

TL;DR: Uhrwerk-Sphinx (Boss_ClockworkSphinx): Boss in Zahnrad-Wueste, 18000 HP, 3 Phasen, Belohnung 900 Cash, erster Sieg 4000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(60,200,255) | - | 108 |
| `body` | rgb(226,170,60) | - | 107 |
| `firstBonus` | 4000 | Cash (aus Namen) | 111 |
| `hp` | 18000 | HP (aus Namen) | 106 |
| `lootCount` | 3 | - | 114 |
| `lootName` | Sphinx-Zahnrad | - | 112 |
| `lootValue` | 250 | Cash (aus Namen) | 113 |
| `name` | Uhrwerk-Sphinx | - | 104 |
| `respawn` | 150 | s (aus Namen) | 115 |
| `reward` | 900 | Cash (aus Namen) | 110 |
| `shape` | sphinx | - | 109 |
| `zone` | GearDesert | - | 105 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 103.

## Phasen und Angriffe
### Phase 1: Zeiger (ab 100 Prozent HP, Abklingzeit 3 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| line | 18 | 6 | 1.1 | 1 |
| slam | 20 | 9 | 1.2 | 1 |

### Phase 2: Uhrwerk (ab 66 Prozent HP, Abklingzeit 2.7 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 3 |
| line | 20 | 6 | 1 | 1 |
| rain | 18 | 6 | 1.3 | 5 |

### Phase 3: Mitternacht (ab 33 Prozent HP, Abklingzeit 2.2 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 24 | 28 | 1.6 | 1 |
| rain | 20 | 6 | 1.1 | 9 |
| line | 22 | 6 | 0.9 | 1 |

Hoechster Einzelschaden: 24 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_ClockworkSphinx` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_GearDesert]], [[BossService]]
