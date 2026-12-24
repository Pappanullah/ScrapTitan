---
type: fehler
status: aktuell
beweisstufe: C
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: docs/qualitaet/maengelliste.md M-0804
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Generische_Teilnamen

TL;DR: Claude Design benannte Teile `top_shell_or_petals` und `base_or_stem`, weil der Prompt genau diese Namen als Pflichtliste nannte.

## Symptom
M-0804: Pflichtliste im BalloonBomber-Prompt enthielt die Mehrdeutig-Namen; dieselbe Ursache wie bei LavaSlug.

## Ursache
Die Vorlage selbst enthielt die schlechten Namen; das Werkzeug uebernahm sie woertlich.

## Behebung
`KORREKTUR.md` mit `top_shell` und `base_plate` als letzter Abschnitt an `PROMPT.md`; zweiter Lauf lieferte 0 Aenderungen (Stufe C).

## Lehre
Beispiele und Pflichtlisten in Prompts sind Anweisungen: nur Namen hineinschreiben, die man auch im Ergebnis will. Teilnamen-Regel steht in den Entscheidungen.

## Beleg
Stufe C. Quelle: docs/qualitaet/maengelliste.md M-0804. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Entscheidungen_Standard]], [[Fehlerklasse_Modelle]], [[Gegner_Uebersicht]]
