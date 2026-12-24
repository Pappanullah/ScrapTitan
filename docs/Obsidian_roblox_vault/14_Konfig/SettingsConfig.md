---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/SettingsConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# SettingsConfig

TL;DR: Optionen mit Standardwerten (Ton, Musik, Sparmodus, Kamera-Wackeln, Trefferzahlen, Drohnen, Bewegung, Sprache) und Pruefung eingehender Werte.

## Datei
`src/shared/config/SettingsConfig.luau`, 46 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: DEFAULTS mit 9 Schluesseln, Funktion clean

## Abschnitte (Zahl der erkannten Skalare)
- `MuteAudio`: 1
- `SfxVolume`: 1
- `MusicVolume`: 1
- `LowGfx`: 1
- `DisableCameraShake`: 1
- `HideDamageNumbers`: 1
- `HideDrone`: 1
- `ReducedMotion`: 1
- `Language`: 1
- `de`: 1
- `en`: 1

## Werte (Zahlen, Schalter, Farben; erste 11 von 11 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `MuteAudio` | `false` | 8 | - |  |
| `SfxVolume` | `1` | 9 | - |  |
| `MusicVolume` | `1` | 10 | - |  |
| `LowGfx` | `false` | 11 | - |  |
| `DisableCameraShake` | `false` | 12 | - |  |
| `HideDamageNumbers` | `false` | 13 | HP (aus Namen) |  |
| `HideDrone` | `false` | 14 | - |  |
| `ReducedMotion` | `false` | 15 | - |  |
| `Language` | `""` | 16 | - |  |
| `de` | `true` | 21 | - |  |
| `en` | `true` | 21 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
