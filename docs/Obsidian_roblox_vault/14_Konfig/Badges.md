---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Badges.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Badges

TL;DR: Roblox-Abzeichen-Nummern des Spiels. 0 bedeutet nicht angelegt und wird uebersprungen.

## Datei
`src/shared/config/Badges.luau`, 10 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: 5 Eintraege

## Abschnitte (Zahl der erkannten Skalare)
- `FIRST_CUT`: 1
- `FIRST_UPGRADE`: 1
- `FERRIS_COIN`: 1
- `TRAMPOLINE_MASTER`: 1
- `TITAN_DOWN`: 1

## Werte (Zahlen, Schalter, Farben; erste 5 von 5 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `FIRST_CUT` | `2526713226028309` | 5 | - |  |
| `FIRST_UPGRADE` | `472557920584837` | 6 | - |  |
| `FERRIS_COIN` | `167230734674369` | 7 | - |  |
| `TRAMPOLINE_MASTER` | `464680355103247` | 8 | - |  |
| `TITAN_DOWN` | `99236047549831` | 9 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
