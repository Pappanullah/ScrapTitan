---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/DailyRewardConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DailyRewardConfig

TL;DR: Tagesbelohnungen fuer die Anmeldeserie mit Geld-Betrag und Texten.

## Datei
`src/shared/config/DailyRewardConfig.luau`, 99 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Liste DAYS mit 7 Tagen, EMOTE_IDS

## Werte (Zahlen, Schalter, Farben; erste 21 von 21 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `[1].day` | `1` | 18 | - |  |
| `[1].amount` | `150` | 20 | - |  |
| `[1].color` | `Color3.fromRGB(110, 235, 145)` | 23 | - |  |
| `[2].day` | `2` | 26 | - |  |
| `[2].amount` | `300` | 28 | - |  |
| `[2].color` | `Color3.fromRGB(110, 235, 145)` | 31 | - |  |
| `[3].day` | `3` | 34 | - |  |
| `[3].amount` | `450` | 36 | - |  |
| `[3].color` | `Color3.fromRGB(110, 235, 145)` | 39 | - |  |
| `[4].day` | `4` | 42 | - |  |
| `[4].amount` | `600` | 44 | - |  |
| `[4].color` | `Color3.fromRGB(110, 235, 145)` | 47 | - |  |
| `[5].day` | `5` | 50 | - |  |
| `[5].amount` | `900` | 52 | - |  |
| `[5].color` | `Color3.fromRGB(110, 235, 145)` | 55 | - |  |
| `[6].day` | `6` | 58 | - |  |
| `[6].amount` | `1200` | 60 | - |  |
| `[6].color` | `Color3.fromRGB(255, 200, 65)` | 63 | - |  |
| `[7].day` | `7` | 66 | - |  |
| `[7].amount` | `18` | 68 | - |  |
| `[7].color` | `Color3.fromRGB(0, 240, 255)` | 71 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 21.

## Liest selbst
- [[OnboardingConfig]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
