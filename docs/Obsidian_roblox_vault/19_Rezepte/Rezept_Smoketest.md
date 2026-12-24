---
type: rezept
status: aktuell
beweisstufe: B
bereich: werkzeuge
tags: [rezept]
aliases: []
quelle: .claude/skills/studio-pruefung/SKILL.md, docs/AGENT_HANDOFF.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Rezept_Smoketest

TL;DR: Der Rauchtest im Spiel zeigt, ob nach einer Aenderung noch alles lebt: `SMOKE_PASS` zaehlen, kein `SMOKE_FAIL`, keine Fehler.

## Wann
Nach jeder Aenderung an `src/`, zwingend nach Loeschungen oder grossen Umbauten.

## Voraussetzungen
Zielgruppe: ein Agent oder Entwickler mit dem Roblox-Studio-Werkzeug (die Schritte nennen dessen Funktionen `list_roblox_studios` und `start_stop_play`); ein Mensch tippt `/smoketest` einfach im Spiel-Chat unter Play. Studio offen, Rojo verbunden (sonst zeigt Studio alten Code, siehe [[Vorfall_Rojo_nicht_verbunden]]), Studio nur mit Test-Speicher ([[Entscheidung_Speicher_Test]]).

## Schritte
1. `list_roblox_studios` aufrufen (die Studio-ID wechselt je Sitzung), dann `start_stop_play` mit `is_start: true`.
2. Im Client `TextChatService.TextChannels.RBXGeneral:SendAsync("/smoketest")` senden, 20 Sekunden warten.
3. Im Server `LogService:GetLogHistory()` lesen und `SMOKE_PASS` zaehlen; `SMOKE_FAIL` und Fehlermeldungen (`MessageError`) muessen 0 sein.
4. Play wieder stoppen, aber nur, was du selbst gestartet hast.

## Pruefung
Zuletzt gemessen: 40 PASS, 0 FAIL, 0 Fehler (24.12.2026, Stufe B, laut `docs/AGENT_HANDOFF.md`).

## Verlinkte Skills
Skill `studio-pruefung`.

## Wenn es schiefgeht
Nie ein Dienst-Modul per `require` im Execute laden und dort ausfuehren: das laedt eine zweite Kopie und erzeugt z. B. einen zweiten `ActiveTitan` (so heisst das Modell des gerade aktiven Titans, `TitanSpawnerService.luau:898`). Schaden-Tests: ForceField oder Health im Client-Kontext wirken nur am Client, der Server schlaegt trotzdem zu; Schutz im Server-Kontext setzen.

## Siehe auch
[[Rezepte_Uebersicht]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Rezept_Studio_Pruefung]], [[Vorfall_Rojo_nicht_verbunden]], [[Gesetz_12_Release_Gate]]
