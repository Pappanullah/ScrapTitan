---
type: system
status: aktuell
beweisstufe: D
bereich: server
system: server
tags: [system/server]
aliases: []
quelle: src/server/services/ExoCutterVisualService.luau
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# ExoCutterVisualService

TL;DR: Visualisiert den Exo-Cutter in vier Stufen (Industrial Torch bis Apex Solar Slicer), die Stufe kommt aus dem Upgrade CutterPower.

## Datei
`src/server/services/ExoCutterVisualService.luau` (619 Zeilen), Schicht: Server-Dienst. Zweck-Quelle: Lesung durch Subagent (14 von 73 Saetzen gegen den Code geprueft, siehe Beleg_Welle2_Stichproben).

## Abhaengigkeiten (require)
- [[PlayerDataService]]

## Genutzt von
- [[AdminTestService]]
- [[Server_Init]]

## Sicherheit, Schalter, Tests (Datei-Ebene, Stufe D)
- Sicherheits-Bausteine in dieser Datei: `PlayerRemoving`
- nutzt `FeatureFlags`

## Siehe auch
[[Systeme_Uebersicht]], [[Systemkarte]], [[00_LIES_MICH_ZUERST]], [[Gesetz_01_Strict]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[Gesetz_07_Laufzeit_und_Sicherheit]]
