---
type: system
status: aktuell
beweisstufe: D
bereich: client
system: client
tags: [system/client]
aliases: []
quelle: src/client/controllers/LightingController.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# LightingController

TL;DR: Steuert Himmel, Atmosphaere, Wolken und Zonen-/Wetterlicht (IndustrialSunset, NeonSmogNight, IonStorm), Zonen-Polling und Low-VFX-Modus.

## Datei
`src/client/controllers/LightingController.luau` (556 Zeilen), Schicht: Client-Controller. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Genutzt von
- [[Client_Init]]
- [[SettingsController]]

## Remotes
| Remote | Art in dieser Datei |
|---|---|
| [[SabotageFeedback]] | empfaengt vom Server |
| [[WeatherState]] | empfaengt vom Server |
| [[WorldEventState]] | empfaengt vom Server |

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- Barrierefreiheits-Schalter: `LowVfxMode`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Gesetz_08_Keine_Glyphen]]
