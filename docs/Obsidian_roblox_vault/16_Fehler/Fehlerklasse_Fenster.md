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

# Fehlerklasse_Fenster

TL;DR: Kategorie Fenster: 36 Maengel, davon 7 schwer oder blockierend, 26 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
36 Eintraege. Schwere: ? 3, K 14, M 12, S 7. Status: behoben 26, gebaut 4, offen 3, sonst 3.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0004: Meldung wartet oder sitzt ausserhalb
- M-0160: 16 Krakenteile mit eigener Form
- M-0242: schmal, zweizeilig
- M-0251: bei offenem Fenster weg
- M-0396: festes Raster
- M-0411: ein neues Fenster schliesst alle anderen

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0004 | Shop und Mehr | Grosse Meldungen ("Tutorial abgeschlossen", "Neu: Katapult") legen sich quer ueber offene Fenster und verdecken Inhalt -> **Meldung wartet oder sitzt ausserhalb** | behoben |
| M-0160 | Sammlung, Reiter TEILE | Teile der Rost-Krake (erster Titan) standen nicht im Album, nur Teile eines alten Roboters -> **16 Krakenteile mit eigener Form** | behoben |
| M-0242 | Event-Banner Handy | Abgeschnitten, Geld-Feld liegt darauf -> **schmal, zweizeilig** | behoben |
| M-0245 | Meldungen Handy | Schild-Warnung und Goldregen liegen uebereinander und auf der Geldkarte -> **untereinander und schmaler** | gebaut |
| M-0251 | Shop offen | Serien-Zahl und Hitze-Balken liegen quer ueber den Karten -> **bei offenem Fenster weg** | behoben |
| M-0396 | Karte | Drei Inseln lagen uebereinander, Namen unlesbar -> **festes Raster** | behoben |
| M-0411 | Buch, Karte, Werkstatt | Fenster blieben unter oder ueber anderen offen -> **ein neues Fenster schliesst alle anderen** | behoben |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[WindowKit]]
