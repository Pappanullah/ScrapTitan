---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Overhaul72Config.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Overhaul72Config

TL;DR: Gemeinsame Werte fuer Katapult, Titan-Kanone, Freundes-Bonus, Drohnen-Haul, Pitch-Zufall und Perf-Audit.

## Datei
`src/shared/config/Overhaul72Config.luau`, 98 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Konstanten und Funktionen

## Abschnitte (Zahl der erkannten Skalare)
- `CATAPULT_PAD_POS`: 1
- `CATAPULT_TARGET_POS`: 1
- `CATAPULT_COOLDOWN_SEC`: 1
- `CATAPULT_FLIGHT_TIME_SEC`: 1
- `CATAPULT_LAUNCH_ATTR_SEC`: 1
- `CATAPULT_MAX_DISTANCE`: 1
- `CATAPULT_FOV_KICK`: 1
- `CANNON_BUFF_SEC`: 1
- `CANNON_DROP_LIFETIME_SEC`: 1
- `CANNON_DAMAGE_MULT`: 1
- `CANNON_PICKUP_DISTANCE`: 1
- `FRIEND_FIRST_BONUS_PCT`: 1
- `FRIEND_EXTRA_BONUS_PCT`: 1
- `FRIEND_BONUS_CAP_PCT`: 1
- `DRONE_CARRY_BONUS_PER_TIER`: 1
- `DRONE_CARRY_BONUS_CAP`: 1
- `DRONE_AUTO_BANK_PCT`: 1
- `DRONE_AUTO_BANK_COOLDOWN_SEC`: 1
- `KO_OFFER_COOLDOWN_SEC`: 1
- `KO_OFFER_TTL_SEC`: 1
- `PITCH_MIN`: 1
- `PITCH_MAX`: 1
- `AUDIT_TOP_N`: 1
- `_lastPitchFactor`: 1

## Werte (Zahlen, Schalter, Farben; erste 24 von 24 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `CATAPULT_PAD_POS` | `Vector3.new(-30, 31, -152)` | 9 | - | Pillar 1: Hub-to-Pit Launch Catapult (Hub-Rand Y=31, Ziel Pit-Boden) |
| `CATAPULT_TARGET_POS` | `Vector3.new(-20, 3, -45)` | 10 | - |  |
| `CATAPULT_COOLDOWN_SEC` | `3.0` | 11 | s (aus Namen) |  |
| `CATAPULT_FLIGHT_TIME_SEC` | `1.5` | 12 | s (aus Namen) |  |
| `CATAPULT_LAUNCH_ATTR_SEC` | `2.5` | 13 | s (aus Namen) |  |
| `CATAPULT_MAX_DISTANCE` | `16` | 14 | Studs (aus Namen) |  |
| `CATAPULT_FOV_KICK` | `12` | 15 | - |  |
| `CANNON_BUFF_SEC` | `15` | 18 | s (aus Namen) | Pillar 2: Dropped Titan-Cannon |
| `CANNON_DROP_LIFETIME_SEC` | `25` | 19 | s (aus Namen) |  |
| `CANNON_DAMAGE_MULT` | `1.75` | 20 | Faktor oder Anteil? (aus Namen) |  |
| `CANNON_PICKUP_DISTANCE` | `16` | 21 | Studs (aus Namen) |  |
| `FRIEND_FIRST_BONUS_PCT` | `15` | 24 | Faktor oder Anteil? (aus Namen) | Pillar 3: Companion-Haul & Friend-Co-op |
| `FRIEND_EXTRA_BONUS_PCT` | `5` | 25 | Faktor oder Anteil? (aus Namen) |  |
| `FRIEND_BONUS_CAP_PCT` | `40` | 26 | Faktor oder Anteil? (aus Namen) |  |
| `DRONE_CARRY_BONUS_PER_TIER` | `0.10` | 27 | - |  |
| `DRONE_CARRY_BONUS_CAP` | `0.40` | 28 | - |  |
| `DRONE_AUTO_BANK_PCT` | `0.10` | 29 | Faktor oder Anteil? (aus Namen) |  |
| `DRONE_AUTO_BANK_COOLDOWN_SEC` | `20` | 30 | s (aus Namen) |  |
| `KO_OFFER_COOLDOWN_SEC` | `60` | 33 | s (aus Namen) | Pillar 4: K.O.-Offer |
| `KO_OFFER_TTL_SEC` | `90` | 34 | s (aus Namen) |  |
| `PITCH_MIN` | `0.92` | 37 | - | Pillar 5: Pitch-Randomisierung |
| `PITCH_MAX` | `1.08` | 38 | - |  |
| `AUDIT_TOP_N` | `10` | 50 | - |  |
| `_lastPitchFactor` | `1.0` | 52 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
