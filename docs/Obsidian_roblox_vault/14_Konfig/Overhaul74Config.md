---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Overhaul74Config.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Overhaul74Config

TL;DR: Katapult 2.0: Ziele, Rueckkehr-Pad, Flugbogen, Perfect Landing, Titan-Fenster, Assist- und Einladungs-Bonus.

## Datei
`src/shared/config/Overhaul74Config.luau`, 115 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: CATAPULT_TARGETS mit 3 Zielen, Funktionen

## Abschnitte (Zahl der erkannten Skalare)
- `id`: 3
- `label`: 3
- `pos`: 3
- `flight`: 3
- `RETURN_PAD_POS`: 1
- `RETURN_TARGET`: 1
- `RETURN_FLIGHT`: 1
- `TELEGRAPH_SEC`: 1
- `ARC_SAMPLES`: 1
- `ARC_SKIP_TAIL_SEC`: 1
- `TRAIL_MAX`: 1
- `PERFECT_RADIUS`: 1
- `PERFECT_COOLDOWN_SEC`: 1
- `PERFECT_XP`: 1
- `TITAN_WINDOW_MIN_GAP_SEC`: 1
- `TITAN_WINDOW_DURATION_SEC`: 1
- `TITAN_WINDOW_CUT_MULT`: 1
- `TITAN_WINDOW_MIN_PLAYERS`: 1
- `ASSIST_WINDOW_SEC`: 1
- `ASSIST_MAX_DISTANCE`: 1
- `ASSIST_CASH`: 1
- `ASSIST_COOLDOWN_SEC`: 1
- `INVITE_BONUS_CASH`: 1
- `TIER_UP_OFFER_KIND`: 1

## Werte (Zahlen, Schalter, Farben; erste 32 von 32 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `id` | `"PitCenter"` | 17 | - | Hub-Pad (-30,31,-152) -> Ziele. Server waehlt NUR per Index (nie Positionen vom Client). |
| `label` | `"PIT"` | 17 | - | Hub-Pad (-30,31,-152) -> Ziele. Server waehlt NUR per Index (nie Positionen vom Client). |
| `pos` | `Vector3.new(-20, 3, -45)` | 17 | - | Hub-Pad (-30,31,-152) -> Ziele. Server waehlt NUR per Index (nie Positionen vom Client). |
| `flight` | `1.5` | 17 | - | Hub-Pad (-30,31,-152) -> Ziele. Server waehlt NUR per Index (nie Positionen vom Client). |
| `id` | `"PitEast"` | 18 | - |  |
| `label` | `"PIT OST"` | 18 | - |  |
| `pos` | `Vector3.new(50, 3, -30)` | 18 | - |  |
| `flight` | `1.6` | 18 | - |  |
| `id` | `"RustCanyon"` | 20 | - |  |
| `label` | `"ROST-SCHLUCHT"` | 21 | - |  |
| `pos` | `Vector3.new(-200, 19.5, 0)` | 22 | - |  |
| `flight` | `1.9` | 23 | - |  |
| `RETURN_PAD_POS` | `Vector3.new(60, 1.4, -30)` | 28 | - | Rueckkehr-Pad im Pit (Anti-Softlock): Pit-Boden y=0.8 gemessen -> Hub-Boden y=31 |
| `RETURN_TARGET` | `Vector3.new(-10, 32, -152)` | 29 | - |  |
| `RETURN_FLIGHT` | `2.0` | 30 | - |  |
| `TELEGRAPH_SEC` | `0.35` | 32 | s (aus Namen) |  |
| `ARC_SAMPLES` | `48` | 33 | - |  |
| `ARC_SKIP_TAIL_SEC` | `0.2` | 34 | s (aus Namen) | letzte Sekundenbruchteile = Landung, kein Hindernis |
| `TRAIL_MAX` | `12` | 35 | - | Ghost-Trail-Parts (<= 24) |
| `PERFECT_RADIUS` | `6` | 38 | Studs (aus Namen) | Perfect Landing: kein Cash (Farm-Schutz), nur wenig Season-XP mit Cooldown |
| `PERFECT_COOLDOWN_SEC` | `60` | 39 | s (aus Namen) |  |
| `PERFECT_XP` | `3` | 40 | - |  |
| `TITAN_WINDOW_MIN_GAP_SEC` | `720` | 43 | s (aus Namen) | Titan-Fenster (Saeule 6.3): serverweit, rein per Attribut, 0 Persistenz |
| `TITAN_WINDOW_DURATION_SEC` | `60` | 44 | s (aus Namen) |  |
| `TITAN_WINDOW_CUT_MULT` | `1.3` | 45 | s (aus Namen) |  |
| `TITAN_WINDOW_MIN_PLAYERS` | `2` | 46 | s (aus Namen) |  |
| `ASSIST_WINDOW_SEC` | `8` | 49 | s (aus Namen) | Assist-Bonus (Saeule 6.1) |
| `ASSIST_MAX_DISTANCE` | `40` | 50 | Studs (aus Namen) |  |
| `ASSIST_CASH` | `60` | 51 | Cash? (aus Namen) |  |
| `ASSIST_COOLDOWN_SEC` | `30` | 52 | s (aus Namen) |  |
| `INVITE_BONUS_CASH` | `150` | 55 | Cash? (aus Namen) | Einladungs-Boost (Saeule 6.5): Cash-Bonus einmalig je Session und Paar |
| `TIER_UP_OFFER_KIND` | `"TierUp"` | 58 | - | Offer-Telemetrie / Tier-Up |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
