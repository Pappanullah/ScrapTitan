---
type: rezept
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/release-pruefung/SKILL.md, CLAUDE.md Abschnitt 3, Gate-Lauf 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Release_Gate

TL;DR: Vor jedem Abschluss: Formatierung, Lint, 38 Lune-Pruefungen und das Gesamt-Gate. Ohne `[GATE PASSED]` ist nichts fertig.

## Wann
Vor jedem Commit und vor jedem Bericht, dass etwas fertig ist.

## Voraussetzungen
Git Bash oder PowerShell 5.1; Rokit/Aftman-Werkzeuge im Pfad (`$HOME/.rokit/bin`, `$HOME/.aftman/bin`). In PowerShell nie `&&` oder `||` (Gesetz 11).

## Schritte
1. Pfad setzen. In der Git Bash: `export PATH="$HOME/.rokit/bin:$HOME/.aftman/bin:$PATH"`. In Windows PowerShell 5.1: `$env:Path = "C:\Program Files\Git\cmd;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.cargo\bin;$env:Path"` (Gesetz 11).
2. `stylua src/ tests/`, dann `selene src/`, dann `lune run tests/run_all.luau` und nur `FAIL` und `Summary` ansehen.
3. Meldet Pruefung 27, `docs/ZAHLEN.md` sei veraltet: `lune run tools/docs_zahlen_schreiben.luau` ausfuehren, dann die Pruefungen wiederholen. `docs/ZAHLEN.md` nie von Hand aendern.
4. Gesamt-Gate: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/release_gate.ps1`. Dauer rund 11 Sekunden, Ziel ist `[GATE PASSED]`.
5. Nach Loeschungen oder grossen Umbauten zusaetzlich im Studio `/smoketest` (siehe [[Rezept_Smoketest]]).
6. Nur eigene Dateien einzeln mit `git add <Pfad>` hinzufuegen, nie `git add -A`; Obsidian-Nutzerdateien (`.obsidian/workspace.json`) nie committen.
7. Commit-Zeile am Ende: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`. Push auf `andere-liga`.

## Pruefung
`[GATE PASSED] All checks succeeded.` und `38 passed, 0 failed` (Stand 24.12.2026, Stufe C).

## Verlinkte Skills
Skill `release-pruefung` (`.claude/skills/release-pruefung/SKILL.md`).

## Wenn es schiefgeht
Eine Pruefung nie lockern, damit sie gruen wird. Aendert sich ein Wert mit Absicht, die Pruefung auf den neuen Wert anpassen und es dem Nutzer sagen. Wird das Gate durch fremde, uncommittete Dateien einer Parallelsitzung rot, die Dateien nicht anfassen: [[Vorfall_Gate_rot_durch_fremde_Dateien]].

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Gesetz_12_Release_Gate]], [[Gesetz_11_Shell_und_Geheimnisse]], [[Rezept_Smoketest]], [[Vorfall_Gate_rot_durch_fremde_Dateien]]
