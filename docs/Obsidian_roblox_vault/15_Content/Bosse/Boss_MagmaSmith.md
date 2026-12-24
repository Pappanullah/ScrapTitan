---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: LavaForge
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_MagmaSmith

TL;DR: Magma-Schmied (Boss_MagmaSmith): Boss in Lava-Schmiede, 75000 HP, 3 Phasen, Belohnung 5200 Cash, erster Sieg 22000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(255,130,30) | - | 239 |
| `body` | rgb(90,60,66) | - | 238 |
| `firstBonus` | 22000 | Cash (aus Namen) | 242 |
| `hp` | 75000 | HP (aus Namen) | 237 |
| `lootCount` | 3 | - | 245 |
| `lootName` | Schmiede-Glut | - | 243 |
| `lootValue` | 1000 | Cash (aus Namen) | 244 |
| `name` | Magma-Schmied | - | 235 |
| `respawn` | 220 | s (aus Namen) | 246 |
| `reward` | 5200 | Cash (aus Namen) | 241 |
| `shape` | smith | - | 240 |
| `zone` | LavaForge | - | 236 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 234.

## Phasen und Angriffe
### Phase 1: Hammerschlag (ab 100 Prozent HP, Abklingzeit 2.9 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 24 | 10 | 1.1 | 1 |
| wave | 24 | 26 | 1.6 | 1 |

### Phase 2: Funkenflug (ab 66 Prozent HP, Abklingzeit 2.5 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| rain | 22 | 6 | 1.2 | 10 |
| summon | 0 | 0 | 1 | 3 |

### Phase 3: Weissglut (ab 33 Prozent HP, Abklingzeit 2 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 28 | 28 | 1.4 | 1 |
| rain | 24 | 7 | 1 | 11 |
| line | 26 | 8 | 0.9 | 1 |

Hoechster Einzelschaden: 28 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_MagmaSmith` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_LavaForge]], [[BossService]]
