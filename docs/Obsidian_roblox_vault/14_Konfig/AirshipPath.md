---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/AirshipPath.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# AirshipPath

TL;DR: Flugbahn des Luftschiffs als Kreis um die Insel. Server und Client rechnen mit derselben Serverzeit.

## Datei
`src/shared/config/AirshipPath.luau`, 22 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: RADIUS 165, HEIGHT 62, PERIOD 100, Funktion at(t)

## Abschnitte (Zahl der erkannten Skalare)
- `RADIUS`: 1
- `HEIGHT`: 1
- `PERIOD`: 1

## Werte (Zahlen, Schalter, Farben; erste 3 von 3 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `RADIUS` | `165` | 6 | Studs (aus Namen) |  |
| `HEIGHT` | `62` | 7 | Studs (aus Namen) |  |
| `PERIOD` | `100` | 8 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
