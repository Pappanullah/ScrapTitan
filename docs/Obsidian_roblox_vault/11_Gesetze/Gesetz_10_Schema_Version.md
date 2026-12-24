---
type: gesetz
status: aktuell
beweisstufe: C
bereich: daten
gesetz: 10
tags: [gesetz]
aliases: [Schema eingefroren]
quelle: CLAUDE.md Abschnitt 2, src/server/services/DataService.luau:77, tests/run_all.luau:253
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 10: SCHEMA_VERSION bleibt 6

TL;DR: SCHEMA_VERSION in DataService.luau bleibt 6. Es gibt keine neuen Speicherfelder.

## Text
`local SCHEMA_VERSION = 6` in `src/server/services/DataService.luau` wird nie geaendert. Folge: keine neuen Felder im Spielstand.

## Warum
Spielstaende echter Spieler muessen lesbar bleiben (Begruendung Stufe D; die Einhaltung belegt Test 5, Stufe C).

## Pruefbefehl
- Test 5 (24.12.2026: `SCHEMA_VERSION = 6` bestaetigt, Stufe C)

## Fundstellen im Code
- `DataService.luau:77` (Definition), `:110` (Standardwert `schemaVersion`), `:366` (Zuweisung an `data.schemaVersion`)

## Bekannte Verstoesse und Luecken
M-0448: Offline-Verdienst und Gluecksrad wurden bewusst nicht gebaut, weil sie einen neuen Zeitpunkt speichern muessten. Dieselbe Folge gilt fuer jede neue Funktion mit Dauerspeicher.

## Siehe auch
[[Gesetze_Uebersicht]], [[DataService]], [[Gesetz_01_Strict]], [[Gesetz_12_Release_Gate]], [[Fallstricke]]
