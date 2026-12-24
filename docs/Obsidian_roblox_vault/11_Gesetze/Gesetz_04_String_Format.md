---
type: gesetz
status: aktuell
beweisstufe: C
bereich: code
gesetz: 4
tags: [gesetz]
aliases: [Format-Escaping]
quelle: CLAUDE.md Abschnitt 2, tests/run_all.luau:269
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 4: Prozentzeichen in string.format

TL;DR: Jedes literale % in einem string.format-Formattext wird als %% geschrieben.

## Text
Innerhalb `string.format(...)` ist ein Prozentzeichen im Text `%%`. Ausserhalb von `string.format` bleibt es `%`.
```lua
string.format("%d%% geschafft", pct)
```

## Warum
Lua liest ein einzelnes `%` als Formatangabe, `50% und` wird zu `% u` (M-0748, Stufe C).

## Pruefbefehl
- Test 6 (0 unescapte `%` in `string.format` ueber 250 Dateien; 24.12.2026 bestanden, Stufe C)

## Fundstellen im Code
- Pruefer: `tests/run_all.luau:269`, Funktion `checkFormatString` (Zeile 288)

## Bekannte Verstoesse und Luecken
Kein Code-Verstoss bekannt. M-0748 betraf nur das Hilfswerkzeug `tools/vorab.py`: es uebersah `50% und`, danach wurde die Formatpruefung ueberarbeitet (0 Fehlalarme auf 265 Dateien, 4 Angriffe gefunden, Stufe C).

## Siehe auch
[[Gesetze_Uebersicht]], [[Gesetz_01_Strict]], [[Gesetz_08_Keine_Glyphen]], [[Gesetz_12_Release_Gate]], [[Fallstricke]]
