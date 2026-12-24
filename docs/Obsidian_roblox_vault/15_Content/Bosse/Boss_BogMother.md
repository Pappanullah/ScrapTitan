---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: AcidSwamp
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_BogMother

TL;DR: Moor-Mutter (Boss_BogMother): Boss in Saeure-Suempfe, 30000 HP, 3 Phasen, Belohnung 1800 Cash, erster Sieg 8000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(190,90,255) | - | 151 |
| `body` | rgb(70,130,80) | - | 150 |
| `firstBonus` | 8000 | Cash (aus Namen) | 154 |
| `hp` | 30000 | HP (aus Namen) | 149 |
| `lootCount` | 3 | - | 157 |
| `lootName` | Mutter-Spore | - | 155 |
| `lootValue` | 400 | Cash (aus Namen) | 156 |
| `name` | Moor-Mutter | - | 147 |
| `respawn` | 180 | s (aus Namen) | 158 |
| `reward` | 1800 | Cash (aus Namen) | 153 |
| `shape` | bog | - | 152 |
| `zone` | AcidSwamp | - | 148 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 146.

## Phasen und Angriffe
### Phase 1: Schlamm (ab 100 Prozent HP, Abklingzeit 3 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 20 | 9 | 1.2 | 1 |
| rain | 18 | 6 | 1.4 | 5 |

### Phase 2: Brut (ab 66 Prozent HP, Abklingzeit 2.6 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 4 |
| rain | 20 | 6 | 1.2 | 8 |
| line | 22 | 6 | 1 | 1 |

### Phase 3: Gift-Zorn (ab 33 Prozent HP, Abklingzeit 2.1 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 26 | 28 | 1.5 | 1 |
| rain | 22 | 7 | 1 | 10 |
| slam | 24 | 10 | 0.9 | 1 |

Hoechster Einzelschaden: 26 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_BogMother` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_AcidSwamp]], [[BossService]]
