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

# Fehlerklasse_Knoepfe

TL;DR: Kategorie Knoepfe und Bedienung: 37 Maengel, davon 15 schwer oder blockierend, 30 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
37 Eintraege. Schwere: B 1, K 8, M 14, S 14. Status: behoben 30, gebaut 2, offen 4, widerlegt 1.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0001: alle mindestens 48x48
- M-0002: mindestens 48x48
- M-0003: Ton, Wackeln, "Naeher ran"
- M-0005: eigener Zustand "zu teuer" wie im Shop
- M-0170: alle mindestens 48
- M-0197: schmaler und tiefer
- M-0200: Schneiden hoeher
- M-0366: 47 und mehr
- M-0367: 48
- M-0368: 52
- M-0369: um 50
- M-0370: hoehere Zeilen am Handy
- M-0394: alles ueber dem Knopf

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0001 | Handy, alle HUD-Knoepfe | Ganzes HUD wird auf 75 % verkleinert (MainHud.luau:2790): SHOP 82x39, Zahnrad 39x39 -> **alle mindestens 48x48** | behoben |
| M-0002 | Zielzeile unten | Schliessen-X nur 19x19 am Handy, 26x26 am PC -> **mindestens 48x48** | behoben |
| M-0003 | Schneiden aus 26 m | Knopf 8 s gehalten, nichts passiert, keine Erklaerung, Ziel zeigt weiter "SCHNEIDE DEN TITAN" -> **Ton, Wackeln, "Naeher ran"** | behoben |
| M-0005 | Stil | Unbezahlbare Preise ($15000 bei $224) sehen aus wie kaufbare -> **eigener Zustand "zu teuer" wie im Shop** | behoben |
| M-0013 | Skills, Neustart | Knopf "Skills zurueck $750" direkt unter Neustart, Bestaetigung nicht geprueft -> **Nachfrage** | widerlegt |
| M-0170 | Handy 667x375: Fenster-X (45), Samml... | Fenster werden auf 81-90 % verkleinert, Knoepfe fallen unter 48 Pixel -> **alle mindestens 48** | behoben |
| M-0197 | Titan-Ende, Handy | Uebersicht lag ueber SHOP und MEHR -> **schmaler und tiefer** | behoben |
| M-0200 | Grosse Touch-Geraete | Sprung-Knopf lag auf SCHNEIDEN -> **Schneiden hoeher** | behoben |
| M-0366 | Pass & Schmiede, Handy | Knoepfe 21 bis 22 Pixel hoch -> **47 und mehr** | behoben |
| M-0367 | Schnellreise, Handy | Reisen-Knoepfe 25 Pixel -> **48** | behoben |
| M-0368 | Wochen-Auftraege, Handy | Abhol-Knoepfe 28 bis 41 Pixel -> **52** | behoben |
| M-0369 | Tausch & Team, Handy | Reiter 22 bis 37 Pixel -> **um 50** | behoben |
| M-0370 | Tausch & Team, Zeilen mit Mitspieler | Knoepfe in den Zeilen weiter klein -> **hoehere Zeilen am Handy** | behoben |
| M-0394 | Shop, alle Geraete | Wirkungszeile und Einheit lagen unter dem Kaufknopf -> **alles ueber dem Knopf** | behoben |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]]
