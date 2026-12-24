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

# Fehlerklasse_Sonstige

TL;DR: Kategorie Sonstiges: 170 Maengel, davon 51 schwer oder blockierend, 67 behoben.

## Zahlen (aus der Maengelliste, Stufe D)
170 Eintraege. Schwere: B 3, K 35, M 84, S 48. Status: behoben 67, gebaut 15, geprueft 1, offen 85, widerlegt 2.

## Messlatten aus behobenen schweren Eintraegen
Jeder Satz ist der fett gesetzte Soll-Teil des Eintrags.
- M-0006: Schloss-Bild
- M-0008: heller Text, "Titan faellt um in 17 s"
- M-0010: gedimmt mit "naeher ran"
- M-0122: nur nahe Teile
- M-0136: gebuendelt bewegen, Fernes seltener
- M-0141: gedeckteres Gold, schwaechere Lichter an der Figur
- M-0143: Pfeil zum naechsten schneidbaren Teil
- M-0144: zur Oberflaeche messen
- M-0146: dieselben Zahlen
- M-0161: gleich zaehlen
- M-0244: steht, solange man drueckt
- M-0327: eine hochzaehlende Summe
- M-0329: Dock neu: freie Flaeche
- M-0330: entfernt

## Schwere Beispiele
| Nr | Ort | Problem und Soll | Status |
|---|---|---|---|
| M-0006 | Skills | " spaeter" mit schwarzem Kasten wirkt wie fehlendes Zeichen -> **Schloss-Bild** | behoben |
| M-0008 | Bossbalken | "EINSTURZ IN 17s!" rot auf dunkelblau, schwer lesbar und unerklaert -> **heller Text, "Titan faellt um in 17 s"** | behoben |
| M-0009 | Titan-Einsturz | Nach Ablauf steht wieder 100 %, 10 s spaeter kein sichtbares Ergebnis oder Lohn-Erklaerung -> **Abschlussmeldung mit Beute** | gebaut |
| M-0010 | Schneiden-Knopf | Knopf leuchtet auch, wenn nichts in Reichweite ist -> **gedimmt mit "naeher ran"** | behoben |
| M-0102 | Optionen | Einstellungen (Ton aus, Sprache) sind nach dem Neustart weg -> **speichern** | widerlegt |
| M-0122 | Wegweiser | "SAMMLE SCHROTT (495m)" schickt neue Spieler zu den Glutbrocken der fernen Giesserei -> **nur nahe Teile** | behoben |
| M-0136 | Handy (S24 Ultra, Nutzer) | Spiel ruckelt; Deko-Bewegung brauchte fast zwei Drittel der Skriptzeit -> **gebuendelt bewegen, Fernes seltener** | behoben |
| M-0141 | Gold-Titan | ueberstrahlte das ganze Bild gelb -> **gedeckteres Gold, schwaechere Lichter an der Figur** | behoben |
| M-0143 | Start, Weg zum Titan | Leitpfeil fuehrt zur Mitte des Titans; von dort ist kein Teil erreichbar (naechstes 19,9 bei Reichweite 18) -> **Pfeil zum naechsten schneidbaren Teil** | behoben |
| M-0144 | Schneiden-Knopf | Reichweite wird zur Mitte eines Teils gemessen: man stoesst am Titan an und der Knopf bleibt blass -> **zur Oberflaeche messen** | behoben |
| M-0146 | Shop, Tasche | Shop zeigt "30 50", die Geldkarte 33 kg -> **dieselben Zahlen** | behoben |
| M-0161 | Sammlung, Kopfzeile | "x / 18 gefunden" und Bonus-Schwellen anders als beim Server (16) -> **gleich zaehlen** | behoben |
| M-0244 | Schneide-Knopf | "Naeher ran" verschwindet nach 1 Sekunde, Halten bleibt dann stumm -> **steht, solange man drueckt** | behoben |
| M-0309 | Titan-Stufe | Nach dem ersten Sieg kam jede Stufe bis 5 zufaellig, auch fuer Neue -> **eine Stufe je Sieg** | gebaut |

## Siehe auch
[[Fehler_Uebersicht]], [[Fehler_Offene_Schwere]], [[Fallstricke]], [[Gesetze_Uebersicht]], [[00_LIES_MICH_ZUERST]]
