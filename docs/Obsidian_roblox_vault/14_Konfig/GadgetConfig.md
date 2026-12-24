---
type: konfig
status: aktuell
beweisstufe: D
bereich: konfig
system: shared
tags: [konfig]
aliases: []
quelle: src/shared/config/GadgetConfig.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# GadgetConfig

TL;DR: Gadgets, Verteidigungen und Quests des Spielers mit Kosten, Abklingzeit und Reichweite.

## Datei
`src/shared/config/GadgetConfig.luau`, 198 Zeilen. Zweck-Quelle: Lesung durch Subagent (nicht einzeln geprueft). Struktur laut Lesung: GADGETS (5), DEFENSES (3), QUESTS, FUSION_REROLL_COST

## Werte (Zahlen, Schalter, Farben; erste 45 von 45 erkannten)
| Schluessel | Wert | Zeile | Einheit (aus Namen) | Kommentar im Code |
|---|---|---|---|---|
| `FUSION_REROLL_COST` | `350` | 42 | Cash? (aus Namen) |  |
| `GrappleHook.cost` | `150` | 58 | Cash? (aus Namen) |  |
| `GrappleHook.cooldown` | `7` | 59 | s (aus Namen) |  |
| `GrappleHook.range` | `65` | 60 | Studs (aus Namen) |  |
| `GrappleHook.duration` | `0.45` | 61 | s (aus Namen) |  |
| `GrappleHook.color` | `Color3.fromRGB(255, 190, 60)` | 62 | - |  |
| `EmpGrenade.cost` | `280` | 68 | Cash? (aus Namen) |  |
| `EmpGrenade.cooldown` | `14` | 69 | s (aus Namen) |  |
| `EmpGrenade.range` | `40` | 70 | Studs (aus Namen) |  |
| `EmpGrenade.duration` | `6` | 71 | s (aus Namen) |  |
| `EmpGrenade.color` | `Color3.fromRGB(70, 215, 255)` | 72 | - |  |
| `SmokeLauncher.cost` | `220` | 78 | Cash? (aus Namen) |  |
| `SmokeLauncher.cooldown` | `15` | 79 | s (aus Namen) |  |
| `SmokeLauncher.range` | `18` | 80 | Studs (aus Namen) |  |
| `SmokeLauncher.duration` | `8` | 81 | s (aus Namen) |  |
| `SmokeLauncher.color` | `Color3.fromRGB(160, 170, 185)` | 82 | - |  |
| `HoloDecoy.cost` | `350` | 88 | Cash? (aus Namen) |  |
| `HoloDecoy.cooldown` | `18` | 89 | s (aus Namen) |  |
| `HoloDecoy.range` | `25` | 90 | Studs (aus Namen) |  |
| `HoloDecoy.duration` | `8` | 91 | s (aus Namen) |  |
| `HoloDecoy.color` | `Color3.fromRGB(0, 240, 255)` | 92 | - |  |
| `MagnetDrone.cost` | `500` | 98 | Cash? (aus Namen) |  |
| `MagnetDrone.cooldown` | `20` | 99 | s (aus Namen) |  |
| `MagnetDrone.range` | `24` | 100 | Studs (aus Namen) |  |
| `MagnetDrone.duration` | `16` | 101 | s (aus Namen) |  |
| `MagnetDrone.color` | `Color3.fromRGB(115, 255, 150)` | 102 | - |  |
| `StunTurret.slot` | `1` | 117 | - |  |
| `StunTurret.cost` | `320` | 118 | Cash? (aus Namen) |  |
| `TripLaser.slot` | `2` | 124 | - |  |
| `TripLaser.cost` | `240` | 125 | Cash? (aus Namen) |  |
| `VaultSocket.slot` | `2` | 131 | - |  |
| `VaultSocket.cost` | `450` | 132 | Cash? (aus Namen) |  |
| `CutParts8.target` | `8` | 149 | - |  |
| `CutParts8.rewardCash` | `180` | 150 | Cash? (aus Namen) |  |
| `SellCargo3.target` | `3` | 155 | - |  |
| `SellCargo3.rewardCash` | `150` | 156 | Cash? (aus Namen) |  |
| `DefeatTitan1.target` | `1` | 161 | - |  |
| `DefeatTitan1.rewardCash` | `350` | 162 | Cash? (aus Namen) |  |
| `WeeklyTitan.target` | `10` | 168 | - |  |
| `WeeklyTitan.rewardCash` | `2500` | 169 | Cash? (aus Namen) |  |
| `WeeklyTitan.skillPoints` | `3` | 170 | - |  |
| `StealCore1.target` | `1` | 175 | - |  |
| `StealCore1.rewardCash` | `350` | 176 | Cash? (aus Namen) |  |
| `SurviveAlarm1.target` | `1` | 181 | - |  |
| `SurviveAlarm1.rewardCash` | `250` | 182 | Cash? (aus Namen) |  |

Hinweis: Das Skript liest nur einzeilige Zahlen, Texte, Schalter, Farben und Zahlenlisten auf oberster Ebene und in Tabellen. Werte, die in Funktionen, Schleifen oder Aufrufen wie `pet(...)` stehen, fehlen hier und stehen nur in der Datei.

Texte (Namen, Beschreibungen) in Unterabschnitten nicht gelistet: 36.

Diese Datei ist eine Inhalts-Tabelle (viele Eintraege mit je vielen Feldern). Hier stehen nur die Konstanten der Datei; die Auswertung je Eintrag folgt in Welle 4 (15_Content), damit keine falsch nummerierten Zeilen entstehen.

## Siehe auch
[[Konfig_Uebersicht]], [[Schalter_Atlas]], [[Systeme_Uebersicht]], [[Gesetz_01_Strict]], [[00_LIES_MICH_ZUERST]]
