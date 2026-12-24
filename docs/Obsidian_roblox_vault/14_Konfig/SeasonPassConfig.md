---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/SeasonPassConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# SeasonPassConfig

TL;DR: Saison-Pass mit 30 Stufen, XP-Kurve und Belohnungen.

## Datei
`src/shared/config/SeasonPassConfig.luau`, 79 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: REWARDS mit 30 Stufen

## Werte (Zahlen, Schalter, Farben; erste 1 von 1 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `MAX_TIER` | `30` | 13 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
