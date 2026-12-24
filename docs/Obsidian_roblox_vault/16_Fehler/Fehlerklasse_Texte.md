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

# Fehlerklasse_Texte

TL;DR: Kategorie Texte und Sprache: 114 Maengel, davon 13 schwer oder blockierend, 59 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
114 Eintraege. Schwere: K 51, M 50, S 13. Status: behoben 59, gebaut 39, offen 12, widerlegt 4.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0007: "START"
- M-0133: Deutsch mit englischer Uebersetzung
- M-0137: uebersetzt
- M-0138: sicheres Zeichen
- M-0198: nacheinander, "Zeit um" gestrichen
- M-0204: "ERST NOCH 10 TEILE!"
- M-0215: in die Muster-Liste
- M-0234: "13 von 34"
- M-0341: nur kurze Zeilen klein

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0007 | Katapult-Aufforderung | "LAUNCH" auf Englisch in deutscher Oberflaeche -> **"START"** | behoben |
| M-0133 | Meldungen und Stationen | Ueber 20 Meldungen und Aufforderungen halb oder ganz Englisch ("Upgrade Carry!", "Supply Drop") -> **Deutsch mit englischer Uebersetzung** | behoben |
| M-0137 | Handy, Sprache Englisch | rund 300 Meldungen blieben Deutsch -> **uebersetzt** | behoben |
| M-0138 | Meldungen | Kaestchen statt Zeichen (KERN EXTRAKTION, KRISTALL) -> **sicheres Zeichen** | behoben |
| M-0198 | Titan-Wechsel | Vier Meldungen uebereinander -> **nacheinander, "Zeit um" gestrichen** | behoben |
| M-0199 | Titan-Leiste | "Stufe 1V" statt "Stufe 4" -> **Ersetzung nach Laenge** | gebaut |
| M-0204 | Titan-Herz | "LOCKED (2/12)" -> **"ERST NOCH 10 TEILE!"** | behoben |
| M-0215 | Englisch | Neue Uebersetzungen standen in der falschen Liste und griffen nie -> **in die Muster-Liste** | behoben |
| M-0234 | Sammlung | "Alles zusammen: 61" bei 34 Karten -> **"13 von 34"** | behoben |
| M-0252 | Meldung | "Im Bazaar-Terminal abholen!", das es nicht gibt -> **Meldung abschalten** | gebaut |
| M-0341 | Meldungen | Meldungen mit "+" am Anfang waren gequetscht und abgeschnitten -> **nur kurze Zeilen klein** | behoben |
| M-0354 | Kern offen | "Saeure steigt - hoch auf die Gerueste!", beides gibt es nicht -> **"Schneide ihn heraus!"** | gebaut |
| M-0378 | Titan taumelt | Hinweis "Railgun bereit", aber auf der Insel gibt es keine Kanone -> **ausgeblendet** | gebaut |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[Gesetz_08_Keine_Glyphen]]
