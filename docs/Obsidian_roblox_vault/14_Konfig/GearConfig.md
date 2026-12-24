---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/GearConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# GearConfig

TL;DR: Ausruestung (Klinge, Rucksack-Gurt usw.) und Material.

## Datei
`src/shared/config/GearConfig.luau`, 177 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: MATERIALS (4), PIECES (6), RARITY (5), SET_BONUS, MAX_LEVEL

## Werte (Zahlen, Schalter, Farben; erste 33 von 33 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `MAX_LEVEL` | `5` | 22 | - |  |
| `MATERIAL_CAP` | `9999` | 23 | - |  |
| `id` | `"gear"` | 35 | - |  |
| `name` | `"Zahnraeder"` | 35 | - |  |
| `color` | `Color3.fromRGB(230, 190, 90)` | 35 | - |  |
| `id` | `"sand"` | 36 | - |  |
| `name` | `"Wuestensand-Stahl"` | 36 | - |  |
| `color` | `Color3.fromRGB(240, 170, 60)` | 36 | - |  |
| `id` | `"moor"` | 37 | - |  |
| `name` | `"Moorharz"` | 37 | - |  |
| `color` | `Color3.fromRGB(120, 220, 110)` | 37 | - |  |
| `id` | `"boss"` | 38 | - |  |
| `name` | `"Boss-Splitter"` | 38 | - |  |
| `color` | `Color3.fromRGB(255, 90, 140)` | 38 | - |  |
| `COSTS.cash` | `2000` | 94 | Cash? (aus Namen) |  |
| `COSTS.gear` | `5` | 94 | - |  |
| `COSTS.amount` | `3` | 94 | - |  |
| `COSTS.cash` | `10000` | 95 | Cash? (aus Namen) |  |
| `COSTS.gear` | `15` | 95 | - |  |
| `COSTS.amount` | `8` | 95 | - |  |
| `COSTS.cash` | `40000` | 96 | Cash? (aus Namen) |  |
| `COSTS.gear` | `40` | 96 | - |  |
| `COSTS.amount` | `18` | 96 | - |  |
| `COSTS.cash` | `150000` | 97 | Cash? (aus Namen) |  |
| `COSTS.gear` | `90` | 97 | - |  |
| `COSTS.amount` | `35` | 97 | - |  |
| `COSTS.cash` | `500000` | 98 | Cash? (aus Namen) |  |
| `COSTS.gear` | `200` | 98 | - |  |
| `COSTS.amount` | `70` | 98 | - |  |
| `level` | `2` | 104 | - | alle Teile mindestens auf dieser Stufe: so viel mehr Geld |
| `cash` | `0.05` | 104 | Cash? (aus Namen) | alle Teile mindestens auf dieser Stufe: so viel mehr Geld |
| `level` | `4` | 104 | - | alle Teile mindestens auf dieser Stufe: so viel mehr Geld |
| `cash` | `0.1` | 104 | Cash? (aus Namen) | alle Teile mindestens auf dieser Stufe: so viel mehr Geld |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 30.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Genutzt von
- [[AchievementConfig]]

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
