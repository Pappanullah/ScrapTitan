---
name: aufraeumen
description: Projekt aufraeumen: Inventar, Hash-Vergleich, Verweis-Suche, Verschieben nach _archiv/<Datum>/<Grund>/ mit INHALT.md, Gate. Nichts endgueltig loeschen. Benutzen bei Aufraeum-Auftraegen.
---

# Aufraeumen
1. Inventar: `python3 -X utf8 tools/datei_inventar.py <ordner> --refs` (Groesse, Hash, Verweise). Duplikate nur mit SHA1 belegen.
2. Kandidat gilt nur mit Beweis: byte-identische Kopie ODER 0 Verweise in src, tools, tests, docs, .claude, default.project.json, Asset-Listen, release_gate.ps1.
3. Nie anfassen: src (ausser nachweislich toter Code, eigener Commit), docs/ZAHLEN.md, Obsidian 08_Generiert, CLAUDE.md, .claude/settings.json, Schluessel, Dateien, die roh/ oder blaetter/ von Werkzeugen gelesen werden, Referenzbilder ohne Git-Kopie.
4. Bewegen nach `_archiv/<Datum>/<Grund>/`, Liste (Datei, alter Pfad, Beweis) in `_archiv/<Datum>/INHALT.md`. `_archiv/` bleibt in .gitignore.
5. Nach JEDEM Schritt: `lune run tools/docs_zahlen_schreiben.luau`, Release-Gate. Erst dann weiter.
6. Endgueltig loeschen nur, wenn der Nutzer genau "Endgueltig loeschen" schreibt, mit der Liste vor Augen.
