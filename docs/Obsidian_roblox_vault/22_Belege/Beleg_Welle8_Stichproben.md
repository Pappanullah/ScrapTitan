---
type: beleg
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 8]
quelle: docs/AGENT_HANDOFF.md, src/server/services, 20_Karten/*.canvas
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 8

TL;DR: Die fuenf Canvas-Karten sind gueltiges JSON, alle Dateiknoten zeigen auf vorhandene Notizen, alle Kanten auf vorhandene Knoten. Ob sie in Obsidian schoen aussehen, ist nicht geprueft (Obsidian laeuft nicht).

## Pruefung per Skript (Stufe C)
- Spielzug_Fluss: 14 Knoten, 10 Kanten. Gesetze_Karte: 14 und 12. Vault_Karte: 12 und 10. Pruefweg_Karte: 11 und 10. Roblox_Radar: 22 und 0.
- Alle IDs eindeutig, alle `fromNode` und `toNode` vorhanden, alle `file`-Pfade existieren im Vault.

## Kanten gegen Code (Stufe D)
1. Server legt Titan-Teile mit `IsBreakGroup` an und `SalvageService` verarbeitet den Schnitt (docs/AGENT_HANDOFF.md Abschnitt 3).
2. `SecurityAudit` kommt in `SalvageService.luau` 6-mal vor, in `CarryService.luau` 0-mal: darum geht die Pruef-Kante nur zu Salvage.
3. `PlayerDataService.luau:629` feuert `StateSync` an den Client; `MainHud.luau:5004` hoert `StateSync`. Das ist die Kante Zustand senden, zeichnet.
4. Dock und ExtractionRisk zahlen laut Handoff beim Verkaufen aus.
5. `PlayerDataService` haelt die Sitzung, `DataService` speichert (Handoff Punkt 4).

## Grenzen
- Keine Wiedergabe in Obsidian: Layout (Abstaende, Ueberlappungen) nur aus Zahlen berechnet, nicht gesehen.
- Die Karten zeigen den Hauptweg, nicht jeden Aufruf.

Siehe auch: [[Karten_Uebersicht]], [[Beleg_Welle7_Stichproben]], [[Beleg_Welle6_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
