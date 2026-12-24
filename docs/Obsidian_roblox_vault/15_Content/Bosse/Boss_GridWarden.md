---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: NeonRuins
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_GridWarden

TL;DR: Netz-Waechter (Boss_GridWarden): Boss in Neon-Stadt-Ruine, 280000 HP, 3 Phasen, Belohnung 18000 Cash, erster Sieg 80000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,70,200) | - | 374 |
| `body` | rgb(50,50,90) | - | 373 |
| `firstBonus` | 80000 | Cash (aus Namen) | 377 |
| `hp` | 280000 | HP (aus Namen) | 372 |
| `lootCount` | 3 | - | 380 |
| `lootName` | Netz-Schluessel | - | 378 |
| `lootValue` | 3600 | Cash (aus Namen) | 379 |
| `name` | Netz-Waechter | - | 370 |
| `respawn` | 280 | s (aus Namen) | 381 |
| `reward` | 18000 | Cash (aus Namen) | 376 |
| `shape` | smith | - | 375 |
| `zone` | NeonRuins | - | 371 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 369.

## Phasen und Angriffe
### Phase 1: Zugriff (ab 100 Prozent HP, Abklingzeit 2.6 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| line | 24 | 8 | 1 | 1 |
| rain | 22 | 6 | 1.2 | 8 |

### Phase 2: Firewall (ab 66 Prozent HP, Abklingzeit 2.2 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 3 |
| slam | 26 | 11 | 1 | 1 |

### Phase 3: Absturz (ab 33 Prozent HP, Abklingzeit 1.8 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| rain | 26 | 7 | 0.9 | 13 |
| wave | 28 | 28 | 1.3 | 1 |
| line | 28 | 8 | 0.8 | 1 |

Hoechster Einzelschaden: 28 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_GridWarden` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_NeonRuins]], [[BossService]]
