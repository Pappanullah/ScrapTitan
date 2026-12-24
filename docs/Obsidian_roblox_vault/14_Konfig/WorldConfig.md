---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/WorldConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# WorldConfig

TL;DR: Welt-Zonen (Inseln): Zugang, Reisemittel, Stimmung und Geld-Multiplikator je Zone. Nur Daten.

## Datei
`src/shared/config/WorldConfig.luau`, 459 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: 10 Zonen

## Werte (Zahlen, Schalter, Farben; erste 120 von 148 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `ZONE_LIST.order` | `1` | 73 | - |  |
| `ZONE_LIST.accent` | `Color3.fromRGB(255, 176, 32)` | 76 | - |  |
| `ZONE_LIST.minLevel` | `1` | 77 | - |  |
| `ZONE_LIST.needTitans` | `0` | 78 | - |  |
| `ZONE_LIST.targetHoursToReach` | `0` | 83 | - |  |
| `ZONE_LIST.recommendedCutterLevel` | `1` | 84 | - |  |
| `ZONE_LIST.cashMult` | `1.0` | 85 | Faktor oder Anteil? (aus Namen) |  |
| `id` | `"GearDesert"` | 106 | - |  |
| `order` | `2` | 107 | - |  |
| `name` | `"Zahnrad-Wueste"` | 108 | - |  |
| `mood` | `"heiss, Sandstuerme, Uhrwerk"` | 109 | - |  |
| `accent` | `Color3.fromRGB(240, 190, 90)` | 110 | - |  |
| `kind` | `"boss"` | 111 | - |  |
| `minLevel` | `5` | 111 | - |  |
| `requires` | `"Boss_RustKraken"` | 111 | - |  |
| `needTitans` | `4` | 112 | - |  |
| `center` | `Vector3.new(450, 0.75, 260)` | 113 | - |  |
| `targetHoursToReach` | `1.0` | 119 | - |  |
| `recommendedCutterLevel` | `3` | 120 | - |  |
| `cashMult` | `1.6` | 121 | Faktor oder Anteil? (aus Namen) |  |
| `markId` | `"GearMark"` | 122 | - |  |
| `bossId` | `"Boss_ClockworkSphinx"` | 123 | - |  |
| `secret` | `"Oase mit Haendler, nur bei Sandsturm sichtbar"` | 139 | - |  |
| `id` | `"AcidSwamp"` | 142 | - |  |
| `order` | `3` | 143 | - |  |
| `name` | `"Saeure-Suempfe"` | 144 | - |  |
| `mood` | `"giftgruen, Nebel, blubbernd"` | 145 | - |  |
| `accent` | `Color3.fromRGB(110, 220, 70)` | 146 | - |  |
| `kind` | `"level"` | 147 | - |  |
| `minLevel` | `8` | 147 | - |  |
| `needTitans` | `7` | 148 | - |  |
| `center` | `Vector3.new(0, 0.75, 520)` | 149 | - |  |
| `targetHoursToReach` | `2.5` | 155 | - |  |
| `recommendedCutterLevel` | `4` | 156 | - |  |
| `cashMult` | `2.2` | 157 | Faktor oder Anteil? (aus Namen) |  |
| `markId` | `"SwampMark"` | 158 | - |  |
| `bossId` | `"Boss_BogMother"` | 159 | - |  |
| `secret` | `"Heiltrank-Rezept in der verlassenen Huette"` | 175 | - |  |
| `id` | `"IceFactory"` | 178 | - |  |
| `order` | `4` | 179 | - |  |
| `name` | `"Eisfabrik"` | 180 | - |  |
| `mood` | `"blau, rutschig, funkelnd"` | 181 | - |  |
| `accent` | `Color3.fromRGB(120, 200, 255)` | 182 | - |  |
| `kind` | `"boss"` | 183 | - |  |
| `minLevel` | `12` | 183 | - |  |
| `requires` | `"Boss_BogMother"` | 183 | - |  |
| `needTitans` | `10` | 184 | - |  |
| `center` | `Vector3.new(-450, 0.75, 260)` | 185 | - |  |
| `targetHoursToReach` | `5` | 190 | - |  |
| `recommendedCutterLevel` | `6` | 191 | - |  |
| `cashMult` | `3.0` | 192 | Faktor oder Anteil? (aus Namen) |  |
| `markId` | `"IceMark"` | 193 | - |  |
| `bossId` | `"Boss_FrostForeman"` | 194 | - |  |
| `secret` | `"Eingefrorenes Schiff mit Schatzkiste"` | 210 | - |  |
| `id` | `"LavaForge"` | 213 | - |  |
| `order` | `5` | 214 | - |  |
| `name` | `"Lava-Schmiede"` | 215 | - |  |
| `mood` | `"rot, Rauch, Funken"` | 216 | - |  |
| `accent` | `Color3.fromRGB(255, 90, 40)` | 217 | - |  |
| `kind` | `"item"` | 218 | - |  |
| `minLevel` | `15` | 218 | - |  |
| `requires` | `"HeatShield"` | 218 | - |  |
| `needTitans` | `14` | 219 | - |  |
| `center` | `Vector3.new(-450, 0.75, -260)` | 220 | - |  |
| `targetHoursToReach` | `8` | 225 | - |  |
| `recommendedCutterLevel` | `8` | 226 | - |  |
| `cashMult` | `4.2` | 227 | Faktor oder Anteil? (aus Namen) |  |
| `markId` | `"ForgeMark"` | 228 | - |  |
| `bossId` | `"Boss_MagmaSmith"` | 229 | - |  |
| `secret` | `"Schmiede-Meister Amboss: Handwerk-Rezepte"` | 245 | - |  |
| `id` | `"SkyArchipelago"` | 248 | - |  |
| `order` | `6` | 249 | - |  |
| `name` | `"Himmelsschiff-Archipel"` | 250 | - |  |
| `mood` | `"Wolken, Bruecken, Ballons"` | 251 | - |  |
| `accent` | `Color3.fromRGB(150, 210, 255)` | 252 | - |  |
| `kind` | `"level"` | 253 | - |  |
| `minLevel` | `20` | 253 | - |  |
| `needTitans` | `18` | 254 | - |  |
| `center` | `Vector3.new(-580, 0.75, 0)` | 255 | - |  |
| `targetHoursToReach` | `12` | 261 | - |  |
| `recommendedCutterLevel` | `9` | 262 | - |  |
| `cashMult` | `5.5` | 263 | Faktor oder Anteil? (aus Namen) |  |
| `markId` | `"SkyMark"` | 264 | - |  |
| `bossId` | `"Boss_StormAdmiral"` | 265 | - |  |
| `secret` | `"Versteckte Wolken-Insel, nur mit Gleiter"` | 281 | - |  |
| `id` | `"AbyssWreck"` | 284 | - |  |
| `order` | `7` | 285 | - |  |
| `name` | `"Tiefsee-Wrackfeld"` | 286 | - |  |
| `mood` | `"dunkel, Leuchtwesen, Druck"` | 287 | - |  |
| `accent` | `Color3.fromRGB(40, 190, 200)` | 288 | - |  |
| `kind` | `"item"` | 289 | - |  |
| `minLevel` | `25` | 289 | - |  |
| `requires` | `"DiveSuit"` | 289 | - |  |
| `needTitans` | `24` | 290 | - |  |
| `center` | `Vector3.new(-320, 0.75, 540)` | 291 | - |  |
| `targetHoursToReach` | `18` | 296 | - |  |
| `recommendedCutterLevel` | `11` | 297 | - |  |
| `cashMult` | `7.5` | 298 | Faktor oder Anteil? (aus Namen) |  |
| `markId` | `"AbyssMark"` | 299 | - |  |
| `bossId` | `"Boss_LeviathanBell"` | 300 | - |  |
| `secret` | `"Versunkene Schatzkammer mit Schluessel-Raetsel"` | 323 | - |  |
| `id` | `"NeonRuins"` | 326 | - |  |
| `order` | `8` | 327 | - |  |
| `name` | `"Neon-Stadt-Ruine"` | 328 | - |  |
| `mood` | `"Neonlicht, Hacker-Roboter, Regen"` | 329 | - |  |
| `accent` | `Color3.fromRGB(255, 70, 200)` | 330 | - |  |
| `kind` | `"quest"` | 331 | - |  |
| `minLevel` | `30` | 331 | - |  |
| `requires` | `"Quest_NeonKey"` | 331 | - |  |
| `needTitans` | `30` | 332 | - |  |
| `center` | `Vector3.new(320, 0.75, 540)` | 333 | - |  |
| `targetHoursToReach` | `26` | 339 | - |  |
| `recommendedCutterLevel` | `12` | 340 | - |  |
| `cashMult` | `10.0` | 341 | Faktor oder Anteil? (aus Namen) |  |
| `markId` | `"NeonMark"` | 342 | - |  |
| `bossId` | `"Boss_GridWarden"` | 343 | - |  |
| `secret` | `"Geheimer Laden: Schwarzmarkt-Nacht"` | 366 | - |  |
| `id` | `"ReactorCore"` | 369 | - |  |
| `order` | `9` | 370 | - |  |
| `name` | `"Reaktor-Kern"` | 371 | - |  |

Weitere 28 Werte stehen nur in der Datei.

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 53.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
