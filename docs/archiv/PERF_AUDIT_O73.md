# PERF AUDIT O73

Stand: Overhaul 73, gemessen per Studio-Playtest (Server-DataModel, Edit -> Play, 14 s nach Start).
Erzeugt durch `WorldPerfAuditService.measure()` (reiner Messpass, keine Mutation) und `run()` (O72-Deko-Pass).

## Gemessene Werte (Workspace-Attribute)

| Attribut | Wert | Bedeutung |
|---|---|---|
| `PerfAuditTotalParts` | 6595 | BaseParts im gesamten Workspace |
| `PerfAuditTopGroups` | ScrapTitanArena=5619, ScrapTitanZones=382, PitRailguns=102, ZoneWrecks=78, ZoneExtractionPods=72 | Parts je Top-Level-Gruppe |
| `PerfAuditOverBudget` | 1 | Gruppen > `PERF_PART_BUDGET_PER_MODEL * 10` (4000): `ScrapTitanArena` |
| `PerfAuditTotalWarn` | false | Gesamt < `PERF_TOTAL_PART_WARN` (60000) |
| `PerfAuditModels` | 10 | Deko-Modelle im O72-Pass (Top-10 nach Part-Zahl, Praefix-Whitelist) |
| `PerfAuditShadowOff` | 238 | Parts mit `CastShadow = false` gesetzt |

## Befunde

1. **`ScrapTitanArena` stellt 85 % aller Parts** (5619 von 6595). Jede weitere Reduktion muss dort ansetzen;
   Zonen, Wracks und Pods sind zusammen < 10 %.
2. **O72-Fehler behoben:** Der Pass schrieb `CollisionFidelity` zur Laufzeit ("lacking capability
   PluginOrOpenCloud"). Jetzt nur `CastShadow = false` und `CanTouch = false` bei nicht-kollidierenden Teilen.
   Lune-Check 23 verhindert eine Rueckkehr.
3. Gesamt-Part-Zahl liegt weit unter dem Warnwert, daher kein akuter Part-Druck auf Desktop.

## Nicht gemessen (offen, ehrlich)

- **Keine Frame-Zeiten / MicroProfiler-Daten.** Die Werte oben sind Struktur-Zaehlungen, keine CPU/GPU-Messung.
- Kein Mobile-/Low-End-Lauf (Device Simulator) und keine Netzwerk-Simulation (Launch/Pickup unter Latenz).
- Kein Vorher/Nachher-Screenshot-Vergleich des Schatten-Passes.
- Boss-Phase-3 und die fuenf Zonen wurden nicht unter Last vermessen.

## Naechste Messschritte (Antigravity / Studio-Abnahme)

1. MicroProfiler im Hub, im Pit und in Boss-Phase 3 aufnehmen; Top-Labels notieren.
2. `SceneAnalysisService`-Bericht fuer `ScrapTitanArena` (Instanzen je Klasse, Speicher).
3. Device Simulator: Phone + 1920x477, Chips (`ChipStack`) auf Ueberlappung pruefen.
4. Schatten-Pass A/B: Screenshots mit/ohne `CastShadow = false` an den Top-10-Modellen.
