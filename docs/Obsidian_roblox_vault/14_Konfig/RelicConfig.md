---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/RelicConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# RelicConfig

TL;DR: Relikte mit Perk-Typ und Wert, Craft-Kosten und Ausruestungs-Limit.

## Datei
`src/shared/config/RelicConfig.luau`, 123 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: TYPES mit 4 Relikten, CRAFT_COST, MAX_EQUIPPED

## Werte (Zahlen, Schalter, Farben; erste 6 von 6 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `CRAFT_COST` | `600` | 17 | Cash? (aus Namen) |  |
| `MAX_EQUIPPED` | `3` | 18 | - |  |
| `PlasmaKondensator.baseValue` | `0.08` | 25 | - |  |
| `GravitationsGurt.baseValue` | `1.5` | 32 | - |  |
| `SaeureSchild.baseValue` | `0.08` | 39 | - |  |
| `AbyssalLinse.baseValue` | `0.10` | 46 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 16.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
