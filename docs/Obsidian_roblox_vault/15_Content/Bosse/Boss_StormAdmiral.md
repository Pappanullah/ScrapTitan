---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: SkyArchipelago
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_StormAdmiral

TL;DR: Sturm-Admiral (Boss_StormAdmiral): Boss in Himmelsschiff-Archipel, 115000 HP, 3 Phasen, Belohnung 8000 Cash, erster Sieg 35000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,220,80) | - | 284 |
| `body` | rgb(80,90,150) | - | 283 |
| `firstBonus` | 35000 | Cash (aus Namen) | 287 |
| `hp` | 115000 | HP (aus Namen) | 282 |
| `lootCount` | 3 | - | 290 |
| `lootName` | Admirals-Kompass | - | 288 |
| `lootValue` | 1500 | Cash (aus Namen) | 289 |
| `name` | Sturm-Admiral | - | 280 |
| `respawn` | 240 | s (aus Namen) | 291 |
| `reward` | 8000 | Cash (aus Namen) | 286 |
| `shape` | ship | - | 285 |
| `zone` | SkyArchipelago | - | 281 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 279.

## Phasen und Angriffe
### Phase 1: Kanonade (ab 100 Prozent HP, Abklingzeit 2.8 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| rain | 22 | 6 | 1.3 | 7 |
| line | 24 | 7 | 1 | 1 |

### Phase 2: Enterkommando (ab 66 Prozent HP, Abklingzeit 2.4 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 3 |
| slam | 26 | 10 | 1 | 1 |

### Phase 3: Orkan (ab 33 Prozent HP, Abklingzeit 1.9 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 28 | 28 | 1.4 | 1 |
| rain | 26 | 7 | 0.9 | 12 |
| line | 28 | 8 | 0.8 | 1 |

Hoechster Einzelschaden: 28 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_StormAdmiral` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_SkyArchipelago]], [[BossService]]
