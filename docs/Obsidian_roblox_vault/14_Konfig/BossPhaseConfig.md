---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/BossPhaseConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# BossPhaseConfig

TL;DR: Drei Kampfphasen der Bosse mit Schwelle, Angriffstempo und Schildknoten-Faktor.

## Datei
`src/shared/config/BossPhaseConfig.luau`, 71 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Liste PHASES mit 3 Phasen

## Abschnitte (Zahl der erkannten Skalare)
- `PHASES`: 6
- `index`: 2
- `label`: 2
- `minHpRatio`: 2
- `attackCooldownMult`: 2
- `shieldNodeHpMult`: 2
- `accentColor`: 2
- `WEAKPOINT_COMBO_WINDOW_SEC`: 1
- `WEAKPOINT_COMBO_MAX_STACKS`: 1
- `WEAKPOINT_COMBO_STEP`: 1

## Werte (Zahlen, Schalter, Farben; erste 20 von 20 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `PHASES.index` | `1` | 17 | - |  |
| `PHASES.minHpRatio` | `0.65` | 20 | HP (aus Namen) |  |
| `PHASES.attackCooldownMult` | `1.0` | 21 | s (aus Namen) |  |
| `PHASES.shieldNodeHpMult` | `1.0` | 22 | Faktor oder Anteil? (aus Namen) |  |
| `PHASES.accentColor` | `Color3.fromRGB(45, 225, 255)` | 23 | - |  |
| `index` | `2` | 26 | - |  |
| `label` | `"PHASE 2: WUT"` | 28 | - |  |
| `minHpRatio` | `0.30` | 29 | HP (aus Namen) |  |
| `attackCooldownMult` | `0.78` | 30 | s (aus Namen) |  |
| `shieldNodeHpMult` | `1.25` | 31 | Faktor oder Anteil? (aus Namen) |  |
| `accentColor` | `Color3.fromRGB(255, 175, 42)` | 32 | - |  |
| `index` | `3` | 35 | - |  |
| `label` | `"PHASE 3: KERN GLUeHT"` | 37 | - |  |
| `minHpRatio` | `0.0` | 38 | HP (aus Namen) |  |
| `attackCooldownMult` | `0.58` | 39 | s (aus Namen) |  |
| `shieldNodeHpMult` | `1.5` | 40 | Faktor oder Anteil? (aus Namen) |  |
| `accentColor` | `Color3.fromRGB(220, 75, 255)` | 41 | - |  |
| `WEAKPOINT_COMBO_WINDOW_SEC` | `4.5` | 47 | s (aus Namen) |  |
| `WEAKPOINT_COMBO_MAX_STACKS` | `5` | 48 | - |  |
| `WEAKPOINT_COMBO_STEP` | `0.12` | 49 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 1.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
