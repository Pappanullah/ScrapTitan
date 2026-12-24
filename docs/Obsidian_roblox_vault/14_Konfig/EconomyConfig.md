---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/EconomyConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# EconomyConfig

TL;DR: Wirtschaftswerte: Zonen-Profile, Soft- und Hard-Cap fuer Multiplikatoren, Verlust bei KO.

## Datei
`src/shared/config/EconomyConfig.luau`, 102 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: ZONE_PROFILES mit 6 Zonen, KO_LOSS_RATIO, SOFT_CAP_START, HARD_CAP_MAX

## Abschnitte (Zahl der erkannten Skalare)
- `ZONE_PROFILES`: 18
- `SOFT_CAP_START`: 1
- `HARD_CAP_MAX`: 1
- `KO_LOSS_RATIO`: 1
- `OVERLOAD_GREED_BONUS`: 1

## Werte (Zahlen, Schalter, Farben; erste 22 von 22 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `ZONE_PROFILES.SalvageCitadel.wreckCashMult` | `1.0` | 11 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.SalvageCitadel.extractionRiskMult` | `1.0` | 12 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.SalvageCitadel.recommendedCutterLevel` | `1` | 13 | - |  |
| `ZONE_PROFILES.DeepPit.wreckCashMult` | `1.0` | 16 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.DeepPit.extractionRiskMult` | `1.0` | 17 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.DeepPit.recommendedCutterLevel` | `1` | 18 | - |  |
| `ZONE_PROFILES.RustCanyon.wreckCashMult` | `1.2` | 21 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.RustCanyon.extractionRiskMult` | `1.0` | 22 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.RustCanyon.recommendedCutterLevel` | `1` | 23 | - |  |
| `ZONE_PROFILES.MoltenFoundry.wreckCashMult` | `1.8` | 26 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.MoltenFoundry.extractionRiskMult` | `1.6` | 27 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.MoltenFoundry.recommendedCutterLevel` | `2` | 28 | - |  |
| `ZONE_PROFILES.ReactorCore.wreckCashMult` | `2.5` | 31 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.ReactorCore.extractionRiskMult` | `2.4` | 32 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.ReactorCore.recommendedCutterLevel` | `4` | 33 | - |  |
| `ZONE_PROFILES.AbyssalGraveyard.wreckCashMult` | `3.5` | 36 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.AbyssalGraveyard.extractionRiskMult` | `3.8` | 37 | Faktor oder Anteil? (aus Namen) |  |
| `ZONE_PROFILES.AbyssalGraveyard.recommendedCutterLevel` | `6` | 38 | - |  |
| `SOFT_CAP_START` | `6.0` | 42 | - |  |
| `HARD_CAP_MAX` | `18.0` | 43 | - |  |
| `KO_LOSS_RATIO` | `0.35` | 46 | - |  |
| `OVERLOAD_GREED_BONUS` | `0.75` | 47 | Faktor oder Anteil? (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
