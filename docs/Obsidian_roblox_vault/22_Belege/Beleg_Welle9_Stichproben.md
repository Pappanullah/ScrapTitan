---
type: beleg
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 9]
quelle: 10_Gehirn, 21_Journal, git log, Vault-Statistik 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 9

TL;DR: Welle 9 verbindet den Vault: eine Seite mit allen Einstiegen, eine Suchkarte mit 30 Situationen, eine Zeitleiste aus der Git-Historie und eine Journal-Notiz. Jeder Verweis der Suchkarte zeigt auf eine vorhandene Notiz.

## Pruefung (Zaehlung per Skript Stufe C, Rest Stufe D)
- Suchkarte `Wenn_X_dann_Y`: 30 Zeilen, 0 Verweise auf fehlende Notizen (alle Ziele als Wikilink aufgeloest).
- Zeitleiste: 9 Vault-Commits aus `git log --reverse -- docs/Obsidian_roblox_vault`, Hashes mit dem Git-Verlauf dieser Sitzung verglichen.
- Vault-Statistik nach Welle 9: 673 Notizen, 0 echte tote Links (8 Treffer sind die Einbettungen von `.base`-Dateien, die das Zaehlskript nicht kennt), 14 Waisen (13 Vorlagen, 1 Archiv-Notiz), 0 Nicht-ASCII-Zeichen in den neuen Dateien.

## Grenzen
- Graph-Anleitung: Menuenamen aus der Obsidian-Hilfe, nicht in Obsidian geklickt (Stufe E).
- Das Pruefskript `tools/vault/pruefen.luau` fehlt weiter (Ja des Nutzers steht aus); die Zahlen stammen aus meinem Zaehlskript im Arbeitsordner der Sitzung, nicht aus dem Repo.

Siehe auch: [[Gehirn_Uebersicht]], [[Wenn_X_dann_Y]], [[Zeitleiste_Vault]], [[Beleg_Welle8_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
