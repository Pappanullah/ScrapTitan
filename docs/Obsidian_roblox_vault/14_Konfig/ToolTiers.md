---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/ToolTiers.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ToolTiers

TL;DR: Aussehen und Werte der Schneidewerkzeug-Stufen (Farben, Lauflaenge, Zusatzteile).

## Datei
`src/shared/config/ToolTiers.luau`, 74 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: TIERS mit 5 Stufen

## Abschnitte (Zahl der erkannten Skalare)
- `TIERS`: 8
- `tier`: 4
- `name`: 4
- `bodyColor`: 4
- `accentColor`: 4
- `beamColor`: 4
- `barrelLength`: 4
- `hasSideBlades`: 4
- `hasCryoRings`: 4

## Werte (Zahlen, Schalter, Farben; erste 39 von 39 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `TIERS.tier` | `1` | 18 | - |  |
| `TIERS.bodyColor` | `Color3.fromRGB(196, 90, 50)` | 20 | - |  |
| `TIERS.accentColor` | `Color3.fromRGB(212, 155, 75)` | 21 | - |  |
| `TIERS.beamColor` | `Color3.fromRGB(255, 140, 42)` | 22 | - |  |
| `TIERS.barrelLength` | `1.4` | 23 | - |  |
| `TIERS.hasSideBlades` | `false` | 24 | - |  |
| `TIERS.hasCryoRings` | `false` | 25 | - |  |
| `tier` | `2` | 28 | - |  |
| `name` | `"Plasma-Cutter"` | 29 | - |  |
| `bodyColor` | `Color3.fromRGB(95, 108, 122)` | 30 | - |  |
| `accentColor` | `Color3.fromRGB(0, 229, 255)` | 31 | - |  |
| `beamColor` | `Color3.fromRGB(0, 229, 255)` | 32 | - |  |
| `barrelLength` | `1.7` | 33 | - |  |
| `hasSideBlades` | `false` | 34 | - |  |
| `hasCryoRings` | `false` | 35 | - |  |
| `tier` | `3` | 38 | - |  |
| `name` | `"Laser-Lanze"` | 39 | - |  |
| `bodyColor` | `Color3.fromRGB(216, 221, 228)` | 40 | - |  |
| `accentColor` | `Color3.fromRGB(245, 200, 65)` | 41 | - |  |
| `beamColor` | `Color3.fromRGB(255, 224, 69)` | 42 | - |  |
| `barrelLength` | `2.3` | 43 | - |  |
| `hasSideBlades` | `false` | 44 | - |  |
| `hasCryoRings` | `false` | 45 | - |  |
| `tier` | `4` | 48 | - |  |
| `name` | `"Kryo-Saege"` | 49 | - |  |
| `bodyColor` | `Color3.fromRGB(56, 75, 95)` | 50 | - |  |
| `accentColor` | `Color3.fromRGB(120, 245, 255)` | 51 | - |  |
| `beamColor` | `Color3.fromRGB(120, 245, 255)` | 52 | - |  |
| `barrelLength` | `2.1` | 53 | - |  |
| `hasSideBlades` | `false` | 54 | - |  |
| `hasCryoRings` | `true` | 55 | - |  |
| `tier` | `5` | 58 | - |  |
| `name` | `"Abyssal-Reaper"` | 59 | - |  |
| `bodyColor` | `Color3.fromRGB(31, 34, 41)` | 60 | - |  |
| `accentColor` | `Color3.fromRGB(200, 50, 255)` | 61 | - |  |
| `beamColor` | `Color3.fromRGB(200, 50, 255)` | 62 | - |  |
| `barrelLength` | `2.5` | 63 | - |  |
| `hasSideBlades` | `true` | 64 | - |  |
| `hasCryoRings` | `true` | 65 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 1.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
