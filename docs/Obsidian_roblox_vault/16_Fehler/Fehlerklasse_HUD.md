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

# Fehlerklasse_HUD

TL;DR: Kategorie HUD (Start-Anzeige): 82 Maengel, davon 18 schwer oder blockierend, 46 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
82 Eintraege. Schwere: ? 5, K 29, M 30, S 18. Status: behoben 46, gebaut 9, offen 21, sonst 5, widerlegt 1.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0011: mindestens 14
- M-0149: darueber
- M-0184: nur eines
- M-0193: zwei Woerter, gross
- M-0290: daneben
- M-0294: "Voll! Ab zum Verkauf"
- M-0317: ab 85 % "Ab zum Verkauf!"
- M-0319: jedes Oeffnen schliesst es
- M-0323: Bonus-Zeile waechst mit
- M-0324: waechst und wandert mit
- M-0350: an den rechten Rand
- M-0352: kleiner, nach links
- M-0353: wartet
- M-0417: Zahl erst beim Zeigen bilden

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0011 | Handy, Geldkarte und Balken | Taschentext am Handy etwa 10 Pixel hoch -> **mindestens 14** | behoben |
| M-0149 | Kampf | Meldung "+Teil" liegt auf dem Luft-Balken -> **darueber** | behoben |
| M-0184 | Boss-Angriff | Zwei Warnschilder liegen uebereinander, unlesbar -> **nur eines** | behoben |
| M-0193 | Boss-Angriff, Handy | Warnung abgeschnitten ("SEISMISCHER SCHLAG -..."), "SPRINGEN" fehlt, Schrift 12 -> **zwei Woerter, gross** | behoben |
| M-0246 | Hinter dem Titan | Kamera steckt im Titan, Figur und Weg kaum zu sehen -> **Titan durchsichtig, wenn er die Sicht verdeckt** | gebaut |
| M-0290 | Anzeige | Ansage-Meldung lag am kleinen Handy auf dem Knopf "MEHR" -> **daneben** | behoben |
| M-0294 | Ziel | Volle Tasche, aber unten stand "Kaufe jetzt: Tasche" -> **"Voll! Ab zum Verkauf"** | behoben |
| M-0317 | Kampf | "Tasche voll!" bei 29/33, Ziel-Leiste sagte "Kaufe jetzt: Tasche" -> **ab 85 % "Ab zum Verkauf!"** | behoben |
| M-0319 | Starterpaket | Fenster blieb bei Taste B oder an einer Station unter dem neuen Fenster liegen -> **jedes Oeffnen schliesst es** | behoben |
| M-0323 | 1080p | Zahnrad ueberdeckte die Bonus-Zeile -> **Bonus-Zeile waechst mit** | behoben |
| M-0324 | 1080p, Schneiden | "TRIFF DAS GOLD"-Leiste lag auf dem Schneide-Knopf -> **waechst und wandert mit** | behoben |
| M-0345 | Kampf | Zwei Banner lagen uebereinander -> **Ansage rueckt darunter** | gebaut |
| M-0350 | Kampf, Handy | Serien-Zaehler lag auf den Kampf-Bannern -> **an den rechten Rand** | behoben |
| M-0352 | Kampf, Handy | Luft-Schnitt-Zeile verschwand unter dem Schneide-Knopf -> **kleiner, nach links** | behoben |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]], [[MainHud]], [[StartHud]]
