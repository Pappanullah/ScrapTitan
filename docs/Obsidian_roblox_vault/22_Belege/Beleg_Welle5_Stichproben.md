---
type: beleg
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [beleg]
aliases: [Stichproben Welle 5]
quelle: docs/qualitaet/maengelliste.md, docs/qualitaet/ENTSCHEIDUNGEN.md, Memory-Dateien, Sitzung 24.12.2026
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Beleg: Stichproben Welle 5

TL;DR: Das Fehler-Museum und die Entscheidungen enthalten nur Fakten, die in der Maengelliste, in den Entscheidungs-Dateien, im Memory oder in dieser Sitzung belegt sind. Die Zahlen der Uebersicht wurden gegen die Quelle gezaehlt. Wo eine Ursache nicht belegt ist, steht das so da.

## Methode
- Die 809 Eintraege der Maengelliste wurden per Skript eingelesen, nach Schwere, Status und Kategorie gezaehlt. Die Summe der Kategorien (809) stimmt mit der Zeilenzahl der Liste ueberein, die 24 Zeilen der Standard-Tabelle mit `docs/qualitaet/ENTSCHEIDUNGEN.md`.
- Die 12 Vorfaelle sind von Hand geschrieben. Je Vorfall steht die Quelle in der Notiz. Ursachen, die nur Vermutung sind, tragen Stufe E im Text.
- Mein erster Lauf zaehlte acht Eintraege mit verschobenen Spalten (Status in der Schwere-Spalte) als Blocker. Beim Lesen der Tabelle fiel auf, dass Blocker 14 statt 6 hatte; die Zuordnung wurde auf feste Werte umgestellt.

## Stichproben (alle gegen die Quelle gelesen)
M-0512 (SignController und `HudHidden`), M-0522 (AlwaysOnTop), M-0722 (Vertexfarben), M-0789 und M-0811 (Tod-Clip), M-0804 (Teilnamen), M-0001, M-0002, M-0011 (Mindestgroessen), Memory feedback-keine-glyphen, feedback-sperre-ausgesetzt, project-kenney-modelle, project-speicher-tests, Commit-Titel zu `OpenContractBoard` (Welle 2), Gate-Meldungen vom 24.12.2026.

## Grenzen
- Die Maengelliste nennt selten Ursachen (8 Eintraege mit dem Wort "Ursache"). Das Museum ist deshalb zum grossen Teil eine Symptom-Sammlung mit Messlatten, keine Ursachen-Sammlung.
- Die Kategorien sind die Kuerzel aus der Spalte "Frage"; ihre Bedeutung steht in der Liste nirgends erklaert und ist aus den Beispielen abgeleitet.
- Die Entscheidungen "Kern vor Werkzeug" und "Subagents erlaubt" stuetzen sich auf die Zeilen im Memory-Index, die Detaildateien fehlen im Memory-Ordner.

Siehe auch: [[Fehler_Uebersicht]], [[Entscheidungen_Uebersicht]], [[Beleg_Welle4_Stichproben]], [[Beleg_Welle3_Stichproben]], [[00_Regeln]], [[00_Dashboard]]
