---
type: fehler
status: aktuell
beweisstufe: B
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: Sitzung 24.12.2026, docs/AGENT_HANDOFF.md Abschnitt 6
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Rojo_nicht_verbunden

TL;DR: Studio zeigte altes Verhalten, obwohl die Dateien neu waren: das Rojo-Plugin war nicht verbunden.

## Symptom
Nach Aenderungen an `src/client` zeigte das laufende Spiel im Studio die alte Oberflaeche. Pruefung per `execute_luau` im Edit-Modus: die neue Zeile fehlte im Skript-Source.

## Ursache
Rojo synchronisiert nur bei bestehender Verbindung (Plugins, Rojo, Connect). Ohne Verbindung bleibt Studio beim alten Stand.

## Behebung
Der Nutzer verband Rojo; danach enthielten die Skripte die neue Zeile, und die Fotos zeigten die neue Oberflaeche. Eine Skript-Aenderung braucht danach einen Play-Neustart.

## Lehre
Vor jedem Foto oder Test im Studio zuerst pruefen, ob der Source im Studio die neue Zeile enthaelt. Sonst misst man den alten Stand und haelt ihn fuer den neuen.

## Beleg
Stufe B. Quelle: Sitzung 24.12.2026, docs/AGENT_HANDOFF.md Abschnitt 6. Datum: 2026-12-24.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[MainHud]], [[Gesetz_12_Release_Gate]]
