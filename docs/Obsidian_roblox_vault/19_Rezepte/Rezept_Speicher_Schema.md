---
type: rezept
status: aktuell
beweisstufe: D
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: CLAUDE.md Gesetz 10; docs/ui-neubau/RANGLISTE.md; src/server/services/DataService.luau:371
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Speicher_Schema

TL;DR: `SCHEMA_VERSION = 6` in `DataService.luau` wird nie geaendert; neue Daten bekommen keine neuen Felder, sondern nutzen vorhandene.

## Wann
Immer, wenn eine neue Funktion etwas pro Spieler speichern will.

## Voraussetzungen
Gesetz 10; Schluessel `Player_<UserId>` in `src/server/services/DataService.luau`.

## Schritte
1. Pruefen, ob ein vorhandenes Feld reicht (Beispiel: die Rangliste benutzt das Feld `titanCount`, keine neuen Felder).
2. Muss ein neuer Speicher sein, eigenen Speichernamen wie `ScrapTitan_TitanRank_v1` waehlen statt das Schema zu aendern.
3. Im Studio nur mit Test-Speicher arbeiten; Studio schreibt nie in echte Spielstaende.
4. Vor Abschluss: `grep -n SCHEMA_VERSION src/server/services/DataService.luau` muss 6 zeigen.

## Pruefung
Gate gruen; `SCHEMA_VERSION` ist 6 (Stufe C/D).

## Verlinkte Skills
Gesetz 10, Entscheidung zum Test-Speicher.

## Wenn es schiefgeht
Schema wurde geaendert: sofort zuruecksetzen; gespeicherte Spielstaende koennten sonst fehlinterpretiert werden (Gesetz 10).

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Gesetz_10_Schema_Version]], [[DataService]], [[Entscheidung_Speicher_Test]], [[RankStatService]]
