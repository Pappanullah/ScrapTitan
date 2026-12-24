---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: Harbor
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_RustKraken

TL;DR: Tiefen-Krake (Boss_RustKraken): Boss in Schrotthafen, 9000 HP, 3 Phasen, Belohnung 500 Cash, erster Sieg 2000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,190,60) | - | 73 |
| `body` | rgb(196,84,60) | - | 72 |
| `firstBonus` | 2000 | Cash (aus Namen) | 76 |
| `hp` | 9000 | HP (aus Namen) | 71 |
| `lootCount` | 3 | - | 79 |
| `lootName` | Kraken-Niete | - | 77 |
| `lootValue` | 150 | Cash (aus Namen) | 78 |
| `name` | Tiefen-Krake | - | 69 |
| `respawn` | 120 | s (aus Namen) | 80 |
| `reward` | 500 | Cash (aus Namen) | 75 |
| `shape` | kraken | - | 74 |
| `zone` | Harbor | - | 70 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 68.

## Phasen und Angriffe
### Phase 1: Tentakel (ab 100 Prozent HP, Abklingzeit 3.2 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 16 | 8 | 1.2 | 1 |
| line | 18 | 5 | 1.1 | 1 |

### Phase 2: Tintenregen (ab 66 Prozent HP, Abklingzeit 2.8 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| rain | 16 | 6 | 1.4 | 6 |
| slam | 18 | 8 | 1.1 | 1 |

### Phase 3: Sturmflut (ab 33 Prozent HP, Abklingzeit 2.4 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 22 | 26 | 1.6 | 1 |
| rain | 18 | 6 | 1.2 | 8 |

Hoechster Einzelschaden: 22 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_RustKraken` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_Harbor]], [[BossService]]
