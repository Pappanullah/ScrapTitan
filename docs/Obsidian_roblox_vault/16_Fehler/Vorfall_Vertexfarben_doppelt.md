---
type: fehler
status: aktuell
beweisstufe: B
bereich: werkzeuge
system: 
tags: [fehler/vorfall]
aliases: []
quelle: docs/qualitaet/maengelliste.md M-0722
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Vorfall_Vertexfarben_doppelt

TL;DR: Die Lava-Schnecke war im Spiel fast schwarz: die Vertexfarben der GLB wurden doppelt abgedunkelt.

## Symptom
M-0722: Vertexfarben der GLB lagen bei 0,03 bis 0,34 (linear), Roblox liest sie roh; `EnemyService` setzt zusaetzlich `Color` aus dem Hex im Teilnamen. Foto im Spiel schwarz, Vorlage im Himmel dunkel.

## Ursache
Doppelte Toenung: Vertexfarbe mal Teilfarbe.

## Behebung
Fuer Roblox wird die GLB mit weissen Vertexfarben erzeugt (`glb_vertexfarben_weiss.py`); danach bestimmt nur der Hex im Teilnamen die Farbe. Der Neu-Upload braucht das Ja des Nutzers (laut Liste offen).

## Lehre
Farbe nur an einer Stelle bestimmen. Als Standard in den Entscheidungen festgehalten.

## Beleg
Stufe B. Quelle: docs/qualitaet/maengelliste.md M-0722. Datum: 2026-12.

## Siehe auch
[[Fehler_Uebersicht]], [[Fallstricke]], [[00_LIES_MICH_ZUERST]], [[Entscheidungen_Standard]], [[Gegner_Uebersicht]], [[EnemyService]], [[Fehlerklasse_Modelle]]
