---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/Upgrades.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Upgrades

TL;DR: Die fuenf Spieler-Upgrades (Staerke, Tragkraft, Tempo, Dock-Schild, Magnet) mit Stufenwerten und Kosten.

## Datei
`src/shared/config/Upgrades.luau`, 158 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: DEFINITIONS mit 5 Upgrades

## Werte (Zahlen, Schalter, Farben; erste 10 von 10 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `DEFINITIONS.CutterPower.values` | `[25, 40, 60, 90, 130, 185, 260, 360, 440, 540, 660, 800, 960, 1150, 1380, 1650] (16 Werte)` | 33 | - |  |
| `DEFINITIONS.CutterPower.costs` | `[0, 50, 140, 320, 700, 1500, 3600, 8500, 20000, 40000, 75000, 130000, 220000, 360000, 600000, 1000000] (16 Werte)` | 51 | Cash? (aus Namen) |  |
| `DEFINITIONS.CarryCapacity.values` | `[30, 50, 75, 110, 160, 230, 320] (7 Werte)` | 75 | - | dafuer; weitere Stufen haetten nur Geld gekostet und nichts gebracht. |
| `DEFINITIONS.CarryCapacity.costs` | `[0, 60, 160, 380, 820, 1750, 4000] (7 Werte)` | 76 | Cash? (aus Namen) |  |
| `DEFINITIONS.WalkSpeed.values` | `[16, 18, 20, 22, 24, 27, 29, 31, 32, 33, 34, 35, 36, 37, 38, 39] (16 Werte)` | 82 | - |  |
| `DEFINITIONS.WalkSpeed.costs` | `[0, 75, 190, 420, 900, 1900, 4400, 10000, 20000, 40000, 75000, 130000, 220000, 360000, 600000, 1000000] (16 Werte)` | 84 | Cash? (aus Namen) |  |
| `DEFINITIONS.MagnetRadius.values` | `[16, 19, 22, 26, 30, 35, 40, 46, 50, 54, 58, 62, 66, 70, 75, 80] (16 Werte)` | 106 | - |  |
| `DEFINITIONS.MagnetRadius.costs` | `[0, 60, 150, 340, 720, 1500, 3400, 7800, 20000, 40000, 75000, 130000, 220000, 360000, 600000, 1000000] (16 Werte)` | 108 | Cash? (aus Namen) |  |
| `DEFINITIONS.DockShieldDuration.values` | `[20, 30, 45, 60, 80, 110, 145, 185] (8 Werte)` | 130 | - |  |
| `DEFINITIONS.DockShieldDuration.costs` | `[0, 100, 250, 550, 1150, 2400, 5200, 11500] (8 Werte)` | 131 | Cash? (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 15.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
