---
type: gesetz
status: aktuell
beweisstufe: C
bereich: werkzeuge
gesetz: 12
tags: [gesetz]
aliases: [Release-Gate]
quelle: CLAUDE.md Abschnitt 2 und 3, tools/release_gate.ps1
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Gesetz 12: Asset-Sync und Release-Gate

TL;DR: Vor jedem Abschluss muss das Release-Gate mit [GATE PASSED] enden. Bei neuen FBX, PNG oder OGG zuerst Asset-Sync.

## Text
- Neue oder geaenderte `.fbx`, `.png`, `.ogg`: `tools/sync_all.ps1` oder `tools/sync_fbx_assets.ps1` ausfuehren und `AssetRegistry.luau` synchron halten.
- Vor jedem Abschluss: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/release_gate.ps1` mit Ende `[GATE PASSED]` (EXIT 0).
- Nach Loeschungen oder grossen Umbauten zusaetzlich in Studio `/smoketest` im Chat: alle `SMOKE_PASS`, kein `SMOKE_FAIL`.

## Warum
Ein Befehl fasst alle maschinellen Pruefungen zusammen (Stufe D).

## Pruefbefehl
- Gate 24.12.2026: `LUAU_COUNT=250 MISSING_STRICT=0 RBXASSETID_HITS=0 FBX_COUNT=188 OBSIDIAN_MD_COUNT=258`, `[GATE PASSED]` (Stufe C)
- Das Gate ruft `selene src/` und `lune run tests/run_all.luau` auf (Zeilen 105 bis 158)
- `/smoketest` in Studio: heute nicht ausgefuehrt, Ergebnis unbekannt

## Fundstellen im Code
- `tools/release_gate.ps1`, `tools/sync_all.ps1` (vier Schritte, Schritt 1 ist Asphalt-Sync), `tools/sync_fbx_assets.ps1`
- Zahlen neu erzeugen: `lune run tools/docs_zahlen_schreiben.luau` (Test 27 meldet Veraltetes)

## Bekannte Verstoesse und Luecken
Keine bekannt. Die Lune-Suite hat 38 Pruefungen (Test 26 heisst im Ausdruck `Lade-Ringe` ohne Nummer).

## Siehe auch
[[Gesetze_Uebersicht]], [[Gesetz_01_Strict]], [[Gesetz_02_Asphalt_Whitelist]], [[Gesetz_11_Shell_und_Geheimnisse]], [[AssetRegistry]], [[Fallstricke]]
