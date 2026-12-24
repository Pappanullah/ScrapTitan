---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Unlocks.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Unlocks

TL;DR: Regelt, welche Menues und Stationen wann freigeschaltet werden, mit Hinweistexten fuer gesperrte Kacheln.

## Datei
`src/shared/config/Unlocks.luau`, 88 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: ORDER (8), NAMES, HINTS, WINDOWS

## Abschnitte (Zahl der erkannten Skalare)
- `Quests`: 4
- `Style`: 4
- `Drone`: 3
- `Skills`: 3
- `Index`: 3
- `Daily`: 3
- `Catapult`: 2
- `More`: 1
- `DroneFusion`: 1

## Werte (Zahlen, Schalter, Farben; erste 24 von 24 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `More` | `"Mehr"` | 18 | - |  |
| `Quests` | `"Aufgaben"` | 19 | - |  |
| `Drone` | `"Drohnen"` | 20 | - |  |
| `Style` | `"Stil"` | 21 | - |  |
| `Catapult` | `"Katapult"` | 22 | - |  |
| `Skills` | `"Skills"` | 23 | - |  |
| `Index` | `"Sammlung"` | 24 | - |  |
| `Daily` | `"Geschenk"` | 25 | - |  |
| `Quests` | `"2x verkaufen"` | 30 | - |  |
| `Drone` | `"3x verkaufen"` | 31 | - |  |
| `Style` | `"5x verkaufen"` | 32 | - |  |
| `Catapult` | `"1 Titan besiegen"` | 33 | - |  |
| `Skills` | `"1 Titan besiegen"` | 34 | - |  |
| `Index` | `"Seltenes Teil finden"` | 35 | - |  |
| `Daily` | `"Morgen wiederkommen"` | 36 | - |  |
| `Quests` | `"Quests"` | 41 | - |  |
| `DroneFusion` | `"Drone"` | 42 | - |  |
| `Style` | `"Style"` | 43 | - |  |
| `Skills` | `"Skills"` | 44 | - |  |
| `Index` | `"Index"` | 45 | - |  |
| `Daily` | `"Daily"` | 46 | - |  |
| `Quests` | `2` | 62 | - | Verkaeufe bis zur Freischaltung; die Kachel zeigt, wie viele noch fehlen |
| `Drone` | `3` | 62 | - | Verkaeufe bis zur Freischaltung; die Kachel zeigt, wie viele noch fehlen |
| `Style` | `5` | 62 | - | Verkaeufe bis zur Freischaltung; die Kachel zeigt, wie viele noch fehlen |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
