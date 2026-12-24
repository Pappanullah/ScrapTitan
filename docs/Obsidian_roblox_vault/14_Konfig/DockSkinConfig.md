---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/DockSkinConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# DockSkinConfig

TL;DR: Farbdesigns (Skins) fuer das Dock mit Preis und Farben.

## Datei
`src/shared/config/DockSkinConfig.luau`, 66 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: Liste LIST mit 5 Skins

## Abschnitte (Zahl der erkannten Skalare)
- `id`: 5
- `name`: 5
- `cost`: 5
- `platformColor`: 5
- `craneColor`: 5
- `accentColor`: 5

## Werte (Zahlen, Schalter, Farben; erste 30 von 30 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `id` | `"IndustrialDefault"` | 16 | - |  |
| `name` | `"Standard"` | 17 | - |  |
| `cost` | `0` | 18 | Cash? (aus Namen) |  |
| `platformColor` | `Color3.fromRGB(78, 84, 94)` | 19 | - |  |
| `craneColor` | `Color3.fromRGB(212, 155, 75)` | 20 | - |  |
| `accentColor` | `Color3.fromRGB(90, 160, 255)` | 21 | - |  |
| `id` | `"CyberCyan"` | 24 | - |  |
| `name` | `"Eisblau"` | 25 | - |  |
| `cost` | `1500` | 26 | Cash? (aus Namen) |  |
| `platformColor` | `Color3.fromRGB(24, 42, 58)` | 27 | - |  |
| `craneColor` | `Color3.fromRGB(0, 210, 255)` | 28 | - |  |
| `accentColor` | `Color3.fromRGB(0, 240, 255)` | 29 | - |  |
| `id` | `"MoltenGold"` | 32 | - |  |
| `name` | `"Gold"` | 33 | - |  |
| `cost` | `4000` | 34 | Cash? (aus Namen) |  |
| `platformColor` | `Color3.fromRGB(48, 38, 22)` | 35 | - |  |
| `craneColor` | `Color3.fromRGB(255, 195, 50)` | 36 | - |  |
| `accentColor` | `Color3.fromRGB(255, 215, 70)` | 37 | - |  |
| `id` | `"RadioactiveToxic"` | 40 | - |  |
| `name` | `"Giftgruen"` | 41 | - |  |
| `cost` | `7500` | 42 | Cash? (aus Namen) |  |
| `platformColor` | `Color3.fromRGB(26, 46, 30)` | 43 | - |  |
| `craneColor` | `Color3.fromRGB(85, 255, 110)` | 44 | - |  |
| `accentColor` | `Color3.fromRGB(110, 255, 130)` | 45 | - |  |
| `id` | `"AbyssalVoid"` | 48 | - |  |
| `name` | `"Lila"` | 49 | - |  |
| `cost` | `15000` | 50 | Cash? (aus Namen) |  |
| `platformColor` | `Color3.fromRGB(28, 20, 44)` | 51 | - |  |
| `craneColor` | `Color3.fromRGB(185, 70, 255)` | 52 | - |  |
| `accentColor` | `Color3.fromRGB(205, 85, 255)` | 53 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
