---
type: fehler
status: aktuell
beweisstufe: D
bereich: werkzeuge
system: 
tags: [fehler/klasse]
aliases: []
quelle: docs/qualitaet/maengelliste.md
geprueft_am: 2026-12-24
naechste_pruefung: 2027-02-22
---

# Fehlerklasse_Studio

TL;DR: Kategorie Studio, Messung, Konsole: 28 Maengel, davon 6 schwer oder blockierend, 8 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
28 Eintraege. Schwere: ? 1, B 2, K 12, M 9, S 4. Status: behoben 8, gebaut 8, offen 8, sonst 1, widerlegt 3.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0232: nur bei Sieg
- M-0362: Groesse wird nachgezogen
- M-0382: werden geladen

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0176 | Dock-Sockel | Eigener Sockel ohne Pruefung von Leben, Abstand und Haeufigkeit -> **alles drei pruefen** | gebaut |
| M-0232 | Abzeichen | "Titan besiegt" auch beim Entkommen -> **nur bei Sieg** | behoben |
| M-0274 | Titan-Schild | "Zerschneide die Kristalle!", aber kein Pfeil zu den Kristallen -> **Zielpfeil auf den naechsten Kristall** | widerlegt |
| M-0278 | Beute | Herumliegende Beute schiebt die Figur weg, nach dem Aufwachen 3x unter der Insel gemessen -> **Beute ist fuer Figuren durchlaessig** | gebaut |
| M-0362 | Tasche | Drohne startete vor ihrer Stufe: Tasche zeigte 638 statt 812 kg -> **Groesse wird nachgezogen** | behoben |
| M-0382 | Spielstand | Erspielte Trophaeen-Titel wurden gespeichert, aber beim Laden vergessen -> **werden geladen** | behoben |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Gesetz_12_Release_Gate]]
