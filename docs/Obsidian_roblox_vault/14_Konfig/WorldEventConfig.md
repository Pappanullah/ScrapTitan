---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/WorldEventConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WorldEventConfig

TL;DR: Zeitabstaende und Dauer von Ereignissen sowie deren Geld-, Schaden- und Regen-Werte.

## Datei
`src/shared/config/WorldEventConfig.luau`, 290 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: ORDER mit 20 Ereignissen, FIRST_EVENT_DELAY, MIN_INTERVAL, MAX_INTERVAL, EVENT_DURATION

## Werte (Zahlen, Schalter, Farben; erste 99 von 99 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `FIRST_EVENT_DELAY` | `90` | 31 | s (aus Namen) |  |
| `MIN_INTERVAL` | `210` | 32 | s (aus Namen) |  |
| `MAX_INTERVAL` | `270` | 33 | s (aus Namen) |  |
| `EVENT_DURATION` | `60` | 34 | s (aus Namen) |  |
| `OrbitalRain.accentColor` | `Color3.fromRGB(255, 130, 50)` | 65 | - |  |
| `OrbitalRain.cashMultiplier` | `1.0` | 66 | Faktor oder Anteil? (aus Namen) |  |
| `OrbitalRain.cutDamageMultiplier` | `1.0` | 67 | Faktor oder Anteil? (aus Namen) |  |
| `BlackoutFog.accentColor` | `Color3.fromRGB(145, 155, 185)` | 73 | - |  |
| `BlackoutFog.cashMultiplier` | `2.0` | 74 | Faktor oder Anteil? (aus Namen) |  |
| `BlackoutFog.cutDamageMultiplier` | `1.0` | 75 | Faktor oder Anteil? (aus Namen) |  |
| `GoldenAcid.accentColor` | `Color3.fromRGB(245, 200, 60)` | 81 | - |  |
| `GoldenAcid.cashMultiplier` | `1.0` | 82 | Faktor oder Anteil? (aus Namen) |  |
| `GoldenAcid.cutDamageMultiplier` | `1.0` | 83 | Faktor oder Anteil? (aus Namen) |  |
| `ReactorOverload.accentColor` | `Color3.fromRGB(0, 235, 255)` | 89 | - |  |
| `ReactorOverload.cashMultiplier` | `1.0` | 90 | Faktor oder Anteil? (aus Namen) |  |
| `ReactorOverload.cutDamageMultiplier` | `2.0` | 91 | Faktor oder Anteil? (aus Namen) |  |
| `GoldRush.accentColor` | `Color3.fromRGB(255, 205, 50)` | 97 | - |  |
| `GoldRush.cashMultiplier` | `1.5` | 98 | Faktor oder Anteil? (aus Namen) |  |
| `GoldRush.cutDamageMultiplier` | `1` | 99 | Faktor oder Anteil? (aus Namen) |  |
| `SharpBlades.accentColor` | `Color3.fromRGB(120, 220, 255)` | 105 | - |  |
| `SharpBlades.cashMultiplier` | `1` | 106 | Faktor oder Anteil? (aus Namen) |  |
| `SharpBlades.cutDamageMultiplier` | `1.5` | 107 | Faktor oder Anteil? (aus Namen) |  |
| `SuperHour.accentColor` | `Color3.fromRGB(190, 120, 255)` | 113 | - |  |
| `SuperHour.cashMultiplier` | `1.25` | 114 | Faktor oder Anteil? (aus Namen) |  |
| `SuperHour.cutDamageMultiplier` | `1.25` | 115 | Faktor oder Anteil? (aus Namen) |  |
| `HardShell.accentColor` | `Color3.fromRGB(190, 190, 200)` | 121 | - |  |
| `HardShell.cashMultiplier` | `2` | 122 | Faktor oder Anteil? (aus Namen) |  |
| `HardShell.cutDamageMultiplier` | `0.7` | 123 | Faktor oder Anteil? (aus Namen) |  |
| `MoonDay.accentColor` | `Color3.fromRGB(180, 190, 255)` | 129 | - |  |
| `MoonDay.cashMultiplier` | `1` | 130 | Faktor oder Anteil? (aus Namen) |  |
| `MoonDay.cutDamageMultiplier` | `1` | 131 | Faktor oder Anteil? (aus Namen) |  |
| `MoonDay.gravity` | `70` | 132 | - |  |
| `HeavyDay.accentColor` | `Color3.fromRGB(170, 120, 90)` | 138 | - |  |
| `HeavyDay.cashMultiplier` | `1.75` | 139 | Faktor oder Anteil? (aus Namen) |  |
| `HeavyDay.cutDamageMultiplier` | `1` | 140 | Faktor oder Anteil? (aus Namen) |  |
| `HeavyDay.gravity` | `260` | 141 | - |  |
| `BountyHour.accentColor` | `Color3.fromRGB(255, 90, 90)` | 147 | - |  |
| `BountyHour.cashMultiplier` | `1` | 148 | Faktor oder Anteil? (aus Namen) |  |
| `BountyHour.cutDamageMultiplier` | `1` | 149 | Faktor oder Anteil? (aus Namen) |  |
| `BountyHour.bounty` | `3` | 150 | - |  |
| `MaterialFever.accentColor` | `Color3.fromRGB(90, 230, 150)` | 156 | - |  |
| `MaterialFever.cashMultiplier` | `1` | 157 | Faktor oder Anteil? (aus Namen) |  |
| `MaterialFever.cutDamageMultiplier` | `1` | 158 | Faktor oder Anteil? (aus Namen) |  |
| `MaterialFever.materials` | `2` | 159 | - |  |
| `HunterFest.accentColor` | `Color3.fromRGB(255, 150, 60)` | 165 | - |  |
| `HunterFest.cashMultiplier` | `1` | 166 | Faktor oder Anteil? (aus Namen) |  |
| `HunterFest.cutDamageMultiplier` | `1` | 167 | Faktor oder Anteil? (aus Namen) |  |
| `HunterFest.bounty` | `2` | 168 | - |  |
| `HunterFest.materials` | `2` | 169 | - |  |
| `ScrapShower.accentColor` | `Color3.fromRGB(200, 140, 80)` | 175 | - |  |
| `ScrapShower.cashMultiplier` | `1` | 176 | Faktor oder Anteil? (aus Namen) |  |
| `ScrapShower.cutDamageMultiplier` | `1` | 177 | Faktor oder Anteil? (aus Namen) |  |
| `ScrapShower.rain.value` | `18` | 180 | - |  |
| `ScrapShower.rain.weight` | `3` | 181 | - |  |
| `ScrapShower.rain.color` | `Color3.fromRGB(205, 135, 65)` | 182 | - |  |
| `ScrapShower.rain.every` | `2` | 183 | - |  |
| `GearRain.accentColor` | `Color3.fromRGB(255, 190, 40)` | 190 | - |  |
| `GearRain.cashMultiplier` | `1` | 191 | Faktor oder Anteil? (aus Namen) |  |
| `GearRain.cutDamageMultiplier` | `1` | 192 | Faktor oder Anteil? (aus Namen) |  |
| `GearRain.rain.value` | `45` | 195 | - |  |
| `GearRain.rain.weight` | `5` | 196 | - |  |
| `GearRain.rain.color` | `Color3.fromRGB(255, 190, 40)` | 197 | - |  |
| `GearRain.rain.every` | `3` | 198 | - |  |
| `CrateDrop.accentColor` | `Color3.fromRGB(220, 100, 255)` | 205 | - |  |
| `CrateDrop.cashMultiplier` | `1` | 206 | Faktor oder Anteil? (aus Namen) |  |
| `CrateDrop.cutDamageMultiplier` | `1` | 207 | Faktor oder Anteil? (aus Namen) |  |
| `CrateDrop.rain.value` | `160` | 210 | - |  |
| `CrateDrop.rain.weight` | `14` | 211 | - |  |
| `CrateDrop.rain.color` | `Color3.fromRGB(190, 90, 255)` | 212 | - |  |
| `CrateDrop.rain.every` | `9` | 213 | - |  |
| `IceFall.accentColor` | `Color3.fromRGB(130, 210, 255)` | 220 | - |  |
| `IceFall.cashMultiplier` | `1` | 221 | Faktor oder Anteil? (aus Namen) |  |
| `IceFall.cutDamageMultiplier` | `1` | 222 | Faktor oder Anteil? (aus Namen) |  |
| `IceFall.rain.value` | `150` | 225 | - |  |
| `IceFall.rain.weight` | `4` | 226 | - |  |
| `IceFall.rain.color` | `Color3.fromRGB(130, 210, 255)` | 227 | - |  |
| `IceFall.rain.every` | `3` | 228 | - |  |
| `Eruption.accentColor` | `Color3.fromRGB(255, 110, 30)` | 236 | - |  |
| `Eruption.cashMultiplier` | `1` | 237 | Faktor oder Anteil? (aus Namen) |  |
| `Eruption.cutDamageMultiplier` | `1` | 238 | Faktor oder Anteil? (aus Namen) |  |
| `Eruption.rain.value` | `230` | 241 | - |  |
| `Eruption.rain.weight` | `6` | 242 | - |  |
| `Eruption.rain.color` | `Color3.fromRGB(255, 110, 30)` | 243 | - |  |
| `Eruption.rain.every` | `3` | 244 | - |  |
| `BalloonParade.accentColor` | `Color3.fromRGB(255, 90, 160)` | 252 | - |  |
| `BalloonParade.cashMultiplier` | `1` | 253 | Faktor oder Anteil? (aus Namen) |  |
| `BalloonParade.cutDamageMultiplier` | `1` | 254 | Faktor oder Anteil? (aus Namen) |  |
| `BalloonParade.rain.value` | `330` | 257 | - |  |
| `BalloonParade.rain.weight` | `4` | 258 | - |  |
| `BalloonParade.rain.color` | `Color3.fromRGB(255, 90, 160)` | 259 | - |  |
| `BalloonParade.rain.every` | `3` | 260 | - |  |
| `Sandstorm.accentColor` | `Color3.fromRGB(240, 190, 90)` | 268 | - |  |
| `Sandstorm.cashMultiplier` | `1` | 269 | Faktor oder Anteil? (aus Namen) |  |
| `Sandstorm.cutDamageMultiplier` | `1` | 270 | Faktor oder Anteil? (aus Namen) |  |
| `Sandstorm.bounty` | `2` | 271 | - |  |
| `Sandstorm.rain.value` | `70` | 274 | - |  |
| `Sandstorm.rain.weight` | `4` | 275 | - |  |
| `Sandstorm.rain.color` | `Color3.fromRGB(240, 190, 90)` | 276 | - |  |
| `Sandstorm.rain.every` | `3` | 277 | - |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 71.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
