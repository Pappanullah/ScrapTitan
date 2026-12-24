---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/MutationConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# MutationConfig

TL;DR: Die fuenf Mutationen (Normal, Verrostet, Ueberladen, Radioaktiv, Abyssal) mit Multiplikator, Gewicht und Farbe, dazu Wuerfel- und Visual-Funktionen.

## Datei
`src/shared/config/MutationConfig.luau`, 223 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: DEFINITIONS mit 5 Eintraegen

## Werte (Zahlen, Schalter, Farben; erste 20 von 20 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `Normal.multiplier` | `1.0` | 41 | Faktor oder Anteil? (aus Namen) |  |
| `Normal.weight` | `52` | 42 | - |  |
| `Normal.color` | `Color3.fromRGB(165, 170, 178)` | 43 | - |  |
| `Verrostet.multiplier` | `1.2` | 49 | Faktor oder Anteil? (aus Namen) |  |
| `Verrostet.weight` | `25` | 50 | - |  |
| `Verrostet.color` | `Color3.fromRGB(185, 102, 54)` | 51 | - |  |
| `Ueberladen.multiplier` | `1.8` | 57 | Faktor oder Anteil? (aus Namen) |  |
| `Ueberladen.weight` | `13` | 58 | - |  |
| `Ueberladen.color` | `Color3.fromRGB(45, 225, 255)` | 59 | - |  |
| `Radioaktiv.multiplier` | `2.5` | 65 | Faktor oder Anteil? (aus Namen) |  |
| `Radioaktiv.weight` | `7` | 66 | - |  |
| `Radioaktiv.color` | `Color3.fromRGB(100, 255, 70)` | 67 | - |  |
| `Abyssal.multiplier` | `4.0` | 73 | Faktor oder Anteil? (aus Namen) |  |
| `Abyssal.weight` | `3` | 74 | - |  |
| `Abyssal.color` | `Color3.fromRGB(195, 50, 255)` | 75 | - |  |
| `TIER_RANK.Normal` | `1` | 80 | - |  |
| `TIER_RANK.Verrostet` | `2` | 81 | - |  |
| `TIER_RANK.Ueberladen` | `3` | 82 | - |  |
| `TIER_RANK.Radioaktiv` | `4` | 83 | - |  |
| `TIER_RANK.Abyssal` | `5` | 84 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 10.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
