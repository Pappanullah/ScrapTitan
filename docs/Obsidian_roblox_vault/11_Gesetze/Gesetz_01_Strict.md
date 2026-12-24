---
type: gesetz
status: aktuell
beweisstufe: C
bereich: code
gesetz: 1
tags: [gesetz]
aliases: [Strict]
quelle: CLAUDE.md Abschnitt 2, tests/run_all.luau:137
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 1: --!strict

TL;DR: Jede .luau-Datei unter src/ beginnt in Zeile 1 mit --!strict. Test 2 meldet sonst sofort.

## Text
Zeile 1 jeder `.luau`-Datei unter `src/` ist `--!strict`. Kein Ausnahmeordner.

## Warum
Strenge Typpruefung findet Fehler vor dem Spielstart (Begruendung aus CLAUDE.md abgeleitet, Stufe D; die Einhaltung selbst belegt Test 2, Stufe C).

## Pruefbefehl
- `lune run tests/run_all.luau`, Test 2 (24.12.2026: 250 Dateien, alle bestanden, Stufe C)
- Release-Gate meldet `MISSING_STRICT=0`

## Fundstellen im Code
- Zahl der Dateien: siehe `docs/ZAHLEN.md` (250 Luau-Dateien in `src/`)
- Test: `tests/run_all.luau:137`

## Bekannte Verstoesse und Luecken
Keine bekannt (Test 2 gruen am 24.12.2026). Maengelliste: kein Treffer.

## Siehe auch
[[Gesetze_Uebersicht]], [[Gesetz_02_Asphalt_Whitelist]], [[Gesetz_10_Schema_Version]], [[Gesetz_12_Release_Gate]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]]
