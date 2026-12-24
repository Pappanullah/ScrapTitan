---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Overhaul73Config.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Overhaul73Config

TL;DR: Live-Haertung: Cut-Multiplikator-Deckel, Rueckerstattung, Katapult-Verweilzeit, Audio-Mix, Perf-Budgets, Drohnen-Auto-Haul, Angebote und Duo-Challenge.

## Datei
`src/shared/config/Overhaul73Config.luau`, 105 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Konstanten, AUDIO_MIX mit 5 Kanaelen

## Abschnitte (Zahl der erkannten Skalare)
- `CUT_MULT_CAP`: 1
- `REFUND_PCT`: 1
- `REFUND_MAX`: 1
- `REFUND_MIN`: 1
- `REFUND_TTL_SEC`: 1
- `CATAPULT_DWELL_SEC`: 1
- `CATAPULT_DWELL_RADIUS`: 1
- `CATAPULT_LAND_FX_DELAY_SEC`: 1
- `Boss`: 1
- `Hit`: 1
- `Pickup`: 1
- `UI`: 1
- `Ambient`: 1
- `AUDIO_DUCK_MULT`: 1
- `PERF_PART_BUDGET_PER_MODEL`: 1
- `PERF_TOTAL_PART_WARN`: 1
- `AUTOHAUL_PCT`: 1
- `AUTOHAUL_COOLDOWN_SEC`: 1
- `AUTOHAUL_PAD_RADIUS`: 1
- `OFFER_GLOBAL_COOLDOWN_SEC`: 1
- `OFFER_JOIN_GRACE_SEC`: 1
- `OFFER_EXPIRE_SEC`: 1
- `CARRY_FULL_RATIO`: 1
- `UPGRADE_NUDGE_RATIO`: 1
- `DUO_WINDOW_SEC`: 1

## Werte (Zahlen, Schalter, Farben; erste 30 von 30 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `CUT_MULT_CAP` | `14.0` | 8 | Faktor oder Anteil? (aus Namen) | Obergrenze fuer die gesamte Cut-Multiplikatorkette (Cannon x Combo x Overdrive x Synergy ...) |
| `REFUND_PCT` | `0.5` | 11 | Faktor oder Anteil? (aus Namen) | EmergencySaveLoot erstattet einen Teil des zuletzt verlorenen Volatile-Cargo |
| `REFUND_MAX` | `400` | 12 | - |  |
| `REFUND_MIN` | `50` | 13 | - |  |
| `REFUND_TTL_SEC` | `90` | 14 | s (aus Namen) |  |
| `CATAPULT_DWELL_SEC` | `0.6` | 17 | s (aus Namen) | Katapult: Touch-Pad verlangt kurze Stehzeit (kein Auto-Launch beim Vorbeilaufen) |
| `CATAPULT_DWELL_RADIUS` | `6` | 18 | Studs (aus Namen) |  |
| `CATAPULT_LAND_FX_DELAY_SEC` | `0.15` | 19 | s (aus Namen) |  |
| `Boss` | `1.0` | 23 | - | Saeule 8: Audio-Mix. Lautstaerke-Hierarchie (relativ, 1.0 = lautestes Element) + Ducking |
| `Hit` | `0.85` | 24 | - |  |
| `Pickup` | `0.7` | 25 | - |  |
| `UI` | `0.55` | 26 | - |  |
| `Ambient` | `0.35` | 27 | - |  |
| `AUDIO_DUCK_MULT` | `0.45` | 29 | Faktor oder Anteil? (aus Namen) |  |
| `PERF_PART_BUDGET_PER_MODEL` | `400` | 32 | - | Saeule 9: Perf-Budgets (Audit-Report, kein Laufzeit-Zwang) |
| `PERF_TOTAL_PART_WARN` | `60000` | 33 | - |  |
| `AUTOHAUL_PCT` | `0.25` | 36 | Faktor oder Anteil? (aus Namen) | Saeule 4: Drohnen-Auto-Haul (echtes Abliefern auf dem Landing-Pad) |
| `AUTOHAUL_COOLDOWN_SEC` | `20` | 37 | s (aus Namen) |  |
| `AUTOHAUL_PAD_RADIUS` | `14` | 38 | Studs (aus Namen) |  |
| `OFFER_GLOBAL_COOLDOWN_SEC` | `90` | 41 | s (aus Namen) | Saeule 5: Kontext-Offers (fair: selten, nie direkt nach Join) |
| `OFFER_JOIN_GRACE_SEC` | `60` | 42 | s (aus Namen) |  |
| `OFFER_EXPIRE_SEC` | `10` | 43 | s (aus Namen) |  |
| `CARRY_FULL_RATIO` | `0.95` | 44 | - |  |
| `UPGRADE_NUDGE_RATIO` | `0.9` | 45 | - |  |
| `DUO_WINDOW_SEC` | `10` | 48 | s (aus Namen) | Saeule 6: Duo-Challenge (0 Persistenz) |
| `DUO_TARGET` | `3` | 49 | - |  |
| `DUO_DECAY_SEC` | `45` | 50 | s (aus Namen) |  |
| `DUO_REWARD_CASH` | `250` | 51 | Cash? (aus Namen) |  |
| `DUO_REWARD_XP` | `15` | 52 | Cash? (aus Namen) |  |
| `DUO_COOLDOWN_SEC` | `120` | 53 | s (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
