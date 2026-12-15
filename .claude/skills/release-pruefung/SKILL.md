---
name: release-pruefung
description: Vor jedem Abschluss die Pflichtpruefungen laufen lassen und Doku-Zahlen nachfuehren (Release-Gate, ZAHLEN.md, Commit ohne Obsidian-Nutzerdateien).
---

# Release-Pruefung

1. Pfad: `export PATH="$HOME/.rokit/bin:$HOME/.aftman/bin:$PATH"`.
2. `stylua src/ tests/` dann `selene src/` dann `lune run tests/run_all.luau | grep -E "FAIL|Summary"`.
3. Meldet Pruefung 27 "ZAHLEN.md veraltet": `lune run tools/docs_zahlen_schreiben.luau`, dann nochmal.
4. Vollstaendig: `powershell -ExecutionPolicy Bypass -File ./tools/release_gate.ps1` muss `EXIT 0` liefern (Ausgabe in eine Datei umleiten, Zeitgrenze 400 s).
5. Nach Loeschungen oder grossen Umbauten zusaetzlich `/smoketest` im Spiel (siehe `studio-pruefung`).
6. Commit nur eigene Dateien einzeln mit `git add <Pfad>`. Die Obsidian-Dateien des Nutzers (`.obsidian/graph.json`, `.obsidian/workspace.json`, `01_Services/DockVisualProgressionService.md`) nie committen. `tools/generate_obsidian_vault.ps1` nie ausfuehren.
7. Eine Pruefung nie lockern, damit sie gruen wird; ändert sich ein Wert mit Absicht, die Pruefung auf den neuen Wert anpassen und es dem Nutzer nennen.
8. Commit-Zeile am Ende: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`. Push auf Zweig `andere-liga`; `main` nicht anfassen, nichts veroeffentlichen.
