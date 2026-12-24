---
type: beleg
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 1]
quelle: eigenes Pruefskript am 24.12.2026 gegen src/ und tests/
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 1

TL;DR: 26 Fundstellen aus den Gesetz-Notizen wurden gegen den Code gelesen: 26 stimmen (Zeile und Inhalt). Kein Subagent beteiligt, alle Notizen direkt aus dem Code und den Tests geschrieben.

## Was geprueft wurde
- 12 Testkoepfe in `tests/run_all.luau` (Zeilen 137, 165, 196, 253, 269, 374, 462, 507, 661, 783, 813, 883)
- `MainHud.luau` Zeilen 39 und 2473
- `DataService.luau` Zeilen 77, 110, 366
- `SecurityAudit.luau` Zeilen 35, 81, 94, 117
- `FeatureFlags.luau:34`, drei Trove-Aufrufe, `UiTheme.luau:33`

## Ergebnis
26 von 26 richtig. Nicht per Zeile geprueft, aber per Testlauf am 24.12.2026 (38 von 38 bestanden): alle Aussagen "Test n bestanden" in [[Gesetze_Uebersicht]].

## Grenzen
- Begruendungen ("Warum") stammen aus CLAUDE.md und allgemeinem Luau-Wissen, Stufe D.
- Wie viele Locals `MainHud.init()` hat, ist nicht gezaehlt (unbekannt).

Siehe auch: [[Gesetze_Uebersicht]], [[Fallstricke]], [[Gesetz_12_Release_Gate]], [[00_Regeln]], [[00_Dashboard]]
