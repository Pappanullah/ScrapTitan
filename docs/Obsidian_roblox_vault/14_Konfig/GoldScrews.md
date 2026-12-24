---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/GoldScrews.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# GoldScrews

TL;DR: Zehn versteckte Goldschrauben mit Orten, Belohnung und Roboter-Freund-Stufen.

## Datei
`src/shared/config/GoldScrews.luau`, 46 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: POSITIONS (10), REWARD, ALL_REWARD, PET_AT

## Abschnitte (Zahl der erkannten Skalare)
- `REWARD`: 1
- `ALL_REWARD`: 1
- `PET_MAGNET`: 1

## Werte (Zahlen, Schalter, Farben; erste 3 von 3 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `REWARD` | `100` | 6 | Cash? (aus Namen) |  |
| `ALL_REWARD` | `2000` | 7 | Cash? (aus Namen) |  |
| `PET_MAGNET` | `3` | 11 | - | jede Stufe zieht Beute von etwas weiter an |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
