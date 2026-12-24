---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: ReactorCore
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_CoreSovereign

TL;DR: Kern-Herrscher (Boss_CoreSovereign): Boss in Reaktor-Kern, 600000 HP, 3 Phasen, Belohnung 40000 Cash, erster Sieg 200000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,220,60) | - | 419 |
| `body` | rgb(90,80,100) | - | 418 |
| `firstBonus` | 200000 | Cash (aus Namen) | 422 |
| `hp` | 600000 | HP (aus Namen) | 417 |
| `lootCount` | 3 | - | 425 |
| `lootName` | Herrscher-Kern | - | 423 |
| `lootValue` | 9000 | Cash (aus Namen) | 424 |
| `name` | Kern-Herrscher | - | 415 |
| `respawn` | 420 | s (aus Namen) | 426 |
| `reward` | 40000 | Cash (aus Namen) | 421 |
| `shape` | core | - | 420 |
| `zone` | ReactorCore | - | 416 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 414.

## Phasen und Angriffe
### Phase 1: Erwachen (ab 100 Prozent HP, Abklingzeit 2.7 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 26 | 12 | 1.1 | 1 |
| rain | 24 | 7 | 1.2 | 9 |
| line | 26 | 8 | 1 | 1 |

### Phase 2: Kettenreaktion (ab 66 Prozent HP, Abklingzeit 2.2 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 3 |
| wave | 28 | 28 | 1.5 | 1 |
| rain | 26 | 7 | 1 | 11 |

### Phase 3: Kernschmelze (ab 33 Prozent HP, Abklingzeit 1.6 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 30 | 28 | 1.3 | 1 |
| rain | 28 | 7 | 0.9 | 14 |
| line | 30 | 9 | 0.8 | 1 |
| summon | 0 | 0 | 1 | 2 |

Hoechster Einzelschaden: 30 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_CoreSovereign` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_ReactorCore]], [[BossService]]
