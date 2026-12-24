---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/BoostConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BoostConfig

TL;DR: Zeit-Beschleuniger (2x Geld oder Schnitt) und Wachstumspakete.

## Datei
`src/shared/config/BoostConfig.luau`, 104 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: BOOSTS mit 4 Eintraegen, GROWTH, MULTIPLIER 2, MAX_SECONDS 24h

## Abschnitte (Zahl der erkannten Skalare)
- ``: 19
- `key`: 4
- `kind`: 4
- `name`: 4
- `seconds`: 4
- `MULTIPLIER`: 1

## Werte (Zahlen, Schalter, Farben; erste 27 von 27 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `MULTIPLIER` | `2` | 28 | Faktor oder Anteil? (aus Namen) | Ein Beschleuniger verdoppelt. Zweimal kaufen verlaengert nur, verdoppelt nicht noch einmal. |
| `key` | `"BoostCash30"` | 32 | - |  |
| `kind` | `"cash"` | 32 | - |  |
| `name` | `"2x Geld, 30 Minuten"` | 32 | - |  |
| `seconds` | `1800` | 32 | s (aus Namen) |  |
| `key` | `"BoostCash120"` | 33 | - |  |
| `kind` | `"cash"` | 33 | - |  |
| `name` | `"2x Geld, 2 Stunden"` | 33 | - |  |
| `seconds` | `7200` | 33 | s (aus Namen) |  |
| `key` | `"BoostCut30"` | 34 | - |  |
| `kind` | `"cut"` | 34 | - |  |
| `name` | `"2x Schnitt, 30 Minuten"` | 34 | - |  |
| `seconds` | `1800` | 34 | s (aus Namen) |  |
| `key` | `"BoostCut120"` | 35 | - |  |
| `kind` | `"cut"` | 35 | - |  |
| `name` | `"2x Schnitt, 2 Stunden"` | 35 | - |  |
| `seconds` | `7200` | 35 | s (aus Namen) |  |
| `[1].needTitans` | `5` | 43 | - |  |
| `[1].cash` | `25000` | 44 | Cash? (aus Namen) |  |
| `[1].gear` | `30` | 45 | - |  |
| `[2].needTitans` | `12` | 51 | - |  |
| `[2].cash` | `150000` | 52 | Cash? (aus Namen) |  |
| `[2].sand` | `30` | 53 | - |  |
| `[2].moor` | `30` | 53 | - |  |
| `[3].needTitans` | `20` | 59 | - |  |
| `[3].cash` | `600000` | 60 | Cash? (aus Namen) |  |
| `[3].boss` | `10` | 61 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 9.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
