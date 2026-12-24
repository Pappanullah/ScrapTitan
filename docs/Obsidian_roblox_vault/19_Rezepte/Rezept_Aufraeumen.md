---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/aufraeumen/SKILL.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Aufraeumen

TL;DR: Inventar, Beweis, Verschieben nach `_archiv/<Datum>/<Grund>/` mit `INHALT.md`, nach jedem Schritt Gate. Nichts wird endgueltig geloescht.

## Wann
Bei Aufraeum-Auftraegen.

## Voraussetzungen
`tools/datei_inventar.py`; `_archiv/` ist in `.gitignore`.

## Schritte
1. Inventar: `python3 -X utf8 tools/datei_inventar.py <ordner> --refs` (Groesse, Hash, Verweise).
2. Kandidat gilt nur mit Beweis: byte-identische Kopie (SHA1) ODER 0 Verweise in `src`, `tools`, `tests`, `docs`, `.claude`, `default.project.json`, Asset-Listen, `release_gate.ps1`.
3. Verschieben nach `_archiv/<Datum>/<Grund>/` und Liste (Datei, alter Pfad, Beweis) in `_archiv/<Datum>/INHALT.md`.
4. Nach JEDEM Schritt `lune run tools/docs_zahlen_schreiben.luau` und Release-Gate.
5. Nie anfassen: `src` (ausser nachweislich toter Code, eigener Commit), `docs/ZAHLEN.md`, `08_Generiert`, `CLAUDE.md`, `.claude/settings.json`, Schluessel.

## Pruefung
Gate gruen nach jedem Schritt; `INHALT.md` listet jede verschobene Datei.

## Verlinkte Skills
Skill `aufraeumen`.

## Wenn es schiefgeht
Endgueltig loeschen nur, wenn der Nutzer genau 'Endgueltig loeschen' schreibt, mit der Liste vor Augen. Beispiel: [[Entscheidung_Alte_Notizen_archivieren]].

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Entscheidung_Alte_Notizen_archivieren]], [[Rezept_Release_Gate]], [[Gesetz_11_Shell_und_Geheimnisse]]
