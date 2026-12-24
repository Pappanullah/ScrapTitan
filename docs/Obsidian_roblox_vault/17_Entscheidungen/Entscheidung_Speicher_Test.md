---
type: entscheidung
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [entscheidung]
aliases: []
quelle: Memory project-speicher-tests, CLAUDE.md Gesetz 10
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Entscheidung_Speicher_Test

TL;DR: Speichern wird im Studio nur mit getrenntem Test-Speicher geprueft (Namen mit Anhang StudioTest).

## Entscheidung
Speichern wird im Studio nur mit getrenntem Test-Speicher geprueft (Namen mit Anhang StudioTest).

- Von: Nutzer
- Datum: 2026-12-13

## Warum
Studio darf echte Spielstaende und Ranglisten nie ueberschreiben.

## Wirkung und Anwendung
`DataService` und `LeaderboardService` haengen im Studio `StudioTest` an die Speichernamen; neue DataStores genauso trennen. `SCHEMA_VERSION` bleibt 6.

## Siehe auch
[[Entscheidungen_Standard]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Fallstricke]], [[Gesetz_10_Schema_Version]], [[DataService]], [[LeaderboardService]]
