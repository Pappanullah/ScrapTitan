---
type: beleg
status: aktuell
beweisstufe: C
bereich: werkzeuge
tags: [beleg]
aliases: [Pruefskript]
quelle: tools/vault/pruefen.luau, tools/release_gate.ps1 Schritt 9, Lauf 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Vault-Pruefskript

TL;DR: `lune run tools/vault/pruefen.luau` prueft den Vault nur lesend auf Waisen, tote Links, fehlende Properties, fehlende TL;DR-Zeile, weniger als 5 Links, Nicht-ASCII-Zeichen und faellige Pruefungen. Im Release-Gate laeuft es als Schritt 9 und warnt nur.

## Wie benutzen (1 Befehl)
```powershell
lune run tools/vault/pruefen.luau
```
Mit `--streng` endet es bei Funden mit Exit-Code 1 (fuer eigene Skripte); im Gate ohne Folgen.

## Was geprueft wird
- Waisen: Notizen ohne eingehenden Link, ausser `90_Templates` und `99_Archiv` (die zaehlt es nur).
- Tote Links: Wikilinks ohne Datei gleichen Namens (auch `.base`, `.canvas`); Code-Bloecke und Code-Schrift werden ignoriert.
- Pflichtregeln nur in den gepflegten Ordnern 10 bis 89: Properties `type`, `status`, `beweisstufe`, `quelle`, `geprueft_am`, `naechste_pruefung`; Zeile `TL;DR:`; mindestens 5 verschiedene Links; nur ASCII; `naechste_pruefung` nicht in der Vergangenheit.

## Belege (Stufe C)
- Lauf auf dem echten Vault (vor diesem Beleg): 682 Notizen, 0 Waisen, 0 tote Links, 0 Funde, 14 erwartete Waisen in Vorlagen und Archiv. Die Zahl stimmte mit `OBSIDIAN_MD_COUNT=682` aus dem Gate ueberein.
- Gegenprobe mit einer absichtlich kaputten Notiz (fehlende Properties, kein TL;DR, toter Link, Umlaut, 1 Link, Pruefdatum 2020): alle 7 Pruefungen schlugen an, der Link in Code-Schrift wurde richtig ignoriert, `--streng` gab Exit-Code 1. Die Testnotiz wurde danach entfernt.
- Gate-Lauf nach dem Einbau: `[GATE PASSED]`, 38 von 38 Pruefungen.

## Grenzen
- Es prueft Form, nicht Wahrheit: ob eine Zahl stimmt, zeigen nur Stichproben gegen den Code (siehe [[Beleg_Phase4_Blindfragen]]).
- Die Alt-Ordner (`05` bis `08`) werden nicht auf Properties geprueft.
- Eine zweite Zaehlung per Python im Sitzungsordner stimmte bei Notizen und Waisen mit dem Skript ueberein (682, 14); bei toten Links zaehlt sie `.base`-Einbettungen mit, das Skript nicht.

Siehe auch: [[Rezept_Vault_Notiz]], [[Beleg_Phase5_Pruefer]], [[Gehirn_Uebersicht]], [[00_Regeln]], [[00_Dashboard]]
