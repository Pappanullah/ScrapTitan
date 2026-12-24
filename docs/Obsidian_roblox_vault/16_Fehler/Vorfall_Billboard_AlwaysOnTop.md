---
type: fehler
status: aktuell
beweisstufe: B
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: docs/qualitaet/maengelliste.md M-0522
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Billboard_AlwaysOnTop

TL;DR: Ein `BillboardGui` mit `AlwaysOnTop = true` wird im Studio-Client nie gezeichnet, auch nicht der Marker des Spiels selbst.

## Symptom
M-0522: Eigene Schilder an Titan-Teilen erschienen nicht, obwohl `Enabled` und `Adornee` stimmten; ueber 20 Varianten (Frame, TextLabel, Offsets, Klon des echten Markers) halfen nicht.

## Ursache
Am 23.12. gefunden (Stufe B, Studio-Client): `AlwaysOnTop = true` zeichnet nie, ohne `AlwaysOnTop` zeichnet alles. Ob es auf echten Geraeten genauso ist: unbekannt (Stufe A noetig).

## Behebung
Marker wurden als 3D-Teile gebaut. Regel aus der Liste: keine AlwaysOnTop-Billboards fuer wichtige Anzeigen, Teile oder `Highlight` benutzen.

## Lehre
Eine Eigenschaft, die in der Doku "sollte gehen" heisst, im Spiel messen; und die Regel notieren, sobald die Ursache gefunden ist.

## Beleg
Stufe B. Quelle: docs/qualitaet/maengelliste.md M-0522. Datum: 2026-12-23.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Gesetz_07_Laufzeit_und_Sicherheit]], [[Fehlerklasse_UI]], [[CombatVfxController]]
