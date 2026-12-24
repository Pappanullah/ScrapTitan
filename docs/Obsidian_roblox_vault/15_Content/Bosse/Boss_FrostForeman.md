---
type: content
status: aktuell
beweisstufe: C
bereich: boss
zone: IceFactory
system: BossService
tags: [content/boss]
aliases: []
quelle: src/shared/config/BossConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Boss_FrostForeman

TL;DR: Frost-Vorarbeiter (Boss_FrostForeman): Boss in Eisfabrik, 48000 HP, 3 Phasen, Belohnung 3200 Cash, erster Sieg 14000.

## Werte (aus BossConfig, im Spiel geladen)
| Feld | Wert | Einheit | Zeile in BossConfig |
|---|---|---|---|
| `accent` | rgb(90,230,255) | - | 194 |
| `body` | rgb(130,160,200) | - | 193 |
| `firstBonus` | 14000 | Cash (aus Namen) | 197 |
| `hp` | 48000 | HP (aus Namen) | 192 |
| `lootCount` | 3 | - | 200 |
| `lootName` | Vorarbeiter-Helm | - | 198 |
| `lootValue` | 650 | Cash (aus Namen) | 199 |
| `name` | Frost-Vorarbeiter | - | 190 |
| `respawn` | 200 | s (aus Namen) | 201 |
| `reward` | 3200 | Cash (aus Namen) | 196 |
| `shape` | golem | - | 195 |
| `zone` | IceFactory | - | 191 |

Definition: `src/shared/config/BossConfig.luau` ab Zeile 189.

## Phasen und Angriffe
### Phase 1: Schichtbeginn (ab 100 Prozent HP, Abklingzeit 3 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| slam | 22 | 10 | 1.2 | 1 |
| line | 20 | 7 | 1.1 | 1 |

### Phase 2: Ueberstunden (ab 66 Prozent HP, Abklingzeit 2.6 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| summon | 0 | 0 | 1 | 3 |
| rain | 20 | 6 | 1.3 | 8 |

### Phase 3: Kaelteschock (ab 33 Prozent HP, Abklingzeit 2.1 s)
| Angriff | Schaden | Radius | Warnzeit s | Anzahl |
|---|---|---|---|---|
| wave | 26 | 28 | 1.5 | 1 |
| line | 24 | 8 | 0.9 | 1 |
| rain | 22 | 7 | 1 | 10 |

Hoechster Einzelschaden: 26 (Obergrenze `MAX_DAMAGE` 30, Test 32).

## Verhalten
Verhalten, Schild und Schwachpunkte: [[BossService]], [[BossPhaseConfig]] (drei Kampfphasen mit Schwelle und Tempo). Animation: [[BossAnimController]].

## Modell und Animation
- Blender-Modell `BB_Boss_FrostForeman` in [[AssetRegistry]]: ja.

## Siehe auch
[[Content_Uebersicht]], [[Bosse_Uebersicht]], [[BossConfig]], [[Konfig_Uebersicht]], [[Systeme_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Zone_IceFactory]], [[BossService]]
