---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/OnboardingConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# OnboardingConfig

TL;DR: Einfuehrung (FTUE) mit vier Schritten, Startbonus und Streak-Bonus nach Tagen.

## Datei
`src/shared/config/OnboardingConfig.luau`, 62 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: FTUE_STEPS (4), STARTER_COMPLETION_BONUS

## Abschnitte (Zahl der erkannten Skalare)
- `FTUE_STEPS`: 5
- `step`: 3
- `id`: 3
- `label`: 3
- `rewardCash`: 3
- `accentColor`: 3
- `STARTER_COMPLETION_BONUS`: 1

## Werte (Zahlen, Schalter, Farben; erste 19 von 19 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `FTUE_STEPS.step` | `1` | 13 | - |  |
| `FTUE_STEPS.rewardCash` | `40` | 16 | Cash? (aus Namen) |  |
| `FTUE_STEPS.accentColor` | `Color3.fromRGB(0, 235, 255)` | 17 | - |  |
| `step` | `2` | 20 | - |  |
| `id` | `"FirstPickup"` | 21 | - |  |
| `label` | `"2. SAMMLE SCHROTT [F]"` | 22 | - |  |
| `rewardCash` | `55` | 23 | Cash? (aus Namen) |  |
| `accentColor` | `Color3.fromRGB(255, 195, 55)` | 24 | - |  |
| `step` | `3` | 27 | - |  |
| `id` | `"FirstBank"` | 28 | - |  |
| `label` | `"3. BRING BEUTE ZUM DOCK"` | 29 | - |  |
| `rewardCash` | `75` | 30 | Cash? (aus Namen) |  |
| `accentColor` | `Color3.fromRGB(70, 255, 120)` | 31 | - |  |
| `step` | `4` | 34 | - |  |
| `id` | `"FirstUpgrade"` | 35 | - |  |
| `label` | `"4. KAUFE 1. UPGRADE IM SHOP"` | 36 | - |  |
| `rewardCash` | `150` | 37 | Cash? (aus Namen) |  |
| `accentColor` | `Color3.fromRGB(255, 215, 70)` | 38 | - |  |
| `STARTER_COMPLETION_BONUS` | `150` | 44 | Faktor oder Anteil? (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 2.

## Genutzt von
- [[DailyRewardConfig]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
