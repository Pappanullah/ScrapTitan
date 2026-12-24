---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/CoopEventConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# CoopEventConfig

TL;DR: Team-Ziele fuer Koop-Events, Synergie-Faktor je Squadgroesse und Banner-Text fuer seltene Titanen.

## Datei
`src/shared/config/CoopEventConfig.luau`, 60 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: RAID_MILESTONES mit 3 Stufen

## Abschnitte (Zahl der erkannten Skalare)
- `RAID_MILESTONES`: 6
- `tier`: 2
- `threshold`: 2
- `label`: 2
- `cashBonus`: 2
- `xpBonus`: 2
- `color`: 2
- `RARE_TITAN_ANNOUNCE_COOLDOWN_SEC`: 1

## Werte (Zahlen, Schalter, Farben; erste 18 von 18 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `RAID_MILESTONES.tier` | `1` | 14 | - |  |
| `RAID_MILESTONES.threshold` | `5000` | 15 | - |  |
| `RAID_MILESTONES.cashBonus` | `250` | 17 | Faktor oder Anteil? (aus Namen) |  |
| `RAID_MILESTONES.xpBonus` | `40` | 18 | Faktor oder Anteil? (aus Namen) |  |
| `RAID_MILESTONES.color` | `Color3.fromRGB(45, 225, 255)` | 19 | - |  |
| `tier` | `2` | 22 | - |  |
| `threshold` | `18000` | 23 | - |  |
| `label` | `"Team-Ziel 2 geschafft!"` | 24 | - |  |
| `cashBonus` | `650` | 25 | Faktor oder Anteil? (aus Namen) |  |
| `xpBonus` | `90` | 26 | Faktor oder Anteil? (aus Namen) |  |
| `color` | `Color3.fromRGB(255, 175, 42)` | 27 | - |  |
| `tier` | `3` | 30 | - |  |
| `threshold` | `45000` | 31 | - |  |
| `label` | `"Team-Ziel 3 geschafft!"` | 32 | - |  |
| `cashBonus` | `1500` | 33 | Faktor oder Anteil? (aus Namen) |  |
| `xpBonus` | `180` | 34 | Faktor oder Anteil? (aus Namen) |  |
| `color` | `Color3.fromRGB(220, 75, 255)` | 35 | - |  |
| `RARE_TITAN_ANNOUNCE_COOLDOWN_SEC` | `15.0` | 42 | s (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 1.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
